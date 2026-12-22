#!/usr/bin/env bash
# Install the One Dark GRUB theme from grub/onedark. Safe to re-run; re-run it
# after a GRUB upgrade too, so the header shows the new version.
# Usage: ./grub-theme.sh [WxH]   (needs sudo; default: 1024x768)
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$DIR/grub/onedark"
DEST=/boot/grub/themes/onedark
CONF=/etc/default/grub
# Terminus Bold console fonts (package console-setup-linux), the same family as
# the ttys. "Uni2" covers Latin, arrows and box drawing.
FONTS=/usr/share/consolefonts

# The theme is sized for 1024x768: the GTX 1050 Ti firmware offers nothing
# larger (`videoinfo` in the GRUB console), and with plain `auto` it is not
# guaranteed to pick it. `auto` stays as a fallback for other machines.
MODE="${1:-1024x768}"
case "$MODE" in
  [0-9]*x[0-9]*) GFXMODE="$MODE,auto" ;;
  *) echo "error: mode must look like 1024x768" >&2; exit 1 ;;
esac

for cmd in grub-install grub-mkfont update-grub python3; do
  command -v "$cmd" >/dev/null || { echo "error: '$cmd' is required" >&2; exit 1; }
done
[ -f "$CONF" ] || { echo "error: $CONF not found" >&2; exit 1; }
for f in 16 20x10 22x11; do
  [ -f "$FONTS/Uni2-TerminusBold$f.psf.gz" ] ||
    { echo "error: Terminus console fonts not found in $FONTS (install console-setup-linux)" >&2; exit 1; }
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# grub-mkfont cannot read console fonts, so go through BDF. The names theme.txt
# uses ("Terminus Bold 20"...) come from the family, weight and height.
mkdir "$tmp/theme" "$tmp/bdf"
cp "$SRC"/* "$tmp/theme/"
# Upstream version, as GRUB's own header shows it: "2.14-2ubuntu2.1" -> "2.14"
version="$(grub-install --version | sed -E 's/.* ([0-9][^ -]*).*/\1/')"
sed -i "s/@GRUB_VERSION@/$version/" "$tmp/theme/theme.txt"
mkfont() {  # mkfont <console font size> <height>
  python3 -I "$DIR/grub/psf2bdf.py" "$FONTS/Uni2-TerminusBold$1.psf.gz" "$tmp/bdf/$2.bdf" Terminus Bold
  grub-mkfont -s "$2" -o "$tmp/theme/TerminusBold-$2.pf2" "$tmp/bdf/$2.bdf"
}
mkfont 16 16
mkfont 20x10 20
mkfont 22x11 22

# Theme files are read at boot, but grub.cfg lists the theme's fonts by file
# name (update-grub writes a loadfont line per .pf2), so a new set of fonts
# needs update-grub like a config change does.
fonts_list() { (cd "$1" 2>/dev/null && ls -- *.pf2 2>/dev/null) || true; }
old_fonts="$(fonts_list "$DEST")"
sudo rm -rf "$DEST"
sudo mkdir -p "$DEST"
sudo cp "$tmp/theme"/* "$DEST/"
echo "GRUB theme: copied to $DEST"

theme_line="GRUB_THEME=\"$DEST/theme.txt\""
mode_line="GRUB_GFXMODE=$GFXMODE"
if grep -qx "$theme_line" "$CONF" && grep -qx "$mode_line" "$CONF"; then
  if [ "$old_fonts" = "$(fonts_list "$DEST")" ]; then
    echo "GRUB config: up to date ($mode_line)"
  else
    sudo update-grub
    echo "GRUB config: up to date ($mode_line), fonts reloaded"
  fi
  exit 0
fi

# Build the new file first, so a failure never leaves a half-written config.
{ grep -vE '^(GRUB_THEME|GRUB_GFXMODE)=' "$CONF" || true
  echo "$mode_line"
  echo "$theme_line"; } > "$tmp/grub"

[ -e "$CONF.bak" ] || sudo cp -p "$CONF" "$CONF.bak"
sudo install -m 644 "$tmp/grub" "$CONF"
sudo update-grub
echo "GRUB config: $mode_line, theme enabled (previous config: $CONF.bak)"
