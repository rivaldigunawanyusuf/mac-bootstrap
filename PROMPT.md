# Copy-Paste Agent Prompts

Open any AI agent (Antigravity, Claude Code, Codex, etc.) on a fresh Mac and copy-paste the prompt below.

## 1. Full New-Mac Setup Prompt

```text
Clone https://github.com/rivaldigunawanyusuf/mac-bootstrap.git into ~/Documents/Projects/Personal/mac-bootstrap (create ~/Documents/Projects/Personal if missing).
Read ~/Documents/Projects/Personal/mac-bootstrap/BOOTSTRAP.md completely and set up this Mac to match it end-to-end:

1. Check Xcode Command Line Tools and Homebrew; install Homebrew if missing.
2. Run `bash ~/Documents/Projects/Personal/mac-bootstrap/setup.sh --dry-run` first to review every step.
3. Run `bash ~/Documents/Projects/Personal/mac-bootstrap/setup.sh` to install and restore:
   - All Homebrew CLI tools, security scanners, JetBrains Mono Nerd Font, and all desktop apps from Brewfile (including Google Chrome, iTerm2, Antigravity, Antigravity IDE, VS Code, FigCraft, OrbStack, Postman, TablePlus, Windows App, Discord, Stats, Ice, Atoll, FineTune, Raycast, Keka, AppCleaner).
   - Oh My Zsh, Powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting, `.zshrc`, `.zprofile`, `.p10k.zsh`, `.gitconfig`, `mise`, `bat` Catppuccin Mocha theme cache, and iTerm2 shell integration.
   - iTerm2 and menu bar utility preferences (Stats, Ice, Atoll, FineTune) with `__HOME__` expanded to the current user's `$HOME`.
   - macOS Dark mode and exact bottom Dock layout (tilesize 50, show-recents true, 11 pinned apps in order) via `scripts/restore-dock.sh`.
   - VS Code `settings.json` and all extensions in `vscode/extensions.txt`.
   - `mise` runtimes (`node@lts`, `python@3`), `uv` tool (`graphifyy`), `~/.local/bin/figcraft-cli` symlink, and `~/.local/bin/figcraft-mcp` toggle script.
   - `craftkit`, `demo-video-kit`, and `memory-kit` cloned separately into `~/Documents/Projects/Personal/`, shared `local-env` on-demand routing rules, `figcraft-design` skill (CLI-first), all external skills in `agents/skills-manifest.json` symlinked across `.agents`, `.claude`, `.codex`, and `.gemini/config`, plus Claude/Codex/Copilot instruction files.
4. Enforce these invariants:
   - Keep `~/Documents` strictly PARA: only `Projects`, `Areas`, `Resources`, and `Archives`, with `Projects/{Office,Personal,Freelance,Lab}` seeded from generic templates (no hardcoded repo lists). Place FigCraft's agent folder inside `~/Documents/Resources/ArtCraft/Agents/FigCraft`.
   - Keep `figcraft` MCP OFF globally (CLI-first mode, 0 startup token overhead). Do not add it to global MCP configs unless I explicitly ask.
   - Verify `rtk` hooks are initialized for token compression if `rtk` is installed.
   - Never commit secrets, tokens, SSH keys, or modify `craftkit`.
5. Run verification and show me the exact results:
   - `brew bundle check --file ~/Documents/Projects/Personal/mac-bootstrap/Brewfile`
   - `figcraft-cli --version`
   - `figcraft-mcp status`
   - `node --version && python3 --version && uv --version && rtk --version`
   - `ls ~/Documents` (must only show Archives, Areas, Projects, Resources)
   - `find ~/.claude/skills ~/.codex/skills ~/.gemini/config/skills -maxdepth 1 -type l ! -exec test -e {} \; -print` (must return empty)
6. Finish with a concise checklist of only the manual human steps remaining (logins, macOS permissions, optional FigCraft Preferences > AI agents, Raycast sync, SSH keys/`.env`, and optional VS Code auto-approve flags).
```

## 2. Update Snapshot Prompt (On Your Current Mac)

```text
Update my ~/Documents/Projects/Personal/mac-bootstrap snapshot from this Mac:
- Refresh Brewfile (formulae, fonts, casks including google-chrome and iterm2).
- Refresh dotfiles (.zshrc, .zprofile with $HOME, .p10k.zsh, .gitconfig, mise config, bat themes, iTerm2 shell integration).
- Refresh prefs/*.plist (iTerm2, Stats, Ice, Atoll, FineTune) converted to XML with `__HOME__` instead of literal `/Users/...`.
- Strip ALL machine/telemetry IDs (remote_id, NoSyncInstallationId, SUUpdateGroupIdentifier, preferred_screen_uuid, SULastCheckTime, NoSyncTipOfTheDayEligibilityBeganTime) and unsafe auto-approve flags (claudeCode.allowDangerouslySkipPermissions, chat.tools.global.autoApprove, chat.tools.terminal.autoApprove).
- Refresh vscode/settings.json and vscode/extensions.txt.
- Refresh scripts/restore-dock.sh with the current Dock layout and pinned app order.
- Refresh agents/ configs and skills-manifest.json.
- Run syntax checks, `plutil -lint`, JSON validation, and grep for `/Users/` and secrets before committing and pushing to origin/main.
- Keep `craftkit` completely untouched and `~/Documents` strictly PARA.
```
