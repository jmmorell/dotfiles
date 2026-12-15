# --- Historial ---
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
unsetopt SHARE_HISTORY      # No comparteix l'historial entre pestanyes obertes (Oh My Zsh ho activa)
setopt INC_APPEND_HISTORY   # Desa cada ordre immediatament (les altres pestanyes la veuen en obrir-se)
setopt HIST_IGNORE_DUPS     # No desa una ordre repetida just després de si mateixa
setopt HIST_REDUCE_BLANKS   # Treu espais sobrers abans de desar
setopt EXTENDED_HISTORY     # Desa la data i hora de cada ordre

# h            → últimes 40 ordres, amb número, data i hora
# h text       → totes les ordres que contenen "text"
h() {
  local out
  if (( $# )); then
    out=$(fc -li 1 | grep -i -- "$*")
  else
    out=$(fc -li -40)
  fi
  [[ -n $out ]] || return 1
  if [[ -t 1 ]]; then
    print -r -- "$out" | sed -E $'s/^( *[0-9]+\\*? +)([0-9-]+ [0-9:]+)/\e[90m\\1\e[36m\\2\e[0m/'
  else
    print -r -- "$out"
  fi
}
