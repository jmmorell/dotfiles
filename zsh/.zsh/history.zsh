# --- History ---
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
unsetopt SHARE_HISTORY      # Don't share history between open tabs (Oh My Zsh turns it on)
setopt INC_APPEND_HISTORY   # Save each command immediately (other tabs see it when they open)
setopt HIST_IGNORE_DUPS     # Don't save a command repeated right after itself
setopt HIST_REDUCE_BLANKS   # Strip extra spaces before saving
setopt EXTENDED_HISTORY     # Save the date and time of each command

# h            → last 40 commands, with number, date and time
# h text       → every command that contains "text"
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
