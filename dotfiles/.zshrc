# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# --- Modern CLI Tools & Aliases ---
# eza (pengganti ls dengan icon & info git)
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=auto'
  alias ll='eza -la --icons=auto --git --group-directories-first'
  alias la='eza -a --icons=auto --group-directories-first'
  alias lt='eza --tree --level=2 --icons=auto'
fi

# bat (pengganti cat dengan syntax highlighting)
if command -v bat >/dev/null 2>&1; then
  alias cat='bat --paging=never'
  export BAT_THEME="Catppuccin Mocha"
fi

# zoxide (navigasi folder pintar dengan command: z <nama-folder>)
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# fzf (fuzzy finder: Ctrl+R history, Ctrl+T file, Alt+C folder)
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
  # Catppuccin Mocha palette for fzf
  export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a \
--color=border:#313244,label:#cdd6f4"
fi

# Practical shortcuts
alias ..='cd ..'
alias ...='cd ../..'
alias cls='clear'
alias gs='git status'
alias gl='git log --oneline --graph --decorate -n 20'
alias reload='source ~/.zshrc'

# mise (version manager untuk Node.js, Python, dll)
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# iTerm2 Shell Integration (membantu status bar menampilkan folder & git secara akurat)
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# Powerlevel10k config (jalankan `p10k configure` untuk menyesuaikan tampilan prompt)
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Hapus duplikat entry di PATH sambil mempertahankan urutan prioritas
typeset -U path PATH
