#!/usr/bin/env python3
"""Let the Antigravity CLI read the skill folders without asking. Keeps every other setting."""
import json
import pathlib

home = pathlib.Path.home()
source = pathlib.Path(__file__).resolve().parent.parent / "agents/antigravity-cli-permissions.json"
target = home / ".gemini/antigravity-cli/settings.json"

wanted = json.loads(source.read_text().replace("$HOME", str(home)))["allow"]
settings = json.loads(target.read_text()) if target.exists() else {}
allow = settings.setdefault("permissions", {}).setdefault("allow", [])
missing = [rule for rule in wanted if rule not in allow]

if missing:
    allow.extend(missing)
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(settings, indent=2, ensure_ascii=False) + "\n")
print(f"Antigravity CLI: {len(missing)} skill folder(s) added, {len(wanted) - len(missing)} already allowed")
