
#!/usr/bin/env bash
# ==============================================================================
# tokyonight-terminal installer
#
#   ./install.sh
#
# Installs directly from this repository using symlinks.
# The repository is the single source of truth.
# Existing files are backed up before replacement.
# zsh is NEVER touched.
# ==============================================================================

set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
stamp=$(date +%Y%m%d-%H%M%S)

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m !!\033[0m %s\n' "$*"; }

# Link <repo path> <destination>
put() {
  local src="$repo/$1"
  local dest="$2"

  if [[ ! -e "$src" ]]; then
    warn "missing source: $src"
    return 1
  fi

  mkdir -p "$(dirname "$dest")"

  if [[ -L "$dest" ]] &&
     [[ "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
    say "already linked  $dest"
    return
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    mv "$dest" "$dest.bak-$stamp"
    say "backed up      $dest -> $dest.bak-$stamp"
  fi

  ln -s "$src" "$dest"
  say "linked         $dest"
}

command -v git >/dev/null || {
  echo "git is required" >&2
  exit 1
}

# ---- Neovim ------------------------------------------------------------------

say "installing Neovim configuration"

put nvim "$HOME/.config/nvim"


# ---- Emacs -------------------------------------------------------------------

say "installing Emacs configuration"

put emacs "$HOME/.emacs.d"


# ---- tmux --------------------------------------------------------------------

say "installing tmux configuration"

put tmux/tmux.conf "$HOME/.config/tmux/tmux.conf"
put tmux/help.txt "$HOME/.config/tmux/help.txt"
put tmux/tmux-fzf "$HOME/.local/bin/tmux-fzf"

chmod +x "$repo/tmux/tmux-fzf"

# ---- practice ----------------------------------------------------------------

say "installing Neovim playground"

put practice/nvim-playground.txt \
  "$HOME/.local/share/nvim-playground.txt"

# ---- checks ------------------------------------------------------------------

say "checking dependencies"

missing=()

for c in nvim tmux emacs rg fd fzf wl-copy less; do
  command -v "$c" >/dev/null 2>&1 || missing+=("$c")
done

if ((${#missing[@]})); then
  warn "missing: ${missing[*]} (see README.md)"
else
  say "all commands found"
fi

if command -v nvim >/dev/null 2>&1; then
  version=$(nvim --version | sed -n '1s/^NVIM v//p')
  say "Neovim version: $version"
fi

cat <<'MSG'

Done. Everything is sourced directly from this repository.

  - Neovim: ~/.config/nvim
  - tmux:   ~/.config/tmux
  - zsh:    untouched

Changes made inside the repository apply immediately.

Start Neovim and allow its plugin manager to install plugins.

Reload tmux:
  tmux kill-server
  tmux

MSG

