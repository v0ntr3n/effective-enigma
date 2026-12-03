#!/usr/bin/env python3
"""
Master Exhaustive Cross-System Invariant Verifier (`verify_invariants.py`)
Pillar 4: Formal Verification & Counterexample Search Across the 4-Layer Game Stack:
  1. lua_scripts       (/home/spark/tmp_build/repos_work/lua_scripts)
  2. cobalt-relay      (/home/spark/tmp_build/repos_work/cobalt-relay)
  3. kestrel-canvas    (/home/spark/tmp_build/repos_work/kestrel-canvas)
  4. full_res_pack     (/home/spark/tmp_build/full_res_pack/res)

Strictly read-only over all repositories and assets. Emits `invariants_results.json`.
"""

import json
import os
import time

import verifiers_group1_db_server as g1
import verifiers_group2_protocol_math as g2
import verifiers_group3_lua_ui_fs as g3

BASE_DIR = "/home/spark/tmp_build/ambitious_campaign/pillar_4_invariants"


def main():
    t0 = time.time()
    print("[verify_invariants] Loading precomputed C++20, LuaJIT 2.1, and Rust runtime ground-truth artifacts...")
    lua_facts = json.load(open(os.path.join(BASE_DIR, "lua_runtime_facts.json"), "r", encoding="utf-8"))
    rust_facts = json.load(open(os.path.join(BASE_DIR, "rust_runtime_facts.json"), "r", encoding="utf-8"))
    cpp_wire_facts = json.load(open(os.path.join(BASE_DIR, "cpp_wire_facts.json"), "r", encoding="utf-8"))
    lua_amf3_facts = json.load(open(os.path.join(BASE_DIR, "lua_amf3_wire_facts.json"), "r", encoding="utf-8"))

    print("[verify_invariants] Indexing all 255 SQLite .db files (868 tables)...")
    db_cat = g1.load_all_sqlite_catalog()
    item_s, hero_s, mon_s = g1.extract_all_rust_item_and_hero_literals(rust_facts)

    results = []

    steps = [
        ("I1", lambda: g1.verify_i1_item_referential_integrity(db_cat, lua_facts, rust_facts, item_s)),
        ("I2", lambda: g1.verify_i2_interval_partition(lua_facts, rust_facts)),
        ("I3", lambda: g1.verify_i3_hero_referential_integrity(db_cat, rust_facts, hero_s, mon_s)),
        ("I4", lambda: g1.verify_i4_shop_ware_integrity(db_cat, lua_facts, rust_facts)),
        ("I5", lambda: g2.verify_i5_amf3_bijection(lua_amf3_facts, cpp_wire_facts, rust_facts)),
        ("I6", lambda: g2.verify_i6_strict_rpc_and_callback_shape(lua_facts, rust_facts)),
        ("I7", lambda: g2.verify_i7_s2c_push_compatibility(lua_facts, rust_facts)),
        ("I8", lambda: g2.verify_i8_level_exp_and_fight_force(db_cat, rust_facts)),
        ("I9", lambda: g3.verify_i9_database_readers(db_cat, lua_facts)),
        ("I10", lambda: g3.verify_i10_ui_panel_scene_routing(lua_facts)),
        ("I11", lambda: g3.verify_i11_inheritance_dag(lua_facts)),
        ("I12", lambda: g3.verify_i12_tm_aliases_soundness(lua_facts)),
        ("I13", lambda: g3.verify_i13_lifecycle_balance()),
        ("I14", lambda: g3.verify_i14_pb_ui_layouts()),
        ("I15", lambda: g3.verify_i15_win32_canonicalization()),
        ("I16", lambda: g3.verify_i16_price_type_currency_totality(lua_facts)),
        ("I17", lambda: g3.verify_i17_open_switch_totality(db_cat, rust_facts)),
        ("I18", lambda: g3.verify_i18_headless_pure_lua_amf3_parity(lua_amf3_facts)),
    ]

    for inv_id, fn in steps:
        st = time.time()
        res = fn()
        res["elapsed_sec"] = round(time.time() - st, 3)
        results.append(res)
        print(f"  [{res['id']:3s}] {res['status']:28s} | violations={res['violation_count']:4d} | {res['elapsed_sec']:.2f}s | {res['title']}")

    proved = [r["id"] for r in results if r["status"] == "PROVED_EXHAUSTIVELY"]
    refuted = [r["id"] for r in results if r["status"] == "REFUTED_WITH_COUNTEREXAMPLE"]

    summary = {
        "campaign": "Pillar 4: Formal Cross-System Invariant Mining, Proofs & Counterexample Search",
        "total_invariants": len(results),
        "proved_exhaustively_count": len(proved),
        "refuted_with_counterexample_count": len(refuted),
        "proved_ids": proved,
        "refuted_ids": refuted,
        "sqlite_dbs_scanned": db_cat["total_dbs"],
        "sqlite_tables_scanned": db_cat["total_tables"],
        "sqlite_rows_scanned": db_cat["total_rows"],
        "total_elapsed_sec": round(time.time() - t0, 3),
        "invariants": results,
    }

    out_json = os.path.join(BASE_DIR, "invariants_results.json")
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2, ensure_ascii=False)
    print(f"\n[verify_invariants] Completed in {summary['total_elapsed_sec']}s -> {out_json}")
    print(f"  PROVED_EXHAUSTIVELY ({len(proved)}): {proved}")
    print(f"  REFUTED_WITH_COUNTEREXAMPLE ({len(refuted)}): {refuted}")


if __name__ == "__main__":
    main()
