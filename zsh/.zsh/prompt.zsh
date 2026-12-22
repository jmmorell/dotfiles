# --- Prompt: path, git branch, error, duration, date/time ---
autoload -Uz vcs_info add-zsh-hook
zmodload zsh/datetime

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats '%b%u%c'
zstyle ':vcs_info:git:*' actionformats '%b|%a%u%c'

_prompt_preexec() { _prompt_start=$EPOCHREALTIME }

_prompt_precmd() {
  local exit=$?

  # Blank line before every prompt except the first
  if [[ -n $_prompt_drawn ]]; then print; else _prompt_drawn=1; fi
  vcs_info

  # Branch + commits to push/pull
  local git="" ab="" counts
  if [[ -n $vcs_info_msg_0_ ]]; then
    counts=$(git rev-list --left-right --count @{upstream}...HEAD 2>/dev/null)
    if [[ -n $counts ]]; then
      local behind=${counts%%[[:space:]]*} ahead=${counts##*[[:space:]]}
      (( ahead ))  && ab+="↑$ahead"
      (( behind )) && ab+="↓$behind"
    fi
    git="$vcs_info_msg_0_$ab"
  fi

  # Error and duration (only if a command ran)
  local err="" took=""
  if [[ -n $_prompt_start ]]; then
    local -i secs=$(( EPOCHREALTIME - _prompt_start ))
    (( exit != 0 )) && err="✘ $exit"
    (( secs >= 5 )) && took="took ${secs}s"
    unset _prompt_start
  fi

  # Date: "14 Dec 14:32"
  local date=$(LC_ALL=C; strftime '%-d %b' $EPOCHSECONDS)
  local hora=$(strftime '%H:%M' $EPOCHSECONDS)

  # Uncoloured texts to work out the space between left and right
  local path_txt=${(%):-%~}
  local left_txt="$path_txt${git:+  $git}"
  local right_txt="${err:+$err  }${took:+$took  }$date $hora"
  local -i pad=$(( COLUMNS - ${(m)#left_txt} - ${(m)#right_txt} - 1 ))
  (( pad < 2 )) && pad=2

  # Escape % in case a branch or path contains one
  git=${git//\%/%%}; path_txt=${path_txt//\%/%%}
  # With PROMPT_SUBST (Oh My Zsh turns it on), avoid running $(...) or `...`
  if [[ -o promptsubst ]]; then
    git=${git//\\/\\\\};           path_txt=${path_txt//\\/\\\\}
    git=${git//\$/\\\$};           path_txt=${path_txt//\$/\\\$}
    git=${git//\`/\\\`};           path_txt=${path_txt//\`/\\\`}
  fi

  local g="" e="" t=""
  [[ -n $git  ]] && g="  %F{magenta}${git}%f"
  [[ -n $err  ]] && e="%F{red}${err}%f  "
  [[ -n $took ]] && t="%F{yellow}${took}%f  "

  PROMPT="%F{blue}${path_txt}%f${g}${(l:pad:: :)}${e}${t}%F{8}${date} ${hora}%f"
  PROMPT+=$'\n'"%(?.%F{green}.%F{red})%(!.#.▶)%f "
}

# The command you type, in bold; text found with Ctrl+R, on a yellow background
zle_highlight=(default:bold isearch:bg=yellow,fg=black,bold)

add-zsh-hook preexec _prompt_preexec
add-zsh-hook precmd  _prompt_precmd
