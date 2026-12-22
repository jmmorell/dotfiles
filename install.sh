#!/usr/bin/env bash
# Link dotfiles into $HOME with GNU Stow. Safe to re-run.
# Usage: ./install.sh [package ...]   (default: the packages for this OS)
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

# "linux" and "macos" hold the settings that differ between systems.
case "$(uname -s)" in
  Darwin) OS_PACKAGE=macos; DEFAULT_PACKAGES=(zsh vim ghostty rex karabiner git claude) ;;
  *)      OS_PACKAGE=linux; DEFAULT_PACKAGES=(bash zsh vim kitty ghostty git claude) ;;
esac

PACKAGES=("$@")
[ ${#PACKAGES[@]} -eq 0 ] && PACKAGES=("${DEFAULT_PACKAGES[@]}")

# ghostty gets its font size from the OS package, so always link them together.
case " ${PACKAGES[*]} " in
  *" $OS_PACKAGE "*) ;;
  *" ghostty "*) PACKAGES+=("$OS_PACKAGE") ;;
esac

# Third-party Claude Code skill, pinned: review the changes before bumping it.
SKILL_REPO=https://github.com/cloudflare/security-audit-skill
SKILL_COMMIT=8304034de403082b389a20eeef0e19ad4bc2078c

# Plugins come from enabledPlugins in settings.json, so they are listed only once.
install_claude_plugins() {
  local plugin
  command -v claude >/dev/null || { echo "warning: 'claude' not found, plugins skipped" >&2; return 0; }
  # Also writes extraKnownMarketplaces to settings.json, which already tracks it.
  claude plugin marketplace add anthropics/claude-plugins-official </dev/null >/dev/null ||
    echo "warning: could not add the official plugin marketplace" >&2
  # "|| true": with no plugin enabled, grep fails and pipefail would stop the script.
  { grep -oE '"[^"@]+@[^"]+": *true' "$DIR/claude/.claude/settings.json" || true; } | cut -d'"' -f2 |
    while read -r plugin; do
      if claude plugin install "$plugin" </dev/null >/dev/null; then
        echo "Claude plugin: $plugin"
      else
        echo "warning: could not install Claude plugin $plugin" >&2
      fi
    done
}

# Copied, not linked: the skill must not change while an audit is running.
install_claude_skill() {
  local dest="$HOME/.claude/skills/security-audit" tmp
  if [ "$(cat "$dest/.installed-commit" 2>/dev/null)" = "$SKILL_COMMIT" ]; then
    echo "Claude skill: security-audit (up to date)"
    return 0
  fi
  tmp="$(mktemp -d)"
  if git init -q "$tmp" &&
     git -C "$tmp" fetch -q --depth 1 "$SKILL_REPO" "$SKILL_COMMIT" &&
     git -C "$tmp" checkout -q FETCH_HEAD &&
     [ -f "$tmp/skills/security-audit/SKILL.md" ]; then
    mkdir -p "$HOME/.claude/skills"
    rm -rf "$dest"
    cp -RL "$tmp/skills/security-audit" "$dest"
    echo "$SKILL_COMMIT" > "$dest/.installed-commit"
    echo "Claude skill: security-audit (${SKILL_COMMIT:0:7})"
  else
    echo "warning: could not install the security-audit skill" >&2
  fi
  rm -rf "$tmp"
}

for cmd in git stow; do
  command -v "$cmd" >/dev/null || { echo "error: '$cmd' is required" >&2; exit 1; }
done

for pkg in "${PACKAGES[@]}"; do
  [ -d "$DIR/$pkg" ] || { echo "error: unknown package '$pkg'" >&2; exit 1; }
done

# Shared dirs must be real directories, never symlinks into this repo:
# otherwise every app (and Claude Code's credentials) would write here.
mkdir -p "$HOME/.config" "$HOME/.claude" "$HOME/.claude/skills"
case " ${PACKAGES[*]} " in
  *" rex "*) mkdir -p "$HOME/.config/rex" ;;
esac

stow_args=(-d "$DIR" -t "$HOME" -R "${PACKAGES[@]}")

# Dry run first: stow never overwrites, so report conflicts and stop.
if ! out=$(stow -n "${stow_args[@]}" 2>&1); then
  echo "$out" >&2
  echo "Conflicts found. Back up or remove the files above, then re-run." >&2
  exit 1
fi
stow "${stow_args[@]}"
echo "Linked: ${PACKAGES[*]}"

git -C "$DIR" config core.hooksPath githooks
echo "Enabled gitleaks pre-commit hook"

case " ${PACKAGES[*]} " in
  *" claude "*) install_claude_plugins; install_claude_skill ;;
esac

missing=()
command -v gh       >/dev/null || missing+=("gh")
command -v gitleaks >/dev/null || missing+=("gitleaks (pre-commit hook will refuse commits)")
command -v zsh      >/dev/null || missing+=("zsh")
command -v curl     >/dev/null || missing+=("curl (vim-plug auto-install)")
if [ "$OS_PACKAGE" = linux ]; then
  [ -d "$HOME/.oh-my-zsh" ]    || missing+=("Oh My Zsh")
  command -v kitty   >/dev/null || missing+=("kitty")
  command -v ghostty >/dev/null || missing+=("ghostty")
fi
if [ ${#missing[@]} -gt 0 ]; then
  echo "Optional dependencies not found:"
  printf '  - %s\n' "${missing[@]}"
fi
