#!/usr/bin/env bash
# Install the login message (motd) shown over SSH. Safe to re-run.
# Usage: ./motd.sh
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/motd/20-sysinfo"
DEST=/etc/update-motd.d
HELP="$DEST/10-help-text"

if [ ! -d "$DEST" ]; then
  echo "error: $DEST is required (Ubuntu)" >&2
  exit 1
fi

# It runs as root at every login: never install a script that does not parse.
sh -n "$SRC"

if [ -x "$DEST/20-sysinfo" ] && cmp -s "$SRC" "$DEST/20-sysinfo"; then
  echo "Login message: 20-sysinfo (up to date)"
else
  # Copied, not linked: root must not run a file that the user can edit.
  sudo install -o root -g root -m 755 "$SRC" "$DEST/20-sysinfo"
  echo "Login message: 20-sysinfo installed"
fi

# Ubuntu's help links. A system update may enable them again.
if [ -x "$HELP" ]; then
  sudo chmod -x "$HELP"
  echo "Login message: help links disabled"
fi
