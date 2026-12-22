# --- Tab completion ---
# Needs compinit (called by Oh My Zsh, or by ~/.zshrc before this file).
zmodload zsh/complist

# Menu navigable with the arrow keys, with the selection highlighted
zstyle ':completion:*' menu select

# Case-insensitive: "doc" completes "Documents"
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
