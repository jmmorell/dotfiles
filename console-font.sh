#!/usr/bin/env bash
# Set the font of the Linux text consoles (tty1-tty6). Safe to re-run.
# Usage: ./console-font.sh [size]   (Terminus, width x height; default: 12x24)
set -euo pipefail

FACE=Terminus
SIZE="${1:-12x24}"
CONF=/etc/default/console-setup

case "$SIZE" in
  8x14|8x16|10x18|10x20|11x22|12x24|14x28|16x32) ;;
  *) echo "error: size must be 8x14, 8x16, 10x18, 10x20, 11x22, 12x24, 14x28 or 16x32" >&2; exit 1 ;;
esac

if [ ! -f "$CONF" ] || ! command -v setupcon >/dev/null; then
  echo "error: console-setup is required (Debian/Ubuntu)" >&2
  exit 1
fi

if grep -qx "FONTFACE=\"$FACE\"" "$CONF" && grep -qx "FONTSIZE=\"$SIZE\"" "$CONF"; then
  echo "Console font: $FACE $SIZE (up to date)"
  exit 0
fi

# Build the new file first, so a failure never leaves a half-written config.
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
{ grep -vE '^(FONTFACE|FONTSIZE)=' "$CONF" || true
  printf 'FONTFACE="%s"\nFONTSIZE="%s"\n' "$FACE" "$SIZE"; } > "$tmp"

[ -e "$CONF.bak" ] || sudo cp -p "$CONF" "$CONF.bak"
sudo install -m 644 "$tmp" "$CONF"
# --save also refreshes the cached font that is loaded at boot.
sudo setupcon --save
echo "Console font: $FACE $SIZE (previous config: $CONF.bak)"
