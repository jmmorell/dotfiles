# Shared by Xubuntu (with Oh My Zsh) and macOS (without).
# Anything for one machine only goes in ~/.zshrc.local (outside git).

# --- PATH ---
typeset -U path fpath   # No duplicate entries
[ -d /opt/homebrew/share/google-cloud-sdk/bin ] && path=(/opt/homebrew/share/google-cloud-sdk/bin $path)
path=("$HOME/.local/bin" $path)
export PATH

# --- Editor ---
export EDITOR=vim
bindkey -e   # With EDITOR=vim, zsh would switch to vi mode (Ctrl+R, Ctrl+A… would change)
setopt IGNORE_EOF   # Ctrl+D on an empty line doesn't close the shell: type "exit"
# Without this, Ctrl+D on an empty line would list every command
_ctrl_d() {
  if [[ -z $BUFFER ]]; then
    zle -M "Ctrl+D no tanca el shell: escriu exit"
  else
    zle delete-char-or-list
  fi
}
zle -N _ctrl_d
bindkey '^D' _ctrl_d

# --- Base: Oh My Zsh if present; otherwise, just zsh's completion ---
if [ -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]; then
  export ZSH="$HOME/.oh-my-zsh"
  ZSH_THEME=""      # The prompt comes from ~/.zsh/prompt.zsh
  setopt CORRECT    # Suggest corrections for mistyped commands
  source "$ZSH/oh-my-zsh.sh"
else
  [ -d /opt/homebrew/share/zsh/site-functions ] && fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
  autoload -Uz compinit && compinit
fi

# --- Own configuration (~/.zsh) ---
# After Oh My Zsh, which changes history and aliases. "plugins" must be last.
for _f in history aliases prompt completion permisos fzf tty terminal plugins; do
  [ -f "$HOME/.zsh/$_f.zsh" ] && source "$HOME/.zsh/$_f.zsh"
done
unset _f

# --- This machine's settings and secrets (outside git) ---
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
true
