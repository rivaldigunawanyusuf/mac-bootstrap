#!/usr/bin/env python3
"""Manage FigCraft MCP config across AI agents (CLI-first by default to save ~14.3k tokens/session)."""

import json
import os
import pathlib
import shutil
import subprocess
import sys

DEFAULT_ROOT = str(pathlib.Path.home() / "Documents/Resources/ArtCraft/Agents/FigCraft")

def _resolve_cli() -> str:
    found = shutil.which("figcraft-cli")
    if found:
        return found
    for c in (pathlib.Path.home() / ".local/bin/figcraft-cli", pathlib.Path("/Applications/FigCraft.app/Contents/MacOS/figcraft-cli")):
        if c.exists():
            return str(c)
    return str(pathlib.Path.home() / ".local/bin/figcraft-cli")

CLI = _resolve_cli()
HOME = pathlib.Path.home()

JSON_TARGETS = [
    ("Antigravity", HOME / ".gemini/config/mcp_config.json", "mcpServers", "agy"),
    ("Claude Code", HOME / ".claude.json", "mcpServers", "claude"),
    ("GitHub Copilot", HOME / ".copilot/mcp-config.json", "mcpServers", "copilot"),
    ("VS Code", HOME / "Library/Application Support/Code/User/mcp.json", "servers", "vscode"),
]
CODEX_TOML = HOME / ".codex/config.toml"
SECTION_HEADER = "[mcp_servers.figcraft]"


def make_args(root: str) -> list[str]:
    return ["mcp", "--automation-read-root", root, "--automation-write-root", root]


def make_json_entry(kind: str, root: str) -> dict:
    args = make_args(root)
    if kind == "claude":
        return {"type": "stdio", "command": CLI, "args": args, "env": {}}
    if kind == "copilot":
        return {"type": "stdio", "command": CLI, "args": args, "tools": ["*"]}
    if kind == "vscode":
        return {"type": "stdio", "command": CLI, "args": args}
    return {"command": CLI, "args": args}


def update_codex(enable: bool, root: str) -> str:
    if not CODEX_TOML.exists():
        if not enable:
            return "absent"
        CODEX_TOML.parent.mkdir(parents=True, exist_ok=True)
        CODEX_TOML.write_text(
            f'{SECTION_HEADER}\ncommand = "{CLI}"\nargs = {json.dumps(make_args(root))}\n'
        )
        return "enabled"

    lines = CODEX_TOML.read_text().splitlines()
    out: list[str] = []
    skip = False
    for line in lines:
        stripped = line.strip()
        if stripped == SECTION_HEADER:
            skip = True
            continue
        if skip and stripped.startswith("[") and stripped.endswith("]"):
            skip = False
        if not skip:
            out.append(line)

    if enable:
        while out and out[-1].strip() == "":
            out.pop()
        if out:
            out.append("")
        out.extend([
            SECTION_HEADER,
            f'command = "{CLI}"',
            f"args = {json.dumps(make_args(root))}",
        ])

    new_text = "\n".join(out).rstrip() + ("\n" if out else "")
    CODEX_TOML.write_text(new_text)
    return "enabled" if enable else "disabled"


def cmd_on(root: str) -> None:
    pathlib.Path(root).mkdir(parents=True, exist_ok=True)
    for label, path, key, kind in JSON_TARGETS:
        if not path.exists() and kind not in ("agy", "claude"):
            print(f"  - {label}: skipped (config not found)")
            continue
        data = json.loads(path.read_text()) if path.exists() else {}
        data.setdefault(key, {})["figcraft"] = make_json_entry(kind, root)
        indent = "\t" if kind == "vscode" else 2
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, indent=indent) + "\n")
        if kind == "claude":
            os.chmod(path, 0o600)
        print(f"  + {label}: enabled")
    print(f"  + Codex: {update_codex(True, root)}")
    print(f"\nGlobal FigCraft MCP is ON (root: {root}).")
    print("Restart your agent session to connect. Run `figcraft-mcp off` when done to save ~14.3k tokens/session.")


def cmd_off() -> None:
    for label, path, key, kind in JSON_TARGETS:
        if not path.exists():
            continue
        data = json.loads(path.read_text())
        if isinstance(data.get(key), dict) and "figcraft" in data[key]:
            del data[key]["figcraft"]
            indent = "\t" if kind == "vscode" else 2
            path.write_text(json.dumps(data, indent=indent) + "\n")
            if kind == "claude":
                os.chmod(path, 0o600)
            print(f"  - {label}: disabled")
        else:
            print(f"  = {label}: already off")
    if CODEX_TOML.exists() and SECTION_HEADER in CODEX_TOML.read_text():
        update_codex(False, DEFAULT_ROOT)
        print("  - Codex: disabled")
    else:
        print("  = Codex: already off")
    print("\nGlobal FigCraft MCP is OFF (0 token startup overhead). CLI mode (`figcraft-cli`) remains active.")


def cmd_status() -> None:
    print("Global FigCraft MCP status:")
    for label, path, key, _ in JSON_TARGETS:
        state = "absent"
        if path.exists():
            try:
                data = json.loads(path.read_text())
                state = "ON" if "figcraft" in data.get(key, {}) else "off"
            except Exception as e:
                state = f"error ({e})"
        print(f"  {label:16s}: {state}")
    codex_state = "absent"
    if CODEX_TOML.exists():
        codex_state = "ON" if SECTION_HEADER in CODEX_TOML.read_text() else "off"
    print(f"  {'Codex':16s}: {codex_state}")

    app_running = subprocess.run(["pgrep", "-x", "FigCraft"], capture_output=True).returncode == 0
    print(f"\nFigCraft app     : {'running' if app_running else 'not running'}")
    print(f"figcraft-cli     : {'ok' if pathlib.Path(CLI).exists() else 'missing'}")
    print(f"Agent folder     : {DEFAULT_ROOT} ({'exists' if pathlib.Path(DEFAULT_ROOT).exists() else 'missing'})")


def cmd_init(target_dir: str) -> None:
    root = str(pathlib.Path(target_dir).expanduser().resolve())
    pathlib.Path(root).mkdir(parents=True, exist_ok=True)
    args = make_args(root)

    # Claude Code project .mcp.json
    mcp_json = pathlib.Path(root) / ".mcp.json"
    data = json.loads(mcp_json.read_text()) if mcp_json.exists() else {}
    data.setdefault("mcpServers", {})["figcraft"] = {"command": CLI, "args": args}
    mcp_json.write_text(json.dumps(data, indent=2) + "\n")

    # Antigravity project .agents/mcp_config.json
    agy_json = pathlib.Path(root) / ".agents/mcp_config.json"
    agy_json.parent.mkdir(parents=True, exist_ok=True)
    adata = json.loads(agy_json.read_text()) if agy_json.exists() else {}
    adata.setdefault("mcpServers", {})["figcraft"] = {"command": CLI, "args": args}
    agy_json.write_text(json.dumps(adata, indent=2) + "\n")

    # Codex project .codex/config.toml
    codex_proj = pathlib.Path(root) / ".codex/config.toml"
    codex_proj.parent.mkdir(parents=True, exist_ok=True)
    block = f'{SECTION_HEADER}\ncommand = "{CLI}"\nargs = {json.dumps(args)}\n'
    if codex_proj.exists():
        txt = codex_proj.read_text()
        if SECTION_HEADER not in txt:
            codex_proj.write_text(txt.rstrip() + "\n\n" + block)
    else:
        codex_proj.write_text(block)

    print(f"Initialized project-local FigCraft MCP in: {root}")
    print("  - .mcp.json (Claude Code)")
    print("  - .agents/mcp_config.json (Antigravity)")
    print("  - .codex/config.toml (Codex)")


def main() -> None:
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        print("Usage: figcraft-mcp <on [root]|off|status|init [project-dir]>")
        sys.exit(0)
    cmd = sys.argv[1]
    if cmd == "on":
        cmd_on(sys.argv[2] if len(sys.argv) > 2 else DEFAULT_ROOT)
    elif cmd == "off":
        cmd_off()
    elif cmd == "status":
        cmd_status()
    elif cmd == "init":
        cmd_init(sys.argv[2] if len(sys.argv) > 2 else os.getcwd())
    else:
        print(f"Unknown command: {cmd}", file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
