#!/usr/bin/env python3
"""Sanitize & zlib-compress official VNG Tỉ Võ & Thế Giới snapshot into gserver-data.

Usage:
    python pack_tivo_world_snapshot.py [input_json] [output_zlib] [db_dir]
"""

from __future__ import annotations

import datetime as dt
import json
import pathlib
import re
import sqlite3
import sys
import unicodedata
import zlib
from typing import Any

DEFAULT_IN = pathlib.Path(r"D:\AI\OMG3Q\gserver\official_tivo_world_snapshot.json")
DEFAULT_OUT = (
    pathlib.Path(__file__).resolve().parent.parent
    / "src"
    / "data"
    / "official_tivo_world.json.zlib"
)
DEFAULT_DB_DIR = pathlib.Path(r"D:\AI\OMG3Q\Resources_Axmol_Converted\Resources\res\database")

SCRUB_UID = 52592
SCRUB_PID = 2657109
MAX_GUILD_ARMY_ENTRIES = 6

NAME_KEYS = frozenset({"uname", "guild_name", "legion_name", "team_name", "server_name", "name"})

# Standard ASCII printable + complete Vietnamese Latin letters supported by client UTM font.
UTM_ALLOWED = frozenset(
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 _-.[]()!@#&+:,/'"
    "ăâđêôơưĂÂĐÊÔƠƯ"
    "áàảãạắằẳẵặấầẩẫậéèẻẽẹếềểễệíìỉĩịóòỏõọốồổỗộớờởỡợúùủũụứừửữựýỳỷỹỵ"
    "ÁÀẢÃẠẮẰẲẴẶẤẦẨẪẬÉÈẺẼẸẾỀỂỄỆÍÌỈĨỊÓÒỎÕỌỐỒỔỖỘỚỜỞỠỢÚÙỦŨỤỨỪỬỮỰÝỲỶỸỴ"
)

# GodAnimal/TopAnimal va_item_text keys that trigger BaseCompanionAnimalItem origin_quality == nil
# crash in client pack_struct_02.lua:1748 (updateColorGoldGiftMap / updateTrayGoldGiftMap).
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
            for r in cur.execute(f"SELECT id FROM {table}").fetchall()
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


def sanitize_str(s: str, key: str = "") -> str:
    if "Kaiaoaoa" in s:
        s = s.replace("Kaiaoaoa.s161.s161", "ChuaCong").replace("Kaiaoaoa", "ChuaCong")
    if s == str(SCRUB_UID) or s == str(SCRUB_PID):
        return "0"
    if key and (key in NAME_KEYS or key.lower().endswith("name")):
        s = clean_utm_name(s, key)
    return s


def sanitize_value(
    v: Any,
    *,
    fashion_ids: set[int],
    dress_hero_ids: set[int],
    bingshu_ids: set[int],
    bingfu_ids: set[int],
    job_list_ids: set[int],
    job_skill_ids: set[int],
    in_all_heros: bool = False,
    parent_key: str = "",
) -> Any:
    if isinstance(v, dict):
        is_hero_entry = in_all_heros or ("htid" in v and "uname" not in v and "hid" in v)
        out: dict[str, Any] = {}
        for raw_k, val in v.items():
            k = sanitize_str(str(raw_k))
            child = sanitize_value(
                val,
                fashion_ids=fashion_ids,
                dress_hero_ids=dress_hero_ids,
                bingshu_ids=bingshu_ids,
                bingfu_ids=bingfu_ids,
                job_list_ids=job_list_ids,
                job_skill_ids=job_skill_ids,
                in_all_heros=(in_all_heros or k == "allHeros"),
                parent_key=k,
            )
            # Validate protagonist fashion IDs vs local fashion.db (1..124)
            # and hero skin IDs vs local dress_hero.db (1..168).
            # Clamp unknown non-zero IDs to max valid non-zero ID (never 0, because Lua
            # treats 0 as truthy in `if dress_id then fashionReader:getRowById(dress_id)`).
            if k in ("dress_id", "dressid", "fashion_id"):
                try:
                    iv = int(child)
                except (TypeError, ValueError):
                    iv = 0
                valid_set = dress_hero_ids if is_hero_entry else fashion_ids
                if iv > 0 and iv not in valid_set:
                    fallback = max((x for x in valid_set if x > 0), default=1)
                    child = fallback if isinstance(child, int) else str(fallback)
            elif k == "skin_id":
                try:
                    iv = int(child)
                except (TypeError, ValueError):
                    iv = 0
                if iv > 0 and iv not in dress_hero_ids:
                    child = 0
            out[k] = child
        return out
    if isinstance(v, list):
        return [
            sanitize_value(
                item,
                fashion_ids=fashion_ids,
                dress_hero_ids=dress_hero_ids,
                bingshu_ids=bingshu_ids,
                bingfu_ids=bingfu_ids,
                job_list_ids=job_list_ids,
                job_skill_ids=job_skill_ids,
                in_all_heros=in_all_heros,
                parent_key=parent_key,
            )
            for item in v
        ]
    if isinstance(v, str):
        return sanitize_str(v, parent_key)
    if isinstance(v, bool):
        return v
    if isinstance(v, int):
        if v == SCRUB_UID or v == SCRUB_PID:
            return 0
        return v
    if isinstance(v, float):
        if v.is_integer():
            iv = int(v)
            if iv == SCRUB_UID or iv == SCRUB_PID:
                return 0
            return iv
        return v
    return v


def sanitize_formation_payload(
    formation: dict[str, Any],
    *,
    bingshu_ids: set[int],
    bingfu_ids: set[int],
    job_list_ids: set[int],
    job_skill_ids: set[int],
    dress_hero_ids: set[int],
) -> None:
    max_bingshu = max(bingshu_ids) if bingshu_ids else 23
    bingshu = formation.get("bingshu")
    if isinstance(bingshu, dict):
        for slot, entry in list(bingshu.items()):
            if isinstance(entry, dict) and "tid" in entry:
                try:
                    tid = int(entry["tid"])
                except (TypeError, ValueError):
                    tid = 0
                if tid > 0 and tid not in bingshu_ids:
                    entry["tid"] = max_bingshu

    bingfu = formation.get("bingfu")
    if isinstance(bingfu, dict):
        for slot, entry in list(bingfu.items()):
            if isinstance(entry, dict) and "tid" in entry:
                try:
                    tid = int(entry["tid"])
                except (TypeError, ValueError):
                    tid = 0
                if tid > 0 and tid not in bingfu_ids:
                    del bingfu[slot]

    job = formation.get("job")
    if isinstance(job, dict) and "name" in job:
        try:
            jid = int(job["name"])
        except (TypeError, ValueError):
            jid = 0
        if jid > 0 and jid not in job_list_ids:
            job["name"] = max(job_list_ids) if job_list_ids else 0

    job_skill = formation.get("jobSkill")
    if isinstance(job_skill, dict):
        for slot, entry in list(job_skill.items()):
            if isinstance(entry, dict) and "id" in entry:
                try:
                    jsid = int(entry["id"])
                except (TypeError, ValueError):
                    jsid = 0
                if jsid > 0 and jsid not in job_skill_ids:
                    del job_skill[slot]

    attr_skins = formation.get("attrSkins")
    if isinstance(attr_skins, dict):
        for slot, entry in list(attr_skins.items()):
            if isinstance(entry, dict) and "skin_id" in entry:
                try:
                    sid = int(entry["skin_id"])
                except (TypeError, ValueError):
                    sid = 0
                if sid > 0 and sid not in dress_hero_ids:
                    attr_skins[slot] = []

    # Strip color_gold / nirvana_gold progression keys from godanimal/topanimal va_item_text so
    # client BaseCompanionAnimalItem:initData never dereferences nil origin_quality.
    for comp_key in ("godanimal", "topanimal"):
        comp = formation.get(comp_key)
        if isinstance(comp, dict):
            for _slot, item in comp.items():
                if isinstance(item, dict) and isinstance(item.get("va_item_text"), dict):
                    vt = item["va_item_text"]
                    for k in COMPANION_STRIP_KEYS:
                        vt.pop(k, None)


def parse_pulled_ts(iso_s: str) -> int:
    try:
        parsed = dt.datetime.fromisoformat(iso_s.replace("Z", "+00:00"))
        return int(parsed.timestamp())
    except Exception:
        return 1_796_997_832


def main() -> int:
    in_path = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_IN
    out_path = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else DEFAULT_OUT
    db_dir = pathlib.Path(sys.argv[3]) if len(sys.argv) > 3 else DEFAULT_DB_DIR

    fashion_ids = load_table_ids(db_dir, "fashion.db", "fashion", 124)
    dress_hero_ids = load_table_ids(db_dir, "dress_hero.db", "dress_hero", 168)
    bingshu_ids = load_table_ids(db_dir, "bingShu.db", "bingshu", 23)
    bingfu_ids = load_table_ids(db_dir, "bingfu.db", "bingfu", 32)
    job_list_ids = load_table_ids(db_dir, "job.db", "job_list", 100)
    job_skill_ids = load_table_ids(db_dir, "job.db", "job_skill", 2_000_000)

    raw = json.loads(in_path.read_text(encoding="utf-8"))
    base_ts = parse_pulled_ts(str(raw.get("pulled_at_utc", "")))

    kw = dict(
        fashion_ids=fashion_ids,
        dress_hero_ids=dress_hero_ids,
        bingshu_ids=bingshu_ids,
        bingfu_ids=bingfu_ids,
        job_list_ids=job_list_ids,
        job_skill_ids=job_skill_ids,
    )

    rpcs: dict[str, Any] = {}
    for _ns, ns_obj in raw.get("namespaces", {}).items():
        for raw_key, entry in ns_obj.get("rpcs", {}).items():
            if not isinstance(entry, dict):
                continue
            status = str(entry.get("status", ""))
            data = entry.get("data")
            if status not in ("ok", "") or data is None:
                continue
            norm_key = raw_key
            if norm_key == f"crossClanBattle.getMyInfo({SCRUB_UID})":
                norm_key = "crossClanBattle.getMyInfo"
            elif norm_key == "guildarmy.getInfo([])":
                norm_key = "guildarmy.getInfo"
            elif norm_key == "top.getWorldFightForceRank(0,50)":
                norm_key = "top.getWorldFightForceRank"

            cleaned = sanitize_value(data, **kw)
            if norm_key == "guildarmy.getArmyList" and isinstance(cleaned, dict):
                keys = list(cleaned.keys())[:MAX_GUILD_ARMY_ENTRIES]
                cleaned = {k: cleaned[k] for k in keys}
            rpcs[norm_key] = cleaned

    formations = []
    for item in raw.get("world_formations", []):
        cleaned_wf = sanitize_value(item, **kw)
        if isinstance(cleaned_wf, dict) and isinstance(cleaned_wf.get("formation"), dict):
            sanitize_formation_payload(
                cleaned_wf["formation"],
                bingshu_ids=bingshu_ids,
                bingfu_ids=bingfu_ids,
                job_list_ids=job_list_ids,
                job_skill_ids=job_skill_ids,
                dress_hero_ids=dress_hero_ids,
            )
        formations.append(cleaned_wf)

    packed = {
        "base_ts": base_ts,
        "rpcs": rpcs,
        "world_formations": formations,
    }
    encoded = json.dumps(packed, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    assert b"Kaiaoaoa" not in encoded, "PII leak: Kaiaoaoa still present!"
    assert b"61.28.240.52" not in encoded, "host IP leak!"
    compressed = zlib.compress(encoded, level=9)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(compressed)
    print(
        f"Packed {len(rpcs)} RPCs + {len(formations)} formations "
        f"(fashion<=max {max(fashion_ids)}, bingshu<=max {max(bingshu_ids)}): "
        f"raw={len(encoded):,} B -> zlib={len(compressed):,} B -> {out_path}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
