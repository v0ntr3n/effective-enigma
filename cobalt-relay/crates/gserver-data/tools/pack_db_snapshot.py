#!/usr/bin/env python3
"""
Unified GServer (`vnsg2`) database snapshot packer & compact `generated_consts.rs` generator.
Consolidates `generate_authentic_db.py`, `generate_hero_skills.py`, `generate_m3_tables.py`,
and extracts authentic combat stat & monster/stage tables (`authentic_combat_stats.tsv`) from `omg3q_assets.pak`:
  - Packs all 47,921 valid `monster.db` + `monster_tmpl` rows (including 241 `u64` IDs > `u32::MAX`),
    applying BabelTower 3-tuple split, PassCity null-tuple skip, ordered duplicate affix override,
    `herogift.db` (`gift_type == 1`) inheritance, and dynamic monster tagging (`Rebel`/`Devil`/`Soaring`).
  - Packs 4-tier Time Machine (`timeMachine_strongh`) & Mainline (`copy.db` / `babelTower.db`) stage monsters,
    `combat` / `recommend_fc` gate powers, `dota_one_key_pass_per`, `skill.db` channels, and `devil`/`soaring` scales.
  - Rebuilds `MONSTER_SKILL_PAIRS` and `MONSTER_SKILL_INDEX` across all 47,921 valid monsters.
  - Purges internal QA test heroes (`htid == 518` and `905..=909`) from `authentic_raffle.tsv`.
  - Extracts DB-authentic 4-layer hero/equipment/destiny/suit/union/fashion/buddy stat tables.
  - Packs all 15 embedded tables/JSON into zlib-compressed `src/data/gserver_tables.bin.z`.
  - Emits compact zero-allocation `src/generated_consts.rs` from `curated_templates.json`.
"""
from __future__ import annotations

import argparse
import ctypes
import json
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
TEAM_GRID_POS_MAP = {3: 0, 6: 1, 9: 2, 2: 3, 5: 4, 8: 5, 1: 0, 4: 1, 7: 2}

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
                for sub in elem[1:]:
                    if isinstance(sub, int) and sub > 0:
                        out.append(sub)
    return out


def _extract_strongh_tids(raw_team_id: Any) -> list[int]:
    if not raw_team_id:
        return []
    if isinstance(raw_team_id, int):
        return [raw_team_id] if raw_team_id > 0 else []
    out: list[int] = []
    if isinstance(raw_team_id, list):
        if len(raw_team_id) == 2 and isinstance(raw_team_id[0], int) and isinstance(raw_team_id[1], int) and raw_team_id[0] <= 10 and raw_team_id[1] >= 100:
            return [raw_team_id[1]]
        for elem in raw_team_id:
            if isinstance(elem, list) and len(elem) >= 2 and isinstance(elem[1], int) and elem[1] > 0:
                out.append(elem[1])
            elif isinstance(elem, int) and elem > 0:
                out.append(elem)
    return out


def _resolve_team_db_row(tid: int, team_tbl: dict[int, dict[str, Any]], valid_monsters: set[int]) -> list[tuple[int, int]]:
    tr = team_tbl.get(tid)
    if not tr:
        return []
    mons: list[tuple[int, int]] = []
    for pair in (tr.get("monsters") or []):
        if isinstance(pair, list) and len(pair) >= 2 and isinstance(pair[0], int) and isinstance(pair[1], int):
            mid = pair[0]
            if mid != 20000000 and mid in valid_monsters:
                mons.append((mid, TEAM_GRID_POS_MAP.get(pair[1], 0)))
    if mons:
        return mons
    for idx, om in enumerate(_norm_ints(tr.get("other_monsters"))[:6]):
        if om != 20000000 and om in valid_monsters:
            mons.append((om, idx))
    return mons


def _eval_monster_attr(attrs: dict[int, int], base_k: int, pct_k: int = 0, fin_k: int = 0) -> int:
    base_v = attrs.get(base_k, 0)
    pct_v = attrs.get(pct_k, 0) if pct_k else 0
    fin_v = attrs.get(fin_k, 0) if fin_k else 0
    if pct_v == 0 and fin_v == 0:
        return base_v
    return int(base_v * (10000 + pct_v) // 10000 + fin_v)


def extract_authentic_combat_and_m3(pak_path: Path, existing_m3_text: str) -> tuple[str, str]:
    loader = KPakDbLoader(pak_path)
    try:
        lines: list[str] = []

        # 1. [COMBAT_MULTI]
        hi = loader.load_table("hero_interface.db", "hero_interface")[1]
        lines.append("[COMBAT_MULTI]")
        for k, w in _norm_pairs(hi.get("combat_multi")):
            lines.append(f"{k}\t{w}")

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

        # 3. [EQUIP]
        lines.append("[EQUIP]")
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
                prog_s = _fmt_pairs(r.get("progress_add") if kind not in (7, 8) else r.get("progress_ids"))
                star_s = ""
                if kind == 1:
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

        # 8. [DESTINY_NODE]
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

        # 10. [LV_UP_MASTER]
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

        # 11. [HEROGIFT]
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

        # 12. [SKILL_CHANNEL] (`skill.db:skill[skill_id].channel`)
        skills = loader.load_table("skill.db", "skill")
        lines.append("[SKILL_CHANNEL]")
        for skid in sorted(skills.keys()):
            ch = int(skills[skid].get("channel") or 1)
            if ch != 1:
                lines.append(f"{skid}\t{ch}")
            else:
                lines.append(f"{skid}\t1")

        # 13. [DOTA_ONE_KEY_PASS] (`current_config.db` & `timeMachine_current_config.db`)
        cc_main = loader.load_table("current_config.db")[1]
        cc_tm = loader.load_table("timeMachine_current_config.db")[1]
        lines.append("[DOTA_ONE_KEY_PASS]")
        for flag, cc_row in [(0, cc_main), (1, cc_tm)]:
            mu = _norm_ints(cc_row.get("match_up"))
            copy_bp = mu[0] if len(mu) >= 1 else 3000
            dota_bp = mu[1] if len(mu) >= 2 else copy_bp
            limit_layer = int(cc_row.get("match_up_limit") or 0)
            lines.append(f"{flag}\t{dota_bp}\t{copy_bp}\t{limit_layer}")

        # 14. [DEVIL_SOARING_SCALE] (`devil.db:devil_copy` & `soaring.db:soaring_copy`)
        devil_copies = loader.load_table("devil.db", "devil_copy")
        soaring_copies = loader.load_table("soaring.db", "soaring_copy")
        lines.append("[DEVIL_SOARING_SCALE]")
        for is_soar, tbl in [(0, devil_copies), (1, soaring_copies)]:
            for cid in sorted(tbl.keys()):
                row = tbl[cid]
                ba_s = _fmt_pairs(row.get("base_attrs"))
                fr = _norm_ints(row.get("Fighting_range"))
                if len(fr) >= 2:
                    fr_pct = (fr[0] + fr[1]) // 2
                elif len(fr) == 1:
                    fr_pct = fr[0]
                else:
                    fr_pct = 0
                lines.append(f"{is_soar}\t{cid}\t{fr_pct}\t{ba_s}")

        # 15. [MONSTER] (`monster.db`: 47,922 `monster` - 1 dummy `20000000` = 47,921 records + 1,991 `monster_tmpl`)
        monsters = loader.load_table("monster.db", "monster")
        monster_tmpls = loader.load_table("monster.db", "monster_tmpl")
        team_tbl = loader.load_table("team.db", "team")
        sh_main = loader.load_table("copy.db", "strongh")
        sh_tm = loader.load_table("timeMachine_copy.db", "timeMachine_strongh")

        valid_monster_ids = {mid for mid in monsters.keys() if mid != 20000000}

        # Derive monster display level from `team.db:show_level` / strongh `show_lv` when available
        monster_level_hint: dict[int, int] = {}
        for tr in team_tbl.values():
            slv = int(tr.get("show_level") or 0)
            if slv > 0:
                for pair in (tr.get("monsters") or []):
                    if isinstance(pair, list) and pair and isinstance(pair[0], int):
                        monster_level_hint[pair[0]] = slv

        # Build 4-tier Time Machine (`is_tm = 1`) and Mainline (`is_tm = 0`) stage resolutions
        tm_stages: dict[int, tuple[int, list[tuple[int, int]]]] = {}
        for sid in sorted(sh_tm.keys()):
            r = sh_tm[sid]
            cp = int(r.get("combat") or r.get("recommend_fc") or 0)
            slv = int(r.get("show_lv") or r.get("level_require") or 1)
            mons: list[tuple[int, int]] = []
            # Tier (1): TM Dota Normal Floors 121..=310 (`strongh_id` 10121..=10310)
            if 10121 <= sid <= 10310:
                floor = sid - 10000
                prefix = 381300 + (floor - 120)
                for slot in range(1, 7):
                    mid = prefix * 100 + 10 + slot
                    if mid in valid_monster_ids:
                        mons.append((mid, slot - 1))
            # Tier (2): TM Dota Purgatory Floors 1..=26 (`strongh_id` 30001..=30026)
            elif 30001 <= sid <= 30026:
                floor = sid - 30000
                for slot in range(1, 7):
                    mid = 30_000_000 + (floor - 1) * 6 + slot
                    if mid in valid_monster_ids:
                        mons.append((mid, slot - 1))
            else:
                # Tier (3): Direct `team_id * 10 + slot` in `monster.db` (NEVER query `team.db` first for TM!)
                tids = _extract_strongh_tids(r.get("team_id"))
                for tid in tids:
                    direct = [(tid * 10 + slot, slot - 1) for slot in range(1, 7) if (tid * 10 + slot) in valid_monster_ids]
                    if direct:
                        mons = direct
                        break
                # Tier (4): Fallback to `team.db[tid]` (679 TM Elite Copy waves `200101..`)
                if not mons:
                    for tid in tids:
                        t_mons = _resolve_team_db_row(tid, team_tbl, valid_monster_ids)
                        if t_mons:
                            mons = t_mons
                            break
            for mid, _ in mons:
                if mid not in monster_level_hint and slv > 0:
                    monster_level_hint[mid] = slv
            if mons or cp > 0:
                tm_stages[sid] = (cp, mons)

        dsh_tm = loader.load_table("timeMachine_copy_small.db", "timeMachine_daily_strongh")
        for dsid in sorted(dsh_tm.keys()):
            if dsid not in tm_stages:
                target_sid = int(dsh_tm[dsid].get("strongh_id") or 0)
                if target_sid in tm_stages:
                    tm_stages[dsid] = tm_stages[target_sid]

        main_stages: dict[int, tuple[int, list[tuple[int, int]]]] = {}
        for sid in sorted(sh_main.keys()):
            r = sh_main[sid]
            cp = int(r.get("combat") or r.get("recommend_fc") or 0)
            slv = int(r.get("show_lv") or r.get("level_require") or 1)
            mons = []
            tids = _extract_strongh_tids(r.get("team_id"))
            for tid in tids:
                t_mons = _resolve_team_db_row(tid, team_tbl, valid_monster_ids)
                if t_mons:
                    mons = t_mons
                    break
            if not mons:
                for tid in tids:
                    direct = [(tid * 10 + slot, slot - 1) for slot in range(1, 7) if (tid * 10 + slot) in valid_monster_ids]
                    if direct:
                        mons = direct
                        break
            for mid, _ in mons:
                if mid not in monster_level_hint and slv > 0:
                    monster_level_hint[mid] = slv
            if mons or cp > 0:
                main_stages[sid] = (cp, mons)

        dsh_main = loader.load_table("copy_small.db", "daily_strongh")
        for dsid in sorted(dsh_main.keys()):
            if dsid not in main_stages:
                target_sid = int(dsh_main[dsid].get("strongh_id") or 0)
                if target_sid in main_stages:
                    main_stages[dsid] = main_stages[target_sid]

        babel_cfg = loader.load_table("babelTower.db", "babelTower_config")
        for floor in sorted(babel_cfg.keys()):
            if floor not in main_stages:
                b_row = babel_cfg[floor]
                b_cp = int(b_row.get("pve_fight") or 0)
                b_mons: list[tuple[int, int]] = []
                for tid in _norm_ints(b_row.get("team_id")):
                    b_mons = _resolve_team_db_row(tid, team_tbl, valid_monster_ids)
                    if b_mons:
                        break
                if b_mons or b_cp > 0:
                    main_stages[floor] = (b_cp, b_mons)

        lines.append("[STAGE_MONSTERS]")
        for is_tm_flag, st_map in [(0, main_stages), (1, tm_stages)]:
            for sid in sorted(st_map.keys()):
                cp, mons = st_map[sid]
                mons_s = ",".join(f"{mid}:{pos}" for mid, pos in mons)
                lines.append(f"{is_tm_flag}\t{sid}\t{cp}\t{mons_s}")

        # Pack all 47,921 valid `monster.db` records + rebuild complete M3 monster skill tables
        lines.append("[MONSTER]")
        skill_pair_to_idx: dict[tuple[int, int], int] = {}
        skill_pairs_list: list[tuple[int, int]] = []
        monster_skill_index_lines: list[str] = []

        for mid in sorted(valid_monster_ids):
            r = monsters[mid]
            pid = int(r.get("prototype_id") or 0)
            t = monster_tmpls.get(pid, {})

            # Seed canonical defaults, inherit `tmpl.base_attrs`, then override in order with `monster.base_attrs`
            attrs: dict[int, int] = {6: 70, 7: 70, 8: 70, 27: 0, 28: 100, 40: 5000, 42: 5000}
            for tup in (t.get("base_attrs") or []):
                if isinstance(tup, list) and len(tup) == 2 and tup[0] is not None and tup[1] is not None:
                    attrs[int(tup[0])] = int(tup[1])

            for tup in (r.get("base_attrs") or []):
                if not isinstance(tup, list):
                    continue
                # Rule (a): Split 228 merged 3-element tuples in BabelTower (`80000001..80000228`)
                if len(tup) == 3 and tup[0] == 27 and isinstance(tup[1], int) and isinstance(tup[2], int):
                    attrs[27] = tup[1] // 100
                    attrs[34] = tup[2]
                # Rule (b) & (c): Skip `[27, None]` nulls in PassCity (`14010112..`) and override duplicate keys in order
                elif len(tup) == 2 and tup[0] is not None and tup[1] is not None:
                    attrs[int(tup[0])] = int(tup[1])

            com_atk = int(r.get("com_atk") or t.get("com_atk") or 0)
            angry_atk = int(r.get("angry_atk") or t.get("angry_atk") or 0)
            country = int(t.get("country") if t.get("country") is not None else 4)
            career = int(t.get("career") if t.get("career") is not None else 1)
            is_prot = 1 if int(t.get("isProtagonist") or 0) == 1 else 0

            immune: list[int] = []
            for x in _norm_ints(t.get("immune_buff_condition_ids")):
                if x not in immune:
                    immune.append(x)

            raw_passives = r.get("passive_ids") if r.get("passive_ids") else t.get("passive_ids")
            passives: list[int] = []
            for x in _norm_ints(raw_passives):
                if x not in passives:
                    passives.append(x)

            eff_gifts = r.get("gift_ids") if r.get("gift_ids") else (t.get("gift_ids") or [])
            plv_raw = r.get("progress_level") if r.get("progress_level") is not None else t.get("progress_level")
            plv = int(plv_raw or 0)
            for pair in eff_gifts:
                if isinstance(pair, list) and len(pair) >= 2 and isinstance(pair[0], int) and isinstance(pair[1], int):
                    req_lv, gid = pair[0], pair[1]
                    if plv >= req_lv:
                        g = gifts.get(gid)
                        if not g:
                            continue
                        if g.get("gift_type") == 1:
                            for ak, av in _norm_pairs(g.get("attri_ids")):
                                attrs[ak] = attrs.get(ak, 0) + av
                            for ps in _norm_ints(g.get("add_passive_skill")):
                                if ps not in passives:
                                    passives.append(ps)
                        for imm_id in _norm_ints(g.get("immune_id")):
                            if imm_id not in immune:
                                immune.append(imm_id)

            max_hp = _eval_monster_attr(attrs, 1, 11, 111)
            melee_atk = _eval_monster_attr(attrs, 2, 12, 0)
            magic_atk = _eval_monster_attr(attrs, 3, 13, 0)
            pdef = _eval_monster_attr(attrs, 4, 14, 114)
            mdef = _eval_monster_attr(attrs, 5, 15, 115)
            lead = _eval_monster_attr(attrs, 6, 16, 0)
            force = _eval_monster_attr(attrs, 7, 17, 0)
            intellect = _eval_monster_attr(attrs, 8, 18, 0)
            gen_atk = _eval_monster_attr(attrs, 9, 19, 109)
            speed = _eval_monster_attr(attrs, 10, 20, 0)

            # Fold 49/50 (`rageAtk*`) into 138/139 (`newrageAtk*`) and 47/48 (`comAtk*`) into 140/141 (`newcomAtk*`)
            new_rage_dmg = attrs.get(138, 0) + attrs.get(49, 0)
            new_rage_undmg = attrs.get(139, 0) + attrs.get(50, 0)
            new_com_dmg = attrs.get(140, 0) + attrs.get(47, 0)
            new_com_undmg = attrs.get(141, 0) + attrs.get(48, 0)

            c_ch = int((skills.get(com_atk) or {}).get("channel") or 0)
            a_ch = int((skills.get(angry_atk) or {}).get("channel") or 0)
            atk_type = c_ch if c_ch in (1, 2, 3) else (a_ch if a_ch in (1, 2, 3) else (c_ch or a_ch or 1))

            # Rule (d): Tag dynamic placeholder rows (`1`=Rebel, `2`=Devil, `3`=Soaring)
            dyn_kind = 0
            if 16010111 <= mid <= 16480115:
                dyn_kind = 1
            elif 180000101 <= mid <= 180000606:
                dyn_kind = 2
            elif 190000101 <= mid <= 190000606:
                dyn_kind = 3

            lv = monster_level_hint.get(mid, max(1, plv))

            extra_pairs: list[str] = []
            for k, val, def_val in [
                (2, melee_atk, 0),
                (3, magic_atk, 0),
                (10, speed, 0),
                (6, lead, 70),
                (7, force, 70),
                (8, intellect, 70),
                (27, attrs.get(27, 0), 0),
                (28, attrs.get(28, 100), 100),
                (32, attrs.get(32, 0), 0),
                (33, attrs.get(33, 0), 0),
                (34, attrs.get(34, 0) + attrs.get(81, 0), 0),
                (35, attrs.get(35, 0), 0),
                (36, attrs.get(36, 0), 0),
                (37, attrs.get(37, 0), 0),
                (38, attrs.get(38, 0), 0),
                (39, attrs.get(39, 0), 0),
                (40, attrs.get(40, 5000), 5000),
                (42, attrs.get(42, 5000), 5000),
                (51, attrs.get(51, 0), 0),
                (52, attrs.get(52, 0), 0),
                (98, attrs.get(98, 0), 0),
                (99, attrs.get(99, 0), 0),
                (100, attrs.get(100, 0), 0),
                (101, attrs.get(101, 0), 0),
                (126, attrs.get(126, 0), 0),
                (183, attrs.get(183, 0), 0),
                (138, new_rage_dmg, 0),
                (139, new_rage_undmg, 0),
                (140, new_com_dmg, 0),
                (141, new_com_undmg, 0),
            ]:
                if val != def_val:
                    extra_pairs.append(f"{k}:{val}")

            lines.append(
                "\t".join([
                    str(mid),
                    str(pid),
                    str(lv),
                    f"{country},{career},{is_prot},{atk_type},{dyn_kind}",
                    f"{com_atk},{angry_atk}",
                    f"{max_hp},{gen_atk},{pdef},{mdef}",
                    ",".join(extra_pairs),
                    ",".join(str(x) for x in immune),
                    ",".join(str(x) for x in passives),
                ])
            )

            sp = (com_atk if com_atk > 0 else 102, angry_atk if angry_atk > 0 else 101)
            pidx = skill_pair_to_idx.get(sp)
            if pidx is None:
                pidx = len(skill_pairs_list)
                skill_pair_to_idx[sp] = pidx
                skill_pairs_list.append(sp)
            monster_skill_index_lines.append(f"{mid}\t{pidx}")

        # Rebuild `m3_tables.tsv` keeping non-monster sections intact while upgrading
        # `[MONSTER_SKILL_PAIRS]` + `[MONSTER_SKILL_INDEX]` to cover all 47,921 valid `u64` monsters!
        m3_out: list[str] = ["[MONSTER_SKILL_PAIRS]"]
        for ca, aa in skill_pairs_list:
            m3_out.append(f"{ca}\t{aa}")
        m3_out.append("[MONSTER_SKILL_INDEX]")
        m3_out.extend(monster_skill_index_lines)

        cur_sec = ""
        for raw_line in existing_m3_text.splitlines():
            s = raw_line.strip()
            if s.startswith("[") and s.endswith("]"):
                cur_sec = s[1:-1]
                if cur_sec not in ("MONSTER_SKILL_PAIRS", "MONSTER_SKILL_INDEX"):
                    m3_out.append(s)
            elif cur_sec not in ("MONSTER_SKILL_PAIRS", "MONSTER_SKILL_INDEX", ""):
                m3_out.append(raw_line)

        return "\n".join(lines) + "\n", "\n".join(m3_out) + "\n"
    finally:
        loader.close()


def _extract_direct_row_spec(row: dict) -> tuple[str, str] | None:
    def norm_trips(val) -> list[str]:
        out: list[str] = []
        if isinstance(val, list):
            for x in val:
                if isinstance(x, list) and len(x) >= 3:
                    try:
                        pt, tpl, amt = int(x[0]), int(x[1]), int(x[2])
                        if pt > 0 and amt > 0:
                            out.append(f"{pt}|{tpl}|{amt}")
                    except Exception:
                        pass
        return out

    choose_t = norm_trips(row.get("choose"))
    if choose_t:
        return ("C", ",".join(choose_t))
    rew_t = norm_trips(row.get("reward")) + norm_trips(row.get("envelope"))
    if rew_t:
        return ("R", ",".join(rew_t))
    return None


def extract_item_direct_rewards(pak_path: Path, existing_tsv: str) -> str:
    loader = KPakDbLoader(pak_path)
    try:
        main_tbl = loader.load_table("item.db", "item_direct")
        tm_tbl = loader.load_table("timeMachine_item.db", "timeMachine_item_direct")
    finally:
        loader.close()

    main_map: dict[int, tuple[str, str]] = {}
    for raw_line in existing_tsv.splitlines():
        s = raw_line.strip()
        if not s or s.startswith("TM:"):
            continue
        parts = s.split("\t")
        if len(parts) >= 3 and parts[0].isdigit():
            main_map[int(parts[0])] = (parts[1], parts[2])

    for tid, row in main_tbl.items():
        spec = _extract_direct_row_spec(row)
        if spec is not None:
            main_map[int(tid)] = spec

    tm_overrides: dict[int, tuple[str, str]] = {}
    for tid, row in tm_tbl.items():
        spec = _extract_direct_row_spec(row)
        if spec is not None and main_map.get(int(tid)) != spec:
            tm_overrides[int(tid)] = spec

    lines: list[str] = []
    for tid in sorted(main_map.keys()):
        kind, trips = main_map[tid]
        lines.append(f"{tid}\t{kind}\t{trips}")
    for tid in sorted(tm_overrides.keys()):
        kind, trips = tm_overrides[tid]
        lines.append(f"TM:{tid}\t{kind}\t{trips}")
    return "\n".join(lines) + "\n"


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


def _kdbx_fnv1a64(s: str) -> int:
    h = 14695981039346656037
    for b in s.encode("utf-8"):
        h ^= b
        h = (h * 1099511628211) & 0xFFFFFFFFFFFFFFFF
    return 1 if h == 0 else h


def pack_kdbx_mmap(sections: dict[str, str]) -> bytes:
    """Packs sections into flat zero-GC binary indexed KDBX100 mmap image matching KestrelDbMmapReader.h."""
    entries = sorted(sections.items())
    bucket_count = 1
    while bucket_count < max(16, len(entries) * 2):
        bucket_count <<= 1
    header_size = 48
    buckets_offset = header_size
    blob_offset = buckets_offset + bucket_count * 32
    blob = bytearray()
    buckets: list[tuple[int, int, int, int, int]] = [(0, 0, 0, 0, 0)] * bucket_count
    mask = bucket_count - 1
    for name, body_str in entries:
        name_b = name.encode("utf-8")
        body_b = body_str.encode("utf-8")
        name_off = blob_offset + len(blob)
        blob.extend(name_b)
        data_off = blob_offset + len(blob)
        blob.extend(body_b)
        h = _kdbx_fnv1a64(name)
        idx = h & mask
        while buckets[idx][0] != 0:
            idx = (idx + 1) & mask
        buckets[idx] = (h, name_off, len(name_b), data_off, len(body_b))
    total_bytes = blob_offset + len(blob)
    header = struct.pack(
        "<8sIIIIQQQ",
        b"KDBX100\x00",
        1,
        bucket_count,
        len(entries),
        0,
        buckets_offset,
        blob_offset,
        total_bytes,
    )
    bucket_bytes = b"".join(struct.pack("<QIIQQ", *b) for b in buckets)
    return header + bucket_bytes + bytes(blob)


def main() -> int:
    ap = argparse.ArgumentParser(description="Pack or verify gserver_tables.bin.z snapshot.")
    ap.add_argument("--verify", action="store_true", help="Verify existing gserver_tables.bin.z")
    ap.add_argument("--emit-kdbx", type=Path, default=None, help="Emit zero-GC KDBX100 mmap DB snapshot")
    ap.add_argument("--pak", type=Path, default=DEFAULT_PAK_PATH, help="Path to omg3q_assets.pak")
    args = ap.parse_args()
    if args.verify:
        secs = unpack_snapshot(SNAPSHOT_PATH.read_bytes())
        assert len(secs) == len(SECTION_FILES), f"expected {len(SECTION_FILES)} sections, got {len(secs)}"
        print(f"Verified {SNAPSHOT_PATH.name}: {len(secs)} sections, {SNAPSHOT_PATH.stat().st_size:,} B")
        if args.emit_kdbx is not None:
            kdbx = pack_kdbx_mmap(secs)
            args.emit_kdbx.parent.mkdir(parents=True, exist_ok=True)
            args.emit_kdbx.write_bytes(kdbx)
            print(f"Emitted KDBX100 zero-GC mmap snapshot: {args.emit_kdbx} ({len(kdbx):,} B)")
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
        sections["authentic_combat_stats.tsv"], sections["m3_tables.tsv"] = extract_authentic_combat_and_m3(
            args.pak,
            sections["m3_tables.tsv"],
        )
        sections["item_direct_rewards.tsv"] = extract_item_direct_rewards(
            args.pak,
            sections.get("item_direct_rewards.tsv", ""),
        )
    elif "authentic_combat_stats.tsv" not in sections:
        raise FileNotFoundError(f"Missing both {args.pak} and embedded authentic_combat_stats.tsv")

    sections["authentic_raffle.tsv"], dropped_qa = filter_qa_test_raffle(sections["authentic_raffle.tsv"])
    SNAPSHOT_PATH.parent.mkdir(parents=True, exist_ok=True)
    blob = pack_sections(sections)
    SNAPSHOT_PATH.write_bytes(blob)
    consts_rs = generate_compact_consts(sections["curated_templates.json"])
    (CRATE_DIR / "src/generated_consts.rs").write_text(consts_rs, encoding="utf-8")
    print(
        f"Packed {SNAPSHOT_PATH.name} ({len(blob):,} B); combat_stats={len(sections['authentic_combat_stats.tsv']):,} B; "
        f"m3_tables={len(sections['m3_tables.tsv']):,} B; qa_raffle_dropped={dropped_qa}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
