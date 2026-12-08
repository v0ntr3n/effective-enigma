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
import subprocess
import sys
import tempfile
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
    p_crawl.add_argument("--no-seed-gm", action="store_true", help="Skip initial GM resource seeding")
    p_crawl.add_argument("--strict", action="store_true", help="Exit non-zero if any Lua, RPC, or Visual/Texture error occurs")
    p_crawl.add_argument("--screenshot-dir", default=None, help="Optional directory to save per-scene/panel PNG screenshots")
    p_crawl.add_argument("--report-json", default=None, help="Write full JSON crawl report to path")
    p_crawl.add_argument("--report-md", default=None, help="Write Markdown crawl summary to path")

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
            shot_dir = pathlib.Path(args.screenshot_dir).resolve() if args.screenshot_dir else None
            report = run_dfs_crawl(
                client,
                panel_filter=args.filter,
                max_panels=args.max_panels,
                max_clicks_per_panel=args.max_clicks_per_panel,
                max_child_clicks=args.max_child_clicks,
                include_tm=args.include_tm,
                time_scale=args.time_scale,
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
