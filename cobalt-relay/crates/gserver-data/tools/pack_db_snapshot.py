#!/usr/bin/env python3
"""
Unified GServer (`vnsg2`) database snapshot packer & compact `generated_consts.rs` generator.
Consolidates `generate_authentic_db.py`, `generate_hero_skills.py`, `generate_m3_tables.py`,
and extracts authentic combat stat tables (`authentic_combat_stats.tsv`) from `omg3q_assets.pak`:
  - Filters dead unreferenced monster rows from `MONSTER_SKILL_INDEX`.
  - Purges internal QA test heroes (`htid == 518` and `905..=909`) from `authentic_raffle.tsv`.
  - Extracts DB-authentic 4-layer hero/equipment/destiny/suit/union/fashion/buddy stat tables.
  - Packs all 15 embedded tables/JSON into zlib-compressed `src/data/gserver_tables.bin.z`.
  - Emits compact zero-allocation `src/generated_consts.rs` from `curated_templates.json`.
"""
from __future__ import annotations

import argparse
import ctypes
import json
import os
import re
import sqlite3
import struct
import sys
import tempfile
import zlib
from pathlib import Path
from typing import Any

CRATE_DIR = Path(__file__).resolve().parent.parent
RELAY_DIR = CRATE_DIR.parent.parent
SNAPSHOT_PATH = CRATE_DIR / "src/data/gserver_tables.bin.z"
DEFAULT_PAK_PATH = Path("/home/spark/live_resources/omg3q_assets.pak")

QA_TEST_HERO_HTIDS = {518, 905, 906, 907, 908, 909}

SECTION_FILES = [
    ("m3_tables.tsv", "src/data/m3_tables.tsv"),
    ("authentic_items.tsv", "src/data/authentic_items.tsv"),
    ("authentic_stages.tsv", "src/data/authentic_stages.tsv"),
    ("item_direct_rewards.tsv", "src/data/item_direct_rewards.tsv"),
    ("authentic_modes.tsv", "src/data/authentic_modes.tsv"),
    ("authentic_heroes.tsv", "src/data/authentic_heroes.tsv"),
    ("hero_skills.tsv", "src/data/hero_skills.tsv"),
    ("authentic_raffle.tsv", "src/data/authentic_raffle.tsv"),
    ("authentic_chapters.tsv", "src/data/authentic_chapters.tsv"),
    ("authentic_exp_curves.tsv", "src/data/authentic_exp_curves.tsv"),
    ("authentic_discover.tsv", "src/data/authentic_discover.tsv"),
    ("authentic_vip.tsv", "src/data/authentic_vip.tsv"),
    ("validated_skill_ids.txt", "src/data/validated_skill_ids.txt"),
    ("curated_templates.json", "data/curated_templates.json"),
    ("authentic_combat_stats.tsv", "src/data/authentic_combat_stats.tsv"),
]

KINGDOMS = {0: "Protagonist", 1: "Wei", 2: "Shu", 3: "Wu", 4: "Qun", 5: "Famous"}
ITEM_CATS = {
    "stamina_pill": "StaminaPill", "energy_pill": "EnergyPill", "gold_voucher": "GoldVoucher",
    "recruit_token": "RecruitToken", "exp_item": "ExpItem", "upgrade_pill": "UpgradeMaterial",
    "red_material": "RedMaterial", "gold_material": "GoldMaterial", "equipment_chest": "EquipmentChest",
    "hero_chest": "HeroChest", "fragment_chest": "FragmentChest", "chest_key": "ChestKey",
    "hero_fragment": "HeroFragment", "starter_gear": "StarterGear", "purple_gear": "PurpleGear",
    "orange_gear": "OrangeGear", "red_gear": "RedGear", "gold_gear": "GoldGear",
    "dark_gold_gear": "DarkGoldGear", "purple_gold_gear": "PurpleGoldGear",
    "color_gold_gear": "ColorGoldGear", "gild_gold_gear": "GildGoldGear",
    "red_treasure": "RedTreasure", "gold_treasure": "GoldTreasure", "protagonist_jewel": "ProtagonistJewel",
}


class KPakDbLoader:
    """Zero-dependency KPAK200 + bt_decrypt SQLite table reader."""

    def __init__(self, pak_path: Path) -> None:
        from export_db_to_json import bt_decrypt, coerce_scalar, decrypt_cell_value, is_bt_encrypted, parse_array_value

        self._bt_decrypt = bt_decrypt
        self._is_bt_encrypted = is_bt_encrypted
        self._decrypt_cell = decrypt_cell_value
        self._parse_array = parse_array_value
        self._coerce = coerce_scalar

        self._libzstd = ctypes.CDLL("libzstd.so.1")
        self._libzstd.ZSTD_decompress.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_void_p, ctypes.c_size_t]
        self._libzstd.ZSTD_decompress.restype = ctypes.c_size_t
        self._libzstd.ZSTD_createDDict.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
        self._libzstd.ZSTD_createDDict.restype = ctypes.c_void_p
        self._libzstd.ZSTD_createDCtx.argtypes = []
        self._libzstd.ZSTD_createDCtx.restype = ctypes.c_void_p
        self._libzstd.ZSTD_decompress_usingDDict.argtypes = [
            ctypes.c_void_p, ctypes.c_void_p, ctypes.c_size_t, ctypes.c_void_p, ctypes.c_size_t, ctypes.c_void_p
        ]
        self._libzstd.ZSTD_decompress_usingDDict.restype = ctypes.c_size_t

        self._f = pak_path.open("rb")
        hdr = self._f.read(80)
        magic, _ver, _fl, bucket_count, _entry_count, buckets_off, paths_off, dict_off, dict_size, _r0, blobs_off, _tot, _sha = struct.unpack(
            "<8sIIIIQQQIIQQ8s", hdr
        )
        if magic != b"KPAK200\x00":
            raise ValueError(f"Unsupported pak magic: {magic!r}")
        self._f.seek(buckets_off)
        idx_buf = self._f.read(bucket_count * 40)
        self._f.seek(paths_off)
        names_buf = self._f.read(dict_off - paths_off)
        self._dctx = self._libzstd.ZSTD_createDCtx()
        self._ddict = None
        self._dict_bytes = b""
        if dict_size > 0:
            self._f.seek(dict_off)
            self._dict_bytes = self._f.read(dict_size)
            self._ddict = self._libzstd.ZSTD_createDDict(self._dict_bytes, dict_size)
        self._entries: dict[str, tuple[int, int, int, int]] = {}
        for i in range(bucket_count):
            bh, name_off, name_len, blob_off, comp_sz, raw_sz, codec, _k = struct.unpack_from("<QIIQIIBB6x", idx_buf, i * 40)
            if bh != 0:
                name = names_buf[name_off : name_off + name_len].decode("utf-8", errors="replace")
                self._entries[name] = (blobs_off + blob_off, comp_sz, raw_sz, codec)

    def close(self) -> None:
        self._f.close()

    def _read_entry(self, name: str) -> bytes:
        d_off, comp_sz, raw_sz, codec = self._entries[name]
        self._f.seek(d_off)
        comp = self._f.read(comp_sz)
        if codec == 0:
            return comp
        out = ctypes.create_string_buffer(raw_sz)
        if codec == 1:
            rc = self._libzstd.ZSTD_decompress(out, raw_sz, comp, len(comp))
        elif codec == 2:
            rc = self._libzstd.ZSTD_decompress_usingDDict(self._dctx, out, raw_sz, comp, len(comp), self._ddict)
        else:
            raise RuntimeError(f"Unsupported KPAK codec {codec}")
        return out.raw[:rc]

    def load_table(self, db_name: str, table_name: str | None = None) -> dict[int, dict[str, Any]]:
        raw = self._read_entry(f"res/database/{db_name}")
        if self._is_bt_encrypted(raw):
            raw = self._bt_decrypt(raw)
        with tempfile.NamedTemporaryFile(suffix=".db") as tf:
            tf.write(raw)
            tf.flush()
            conn = sqlite3.connect(tf.name)
            cur = conn.cursor()
            if table_name is None:
                table_name = [
                    r[0]
                    for r in cur.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'")
                ][0]
            cur.execute(f'SELECT * FROM "{table_name}"')
            sql_cols = [d[0] for d in cur.description]
            all_rows = cur.fetchall()
            conn.close()

        has_bt = sql_cols[-1] == "babeltime"
        schema_cols: list[str] = []
        schema_types: list[str] = []
        rows: dict[int, dict[str, Any]] = {}
        for r in all_rows:
            rid_str = str(r[0]) if r[0] is not None else ""
            last_dec = self._decrypt_cell(r[-1], is_last_col=True) if has_bt else ""
            if has_bt and rid_str == "0":
                parts = last_dec.split("\\~")
                schema_cols = parts[0].split(",") if parts and parts[0] else []
                schema_types = parts[1].split(",") if len(parts) > 1 else [""] * len(schema_cols)
                continue
            rid = self._coerce(rid_str)
            if not isinstance(rid, int):
                continue
            rec: dict[str, Any] = {"id": rid}
            if has_bt:
                for idx, scol in enumerate(sql_cols[1:-1], start=1):
                    rec[scol] = self._coerce(self._decrypt_cell(r[idx], is_last_col=False))
                vals = last_dec.split(",")
                for idx, cname in enumerate(schema_cols):
                    if not cname:
                        continue
                    rf = vals[idx] if idx < len(vals) else ""
                    ct = schema_types[idx] if idx < len(schema_types) else ""
                    rec[cname] = self._parse_array(rf) if ct == "array" else self._coerce(rf.replace("\\~", ", "))
            else:
                for idx, scol in enumerate(sql_cols[1:], start=1):
                    rec[scol] = self._coerce(self._decrypt_cell(r[idx], is_last_col=(idx == len(sql_cols) - 1)))
            rows[rid] = rec
        return rows


def _norm_pairs(val: Any) -> list[tuple[int, int]]:
    if not val:
        return []
    if isinstance(val, list):
        if len(val) == 2 and isinstance(val[0], int) and isinstance(val[1], int):
            return [(val[0], val[1])]
        out: list[tuple[int, int]] = []
        for elem in val:
            if isinstance(elem, list) and len(elem) >= 2 and isinstance(elem[0], int) and isinstance(elem[1], int):
                out.append((elem[0], elem[1]))
        return out
    return []


def _fmt_pairs(val: Any) -> str:
    return ",".join(f"{k}:{v}" for k, v in _norm_pairs(val))


def _norm_ints(val: Any) -> list[int]:
    if val is None or val == "":
        return []
    if isinstance(val, int):
        return [val] if val > 0 else []
    if isinstance(val, list):
        out: list[int] = []
        for elem in val:
            if isinstance(elem, int) and elem > 0:
                out.append(elem)
            elif isinstance(elem, list):
                for sub in elem:
                    if isinstance(sub, int) and sub > 0:
                        out.append(sub)
        return out
    return []


def _fmt_ints(val: Any) -> str:
    return ",".join(str(x) for x in _norm_ints(val))


def _extract_union_ids(val: Any) -> list[int]:
    """Extracts union IDs from either `[u1, u2]` or `[[slot, u1, u2], ...]`."""
    if not val:
        return []
    if isinstance(val, int):
        return [val] if val > 0 else []
    out: list[int] = []
    if isinstance(val, list):
        for elem in val:
            if isinstance(elem, int) and elem > 0:
                out.append(elem)
            elif isinstance(elem, list) and len(elem) >= 2:
                # `[subslot_type, union_id1, union_id2, ...]`
                for sub in elem[1:]:
                    if isinstance(sub, int) and sub > 0:
                        out.append(sub)
    return out


def extract_authentic_combat_stats(pak_path: Path) -> str:
    loader = KPakDbLoader(pak_path)
    try:
        lines: list[str] = []

        # 1. [COMBAT_MULTI]
        hi = loader.load_table("hero_interface.db", "hero_interface")[1]
        lines.append("[COMBAT_MULTI]")
        for k, w in _norm_pairs(hi.get("combat_multi")):
            lines.append(f"{k}\t{w}")

        # Track referenced herogifts so we keep [HEROGIFT] ultra-compact!
        referenced_gifts: set[int] = set()

        def emit_hero_table(section_header: str, rows: dict[int, dict[str, Any]]) -> None:
            lines.append(f"[{section_header}]")
            for htid in sorted(rows.keys()):
                h = rows[htid]
                atk_type = int(h.get("hero_atk_type") or 1)
                qual = int(h.get("init_quality") or 4)
                star_lv = int(h.get("init_star") or qual)
                d_grp = h.get("hero_destiny_ids")
                if isinstance(d_grp, list):
                    d_grp = d_grp[0] if d_grp and isinstance(d_grp[0], int) else 1
                destiny_group = int(d_grp or 1)
                base_s = _fmt_pairs(h.get("base_attrs"))
                grow_s = _fmt_pairs(h.get("grow_attrs"))
                prog_s = _fmt_pairs(h.get("progress_attrs"))
                up_base_s = _fmt_pairs(h.get("hero_upgrade_base"))
                up_grow_s = _fmt_pairs(h.get("hero_upgrade_grow"))

                ev_gifts = _norm_pairs(h.get("gift_ids"))
                dest_gifts = _norm_pairs(h.get("hero_destiny_gift"))
                awk_gifts = _norm_pairs(h.get("awake_gift"))
                gold_gifts = _norm_pairs(h.get("gold_gift"))
                for _, gid in ev_gifts + dest_gifts + awk_gifts + gold_gifts:
                    referenced_gifts.add(gid)

                u_hero = _extract_union_ids(h.get("union_hero_id"))
                u_arm = _extract_union_ids(h.get("union_arm_id"))
                u_god = _extract_union_ids(h.get("union_godarm_id"))
                u_all = ",".join(str(u) for u in (u_hero + u_arm + u_god))

                lines.append(
                    "\t".join([
                        str(htid),
                        str(atk_type),
                        str(qual),
                        str(star_lv),
                        str(destiny_group),
                        base_s,
                        grow_s,
                        prog_s,
                        up_base_s,
                        up_grow_s,
                        ",".join(f"{lv}:{gid}" for lv, gid in ev_gifts),
                        ",".join(f"{lv}:{gid}" for lv, gid in dest_gifts),
                        ",".join(f"{rk}:{gid}" for rk, gid in awk_gifts),
                        ",".join(f"{rk}:{gid}" for rk, gid in gold_gifts),
                        u_all,
                    ])
                )

        emit_hero_table("HERO", loader.load_table("hero.db", "hero"))
        emit_hero_table("TM_HERO", loader.load_table("timeMachine_hero.db", "timeMachine_hero"))

        # 2. [HERO_DESTINY]
        h_dest = loader.load_table("hero_destiny.db", "hero_destiny")
        lines.append("[HERO_DESTINY]")
        for did in sorted(h_dest.keys()):
            d = h_dest[did]
            grp = int(d.get("ids") or (did // 10000))
            pos = int(d.get("position") or (did % 100))
            lines.append(
                "\t".join([
                    str(did),
                    str(grp),
                    str(pos),
                    _fmt_pairs(d.get("grow_attrs")),
                    _fmt_pairs(d.get("grow_attrs2")),
                    _fmt_pairs(d.get("grow_basis_attrs")),
                ])
            )

        # 3. [EQUIP] across all equipment tables
        lines.append("[EQUIP]")
        # kind: 1=arm, 2=treasure, 3=jewel, 4=pet, 5=godarm, 6=spirit, 7=godAnimal, 8=topAnimal, 9=hunshi, 10=gem
        equip_specs = [
            (1, "item.db", "item_arm"),
            (2, "item.db", "item_treasure"),
            (3, "item.db", "item_jewel"),
            (4, "item.db", "item_pet"),
            (5, "item.db", "item_godarm"),
            (6, "item.db", "item_spirit"),
            (7, "item.db", "item_godAnimal"),
            (8, "topAnimal.db", "item_topAnimal"),
            (9, "hunshi.db", "item_hunshi"),
            (10, "item.db", "item_gem"),
            (10, "item.db", "item_godarm_gem"),
        ]
        for kind, db_n, tbl_n in equip_specs:
            rows = loader.load_table(db_n, tbl_n)
            for tid in sorted(rows.keys()):
                r = rows[tid]
                sub_type = int(r.get("type") or r.get("gem_type") or 0)
                qual = int(r.get("quality") or 1)
                base_s = _fmt_pairs(r.get("base_ids") if kind != 10 else r.get("attr"))
                grow_s = _fmt_pairs(r.get("grow_ids") if kind != 5 else r.get("upgrade_add"))
                prog_s = _fmt_pairs(
                    r.get("progress_add")
                    if kind not in (7, 8)
                    else r.get("progress_ids")
                )
                star_s = ""
                if kind == 1:
                    # star_lv_add is array of [affix, val] per star step
                    star_s = _fmt_pairs(r.get("star_lv_add"))
                elif kind in (2, 3):
                    star_s = _fmt_pairs(r.get("star_add"))
                elif kind == 4:
                    star_s = _fmt_pairs(r.get("break_attrs"))
                elif kind in (7, 8):
                    star_s = _fmt_pairs(r.get("star_ids"))
                elif kind == 6:
                    star_s = _fmt_pairs(r.get("progress_per_add"))

                suit_id = int(r.get("suit_id") or 0)
                pg_suit = int(r.get("purpleGoldsuit_base_id") or 0)
                cg_suit = int(r.get("colorGoldsuit_base_id") or 0)
                tg_suit = int(r.get("trayGoldsuit_base_id") or 0)
                gg_suit = int(r.get("gildGoldsuit_base_id") or 0)
                sc = _norm_ints(r.get("suit_confort"))
                sc_grp = sc[0] if len(sc) >= 1 else 0
                sc_lv = sc[1] if len(sc) >= 2 else 0

                str_gifts = _norm_pairs(r.get("strength_gift") if kind != 7 else r.get("gift_id"))
                adv_gifts = _norm_pairs(r.get("topanimal_herogift") if kind == 8 else r.get("advanced_gift"))
                rate_pairs = _norm_pairs(r.get("add_attr_rate")) if kind == 7 else []
                for _, gid in str_gifts + adv_gifts:
                    referenced_gifts.add(gid)

                lines.append(
                    "\t".join([
                        str(tid),
                        str(kind),
                        str(sub_type),
                        str(qual),
                        base_s,
                        grow_s,
                        prog_s,
                        star_s,
                        f"{suit_id},{pg_suit},{cg_suit},{tg_suit},{gg_suit},{sc_grp},{sc_lv}",
                        ",".join(f"{lv}:{gid}" for lv, gid in str_gifts),
                        ",".join(f"{lv}:{gid}" for lv, gid in adv_gifts),
                        ",".join(f"{lv}:{rt}" for lv, rt in rate_pairs),
                    ])
                )

        # 4. [SUIT]
        suits = loader.load_table("suit.db", "suit")
        lines.append("[SUIT]")
        for sid in sorted(suits.keys()):
            s = suits[sid]
            qual = int(s.get("quality") or 0)
            locks = _fmt_ints(s.get("lock_num"))
            a1 = _fmt_pairs(s.get("astAttr1"))
            a2 = _fmt_pairs(s.get("astAttr2"))
            a3 = _fmt_pairs(s.get("astAttr3"))
            a4 = _fmt_pairs(s.get("astAttr4"))
            lines.append("\t".join([str(sid), str(qual), locks, a1, a2, a3, a4]))

        # 5. [UNION]
        unions = loader.load_table("hero_union.db", "hero_union")
        lines.append("[UNION]")
        for uid in sorted(unions.keys()):
            u = unions[uid]
            utype = int(u.get("type") or 1)
            use_ids = _fmt_ints(u.get("use_ids"))
            attrs = _fmt_pairs(u.get("attributes"))
            if use_ids and attrs:
                lines.append(f"{uid}\t{utype}\t{use_ids}\t{attrs}")

        # 6. [FASHION]
        fashions = loader.load_table("fashion.db", "fashion")
        lines.append("[FASHION]")
        for fid in sorted(fashions.keys()):
            f = fashions[fid]
            qual = int(f.get("quality") or 1)
            base_s = _fmt_pairs(f.get("base_attr"))
            grow_s = _fmt_pairs(f.get("grow_attr"))
            fgifts = _norm_pairs(f.get("strength_gift"))
            for _, gid in fgifts:
                referenced_gifts.add(gid)
            if base_s or grow_s or fgifts:
                lines.append(
                    "\t".join([
                        str(fid),
                        str(qual),
                        base_s,
                        grow_s,
                        ",".join(f"{lv}:{gid}" for lv, gid in fgifts),
                    ])
                )

        # 7. [DRESS_HERO]
        dheroes = loader.load_table("dress_hero.db", "dress_hero")
        lines.append("[DRESS_HERO]")
        for did in sorted(dheroes.keys()):
            d = dheroes[did]
            base_s = _fmt_pairs(d.get("base_attr"))
            per_s = _fmt_pairs(d.get("dress_per_attr"))
            if base_s or per_s:
                lines.append(f"{did}\t{base_s}\t{per_s}")

        # 8. [DESTINY_NODE] (Astrolabe)
        dnodes = loader.load_table("destiny.db", "destiny")
        lines.append("[DESTINY_NODE]")
        for nid in sorted(dnodes.keys()):
            base_s = _fmt_pairs(dnodes[nid].get("base_attr"))
            if base_s:
                lines.append(f"{nid}\t{base_s}")

        # 9. [BUDDY] & [BUDDY_UPGRADE]
        buddies = loader.load_table("buddy.db", "buddy")
        lines.append("[BUDDY]")
        for bid in sorted(buddies.keys()):
            b = buddies[bid]
            lines.append(
                "\t".join([
                    str(bid),
                    _fmt_pairs(b.get("attr_plus_pencent")),
                    _fmt_ints(b.get("buddy_upgrade_consume")),
                ])
            )
        b_up = loader.load_table("buddy.db", "buddy_upgrade")
        lines.append("[BUDDY_UPGRADE]")
        for uid in sorted(b_up.keys()):
            u = b_up[uid]
            lines.append(f"{uid}\t{int(u.get('lv') or 1)}\t{_fmt_pairs(u.get('attr_plus_pencent'))}")

        # 10. [LV_UP_MASTER] (rows 1..=6 for arm/treasure reinforce/progress/red resonance)
        lvm = loader.load_table("lv_up_master.db", "lv_up_master")
        lines.append("[LV_UP_MASTER]")
        for mid in [1, 2, 3, 4]:
            if mid in lvm:
                row = lvm[mid]
                open_lvs = _norm_ints(row.get("open_lv"))
                tier_strs = []
                for idx, req_lv in enumerate(open_lvs, start=1):
                    ap = _fmt_pairs(row.get(f"attr_{idx}"))
                    if ap:
                        tier_strs.append(f"{req_lv}@{'|'.join(ap.split(','))}")
                lines.append(f"{mid}\t{';'.join(tier_strs)}")

        # 11. [HEROGIFT] (only referenced gifts or gifts with non-empty stats)
        gifts = loader.load_table("herogift.db", "herogift")
        lines.append("[HEROGIFT]")
        for gid in sorted(referenced_gifts):
            g = gifts.get(gid)
            if not g:
                continue
            attri_s = _fmt_pairs(g.get("attri_ids"))
            all_type = int(g.get("add_all_attri_type") or 0)
            all_s = _fmt_pairs(g.get("add_all_attri"))
            if attri_s or all_s:
                lines.append(f"{gid}\t{attri_s}\t{all_type}\t{all_s}")

        return "\n".join(lines) + "\n"
    finally:
        loader.close()


def filter_qa_test_raffle(raffle_tsv: str) -> tuple[str, int]:
    lines = raffle_tsv.splitlines()
    if not lines:
        return raffle_tsv, 0
    out = [lines[0]]
    dropped = 0
    for line in lines[1:]:
        parts = line.split("\t")
        if len(parts) >= 2 and parts[1].isdigit() and int(parts[1]) in QA_TEST_HERO_HTIDS:
            dropped += 1
            continue
        out.append(line)
    return "\n".join(out) + "\n", dropped


def collect_live_monster_ids(sections: dict[str, str]) -> set[int]:
    live: set[int] = set()
    sm = RELAY_DIR / "crates/gserver-gameplay/src/data/stage_monsters.tsv"
    if sm.exists():
        for line in sm.read_text(encoding="utf-8").splitlines():
            parts = line.split("\t")
            if len(parts) >= 2:
                live.update(int(t.split(":")[0]) for t in parts[1].split(",") if ":" in t)
    for key, col in (("authentic_discover.tsv", 6), ("authentic_modes.tsv", 3)):
        for line in sections[key].splitlines()[1:]:
            ps = line.split("\t")
            if len(ps) > col:
                live.update(int(t.split(":")[0]) for t in ps[col].split(",") if ":" in t)
    sec = ""
    for raw in sections["m3_tables.tsv"].splitlines():
        s = raw.strip()
        if s.startswith("[") and s.endswith("]"):
            sec = s[1:-1]
        elif sec == "STAGE_EXTRA_MONSTERS" and "\t" in s:
            live.update(int(x) for x in s.split("\t")[1].split(",") if x.isdigit())
    for rs in RELAY_DIR.glob("crates/**/*.rs"):
        for tok in re.findall(r"\b\d[\d_]*\b", rs.read_text(encoding="utf-8")):
            v = int(tok.replace("_", ""))
            if v >= 100_000:
                live.add(v)
    return live


def prune_m3_monsters(m3_text: str, live: set[int]) -> tuple[str, int, int]:
    out, sec, kept, dropped = [], "", 0, 0
    for raw in m3_text.splitlines():
        s = raw.strip()
        if s.startswith("[") and s.endswith("]"):
            sec = s[1:-1]
            out.append(s)
        elif sec == "MONSTER_SKILL_INDEX" and "\t" in s:
            mid = int(s.split("\t", 1)[0])
            if mid in live:
                out.append(s)
                kept += 1
            else:
                dropped += 1
        else:
            out.append(raw)
    return "\n".join(out) + "\n", kept, dropped


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def emit_chunks(items: list[str], per_line: int) -> list[str]:
    return ["    " + " ".join(items[i : i + per_line]) for i in range(0, len(items), per_line)]


def generate_compact_consts(curated_json: str) -> str:
    c = json.loads(curated_json)
    g = c["global_defaults"]
    lines = [
        "//! Compact authentic GServer (`vnsg2`) static constants (generated by `tools/pack_db_snapshot.py`).",
        "#![allow(clippy::too_many_arguments)]",
        "use crate::templates::{",
        "    BagLimitTemplate, GearSuitTemplate, HeroTemplate, ItemCategory::{self, *}, ItemTemplate,",
        "    Kingdom::{self, *}, LevelExpCurveTemplate, ProtagonistTemplate, TownTemplate,",
        "};",
        f"pub const GLOBAL_STAMINA_LIMIT: u32 = {g['stamina_limit']};",
        f"pub const GLOBAL_ENERGY_LIMIT: u32 = {g['energy_limit']};",
        f"pub const CURRENT_VERSION_LEVEL_LIMIT: u32 = {g['current_version_lv_limit']};",
        f"pub const DEFAULT_STARTER_TOWN_ID: u32 = {g['default_town_id']};",
        f"pub const LUOYANG_TOWN_ID: u32 = {g['luoyang_town_id']};",
        "const fn pr(utid:u32,starter_htid:u32,name_vi:&'static str,name_en:&'static str,sex:u8,career:u8,hero_index_create_ui:u8,spine_res_id:u32,motion_id:&'static str,head_icon:&'static str,body_image:&'static str,init_quality:u8,qualification:u16,exp_curve_id:u32,destiny_treasure_id:u32,quality_htids:&'static [u32],com_atk:u32,angry_atk:u32)->ProtagonistTemplate{ProtagonistTemplate{utid,starter_htid,name_vi,name_en,sex,career,hero_index_create_ui,spine_res_id,motion_id,head_icon,body_image,init_quality,qualification,exp_curve_id,destiny_treasure_id,quality_htids,com_atk,angry_atk}}",
        "const fn hr(htid:u32,name_vi:&'static str,name_en:&'static str,kingdom:Kingdom,sex:u8,career:u8,init_quality:u8,qualification:u16,exp_curve_id:u32,fragment_tid:u32,fragment_count:u16,motion_id:&'static str,awakened_htid:u32,red_evolved_htid:u32,gold_htid:u32,dark_gold_htid:u32,purple_gold_htid:u32,color_gold_htid:u32,com_atk:u32,angry_atk:u32)->HeroTemplate{HeroTemplate{htid,name_vi,name_en,kingdom,sex,career,init_quality,qualification,exp_curve_id,fragment_tid,fragment_count,motion_id,awakened_htid,red_evolved_htid,gold_htid,dark_gold_htid,purple_gold_htid,color_gold_htid,com_atk,angry_atk}}",
        "const fn it(item_tid:u32,category:ItemCategory,db_table:&'static str,name_vi:&'static str,name_en:&'static str,quality:u8,stack_limit:u32,desc_vi:&'static str)->ItemTemplate{ItemTemplate{item_tid,category,db_table,name_vi,name_en,quality,stack_limit,desc_vi}}",
        "const fn gs(suit_id:u32,name_vi:&'static str,quality:u8,max_lock:u8,suit_items:&'static [u32])->GearSuitTemplate{GearSuitTemplate{suit_id,name_vi,quality,max_lock,suit_items}}",
        "const fn tw(town_id:u32,name_vi:&'static str,town_type:u8,born_x:i32,born_y:i32,in_level:u32,see_number:u32,call_number:u32,min_x:i32,max_x:i32,min_y:i32,max_y:i32,npc_ids:&'static [u32])->TownTemplate{TownTemplate{town_id,name_vi,town_type,born_x,born_y,in_level,see_number,call_number,min_x,max_x,min_y,max_y,npc_ids}}",
        "const fn bg(bag_id:u32,name_vi:&'static str,db_names:&'static [&'static str],bag_type:u8,base_capacity:u32,buy_storage_limit:u32,buy_storage_step:u32)->BagLimitTemplate{BagLimitTemplate{bag_id,name_vi,db_names,bag_type,base_capacity,buy_storage_limit,buy_storage_step}}",
        "const fn ec(curve_id:u32,name_vi:&'static str,max_level:u32,exp_by_index:[u64;231])->LevelExpCurveTemplate{LevelExpCurveTemplate{curve_id,name_vi,max_level,exp_by_index}}",
    ]
    prots = [
        f"pr({p['utid']},{p['starter_htid']},{q(p['name_vi'])},{q(p['name_en'])},{p['sex']},{p['career']},{p['hero_index_create_ui']},{p['spine_res_id']},{q(p['motion_id'])},{q(p['head_icon'])},{q(p['body_image'])},{p['init_quality']},{p['qualification']},{p['exp_curve_id']},{p['destiny_treasure_id']},&[{','.join(map(str,p['quality_htids']))}],{p['com_atk']},{p['angry_atk']}),"
        for p in c["protagonists"]
    ]
    heroes = [
        f"hr({h['htid']},{q(h['name_vi'])},{q(h['name_en'])},{KINGDOMS[h['country']]},{h['sex']},{h['career']},{h['init_quality']},{h['qualification']},{h['exp_curve_id']},{h['fragment_tid']},{h['fragment_count']},{q(h['motion_id'])},{h['awakened_htid']},{h['red_evolved_htid']},{h['gold_htid']},{h['dark_gold_htid']},{h['purple_gold_htid']},{h['color_gold_htid']},{h['com_atk']},{h['angry_atk']}),"
        for h in c["heroes"]
    ]
    items = [
        f"it({x['item_tid']},{ITEM_CATS[x['category']]},{q(x['db_table'])},{q(x['name_vi'])},{q(x['name_en'])},{x['quality']},{x['stack_limit']},{q(x['desc_vi'])}),"
        for x in c["items"]
    ]
    suits = [
        f"gs({s['suit_id']},{q(s['name_vi'])},{s['quality']},{s['max_lock']},&[{','.join(map(str,s['suit_items']))}]),"
        for s in c["suits"]
    ]
    towns = [
        f"tw({t['town_id']},{q(t['name_vi'])},{t['town_type']},{t['born_x']},{t['born_y']},{t['in_level']},{t['see_number']},{t['call_number']},{t['min_x']},{t['max_x']},{t['min_y']},{t['max_y']},&[{','.join(map(str,t['npc_ids']))}]),"
        for t in c["towns"]
    ]
    bags = [
        f"bg({b['bag_id']},{q(b['name_vi'])},&[{','.join(q(d) for d in b['db_names'])}],{b['bag_type']},{b['base_capacity']},{b['buy_storage_limit']},{b['buy_storage_step']}),"
        for b in c["bags"]
    ]
    curves = [
        f"ec({e['curve_id']},{q(e['name_vi'])},{e['max_level']},[{','.join(map(str,e['exp_by_index']))}]),"
        for e in c["level_exp_curves"]
    ]
    for decl, entries, width in [
        ("pub const PROTAGONISTS: &[ProtagonistTemplate] = &[", prots, 1),
        ("pub const HEROES: &[HeroTemplate] = &[", heroes, 4),
        ("pub const ITEMS: &[ItemTemplate] = &[", items, 5),
        ("pub const GEAR_SUITS: &[GearSuitTemplate] = &[", suits, 6),
        ("pub const TOWNS: &[TownTemplate] = &[", towns, 2),
        ("pub const BAG_LIMITS: &[BagLimitTemplate] = &[", bags, 5),
        ("pub const LEVEL_EXP_CURVES: &[LevelExpCurveTemplate] = &[", curves, 1),
    ]:
        lines.extend(["#[rustfmt::skip]", decl, *emit_chunks(entries, width), "];"])
    return "\n".join(lines) + "\n"


def pack_sections(sections: dict[str, str]) -> bytes:
    toc, chunks, offset = [], [], 0
    for name, _ in SECTION_FILES:
        body = sections[name].encode("utf-8")
        toc.append(f"{name} {offset} {len(body)}")
        chunks.append(body)
        offset += len(body)
    payload = ("\n".join(toc) + "\0").encode("utf-8") + b"".join(chunks)
    return zlib.compress(payload, level=9)


def unpack_snapshot(blob: bytes) -> dict[str, str]:
    raw = zlib.decompress(blob).decode("utf-8")
    toc, body = raw.split("\0", 1)
    body_b = body.encode("utf-8")
    out: dict[str, str] = {}
    for line in toc.splitlines():
        name, off, ln = line.split(" ")
        out[name] = body_b[int(off) : int(off) + int(ln)].decode("utf-8")
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description="Pack or verify gserver_tables.bin.z snapshot.")
    ap.add_argument("--verify", action="store_true", help="Verify existing gserver_tables.bin.z")
    ap.add_argument("--pak", type=Path, default=DEFAULT_PAK_PATH, help="Path to omg3q_assets.pak")
    args = ap.parse_args()
    if args.verify:
        secs = unpack_snapshot(SNAPSHOT_PATH.read_bytes())
        assert len(secs) == len(SECTION_FILES), f"expected {len(SECTION_FILES)} sections, got {len(secs)}"
        print(f"Verified {SNAPSHOT_PATH.name}: {len(secs)} sections, {SNAPSHOT_PATH.stat().st_size:,} B")
        return 0

    existing = unpack_snapshot(SNAPSHOT_PATH.read_bytes()) if SNAPSHOT_PATH.exists() else {}
    sections: dict[str, str] = {}
    for name, rel in SECTION_FILES:
        disk_path = CRATE_DIR / rel
        if disk_path.exists():
            sections[name] = disk_path.read_text(encoding="utf-8")
        elif name in existing:
            sections[name] = existing[name]

    if args.pak.exists():
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        sections["authentic_combat_stats.tsv"] = extract_authentic_combat_stats(args.pak)
    elif "authentic_combat_stats.tsv" not in sections:
        raise FileNotFoundError(f"Missing both {args.pak} and embedded authentic_combat_stats.tsv")

    sections["authentic_raffle.tsv"], dropped_qa = filter_qa_test_raffle(sections["authentic_raffle.tsv"])
    live = collect_live_monster_ids(sections)
    sections["m3_tables.tsv"], kept, dropped = prune_m3_monsters(sections["m3_tables.tsv"], live)
    SNAPSHOT_PATH.parent.mkdir(parents=True, exist_ok=True)
    blob = pack_sections(sections)
    SNAPSHOT_PATH.write_bytes(blob)
    consts_rs = generate_compact_consts(sections["curated_templates.json"])
    (CRATE_DIR / "src/generated_consts.rs").write_text(consts_rs, encoding="utf-8")
    print(
        f"Packed {SNAPSHOT_PATH.name} ({len(blob):,} B); combat_stats={len(sections['authentic_combat_stats.tsv']):,} B; "
        f"qa_raffle_dropped={dropped_qa}; monsters kept={kept}, dropped={dropped}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
