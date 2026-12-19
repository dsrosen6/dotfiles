# Read by every zsh, including non-interactive ones (Rex bindings, ssh commands).
# Keep this small and silent: no output, aliases, or plugins.

# Drop duplicate PATH entries, since .zshrc adds these again
typeset -U path PATH

export PATH="$HOME/.local/bin:$PATH"

# Go
if [ -d /usr/local/go ]; then
    export PATH="$PATH:/usr/local/go/bin:$HOME/go/bin"
fi
