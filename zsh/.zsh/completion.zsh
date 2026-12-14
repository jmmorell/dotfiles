# --- Autocompletat amb Tab ---
# Necessita compinit (el crida Oh My Zsh, o el ~/.zshrc local abans d'aquest fitxer).
zmodload zsh/complist

# Menú navegable amb fletxes, amb la selecció ressaltada
zstyle ':completion:*' menu select

# Sense distingir majúscules: "doc" completa "Documents"
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
