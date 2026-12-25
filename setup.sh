#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
SKIP_BREW=0
SKIP_VSCODE=0
SKIP_SKILLS=0
SKIP_DOCK=0
SKIP_PREFS=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --skip-brew) SKIP_BREW=1 ;;
    --skip-vscode) SKIP_VSCODE=1 ;;
    --skip-skills) SKIP_SKILLS=1 ;;
    --skip-dock) SKIP_DOCK=1 ;;
    --skip-prefs) SKIP_PREFS=1 ;;
    -h|--help)
      echo "Usage: bash setup.sh [--dry-run] [--skip-brew] [--skip-vscode] [--skip-skills] [--skip-dock] [--skip-prefs]"
      exit 0
      ;;
    *)
      echo "Unknown flag: $arg" >&2
      exit 2
      ;;
  esac
done

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

echo "==> mac-bootstrap starting (repo: $REPO_ROOT)"

# 1. Xcode CLI Tools & Homebrew
if [[ "$SKIP_BREW" -eq 0 ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "==> Homebrew not found; installing Homebrew"
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo '[dry-run] /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    else
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
      fi
    fi
  fi
  echo "==> Installing Homebrew formulae, fonts, and desktop apps"
  run brew bundle --file "$REPO_ROOT/Brewfile"
fi

# 2. Oh My Zsh, Powerlevel10k, and Zsh plugins
echo "==> Setting up Oh My Zsh, Powerlevel10k, and plugins"
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] install oh-my-zsh (RUNZSH=no CHSH=no)"
  else
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
fi
OMZ_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [[ ! -d "$OMZ_CUSTOM/themes/powerlevel10k" ]]; then
  run git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$OMZ_CUSTOM/themes/powerlevel10k"
fi
if [[ ! -d "$OMZ_CUSTOM/plugins/zsh-autosuggestions" ]]; then
  run git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$OMZ_CUSTOM/plugins/zsh-autosuggestions"
fi
if [[ ! -d "$OMZ_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
  run git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$OMZ_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# 3. Dotfiles & shell configs
echo "==> Restoring dotfiles (.zshrc, .zprofile, .p10k.zsh, .gitconfig, mise, bat, iTerm2 integration)"
run mkdir -p "$HOME/.config/mise" "$HOME/.config/bat/themes" "$HOME/.local/bin" \
  "$HOME/Documents/Projects/Office" \
  "$HOME/Documents/Projects/Personal" \
  "$HOME/Documents/Projects/Freelance" \
  "$HOME/Documents/Projects/Lab" \
  "$HOME/Documents/Areas" \
  "$HOME/Documents/Resources/ArtCraft/Agents/FigCraft" \
  "$HOME/Documents/Archives"

# Seed generic PARA project rules only when missing (never overwrite customized files)
if [[ -d "$REPO_ROOT/templates/projects" ]]; then
  while IFS= read -r tmpl; do
    rel="${tmpl#"$REPO_ROOT/templates/projects/"}"
    dst="$HOME/Documents/Projects/$rel"
    if [[ ! -f "$dst" ]]; then
      run mkdir -p "$(dirname "$dst")"
      run cp "$tmpl" "$dst"
    fi
  done < <(find "$REPO_ROOT/templates/projects" -type f | sort)
fi
run cp "$REPO_ROOT/dotfiles/.zshrc" "$HOME/.zshrc"
run cp "$REPO_ROOT/dotfiles/.zprofile" "$HOME/.zprofile"
run cp "$REPO_ROOT/dotfiles/.p10k.zsh" "$HOME/.p10k.zsh"
run cp "$REPO_ROOT/dotfiles/.gitconfig" "$HOME/.gitconfig"
run cp "$REPO_ROOT/dotfiles/.config/mise/config.toml" "$HOME/.config/mise/config.toml"
if [[ -f "$REPO_ROOT/dotfiles/.iterm2_shell_integration.zsh" ]]; then
  run cp "$REPO_ROOT/dotfiles/.iterm2_shell_integration.zsh" "$HOME/.iterm2_shell_integration.zsh"
fi
if [[ -d "$REPO_ROOT/dotfiles/.config/bat/themes" ]]; then
  run cp -R "$REPO_ROOT/dotfiles/.config/bat/themes/" "$HOME/.config/bat/themes/"
  if command -v bat >/dev/null 2>&1; then
    run bat cache --build
  fi
fi

# 4. iTerm2 & menu bar utility preferences
if [[ "$SKIP_PREFS" -eq 0 ]]; then
  echo "==> Restoring iTerm2 and menu bar utility preferences"
  for dom in com.googlecode.iterm2 eu.exelban.Stats com.jordanbaird.Ice com.Ebullioscopic.Atoll com.finetuneapp.FineTune; do
    plist="$REPO_ROOT/prefs/$dom.plist"
    if [[ -f "$plist" ]]; then
      if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "[dry-run] defaults import $dom < $plist (expanding __HOME__ -> $HOME)"
      else
        sed "s|__HOME__|$HOME|g" "$plist" | defaults import "$dom" -
      fi
    fi
  done
fi

# 5. Dock (bottom navbar), Dark mode, and Login Items
if [[ "$SKIP_DOCK" -eq 0 ]]; then
  echo "==> Restoring macOS Dock layout and Dark mode"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    python3 "$REPO_ROOT/scripts/restore-dock.sh" --dry-run
  else
    python3 "$REPO_ROOT/scripts/restore-dock.sh"
  fi
  echo "==> Registering Login Items (Atoll, FineTune, Ice, Raycast, Stats)"
  for app_name in Atoll FineTune Ice Raycast Stats; do
    app_path="/Applications/${app_name}.app"
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] ensure login item $app_path"
    elif [[ -d "$app_path" ]]; then
      osascript -e "tell application \"System Events\" to if not (exists login item \"$app_name\") then make new login item at end with properties {path:\"$app_path\", hidden:false}" >/dev/null 2>&1 || true
    fi
  done
fi

# 6. VS Code settings & extensions
if [[ "$SKIP_VSCODE" -eq 0 ]]; then
  echo "==> Restoring VS Code settings and extensions"
  VSCODE_USER="$HOME/Library/Application Support/Code/User"
  run mkdir -p "$VSCODE_USER"
  run cp "$REPO_ROOT/vscode/settings.json" "$VSCODE_USER/settings.json"
  CODE_BIN=""
  if command -v code >/dev/null 2>&1; then
    CODE_BIN="code"
  elif [[ -x "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]]; then
    CODE_BIN="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
  fi
  if [[ -n "$CODE_BIN" ]]; then
    while IFS= read -r ext; do
      [[ -z "$ext" ]] && continue
      run "$CODE_BIN" --install-extension "$ext" --force
    done < "$REPO_ROOT/vscode/extensions.txt"
  else
    echo "WARN: VS Code CLI not found; skipped extension installs."
  fi
fi

# 7. Runtimes (mise, uv tools, FigCraft CLI/MCP)
echo "==> Setting up mise runtimes, uv tools, and FigCraft CLI-first tooling"
if command -v mise >/dev/null 2>&1 || [[ "$DRY_RUN" -eq 1 ]]; then
  run mise install
fi
if command -v uv >/dev/null 2>&1 || [[ "$DRY_RUN" -eq 1 ]]; then
  run uv tool install graphifyy
fi
GRAPHIFY="$(command -v graphify || echo "$HOME/.local/bin/graphify")"
if [[ -x "$GRAPHIFY" || "$DRY_RUN" -eq 1 ]]; then
  run "$GRAPHIFY" install --platform claude
  run "$GRAPHIFY" install --platform antigravity
fi
if [[ -x "/Applications/FigCraft.app/Contents/MacOS/figcraft-cli" || "$DRY_RUN" -eq 1 ]]; then
  run ln -sfn "/Applications/FigCraft.app/Contents/MacOS/figcraft-cli" "$HOME/.local/bin/figcraft-cli"
fi
run cp "$REPO_ROOT/agents/figcraft-mcp.py" "$HOME/.local/bin/figcraft-mcp"
run chmod +x "$HOME/.local/bin/figcraft-mcp"

# 8. CraftKit (cloned separately; untouched), local-env rules, agent instructions, and skills
echo "==> Setting up CraftKit, agent instructions, and skills"
run mkdir -p "$HOME/Documents/Projects/Personal" "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.codex/skills" "$HOME/.gemini/config/skills" "$HOME/.gemini/config/plugins/local-env/rules" "$HOME/.copilot"

if [[ ! -d "$HOME/Documents/Projects/Personal/craftkit" ]]; then
  run git clone https://github.com/rivaldigunawanyusuf/craftkit.git "$HOME/Documents/Projects/Personal/craftkit"
fi
run ln -sfn "$HOME/Documents/Projects/Personal/craftkit" "$HOME/.gemini/config/plugins/craftkit"
run ln -sfn "$HOME/Documents/Projects/Personal/craftkit/skills/craftkit" "$HOME/.claude/skills/craftkit"
run ln -sfn "$HOME/Documents/Projects/Personal/craftkit/skills/craftkit" "$HOME/.codex/skills/craftkit"

# Demo Video Kit (cloned separately). get-helpers.sh caches the clipping skills, which load only from the kit.
if [[ ! -d "$HOME/Documents/Projects/Personal/demo-video-kit" ]]; then
  run git clone https://github.com/rivaldigunawanyusuf/demo-video-kit.git "$HOME/Documents/Projects/Personal/demo-video-kit"
fi
run ln -sfn "$HOME/Documents/Projects/Personal/demo-video-kit/skills/demo-video-kit" "$HOME/.agents/skills/demo-video-kit"
run ln -sfn "../../.agents/skills/demo-video-kit" "$HOME/.claude/skills/demo-video-kit"
run ln -sfn "../../.agents/skills/demo-video-kit" "$HOME/.codex/skills/demo-video-kit"
run ln -sfn "../../../.agents/skills/demo-video-kit" "$HOME/.gemini/config/skills/demo-video-kit"
if [[ "$SKIP_SKILLS" -eq 0 ]]; then
  run bash "$HOME/Documents/Projects/Personal/demo-video-kit/skills/demo-video-kit/get-helpers.sh" || echo "WARN: clipping helpers were not downloaded; run get-helpers.sh again later." >&2
fi

# Memory Kit (cloned separately). Antigravity reads it as a plugin, Codex reads skills from ~/.agents/skills.
MEMORY_KIT="$HOME/Documents/Projects/Personal/memory-kit"
if [[ ! -d "$MEMORY_KIT" ]]; then
  run git clone https://github.com/rivaldigunawanyusuf/memory-kit.git "$MEMORY_KIT"
fi
run ln -sfn "$MEMORY_KIT" "$HOME/.gemini/config/plugins/memory-kit"
run ln -sfn "$MEMORY_KIT/skills/memory-kit" "$HOME/.agents/skills/memory-kit"
run ln -sfn "../../.agents/skills/memory-kit" "$HOME/.claude/skills/memory-kit"

run cp "$REPO_ROOT/agents/local-env-AGENTS.md" "$HOME/.gemini/config/plugins/local-env/rules/AGENTS.md"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] write local-env plugin.json, ~/.claude/CLAUDE.md, ~/.codex/AGENTS.md, ~/.copilot/copilot-instructions.md, ~/.copilot/mcp-config.json"
else
  cat > "$HOME/.gemini/config/plugins/local-env/plugin.json" << 'EOF'
{
  "name": "local-env",
  "version": "1.0.0",
  "description": "On-demand local environment triggers and design skill auto-routing."
}
EOF
  sed "s|\$HOME|$HOME|g" "$REPO_ROOT/agents/claude-CLAUDE.md" > "$HOME/.claude/CLAUDE.md"
  bash "$REPO_ROOT/scripts/write-codex-rules.sh"
  cp "$REPO_ROOT/agents/copilot-instructions.md" "$HOME/.copilot/copilot-instructions.md"
  if [[ ! -f "$HOME/.copilot/mcp-config.json" ]]; then
    cp "$REPO_ROOT/agents/copilot-mcp-config.json" "$HOME/.copilot/mcp-config.json"
  fi
fi

# Bundled figcraft-design skill (CLI-first)
run mkdir -p "$HOME/.agents/skills/figcraft-design"
run cp "$REPO_ROOT/agents/figcraft-design/SKILL.md" "$HOME/.agents/skills/figcraft-design/SKILL.md"
run ln -sfn "../../.agents/skills/figcraft-design" "$HOME/.claude/skills/figcraft-design"
run ln -sfn "../../.agents/skills/figcraft-design" "$HOME/.codex/skills/figcraft-design"
run ln -sfn "../../../.agents/skills/figcraft-design" "$HOME/.gemini/config/skills/figcraft-design"

# Antigravity CLI: read access to the skill folders only
run python3 "$REPO_ROOT/scripts/allow-antigravity-skills.py"

# External skills
if [[ "$SKIP_SKILLS" -eq 0 ]]; then
  if command -v npx >/dev/null 2>&1 || [[ "$DRY_RUN" -eq 1 ]]; then
    python3 - "$REPO_ROOT/agents/skills-manifest.json" "$DRY_RUN" << 'PY'
import json, pathlib, subprocess, sys

manifest = json.loads(pathlib.Path(sys.argv[1]).read_text())
dry = sys.argv[2] == "1"
home = pathlib.Path.home()

for item in manifest["external_skills"]:
    cmd = ["npx", "-y", "skills", "add", item["repo"], "--skill", item["skill"], "-g", "-y"]
    if dry:
        print("[dry-run]", " ".join(cmd))
        continue
    res = subprocess.run(cmd)
    if res.returncode != 0:
        print(f"WARN: failed to install {item['skill']} from {item['repo']}", file=sys.stderr)
        continue
    skill_dir = home / ".agents/skills" / item["skill"]
    if skill_dir.exists():
        targets = [home / ".claude/skills"] if item.get("agent") == "claude" else [
            home / ".claude/skills",
            home / ".codex/skills",
            home / ".gemini/config/skills",
        ]
        for t in targets:
            link = t / item["skill"]
            rel = "../../../.agents/skills/" + item["skill"] if ".gemini" in str(t) else "../../.agents/skills/" + item["skill"]
            if not link.exists() and not link.is_symlink():
                link.symlink_to(rel)
PY
  else
    echo "WARN: npx not found; run setup again with --skip-brew --skip-vscode --skip-dock --skip-prefs after mise installs node."
  fi
fi

# 9. RTK hooks and rules (identical token compression for Antigravity, Claude Code, Codex)
if command -v rtk >/dev/null 2>&1 || [[ "$DRY_RUN" -eq 1 ]]; then
  echo "==> Restoring RTK plugin, hooks, and rules (Antigravity, Claude Code, Codex)"
  run mkdir -p "$HOME/.gemini/config/plugins/rtk/rules" "$HOME/.claude" "$HOME/.codex"
  run cp "$REPO_ROOT/agents/rtk/agy-plugin.json" "$HOME/.gemini/config/plugins/rtk/plugin.json"
  run cp "$REPO_ROOT/agents/rtk/agy-hooks.json" "$HOME/.gemini/config/plugins/rtk/hooks.json"
  run cp "$REPO_ROOT/agents/rtk/agy-AGENTS.md" "$HOME/.gemini/config/plugins/rtk/rules/AGENTS.md"
  run cp "$REPO_ROOT/agents/rtk/claude-RTK.md" "$HOME/.claude/RTK.md"
  run cp "$REPO_ROOT/agents/rtk/codex-RTK.md" "$HOME/.codex/RTK.md"
  run cp "$REPO_ROOT/agents/rtk/codex-hooks.json" "$HOME/.codex/hooks.json"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] merge agents/rtk/claude-settings.json into $HOME/.claude/settings.json"
    echo "[dry-run] link ~/.codex/skills/graphify -> ../../.gemini/config/skills/graphify (if present)"
  else
    python3 - "$REPO_ROOT/agents/rtk/claude-settings.json" "$HOME/.claude/settings.json" << 'PY'
import json, pathlib, sys
src = json.loads(pathlib.Path(sys.argv[1]).read_text())
dst_p = pathlib.Path(sys.argv[2])
dst = json.loads(dst_p.read_text()) if dst_p.exists() else {}
hooks = dst.setdefault("hooks", {})
pre = hooks.setdefault("PreToolUse", [])
if not any("rtk hook claude" in json.dumps(item) for item in pre):
    pre.extend(src["hooks"]["PreToolUse"])
dst_p.write_text(json.dumps(dst, indent=2) + "\n")
PY
    if [[ -d "$HOME/.gemini/config/skills/graphify" && ! -e "$HOME/.codex/skills/graphify" ]]; then
      ln -sfn "../../.gemini/config/skills/graphify" "$HOME/.codex/skills/graphify"
    fi
  fi
fi

# 10. Memory index at the start of each session (Claude Code, Codex)
echo "==> Adding the memory-kit start hook"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] add the memory-kit SessionStart hook to ~/.claude/settings.json and ~/.codex/hooks.json"
else
  python3 - "$MEMORY_KIT/skills/memory-kit/scripts/memory.py" "$HOME/.claude/settings.json" "$HOME/.codex/hooks.json" << 'PY'
import json, pathlib, sys
script, *files = sys.argv[1:]
for name in files:
    path = pathlib.Path(name)
    data = json.loads(path.read_text()) if path.exists() else {}
    start = data.setdefault("hooks", {}).setdefault("SessionStart", [])
    if not any("memory-kit" in json.dumps(item) for item in start):
        start.append({"hooks": [{"type": "command", "command": f'python3 "{script}" index', "timeout": 10}]})
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
PY
fi

echo "==> Keeping FigCraft MCP OFF globally (0 token startup overhead; CLI-first mode)."
echo "==> Done! Review BOOTSTRAP.md for the final manual logins and macOS permissions."
