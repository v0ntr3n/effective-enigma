#!/usr/bin/env python3
"""
Standalone Runtime Counterexample Reproducer (`repro_counterexamples.py`)
Executes live C++20 (`Amf3Module.so` + `cpp_wire_prover`), LuaJIT 2.1 (`lua_scripts`),
Rust (`repro_rust` linked against all 7 `cobalt-relay` crates), Protobuf (`CSGUI_pb2`),
and SQLite 3 queries to reproduce EVERY SINGLE ONE of the 15 `REFUTED_WITH_COUNTEREXAMPLE`
invariants (I1, I2, I3, I5, I6, I7, I9, I10, I11, I13, I14, I15, I16, I17, I18) at runtime.

Strictly read-only over `/home/spark/tmp_build/repos_work/*` and `/home/spark/tmp_build/full_res_pack`.
"""

import json
import os
import sqlite3
import subprocess
import sys

BASE_DIR = "/home/spark/tmp_build/ambitious_campaign/pillar_4_invariants"
LUA_ROOT = "/home/spark/tmp_build/repos_work/lua_scripts"
RES_DIR = "/home/spark/tmp_build/full_res_pack/res"
DB_DIR = os.path.join(RES_DIR, "database")
sys.path.insert(0, os.path.join(BASE_DIR, "proto_gen"))
import CSGUI_pb2  # noqa: E402


LUA_REPRO_SCRIPT = r"""
local SCRIPT_ROOT = "/home/spark/tmp_build/repos_work/lua_scripts"
package.path  = SCRIPT_ROOT .. "/?.lua;" .. SCRIPT_ROOT .. "/?/init.lua;" .. package.path
package.cpath = "/home/spark/tmp_build/ambitious_campaign/pillar_4_invariants/?.so;" .. package.cpath

local amf3_cpp = require("amf3")
local Bootstrap = require("bootstrap.Bootstrap")
local Headless  = require("bootstrap.HeadlessStubs")

Bootstrap.installLuaShims()
Headless.installBitOps(require)
Bootstrap.initGlobals({ mode = "client" })
Bootstrap.installPackageSeeall()
Bootstrap.installRequire({ mode = "client" })

local fatals = {}
_G.Logger = {
  showFatal = function(msg, ...)
    local ok, s = pcall(string.format, tostring(msg), ...)
    fatals[#fatals + 1] = ok and s or tostring(msg)
  end,
  showError = function() end, showWarning = function() end,
  showTrace = function() end, showDebug = function() end,
}

local dummy_mt
dummy_mt = {
  __index = function(_, k)
    if k == "getTable" then return function() return nil end end
    if k == "getPriorityByType" then return function() return -128 end end
    if k == "getGemOpenLevel" then return function() return 999 end end
    if k == "getRowById" then return function() return { require_lv = 999 } end end
    return function() return setmetatable({}, dummy_mt) end
  end
}
for _, cname in ipairs({
  "CCNode", "CCLayer", "CCScene", "CCSprite", "CCDirector", "CCTextureCache",
  "CCNotificationCenter", "CCConfigurationManager", "CConfigurationManager",
  "TouchGroup", "Layout", "Widget", "ImageView", "Button", "Label", "CCArray",
  "CCFadeOut", "CCFadeIn", "CCRepeatForever", "CCSequence", "AudioEngine",
}) do
  _G[cname] = setmetatable({}, dummy_mt)
end
_G.tolua = { isnull = function() return false end, cast = function(o) return o end }
_G.g = _G.g or {}
g.itemConsts     = require("game.consts.ItemConsts")
g.bagConst       = require("game.consts.BagConst")
g.priceTypeConst = require("game.consts.PriceTypeConst")
g.netConst       = require("game.consts.NetConst")
g.netConst_TM    = require("game.game_TM.consts_TM.NetConst")
g.panelNameConst = require("game.consts.PanelNameConst")
g.sceneNameConst = require("game.consts.SceneNameConst")
g.noteConst      = require("game.consts.NoteConst")
g.databaseManager = require("game.manager.DatabaseManager")
local ItemFactory = require("game.struct.item.ItemFactory")
local BagData     = require("game.gamedata.BagData")
local BindableData = require("core.BindableData")

local function fromhex(s)
  return (s:gsub("..", function(cc) return string.char(tonumber(cc, 16)) end))
end
local function tohex(b)
  return (b:gsub(".", function(c) return string.format("%02x", string.byte(c)) end))
end

local out = {}

-- I1: Mainline ItemFactory:getItemTypeByTid(5209005) triggers Logger.showFatal + nil
fatals = {}
local t_5209005 = ItemFactory:getItemTypeByTid(5209005)
out.I1_5209005 = { ret = tostring(t_5209005), fatal = fatals[1] or "" }

-- I2: Witness TIDs 40001, 1500001 (classMap[100]==nil), 1800001 (readerMap[31]==nil), BagData:getItemsByType(24), BagData:getItemByGid(690001)
fatals = {}
local t_40001 = ItemFactory:getItemTypeByTid(40001)
local f_40001 = fatals[1] or ""
local ok_1500001, err_1500001 = pcall(function() return ItemFactory:creatItem(1500001) end)
local ok_1800001, err_1800001 = pcall(function() return ItemFactory:getRecord(1800001) end)
local bd = BagData:new()
local ok_pill24, err_pill24 = pcall(function() return bd:getItemsByType(24) end)
local ok_gid690001, err_gid690001 = pcall(function() return bd:getItemByGid(690001) end)
out.I2 = {
  tid_40001_ret = tostring(t_40001),
  tid_40001_fatal = f_40001,
  tid_1500001_ok = ok_1500001, tid_1500001_err = tostring(err_1500001),
  tid_1800001_ok = ok_1800001, tid_1800001_err = tostring(err_1800001),
  pill24_ok = ok_pill24, pill24_err = tostring(err_pill24),
  gid690001_ok = ok_gid690001, gid690001_err = tostring(err_gid690001),
}

-- I5: Amf3Module.cpp {[0]="zero"} numeric key erasure & catalog re-encoded mixed array `0a0b010331060361036b06037601`
local u0 = amf3_cpp.decode(amf3_cpp.encode({ [0] = "zero" }))
local mixed_after_cat = amf3_cpp.decode(fromhex("0a0b010331060361036b06037601"))
local sub = { x = 9 }
local shared_wire = tohex(amf3_cpp.encode({ sub, sub }))
out.I5 = {
  u0_num_0 = tostring(u0[0]),
  u0_str_0 = tostring(u0["0"]),
  mixed_num_1 = tostring(mixed_after_cat[1]),
  mixed_str_1 = tostring(mixed_after_cat["1"]),
  mixed_len = #mixed_after_cat,
  shared_subtable_wire_hex = shared_wire,
}

-- I6: Nil NetConst keys & permissive `{}` callback crash on CopyProxy_TM:onOneKeyPass
local CopyProxyTM = require("game.game_TM.modules_TM.copy.CopyProxy")
local ok_sweep, err_sweep = pcall(function()
  CopyProxyTM.onOneKeyPass(CopyProxyTM, true, {})
end)
out.I6 = {
  CS_GET_MAIL_DETAIL = tostring(g.netConst.CS_GET_MAIL_DETAIL),
  CS_ACTIVITY_Valentine_RECEIVE = tostring(g.netConst.CS_ACTIVITY_Valentine_RECEIVE),
  TM_CS_HEROSKIN_UPGRADE = tostring(g.netConst_TM.CS_HEROSKIN_UPGRADE),
  onOneKeyPass_empty_table_ok = ok_sweep,
  onOneKeyPass_empty_table_err = tostring(err_sweep),
}

-- I7: TM push constant & Lua 0 truthiness
out.I7 = {
  TM_SC_CHAT_GET_MSG = tostring(g.netConst_TM.SC_CHAT_GET_MSG),
  TM_SC_DAYTASK_UPDATE = tostring(g.netConst_TM.SC_DAYTASK_UPDATE),
  lua_zero_is_truthy = (0 and true or false),
}

-- I9: copyChapterReader fatal & HeadlessStubs createLazyDatabaseManager regex rot
fatals = {}
local _ = g.databaseManager.copyChapterReader
local copy_fatal = fatals[1] or ""
local lazy_dbm = Headless.createLazyDatabaseManager(SCRIPT_ROOT)
local ok_lazy, err_lazy = pcall(function() return lazy_dbm.normalInfoReader:getRowById(10001) end)
out.I9 = {
  copyChapterReader_fatal = copy_fatal,
  lazy_normalInfo_db = tostring(lazy_dbm.normalInfoReader and lazy_dbm.normalInfoReader._dbName or "nil"),
  lazy_ok = ok_lazy, lazy_err = tostring(err_lazy),
}

-- I10: nil heroPanel const & missing TradeScene require
local ok_trade, err_trade = pcall(require, g.sceneNameConst.tradeScene)
out.I10 = {
  heroPanel_const = tostring(g.panelNameConst.heroPanel),
  tradeScene_require_ok = ok_trade,
  tradeScene_require_err = tostring(err_trade),
}

-- I11: 3 orphaned subclasses with missing seeall BaseClass
local r1_ok, r1_err = pcall(require, "game.game_TM.modules_TM.heroFormationOther.component.HeroBuddyView")
local r2_ok, r2_err = pcall(require, "game.game_TM.redDot_TM.MainMenuRedDotTree")
local r3_ok, r3_err = pcall(require, "game.modules.superMapEmper.mapView.maps.SuperMapEmperTiledMap")
out.I11 = {
  heroBuddyView = { ok = r1_ok, err = tostring(r1_err) },
  mainMenuRedDotTree = { ok = r2_ok, err = tostring(r2_err) },
  superMapEmperTiledMap = { ok = r3_ok, err = tostring(r3_err) },
}

-- I13: BaseCopyInfoSprite_TM binds g.mainData_TM.userdata, inherited dispose unbinds g.mainData.userdata
g.mainData = { userdata = BindableData:new() }
g.mainData_TM = { userdata = BindableData:new() }
g.mainData.userdata.execution = 100
g.mainData_TM.userdata.execution = 100
local fired_after_dispose = 0
local fake_sprite = {
  refreshUI = function() fired_after_dispose = fired_after_dispose + 1 end
}
-- Exact ctor bind from game_TM/modules_TM/copy/copyInfo/BaseCopyInfoSprite.lua:29
g.mainData_TM.userdata:bindSetter("execution", fake_sprite.refreshUI, fake_sprite)
local calls_before = fired_after_dispose
-- Exact inherited dispose from game/modules/copy/copyInfo/BaseCopyInfoSprite.lua:224
g.mainData.userdata:unbindSetter(fake_sprite)
-- Mutate TM execution after dispose -> callback STILL fires on disposed sprite!
g.mainData_TM.userdata.execution = 99
out.I13 = {
  calls_on_bind = calls_before,
  calls_after_dispose_mutation = fired_after_dispose,
  leaked_callback_invoked = (fired_after_dispose > calls_before),
}

-- I15: Bootstrap.normalizeModuleName relative-prefix & .lua-suffix bugs
out.I15 = {
  norm_double_dot_slash = Bootstrap.normalizeModuleName("././game/main"),
  norm_single_dot_slash = Bootstrap.normalizeModuleName("./game/main"),
  norm_lua_ext = Bootstrap.normalizeModuleName("game/main.lua"),
}

-- I16: PriceTypeConst ground truth
out.I16 = {
  HERO = g.priceTypeConst.HERO,
  TOWER_COIN = g.priceTypeConst.TOWER_COIN,
  PRESTIGE = g.priceTypeConst.PRESTIGE,
  HERO_SOUL = g.priceTypeConst.HERO_SOUL,
  GOLD_BIND = g.priceTypeConst.GOLD_BIND,
  EXECUTION = g.priceTypeConst.EXECUTION,
}

-- I18: HeadlessStubs pure-Lua AMF3 vs Amf3Module.cpp
local pure_amf3 = Headless.buildPureLuaAmf3()
local d_ok, d_err = pcall(pure_amf3.decode, fromhex("08014279ef8239400000"))
local tr_cpp = amf3_cpp.decode(fromhex("0905010a1307466f6f036104010a010402"))
local tr_lua = pure_amf3.decode(fromhex("0905010a1307466f6f036104010a010402"))
out.I18 = {
  pure_lua_date_ok = d_ok,
  pure_lua_date_err = tostring(d_err),
  cpp_trait_ref_obj2_a = tostring(tr_cpp[2].a),
  pure_lua_trait_ref_obj2_a = tostring(tr_lua[2].a),
  cpp_neg_zero_hex = tohex(amf3_cpp.encode(-0.0)),
  pure_lua_neg_zero_hex = tohex(pure_amf3.encode(-0.0)),
}

-- Minimal JSON serializer
local function to_json(v)
  local tv = type(v)
  if tv == "nil" then return "null"
  elseif tv == "boolean" or tv == "number" then return tostring(v)
  elseif tv == "string" then
    return '"' .. v:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r') .. '"'
  elseif tv == "table" then
    local parts = {}
    for k, val in pairs(v) do
      parts[#parts + 1] = to_json(tostring(k)) .. ":" .. to_json(val)
    end
    table.sort(parts)
    return "{" .. table.concat(parts, ",") .. "}"
  end
  return '"<opaque>"'
end

print(to_json(out))
"""


def main():
    print("[repro_counterexamples] 1/4 Running live Rust counterexample binary (`repro_rust`)...")
    repro_bin = os.path.join(BASE_DIR, "cargo_target/release/repro_rust")
    rust_proc = subprocess.run([repro_bin], capture_output=True, text=True, check=True)
    rust_tr = json.loads(rust_proc.stdout)

    print("[repro_counterexamples] 2/4 Running live LuaJIT 2.1 + C++20 `amf3.so` counterexample harness...")
    lua_proc = subprocess.run(["luajit", "-e", LUA_REPRO_SCRIPT], capture_output=True, text=True, check=True)
    lua_tr = json.loads(lua_proc.stdout.strip().splitlines()[-1])

    print("[repro_counterexamples] 3/4 Checking SQLite 3 & C++ `cpp_wire_facts.json` & `.pb` Protobuf witnesses...")
    conn_item = sqlite3.connect(f"file:{os.path.join(DB_DIR, 'item_normal.db')}?mode=ro", uri=True)
    row_10011 = conn_item.execute("SELECT id FROM item_normal WHERE id=10011").fetchone()
    row_10013 = conn_item.execute("SELECT id FROM item_normal WHERE id=10013").fetchone()
    row_10014 = conn_item.execute("SELECT substr(babeltime,1,45) FROM item_normal WHERE id=10014").fetchone()[0].decode("utf-8", "replace")
    row_17004 = conn_item.execute("SELECT substr(babeltime,1,45) FROM item_normal WHERE id=17004").fetchone()[0].decode("utf-8", "replace")
    conn_item.close()

    conn_sk = sqlite3.connect(f"file:{os.path.join(DB_DIR, 'skill.db')}?mode=ro", uri=True)
    dangling_sk = conn_sk.execute("SELECT id FROM skill WHERE id IN (28301, 28302, 50101, 50102)").fetchall()
    conn_sk.close()

    cpp_wire = json.load(open(os.path.join(BASE_DIR, "cpp_wire_facts.json"), "r", encoding="utf-8"))
    cpp_ext_probe = next(p for p in cpp_wire["probes"] if p["name"] == "externalizable_obj")

    cs_doc = CSGUI_pb2.CSParseBinary()
    pb_path = os.path.join(RES_DIR, "jsonUI/UI_CSTeamBattle_main.pb")
    cs_doc.ParseFromString(open(pb_path, "rb").read())
    pb_missing = []
    def walk_w(tree):
        opt = tree.widgetOptions
        if tree.classname == "ImageView" and opt.HasField("imageViewOptions"):
            rd = opt.imageViewOptions.fileNameData
            if rd.resourceType == 0 and rd.path and not os.path.exists(os.path.join(RES_DIR, rd.path)):
                pb_missing.append({"widget": opt.name, "path": rd.path})
        for ch in tree.children:
            walk_w(ch)
    walk_w(cs_doc.widgetTree)

    print("[repro_counterexamples] 4/4 Asserting all 15 refuted invariant counterexamples...")
    assert row_10011 is None and row_10013 is None
    assert rust_tr["I1"]["before_10014"] == 1 and rust_tr["I1"]["after_10014"] == 0 and rust_tr["I1"]["after_17004"] == 1
    assert rust_tr["I1"]["bag_ware_house_690001_tid"] == 5209005 and lua_tr["I1_5209005"]["ret"] == "nil"
    assert lua_tr["I2"]["tid_40001_ret"] == "nil" and not lua_tr["I2"]["tid_1500001_ok"] and not lua_tr["I2"]["tid_1800001_ok"]
    assert not lua_tr["I2"]["pill24_ok"] and not lua_tr["I2"]["gid690001_ok"]
    assert rust_tr["I3"]["htid_283_valid"] and rust_tr["I3"]["htid_501_valid"] and len(dangling_sk) == 0
    assert lua_tr["I5"]["u0_num_0"] == "nil" and lua_tr["I5"]["u0_str_0"] == "zero"
    assert lua_tr["I5"]["mixed_num_1"] == "nil" and lua_tr["I5"]["mixed_len"] == 0
    assert "unexpected EOF" in rust_tr["I5"]["gameplay_shared_ref_err"] and not cpp_ext_probe["ok"]
    assert lua_tr["I6"]["CS_GET_MAIL_DETAIL"] == "nil" and rust_tr["I6"]["strict_sweep_err"] == "unsupported_method"
    assert not lua_tr["I6"]["onOneKeyPass_empty_table_ok"]
    assert "re.chat.getMsg" in rust_tr["I7"]["tm_chat_emitted_pushes"] and lua_tr["I7"]["TM_SC_CHAT_GET_MSG"] == "re.tmChat.getMsg"
    assert "copy.copy" in lua_tr["I9"]["copyChapterReader_fatal"] and not lua_tr["I9"]["lazy_ok"]
    assert lua_tr["I10"]["heroPanel_const"] == "nil" and not lua_tr["I10"]["tradeScene_require_ok"]
    assert (not lua_tr["I11"]["heroBuddyView"]["ok"]) and (not lua_tr["I11"]["mainMenuRedDotTree"]["ok"]) and (not lua_tr["I11"]["superMapEmperTiledMap"]["ok"])
    assert lua_tr["I13"]["leaked_callback_invoked"] is True
    assert len(pb_missing) > 0
    assert lua_tr["I15"]["norm_double_dot_slash"] == "/game/main" and lua_tr["I15"]["norm_lua_ext"] == "game/main/lua"
    assert "[Int(10)," in rust_tr["I16"]["hero_reward_dto"] and lua_tr["I16"]["TOWER_COIN"] == 10 and lua_tr["I16"]["HERO"] == 5
    assert rust_tr["I17"]["tm_switch_strict_err"] == "unsupported_method" and rust_tr["I17"]["tm_switch_perm_len"] == 0 and rust_tr["I17"]["main_switch_perm_len_at_lv200"] == 57
    assert (not lua_tr["I18"]["pure_lua_date_ok"]) and lua_tr["I18"]["cpp_trait_ref_obj2_a"] == "2" and lua_tr["I18"]["pure_lua_trait_ref_obj2_a"] == "nil"

    combined = {
        "all_15_refuted_invariants_reproduced": True,
        "rust_traces": rust_tr,
        "lua_and_amf3_cpp_traces": lua_tr,
        "sqlite_witnesses": {
            "item_normal_10011": row_10011,
            "item_normal_10013": row_10013,
            "item_normal_10014_csv": row_10014,
            "item_normal_17004_csv": row_17004,
            "skill_db_28301_28302_50101_50102": dangling_sk,
        },
        "cpp_wire_externalizable": cpp_ext_probe,
        "pb_ui_missing_texture_samples": pb_missing[:5],
    }
    out_path = os.path.join(BASE_DIR, "repro_traces.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(combined, f, indent=2, ensure_ascii=False)
    print(f"[repro_counterexamples] SUCCESS: All 15/15 refuted invariants reproduced live -> {out_path}")


if __name__ == "__main__":
    main()
