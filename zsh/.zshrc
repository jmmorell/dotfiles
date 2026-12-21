# Comú per a Xubuntu (amb Oh My Zsh) i macOS (sense).
# El que sigui només d'una màquina va a ~/.zshrc.local (fora de git).

# --- PATH ---
typeset -U path fpath   # Sense entrades repetides
[ -d /opt/homebrew/share/google-cloud-sdk/bin ] && path=(/opt/homebrew/share/google-cloud-sdk/bin $path)
path=("$HOME/.local/bin" $path)
export PATH

# --- Editor ---
export EDITOR=vim
bindkey -e   # Amb EDITOR=vim, zsh passaria a mode vi (Ctrl+R, Ctrl+A… canviarien)
setopt IGNORE_EOF   # Ctrl+D amb la línia buida no tanca el shell: cal escriure "exit"
# Sense això, Ctrl+D amb la línia buida llistaria totes les ordres
_ctrl_d() {
  if [[ -z $BUFFER ]]; then
    zle -M "Ctrl+D no tanca el shell: escriu exit"
  else
    zle delete-char-or-list
  fi
}
zle -N _ctrl_d
bindkey '^D' _ctrl_d

# --- Base: Oh My Zsh si hi és; si no, només l'autocompletat de zsh ---
if [ -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]; then
  export ZSH="$HOME/.oh-my-zsh"
  ZSH_THEME=""      # El prompt és el de ~/.zsh/prompt.zsh
  setopt CORRECT    # Proposa correccions d'ordres mal escrites
  source "$ZSH/oh-my-zsh.sh"
else
  [ -d /opt/homebrew/share/zsh/site-functions ] && fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
  autoload -Uz compinit && compinit
fi

# --- Configuració pròpia (~/.zsh) ---
# Després d'Oh My Zsh, que canvia l'historial i els àlies. "plugins" ha de ser l'últim.
for _f in history aliases prompt completion permisos fzf tty plugins; do
  [ -f "$HOME/.zsh/$_f.zsh" ] && source "$HOME/.zsh/$_f.zsh"
done
unset _f

# --- Ajustos d'aquesta màquina i secrets (fora de git) ---
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
true
