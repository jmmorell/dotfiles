# --- fzf: interactive search ---
# Ctrl+R history · Ctrl+T files · Alt+C directories
# macOS: brew install fzf · Ubuntu: sudo apt install fzf
if (( $+commands[fzf] )); then
  # List below the prompt (40% of the height), with colours for a light theme
  export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border --color=light'

  # Preview alongside: the file's text (or its type, if binary) and the folder's contents
  export FZF_CTRL_T_OPTS="--height=70% --preview 'if [ -d {} ]; then ls -A {}; elif grep -Iq . {}; then head -200 {}; else file -b {}; fi'"
  export FZF_ALT_C_OPTS="--height=70% --preview 'ls -A {}'"

  if _fzf_init=$(fzf --zsh 2>/dev/null); then
    eval "$_fzf_init"
    # Folders not worth walking (older versions lack this option)
    FZF_CTRL_T_OPTS+=' --walker-skip=.git,node_modules,Library'
    FZF_ALT_C_OPTS+=' --walker-skip=.git,node_modules,Library'
  else   # Older versions (Ubuntu)
    for _fzf_init in /usr/share/doc/fzf/examples/{completion,key-bindings}.zsh; do
      [ -f "$_fzf_init" ] && source "$_fzf_init"
    done
  fi
  unset _fzf_init
fi
