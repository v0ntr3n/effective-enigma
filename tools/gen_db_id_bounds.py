#!/usr/bin/env python3
"""
Generate tools/static_manifests/db_id_bounds.json from local client BabelTime SQLite .db files.

This manifest enables Gate 9 in tools/static_verify.py to validate cross-layer ID bounds
and snapshot / TSV referential integrity on CI without needing local client .db assets.

Usage:
    python tools/gen_db_id_bounds.py
    python tools/gen_db_id_bounds.py --db-dir "D:\\AI\\OMG3Q\\Resources_Axmol_Converted\\Resources\\res\\database"
"""

from __future__ import annotations

import argparse
import json
import pathlib
import sqlite3
import sys
from typing import Any, Dict, List, Tuple

DEFAULT_DB_DIR = r"D:\AI\OMG3Q\Resources_Axmol_Converted\Resources\res\database"


def read_babel_table(db_path: pathlib.Path, table: str) -> Tuple[List[str], List[Tuple[int, List[str]]]]:
    """Read a BabelTime (id, babeltime) SQLite table. Row id=0 stores column names."""
    if not db_path.is_file():
        raise FileNotFoundError(f"Missing client database: {db_path}")
    con = sqlite3.connect(f"file:{db_path}?mode=ro", uri=True)
    try:
        rows = con.execute(f'SELECT id, babeltime FROM "{table}" ORDER BY id').fetchall()
    finally:
        con.close()

    header: List[str] = []
    data: List[Tuple[int, List[str]]] = []
    for rid, blob in rows:
        txt = blob.decode("utf-8", "replace") if isinstance(blob, (bytes, bytearray)) else str(blob)
        if rid == 0:
            left = txt.split("\\~")[0] if "\\~" in txt else txt.split("~")[0]
            header = [c.strip() for c in left.split(",")]
        else:
            data.append((int(rid), txt.split(",")))
    return header, data


def list_tables(db_path: pathlib.Path) -> List[str]:
    con = sqlite3.connect(f"file:{db_path}?mode=ro", uri=True)
    try:
        return sorted(r[0] for r in con.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall())
    finally:
        con.close()


def id_range_summary(ids: List[int]) -> Dict[str, Any]:
    sids = sorted(set(ids))
    if not sids:
        return {"count": 0, "min": 0, "max": 0, "contiguous": True, "gaps": []}
    lo, hi = sids[0], sids[-1]
    id_set = set(sids)
    gaps = [x for x in range(lo, hi + 1) if x not in id_set]
    return {
        "count": len(sids),
        "min": lo,
        "max": hi,
        "contiguous": len(gaps) == 0,
        "gaps": gaps,
    }


def extract_shop_lifetime_wares(db_path: pathlib.Path, cfg_table: str, is_tm: int) -> Dict[str, Any]:
    """Map use_ware tables with ware_type == 0 rows to shop_wares.tsv.zlib keys (`<tm>:<shop_type>`)."""
    cfg_header, cfg_rows = read_babel_table(db_path, cfg_table)
    use_ware_idx = cfg_header.index("use_ware")

    ware_to_shop_id: Dict[str, int] = {}
    for rid, vals in cfg_rows:
        if use_ware_idx < len(vals):
            uw = vals[use_ware_idx].strip()
            if uw:
                ware_to_shop_id[uw] = rid

    result: Dict[str, Any] = {}
    for tbl in list_tables(db_path):
        if tbl == cfg_table:
            continue
        th, td = read_babel_table(db_path, tbl)
        if "ware_type" not in th:
            continue
        widx = th.index("ware_type")
        lt_ids = sorted(rid for rid, vals in td if widx < len(vals) and vals[widx].strip() == "0")
        if not lt_ids:
            continue
        shop_id = ware_to_shop_id.get(tbl)
        if shop_id is None:
            continue
        key = f"{is_tm}:{shop_id}"
        result[key] = {
            "tm": is_tm,
            "shop_type": shop_id,
            "table": f"{db_path.name}::{tbl}",
            "count": len(lt_ids),
            "ware_ids": lt_ids,
        }
    return result


def build_manifest(db_dir: pathlib.Path) -> Dict[str, Any]:
    _, fashion_rows = read_babel_table(db_dir / "fashion.db", "fashion")
    _, dress_hero_rows = read_babel_table(db_dir / "dress_hero.db", "dress_hero")
    _, tm_fashion_rows = read_babel_table(db_dir / "timeMachine_fashion.db", "timeMachine_fashion")
    _, bingshu_rows = read_babel_table(db_dir / "bingshu.db", "bingshu")

    ach_tables: Dict[str, Any] = {}
    for tbl in ("achievement_weekone", "achievement_weektwo", "achievement_weekthree"):
        _, arows = read_babel_table(db_dir / "activity.db", tbl)
        aids = sorted(rid for rid, _ in arows)
        ach_tables[tbl] = {
            "source": f"activity.db::{tbl}",
            "count": len(aids),
            "min": aids[0] if aids else 0,
            "max": aids[-1] if aids else 0,
            "ids": aids,
        }

    mp_header, mp_rows = read_babel_table(db_dir / "mine.db", "mine_prop")
    box_idx = mp_header.index("box")
    mine_boxes: Dict[str, List[int]] = {}
    all_box_tids: set[int] = set()
    for rid, vals in mp_rows:
        raw_box = vals[box_idx] if box_idx < len(vals) else ""
        tids: List[int] = []
        for entry in raw_box.split("\\~"):
            parts = entry.split("|")
            if len(parts) >= 2 and parts[1].isdigit():
                tid = int(parts[1])
                tids.append(tid)
                all_box_tids.add(tid)
        mine_boxes[str(rid)] = tids

    ac_header, ac_rows = read_babel_table(db_dir / "arena.db", "arena_config")
    _, ag_rows = read_babel_table(db_dir / "arena.db", "arena_gradation")
    cr_idx = ac_header.index("challenge_reward")
    crn_idx = ac_header.index("challenge_reward_num")
    ac_first = ac_rows[0][1] if ac_rows else []
    reward_tiers = [s for s in (ac_first[cr_idx].split("\\~") if cr_idx < len(ac_first) else []) if s]
    reward_nums = [int(x) for x in (ac_first[crn_idx].split("\\~") if crn_idx < len(ac_first) else []) if x.isdigit()]
    ag_ids = sorted(rid for rid, _ in ag_rows)

    shop_lt: Dict[str, Any] = {}
    shop_lt.update(extract_shop_lifetime_wares(db_dir / "shop.db", "shop_config", is_tm=0))
    shop_lt.update(extract_shop_lifetime_wares(db_dir / "timeMachine_shop.db", "timeMachine_shop_config", is_tm=1))

    return {
        "schema_version": 1,
        "generator": "tools/gen_db_id_bounds.py",
        "fashion": {
            "source": "fashion.db::fashion",
            **id_range_summary([rid for rid, _ in fashion_rows]),
        },
        "dress_hero": {
            "source": "dress_hero.db::dress_hero",
            **id_range_summary([rid for rid, _ in dress_hero_rows]),
        },
        "timeMachine_fashion": {
            "source": "timeMachine_fashion.db::timeMachine_fashion",
            **id_range_summary([rid for rid, _ in tm_fashion_rows]),
        },
        "bingshu": {
            "source": "bingshu.db::bingshu",
            **id_range_summary([rid for rid, _ in bingshu_rows]),
        },
        "achievements": ach_tables,
        "mine_prop_box": {
            "source": "mine.db::mine_prop",
            "prop_count": len(mp_rows),
            "prop_min_id": min((rid for rid, _ in mp_rows), default=0),
            "prop_max_id": max((rid for rid, _ in mp_rows), default=0),
            "all_box_item_tids": sorted(all_box_tids),
            "by_prop_id": mine_boxes,
        },
        "arena_config": {
            "source": "arena.db::arena_config",
            "challenge_reward_tier_min": 1,
            "challenge_reward_tier_max": len(reward_tiers),
            "challenge_reward_nums": reward_nums,
            "gradation_min": ag_ids[0] if ag_ids else 0,
            "gradation_max": ag_ids[-1] if ag_ids else 0,
            "gradation_count": len(ag_ids),
        },
        "shop_lifetime_wares": dict(sorted(shop_lt.items())),
    }


def main() -> int:
    repo_root = pathlib.Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(description="Generate db_id_bounds.json from client SQLite .db files")
    parser.add_argument("--db-dir", default=DEFAULT_DB_DIR, help="Path to client res/database directory")
    parser.add_argument(
        "--out",
        default=str(repo_root / "tools" / "static_manifests" / "db_id_bounds.json"),
        help="Output JSON manifest path",
    )
    args = parser.parse_args()

    db_dir = pathlib.Path(args.db_dir)
    if not db_dir.is_dir():
        print(f"ERROR: --db-dir does not exist: {db_dir}", file=sys.stderr)
        return 1

    manifest = build_manifest(db_dir)
    out_path = pathlib.Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(
        f"[OK] Wrote {out_path} "
        f"(fashion={manifest['fashion']['min']}..{manifest['fashion']['max']}, "
        f"dress_hero={manifest['dress_hero']['min']}..{manifest['dress_hero']['max']}, "
        f"tm_fashion={manifest['timeMachine_fashion']['min']}..{manifest['timeMachine_fashion']['max']}, "
        f"bingshu={manifest['bingshu']['min']}..{manifest['bingshu']['max']}, "
        f"arena_tiers=1..{manifest['arena_config']['challenge_reward_tier_max']}, "
        f"shop_lifetime_groups={len(manifest['shop_lifetime_wares'])})"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
