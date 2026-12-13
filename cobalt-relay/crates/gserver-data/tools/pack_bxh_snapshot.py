#!/usr/bin/env python3
"""Sanitize & zlib-compress official VNG BXH snapshot into gserver-data.

Usage:
    python pack_bxh_snapshot.py [input_json] [output_zlib] [db_dir]

Applies full local client DB clamping (`fashion.db`, `dress_hero.db`, `hero.db`,
`copy.db`, `avatar_box.db`, `player_title.db`, `bingShu.db`, `bingfu.db`, `job.db`),
strips unsupported companion progression keys (`color_gold_*` / `nirvana_gold_*`),
normalizes non-UTM emojis/glyphs in names, scrubs account PII, and strips captured
`"self"` entries so the server injects the caller's live profile dynamically.
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import pathlib
import re
import sqlite3
import sys
import unicodedata
import zlib
from typing import Any

DEFAULT_IN = pathlib.Path(r"D:\AI\OMG3Q\gserver\official_bxh_snapshot.json")
DEFAULT_OUT = (
    pathlib.Path(__file__).resolve().parent.parent
    / "src"
    / "data"
    / "official_bxh.json.zlib"
)
DEFAULT_DB_DIR = pathlib.Path(r"D:\AI\OMG3Q\Resources_Axmol_Converted\Resources\res\database")

NAME_KEYS = frozenset({"uname", "guild_name", "legion_name", "team_name", "server_name", "name"})

UTM_ALLOWED = frozenset(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 _-.[]()!@#&+:,/'"
    "ăâđêôơưĂÂĐÊÔƠƯ"
    "áàảãạắằẳẵặấầẩẫậéèẻẽẹếềểễệíìỉĩịóòỏõọốồổỗộớờởỡợúùủũụứừửữựýỳỷỹỵ"
    "ÁÀẢÃẠẮẰẲẴẶẤẦẨẪẬÉÈẺẼẸẾỀỂỄỆÍÌỈĨỊÓÒỎÕỌỐỒỔỖỘỚỜỞỠỢÚÙỦŨỤỨỪỬỮỰÝỲỶỸỴ"
)

COMPANION_STRIP_KEYS = (
    "color_gold_rank",
    "color_gold_level",
    "color_gold_route",
    "color_gold_gift_arr",
    "to_color_gold_tid",
    "nirvana_gold_rank",
    "nirvana_gold_level",
    "nirvana_gold_route",
    "nirvana_gold_gift_arr",
    "to_tray_gold_tid",
)


def load_table_ids(db_dir: pathlib.Path, db_name: str, table: str, fallback_max: int) -> set[int]:
    p = db_dir / db_name
    if not p.exists():
        return set(range(0, fallback_max + 1))
    conn = sqlite3.connect(str(p))
    try:
        cur = conn.cursor()
        return {
            int(r[0])
            for r in cur.execute(f'SELECT id FROM "{table}"').fetchall()
            if str(r[0]).isdigit()
        }
    finally:
        conn.close()


def clean_utm_name(raw: str, key: str) -> str:
    s = unicodedata.normalize("NFKC", raw)
    s = s.replace("•", "-").replace("·", "-").replace("・", "-")
    filtered = "".join(ch for ch in s if ch in UTM_ALLOWED)
    filtered = re.sub(r"\s+", " ", filtered).strip(" -_")
    if not filtered:
        return "QuanDoan" if "guild" in key or "legion" in key else "CaoThu"
    return filtered


def to_int_or_none(v: Any) -> int | None:
    if isinstance(v, bool):
        return None
    if isinstance(v, int):
        return v
    if isinstance(v, float) and v.is_integer():
        return int(v)
    if isinstance(v, str) and v.strip().isdigit():
        return int(v.strip())
    return None


def coerce_like(original: Any, new_int: int) -> Any:
    return str(new_int) if isinstance(original, str) else new_int


class DbBounds:
    def __init__(self, db_dir: pathlib.Path) -> None:
        self.fashion_ids = load_table_ids(db_dir, "fashion.db", "fashion", 124)
        self.dress_hero_ids = load_table_ids(db_dir, "dress_hero.db", "dress_hero", 168)
        self.hero_ids = load_table_ids(db_dir, "hero.db", "hero", 10106)
        self.copy_ids = load_table_ids(db_dir, "copy.db", "copy", 1204)
        self.strongh_ids = load_table_ids(db_dir, "copy.db", "strongh", 1302004)
        self.avatar_box_ids = load_table_ids(db_dir, "avatar_box.db", "avatar_box", 100)
        self.player_title_ids = load_table_ids(db_dir, "player_title.db", "player_title", 1011067)
        self.hero_title_ids = load_table_ids(db_dir, "player_title.db", "hero_title", 215)
        self.bingshu_ids = load_table_ids(db_dir, "bingShu.db", "bingshu", 23)
        self.bingfu_ids = load_table_ids(db_dir, "bingfu.db", "bingfu", 32)
        self.job_list_ids = load_table_ids(db_dir, "job.db", "job_list", 100)
        self.job_skill_ids = load_table_ids(db_dir, "job.db", "job_skill", 2_000_000)

        self.max_fashion = max((x for x in self.fashion_ids if x > 0), default=1)
        self.max_dress_hero = max((x for x in self.dress_hero_ids if x > 0), default=1)
        self.max_copy = max((x for x in self.copy_ids if x > 0), default=1)
        self.max_strongh = max((x for x in self.strongh_ids if x > 0), default=1)
        self.max_bingshu = max((x for x in self.bingshu_ids if x > 0), default=23)
        self.max_job = max((x for x in self.job_list_ids if x > 0), default=0)

        # Map each valid copy chapter -> its highest valid strongh id for coherent clamping
        self.valid_strongh_sorted = sorted(x for x in self.strongh_ids if x > 0)
        self.valid_copy_sorted = sorted(x for x in self.copy_ids if x > 0)
        self.clamped_counts: dict[str, int] = {}

    def bump(self, label: str) -> None:
        self.clamped_counts[label] = self.clamped_counts.get(label, 0) + 1

    def clamp_le(self, val: int, valid_set: set[int], sorted_valid: list[int], fallback: int) -> int:
        if val <= 0 or val in valid_set:
            return val
        # Pick largest valid ID <= val, else max valid
        lo, hi = 0, len(sorted_valid) - 1
        best = fallback
        while lo <= hi:
            mid = (lo + hi) // 2
            if sorted_valid[mid] <= val:
                best = sorted_valid[mid]
                lo = mid + 1
            else:
                hi = mid - 1
        return best


class ScrubConfig:
    def __init__(
        self,
        uids: set[int] | None = None,
        pids: set[str] | None = None,
        names: list[str] | None = None,
        forbidden: list[str] | None = None,
    ) -> None:
        self.uids: set[int] = set(uids or ())
        self.pids: set[str] = {p for p in (pids or ()) if p}
        self.names: list[str] = [n for n in (names or ()) if n]
        self.forbidden: list[str] = [f for f in (forbidden or ()) if f]


def sanitize_str(s: str, scrub: ScrubConfig, key: str = "") -> str:
    for name in scrub.names:
        if name in s:
            s = s.replace(name, "ChuaCong")
    if s in scrub.pids or (s.isdigit() and int(s) in scrub.uids):
        return "0"
    if key and (key in NAME_KEYS or key.lower().endswith("name")):
        s = clean_utm_name(s, key)
    return s


def sanitize_value(
    v: Any,
    bounds: DbBounds,
    scrub: ScrubConfig,
    *,
    in_all_heros: bool = False,
    parent_key: str = "",
) -> Any:
    if isinstance(v, dict):
        is_hero_entry = in_all_heros or ("htid" in v and "uname" not in v and "hid" in v)
        out: dict[str, Any] = {}
        for raw_k, val in v.items():
            k = sanitize_str(str(raw_k), scrub)
            child = sanitize_value(
                val,
                bounds,
                scrub,
                in_all_heros=(in_all_heros or k == "allHeros"),
                parent_key=k,
            )
            iv = to_int_or_none(child)
            if iv is not None:
                if k in ("dress_id", "dressid", "fashion_id"):
                    valid_set = bounds.dress_hero_ids if is_hero_entry else bounds.fashion_ids
                    if iv > 0 and iv not in valid_set:
                        fb = bounds.max_dress_hero if is_hero_entry else bounds.max_fashion
                        child = coerce_like(child, fb)
                        bounds.bump(k)
                elif k == "skin_id":
                    if iv > 0 and iv not in bounds.dress_hero_ids:
                        child = coerce_like(child, 0)
                        bounds.bump("skin_id")
                elif k == "avatar_id":
                    if iv > 0 and iv not in bounds.avatar_box_ids:
                        child = coerce_like(child, 0)
                        bounds.bump("avatar_id")
                elif k == "title_id":
                    valid_titles = bounds.hero_title_ids if is_hero_entry else bounds.player_title_ids
                    if iv > 0 and iv not in valid_titles:
                        child = coerce_like(child, 0)
                        bounds.bump("title_id")
                elif k == "normal":
                    if iv > 0 and iv not in bounds.copy_ids:
                        clamped = bounds.clamp_le(iv, bounds.copy_ids, bounds.valid_copy_sorted, bounds.max_copy)
                        child = coerce_like(child, clamped)
                        bounds.bump("normal_copy")
                elif k in ("normal_id", "current_strongh"):
                    if iv > 0 and iv not in bounds.strongh_ids:
                        clamped = bounds.clamp_le(iv, bounds.strongh_ids, bounds.valid_strongh_sorted, bounds.max_strongh)
                        child = coerce_like(child, clamped)
                        bounds.bump(k)
                elif k in ("htid", "utid"):
                    if iv > 0 and iv not in bounds.hero_ids:
                        child = coerce_like(child, 1)
                        bounds.bump(k)
            out[k] = child
        return out
    if isinstance(v, list):
        return [
            sanitize_value(item, bounds, scrub, in_all_heros=in_all_heros, parent_key=parent_key)
            for item in v
        ]
    if isinstance(v, str):
        return sanitize_str(v, scrub, parent_key)
    if isinstance(v, bool):
        return v
    if isinstance(v, int):
        return 0 if v in scrub.uids else v
    if isinstance(v, float):
        if v.is_integer():
            iv = int(v)
            return 0 if iv in scrub.uids else iv
        return v
    return v


def sanitize_formation_payload(formation: dict[str, Any], bounds: DbBounds) -> None:
    bingshu = formation.get("bingshu")
    if isinstance(bingshu, dict):
        for slot, entry in list(bingshu.items()):
            if isinstance(entry, dict) and "tid" in entry:
                tid = to_int_or_none(entry["tid"]) or 0
                if tid > 0 and tid not in bounds.bingshu_ids:
                    entry["tid"] = bounds.max_bingshu
                    bounds.bump("bingshu")

    bingfu = formation.get("bingfu")
    if isinstance(bingfu, dict):
        for slot, entry in list(bingfu.items()):
            if isinstance(entry, dict) and "tid" in entry:
                tid = to_int_or_none(entry["tid"]) or 0
                if tid > 0 and tid not in bounds.bingfu_ids:
                    del bingfu[slot]
                    bounds.bump("bingfu")

    job = formation.get("job")
    if isinstance(job, dict) and "name" in job:
        jid = to_int_or_none(job["name"]) or 0
        if jid > 0 and jid not in bounds.job_list_ids:
            job["name"] = bounds.max_job
            bounds.bump("job")

    job_skill = formation.get("jobSkill")
    if isinstance(job_skill, dict):
        for slot, entry in list(job_skill.items()):
            if isinstance(entry, dict) and "id" in entry:
                jsid = to_int_or_none(entry["id"]) or 0
                if jsid > 0 and jsid not in bounds.job_skill_ids:
                    del job_skill[slot]
                    bounds.bump("jobSkill")

    attr_skins = formation.get("attrSkins")
    if isinstance(attr_skins, dict):
        for slot, entry in list(attr_skins.items()):
            if isinstance(entry, dict) and "skin_id" in entry:
                sid = to_int_or_none(entry["skin_id"]) or 0
                if sid > 0 and sid not in bounds.dress_hero_ids:
                    attr_skins[slot] = []
                    bounds.bump("attrSkins")

    for comp_key in ("godanimal", "topanimal"):
        comp = formation.get(comp_key)
        if isinstance(comp, dict):
            for _slot, item in comp.items():
                if isinstance(item, dict) and isinstance(item.get("va_item_text"), dict):
                    vt = item["va_item_text"]
                    for k in COMPANION_STRIP_KEYS:
                        if k in vt:
                            vt.pop(k, None)
                            bounds.bump("companion_strip")


def strip_self_from_rank_doc(doc: Any) -> Any:
    if isinstance(doc, dict) and "rank" in doc:
        return {"rank": doc["rank"]}
    return doc


def parse_pulled_ts(iso_s: str) -> int:
    try:
        parsed = dt.datetime.fromisoformat(iso_s.replace("Z", "+00:00"))
        return int(parsed.timestamp())
    except Exception:
        return int(dt.datetime.now(dt.timezone.utc).timestamp())


def main() -> int:
    ap = argparse.ArgumentParser(description="Sanitize & zlib-compress official BXH snapshot into gserver-data.")
    ap.add_argument("input_json", nargs="?", type=pathlib.Path, default=DEFAULT_IN)
    ap.add_argument("output_zlib", nargs="?", type=pathlib.Path, default=DEFAULT_OUT)
    ap.add_argument("db_dir", nargs="?", type=pathlib.Path, default=DEFAULT_DB_DIR)
    ap.add_argument("--scrub-uid", action="append", default=[], help="Extra UID(s) to scrub (auto-includes server.self_uid)")
    ap.add_argument("--scrub-pid", action="append", default=[], help="Extra PID(s) to scrub (auto-includes server.self_pid)")
    ap.add_argument("--scrub-name", action="append", default=[], help="Extra username substring(s) to scrub (or env BXH_SCRUB_NAMES)")
    args = ap.parse_args()

    bounds = DbBounds(args.db_dir)
    raw = json.loads(args.input_json.read_text(encoding="utf-8"))
    base_ts = parse_pulled_ts(str(raw.get("pulled_at_utc", "")))

    srv_meta = raw.get("server") or {}
    scrub_uids: set[int] = set()
    for u in list(args.scrub_uid) + [srv_meta.get("self_uid"), srv_meta.get("uid")]:
        iv = to_int_or_none(u)
        if iv and iv > 0:
            scrub_uids.add(iv)
    scrub_pids: set[str] = {
        str(p).strip()
        for p in list(args.scrub_pid) + [srv_meta.get("self_pid")]
        if p and str(p).strip()
    }
    env_names = [n.strip() for n in os.environ.get("BXH_SCRUB_NAMES", "").split(",") if n.strip()]
    scrub_names = [n.strip() for n in args.scrub_name if n.strip()] + env_names
    forbidden = list(scrub_pids) + list(scrub_names)
    srv_host = str(srv_meta.get("host") or "").strip()
    if srv_host:
        forbidden.append(srv_host)
    scrub = ScrubConfig(uids=scrub_uids, pids=scrub_pids, names=scrub_names, forbidden=forbidden)

    top_clean: dict[str, Any] = {}
    for tab, tab_doc in (raw.get("top") or {}).items():
        cleaned = sanitize_value(strip_self_from_rank_doc(tab_doc), bounds, scrub)
        top_clean[str(tab)] = cleaned

    wf_clean = None
    if raw.get("world_fight_force") is not None:
        wf_clean = sanitize_value(strip_self_from_rank_doc(raw["world_fight_force"]), bounds, scrub)

    arena_clean = None
    if isinstance(raw.get("arena"), dict):
        res = raw["arena"].get("res")
        if isinstance(res, dict):
            kept_res: dict[str, Any] = {}
            for k in ("top10", "opponents"):
                if k in res:
                    kept_res[k] = sanitize_value(res[k], bounds, scrub)
            if kept_res:
                arena_clean = {"res": kept_res}

    formations_clean: dict[str, Any] = {}
    for uid_str, fval in (raw.get("formations") or {}).items():
        if uid_str.isdigit() and int(uid_str) in scrub.uids:
            continue
        cleaned_f = sanitize_value(fval, bounds, scrub)
        if isinstance(cleaned_f, dict):
            sanitize_formation_payload(cleaned_f, bounds)
            formations_clean[str(uid_str)] = cleaned_f

    world_formations_clean: list[dict[str, Any]] = []
    for item in raw.get("world_formations") or []:
        if not isinstance(item, dict):
            continue
        cleaned_wf = sanitize_value(item, bounds, scrub)
        if isinstance(cleaned_wf, dict) and isinstance(cleaned_wf.get("formation"), dict):
            sanitize_formation_payload(cleaned_wf["formation"], bounds)
            world_formations_clean.append(cleaned_wf)

    guild_presidents_clean: dict[str, Any] = {}
    for gid_str, gval in (raw.get("guild_presidents") or {}).items():
        cleaned_gp = sanitize_value(gval, bounds, scrub)
        if isinstance(cleaned_gp, dict) and cleaned_gp:
            guild_presidents_clean[str(gid_str)] = cleaned_gp

    extra_ranks_clean: dict[str, Any] = {}
    for k, v in (raw.get("extra_ranks") or {}).items():
        if v is None:
            continue
        cleaned_ex = sanitize_value(strip_self_from_rank_doc(v), bounds, scrub)
        # Skip empty rank sets (like boss_max / boss_total with 0 rows)
        if isinstance(cleaned_ex, dict):
            r = cleaned_ex.get("rank", cleaned_ex)
            if isinstance(r, (dict, list)) and len(r) == 0:
                continue
        extra_ranks_clean[str(k)] = cleaned_ex

    packed = {
        "base_ts": base_ts,
        "server_id": to_int_or_none(srv_meta.get("groupid")) or 2_900_161,
        "top": top_clean,
        "world_fight_force": wf_clean,
        "arena": arena_clean,
        "formations": formations_clean,
        "world_formations": world_formations_clean,
        "guild_presidents": guild_presidents_clean,
        "extra_ranks": extra_ranks_clean,
    }

    encoded = json.dumps(packed, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    for token in scrub.forbidden:
        assert token.encode("utf-8") not in encoded, f"PII leak detected: {token!r}"

    compressed = zlib.compress(encoded, level=9)
    args.output_zlib.parent.mkdir(parents=True, exist_ok=True)
    args.output_zlib.write_bytes(compressed)
    print(
        f"Packed BXH snapshot: top_tabs={len(top_clean)}, "
        f"formations={len(formations_clean)}, world_formations={len(world_formations_clean)}, "
        f"guild_presidents={len(guild_presidents_clean)}, extra_ranks={len(extra_ranks_clean)}"
    )
    print(f"Clamped out-of-range DB IDs: {bounds.clamped_counts}")
    print(f"Size: raw={len(encoded):,} B -> zlib={len(compressed):,} B -> {args.output_zlib}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
