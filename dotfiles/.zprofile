eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# mise shims (agar login shell / GUI tools seperti VS Code juga menemukan node & python)
export PATH="$HOME/.local/share/mise/shims:$PATH"

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# Hapus duplikat entry di PATH sambil mempertahankan urutan prioritas
typeset -U path PATH
