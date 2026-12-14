# --- Connectors (només es carreguen si estan instal·lats) ---
# macOS: brew install zsh-autosuggestions zsh-syntax-highlighting
# Ubuntu: sudo apt install zsh-autosuggestions zsh-syntax-highlighting
# Carrega aquest fitxer l'últim, després del prompt i dels alias.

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

# Suggeriments en gris: primer de l'historial i, si no n'hi ha, de l'autocompletat.
# → per acceptar-los
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#bbbbbb'
_zsh_load_plugin zsh-autosuggestions

# Colors de l'ordre mentre l'escrius (ha de ser l'últim connector)
if _zsh_load_plugin zsh-syntax-highlighting; then
  # El groc per defecte es llegeix malament amb un tema clar
  ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=blue'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=magenta'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=magenta'
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=magenta'
  # Manté la negreta de la línia d'ordres també al text pintat
  () {
    local style
    for style in ${(k)ZSH_HIGHLIGHT_STYLES}; do
      [[ ${ZSH_HIGHLIGHT_STYLES[$style]} == none || ${ZSH_HIGHLIGHT_STYLES[$style]} == *bold* ]] ||
        ZSH_HIGHLIGHT_STYLES[$style]+=',bold'
    done
  }
fi

unfunction _zsh_load_plugin
