# --- Historial ---
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
setopt INC_APPEND_HISTORY   # Desa cada ordre immediatament
setopt HIST_IGNORE_DUPS     # No desa una ordre repetida just després de si mateixa
setopt HIST_REDUCE_BLANKS   # Treu espais sobrers abans de desar
setopt SHARE_HISTORY        # Comparteix l'historial entre sessions obertes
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
