#!/usr/bin/env python3
"""Restore macOS Dock (bottom navbar), exact pinned apps order, and dark appearance."""

import os
import plistlib
import subprocess
import sys

DRY_RUN = "--dry-run" in sys.argv

PINNED_APPS = [
    "/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app",
    "/Applications/Google Chrome.app",
    "/Applications/Obsidian.app",
    "/System/Applications/Calendar.app",
    "/Applications/Discord.app",
    "/Applications/Visual Studio Code.app",
    "/Applications/Antigravity.app",
    "/Applications/Antigravity IDE.app",
    "/Applications/TablePlus.app",
    "/Applications/Postman.app",
    "/Applications/iTerm.app",
    "/System/Applications/System Settings.app",
]


def make_dock_tile(app_path: str) -> dict:
    return {
        "tile-data": {
            "file-data": {
                "_CFURLString": f"file://{app_path.rstrip('/')}/",
                "_CFURLStringType": 15,
            },
            "file-label": os.path.basename(app_path).removesuffix(".app"),
            "file-type": 41,
        },
        "tile-type": "file-tile",
    }


def main() -> None:
    tiles = []
    for path in PINNED_APPS:
        if os.path.exists(path) or DRY_RUN:
            tiles.append(make_dock_tile(path))
        else:
            print(f"SKIP (not installed): {path}")

    if DRY_RUN:
        print("[dry-run] Set Dock orientation=bottom, tilesize=50, show-recents=true, Dark mode")
        print(f"[dry-run] Pin {len(tiles)} apps in exact order:")
        for i, p in enumerate(PINNED_APPS, 1):
            print(f"  {i:2d}. {p}")
        return

    # macOS Dark mode
    subprocess.run(["defaults", "write", "-g", "AppleInterfaceStyle", "-string", "Dark"], check=True)

    # Export current Dock plist, update cleanly, import back
    exported = subprocess.run(["defaults", "export", "com.apple.dock", "-"], capture_output=True, check=True)
    dock = plistlib.loads(exported.stdout) if exported.stdout else {}
    dock["orientation"] = "bottom"
    dock["tilesize"] = 50.0
    dock["show-recents"] = True
    dock["persistent-apps"] = tiles
    dock["persistent-others"] = []

    raw = plistlib.dumps(dock, fmt=plistlib.FMT_BINARY)
    subprocess.run(["defaults", "import", "com.apple.dock", "-"], input=raw, check=True)
    subprocess.run(["killall", "Dock"], check=False)
    print(f"Restored Dock (bottom, tilesize=50, show-recents=true) with {len(tiles)} apps.")


if __name__ == "__main__":
    main()
