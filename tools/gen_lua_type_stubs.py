import argparse
import json
import sys
from pathlib import Path
from typing import Dict, List

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lua_ast_toolkit as lat


def extract_const_table(pack_file: Path, target_mod: str) -> Dict[str, str]:
    _, _, ast = lat.parse_file(pack_file)
    entries: Dict[str, str] = {}
    for node in lat.walk_nodes(ast):
        if node.kind == "Call" and node.data["func"].kind == "Name" and node.data["func"].data["name"] == "_R":
            args = node.data["args"]
            if args and args[0].kind == "String" and lat.unquote_lua_string(args[0].data["value"]) == target_mod:
                fn_node = args[1]
                body = fn_node.data["body"]
                if (
                    len(body.data["stmts"]) == 1
                    and body.data["stmts"][0].kind == "Return"
                    and body.data["stmts"][0].data["exprs"]
                    and body.data["stmts"][0].data["exprs"][0].kind == "FuncExpr"
                ):
                    body = body.data["stmts"][0].data["exprs"][0].data["body"]
                for st in body.data["stmts"]:
                    if st.kind == "Assign":
                        for tgt, val in zip(st.data["targets"], st.data["values"]):
                            if tgt.kind == "Name":
                                if val.kind == "String":
                                    entries[tgt.data["name"]] = "string"
                                elif val.kind == "Number":
                                    entries[tgt.data["name"]] = "number"
                                elif val.kind == "Bool":
                                    entries[tgt.data["name"]] = "boolean"
                                elif val.kind == "Table":
                                    entries[tgt.data["name"]] = "table"
    return entries


def generate_stubs(lua_root: Path, widget_manifest: Path, out_dir: Path) -> int:
    out_dir.mkdir(parents=True, exist_ok=True)
    c1 = lua_root / "packs/pack_consts_01.lua"
    panels = extract_const_table(c1, "game/consts/PanelNameConst")
    nets = extract_const_table(c1, "game/consts/NetConst")

    tag = "-" * 3
    core_lines: List[str] = [
        f"{tag}@meta",
        f"{tag}@class RealmRuntime",
        f"{tag}@field id 'main'|'tm'",
        f"{tag}@field isTM boolean",
        f"{tag}@field mainData table",
        f"{tag}@field databaseManager table",
        f"{tag}@field netConst NetConst",
        f"{tag}@field panelNameConst PanelNameConst",
        "local RealmRuntime = {}",
        "",
        f"{tag}@class PanelNameConst",
    ]
    for k, ty in sorted(panels.items()):
        core_lines.append(f"{tag}@field {k} {ty}")
    core_lines.append("PanelNameConst = {}")
    core_lines.append("")
    core_lines.append(f"{tag}@class NetConst")
    for k, ty in sorted(nets.items()):
        core_lines.append(f"{tag}@field {k} {ty}")
    core_lines.append("NetConst = {}")
    (out_dir / "consts.d.lua").write_text("\n".join(core_lines) + "\n", encoding="utf-8")

    if widget_manifest.exists():
        manifest = json.loads(widget_manifest.read_text(encoding="utf-8"))
        layouts = manifest.get("layouts", {})
        ui_lines: List[str] = [f"{tag}@meta"]
        for layout_name in sorted(layouts.keys()):
            safe_cls = "".join(ch if (ch.isalnum() or ch == "_") else "_" for ch in layout_name)
            ui_lines.append(f"{tag}@class Layout_{safe_cls}")
            for wname in layouts[layout_name]:
                if wname.isidentifier():
                    ui_lines.append(f"{tag}@field {wname} userdata")
        (out_dir / "pak_widgets.d.lua").write_text("\n".join(ui_lines) + "\n", encoding="utf-8")

    print(f"Generated sidecar LuaLS type stubs in {out_dir} (panels={len(panels)}, nets={len(nets)})")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--lua-root", type=Path, required=True)
    ap.add_argument("--widget-manifest", type=Path, required=True)
    ap.add_argument("--out-dir", type=Path, required=True)
    args = ap.parse_args()
    return generate_stubs(args.lua_root, args.widget_manifest, args.out_dir)


if __name__ == "__main__":
    sys.exit(main())
