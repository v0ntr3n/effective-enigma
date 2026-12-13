#!/usr/bin/env python3
"""
UI Auto-Test Bridge Client & DFS Panel/Button Monkey Crawler for GCLIENT + cobalt-relay (gserver).

Supports two workflows:
  1. Interactive / Agent step-by-step commands against a running GCLIENT DevTools port:
       python3 tools/ui_monkey_crawler.py state --addr 127.0.0.1:19090
       python3 tools/ui_monkey_crawler.py tree  --addr 127.0.0.1:19090 --top-only
       python3 tools/ui_monkey_crawler.py open  raffleMainPanel --addr 127.0.0.1:19090
       python3 tools/ui_monkey_crawler.py click Button_draw --addr 127.0.0.1:19090
       python3 tools/ui_monkey_crawler.py gm    "/gold 100000" --addr 127.0.0.1:19090
       python3 tools/ui_monkey_crawler.py screenshot panel.png --addr 127.0.0.1:19090

  2. Automated End-to-End DFS Panel & Button Crawler (attach or auto-spawn gserver + GCLIENT):
       python3 tools/ui_monkey_crawler.py crawl --spawn --max-panels 40 --include-tm \
           --report-json crawl_report.json --report-md crawl_report.md
"""

from __future__ import annotations

import argparse
import concurrent.futures
import json
import os
import pathlib
import re
try:
    import resource
except ImportError:
    resource = None  # type: ignore
import shutil
import signal
import socket
import sqlite3
import subprocess
import sys
import tempfile
import threading
import time
from typing import Any, Dict, List, Optional, Tuple


# ==============================================================================
# Persistent NDJSON-RPC Client over TCP (with automatic reconnect)
# ==============================================================================
class UiDevToolsClient:
    def __init__(self, host: str, port: int, timeout: float = 30.0) -> None:
        self.host = host
        self.port = port
        self.timeout = timeout
        self._sock: Optional[socket.socket] = None
        self._buf = b""
        self._req_id = 0

    @classmethod
    def from_addr(cls, addr: str, timeout: float = 30.0) -> "UiDevToolsClient":
        host, port_s = addr.rsplit(":", 1)
        return cls(host.strip(), int(port_s.strip()), timeout=timeout)

    def connect(self) -> None:
        if self._sock is not None:
            return
        s = socket.create_connection((self.host, self.port), timeout=self.timeout)
        s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        s.settimeout(self.timeout)
        self._sock = s
        self._buf = b""

    def close(self) -> None:
        if self._sock is not None:
            try:
                self._sock.close()
            except OSError:
                pass
            self._sock = None
            self._buf = b""

    def call(self, method: str, params: Optional[Dict[str, Any]] = None, timeout: Optional[float] = None) -> Dict[str, Any]:
        self.connect()
        assert self._sock is not None
        if timeout is not None:
            self._sock.settimeout(timeout)
        else:
            self._sock.settimeout(self.timeout)

        self._req_id += 1
        req_id = self._req_id
        payload = json.dumps({"id": req_id, "method": method, "params": params or {}}, ensure_ascii=False) + "\n"
        self._sock.sendall(payload.encode("utf-8"))

        while True:
            nl = self._buf.find(b"\n")
            if nl != -1:
                line = self._buf[:nl].strip()
                self._buf = self._buf[nl + 1 :]
                if not line:
                    continue
                resp = json.loads(line.decode("utf-8", errors="replace"))
                return resp
            chunk = self._sock.recv(65536)
            if not chunk:
                self.close()
                raise ConnectionError("GCLIENT UiDevToolsServer closed connection")
            self._buf += chunk


# ==============================================================================
# Safety Filters & Widget Ordering Heuristics
# ==============================================================================
SKIP_PANEL_KEY_RE = re.compile(
    r"(?:test|debug|leoTest|cropper|login|createUser|startupLogo|startupLoading|"
    r"fightNumber|sdk|webview|notice|bindPhone|share|apple|qrCode|video|recordPlay|"
    r"chatCheckQuestion|chatPlayerDetail|dailyCopy|legionAnnouncement|legionCheckMember|legionCopy|legionCross|legionBattle|legionMember|legionPassword|legionResetPassword|legionSetting|legionStrongh|playerTitlePanel|^arm(?!ColorGoldRoute)|^awake(?!ColorGoldRoute|Copy)|GameAssistantFiltrate|fcStrengthenPanel)",
    re.IGNORECASE,
)

DESTRUCTIVE_WIDGET_RE = re.compile(
    r"(?:logout|quit|exitgame|switchaccount|relogin|backtologin|deleteaccount|"
    r"unbind|sdk|pay_real|webview|record_share|share_btn)",
    re.IGNORECASE,
)

CLOSE_WIDGET_RE = re.compile(
    r"(?:close|back|return|exit|cancel|guanbi|fanhui|btn_x$)",
    re.IGNORECASE,
)

DEFAULT_GM_SEED_COMMANDS = [
    "/level 90",
    "/vip 12",
    "/gold 5000000",
    "/silver 90000000",
    "/heal",
    "/item 16011 50",
    "/item 16012 50",
    "/item 16013 50",
    "/item 22102 50",
    "/item 10014 30",
    "/item 10028 20",
    "/item 100001 2",
    "/item 400001 2",
    "/item 600001 2",
    "/hero 101",
    "/hero 305",
]


def _as_list(val: Any) -> List[Any]:
    if isinstance(val, list):
        return val
    return []


def is_close_or_back_widget(w: Dict[str, Any]) -> bool:
    name = str(w.get("name") or "")
    text = str(w.get("text") or "")
    if CLOSE_WIDGET_RE.search(name):
        return True
    if text in {"Đóng", "Thoát", "Trở về", "Quay lại", "Hủy", "关闭", "返回", "取消"}:
        return True
    return False


def is_safe_widget_to_click(w: Dict[str, Any]) -> bool:
    if not w.get("visible", True):
        return False
    if not w.get("touch_enabled", False) and w.get("kind") != "list_cell":
        return False
    name = str(w.get("name") or "")
    sel = str(w.get("selector") or "")
    if DESTRUCTIVE_WIDGET_RE.search(name) or DESTRUCTIVE_WIDGET_RE.search(sel):
        return False
    return True


def sort_widgets_for_crawl(widgets: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    """Order widgets so tabs & inner action buttons run BEFORE close/back buttons."""
    def priority_key(w: Dict[str, Any]) -> Tuple[int, int]:
        name = str(w.get("name") or "").lower()
        kind = str(w.get("kind") or "")
        if is_close_or_back_widget(w):
            return (3, int(w.get("id") or 0))
        if "tab" in name or kind == "checkbox":
            return (0, int(w.get("id") or 0))
        if kind == "list_cell":
            return (2, int(w.get("id") or 0))
        return (1, int(w.get("id") or 0))

    return sorted(widgets, key=priority_key)


# ==============================================================================
# Process Spawner for Self-Contained `gserver` + `GCLIENT` Headless Runs
# ==============================================================================
class ManagedStack:
    def __init__(
        self,
        repo_root: pathlib.Path,
        work_dir: pathlib.Path,
        gserver_bin: pathlib.Path,
        gclient_bin: pathlib.Path,
        resources_dir: pathlib.Path,
        syslibs_dir: Optional[pathlib.Path] = None,
    ) -> None:
        self.repo_root = repo_root
        self.work_dir = work_dir
        self.gserver_bin = gserver_bin
        self.gclient_bin = gclient_bin
        self.resources_dir = resources_dir
        self.syslibs_dir = syslibs_dir
        self.gserver_proc: Optional[subprocess.Popen] = None
        self.gclient_proc: Optional[subprocess.Popen] = None
        self._gserver_out: Optional[Any] = None
        self._gclient_out: Optional[Any] = None
        self.http_addr: str = ""
        self.tcp_addr: str = ""
        self.devtools_addr: str = ""

    def start(self, pid_name: str = "ui_crawler_bot") -> str:
        server_data = self.work_dir / "server_data"
        profile_dir = self.work_dir / "profile"
        xvfb_tmp = self.work_dir / "xvfb_tmp"
        server_data.mkdir(parents=True, exist_ok=True)
        profile_dir.mkdir(parents=True, exist_ok=True)
        xvfb_tmp.mkdir(parents=True, exist_ok=True)

        server_toml = self.work_dir / "server.toml"
        server_toml.write_text(
            f'http_bind = "127.0.0.1:0"\n'
            f'tcp_bind = "127.0.0.1:0"\n'
            f'data_dir = "{server_data.as_posix()}"\n'
            f'strict_all = true\n',
            encoding="utf-8",
        )

        gserver_log = self.work_dir / "gserver.log"
        gserver_out = gserver_log.open("w", encoding="utf-8")
        def _disable_core_dump() -> None:
            if resource is not None:
                try:
                    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
                except Exception:
                    pass

        _disable_core_dump()
        self.gserver_proc = subprocess.Popen(
            [str(self.gserver_bin), "--config", str(server_toml), "--print-bound-addrs"],
            cwd=str(self.repo_root),
            stdout=gserver_out,
            stderr=subprocess.STDOUT,
            start_new_session=True,
            preexec_fn=_disable_core_dump if os.name != "nt" else None,
        )

        ready_re = re.compile(r"GSERVER_READY\s+http=(\S+)\s+tcp=(\S+)")
        deadline = time.time() + 25.0
        while time.time() < deadline:
            if self.gserver_proc.poll() is not None:
                raise RuntimeError(f"gserver exited early ({self.gserver_proc.returncode}):\n{gserver_log.read_text(errors='replace')}")
            txt = gserver_log.read_text(encoding="utf-8", errors="replace")
            m = ready_re.search(txt)
            if m:
                self.http_addr = m.group(1)
                self.tcp_addr = m.group(2)
                break
            time.sleep(0.2)
        if not self.http_addr or not self.tcp_addr:
            raise RuntimeError(f"Timed out waiting for GSERVER_READY:\n{gserver_log.read_text(errors='replace')}")

        game_host, game_port = self.tcp_addr.rsplit(":", 1)
        port_file = self.work_dir / "devtools_port.txt"
        if port_file.exists():
            port_file.unlink()

        env = os.environ.copy()
        env["TMPDIR"] = str(xvfb_tmp)
        env["ALSOFT_DRIVERS"] = "null"
        env["SDL_AUDIODRIVER"] = "dummy"
        env["KESTREL_MUTE"] = "1"
        env["GCLIENT_AUTH_URL"] = f"http://{self.http_addr}"
        env["GCLIENT_HEADLESS"] = "1"
        env["GCLIENT_AUTO_GUEST"] = "1"
        if self.syslibs_dir and self.syslibs_dir.is_dir():
            prev_ld = env.get("LD_LIBRARY_PATH", "")
            env["LD_LIBRARY_PATH"] = f"{self.syslibs_dir}:{prev_ld}" if prev_ld else str(self.syslibs_dir)

        cmd: List[str] = []
        if sys.platform.startswith("linux") and not env.get("DISPLAY"):
            xvfb = shutil.which("xvfb-run")
            if xvfb:
                cmd.extend([xvfb, "-a", "-s", "-screen 0 1280x720x24"])

        cmd.extend([
            str(self.gclient_bin),
            "--skip-hotupdate",
            "--mute",
            "--mapi-url", f"http://{self.http_addr}",
            "--game-host", game_host,
            "--game-port", game_port,
            "--pid", pid_name,
            "--resources-dir", str(self.resources_dir),
            "--profile-dir", str(profile_dir),
            "--devtools-port", "0",
            "--devtools-port-file", str(port_file),
        ])

        gclient_log = self.work_dir / "gclient.log"
        gclient_out = gclient_log.open("w", encoding="utf-8")
        self.gclient_proc = subprocess.Popen(
            cmd,
            cwd=str(self.repo_root),
            env=env,
            stdout=gclient_out,
            stderr=subprocess.STDOUT,
            start_new_session=True,
            preexec_fn=_disable_core_dump if os.name != "nt" else None,
        )

        dt_deadline = time.time() + 40.0
        while time.time() < dt_deadline:
            if self.gclient_proc.poll() is not None:
                raise RuntimeError(f"GCLIENT exited early ({self.gclient_proc.returncode}):\n{gclient_log.read_text(errors='replace')[-3000:]}")
            if port_file.is_file():
                addr_txt = port_file.read_text(encoding="utf-8", errors="replace").strip()
                if ":" in addr_txt:
                    self.devtools_addr = addr_txt
                    break
            time.sleep(0.25)

        if not self.devtools_addr:
            raise RuntimeError(f"Timed out waiting for UI_DEVTOOLS_READY:\n{gclient_log.read_text(errors='replace')[-3000:]}")

        return self.devtools_addr

    def stop(self, client: Optional[UiDevToolsClient] = None) -> None:
        if client is not None:
            try:
                client.call("quit", {"code": 0}, timeout=2.0)
            except Exception:
                pass
            client.close()

        for proc in (self.gclient_proc, self.gserver_proc):
            if proc is not None and proc.poll() is None:
                try:
                    os.killpg(os.getpgid(proc.pid), signal.SIGTERM)
                except Exception:
                    try:
                        proc.terminate()
                    except Exception:
                        pass
                try:
                    proc.wait(timeout=4.0)
                except Exception:
                    try:
                        os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
                    except Exception:
                        try:
                            proc.kill()
                        except Exception:
                            pass


# ==============================================================================
# DFS Panel & Button Crawler
# ==============================================================================
def run_dfs_crawl(
    client: UiDevToolsClient,
    *,
    panel_filter: Optional[str] = None,
    max_panels: int = 35,
    max_clicks_per_panel: int = 12,
    max_child_clicks: int = 2,
    include_tm: bool = False,
    time_scale: float = 4.0,
    seed_gm: bool = True,
    uname: str = "UiBotCrawl",
    screenshot_dir: Optional[pathlib.Path] = None,
) -> Dict[str, Any]:
    started_at = time.time()

    # 1. Ensure logged in & settled at MainScene
    st_resp = client.call("get_state")
    st = st_resp.get("result") or {}
    if not st.get("uid"):
        print(f"[CRAWLER] Logging into MainScene as '{uname}'...", flush=True)
        login_resp = client.call("login_and_enter", {"uname": uname, "sex": 1, "timeout_ms": 45000}, timeout=55.0)
        if not login_resp.get("ok"):
            raise RuntimeError(f"login_and_enter failed: {json.dumps(login_resp, ensure_ascii=False)}")
        st = login_resp.get("result") or {}
        print(f"[CRAWLER] Logged in! uid={st.get('uid')} scene={st.get('cur_scene')}", flush=True)

    if time_scale != 1.0:
        client.call("set_time_scale", {"scale": time_scale})

    if seed_gm:
        print(f"[CRAWLER] Seeding account with {len(DEFAULT_GM_SEED_COMMANDS)} GM commands...", flush=True)
        client.call("gm_and_settle", {"cmds": DEFAULT_GM_SEED_COMMANDS, "min_frames": 4, "timeout_ms": 6000})
        client.call("close_all_panels")

    client.call("clear_telemetry")

    panels_info = (client.call("list_panels").get("result") or {})
    filter_re = re.compile(panel_filter, re.IGNORECASE) if panel_filter else None

    modes_to_crawl: List[Tuple[bool, List[Dict[str, Any]]]] = [
        (False, _as_list(panels_info.get("panels"))),
    ]
    if include_tm:
        modes_to_crawl.append((True, _as_list(panels_info.get("tm_panels"))))

    panel_reports: List[Dict[str, Any]] = []
    all_lua_errors: List[Dict[str, Any]] = []
    all_rpc_errors: List[Dict[str, Any]] = []
    all_visual_errors: List[Dict[str, Any]] = []
    seen_visual_keys: set[Tuple[str, str, str, str]] = set()
    unique_rpcs: set[str] = set()
    total_widgets_seen = 0
    total_clicks = 0
    total_child_popups = 0
    total_rpcs_fired = 0

    def record_visual_list(mode_lbl: str, panel_lbl: str, step_lbl: str, vlist: List[Dict[str, Any]]) -> int:
        added = 0
        for ve in vlist:
            dedup_key = (
                mode_lbl,
                panel_lbl,
                str(ve.get("selector") or ""),
                str(ve.get("asset") or ""),
            )
            if dedup_key not in seen_visual_keys:
                seen_visual_keys.add(dedup_key)
                all_visual_errors.append({
                    "mode": mode_lbl,
                    "panel": panel_lbl,
                    "step": step_lbl,
                    **ve,
                })
                added += 1
        return added

    if screenshot_dir is not None:
        screenshot_dir.mkdir(parents=True, exist_ok=True)

    for is_tm, raw_list in modes_to_crawl:
        if is_tm:
            print("[CRAWLER] Entering Time Machine (mainScene_TM)...", flush=True)
            tm_resp = client.call("enter_tm", {"timeout_ms": 20000}, timeout=25.0)
            if not tm_resp.get("ok"):
                all_lua_errors.append({
                    "phase": "enter_tm",
                    "error": tm_resp.get("error") or "enter_tm_failed",
                })
                continue
            raw_list = (client.call("list_panels").get("result") or {}).get("tm_panels") if isinstance((client.call("list_panels").get("result") or {}).get("tm_panels"), list) else []

        candidates: List[Dict[str, Any]] = []
        for entry in raw_list:
            key = str(entry.get("key") or "")
            if not entry.get("registered", False) or entry.get("is_scene", False):
                continue
            if SKIP_PANEL_KEY_RE.search(key):
                continue
            if filter_re and not (filter_re.search(key) or filter_re.search(str(entry.get("module") or ""))):
                continue
            candidates.append(entry)

        # Prioritize primary standalone feature panels ahead of secondary sub-dialogs/tips that require open args
        PRIORITY_RE = re.compile(
            r"^(bagItemPanel|bagEquipPanel|mailPanel|friendPanel|raffleMainPanel|shopMainPanel|shopPanel|"
            r"babelTowerMainPanel|arenaMainPanel|arenaPanel|taskPanel|achievementPanel|mineMainPanel|"
            r"actFirstGiftPanel|vipPanel|userInfoPanel|chatPanel|chatFacePanel|ranklistMainPanel|"
            r"famousHeroBookPanel|changeHeadFramePanel|legionJoinPanel|legionCreatePanel|tmArenaMainPanel|dotaMainPanel)$",
            re.IGNORECASE,
        )
        SUBDIALOG_RE = re.compile(r"(BuyPanel|TipPanel|TipsPanel|RewardPanel|PreviewPanel|RulePanel|LogPanel|DetailPanel|ChoosePanel|OtherPanel|OkPanel|LightenPanel|AttrPanel|PopPanel|FullTip|Compose|BatchUsePanel|FragmentSellPanel|GuidePanel)$")
        def _is_subdialog(e: Dict[str, Any]) -> bool:
            k = str(e.get("key") or "")
            m = str(e.get("module") or "")
            return bool(SUBDIALOG_RE.search(k) or ".components." in m or "/components/" in m)
        candidates.sort(key=lambda e: (
            0 if PRIORITY_RE.search(str(e.get("key") or "")) and not _is_subdialog(e) else
            (2 if _is_subdialog(e) else 1),
            str(e.get("key") or ""),
        ))
        selected_panels = candidates[:max_panels]
        mode_tag = "TM" if is_tm else "MAIN"

        # Baseline HUD & Town Scene Visual Integrity Check (catches missing MainScene HUD / '+' button / plist frames!)
        client.call("ensure_main_scene", {"tm": is_tm}, timeout=10.0)
        hud_audit = (client.call("audit_visuals", {"top_panel_only": False}).get("result") or {})
        hud_vis_errs = record_visual_list(mode_tag, "MainScene_HUD", "scene_hud", _as_list(hud_audit.get("visual_errors")))
        for ae in _as_list(hud_audit.get("asset_load_errors")):
            record_visual_list(mode_tag, "MainScene_HUD", "asset_load", [{
                "selector": str(ae.get("detail") or ae.get("category") or "SpriteFrameCache"),
                "name": str(ae.get("category") or ""),
                "kind": "AssetLoad",
                "reason": f"missing_{ae.get('category', 'asset')}",
                "asset": str(ae.get("asset") or ""),
            }])
        if screenshot_dir is not None:
            client.call("screenshot", {"path": str((screenshot_dir / f"00_{mode_tag}_MainScene.png").resolve())})

        # Also exercise the MainScene '+' ("Thêm" / Panel_more) drawer directly!
        more_resp = client.call("click_and_settle", {"name": "Panel_more", "min_frames": 3, "quiet_frames": 2, "timeout_ms": 3000})
        if more_resp.get("ok"):
            total_clicks += 1
            mres = more_resp.get("result") or {}
            record_visual_list(mode_tag, "MainScene_HUD", "click:Panel_more", _as_list(mres.get("visual_errors")))
            for le in _as_list(mres.get("lua_errors")):
                all_lua_errors.append({"mode": mode_tag, "panel": "MainScene_HUD", "widget": "Panel_more", **le})
            # Close the '+' drawer back to clean HUD state
            client.call("click_and_settle", {"name": "Panel_more", "min_frames": 3, "quiet_frames": 2, "timeout_ms": 3000})

        print(f"[CRAWLER] {mode_tag} MainScene HUD visual_err={hud_vis_errs}; crawling {len(selected_panels)}/{len(candidates)} {mode_tag} panels...", flush=True)

        for idx, pinfo in enumerate(selected_panels, 1):
            pkey = str(pinfo["key"])
            pmod = str(pinfo["module"])

            client.call("ensure_main_scene", {"tm": is_tm}, timeout=10.0)
            open_resp = client.call(
                "open_and_settle",
                {"panel": pkey, "tm": is_tm, "unlock_switch": True, "min_frames": 3, "quiet_frames": 2, "timeout_ms": 4000},
                timeout=12.0,
            )
            open_res = open_resp.get("result") or {}
            open_ok = bool(open_resp.get("ok"))

            for r in _as_list(open_res.get("rpcs")):
                total_rpcs_fired += 1
                unique_rpcs.add(str(r.get("method") or ""))
            for le in _as_list(open_res.get("lua_errors")):
                all_lua_errors.append({"mode": mode_tag, "panel": pkey, "step": "open", **le})
            for re_err in _as_list(open_res.get("rpc_errors")):
                all_rpc_errors.append({"mode": mode_tag, "panel": pkey, "step": "open", **re_err})
            open_vis_cnt = record_visual_list(mode_tag, pkey, "open", _as_list(open_res.get("visual_errors")))

            if screenshot_dir is not None and open_ok:
                client.call("screenshot", {"path": str((screenshot_dir / f"{idx:02d}_{mode_tag}_{pkey}.png").resolve())})

            p_report: Dict[str, Any] = {
                "mode": mode_tag,
                "key": pkey,
                "module": pmod,
                "open_ok": open_ok,
                "open_rpcs": [r.get("method") for r in (_as_list(open_res.get("rpcs")))],
                "widgets_discovered": 0,
                "buttons_clicked": [],
                "lua_errors": len(_as_list(open_res.get("lua_errors"))),
                "rpc_errors": len(_as_list(open_res.get("rpc_errors"))),
                "visual_errors": open_vis_cnt,
            }

            if open_ok and open_res.get("top_panel"):
                parent_panel_name = str(open_res.get("top_panel"))
                tree = (client.call("get_ui_tree", {"top_panel_only": True}).get("result") or {})
                raw_widgets = _as_list(tree.get("widgets"))
                p_report["widgets_discovered"] = len(raw_widgets)
                total_widgets_seen += len(raw_widgets)

                ordered = [w for w in sort_widgets_for_crawl(raw_widgets) if is_safe_widget_to_click(w)]
                # Keep close/back button at the very end even if slicing by max_clicks_per_panel
                non_close = [w for w in ordered if not is_close_or_back_widget(w)]
                close_btns = [w for w in ordered if is_close_or_back_widget(w)]
                plan = non_close[: max(0, max_clicks_per_panel - (1 if close_btns else 0))]
                if close_btns:
                    plan.append(close_btns[0])

                for w in plan:
                    # Verify parent panel is still active before clicking next sibling button
                    cur_tree = (client.call("get_ui_tree", {"top_panel_only": True}).get("result") or {})
                    cur_scene = str(cur_tree.get("cur_scene") or "")
                    cur_top = cur_tree.get("top_panel")

                    expected_main = "_TM" in cur_scene if is_tm else ("mainScene" in cur_scene or "MainScene" in cur_scene)
                    if not expected_main:
                        client.call("ensure_main_scene", {"tm": is_tm}, timeout=10.0)
                        client.call("open_and_settle", {"panel": pkey, "tm": is_tm, "unlock_switch": True, "min_frames": 2, "timeout_ms": 3000})
                    elif cur_top != parent_panel_name:
                        # Close any child popup left over, or re-open parent if closed early
                        if cur_top is not None:
                            client.call("close_top_panel")
                            cur_top2 = (client.call("get_state").get("result") or {}).get("top_panel")
                            if cur_top2 != parent_panel_name:
                                client.call("close_all_panels")
                                client.call("open_and_settle", {"panel": pkey, "tm": is_tm, "unlock_switch": True, "min_frames": 2, "timeout_ms": 3000})
                        else:
                            client.call("open_and_settle", {"panel": pkey, "tm": is_tm, "unlock_switch": True, "min_frames": 2, "timeout_ms": 3000})

                    click_resp = client.call(
                        "click_and_settle",
                        {
                            "selector": w["selector"],
                            "name": w["name"],
                            "min_frames": 2,
                            "quiet_frames": 2,
                            "timeout_ms": 3500,
                        },
                        timeout=10.0,
                    )
                    cres = click_resp.get("result") or {}
                    if click_resp.get("ok"):
                        total_clicks += 1

                    c_rpcs = [str(r.get("method") or "") for r in (_as_list(cres.get("rpcs")))]
                    for m_name in c_rpcs:
                        total_rpcs_fired += 1
                        unique_rpcs.add(m_name)

                    c_lerrs = _as_list(cres.get("lua_errors"))
                    c_rerrs = _as_list(cres.get("rpc_errors"))
                    for le in c_lerrs:
                        all_lua_errors.append({"mode": mode_tag, "panel": pkey, "widget": w["selector"], **le})
                    for re_err in c_rerrs:
                        all_rpc_errors.append({"mode": mode_tag, "panel": pkey, "widget": w["selector"], **re_err})

                    p_report["lua_errors"] += len(c_lerrs)
                    p_report["rpc_errors"] += len(c_rerrs)
                    p_report["visual_errors"] += record_visual_list(
                        mode_tag, pkey, f"click:{w['name']}", _as_list(cres.get("visual_errors"))
                    )
                    p_report["buttons_clicked"].append({
                        "selector": w["selector"],
                        "name": w["name"],
                        "kind": w["kind"],
                        "text": w.get("text") or "",
                        "ok": bool(click_resp.get("ok")),
                        "rpcs": c_rpcs,
                        "toasts": [t.get("text") for t in (_as_list(cres.get("toasts")))],
                        "new_top_panel": cres.get("top_panel"),
                    })

                    # If clicking opened a child popup, inspect & exercise up to max_child_clicks inside it!
                    after_top = cres.get("top_panel")
                    if after_top and after_top != parent_panel_name and max_child_clicks > 0:
                        total_child_popups += 1
                        child_tree = (client.call("get_ui_tree", {"top_panel_only": True}).get("result") or {})
                        child_widgets = [
                            cw for cw in sort_widgets_for_crawl(_as_list(child_tree.get("widgets")))
                            if is_safe_widget_to_click(cw)
                        ]
                        for cw in child_widgets[:max_child_clicks]:
                            cw_resp = client.call(
                                "click_and_settle",
                                {"selector": cw["selector"], "name": cw["name"], "min_frames": 2, "quiet_frames": 2, "timeout_ms": 3000},
                                timeout=8.0,
                            )
                            cw_res = cw_resp.get("result") or {}
                            if cw_resp.get("ok"):
                                total_clicks += 1
                            for r in _as_list(cw_res.get("rpcs")):
                                total_rpcs_fired += 1
                                unique_rpcs.add(str(r.get("method") or ""))
                            for le in _as_list(cw_res.get("lua_errors")):
                                all_lua_errors.append({"mode": mode_tag, "panel": after_top, "widget": cw["selector"], **le})
                                p_report["lua_errors"] += 1
                            for re_err in _as_list(cw_res.get("rpc_errors")):
                                all_rpc_errors.append({"mode": mode_tag, "panel": after_top, "widget": cw["selector"], **re_err})
                                p_report["rpc_errors"] += 1
                            p_report["visual_errors"] += record_visual_list(
                                mode_tag, after_top, f"child_click:{cw['name']}", _as_list(cw_res.get("visual_errors"))
                            )
                        client.call("close_top_panel")

            client.call("close_all_panels")
            panel_reports.append(p_report)
            print(
                f"  [{idx:02d}/{len(selected_panels):02d}][{mode_tag}] {pkey}: "
                f"open={open_ok} widgets={p_report['widgets_discovered']} "
                f"clicked={len(p_report['buttons_clicked'])} "
                f"lua_err={p_report['lua_errors']} rpc_err={p_report['rpc_errors']} vis_err={p_report['visual_errors']}",
                flush=True,
            )

        if is_tm:
            client.call("exit_tm", {"timeout_ms": 8000}, timeout=12.0)

    client.call("set_time_scale", {"scale": 1.0})
    duration_sec = round(time.time() - started_at, 2)

    return {
        "summary": {
            "duration_sec": duration_sec,
            "panels_crawled": len(panel_reports),
            "panels_opened_ok": sum(1 for p in panel_reports if p["open_ok"]),
            "widgets_discovered": total_widgets_seen,
            "buttons_clicked": total_clicks,
            "child_popups_exercised": total_child_popups,
            "total_rpcs_triggered": total_rpcs_fired,
            "unique_rpc_methods": len(unique_rpcs),
            "lua_error_count": len(all_lua_errors),
            "rpc_error_count": len(all_rpc_errors),
            "visual_error_count": len(all_visual_errors),
        },
        "unique_rpcs": sorted(unique_rpcs),
        "lua_errors": all_lua_errors,
        "rpc_errors": all_rpc_errors,
        "visual_errors": all_visual_errors,
        "panels": panel_reports,
    }


# ==============================================================================
# Sandbox Spawner (SQLite backup-API clone + isolated 12413/8161 ports)
# ==============================================================================
def _wait_tcp_port(host: str, port: int, timeout: float = 20.0) -> bool:
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            with socket.create_connection((host, port), timeout=1.0):
                return True
        except OSError:
            time.sleep(0.2)
    return False


def _clone_sqlite_db(src_db: pathlib.Path, dst_db: pathlib.Path) -> bool:
    """Safely clone a live SQLite DB (including WAL state) using sqlite3.Connection.backup()."""
    if not src_db.is_file():
        return False
    dst_db.parent.mkdir(parents=True, exist_ok=True)
    src_con = sqlite3.connect(f"file:{src_db}?mode=ro", uri=True, timeout=10.0)
    try:
        dst_con = sqlite3.connect(str(dst_db))
        try:
            src_con.backup(dst_con)
            dst_con.commit()
        finally:
            dst_con.close()
    finally:
        src_con.close()
    return True


def _detect_default_binaries(repo_root: pathlib.Path) -> Dict[str, Optional[pathlib.Path]]:
    """Auto-detect Windows or Linux gserver / GCLIENT / resources / override paths."""
    is_win = os.name == "nt"
    if is_win:
        gserver_candidates = [
            repo_root / "cobalt-relay" / "target" / "release" / "gserver.exe",
            repo_root / "cobalt-relay" / "target" / "debug" / "gserver.exe",
        ]
        gclient_candidates = [
            repo_root.parent / "gclient-axmol-win64-release" / "GCLIENT.exe",
            repo_root / "kestrel-canvas" / "build" / "bin" / "gclient" / "GCLIENT.exe",
        ]
        override_candidates = [repo_root.parent / "platform_override"]
        resources_candidates = [
            repo_root.parent / "Resources_Axmol_Converted" / "Resources",
        ]
    else:
        gserver_candidates = [
            pathlib.Path("/home/spark/cargo_target/debug/gserver"),
            repo_root / "cobalt-relay" / "target" / "release" / "gserver",
            repo_root / "cobalt-relay" / "target" / "debug" / "gserver",
        ]
        gclient_candidates = [
            pathlib.Path("/home/spark/enigma_shared/kestrel_build/bin/gclient/GCLIENT"),
            repo_root / "kestrel-canvas" / "build" / "bin" / "gclient" / "GCLIENT",
        ]
        override_candidates = []
        resources_candidates = [pathlib.Path("/home/spark/enigma_shared/live_resources")]

    def _first(env_key: str, cands: List[pathlib.Path]) -> Optional[pathlib.Path]:
        ev = os.environ.get(env_key)
        if ev:
            return pathlib.Path(ev)
        for c in cands:
            if c.exists():
                return c
        return cands[0] if cands else None

    return {
        "gserver": _first("GSERVER_BIN", gserver_candidates),
        "gclient": _first("GCLIENT_BIN", gclient_candidates),
        "resources": _first("KESTREL_RESOURCES_DIR", resources_candidates),
        "base_assets": _first("KESTREL_BASE_ASSETS_DIR", override_candidates),
    }


def _prepare_sandbox_platform_override(
    work_dir: pathlib.Path,
    base_assets_dir: Optional[pathlib.Path],
    repo_root: pathlib.Path,
    http_port: int,
    tcp_port: int,
) -> pathlib.Path:
    """Create isolated work_dir/platform_override with config.json & game_config.json rewritten to sandbox ports."""
    dst_root = work_dir / "platform_override"
    dst_plat = dst_root / "platform"
    src_candidates: List[pathlib.Path] = []
    if base_assets_dir is not None:
        src_candidates.append(base_assets_dir)
    src_candidates.extend([
        repo_root / "platform_override",
        repo_root.parent / "platform_override",
    ])
    src_root = next((p for p in src_candidates if p.is_dir()), None)
    if src_root is not None:
        shutil.copytree(src_root, dst_root, dirs_exist_ok=True)
    dst_plat.mkdir(parents=True, exist_ok=True)

    sandbox_http = f"http://127.0.0.1:{http_port}"
    url_port_re = re.compile(r"http://127\.0\.0\.1:\d+")

    def _rewrite_json(path: pathlib.Path, defaults: Dict[str, Any]) -> None:
        if path.is_file():
            try:
                data = json.loads(path.read_text(encoding="utf-8"))
            except Exception:
                data = dict(defaults)
        else:
            data = dict(defaults)
        if isinstance(data, dict):
            for k, v in list(data.items()):
                if isinstance(v, str) and (":12412" in v or url_port_re.search(v)):
                    v2 = v.replace(":12412", f":{http_port}")
                    v2 = url_port_re.sub(sandbox_http, v2)
                    data[k] = v2
            if "game_host" in data:
                data["game_host"] = "127.0.0.1"
            if "game_port" in data:
                data["game_port"] = str(tcp_port) if isinstance(data["game_port"], str) else tcp_port
        path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    _rewrite_json(
        dst_plat / "config.json",
        {
            "pl": "android",
            "os": "android",
            "gn": "vnsg2",
            "key": "2A0ce68806G8aJ58Mo6_vnsg2@OmZHv",
            "userCenterName": "Win32Local",
            "debug": "0",
            "isAd": "0",
            "isStandAlone": "0",
            "isSimulation": "0",
            "simulateHashHost": sandbox_http,
        },
    )
    _rewrite_json(
        dst_plat / "game_config.json",
        {
            "host": sandbox_http,
            "host_debug": sandbox_http,
            "log_host": sandbox_http,
            "log_host_debug": sandbox_http,
            "pushurl": f"{sandbox_http}/push",
            "gn": "vnsg2",
            "language": "vi_VN",
        },
    )
    repo_scripts = repo_root / "lua_scripts"
    dst_scripts = dst_root / "scripts"
    if repo_scripts.is_dir() and not dst_scripts.exists():
        try:
            if os.name == "nt":
                subprocess.run(
                    ["cmd", "/c", "mklink", "/J", str(dst_scripts), str(repo_scripts)],
                    check=True,
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
            else:
                os.symlink(repo_scripts, dst_scripts, target_is_directory=True)
        except Exception:
            shutil.copytree(repo_scripts, dst_scripts, dirs_exist_ok=True)
    return dst_root


class SandboxStack:
    """Isolated gserver + GCLIENT sandbox using cloned gserver.db and dedicated ports (12413/8161)."""

    def __init__(
        self,
        repo_root: pathlib.Path,
        gserver_bin: pathlib.Path,
        gclient_bin: pathlib.Path,
        resources_dir: pathlib.Path,
        *,
        base_assets_dir: Optional[pathlib.Path] = None,
        syslibs_dir: Optional[pathlib.Path] = None,
        clone_db_path: Optional[pathlib.Path] = None,
        http_port: int = 12413,
        tcp_port: int = 8161,
        devtools_port: int = 18081,
        work_dir: Optional[pathlib.Path] = None,
        keep_work_dir: bool = False,
        turbo_test: bool = False,
        hidden_window: Optional[bool] = None,
        no_render: Optional[bool] = None,
    ) -> None:
        self.repo_root = repo_root
        self.gserver_bin = gserver_bin
        self.gclient_bin = gclient_bin
        self.resources_dir = resources_dir
        self.base_assets_dir = base_assets_dir
        self.syslibs_dir = syslibs_dir
        self.clone_db_path = clone_db_path
        self.http_port = http_port
        self.tcp_port = tcp_port
        self.devtools_port = devtools_port
        self.keep_work_dir = keep_work_dir
        self.turbo_test = turbo_test
        self.hidden_window = hidden_window
        self.no_render = no_render
        self._owns_work_dir = work_dir is None
        self.work_dir = (
            work_dir.resolve()
            if work_dir is not None
            else pathlib.Path(tempfile.mkdtemp(prefix="omg3q_e2e_sandbox_"))
        )
        self.work_dir.mkdir(parents=True, exist_ok=True)
        self.gserver_proc: Optional[subprocess.Popen] = None
        self.gclient_proc: Optional[subprocess.Popen] = None
        self._gserver_out: Optional[Any] = None
        self._gclient_out: Optional[Any] = None
        self.http_addr = f"127.0.0.1:{http_port}"
        self.tcp_addr = f"127.0.0.1:{tcp_port}"
        self.devtools_addr = ""
        self.sandbox_override_dir: Optional[pathlib.Path] = None

    def start(self, pid_name: str = "e2e_sandbox_bot") -> str:
        if not self.gserver_bin.is_file():
            raise FileNotFoundError(f"gserver binary not found: {self.gserver_bin}")
        if not self.gclient_bin.is_file():
            raise FileNotFoundError(f"GCLIENT binary not found: {self.gclient_bin}")

        data_dir = self.work_dir / "data"
        profile_dir = self.work_dir / "profile"
        data_dir.mkdir(parents=True, exist_ok=True)
        profile_dir.mkdir(parents=True, exist_ok=True)

        self.sandbox_override_dir = _prepare_sandbox_platform_override(
            self.work_dir,
            self.base_assets_dir,
            self.repo_root,
            self.http_port,
            self.tcp_port,
        )

        cloned = False
        if self.clone_db_path is not None and self.clone_db_path.is_file():
            cloned = _clone_sqlite_db(self.clone_db_path, data_dir / "gserver.db")
        print(
            f"[SANDBOX] work_dir={self.work_dir} cloned_db={cloned} "
            f"http={self.http_addr} tcp={self.tcp_addr} turbo_test={self.turbo_test}",
            flush=True,
        )

        server_toml = self.work_dir / "server.toml"
        server_toml.write_text(
            f'http_bind = "127.0.0.1:{self.http_port}"\n'
            f'tcp_bind = "127.0.0.1:{self.tcp_port}"\n'
            f'public_host = "127.0.0.1"\n'
            f'data_dir = "{data_dir.as_posix()}"\n'
            f'strict_session = true\n'
            f'verify_tickets = true\n'
            f'starter_level = 10\n'
            f'starter_vip = 8\n'
            f'starter_gold = 88888\n'
            f'starter_gold_bind = 50000\n'
            f'starter_copper = 10000000\n'
            f'starter_execution = 300\n'
            f'starter_energy = 150\n'
            f'server_open_time = "20261124080000"\n',
            encoding="utf-8",
        )

        gserver_log = self.work_dir / "gserver.log"
        self._gserver_out = gserver_log.open("w", encoding="utf-8")
        popen_kw: Dict[str, Any] = {}
        if os.name != "nt":
            popen_kw["start_new_session"] = True
        self.gserver_proc = subprocess.Popen(
            [str(self.gserver_bin), "--config", str(server_toml)],
            cwd=str(self.work_dir),
            stdout=self._gserver_out,
            stderr=subprocess.STDOUT,
            **popen_kw,
        )

        if not _wait_tcp_port("127.0.0.1", self.http_port, timeout=20.0):
            rc = self.gserver_proc.poll()
            log_tail = gserver_log.read_text(encoding="utf-8", errors="replace")[-2000:]
            raise RuntimeError(f"Sandbox gserver failed to bind {self.http_addr} (rc={rc}):\n{log_tail}")
        if not _wait_tcp_port("127.0.0.1", self.tcp_port, timeout=10.0):
            raise RuntimeError(f"Sandbox gserver failed to bind {self.tcp_addr}")

        port_file = self.work_dir / "devtools_port.txt"
        if port_file.exists():
            port_file.unlink()

        sandbox_http_url = f"http://{self.http_addr}"
        env = os.environ.copy()
        env["GCLIENT_AUTH_URL"] = sandbox_http_url
        env["GCLIENT_MAPI_URL"] = sandbox_http_url
        env["KESTREL_MAPI_URL"] = sandbox_http_url
        env["COBALT_MAPI_URL"] = sandbox_http_url
        env["GCLIENT_AUTO_GUEST"] = "1"
        env["KESTREL_MUTE"] = "1"
        if self.turbo_test:
            env["KESTREL_TURBO_TEST"] = "1"
            env["GCLIENT_TURBO_TEST"] = "1"
        if self.hidden_window is not None:
            hv = "1" if self.hidden_window else "0"
            env["KESTREL_HIDDEN_WINDOW"] = hv
            env["GCLIENT_HIDDEN_WINDOW"] = hv
        if self.no_render is not None:
            rv = "1" if self.no_render else "0"
            env["KESTREL_NO_RENDER"] = rv
            env["GCLIENT_NO_RENDER"] = rv
        if os.name != "nt":
            env["ALSOFT_DRIVERS"] = "null"
            env["SDL_AUDIODRIVER"] = "dummy"
            env["GCLIENT_HEADLESS"] = "1"
        if self.syslibs_dir and self.syslibs_dir.is_dir():
            prev_ld = env.get("LD_LIBRARY_PATH", "")
            env["LD_LIBRARY_PATH"] = f"{self.syslibs_dir}:{prev_ld}" if prev_ld else str(self.syslibs_dir)

        cmd: List[str] = []
        if sys.platform.startswith("linux") and not env.get("DISPLAY"):
            xvfb = shutil.which("xvfb-run")
            if xvfb:
                cmd.extend([xvfb, "-a", "-s", "-screen 0 1280x720x24"])

        self._sandbox_resources_dir: Optional[pathlib.Path] = None
        if (self.repo_root / "lua_scripts").is_dir() and self.resources_dir.is_dir():
            sres = self.work_dir / "sandbox_resources"
            sres.mkdir(parents=True, exist_ok=True)
            def _link_dir(dst: pathlib.Path, src: pathlib.Path) -> None:
                if dst.exists() or dst.is_symlink() or not src.is_dir():
                    return
                if os.name == "nt":
                    subprocess.run(
                        ["cmd", "/c", "mklink", "/J", str(dst), str(src)],
                        check=True,
                        stdout=subprocess.DEVNULL,
                        stderr=subprocess.DEVNULL,
                    )
                else:
                    os.symlink(src, dst, target_is_directory=True)
            _link_dir(sres / "scripts", self.repo_root / "lua_scripts")
            _link_dir(sres / "res", self.resources_dir / "res")
            _link_dir(sres / "platformRes", self.resources_dir / "platformRes")
            if self.sandbox_override_dir is not None and (self.sandbox_override_dir / "platform").is_dir():
                _link_dir(sres / "platform", self.sandbox_override_dir / "platform")
            else:
                _link_dir(sres / "platform", self.resources_dir / "platform")
            for entry in self.resources_dir.iterdir():
                if entry.is_file():
                    dst_f = sres / entry.name
                    if not dst_f.exists():
                        shutil.copy2(entry, dst_f)
            self._sandbox_resources_dir = sres

        cmd.extend([
            str(self.gclient_bin),
            "--skip-hotupdate",
            "--mute",
            "--mapi-url", sandbox_http_url,
            "--game-host", "127.0.0.1",
            "--game-port", str(self.tcp_port),
            "--pid", pid_name,
            "--resources-dir", str(self._sandbox_resources_dir or self.resources_dir),
            "--base-assets-dir", str(self.sandbox_override_dir),
            "--profile-dir", str(profile_dir),
            "--devtools-port", str(self.devtools_port),
            "--devtools-port-file", str(port_file),
        ])
        if self.turbo_test:
            cmd.append("--turbo-test")
        if self.hidden_window is True:
            cmd.append("--hidden-window")
        elif self.hidden_window is False:
            cmd.append("--no-hidden-window")
        if self.no_render is True:
            cmd.append("--no-render")
        elif self.no_render is False:
            cmd.append("--no-no-render")

        gclient_log = self.work_dir / "gclient.log"
        self._gclient_out = gclient_log.open("w", encoding="utf-8")
        gclient_cwd = str(self.gclient_bin.parent) if os.name == "nt" else str(self.repo_root)
        self.gclient_proc = subprocess.Popen(
            cmd,
            cwd=gclient_cwd,
            env=env,
            stdout=self._gclient_out,
            stderr=subprocess.STDOUT,
            **popen_kw,
        )

        deadline = time.time() + 45.0
        while time.time() < deadline:
            if self.gclient_proc.poll() is not None:
                log_tail = gclient_log.read_text(encoding="utf-8", errors="replace")[-3000:]
                raise RuntimeError(f"Sandbox GCLIENT exited early ({self.gclient_proc.returncode}):\n{log_tail}")
            if port_file.is_file():
                txt = port_file.read_text(encoding="utf-8", errors="replace").strip()
                if ":" in txt:
                    self.devtools_addr = txt
                    break
            elif self.devtools_port > 0:
                try:
                    with socket.create_connection(("127.0.0.1", self.devtools_port), timeout=0.5):
                        self.devtools_addr = f"127.0.0.1:{self.devtools_port}"
                        break
                except OSError:
                    pass
            time.sleep(0.25)

        if not self.devtools_addr:
            log_tail = gclient_log.read_text(encoding="utf-8", errors="replace")[-3000:]
            raise RuntimeError(f"Timed out waiting for sandbox GCLIENT DevTools:\n{log_tail}")
        return self.devtools_addr

    def stop(self, client: Optional[UiDevToolsClient] = None) -> None:
        if client is not None:
            try:
                client.call("quit", {"code": 0}, timeout=2.0)
            except Exception:
                pass
            client.close()

        for proc in (self.gclient_proc, self.gserver_proc):
            if proc is not None and proc.poll() is None:
                try:
                    if os.name != "nt":
                        os.killpg(os.getpgid(proc.pid), signal.SIGTERM)
                    else:
                        proc.terminate()
                except Exception:
                    try:
                        proc.terminate()
                    except Exception:
                        pass
                try:
                    proc.wait(timeout=5.0)
                except Exception:
                    try:
                        if os.name != "nt":
                            os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
                        else:
                            proc.kill()
                    except Exception:
                        try:
                            proc.kill()
                        except Exception:
                            pass

        for attr in ("_gclient_out", "_gserver_out"):
            fh = getattr(self, attr, None)
            if fh is not None:
                try:
                    fh.close()
                except Exception:
                    pass
                setattr(self, attr, None)

        if self._owns_work_dir and not self.keep_work_dir:
            sres = getattr(self, "_sandbox_resources_dir", None)
            if sres is not None and sres.is_dir():
                for sub in ("scripts", "res", "platformRes", "platform"):
                    lp = sres / sub
                    if lp.exists() or lp.is_symlink():
                        try:
                            if os.name == "nt":
                                os.rmdir(lp)
                            else:
                                lp.unlink()
                        except Exception:
                            pass
            if self.sandbox_override_dir is not None:
                linked_scripts = self.sandbox_override_dir / "scripts"
                if linked_scripts.exists() or linked_scripts.is_symlink():
                    try:
                        if os.name == "nt":
                            os.rmdir(linked_scripts)
                        else:
                            linked_scripts.unlink()
                    except Exception:
                        pass
            shutil.rmtree(self.work_dir, ignore_errors=True)


# ==============================================================================
# Declarative E2E Scenario Runner
# ==============================================================================
VALID_SCENARIO_ACTIONS = {
    "ensure_main_scene",
    "open_panel",
    "close_all_panels",
    "close_top_panel",
    "click",
    "input",
    "gm",
    "eval",
    "audit_visuals",
    "wait_settle",
    "enter_tm",
    "exit_tm",
    "sleep",
}


def load_and_validate_scenarios(
    scenarios_path: pathlib.Path,
    scenario_filter: Optional[str] = None,
) -> Tuple[List[str], List[Dict[str, Any]], List[str]]:
    raw = json.loads(scenarios_path.read_text(encoding="utf-8"))
    if not isinstance(raw, dict) or not isinstance(raw.get("scenarios"), list):
        raise ValueError(f"Invalid scenarios file structure: {scenarios_path}")
    gm_seed = [str(c) for c in _as_list(raw.get("default_gm_seed"))]
    known_placeholders = [str(a) for a in _as_list(raw.get("known_placeholder_assets")) if a]
    flt = re.compile(scenario_filter, re.IGNORECASE) if scenario_filter else None

    seen_ids: set[str] = set()
    selected: List[Dict[str, Any]] = []
    for idx, sc in enumerate(raw["scenarios"]):
        if not isinstance(sc, dict) or not sc.get("id") or not isinstance(sc.get("steps"), list):
            raise ValueError(f"Scenario #{idx} missing required 'id' or 'steps'")
        sid = str(sc["id"])
        if sid in seen_ids:
            raise ValueError(f"Duplicate scenario id: {sid}")
        seen_ids.add(sid)
        for sidx, st in enumerate(sc["steps"]):
            act = str((st or {}).get("action") or "")
            if act not in VALID_SCENARIO_ACTIONS:
                raise ValueError(f"Scenario {sid} step #{sidx} has unsupported action: {act!r}")
            if act == "open_panel" and not st.get("panel"):
                raise ValueError(f"Scenario {sid} step #{sidx} open_panel missing 'panel'")
            if act == "eval" and not st.get("code"):
                raise ValueError(f"Scenario {sid} step #{sidx} eval missing 'code'")
        grp = str(sc.get("group") or "")
        if flt is None or flt.search(sid) or flt.search(grp):
            selected.append(sc)
    return gm_seed, selected, known_placeholders


def _is_tm_scenario(sc: Dict[str, Any]) -> bool:
    sid = str(sc.get("id") or "").lower()
    grp = str(sc.get("group") or "").lower()
    return grp == "time_machine" or sid.startswith("tm_")


def shard_scenarios(scenarios: List[Dict[str, Any]], workers: int) -> List[List[Dict[str, Any]]]:
    """Partition scenarios across N workers, keeping Time Machine scenarios contiguous on the same worker."""
    n = max(1, min(workers, len(scenarios))) if scenarios else 1
    if n == 1:
        return [list(scenarios)]

    tm_group = [sc for sc in scenarios if _is_tm_scenario(sc)]
    non_tm = [sc for sc in scenarios if not _is_tm_scenario(sc)]
    shards: List[List[Dict[str, Any]]] = [[] for _ in range(n)]
    loads = [0] * n

    if tm_group:
        shards[0].extend(tm_group)
        loads[0] += len(tm_group)

    for sc in non_tm:
        idx = min(range(n), key=lambda i: (loads[i], i))
        shards[idx].append(sc)
        loads[idx] += 1

    return [s for s in shards if s]


def _matches_known_placeholder(asset: str, placeholders: set[str]) -> bool:
    if not asset or not placeholders:
        return False
    norm = asset.replace("\\", "/").strip()
    if norm in placeholders:
        return True
    return any(norm.endswith("/" + p) or norm.endswith(p) for p in placeholders)


def run_scenarios(
    client: UiDevToolsClient,
    scenarios: List[Dict[str, Any]],
    *,
    gm_seed: Optional[List[str]] = None,
    known_placeholders: Optional[List[str]] = None,
    seed_gm: bool = True,
    time_scale: float = 2.0,
    turbo: bool = False,
    fast_audit: bool = False,
    uname: str = "UiScenarioBot",
    screenshot_dir: Optional[pathlib.Path] = None,
    worker_tag: str = "",
) -> Dict[str, Any]:
    started_at = time.time()
    prefix = f"[SCENARIO{worker_tag}]"
    placeholder_set = {p.replace("\\", "/").strip() for p in (known_placeholders or []) if p}

    cpp_turbo_caps: Dict[str, Any] = {
        "cpp_turbo_test": False,
        "cpp_hidden_window": False,
        "cpp_no_render": False,
    }

    if turbo:
        t_resp = client.call(
            "set_turbo_mode",
            {
                "enabled": True,
                "time_scale": time_scale,
                "skip_animations": True,
                "skip_battles": True,
                "suppress_toasts": True,
            },
            timeout=10.0,
        )
        t_res = t_resp.get("result") or {}
        if isinstance(t_res, dict):
            cpp_turbo_caps = {
                "cpp_turbo_test": bool(t_res.get("cpp_turbo_test", False)),
                "cpp_hidden_window": bool(t_res.get("cpp_hidden_window", False)),
                "cpp_no_render": bool(t_res.get("cpp_no_render", False)),
            }

    st = (client.call("get_state").get("result") or {})
    if isinstance(st.get("turbo"), dict):
        t_st = st["turbo"]
        cpp_turbo_caps = {
            "cpp_turbo_test": bool(t_st.get("cpp_turbo_test", cpp_turbo_caps["cpp_turbo_test"])),
            "cpp_hidden_window": bool(t_st.get("cpp_hidden_window", cpp_turbo_caps["cpp_hidden_window"])),
            "cpp_no_render": bool(t_st.get("cpp_no_render", cpp_turbo_caps["cpp_no_render"])),
        }

    if not st.get("uid"):
        print(f"{prefix} Logging into MainScene as '{uname}'...", flush=True)
        login_resp = client.call("login_and_enter", {"uname": uname, "sex": 1, "timeout_ms": 45000}, timeout=55.0)
        if not login_resp.get("ok"):
            raise RuntimeError(f"login_and_enter failed: {json.dumps(login_resp, ensure_ascii=False)}")

    if turbo:
        client.call(
            "set_turbo_mode",
            {
                "enabled": True,
                "time_scale": time_scale,
                "skip_animations": True,
                "skip_battles": True,
                "suppress_toasts": True,
            },
            timeout=10.0,
        )
    elif time_scale != 1.0:
        client.call("set_time_scale", {"scale": time_scale})

    if seed_gm:
        cmds = gm_seed if gm_seed is not None else DEFAULT_GM_SEED_COMMANDS
        if cmds:
            print(f"{prefix} Seeding account with {len(cmds)} GM commands...", flush=True)
            gm_mf = 1 if turbo else 4
            gm_qf = 1 if turbo else 2
            client.call("gm_and_settle", {"cmds": cmds, "min_frames": gm_mf, "quiet_frames": gm_qf, "timeout_ms": 8000})
            client.call("close_all_panels")

    if screenshot_dir is not None:
        screenshot_dir.mkdir(parents=True, exist_ok=True)

    default_open_mf = 1 if turbo else 3
    default_click_mf = 1 if turbo else 2
    default_qf = 1 if turbo else 2

    results: List[Dict[str, Any]] = []
    for sc in scenarios:
        sid = str(sc["id"])
        grp = str(sc.get("group") or "default")
        t0 = time.time()
        client.call("clear_telemetry")

        lua_errs: List[Dict[str, Any]] = []
        rpc_errs: List[Dict[str, Any]] = []
        vis_errs: List[Dict[str, Any]] = []
        asset_errs: List[Dict[str, Any]] = []
        step_failures: List[str] = []
        saw_visual_audit = False
        ignored_placeholders = 0
        seen_asset_keys: set[Tuple[Any, str]] = set()
        seen_vis_keys: set[Tuple[str, str, str]] = set()
        seen_ignored_keys: set[Tuple[str, Any, str]] = set()

        def _collect_telemetry(step_lbl: str, resp: Dict[str, Any]) -> None:
            nonlocal ignored_placeholders
            res = resp.get("result") or {}
            if not isinstance(res, dict):
                return
            for e in _as_list(res.get("lua_errors")):
                lua_errs.append({"step": step_lbl, **(e if isinstance(e, dict) else {"message": str(e)})})
            for e in _as_list(res.get("rpc_errors")):
                rpc_errs.append({"step": step_lbl, **(e if isinstance(e, dict) else {"err": str(e)})})
            for e in _as_list(res.get("visual_errors")):
                ev = e if isinstance(e, dict) else {"reason": str(e)}
                asset = str(ev.get("asset") or "")
                vkey = (str(ev.get("selector") or ""), str(ev.get("reason") or ""), asset)
                if _matches_known_placeholder(asset, placeholder_set):
                    ikey = ("vis", vkey[0], asset)
                    if ikey not in seen_ignored_keys:
                        seen_ignored_keys.add(ikey)
                        ignored_placeholders += 1
                    continue
                if vkey not in seen_vis_keys:
                    seen_vis_keys.add(vkey)
                    vis_errs.append({"step": step_lbl, **ev})
            for e in _as_list(res.get("asset_load_errors")):
                ea = e if isinstance(e, dict) else {"asset": str(e)}
                asset = str(ea.get("asset") or "")
                akey = (ea.get("seq"), asset)
                if akey in seen_asset_keys:
                    continue
                seen_asset_keys.add(akey)
                if _matches_known_placeholder(asset, placeholder_set):
                    ikey = ("ast", ea.get("seq"), asset)
                    if ikey not in seen_ignored_keys:
                        seen_ignored_keys.add(ikey)
                        ignored_placeholders += 1
                    continue
                asset_errs.append({"step": step_lbl, **ea})

        for idx, step in enumerate(sc["steps"], 1):
            act = str(step["action"])
            opt = bool(step.get("optional", False))
            step_lbl = f"{idx}:{act}"
            try:
                if act == "ensure_main_scene":
                    resp = client.call("ensure_main_scene", {"tm": bool(step.get("tm", False))}, timeout=12.0)
                elif act == "open_panel":
                    mf = 1 if turbo else int(step.get("min_frames", default_open_mf))
                    qf = 1 if turbo else int(step.get("quiet_frames", default_qf))
                    resp = client.call(
                        "open_and_settle",
                        {
                            "panel": str(step["panel"]),
                            "tm": bool(step.get("tm", False)),
                            "unlock_switch": bool(step.get("unlock_switch", True)),
                            "min_frames": mf,
                            "quiet_frames": qf,
                            "timeout_ms": int(step.get("timeout_ms", 5000)),
                        },
                        timeout=15.0,
                    )
                    step_lbl = f"{idx}:open:{step['panel']}"
                elif act == "close_all_panels":
                    resp = client.call("close_all_panels", timeout=8.0)
                elif act == "close_top_panel":
                    resp = client.call("close_top_panel", timeout=8.0)
                elif act == "click":
                    mf = 1 if turbo else int(step.get("min_frames", default_click_mf))
                    qf = 1 if turbo else int(step.get("quiet_frames", default_qf))
                    params: Dict[str, Any] = {
                        "min_frames": mf,
                        "quiet_frames": qf,
                        "timeout_ms": int(step.get("timeout_ms", 4000)),
                        "force": bool(step.get("force", False)),
                    }
                    for key in ("id", "selector", "name", "text", "panel"):
                        if step.get(key) is not None:
                            params[key] = step[key]
                    resp = client.call("click_and_settle", params, timeout=12.0)
                elif act == "input":
                    resp = client.call(
                        "input_text",
                        {"name": str(step.get("target") or step.get("name") or ""), "value": str(step.get("value") or "")},
                        timeout=8.0,
                    )
                elif act == "gm":
                    gm_mf = 1 if turbo else 3
                    gm_qf = 1 if turbo else 2
                    resp = client.call(
                        "gm_and_settle",
                        {"cmds": [str(c) for c in _as_list(step.get("cmds"))], "min_frames": gm_mf, "quiet_frames": gm_qf, "timeout_ms": 6000},
                        timeout=15.0,
                    )
                elif act == "eval":
                    resp = client.call("eval_lua", {"code": str(step["code"])}, timeout=10.0)
                    if resp.get("ok") and step.get("expect_truthy") and not (resp.get("result") or {}).get("value"):
                        step_failures.append(f"{step_lbl}: expected truthy result, got {resp.get('result')!r}")
                elif act == "audit_visuals":
                    saw_visual_audit = True
                    resp = client.call("audit_visuals", {"top_panel_only": bool(step.get("top_panel_only", False))}, timeout=12.0)
                elif act == "wait_settle":
                    mf = 1 if turbo else int(step.get("min_frames", default_click_mf))
                    qf = 1 if turbo else int(step.get("quiet_frames", default_qf))
                    resp = client.call(
                        "wait_settle",
                        {
                            "min_frames": mf,
                            "quiet_frames": qf,
                            "timeout_ms": int(step.get("timeout_ms", 5000)),
                        },
                        timeout=15.0,
                    )
                elif act == "enter_tm":
                    resp = client.call("enter_tm", {"timeout_ms": int(step.get("timeout_ms", 20000))}, timeout=25.0)
                elif act == "exit_tm":
                    resp = client.call("exit_tm", {"timeout_ms": int(step.get("timeout_ms", 12000))}, timeout=18.0)
                elif act == "sleep":
                    sec = float(step.get("seconds", 0.5))
                    if turbo:
                        sec = min(sec / 20.0, 0.05)
                    time.sleep(sec)
                    resp = {"ok": True, "result": {}}
                else:
                    raise ValueError(f"Unsupported action: {act}")

                _collect_telemetry(step_lbl, resp)
                if not resp.get("ok") and not opt:
                    step_failures.append(f"{step_lbl}: {resp.get('error') or 'step_failed'}")
            except Exception as exc:
                if not opt:
                    step_failures.append(f"{step_lbl}: exception {exc}")

        if fast_audit:
            tel = client.call("get_telemetry", timeout=8.0)
            t_res = tel.get("result") or {}
            if isinstance(t_res, dict):
                seen_lua = {e.get("seq") for e in lua_errs if e.get("seq") is not None}
                seen_rpc = {e.get("seq") for e in rpc_errs if e.get("seq") is not None}
                for e in _as_list(t_res.get("lua_errors")):
                    if isinstance(e, dict) and e.get("seq") not in seen_lua:
                        lua_errs.append({"step": "final_telemetry", **e})
                for e in _as_list(t_res.get("rpc_errors")):
                    if isinstance(e, dict) and e.get("seq") not in seen_rpc:
                        rpc_errs.append({"step": "final_telemetry", **e})
            if not saw_visual_audit:
                final_audit = client.call("audit_visuals", {"top_panel_only": True}, timeout=12.0)
                _collect_telemetry("final_audit", final_audit)
        else:
            final_audit = client.call("audit_visuals", {"top_panel_only": False}, timeout=12.0)
            _collect_telemetry("final_audit", final_audit)

        if screenshot_dir is not None:
            client.call("screenshot", {"path": str((screenshot_dir / f"{sid}.png").resolve())})

        passed = (
            len(lua_errs) == 0
            and len(rpc_errs) == 0
            and len(vis_errs) == 0
            and len(asset_errs) == 0
            and len(step_failures) == 0
        )
        results.append({
            "id": sid,
            "group": grp,
            "passed": passed,
            "duration_sec": round(time.time() - t0, 2),
            "lua_errors": len(lua_errs),
            "rpc_errors": len(rpc_errs),
            "visual_errors": len(vis_errs),
            "asset_load_errors": len(asset_errs),
            "ignored_placeholder_count": ignored_placeholders,
            "step_failures": step_failures,
            "details": {
                "lua_errors": lua_errs,
                "rpc_errors": rpc_errs,
                "visual_errors": vis_errs,
                "asset_load_errors": asset_errs,
            },
        })

    if turbo:
        try:
            client.call("set_turbo_mode", {"enabled": False}, timeout=5.0)
        except Exception:
            pass
    else:
        client.call("set_time_scale", {"scale": 1.0})

    passed_count = sum(1 for r in results if r["passed"])
    wall_sec = round(time.time() - started_at, 2)
    return {
        "summary": {
            "duration_sec": wall_sec,
            "wall_duration_sec": wall_sec,
            "workers": 1,
            "turbo": turbo,
            "cpp_turbo_caps": cpp_turbo_caps,
            "total": len(results),
            "passed": passed_count,
            "failed": len(results) - passed_count,
            "lua_error_count": sum(r["lua_errors"] for r in results),
            "rpc_error_count": sum(r["rpc_errors"] for r in results),
            "visual_error_count": sum(r["visual_errors"] for r in results),
            "asset_load_error_count": sum(r["asset_load_errors"] for r in results),
            "ignored_placeholder_count": sum(r.get("ignored_placeholder_count", 0) for r in results),
        },
        "scenarios": results,
    }


def run_scenarios_parallel(
    *,
    repo_root: pathlib.Path,
    scenarios: List[Dict[str, Any]],
    workers: int,
    gserver_bin: pathlib.Path,
    gclient_bin: pathlib.Path,
    resources_dir: pathlib.Path,
    base_assets_dir: Optional[pathlib.Path],
    syslibs_dir: Optional[pathlib.Path],
    clone_db_path: pathlib.Path,
    http_port: int,
    tcp_port: int,
    devtools_port: int,
    work_dir: Optional[pathlib.Path],
    keep_work_dir: bool,
    turbo: bool,
    hidden_window: Optional[bool],
    no_render: Optional[bool],
    fast_audit: bool,
    gm_seed: List[str],
    known_placeholders: List[str],
    seed_gm: bool,
    time_scale: float,
    screenshot_dir: Optional[pathlib.Path],
) -> Dict[str, Any]:
    wall_start = time.time()
    shards = shard_scenarios(scenarios, workers)
    active_lock = threading.Lock()
    active_stacks: List[Tuple[SandboxStack, Optional[UiDevToolsClient]]] = []

    def _run_worker(w_idx: int, shard: List[Dict[str, Any]]) -> Dict[str, Any]:
        wt0 = time.time()
        w_dir = (work_dir / f"worker_{w_idx}") if work_dir is not None else None
        sb = SandboxStack(
            repo_root=repo_root,
            gserver_bin=gserver_bin,
            gclient_bin=gclient_bin,
            resources_dir=resources_dir,
            base_assets_dir=base_assets_dir,
            syslibs_dir=syslibs_dir,
            clone_db_path=clone_db_path,
            http_port=http_port + w_idx,
            tcp_port=tcp_port + w_idx,
            devtools_port=devtools_port + w_idx,
            work_dir=w_dir,
            keep_work_dir=keep_work_dir,
            turbo_test=turbo,
            hidden_window=hidden_window,
            no_render=no_render,
        )
        cli: Optional[UiDevToolsClient] = None
        entry_idx = -1
        with active_lock:
            entry_idx = len(active_stacks)
            active_stacks.append((sb, None))
        try:
            addr = sb.start(pid_name=f"e2e_sandbox_bot_w{w_idx}")
            cli = UiDevToolsClient.from_addr(addr, timeout=35.0)
            with active_lock:
                active_stacks[entry_idx] = (sb, cli)
            rep = run_scenarios(
                cli,
                shard,
                gm_seed=gm_seed,
                known_placeholders=known_placeholders,
                seed_gm=seed_gm,
                time_scale=time_scale,
                turbo=turbo,
                fast_audit=fast_audit,
                uname=f"UiScenarioW{w_idx}",
                screenshot_dir=screenshot_dir,
                worker_tag=f"-W{w_idx}",
            )
            return {
                "worker_id": w_idx,
                "duration_sec": round(time.time() - wt0, 2),
                "report": rep,
            }
        finally:
            sb.stop(cli)
            with active_lock:
                active_stacks[entry_idx] = (sb, None)

    worker_outputs: List[Dict[str, Any]] = []
    try:
        with concurrent.futures.ThreadPoolExecutor(max_workers=len(shards)) as pool:
            futs = [pool.submit(_run_worker, i, sh) for i, sh in enumerate(shards)]
            for fut in concurrent.futures.as_completed(futs):
                worker_outputs.append(fut.result())
    finally:
        with active_lock:
            snapshot = list(active_stacks)
        for sb, cli in snapshot:
            try:
                sb.stop(cli)
            except Exception:
                pass

    by_id: Dict[str, Dict[str, Any]] = {}
    worker_breakdown: List[Dict[str, Any]] = []
    cpp_caps: Dict[str, Any] = {
        "cpp_turbo_test": False,
        "cpp_hidden_window": False,
        "cpp_no_render": False,
    }
    for wo in sorted(worker_outputs, key=lambda x: x["worker_id"]):
        rep = wo["report"]
        rs = rep["summary"]
        if isinstance(rs.get("cpp_turbo_caps"), dict):
            cpp_caps = rs["cpp_turbo_caps"]
        worker_breakdown.append({
            "worker_id": wo["worker_id"],
            "duration_sec": wo["duration_sec"],
            "scenarios": rs["total"],
            "passed": rs["passed"],
            "failed": rs["failed"],
        })
        for r in rep["scenarios"]:
            by_id[str(r["id"])] = r

    ordered_results = [by_id[str(sc["id"])] for sc in scenarios if str(sc["id"]) in by_id]
    passed_count = sum(1 for r in ordered_results if r["passed"])
    wall_sec = round(time.time() - wall_start, 2)
    return {
        "summary": {
            "duration_sec": wall_sec,
            "wall_duration_sec": wall_sec,
            "workers": len(shards),
            "turbo": turbo,
            "cpp_turbo_caps": cpp_caps,
            "total": len(ordered_results),
            "passed": passed_count,
            "failed": len(ordered_results) - passed_count,
            "lua_error_count": sum(r["lua_errors"] for r in ordered_results),
            "rpc_error_count": sum(r["rpc_errors"] for r in ordered_results),
            "visual_error_count": sum(r["visual_errors"] for r in ordered_results),
            "asset_load_error_count": sum(r["asset_load_errors"] for r in ordered_results),
            "ignored_placeholder_count": sum(r.get("ignored_placeholder_count", 0) for r in ordered_results),
        },
        "workers": worker_breakdown,
        "scenarios": ordered_results,
    }


def format_scenario_table(report: Dict[str, Any]) -> str:
    s = report["summary"]
    lines = [
        f"{'STATUS':<6}  {'GROUP':<18}  {'SCENARIO':<36}  {'TIME':>6}  {'LUA':>3}  {'RPC':>3}  {'VIS':>3}  {'AST':>3}",
        "-" * 92,
    ]
    for r in report["scenarios"]:
        st = "PASS" if r["passed"] else "FAIL"
        lines.append(
            f"{st:<6}  {r['group']:<18}  {r['id']:<36}  {r['duration_sec']:>5.1f}s  "
            f"{r['lua_errors']:>3}  {r['rpc_errors']:>3}  {r['visual_errors']:>3}  {r['asset_load_errors']:>3}"
        )
        for sf in r.get("step_failures") or []:
            lines.append(f"        -> step_failure: {sf}")
    lines.append("-" * 92)
    extra = f" workers={s.get('workers', 1)} turbo={bool(s.get('turbo', False))}"
    lines.append(
        f"TOTAL: {s['passed']}/{s['total']} PASSED in {s.get('wall_duration_sec', s['duration_sec'])}s"
        f"{extra} (lua={s['lua_error_count']}, rpc={s['rpc_error_count']}, "
        f"visual={s['visual_error_count']}, asset_load={s['asset_load_error_count']}, "
        f"ignored_placeholders={s.get('ignored_placeholder_count', 0)})"
    )
    if report.get("workers"):
        wb = ", ".join(
            f"W{w['worker_id']}={w['passed']}/{w['scenarios']}({w['duration_sec']}s)"
            for w in report["workers"]
        )
        lines.append(f"WORKERS: {wb}")
    return "\n".join(lines)


def format_markdown_report(report: Dict[str, Any]) -> str:
    s = report["summary"]
    lines = [
        "# UI Auto-Test Monkey Crawler Report",
        "",
        "## Summary",
        f"- **Duration**: `{s['duration_sec']}s`",
        f"- **Panels Crawled**: `{s['panels_opened_ok']}/{s['panels_crawled']}` opened cleanly",
        f"- **Widgets Discovered**: `{s['widgets_discovered']}`",
        f"- **Buttons / Controls Clicked**: `{s['buttons_clicked']}` (`{s['child_popups_exercised']}` child popups exercised)",
        f"- **RPCs Triggered**: `{s['total_rpcs_triggered']}` (`{s['unique_rpc_methods']}` unique methods)",
        f"- **Lua Runtime Errors**: `{s['lua_error_count']}`",
        f"- **RPC Errors**: `{s['rpc_error_count']}`",
        f"- **Visual / Missing Texture Errors**: `{s['visual_error_count']}`",
        "",
        "## Per-Panel Coverage",
        "| Mode | Panel Key | Open | Widgets | Clicked | Lua Err | RPC Err | Vis Err |",
        "| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |",
    ]
    for p in report["panels"]:
        lines.append(
            f"| {p['mode']} | `{p['key']}` | {'OK' if p['open_ok'] else 'SKIP'} | "
            f"{p['widgets_discovered']} | {len(p['buttons_clicked'])} | {p['lua_errors']} | {p['rpc_errors']} | {p.get('visual_errors', 0)} |"
        )

    if report["lua_errors"]:
        lines.extend(["", "## Lua Errors Detected"])
        for e in report["lua_errors"][:30]:
            lines.append(f"- `{e.get('panel')}` (`{e.get('widget', e.get('step'))}`): `{e.get('message')}`")

    if report["rpc_errors"]:
        lines.extend(["", "## RPC Errors Detected"])
        for e in report["rpc_errors"][:30]:
            lines.append(f"- `{e.get('panel')}` → `{e.get('method')}`: `{e.get('err')}`")

    if report.get("visual_errors"):
        lines.extend(["", "## Visual / Missing Texture Errors Detected"])
        for e in report["visual_errors"][:30]:
            lines.append(
                f"- `[{e.get('mode')}] {e.get('panel')}` (`{e.get('selector')}`): "
                f"`{e.get('reason')}` → `{e.get('asset')}`"
            )

    return "\n".join(lines) + "\n"


# ==============================================================================
# CLI Entrypoint
# ==============================================================================
def build_arg_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description="GCLIENT UI Auto-Test Bridge CLI & DFS Panel Crawler")
    p.add_argument("--addr", default=os.environ.get("KESTREL_DEVTOOLS_ADDR", "127.0.0.1:19090"),
                   help="DevTools host:port when attaching to a running GCLIENT")
    sub = p.add_subparsers(dest="subcmd", required=True)

    sub.add_parser("state", help="Get current scene, open panels, user stats, and error counters")

    p_panels = sub.add_parser("panels", help="List all registered panels in PanelNameConst / PanelNameConst_TM")
    p_panels.add_argument("--tm", action="store_true", help="List TM panels only")

    p_tree = sub.add_parser("tree", help="Dump live Cocos2d-x UI DOM widget tree")
    p_tree.add_argument("--top-only", action="store_true", help="Only return widgets on the topmost modal panel")
    p_tree.add_argument("--all", action="store_true", help="Include non-interactive nodes too")

    p_open = sub.add_parser("open", help="Open a panel by key or module path and wait for settle")
    p_open.add_argument("panel", help="Panel key (e.g. raffleMainPanel) or module path")
    p_open.add_argument("--tm", action="store_true", help="Open TM variant")
    p_open.add_argument("--unlock-switch", action="store_true", default=True, help="Bypass switchNode check")

    p_click = sub.add_parser("click", help="Click a widget by id, selector, name, or text and wait for settle")
    p_click.add_argument("target", nargs="?", default=None, help="Widget integer ID, selector, or name")
    p_click.add_argument("--text", default=None, help="Match widget by visible caption/title text")
    p_click.add_argument("--panel", default=None, help="Restrict lookup to a specific panel")
    p_click.add_argument("--force", action="store_true", help="Bypass visibility/touchEnabled check")

    p_input = sub.add_parser("input", help="Type text into a TextField / EditBox")
    p_input.add_argument("target", help="Widget ID, selector, or name")
    p_input.add_argument("value", help="Text string to input")

    p_gm = sub.add_parser("gm", help="Send one or more GM commands via chat.sendWorld and settle")
    p_gm.add_argument("cmds", nargs="+", help='GM command(s), e.g. "/gold 50000"')

    p_vis = sub.add_parser("visual-audit", help="Audit visible scene/panel GPU textures & sprite frames")
    p_vis.add_argument("--top-only", action="store_true", help="Restrict visual audit to topmost open panel")

    p_shot = sub.add_parser("screenshot", help="Capture current OpenGL scene to PNG")
    p_shot.add_argument("path", help="Output PNG file path")

    p_eval = sub.add_parser("eval", help="Evaluate Lua snippet inside GCLIENT")
    p_eval.add_argument("code", help="Lua code (e.g. 'return g.mainData.userdata.gold')")

    p_crawl = sub.add_parser("crawl", help="Run automated DFS panel & button monkey crawler")
    p_crawl.add_argument("--spawn", action="store_true", help="Auto-spawn fresh gserver + headless GCLIENT")
    p_crawl.add_argument("--work-dir", default=None, help="Working directory for spawned gserver/GCLIENT logs & DB")
    p_crawl.add_argument("--gserver-bin", default=os.environ.get("GSERVER_BIN", "/home/spark/cargo_target/debug/gserver"))
    p_crawl.add_argument("--gclient-bin", default=os.environ.get("GCLIENT_BIN", "/home/spark/enigma_shared/kestrel_build/bin/gclient/GCLIENT"))
    p_crawl.add_argument("--resources-dir", default=os.environ.get("KESTREL_RESOURCES_DIR", "/home/spark/enigma_shared/live_resources"))
    p_crawl.add_argument("--syslibs-dir", default=os.environ.get("GCLIENT_SYSLIBS_DIR", "/home/spark/tmp_build/live_test_audit/syslibs/usr/lib/x86_64-linux-gnu"))
    p_crawl.add_argument("--filter", default=None, help="Regex filter on panel key/module")
    p_crawl.add_argument("--max-panels", type=int, default=30, help="Max panels per mode (MAIN / TM)")
    p_crawl.add_argument("--max-clicks-per-panel", type=int, default=12, help="Max widgets clicked per panel")
    p_crawl.add_argument("--max-child-clicks", type=int, default=2, help="Max widgets clicked in spawned child popups")
    p_crawl.add_argument("--include-tm", action="store_true", help="Also crawl Time Machine (mainScene_TM) panels")
    p_crawl.add_argument("--time-scale", type=float, default=4.0, help="CCScheduler speed multiplier during crawl")
    p_crawl.add_argument("--turbo", action="store_true", help="Enable Lua turbo shim (50x time scale + skip UI animations/battles/toasts)")
    p_crawl.add_argument("--no-seed-gm", action="store_true", help="Skip initial GM resource seeding")
    p_crawl.add_argument("--strict", action="store_true", help="Exit non-zero if any Lua, RPC, or Visual/Texture error occurs")
    p_crawl.add_argument("--screenshot-dir", default=None, help="Optional directory to save per-scene/panel PNG screenshots")
    p_crawl.add_argument("--report-json", default=None, help="Write full JSON crawl report to path")
    p_crawl.add_argument("--report-md", default=None, help="Write Markdown crawl summary to path")

    p_scen = sub.add_parser("scenario", help="Run declarative E2E scenarios (attach or --spawn-sandbox)")
    p_scen.add_argument("--scenarios", default="tools/e2e_scenarios.json", help="Path to declarative scenarios JSON")
    p_scen.add_argument("--filter", default=None, help="Regex filter on scenario id or group")
    p_scen.add_argument("--dry-run", action="store_true", help="Validate scenarios JSON and list planned scenarios without connecting")
    p_scen.add_argument("--spawn-sandbox", action="store_true", help="Auto-clone runtime_test/data/gserver.db to temp dir on 12413/8161 and spawn isolated gserver + GCLIENT")
    p_scen.add_argument("--workers", type=int, default=1, help="Number of parallel SandboxStack workers when using --spawn-sandbox (default: 1)")
    p_scen.add_argument("--turbo", action="store_true", help="Activate Tier 1 Lua turbo shim (50x scale, fast settles, fast-audit) + Tier 2 C++ --turbo-test")
    p_scen.add_argument("--hidden-window", dest="hidden_window", action="store_true", default=None, help="Force C++ hidden window")
    p_scen.add_argument("--show-window", dest="hidden_window", action="store_false", help="Force visible window even with --turbo")
    p_scen.add_argument("--no-render", dest="no_render", action="store_true", default=None, help="Force C++ no-render draw suppression")
    p_scen.add_argument("--render", dest="no_render", action="store_false", help="Force full rendering even with --turbo")
    p_scen.add_argument("--fast-audit", dest="fast_audit", action="store_true", default=None, help="Skip redundant final_audit when scenario already audited visuals")
    p_scen.add_argument("--full-audit", dest="fast_audit", action="store_false", help="Always run full final_audit even with --turbo")
    p_scen.add_argument("--clone-db", default=None, help="Source SQLite DB to clone via backup API (default: runtime_test/data/gserver.db)")
    p_scen.add_argument("--sandbox-http-port", type=int, default=12413, help="Sandbox gserver HTTP base port (default: 12413)")
    p_scen.add_argument("--sandbox-tcp-port", type=int, default=8161, help="Sandbox gserver TCP base port (default: 8161)")
    p_scen.add_argument("--sandbox-devtools-port", type=int, default=18081, help="Sandbox GCLIENT DevTools base port (default: 18081)")
    p_scen.add_argument("--work-dir", default=None, help="Explicit sandbox temp directory")
    p_scen.add_argument("--keep-sandbox-dir", action="store_true", help="Keep sandbox temp dir after exit for debugging")
    p_scen.add_argument("--gserver-bin", default=None, help="Path to gserver executable (auto-detected if omitted)")
    p_scen.add_argument("--gclient-bin", default=None, help="Path to GCLIENT executable (auto-detected if omitted)")
    p_scen.add_argument("--resources-dir", default=None, help="Path to GCLIENT resources directory")
    p_scen.add_argument("--base-assets-dir", default=None, help="Optional --base-assets-dir override path")
    p_scen.add_argument("--syslibs-dir", default=None, help="Optional Linux syslibs directory")
    p_scen.add_argument("--time-scale", type=float, default=None, help="CCScheduler speed multiplier (default: 50.0 with --turbo, else 2.0)")
    p_scen.add_argument("--no-seed-gm", action="store_true", help="Skip default GM resource seeding")
    p_scen.add_argument("--screenshot-dir", default=None, help="Optional directory to save per-scenario PNG screenshots")
    p_scen.add_argument("--report-json", default=None, help="Write full JSON scenario report to path")

    return p


def main() -> int:
    parser = build_arg_parser()
    args = parser.parse_args()
    repo_root = pathlib.Path(__file__).resolve().parent.parent

    if args.subcmd == "crawl":
        stack: Optional[ManagedStack] = None
        client: Optional[UiDevToolsClient] = None
        try:
            addr = args.addr
            if args.spawn:
                if args.work_dir:
                    wdir = pathlib.Path(args.work_dir).resolve()
                    wdir.mkdir(parents=True, exist_ok=True)
                else:
                    raw_tmp = os.environ.get("KESTREL_TEST_ROOT") or os.environ.get("TMPDIR") or ""
                    if not raw_tmp or raw_tmp == "/tmp" or raw_tmp.startswith("/tmp/"):
                        base_tmp = pathlib.Path("/home/spark/enigma_shared/test_runs")
                    else:
                        base_tmp = pathlib.Path(raw_tmp)
                    base_tmp.mkdir(parents=True, exist_ok=True)
                    wdir = pathlib.Path(tempfile.mkdtemp(prefix="ui_crawler_", dir=str(base_tmp)))

                syslibs = pathlib.Path(args.syslibs_dir) if args.syslibs_dir else None
                stack = ManagedStack(
                    repo_root=repo_root,
                    work_dir=wdir,
                    gserver_bin=pathlib.Path(args.gserver_bin),
                    gclient_bin=pathlib.Path(args.gclient_bin),
                    resources_dir=pathlib.Path(args.resources_dir),
                    syslibs_dir=syslibs,
                )
                print(f"[CRAWLER] Spawning gserver + GCLIENT in {wdir} ...", flush=True)
                addr = stack.start()
                print(f"[CRAWLER] Connected to GCLIENT UiDevTools at {addr} (gserver tcp={stack.tcp_addr})", flush=True)

            client = UiDevToolsClient.from_addr(addr, timeout=35.0)
            if args.turbo:
                client.call(
                    "set_turbo_mode",
                    {
                        "enabled": True,
                        "time_scale": max(args.time_scale, 50.0),
                        "skip_animations": True,
                        "skip_battles": True,
                        "suppress_toasts": True,
                    },
                    timeout=10.0,
                )
            shot_dir = pathlib.Path(args.screenshot_dir).resolve() if args.screenshot_dir else None
            report = run_dfs_crawl(
                client,
                panel_filter=args.filter,
                max_panels=args.max_panels,
                max_clicks_per_panel=args.max_clicks_per_panel,
                max_child_clicks=args.max_child_clicks,
                include_tm=args.include_tm,
                time_scale=(max(args.time_scale, 50.0) if args.turbo else args.time_scale),
                seed_gm=not args.no_seed_gm,
                screenshot_dir=shot_dir,
            )

            md = format_markdown_report(report)
            print("\n" + md, flush=True)

            if args.report_json:
                out_j = pathlib.Path(args.report_json)
                out_j.parent.mkdir(parents=True, exist_ok=True)
                out_j.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
            if args.report_md:
                out_m = pathlib.Path(args.report_md)
                out_m.parent.mkdir(parents=True, exist_ok=True)
                out_m.write_text(md, encoding="utf-8")

            if args.strict and (
                report["summary"]["lua_error_count"] > 0
                or report["summary"]["rpc_error_count"] > 0
                or report["summary"]["visual_error_count"] > 0
            ):
                return 1
            return 0
        finally:
            if stack is not None:
                stack.stop(client)
            elif client is not None:
                client.close()

    if args.subcmd == "scenario":
        scen_path = pathlib.Path(args.scenarios)
        if not scen_path.is_absolute():
            scen_path = (repo_root / scen_path).resolve()
        gm_seed, selected, known_placeholders = load_and_validate_scenarios(scen_path, scenario_filter=args.filter)
        workers = max(1, int(args.workers))
        eff_time_scale = args.time_scale if args.time_scale is not None else (50.0 if args.turbo else 2.0)
        eff_fast_audit = args.fast_audit if args.fast_audit is not None else bool(args.turbo)

        if args.dry_run:
            print(
                f"[DRY-RUN] Validated {len(selected)} scenario(s) from {scen_path} "
                f"(turbo={args.turbo}, time_scale={eff_time_scale}, fast_audit={eff_fast_audit}, workers={workers}):"
            )
            if workers > 1:
                shards = shard_scenarios(selected, workers)
                for w_idx, sh in enumerate(shards):
                    h_p = args.sandbox_http_port + w_idx
                    t_p = args.sandbox_tcp_port + w_idx
                    d_p = args.sandbox_devtools_port + w_idx
                    print(f"  [Worker {w_idx}] ({len(sh)} scenarios; http=127.0.0.1:{h_p} tcp=127.0.0.1:{t_p} devtools=127.0.0.1:{d_p}):")
                    for sc in sh:
                        print(f"    - [{sc.get('group', 'default')}] {sc['id']} ({len(sc['steps'])} steps)")
            else:
                for idx, sc in enumerate(selected, 1):
                    print(f"  {idx:02d}. [{sc.get('group', 'default')}] {sc['id']} ({len(sc['steps'])} steps) - {sc.get('description', '')}")
            return 0

        shot_dir = pathlib.Path(args.screenshot_dir).resolve() if args.screenshot_dir else None

        if workers > 1:
            if not args.spawn_sandbox:
                raise RuntimeError("--workers > 1 requires --spawn-sandbox")
            defaults = _detect_default_binaries(repo_root)
            gserver_bin = pathlib.Path(args.gserver_bin) if args.gserver_bin else defaults["gserver"]
            gclient_bin = pathlib.Path(args.gclient_bin) if args.gclient_bin else defaults["gclient"]
            resources_dir = pathlib.Path(args.resources_dir) if args.resources_dir else defaults["resources"]
            base_assets = pathlib.Path(args.base_assets_dir) if args.base_assets_dir else defaults["base_assets"]
            syslibs = pathlib.Path(args.syslibs_dir) if args.syslibs_dir else None
            clone_db = (
                pathlib.Path(args.clone_db)
                if args.clone_db
                else (repo_root / "runtime_test" / "data" / "gserver.db")
            )
            if gserver_bin is None or gclient_bin is None or resources_dir is None:
                raise RuntimeError("Could not auto-detect sandbox binaries/resources; pass --gserver-bin/--gclient-bin/--resources-dir")
            report = run_scenarios_parallel(
                repo_root=repo_root,
                scenarios=selected,
                workers=workers,
                gserver_bin=gserver_bin,
                gclient_bin=gclient_bin,
                resources_dir=resources_dir,
                base_assets_dir=base_assets,
                syslibs_dir=syslibs,
                clone_db_path=clone_db,
                http_port=args.sandbox_http_port,
                tcp_port=args.sandbox_tcp_port,
                devtools_port=args.sandbox_devtools_port,
                work_dir=pathlib.Path(args.work_dir) if args.work_dir else None,
                keep_work_dir=args.keep_sandbox_dir,
                turbo=args.turbo,
                hidden_window=args.hidden_window,
                no_render=args.no_render,
                fast_audit=eff_fast_audit,
                gm_seed=gm_seed,
                known_placeholders=known_placeholders,
                seed_gm=not args.no_seed_gm,
                time_scale=eff_time_scale,
                screenshot_dir=shot_dir,
            )
            print("\n" + format_scenario_table(report), flush=True)
            if args.report_json:
                out_j = pathlib.Path(args.report_json)
                out_j.parent.mkdir(parents=True, exist_ok=True)
                out_j.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
            s = report["summary"]
            return 0 if (
                s["failed"] == 0
                and s["lua_error_count"] == 0
                and s["rpc_error_count"] == 0
                and s["visual_error_count"] == 0
                and s["asset_load_error_count"] == 0
            ) else 1

        sandbox: Optional[SandboxStack] = None
        client = None
        try:
            addr = args.addr
            if args.spawn_sandbox:
                defaults = _detect_default_binaries(repo_root)
                gserver_bin = pathlib.Path(args.gserver_bin) if args.gserver_bin else defaults["gserver"]
                gclient_bin = pathlib.Path(args.gclient_bin) if args.gclient_bin else defaults["gclient"]
                resources_dir = pathlib.Path(args.resources_dir) if args.resources_dir else defaults["resources"]
                base_assets = pathlib.Path(args.base_assets_dir) if args.base_assets_dir else defaults["base_assets"]
                syslibs = pathlib.Path(args.syslibs_dir) if args.syslibs_dir else None
                clone_db = (
                    pathlib.Path(args.clone_db)
                    if args.clone_db
                    else (repo_root / "runtime_test" / "data" / "gserver.db")
                )
                if gserver_bin is None or gclient_bin is None or resources_dir is None:
                    raise RuntimeError("Could not auto-detect sandbox binaries/resources; pass --gserver-bin/--gclient-bin/--resources-dir")
                sandbox = SandboxStack(
                    repo_root=repo_root,
                    gserver_bin=gserver_bin,
                    gclient_bin=gclient_bin,
                    resources_dir=resources_dir,
                    base_assets_dir=base_assets,
                    syslibs_dir=syslibs,
                    clone_db_path=clone_db,
                    http_port=args.sandbox_http_port,
                    tcp_port=args.sandbox_tcp_port,
                    devtools_port=args.sandbox_devtools_port,
                    work_dir=pathlib.Path(args.work_dir) if args.work_dir else None,
                    keep_work_dir=args.keep_sandbox_dir,
                    turbo_test=args.turbo,
                    hidden_window=args.hidden_window,
                    no_render=args.no_render,
                )
                addr = sandbox.start()
                print(f"[SCENARIO] Connected to sandbox GCLIENT DevTools at {addr}", flush=True)

            client = UiDevToolsClient.from_addr(addr, timeout=35.0)
            report = run_scenarios(
                client,
                selected,
                gm_seed=gm_seed,
                known_placeholders=known_placeholders,
                seed_gm=not args.no_seed_gm,
                time_scale=eff_time_scale,
                turbo=args.turbo,
                fast_audit=eff_fast_audit,
                screenshot_dir=shot_dir,
            )
            print("\n" + format_scenario_table(report), flush=True)

            if args.report_json:
                out_j = pathlib.Path(args.report_json)
                out_j.parent.mkdir(parents=True, exist_ok=True)
                out_j.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")

            s = report["summary"]
            return 0 if (
                s["failed"] == 0
                and s["lua_error_count"] == 0
                and s["rpc_error_count"] == 0
                and s["visual_error_count"] == 0
                and s["asset_load_error_count"] == 0
            ) else 1
        finally:
            if sandbox is not None:
                sandbox.stop(client)
            elif client is not None:
                client.close()

    # Interactive single-command mode
    client = UiDevToolsClient.from_addr(args.addr)
    try:
        if args.subcmd == "state":
            resp = client.call("get_state")
        elif args.subcmd == "panels":
            resp = client.call("list_panels")
            if args.tm and resp.get("result"):
                resp["result"] = {"tm_panels": resp["result"].get("tm_panels", [])}
        elif args.subcmd == "tree":
            resp = client.call("get_ui_tree", {
                "top_panel_only": args.top_only,
                "interactive_only": not args.all,
            })
        elif args.subcmd == "open":
            resp = client.call("open_and_settle", {
                "panel": args.panel,
                "tm": args.tm,
                "unlock_switch": args.unlock_switch,
            })
        elif args.subcmd == "click":
            params: Dict[str, Any] = {"force": args.force}
            if args.target is not None:
                if args.target.isdigit():
                    params["id"] = int(args.target)
                elif "/" in args.target:
                    params["selector"] = args.target
                else:
                    params["name"] = args.target
            if args.text:
                params["text"] = args.text
            if args.panel:
                params["panel"] = args.panel
            resp = client.call("click_and_settle", params)
        elif args.subcmd == "input":
            p_in: Dict[str, Any] = {"value": args.value}
            if args.target.isdigit():
                p_in["id"] = int(args.target)
            elif "/" in args.target:
                p_in["selector"] = args.target
            else:
                p_in["name"] = args.target
            resp = client.call("input_text", p_in)
        elif args.subcmd == "gm":
            resp = client.call("gm_and_settle", {"cmds": args.cmds})
        elif args.subcmd == "visual-audit":
            resp = client.call("audit_visuals", {"top_panel_only": args.top_only})
        elif args.subcmd == "screenshot":
            resp = client.call("screenshot", {"path": str(pathlib.Path(args.path).resolve())})
        elif args.subcmd == "eval":
            resp = client.call("eval_lua", {"code": args.code})
        else:
            raise ValueError(f"Unhandled subcmd: {args.subcmd}")

        print(json.dumps(resp, indent=2, ensure_ascii=False))
        return 0 if resp.get("ok") else 1
    finally:
        client.close()


if __name__ == "__main__":
    raise SystemExit(main())
