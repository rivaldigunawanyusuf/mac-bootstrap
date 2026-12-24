# mac-bootstrap

Public, sanitized macOS workstation and AI-agent recovery repository.

## Quick Setup (Copy-Paste to Any AI Agent)

Open Antigravity, Claude Code, Codex, or another AI agent on a new Mac and paste this prompt directly:

```text
Clone https://github.com/rivaldigunawanyusuf/mac-bootstrap.git into ~/Documents/Projects/Personal/mac-bootstrap (create ~/Documents/Projects/Personal if missing).
Read ~/Documents/Projects/Personal/mac-bootstrap/BOOTSTRAP.md completely and set up this Mac to match it end-to-end:

1. Install Xcode Command Line Tools and Homebrew if missing.
2. Run `bash ~/Documents/Projects/Personal/mac-bootstrap/setup.sh --dry-run` first, then run `bash ~/Documents/Projects/Personal/mac-bootstrap/setup.sh` to restore all Homebrew tools/apps, Oh My Zsh + Powerlevel10k + plugins, dotfiles, `bat` theme, iTerm2 and menu bar app prefs (Stats, Ice, Atoll, FineTune), macOS Dark mode, exact bottom Dock layout (11 pinned apps), VS Code settings and extensions, `mise` (`node@lts`, `python@3`), `uv` (`graphifyy`), `craftkit`, `demo-video-kit`, `memory-kit`, `figcraft-cli`/`figcraft-mcp`, all skills + symlinks, and agent instruction files.
3. Keep `~/Documents` strictly PARA (only `Projects`, `Areas`, `Resources`, `Archives`), with `Projects/{Office,Personal,Freelance,Lab}` seeded from generic rule templates (no repo lists) and FigCraft's agent folder at `~/Documents/Resources/ArtCraft/Agents/FigCraft`.
4. Keep `figcraft` MCP OFF globally (CLI-first, 0 token startup overhead) and verify `rtk` hooks are ready.
5. Verify with `brew bundle check`, `figcraft-cli --version`, `figcraft-mcp status`, `node/python3/uv/rtk --version`, `ls ~/Documents`, and zero broken skill symlinks.
6. End with a short checklist of manual human-only steps (logins, macOS permissions, optional FigCraft live window checkbox, Raycast sync, SSH keys/`.env`).
```

More prompts (full detailed setup + snapshot update prompt): [PROMPT.md](PROMPT.md).
Complete runbook: [BOOTSTRAP.md](BOOTSTRAP.md).

## Privacy & Safety

This repository is public and intentionally excludes secrets, SSH keys, API tokens, device/telemetry IDs, account backups, and unsafe auto-approve flags.
