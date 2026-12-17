# --- fzf: cerca interactiva ---
# Ctrl+R historial · Ctrl+T fitxers · Alt+C directoris
# macOS: brew install fzf · Ubuntu: sudo apt install fzf
if (( $+commands[fzf] )); then
  # Llista sota el prompt (40% de l'alçada), amb colors per a tema clar
  export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border --color=light'

  # Previsualització al costat: text del fitxer (o tipus, si és binari) i contingut de la carpeta
  export FZF_CTRL_T_OPTS="--height=70% --preview 'if [ -d {} ]; then ls -A {}; elif grep -Iq . {}; then head -200 {}; else file -b {}; fi'"
  export FZF_ALT_C_OPTS="--height=70% --preview 'ls -A {}'"

  if _fzf_init=$(fzf --zsh 2>/dev/null); then
    eval "$_fzf_init"
    # Carpetes que no val la pena recórrer (les versions antigues no tenen aquesta opció)
    FZF_CTRL_T_OPTS+=' --walker-skip=.git,node_modules,Library'
    FZF_ALT_C_OPTS+=' --walker-skip=.git,node_modules,Library'
  else   # Versions antigues (Ubuntu)
    for _fzf_init in /usr/share/doc/fzf/examples/{completion,key-bindings}.zsh; do
      [ -f "$_fzf_init" ] && source "$_fzf_init"
    done
  fi
  unset _fzf_init
fi
