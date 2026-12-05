# ==========================================
# PATH
# ==========================================

typeset -U path PATH

path=(
    "$HOME/.local/bin"
    "$HOME/.local/share/bin"
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
    "$HOME/.npm-global/bin"
    "$HOME/.bun/bin"
    "$HOME/.deno/bin"
    /usr/local/bin
    /usr/bin
    /bin
    /usr/local/sbin
    /usr/sbin
    /sbin
)

export PATH

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

# ==========================================
# XDG
# ==========================================

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

# ==========================================
alias aa='doas apk add'
alias sudo='doas'
alias ff='fastfetch'
alias ar='doas apk del'
alias szsh='source ~/.zshrc'
alias cl='clear'

# ==========================================

# ==========================================
# DEVELOPMENT
# ==========================================

export EDITOR=nvim
export VISUAL=nvim
export PAGER=less

# Zig cache
export ZIG_GLOBAL_CACHE_DIR="$HOME/.cache/zig"

# Rust
export CARGO_HOME="$HOME/.cargo"

# Prompt
PROMPT='%F{white}%m:%f%F{248}%~%f%F{white}%(!.#.$)%f '

# COMPLETION

fpath=("$HOME/.config/zsh/plugins/zsh-completions/src" $fpath)

autoload -Uz compinit
compinit

# HISTORY SEARCH

source "$HOME/.config/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh"

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# FZF

source "$HOME/.config/zsh/plugins/fzf/shell/key-bindings.zsh"
source "$HOME/.config/zsh/plugins/fzf/shell/completion.zsh"

# SYNTAX HIGHLIGHTING

source "$HOME/.config/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# Autosuggestions
source ~/.config/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
