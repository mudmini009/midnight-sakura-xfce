#!/usr/bin/env bash
# Build ~/.local/share/icons/Papirus-Sakura-Dark inheriting system Papirus-Dark
# with Catppuccin Mocha Pink (or Papirus pink) folders and custom Sakura SVG badges.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ICON_DIR="$HOME/.local/share/icons/Papirus-Sakura-Dark"

rm -rf "$ICON_DIR"
mkdir -p "$ICON_DIR/scalable/apps"
cp -f "$REPO_ROOT/assets/icons/"*.svg "$ICON_DIR/scalable/apps/"

cat > "$ICON_DIR/index.theme" << 'EOF'
[Icon Theme]
Name=Papirus-Sakura-Dark
Comment=Papirus Dark with Sakura Pink Folders
Inherits=Papirus-Dark,Papirus,hicolor

Directories=scalable/apps,16x16/places,22x22/places,24x24/places,32x32/places,48x48/places,64x64/places,96x96/places,128x128/places

[scalable/apps]
Context=Applications
Size=48
MinSize=16
MaxSize=256
Type=Scalable

[16x16/places]
Context=Places
Size=16
Type=Fixed

[22x22/places]
Context=Places
Size=22
Type=Fixed

[24x24/places]
Context=Places
Size=24
Type=Fixed

[32x32/places]
Context=Places
Size=32
Type=Fixed

[48x48/places]
Context=Places
Size=48
Type=Fixed

[64x64/places]
Context=Places
Size=64
Type=Fixed

[96x96/places]
Context=Places
Size=96
Type=Fixed

[128x128/places]
Context=Places
Size=128
Type=Fixed
EOF

for sz in 16x16 22x22 24x24 32x32 48x48 64x64 96x96 128x128; do
  src="/usr/share/icons/Papirus/$sz/places"
  dst="$ICON_DIR/$sz/places"
  [ -d "$src" ] || continue
  mkdir -p "$dst"

  # Prefer Catppuccin Mocha Pink folders if present in Papirus, else standard Papirus pink
  prefix="folder-cat-mocha-pink"
  if [ ! -e "$src/${prefix}.svg" ]; then
    prefix="folder-pink"
  fi
  [ -e "$src/${prefix}.svg" ] || continue

  ln -sf "$src/${prefix}.svg" "$dst/folder.svg"
  ln -sf "$src/${prefix}.svg" "$dst/inode-directory.svg"
  for f in "$src/${prefix}-"*.svg; do
    [ -e "$f" ] || continue
    base=$(basename "$f")
    target_name="${base/${prefix}-/folder-}"
    ln -sf "$f" "$dst/$target_name"
    case "$target_name" in
      folder-desktop.svg)     ln -sf "$f" "$dst/user-desktop.svg" ;;
      folder-home.svg)        ln -sf "$f" "$dst/user-home.svg" ;;
      folder-documents.svg)   ln -sf "$f" "$dst/user-documents.svg" ;;
      folder-downloads.svg)   ln -sf "$f" "$dst/user-downloads.svg" ;;
      folder-music.svg)       ln -sf "$f" "$dst/user-music.svg" ;;
      folder-pictures.svg)    ln -sf "$f" "$dst/user-pictures.svg" ;;
      folder-videos.svg)      ln -sf "$f" "$dst/user-videos.svg" ;;
      folder-templates.svg)   ln -sf "$f" "$dst/user-templates.svg" ;;
      folder-publicshare.svg) ln -sf "$f" "$dst/user-share.svg" ;;
    esac
  done
done

gtk-update-icon-cache -f "$ICON_DIR" 2>/dev/null || true
