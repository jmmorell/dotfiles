# --- Avís de carpetes bloquejades (només macOS) ---
# El macOS pregunta un sol cop si una app pot llegir Descàrregues, Documents…
# Si es respon que no, després bloqueja sense avisar. Això ho detecta en entrar-hi.
if [[ $OSTYPE == darwin* ]] && zmodload zsh/system 2>/dev/null; then
  _avis_permisos() {
    (( ZSH_SUBSHELL )) && return 0   # No dins de $(cd …)
    local fd app
    if sysopen -r -u fd . 2>/dev/null; then
      exec {fd}<&-
    # "not permitted" = bloqueig del macOS; "permission denied" = permisos normals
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
