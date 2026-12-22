#!/usr/bin/env bash
# Install the One Dark GRUB theme from grub/onedark. Safe to re-run.
# Usage: ./grub-theme.sh   (needs sudo; fonts are built from JetBrains Mono)
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$DIR/grub/onedark"
DEST=/boot/grub/themes/onedark
CONF=/etc/default/grub
FONTS=/usr/share/fonts/truetype/jetbrains-mono
# Latin, punctuation, arrows and box drawing: enough for menu entries and the
# GRUB console, and keeps the fonts small (/boot is often a small partition).
RANGE=0x20-0x7E,0xA0-0x24F,0x2000-0x206F,0x2190-0x21FF,0x2500-0x257F

for cmd in grub-mkfont update-grub; do
  command -v "$cmd" >/dev/null || { echo "error: '$cmd' is required" >&2; exit 1; }
done
[ -f "$CONF" ] || { echo "error: $CONF not found" >&2; exit 1; }
for f in Regular Bold; do
  [ -f "$FONTS/JetBrainsMono-$f.ttf" ] || { echo "error: JetBrains Mono not found in $FONTS" >&2; exit 1; }
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# The font names theme.txt uses ("JetBrains Mono Regular 24"...) come from
# the font's family, style and size.
cp "$SRC"/* "$tmp/"
mkfont() { grub-mkfont -s "$2" -r "$RANGE" -o "$tmp/$1-$2.pf2" "$FONTS/JetBrainsMono-$1.ttf" 2>/dev/null; }
mkfont Regular 20
mkfont Regular 24
mkfont Bold 24
mkfont Bold 32

# Theme files are read at boot, so replacing them needs no update-grub.
sudo rm -rf "$DEST"
sudo mkdir -p "$DEST"
sudo cp "$tmp"/* "$DEST/"
echo "GRUB theme: copied to $DEST"

line="GRUB_THEME=\"$DEST/theme.txt\""
if grep -qx "$line" "$CONF"; then
  echo "GRUB config: up to date"
  exit 0
fi

# Build the new file first, so a failure never leaves a half-written config.
{ grep -v '^GRUB_THEME=' "$CONF" || true
  echo "$line"; } > "$tmp/grub"

[ -e "$CONF.bak" ] || sudo cp -p "$CONF" "$CONF.bak"
sudo install -m 644 "$tmp/grub" "$CONF"
sudo update-grub
echo "GRUB config: theme enabled (previous config: $CONF.bak)"
