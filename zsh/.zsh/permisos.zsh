# --- Warning for blocked folders (macOS only) ---
# macOS asks only once whether an app may read Downloads, Documents…
# If the answer is no, it then blocks silently. This detects it on entering.
if [[ $OSTYPE == darwin* ]] && zmodload zsh/system 2>/dev/null; then
  _avis_permisos() {
    (( ZSH_SUBSHELL )) && return 0   # Not inside $(cd …)
    local fd app
    if sysopen -r -u fd . 2>/dev/null; then
      exec {fd}<&-
    # "not permitted" = macOS block; "permission denied" = normal permissions
    elif [[ $(LC_ALL=C; sysopen -r -u fd . 2>&1) == *"not permitted"* ]]; then
      case $TERM_PROGRAM in
        ghostty) app=Ghostty ;;
        vscode)  app="Visual Studio Code" ;;
        *)       app="aquest terminal" ;;
      esac
      print -P -u2 "%F{yellow}⚠ El macOS no deixa que $app llegeixi aquesta carpeta%f"
      print -u2 "  Configuració del Sistema → Privacitat i seguretat → Fitxers i carpetes"
    fi
    return 0
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook chpwd _avis_permisos
fi
