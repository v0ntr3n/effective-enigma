#!/usr/bin/env python3
"""
Extracts full authentic vnsg2 / OMG 3Q tables from decrypted client SQLite `.db`
files into compact TSV files embedded by `gserver-data` (`authentic_db.rs`).

Tables extracted into `cobalt-relay/crates/gserver-data/src/data/`:
  1. authentic_heroes.tsv     - All 919 rows from `hero.db:hero`
  2. authentic_items.tsv      - All items across every `item_*` table in `item.db`
  3. authentic_exp_curves.tsv - All 83 curves from `level_up_exp.db:level_up_exp`
  4. authentic_vip.tsv        - All 17 VIP levels (VIP 0..16) from `vip.db:vip`
  5. authentic_stages.tsv     - All stages from `copy.db:strongh` + `timeMachine_copy.db`
  6. authentic_chapters.tsv   - All chapters from `copy.db:copy` + `timeMachine_copy.db`
  7. authentic_discover.tsv   - All 66 cities from `discover.db` + resolved boss squads
  8. authentic_modes.tsv      - Babel, Devil, Soaring, Rebel, AwakeCopy, Arena, Mission,
                                ActivePoint, Achievement, AchievementPoint, Online
  9. authentic_raffle.tsv     - Authentic hero gacha pools from `hero.db` + `raffle.db`
"""

from __future__ import annotations

import os
import sqlite3
import sys
from pathlib import Path
from typing import Dict, Iterable, List, Tuple

DEFAULT_DB_DIR = Path(r"D:\AI\OMG3Q\Resources_Axmol_Converted\Resources\res\database")
OUT_DIR = Path(__file__).resolve().parent.parent / "src" / "data"


def iter_bt_table(db_path: Path, table: str) -> Tuple[List[str], List[Tuple[int, Dict[str, str]]]]:
    if not db_path.exists():
        return [], []
    conn = sqlite3.connect(str(db_path))
    try:
        r0 = conn.execute(f"SELECT babeltime FROM {table} WHERE id = 0").fetchone()
        if not r0:
            return [], []
        raw_hdr = r0[0].decode("utf-8", errors="replace") if isinstance(r0[0], (bytes, bytearray)) else str(r0[0])
        cols = raw_hdr.split(r"\~")[0].split(",")
        rows: List[Tuple[int, Dict[str, str]]] = []
        for rid, raw in conn.execute(f"SELECT id, babeltime FROM {table} WHERE id > 0 ORDER BY id"):
            s = raw.decode("utf-8", errors="replace") if isinstance(raw, (bytes, bytearray)) else str(raw)
            vals = s.split(",")
            d: Dict[str, str] = {}
            for idx, col in enumerate(cols):
                if idx < len(vals) and vals[idx] != "":
                    d[col] = vals[idx]
            rows.append((int(rid), d))
        return cols, rows
    finally:
        conn.close()


def clean_tsv(val: str) -> str:
    return val.replace("\t", " ").replace("\r", " ").replace("\n", " ").strip()


def to_u32(val: str | None, default: int = 0) -> int:
    if not val:
        return default
    try:
        return max(0, int(float(val.strip())))
    except ValueError:
        return default


def parse_team_monsters(team_map: Dict[int, str], team_id_str: str | None) -> str:
    """Resolve `team_id` into compact `monster_id:pos,...` (0-based position 0..5)."""
    if not team_id_str:
        return ""
    first_tid = team_id_str.split(r"\~")[0].split("|")[0].strip()
    tid = to_u32(first_tid, 0)
    if tid == 0:
        return ""
    raw = team_map.get(tid, "")
    if not raw:
        return ""
    pos_map = {2: 0, 5: 1, 8: 2, 3: 3, 6: 4, 9: 5}
    used = set()
    out: List[str] = []
    for entry in raw.split(r"\~"):
        parts = entry.split("|")
        if not parts or not parts[0].strip():
            continue
        mid = to_u32(parts[0], 0)
        if mid == 0:
            continue
        pos = to_u32(parts[1], 2) if len(parts) > 1 else 2
        pos0 = pos_map.get(pos, max(0, pos - 1) % 6)
        while pos0 in used and len(used) < 6:
            pos0 = (pos0 + 1) % 6
        if pos0 in used:
            continue
        used.add(pos0)
        out.append(f"{mid}:{pos0}")
    return ",".join(out)


def parse_base_attrs(raw: str | None) -> Tuple[int, int, int, int]:
    """Extract (hp, atk, pdef, mdef) from `base_attrs` (`1|hp\\~9|atk\\~4|pdef\\~5|mdef`)."""
    hp = atk = pdef = mdef = 0
    if not raw:
        return hp, atk, pdef, mdef
    for part in raw.split(r"\~"):
        kv = part.split("|")
        if len(kv) < 2:
            continue
        k = to_u32(kv[0], 0)
        v = to_u32(kv[1], 0)
        if k == 1:
            hp = v
        elif k in (2, 9):
            atk = max(atk, v)
        elif k == 4:
            pdef = v
        elif k == 5:
            mdef = v
    return hp, atk, pdef, mdef


def write_tsv(name: str, header: str, rows: Iterable[str]) -> int:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    path = OUT_DIR / name
    lines = [header]
    count = 0
    for row in rows:
        lines.append(row)
        count += 1
    path.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    print(f"  wrote {name}: {count} rows ({path.stat().st_size:,} bytes)")
    return count


def main() -> None:
    db_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_DB_DIR
    if not db_dir.exists():
        raise SystemExit(f"Database directory not found: {db_dir}")

    print(f"Extracting authentic DB tables from {db_dir} -> {OUT_DIR}")

    # Load team.db lookup once for resolving authentic monster squads across all modes.
    _, team_rows = iter_bt_table(db_dir / "team.db", "team")
    team_map: Dict[int, str] = {rid: d.get("monsters", "") for rid, d in team_rows}
    print(f"  loaded team.db: {len(team_map)} squads")

    # 1. authentic_heroes.tsv
    _, hero_rows = iter_bt_table(db_dir / "hero.db", "hero")
    hero_lines: List[str] = []
    hero_quality_map: Dict[int, Tuple[int, int]] = {}  # htid -> (quality, country)
    for rid, d in hero_rows:
        country = to_u32(d.get("country"), 0)
        quality = to_u32(d.get("init_quality"), 1)
        qual = to_u32(d.get("qualification"), 10)
        exp_id = to_u32(d.get("exp_id"), 5)
        com_atk = to_u32(d.get("com_atk"), 0)
        angry_atk = to_u32(d.get("angry_atk"), 0)
        hp, atk, pdef, mdef = parse_base_attrs(d.get("base_attrs"))
        frag_id = to_u32(d.get("fragment_id"), 0)
        frag_cnt = to_u32(d.get("frag_count"), 0)
        name = clean_tsv(d.get("name", ""))
        hero_quality_map[rid] = (quality, country)
        hero_lines.append(
            f"{rid}\t{country}\t{quality}\t{qual}\t{exp_id}\t{com_atk}\t{angry_atk}"
            f"\t{hp}\t{atk}\t{pdef}\t{mdef}\t{frag_id}\t{frag_cnt}\t{name}"
        )
    write_tsv(
        "authentic_heroes.tsv",
        "htid\tcountry\tquality\tqual\texp_id\tcom_atk\tangry_atk\tbase_hp\tbase_atk\tbase_pdef\tbase_mdef\tfrag_id\tfrag_cnt\tname",
        hero_lines,
    )

    # 2. authentic_items.tsv (all item_* tables in item.db)
    item_conn = sqlite3.connect(str(db_dir / "item.db"))
    item_tables = sorted(
        r[0] for r in item_conn.execute("SELECT name FROM sqlite_master WHERE type='table'")
    )
    item_conn.close()
    seen_tids: Dict[int, str] = {}
    for tbl in item_tables:
        _, irows = iter_bt_table(db_dir / "item.db", tbl)
        for rid, d in irows:
            if rid in seen_tids:
                continue
            quality = to_u32(d.get("quality"), 1)
            top_limit = to_u32(d.get("top_limit"), 9999)
            sell = to_u32(d.get("sell"), 0)
            # sell_get_id sometimes encodes `1|0|price`
            if sell == 0 and d.get("sell_get_id"):
                sp = d["sell_get_id"].split("|")
                if len(sp) >= 3:
                    sell = to_u32(sp[2], 0)
            seen_tids[rid] = f"{rid}\t{tbl}\t{quality}\t{top_limit}\t{sell}"
    write_tsv(
        "authentic_items.tsv",
        "tid\ttable\tquality\ttop_limit\tsell_price",
        (seen_tids[k] for k in sorted(seen_tids)),
    )

    # 3. authentic_exp_curves.tsv (all 83 curves from level_up_exp.db)
    exp_cols, exp_rows = iter_bt_table(db_dir / "level_up_exp.db", "level_up_exp")
    exp_idx_cols = [c for c in exp_cols if c.startswith("exp_")]
    exp_lines: List[str] = []
    for rid, d in exp_rows:
        vals = [to_u32(d.get(c), 0) for c in exp_idx_cols]
        while len(vals) > 1 and vals[-1] == 0:
            vals.pop()
        exp_lines.append(f"{rid}\t" + ",".join(str(v) for v in vals))
    write_tsv("authentic_exp_curves.tsv", "curve_id\texp_values", exp_lines)

    # 4. authentic_vip.tsv (all 17 VIP levels from vip.db)
    _, vip_rows = iter_bt_table(db_dir / "vip.db", "vip")
    vip_lines: List[str] = []
    for rid, d in vip_rows:
        vip_lv = rid - 1000 if rid >= 1000 else rid
        recharge_req = to_u32(d.get("recharge_require"), 0)
        gift_price = to_u32(d.get("gift_current_price"), 0)
        buy_stamina = to_u32(d.get("buy_stamia_limit"), 5)
        buy_coin = to_u32(d.get("buy_coin_limit"), 5)
        copy_reset = to_u32(d.get("copy_reset_limit"), 1)
        hero_add = to_u32(d.get("increase_hero_storage"), 0)
        arm_add = to_u32(d.get("increase_arm_storage"), 0)
        treasure_add = to_u32(d.get("increase_treasure_storage"), 0)
        vip_gift = clean_tsv(d.get("vip_gift", ""))
        vip_lines.append(
            f"{vip_lv}\t{recharge_req}\t{gift_price}\t{buy_stamina}\t{buy_coin}"
            f"\t{copy_reset}\t{hero_add}\t{arm_add}\t{treasure_add}\t{vip_gift}"
        )
    write_tsv(
        "authentic_vip.tsv",
        "vip\trecharge_req\tgift_price\tbuy_stamina\tbuy_coin\tcopy_reset\thero_add\tarm_add\ttreasure_add\tvip_gift",
        vip_lines,
    )

    # 5. authentic_stages.tsv (copy.db:strongh + timeMachine_copy.db:timeMachine_strongh)
    stage_lines: List[str] = []
    for is_tm, db_name, tbl_name in [
        (0, "copy.db", "strongh"),
        (1, "timeMachine_copy.db", "timeMachine_strongh"),
    ]:
        _, srows = iter_bt_table(db_dir / db_name, tbl_name)
        for rid, d in srows:
            stamina = to_u32(d.get("stamina_cost_win"), 5)
            copper_base = to_u32(d.get("normal_copper_base"), 190)
            copper_lv = to_u32(d.get("normal_copper_reward"), 30)
            exp_lv = to_u32(d.get("normal_player_reward"), 20)
            show_loops = clean_tsv(d.get("show_loops", "")).replace(r"\~", ",")
            drop_hero_equip = clean_tsv(d.get("drop_hero_equip", "")).replace(r"\~", ",")
            box_reward = clean_tsv(d.get("box_reward", ""))
            stage_lines.append(
                f"{rid}\t{is_tm}\t{stamina}\t{copper_base}\t{copper_lv}\t{exp_lv}"
                f"\t{show_loops}\t{drop_hero_equip}\t{box_reward}"
            )
    write_tsv(
        "authentic_stages.tsv",
        "stage_id\tis_tm\tstamina\tcopper_base\tcopper_lv\texp_lv\tshow_loops\tdrop_hero_equip\tbox_reward",
        stage_lines,
    )

    # 6. authentic_chapters.tsv (copy.db:copy + timeMachine_copy.db:timeMachine_copy)
    chap_lines: List[str] = []
    for is_tm, db_name, tbl_name in [
        (0, "copy.db", "copy"),
        (1, "timeMachine_copy.db", "timeMachine_copy"),
    ]:
        _, crows = iter_bt_table(db_dir / db_name, tbl_name)
        for rid, d in crows:
            r1 = clean_tsv(d.get("reward_1", ""))
            r2 = clean_tsv(d.get("reward_2", ""))
            r3 = clean_tsv(d.get("reward_3", ""))
            fp = clean_tsv(d.get("first_pass_reward", ""))
            if not (r1 or r2 or r3 or fp):
                continue
            chap_lines.append(f"{rid}\t{is_tm}\t{r1}\t{r2}\t{r3}\t{fp}")
    write_tsv(
        "authentic_chapters.tsv",
        "chapter_id\tis_tm\treward_1\treward_2\treward_3\tfirst_pass_reward",
        chap_lines,
    )

    # 7. authentic_discover.tsv (discover.db:discover_choose + discover_enemy + team.db)
    _, disc_enemies = iter_bt_table(db_dir / "discover.db", "discover_enemy")
    disc_enemy_map: Dict[int, Dict[str, str]] = {rid: d for rid, d in disc_enemies}
    _, disc_cities = iter_bt_table(db_dir / "discover.db", "discover_choose")
    disc_lines: List[str] = []
    for rid, d in disc_cities:
        boss_id = to_u32(d.get("boss_id"), 1000 + rid)
        binfo = disc_enemy_map.get(boss_id, {})
        boss_name = clean_tsv(binfo.get("name", f"Thủ Lĩnh {rid}"))
        boss_monsters = parse_team_monsters(team_map, binfo.get("monster_id"))
        first_reward = clean_tsv(d.get("first_reward", ""))
        pass_reward = clean_tsv(d.get("pass_reward", ""))
        reward_scan = clean_tsv(d.get("reward_scan", ""))
        disc_lines.append(
            f"{rid}\t{boss_id}\t{boss_name}\t{first_reward}\t{pass_reward}\t{reward_scan}\t{boss_monsters}"
        )
    write_tsv(
        "authentic_discover.tsv",
        "city_id\tboss_id\tboss_name\tfirst_reward\tpass_reward\treward_scan\tboss_monsters",
        disc_lines,
    )

    # 8. authentic_modes.tsv (Babel, Devil, Soaring, Rebel, Awake, Arena, Mission, Achievement, Online)
    mode_lines: List[str] = []

    _, babel_rows = iter_bt_table(db_dir / "babelTower.db", "babelTower_config")
    for rid, d in babel_rows:
        monsters = parse_team_monsters(team_map, d.get("team_id"))
        reward = clean_tsv(d.get("pass_reward", ""))
        mode_lines.append(f"babel\t{rid}\t{to_u32(d.get('floor'), rid)}\t{monsters}\t{reward}")

    _, devil_rows = iter_bt_table(db_dir / "devil.db", "devil_copy")
    for rid, d in devil_rows:
        monsters = parse_team_monsters(team_map, d.get("monster_team_id"))
        reward = clean_tsv(d.get("reward", ""))
        mode_lines.append(f"devil\t{rid}\t{clean_tsv(d.get('name', ''))}\t{monsters}\t{reward}")

    _, soaring_rows = iter_bt_table(db_dir / "soaring.db", "soaring_copy")
    for rid, d in soaring_rows:
        monsters = parse_team_monsters(team_map, d.get("monster_team_id"))
        reward = clean_tsv(d.get("reward", ""))
        mode_lines.append(f"soaring\t{rid}\t{clean_tsv(d.get('name', ''))}\t{monsters}\t{reward}")

    _, rebel_rows = iter_bt_table(db_dir / "rebel.db", "rebel")
    for rid, d in rebel_rows:
        monsters = parse_team_monsters(team_map, d.get("team_id"))
        reward = clean_tsv(d.get("kill_reward", ""))
        mode_lines.append(f"rebel\t{rid}\t{to_u32(d.get('htid'), 411)}\t{monsters}\t{reward}")

    _, awake_rows = iter_bt_table(db_dir / "awakeCopy.db", "awakeCopy")
    for rid, d in awake_rows:
        monsters = parse_team_monsters(team_map, d.get("team_id"))
        reward = clean_tsv(d.get("reward_view", d.get("first_reward", "")))
        mode_lines.append(f"awake\t{rid}\t{clean_tsv(d.get('strong_name', ''))}\t{monsters}\t{reward}")

    _, arena_rew = iter_bt_table(db_dir / "arena.db", "arena_reward")
    for rid, d in arena_rew:
        rng = clean_tsv(d.get("rank", f"{rid}\\~{rid}")).replace(r"\~", "-")
        reward = clean_tsv(d.get("rank_daily_reward", ""))
        mode_lines.append(f"arena_rank\t{rid}\t{rng}\t\t{reward}")

    _, mission_rows = iter_bt_table(db_dir / "mission.db", "mission_daily")
    for rid, d in mission_rows:
        pts = to_u32(d.get("mission_active_point"), 10)
        reward = clean_tsv(d.get("mission_reward", ""))
        mode_lines.append(f"daily_task\t{rid}\t{pts}\t\t{reward}")

    _, ap_rows = iter_bt_table(db_dir / "mission.db", "active_point")
    for rid, d in ap_rows:
        reward = clean_tsv(d.get("reward1", ""))
        mode_lines.append(f"active_point\t{rid}\t\t\t{reward}")

    _, ach_rows = iter_bt_table(db_dir / "achievement.db", "achievement")
    for rid, d in ach_rows:
        score = to_u32(d.get("score"), 10)
        reward = clean_tsv(d.get("reward", ""))
        mode_lines.append(f"achievement\t{rid}\t{score}\t\t{reward}")

    _, achp_rows = iter_bt_table(db_dir / "achievement.db", "achievement_point")
    for rid, d in achp_rows:
        pts = to_u32(d.get("point"), rid * 100)
        reward = clean_tsv(d.get("reward", ""))
        mode_lines.append(f"achievement_point\t{rid}\t{pts}\t\t{reward}")

    _, online_rows = iter_bt_table(db_dir / "online.db", "activity_open_online")
    for rid, d in online_rows:
        secs = to_u32(d.get("online_seconds"), rid * 300)
        reward = clean_tsv(d.get("reward", ""))
        mode_lines.append(f"online\t{rid}\t{secs}\t\t{reward}")

    write_tsv("authentic_modes.tsv", "kind\tid\textra\tmonsters\trewards", mode_lines)

    # 9. authentic_raffle.tsv (authentic weighted hero pools built from hero.db + raffle.db)
    # Exclude protagonists (country==0) and invalid/non-show heroes; include authentic playable heroes by quality.
    # Quality tiers in OMG3Q: 2=Green, 3=Blue, 4=Purple, 5=Orange, 6=Red, 7=Gold
    raffle_lines: List[str] = []
    _, red_rows = iter_bt_table(db_dir / "raffle.db", "raffle_red_hero")
    red_htids = {rid for rid, _ in red_rows}
    for rid, d in hero_rows:
        country = to_u32(d.get("country"), 0)
        quality = to_u32(d.get("init_quality"), 0)
        is_show = to_u32(d.get("is_show"), 0)
        com_atk = to_u32(d.get("com_atk"), 0)
        angry_atk = to_u32(d.get("angry_atk"), 0)
        if country not in (1, 2, 3, 4) or is_show == 0 or com_atk == 0 or angry_atk == 0:
            continue
        # Only base hero templates (htid < 1000) so players pull authentic recruitable heroes, not promoted skins.
        if rid >= 1000:
            continue
        if quality == 2:
            raffle_lines.append(f"warrior\t{rid}\t{quality}\t{country}\t425")
        elif quality == 3:
            raffle_lines.append(f"warrior\t{rid}\t{quality}\t{country}\t500")
            raffle_lines.append(f"famous\t{rid}\t{quality}\t{country}\t652")
        elif quality == 4:
            raffle_lines.append(f"warrior\t{rid}\t{quality}\t{country}\t75")
            raffle_lines.append(f"famous\t{rid}\t{quality}\t{country}\t300")
            raffle_lines.append(f"pity_purple\t{rid}\t{quality}\t{country}\t100")
        elif quality == 5:
            raffle_lines.append(f"famous\t{rid}\t{quality}\t{country}\t48")
            raffle_lines.append(f"pity_orange\t{rid}\t{quality}\t{country}\t100")
            raffle_lines.append(f"hot\t{rid}\t{quality}\t{country}\t100")
        elif quality >= 6 or rid in red_htids:
            raffle_lines.append(f"red\t{rid}\t{max(quality, 6)}\t{country}\t100")
            raffle_lines.append(f"hot\t{rid}\t{max(quality, 6)}\t{country}\t35")
    write_tsv("authentic_raffle.tsv", "pool\thtid\tquality\tcountry\tweight", raffle_lines)
    print("DONE extracting all 9 authentic DB TSVs.")


if __name__ == "__main__":
    main()
