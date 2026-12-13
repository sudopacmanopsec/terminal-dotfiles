
#!/usr/bin/env bash
# ==============================================================================
# tokyonight-terminal installer
#
#   ./install.sh
#
# Installs configurations directly from this repository.
#
# Installation method:
#   - Copies files and directories (NO symlinks).
#   - Existing files are backed up as .bak-<timestamp>.
#   - Existing Neovim configuration is preserved and extended.
#   - Existing Emacs configuration is preserved and updated.
#   - Existing tmux configuration files are backed up.
#   - zsh is NEVER touched.
#
# The repository is the source of truth.
# ==============================================================================

set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
stamp=$(date +%Y%m%d-%H%M%S)

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m !!\033[0m %s\n' "$*"; }

# ------------------------------------------------------------------------------
# Copy a file from the repository.
# Existing files are backed up before replacement.
# ------------------------------------------------------------------------------

put() {
  local src="$repo/$1"
  local dest="$2"

  if [[ ! -f "$src" ]]; then
    warn "missing source: $src"
    return 1
  fi

  mkdir -p "$(dirname "$dest")"

  if [[ -f "$dest" && ! -L "$dest" ]] && cmp -s "$src" "$dest"; then
    say "unchanged      $dest"
    return
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    mv "$dest" "$dest.bak-$stamp"
    say "backed up      $dest"
  fi

  cp "$src" "$dest"
  say "copied         $dest"
}

# ------------------------------------------------------------------------------
# Copy a directory's contents without replacing the destination directory.
# ------------------------------------------------------------------------------

put_dir() {
  local src="$repo/$1"
  local dest="$2"
  local file

  if [[ ! -d "$src" ]]; then
    warn "missing directory: $src"
    return 1
  fi

  mkdir -p "$dest"

  while IFS= read -r -d '' file; do
    local relative="${file#"$src"/}"
    put "$1/$relative" "$dest/$relative"
  done < <(find "$src" -type f \
    ! -name '.gitignore' \
    ! -path '*/elpa/*' \
    ! -path '*/auto-save-list/*' \
    ! -path '*/tramp/*' \
    -print0)
}

# ------------------------------------------------------------------------------
# Requirements
# ------------------------------------------------------------------------------

command -v git >/dev/null 2>&1 || {
  echo "git is required." >&2
  exit 1
}

# ==============================================================================
# NEOVIM
# ==============================================================================

say "installing Neovim configuration"

mkdir -p "$HOME/.config/nvim"

put_dir nvim "$HOME/.config/nvim"

# ==============================================================================
# TMUX
# ==============================================================================

say "installing tmux configuration"

put tmux/tmux.conf "$HOME/.config/tmux/tmux.conf"
put tmux/help.txt "$HOME/.config/tmux/help.txt"
put tmux/tmux-fzf "$HOME/.local/bin/tmux-fzf"

chmod +x "$HOME/.local/bin/tmux-fzf"

# ==============================================================================
# EMACS
# ==============================================================================

say "installing Emacs configuration"

mkdir -p "$HOME/.emacs.d"

put emacs/init.el "$HOME/.emacs.d/init.el"
put emacs/custom.el "$HOME/.emacs.d/custom.el"

# ==============================================================================
# PRACTICE
# ==============================================================================

say "installing Neovim playground"

put practice/nvim-playground.txt \
  "$HOME/.local/share/nvim-playground.txt"

# ==============================================================================
# DEPENDENCY CHECKS
# ==============================================================================

say "checking dependencies"

missing=()

for c in nvim tmux emacs rg fd fzf wl-copy less; do
  command -v "$c" >/dev/null 2>&1 || missing+=("$c")
done

if ((${#missing[@]})); then
  warn "missing commands: ${missing[*]}"
  warn "see README.md for package installation instructions"
else
  say "all commands found"
fi

# ==============================================================================
# NEOVIM VERSION
# ==============================================================================

if command -v nvim >/dev/null 2>&1; then
  maj=0
  min=0

  read -r maj min < <(
    nvim --version |
      sed -n '1s/^NVIM v\([0-9]*\)\.\([0-9]*\).*/\1 \2/p'
  ) || true

  if ((maj == 0 && min < 11)); then
    warn "Neovim 0.$min detected; configuration requires 0.11+"
  else
    say "Neovim version check passed"
  fi
fi

# ==============================================================================
# FINISHED
# ==============================================================================

cat <<'MSG'

Done! Configurations installed successfully.

Installation method: COPY (no symlinks)

Installed:
  - Neovim:    ~/.config/nvim
  - tmux:      ~/.config/tmux
  - tmux-fzf:  ~/.local/bin/tmux-fzf
  - Emacs:     ~/.emacs.d
  - Playground: ~/.local/share/nvim-playground.txt

Existing files were backed up when necessary.

zsh was NOT touched.

Next steps:
  - Open Neovim and allow plugins to install.
  - Restart tmux or reload with Ctrl+space then r.
  - Open Emacs to load your configuration.

To update the repository after editing installed configurations,
copy your changes back into the corresponding repository folders.

MSG

