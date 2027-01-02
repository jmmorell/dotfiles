# --- Clean up the terminal before each prompt ---
# If ssh drops or a program crashes, the mouse, focus and keyboard modes it
# enabled stay on, and the shell gets their events as text.
autoload -Uz add-zsh-hook
_reset_term_modes() {
  [[ -t 1 && $TERM != linux ]] && printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1004l\e[=0u'
}
add-zsh-hook precmd _reset_term_modes
