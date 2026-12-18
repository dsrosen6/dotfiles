# ── Environment / PATH ─────────────────────────
export PATH="$HOME/.local/bin:$PATH"

# Per-machine env vars (kept out of dotfiles)
if [ -f ~/.env_vars ]; then
    source ~/.env_vars
fi

# Set editor to nvim if present - used for sudoedit
if command -v nvim >/dev/null 2>&1; then
    export EDITOR=nvim
fi

# Go
if [ -d /usr/local/go ]; then
    export PATH="$PATH:/usr/local/go/bin:$HOME/go/bin"
fi

# ── Plugin config ──────────────────────────────
ZSH_AUTOSUGGEST_STRATEGY=(
    completion
    history
)
export ZVM_VI_EDITOR=nvim

# ── Completions ────────────────────────────────
# Must be set before OMZ, which runs compinit
fpath=(~/.docker/completions ~/.zsh/completions $fpath)

# ── Oh My Zsh ──────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
zstyle ':omz:update' mode reminder
ZSH_THEME="robbyrussell"

plugins=(git zsh-autosuggestions zsh-vi-mode vscode zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

# ── Aliases ────────────────────────────────────
alias lg="lazygit"
alias n="nvim"
alias t="tmux"
alias y="yazi"
alias ccstatusline="npx -y ccstatusline@latest"

# ── Functions ──────────────────────────────────
# mcd <zoxide-query> <new-dir>
# Resolve a dir with zoxide, create <new-dir> inside it, and cd there
mcd() {
    if ! command -v zoxide >/dev/null 2>&1; then
        echo "mcd: zoxide not found" >&2
        return 1
    fi

    if [ "$#" -ne 2 ]; then
        echo "usage: mcd <zoxide-query> <new-dir>" >&2
        return 2
    fi

    local base target
    base=$(zoxide query -- "$1") || {
        echo "mcd: no zoxide match for '$1'" >&2
        return 1
    }

    target="$base/$2"
    if [ -d "$target" ]; then
        echo "mcd: '$target' already exists"
    else
        mkdir -p -- "$target" || return
    fi

    cd "$target"
}

# omz-up: update Oh My Zsh, then every git-based custom plugin
omz-up() {
    # 1. Oh My Zsh itself (also covers built-in plugins like git, vscode)
    echo "==> oh-my-zsh"
    ZSH="$ZSH" command zsh -f "$ZSH/tools/upgrade.sh" -v minimal || echo "   update failed"

    # 2. Each custom plugin that is its own git repo
    local dir name before after
    for dir in "${ZSH_CUSTOM:-$ZSH/custom}"/plugins/*(/N); do
        [[ -d "$dir/.git" ]] || continue
        name=${dir:t}
        before=$(git -C "$dir" rev-parse --short HEAD)
        if git -C "$dir" pull --ff-only -q 2>/dev/null; then
            after=$(git -C "$dir" rev-parse --short HEAD)
            if [[ $before == $after ]]; then
                echo "==> $name: up to date"
            else
                echo "==> $name: $before -> $after"
            fi
        else
            echo "==> $name: pull failed (local changes or diverged), skipped"
        fi
    done

    echo "Done. Run 'exec zsh' to load the updates."
}

# ── Tool init (keep last) ──────────────────────
# Only use cd for zoxide if in an interactive shell,
# otherwise it causes issues in claude code sessions
[[ -o interactive ]] && eval "$(zoxide init zsh --cmd cd)"
