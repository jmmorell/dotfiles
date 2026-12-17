# --- fzf: cerca interactiva ---
# Ctrl+R historial · Ctrl+T fitxers · Alt+C directoris
# macOS: brew install fzf · Ubuntu: sudo apt install fzf
if (( $+commands[fzf] )); then
  # Llista sota el prompt (40% de l'alçada), amb colors per a tema clar
  export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border --color=light'

  if _fzf_init=$(fzf --zsh 2>/dev/null); then
    eval "$_fzf_init"
  else   # Versions antigues (Ubuntu)
    for _fzf_init in /usr/share/doc/fzf/examples/{completion,key-bindings}.zsh; do
      [ -f "$_fzf_init" ] && source "$_fzf_init"
    done
  fi
  unset _fzf_init
fi
