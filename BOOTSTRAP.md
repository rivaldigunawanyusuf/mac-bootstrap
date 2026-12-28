# Complete macOS Workstation Bootstrap Runbook

**How to use on a new Mac (or after crash/reset):**
Clone this repo and ask your AI agent:

> "Read `BOOTSTRAP.md` in this repo and set up this Mac so everything matches my previous laptop (Homebrew, shell, iTerm2, apps, Dock, VS Code, Craft Kit, FigCraft CLI-first, skills, and token-saving setup)."

Note: This repo is intentionally kept **separate** from `craft-kit` so `craft-kit` stays clean, public, and brand-neutral while this private repo captures your exact Mac setup.

## What Gets Restored Automatically

1. **Homebrew** (installs Homebrew if missing, then runs `Brewfile`):
   - **18 CLI & scanner tools:** `bat`, `bun`, `cargo-audit`, `eza`, `fzf`, `gh`, `git`, `gitleaks`, `hadolint`, `jq`, `kubeconform`, `mise`, `ripgrep`, `rtk`, `trivy`, `uv`, `zoxide`, `zsh`
   - **19 desktop apps & font (all non-built-in apps):**
     - Browser & Terminal: `Google Chrome`, `iTerm2`, `JetBrains Mono Nerd Font`
     - AI & IDEs: `Antigravity`, `Antigravity IDE`, `Visual Studio Code`
     - Design: `FigCraft` (includes `figcraft-cli` bundled inside the app)
     - Dev, Containers & Remote: `OrbStack`, `Postman`, `TablePlus`, `Windows App`
     - Chat: `Discord`
     - Menu Bar & Utilities: `Stats`, `Ice` (`jordanbaird-ice`), `Atoll`, `FineTune`, `Raycast`, `Keka`, `AppCleaner`
2. **Shell & Terminal (exact look and feel):**
   - Oh My Zsh + `powerlevel10k` theme + `zsh-autosuggestions` + `zsh-syntax-highlighting`
   - `~/.zshrc`, `~/.zprofile`, `~/.p10k.zsh`, `~/.gitconfig`, `~/.config/mise/config.toml`
   - `bat` theme (`Catppuccin Mocha`) + `bat cache --build`
   - `~/.iterm2_shell_integration.zsh`
   - iTerm2 preferences (`prefs/com.googlecode.iterm2.plist`: transparency, blur, status bar, fonts, 120x34 window)
3. **macOS Dock (bottom navbar) & Menu Bar App Preferences:**
   - Dock position `bottom`, `tilesize = 50`, `show-recents = true`, macOS **Dark mode**
   - Exact **11 pinned Dock apps** in order:
     1. Safari
     2. Google Chrome
     3. Calendar
     4. Discord
     5. Visual Studio Code
     6. Antigravity
     7. Antigravity IDE
     8. TablePlus
     9. Postman
     10. iTerm
     11. System Settings
   - Menu bar / utility prefs restored (when plist exists): `Stats`, `Ice`, `Atoll`, `FineTune`
   - Login Items registered automatically: `Atoll`, `FineTune`, `Ice`, `Raycast`, `Stats`
4. **VS Code:**
   - `settings.json` (theme, formatting, editor & agent settings)
   - All extensions from `vscode/extensions.txt`
5. **Runtimes & Local Tools:**
   - `mise`: `node@lts`, `python@3`
   - `uv`: `graphifyy` (`graphify`, `graphify-mcp`)
   - `rustup` (installed when needed or during full setup)
   - `~/.local/bin/figcraft-cli` symlinked to `/Applications/FigCraft.app/Contents/MacOS/figcraft-cli`
   - `~/.local/bin/figcraft-mcp` toggle script (`on | off | status | init`)
   - `~/Documents/Projects/{Office,Personal,Freelance,Lab}` subfolders seeded with generic rule templates from `templates/projects/` (only when missing — no repo inventory hardcoded)
   - `~/Documents/Resources/ArtCraft/Agents/FigCraft` workspace folder (keeps `~/Documents` strictly PARA: only `Projects`, `Areas`, `Resources`, `Archives`)
6. **AI Agents, Skills & Token-Saving Setup:**
   - Clones `https://github.com/rivaldigunawanyusuf/craft-kit.git` into `~/Documents/Projects/Personal/craft-kit` (untouched!)
   - Links `craft-kit` plugin (`~/.gemini/config/plugins/craft-kit`) and the skill for Claude Code and Codex (`~/.claude/skills/craft-kit`, `~/.codex/skills/craft-kit`)
   - Clones `https://github.com/rivaldigunawanyusuf/video-kit.git`, links the skill for every agent, and caches its clipping helpers (`ffmpeg-skill`, `remotion-captions`, `remotion-best-practices`), which load only from the kit
   - Clones `https://github.com/rivaldigunawanyusuf/memory-kit.git`, links it for Claude Code, Antigravity, and Codex, and adds a start hook that loads the current project's memory index (Codex asks to approve it once with `/hooks`)
   - Lets the Antigravity CLI read the skill folders without asking (`agents/antigravity-cli-permissions.json`, read only)
   - Installs the `graphify` skill for Claude Code, Antigravity, and Codex
   - Installs `local-env` rules (`AGENTS.md` with on-demand Design & UI Skill Routing and the Git attribution rule) for every agent
   - Installs bundled `figcraft-design` skill (CLI-first, **0 MCP startup tokens**)
   - Installs all 31 external skills from `agents/skills-manifest.json` (`frontend-design`, `ui-ux-pro-max`, `docx`, `pdf`, `pptx`, `xlsx`, `laravel-best-practices`, `php-best-practices`, `node`, `prisma-*`, and 8 `trailofbits` security skills including `audit-context-building`, `differential-review`, `sharp-edges`, `variant-analysis`, `supply-chain-risk-auditor`, `constant-time-analysis`, `zeroize-audit`, `rust-review`, and 7 `atlassian/forge-skills`) and symlinks across `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, and `~/.gemini/config/skills`
   - Restores `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` (written by `scripts/write-codex-rules.sh` with the RTK, `memory-kit`, `craft-kit`, `local-env`, and `graphify` rules as text, because Codex does not load `@file` lines; run it again after changing a rule), `~/.copilot/copilot-instructions.md`, `~/.copilot/mcp-config.json` (expanding `$HOME` dynamically)
   - Restores exact `rtk` plugin, hooks, and rules (`agents/rtk/`) for **Antigravity (`agy`), Claude Code, and Codex** so command output compression is active from turn 1 on all three agents
   - Keeps **`figcraft` MCP OFF globally** by default (saves ~14,300 tokens/session; use `figcraft-mcp init <project>` or `figcraft-mcp on` when live MCP is wanted)

## Step-by-Step Instructions for the AI Agent

1. Check if Xcode Command Line Tools and Homebrew are installed; install if missing.
2. Run dry-run first to inspect what will happen:
   ```bash
   bash setup.sh --dry-run
   ```
3. Run the full idempotent bootstrap:
   ```bash
   bash setup.sh
   ```
   Optional flags:
   - `--skip-brew`: skip Homebrew bundle
   - `--skip-vscode`: skip VS Code settings/extensions
   - `--skip-skills`: skip external GitHub skills
   - `--skip-dock`: skip Dock & macOS defaults
   - `--skip-prefs`: skip iTerm2 & menu-bar plist imports
4. Verify everything:
   ```bash
   brew bundle check --file Brewfile
   figcraft-cli --version
   figcraft-mcp status
   node --version && python3 --version && uv --version && rtk --version
   find ~/.claude/skills ~/.codex/skills ~/.gemini/config/skills -maxdepth 1 -type l ! -exec test -e {} \; -print
   ```
5. Report clearly what succeeded, what was skipped, and remind the user of the manual steps below.

## Manual Steps (Human-Only, Cannot Be Automated Safely)

1. **Accounts & logins:** `gh auth login`, Antigravity, VS Code sync, Discord, Postman, OrbStack, Raycast.
2. **macOS permissions:** Accessibility / Screen Recording / Login Items for `Raycast`, `Ice`, `Stats`, `Atoll`, and `FineTune`.
3. **FigCraft live window mode (optional):** Open **FigCraft** > **Preferences > AI agents** > check **Let AI agents use this window**, and set the agent folder to `~/Documents/Resources/ArtCraft/Agents/FigCraft` so it does not recreate `~/Documents/ArtCraft`.
4. **Raycast settings:** Import your Raycast backup/cloud sync if you use one (deliberately excluded here to avoid storing account identifiers).
5. **Secrets, SSH keys, and agent auto-approve:** Restore `~/.ssh/`, `.env` files, and API keys from your password manager (never stored in this repo). Re-enable any personal VS Code / agent auto-approve flags locally if you want them.
6. **MesloLGS NF font (if p10k prompt glyphs look off):** Run `p10k configure` inside iTerm2 or install MesloLGS NF; `JetBrains Mono Nerd Font` is already installed via Brewfile.

## Updating This Snapshot Later

Whenever you install new apps/extensions or tweak your Dock/terminal, ask your agent:
> "Update my `mac-bootstrap` snapshot from this Mac and push."
