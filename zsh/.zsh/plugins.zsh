# --- Plugins (loaded only if installed) ---
# macOS: brew install zsh-autosuggestions zsh-syntax-highlighting
# Ubuntu: sudo apt install zsh-autosuggestions zsh-syntax-highlighting
# Load this file last, after the prompt and the aliases.

_zsh_load_plugin() {
  local dir
  for dir in /opt/homebrew/share /usr/local/share /usr/share /usr/share/zsh/plugins; do
    if [[ -f $dir/$1/$1.zsh ]]; then
      source "$dir/$1/$1.zsh"
      return 0
    fi
  done
  return 1
}

# Grey suggestions: from history first and, if none, from completion.
# → to accept them
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#bbbbbb'
_zsh_load_plugin zsh-autosuggestions

# Colours the command as you type it (must be the last plugin)
if _zsh_load_plugin zsh-syntax-highlighting; then
  # The default yellow is hard to read on a light theme
  ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=blue'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=magenta'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=magenta'
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=magenta'
  # Keep the command line's bold on the highlighted text too
  () {
    local style
    for style in ${(k)ZSH_HIGHLIGHT_STYLES}; do
      [[ ${ZSH_HIGHLIGHT_STYLES[$style]} == none || ${ZSH_HIGHLIGHT_STYLES[$style]} == *bold* ]] ||
        ZSH_HIGHLIGHT_STYLES[$style]+=',bold'
    done
  }
fi

unfunction _zsh_load_plugin
