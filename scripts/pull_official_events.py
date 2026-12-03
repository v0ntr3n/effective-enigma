"""Pull all official VNG vnsg2 events (`activity.getActivityConf([0])`) and save them
directly into the local server's database (`events_db.tsv` + embedded `official_events.tsv`).

Usage:
    python scripts/pull_official_events.py
    python scripts/pull_official_events.py --data-dir runtime_test/data
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

CORE_KEYS = {
    "activity_time_machine",
    "discount",
    "activity_login_reward",
    "activity_recharge_reward",
    "activity_recharge",
    "activity_consume",
    "activity_month_fund",
    "activity_week_fund",
    "activity_recharge_fund",
    "activity_weekly",
    "activity_monthly",
    "activity_beauty",
    "activity_activeTaskShop",
    "activity_8years",
    "battlePass_optional",
}

ROT_MAJOR = {
    "activity_9years",
    "activity_dailyFundDraw",
    "activity_secret_edict",
    "activity_saveGold_exchange",
    "activity_sign_in_joy",
    "activity_festival_return",
    "activity_festival_ceremony",
    "activity_4year_bonfire",
    "activity_6years_exchange",
    "activity_6years_login",
}

ROT_MINI = {
    "activity_jubaopen",
    "activity_sevenstar",
    "activity_heroesTreasure",
    "activity_businessman",
    "activity_jigsaw",
    "activity_festival_fireworks",
    "activity_festival_valentine",
    "activity_festival_yuanxiao",
    "activity_festival_newyear",
    "activity_double_gift",
    "activity_rare_treasure",
}

ROT_GIFT = {
    "activity_recharge_customize",
    "activity_recharge_gift",
    "activity_recharge_rebate",
    "activity_time_limit_recharge",
    "activity_hero_gift",
}

ROT_TASK = {
    "activity_task_copy",
    "activity_task_arena",
    "activity_task_discover",
    "activity_task_rebel",
}


def split_csv_line(line: str) -> list[str] | None:
    out: list[str] = []
    cur: list[str] = []
    in_q = False
    i = 0
    while i < len(line):
        c = line[i]
        if c == "," and not in_q:
            out.append("".join(cur))
            cur = []
        elif c == '"':
            if in_q and i + 1 < len(line) and line[i + 1] == '"':
                cur.append('"')
                i += 1
            else:
                in_q = not in_q
        else:
            cur.append(c)
        i += 1
    if in_q:
        return None
    out.append("".join(cur))
    return out


def clean_csv(csv_s: str) -> str | None:
    lines = [l for l in re.split(r"[\r\n]+", csv_s) if l.strip()]
    if len(lines) < 4:
        return None
    cols = split_csv_line(lines[1])
    deals = split_csv_line(lines[2])
    if not cols or not deals or len(cols) != len(deals) or cols[0] != "id":
        return None
    if any(d not in ("", "0", "array", "array3") for d in deals):
        return None
    kept = [lines[0], lines[1], lines[2]]
    for rl in lines[3:]:
        cells = split_csv_line(rl)
        if not cells or len(cells) != len(cols):
            continue
        id_s = cells[0].strip()
        if not id_s:
            continue
        try:
            if int(id_s) <= 0:
                continue
        except ValueError:
            continue
        kept.append(rl)
    return "\n".join(kept) if len(kept) >= 4 else None


def bucket_for(k: str) -> str:
    if k in CORE_KEYS:
        return "core"
    if k in ROT_MAJOR:
        return "rot_major"
    if k in ROT_MINI:
        return "rot_mini"
    if k in ROT_GIFT:
        return "rot_gift"
    if k in ROT_TASK:
        return "rot_task"
    return "archive"


def pull_live_conf(session_path: str) -> dict:
    sys.path.insert(0, r"D:\AI\OMG3Q")
    import pull_bxh_top as pbt  # type: ignore

    cfg = pbt.PlatformConfig()
    http_client = pbt.PlatformHttpClient(cfg)
    try:
        http_client.fetch_latest_script_version()
    except Exception:
        pass
    cached = pbt.try_load_cached_vng_session(session_path)
    if cached:
        vng_pid, vng_tok = cached
    else:
        vng_pid, vng_tok = http_client.auth_vng_guest()
    try:
        resolved_pid = http_client.exchange_backend_session(vng_pid, vng_tok)
    except Exception:
        vng_pid, vng_tok = http_client.auth_vng_guest()
        resolved_pid = http_client.exchange_backend_session(vng_pid, vng_tok)

    servers = http_client.get_server_list()
    known_gids = {str(s.get("groupid", "")) for s in servers if s.get("groupid")}
    roles = http_client.get_logined_roles(resolved_pid)
    valid_roles = [r for r in roles if str(r.get("groupid", "")) in known_gids] or roles
    auto_create = False
    if valid_roles:
        roles_sorted = sorted(
            valid_roles,
            key=lambda r: pbt._to_int_or_none(r.get("level")) or 0,
            reverse=True,
        )
        sel = str(roles_sorted[0]["groupid"])
    else:
        rec = pbt.pick_recommended_server(servers)
        sel = str(rec["groupid"])
        auto_create = True

    srv = pbt.match_server(servers, sel)
    login_hash = http_client.get_login_hash(resolved_pid, str(srv["groupid"]))
    tcp_host = str(srv.get("host") or login_hash.get("host") or "")
    tcp_port = pbt._to_int_or_none(srv.get("port")) or pbt._to_int_or_none(login_hash.get("port")) or 0
    print(f"[sync] Pulling activity.getActivityConf from {srv.get('name')} ({tcp_host}:{tcp_port})...")
    with pbt.GameRpcClient(tcp_host, tcp_port, timeout=20.0) as rpc:
        rpc.login_session(login_hash, uuid=cfg.uuid, scr_version=cfg.scr_version, auto_create_role=auto_create)
        return rpc.call("activity.getActivityConf", [0])


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    ap = argparse.ArgumentParser(description="Pull official VNG events into local gserver DB")
    ap.add_argument("--input-json", type=Path, default=None, help="Use an existing activity.getActivityConf JSON")
    ap.add_argument("--session", default=r"D:\AI\OMG3Q\profile\vng_session.json", help="Cached VNG session JSON")
    ap.add_argument(
        "--embedded-out",
        type=Path,
        default=repo_root / "cobalt-relay/crates/gserver-gameplay/src/data/official_events.tsv",
    )
    ap.add_argument(
        "--data-dir",
        type=Path,
        default=repo_root / "runtime_test/data",
        help="Local gserver data directory where events_db.tsv is written",
    )
    args = ap.parse_args()

    conf = (
        json.loads(args.input_json.read_text(encoding="utf-8"))
        if args.input_json
        else pull_live_conf(args.session)
    )
    arr = conf.get("arrData", {}) if isinstance(conf, dict) else {}

    rows: list[str] = []
    counts: dict[str, int] = {}
    for k in sorted(arr.keys()):
        if k == "activity_recharge_double":
            continue
        v = arr[k]
        if not isinstance(v, dict):
            continue
        cleaned = clean_csv(str(v.get("data", "") or ""))
        if cleaned is None:
            continue
        st = int(v.get("start_time") or 0)
        et = int(v.get("end_time") or 0)
        dur = max(1, min(30, round((et - st) / 86400.0))) if et > st else 7
        ver = int(v.get("version") or 1)
        bucket = bucket_for(k)
        counts[bucket] = counts.get(bucket, 0) + 1
        esc = cleaned.replace("\\", "\\\\").replace("\t", "\\t").replace("\n", "\\n")
        rows.append(f"{k}\t{dur}\t{bucket}\t{ver}\t{esc}")

    payload = "\n".join(rows) + "\n"
    args.embedded_out.parent.mkdir(parents=True, exist_ok=True)
    args.embedded_out.write_text(payload, encoding="utf-8")
    if args.data_dir:
        args.data_dir.mkdir(parents=True, exist_ok=True)
        (args.data_dir / "events_db.tsv").write_text(payload, encoding="utf-8")

    print(f"[sync] Saved {len(rows)} official events ({len(payload)} bytes) -> {args.embedded_out}")
    print(f"[sync] Buckets: {counts}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
