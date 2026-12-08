#!/usr/bin/env bash
# ==============================================================================
#  Midnight Sakura XFCE — Automated Installer for Xubuntu / XFCE (22.04 / 24.04)
#  Installs Kitty (if missing/older), Flameshot, Picom v12.5, sakura-alttab,
#  Dark Sakura themes, modern CLI tools, and instant UI daemons.
# ==============================================================================
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARCH="$(uname -m)"
SKIP_APT=false
WITH_WINPAD=""
for arg in "$@"; do
  case "$arg" in
    --skip-apt) SKIP_APT=true ;;
    --with-winpad) WITH_WINPAD="yes" ;;
    --without-winpad) WITH_WINPAD="no" ;;
    -h|--help)
      echo "Usage: ./install.sh [--skip-apt] [--with-winpad | --without-winpad]"
      exit 0
      ;;
  esac
done

if [ "$ARCH" != "x86_64" ]; then
  echo "Warning: Prebuilt binary downloads target x86_64 (detected $ARCH). Some downloads may need manual builds."
fi

echo "============================================================"
echo "  Midnight Sakura XFCE Installer"
echo "============================================================"

# 1. Backup existing user configs
TS="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="$HOME/.local/state/midnight-sakura-backup-$TS"
mkdir -p "$BACKUP_DIR"
for item in \
  "$HOME/.config/kitty" \
  "$HOME/.config/picom" \
  "$HOME/.config/gtk-3.0" \
  "$HOME/.config/flameshot" \
  "$HOME/.config/fastfetch" \
  "$HOME/.config/btop" \
  "$HOME/.config/cava" \
  "$HOME/.config/starship.toml" \
  "$HOME/.bashrc"; do
  if [ -e "$item" ]; then
    cp -a "$item" "$BACKUP_DIR/" 2>/dev/null || true
  fi
done
echo "[1/8] Backed up existing configs to: $BACKUP_DIR"

# 2. System apt packages + Flameshot + Picom/AltTab build dependencies
if [ "$SKIP_APT" = false ]; then
  echo "[2/8] Installing system packages, Flameshot, and build dependencies via apt..."
  sudo apt-get update
  if ! apt-cache show xfce4-docklike-plugin >/dev/null 2>&1; then
    echo "Adding ppa:xubuntu-dev/extras for xfce4-docklike-plugin (bottom dock)..."
    sudo apt-get install -y software-properties-common || true
    sudo add-apt-repository -y ppa:xubuntu-dev/extras || true
    sudo apt-get update || true
  fi

  PKGS=(
    curl git unzip xz-utils ca-certificates
    gcc g++ make cmake meson ninja-build pkg-config
    papirus-icon-theme fonts-noto-color-emoji cava flameshot imagemagick xclip wmctrl xfce4-power-manager xfce4-notifyd xcape
    python3-gi python3-gi-cairo python3-cairo python3-pil
    libgtk-3-dev libcairo2-dev libx11-dev libxext-dev
    libwnck-3-dev libxcomposite-dev
    libconfig-dev libev-dev uthash-dev libdbus-1-dev
    libegl-dev libgl-dev libepoxy-dev libpcre2-dev libpixman-1-dev
    libx11-xcb-dev libxcb1-dev libxcb-composite0-dev libxcb-damage0-dev
    libxcb-glx0-dev libxcb-image0-dev libxcb-present-dev libxcb-randr0-dev
    libxcb-render0-dev libxcb-render-util0-dev libxcb-shape0-dev
    libxcb-sync-dev libxcb-xfixes0-dev libxcb-util-dev
  )
  if apt-cache show xfce4-docklike-plugin >/dev/null 2>&1; then
    PKGS+=(xfce4-docklike-plugin)
  fi
  sudo apt-get install -y "${PKGS[@]}"
else
  echo "[2/8] Skipping apt install (--skip-apt)."
fi

mkdir -p "$HOME/.local/bin" "$HOME/.local/opt" "$HOME/.local/share/fonts" \
         "$HOME/.local/share/themes" "$HOME/.local/share/icons" \
         "$HOME/.local/share/applications" "$HOME/.local/share/sakura/assets" \
         "$HOME/.local/state/sakura" "$HOME/.cache/sakura/thumbs" \
         "$HOME/.config/autostart" "$HOME/Pictures/wallpapers"

DL_TMP="$(mktemp -d)"
trap 'rm -rf "$DL_TMP"' EXIT

# 3. Install Fonts (JetBrainsMono Nerd Font + Poppins + Google Noto Color Emoji)
echo "[3/8] Installing JetBrainsMono Nerd Font, Poppins & Noto Color Emoji..."
if ! fc-list : family | grep -qi "JetBrainsMono Nerd Font"; then
  curl -fL --retry 3 -o "$DL_TMP/JetBrainsMono.tar.xz" \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz"
  mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNF"
  tar -xf "$DL_TMP/JetBrainsMono.tar.xz" -C "$HOME/.local/share/fonts/JetBrainsMonoNF"
fi
for weight in Regular Medium SemiBold Bold; do
  if [ ! -f "$HOME/.local/share/fonts/Poppins-${weight}.ttf" ]; then
    curl -fL --retry 3 -o "$HOME/.local/share/fonts/Poppins-${weight}.ttf" \
      "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-${weight}.ttf" || true
  fi
done
if ! fc-list : family | grep -qi "Noto Color Emoji"; then
  curl -fL --retry 3 -o "$HOME/.local/share/fonts/NotoColorEmoji.ttf" \
    "https://github.com/googlefonts/noto-emoji/raw/main/fonts/NotoColorEmoji.ttf" || true
fi
mkdir -p "$HOME/.config/fontconfig/conf.d"
cp -f "$REPO_ROOT/config/fontconfig/conf.d/10-midnight-sakura-emoji.conf" "$HOME/.config/fontconfig/conf.d/10-midnight-sakura-emoji.conf"
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true

# 4. Install Kitty automatically if missing or older than 0.37 (needed for clipboard + cursor_trail!)
echo "[4/8] Checking & installing modern Kitty + CLI stack..."
NEED_KITTY=true
if command -v kitty >/dev/null 2>&1; then
  KVER="$(kitty --version 2>/dev/null | awk '{print $2}' || echo "0.0")"
  if python3 -c "import sys; v=tuple(int(x) for x in '$KVER'.split('.')[:2]); sys.exit(0 if v >= (0, 37) else 1)" 2>/dev/null; then
    NEED_KITTY=false
    echo "Found modern Kitty $KVER."
  fi
fi

if [ "$NEED_KITTY" = true ]; then
  echo "Kitty not found or older than 0.37 -> installing modern Kitty with clipboard & animations..."
  KITTY_TAG="$(curl -fsSL --max-time 8 https://api.github.com/repos/kovidgoyal/kitty/releases/latest | grep -m1 '"tag_name"' | cut -d'"' -f4 || true)"
  [ -n "$KITTY_TAG" ] || KITTY_TAG="v0.51.1"
  curl -fL --retry 3 -o "$DL_TMP/kitty.txz" \
    "https://github.com/kovidgoyal/kitty/releases/download/${KITTY_TAG}/kitty-${KITTY_TAG#v}-x86_64.txz" || \
  curl -fL --retry 3 -o "$DL_TMP/kitty.txz" \
    "https://github.com/kovidgoyal/kitty/releases/download/v0.51.1/kitty-0.51.1-x86_64.txz"
  rm -rf "$HOME/.local/opt/kitty"
  mkdir -p "$HOME/.local/opt/kitty"
  tar -xf "$DL_TMP/kitty.txz" -C "$HOME/.local/opt/kitty"
  ln -sf "$HOME/.local/opt/kitty/bin/kitty" "$HOME/.local/bin/kitty"
  ln -sf "$HOME/.local/opt/kitty/bin/kitten" "$HOME/.local/bin/kitten"
fi

# Fastfetch, Starship, Btop, Eza, Fzf, Bat
FF_URL="$(curl -fsSL --max-time 8 https://api.github.com/repos/fastfetch-cli/fastfetch/releases/latest | grep browser_download_url | grep 'linux-amd64\.tar\.gz"' | head -n1 | cut -d'"' -f4 || true)"
[ -n "$FF_URL" ] || FF_URL="https://github.com/fastfetch-cli/fastfetch/releases/download/2.72.0/fastfetch-linux-amd64.tar.gz"
curl -fL --retry 3 -o "$DL_TMP/fastfetch.tar.gz" "$FF_URL"
tar -xzf "$DL_TMP/fastfetch.tar.gz" -C "$DL_TMP"
cp -f "$DL_TMP"/fastfetch-*/usr/bin/fastfetch "$HOME/.local/bin/fastfetch"

curl -fL --retry 3 -o "$DL_TMP/starship.tar.gz" \
  "https://github.com/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-gnu.tar.gz"
tar -xzf "$DL_TMP/starship.tar.gz" -C "$HOME/.local/bin" starship

BTOP_URL="$(curl -fsSL --max-time 8 https://api.github.com/repos/aristocratos/btop/releases/latest | grep browser_download_url | grep 'x86_64-unknown-linux-musl\.tar\.gz"' | head -n1 | cut -d'"' -f4 || true)"
[ -n "$BTOP_URL" ] || BTOP_URL="https://github.com/aristocratos/btop/releases/download/v1.4.8/btop-x86_64-unknown-linux-musl.tar.gz"
curl -fL --retry 3 -o "$DL_TMP/btop.tar.gz" "$BTOP_URL"
tar -xzf "$DL_TMP/btop.tar.gz" -C "$DL_TMP"
cp -f "$DL_TMP"/btop/bin/btop "$HOME/.local/bin/btop"

EZA_URL="$(curl -fsSL --max-time 8 https://api.github.com/repos/eza-community/eza/releases/latest | grep browser_download_url | grep 'x86_64-unknown-linux-gnu\.tar\.gz"' | head -n1 | cut -d'"' -f4 || true)"
[ -n "$EZA_URL" ] || EZA_URL="https://github.com/eza-community/eza/releases/download/v0.23.5/eza_x86_64-unknown-linux-gnu.tar.gz"
curl -fL --retry 3 -o "$DL_TMP/eza.tar.gz" "$EZA_URL"
tar -xzf "$DL_TMP/eza.tar.gz" -C "$HOME/.local/bin"

FZF_URL="$(curl -fsSL --max-time 8 https://api.github.com/repos/junegunn/fzf/releases/latest | grep browser_download_url | grep 'linux_amd64\.tar\.gz"' | head -n1 | cut -d'"' -f4 || true)"
[ -n "$FZF_URL" ] || FZF_URL="https://github.com/junegunn/fzf/releases/download/v0.75.0/fzf-0.75.0-linux_amd64.tar.gz"
curl -fL --retry 3 -o "$DL_TMP/fzf.tar.gz" "$FZF_URL"
tar -xzf "$DL_TMP/fzf.tar.gz" -C "$HOME/.local/bin" fzf

BAT_URL="$(curl -fsSL --max-time 8 https://api.github.com/repos/sharkdp/bat/releases/latest | grep browser_download_url | grep 'x86_64-unknown-linux-musl\.tar\.gz"' | head -n1 | cut -d'"' -f4 || true)"
[ -n "$BAT_URL" ] && curl -fL --retry 3 -o "$DL_TMP/bat.tar.gz" "$BAT_URL" && tar -xzf "$DL_TMP/bat.tar.gz" -C "$DL_TMP" && cp -f "$DL_TMP"/bat-*/bat "$HOME/.local/bin/bat"

chmod +x "$HOME/.local/bin/"{kitty,kitten,fastfetch,starship,btop,eza,fzf}
[ -f "$HOME/.local/bin/bat" ] && chmod +x "$HOME/.local/bin/bat"

# 5. Build picom v12.5 + native C tools (sakura-petals, sakura-alttab, sakura-toggle)
echo "[5/8] Building picom v12.5 and native Midnight Sakura C daemons..."
NEED_PICOM=true
if [ -x "$HOME/.local/bin/picom" ] && "$HOME/.local/bin/picom" --version 2>/dev/null | grep -qE "v12\."; then
  NEED_PICOM=false
fi
if [ "$NEED_PICOM" = true ]; then
  curl -fL --retry 3 -o "$DL_TMP/picom-v12.5.tar.gz" "https://github.com/yshui/picom/archive/refs/tags/v12.5.tar.gz"
  tar -xzf "$DL_TMP/picom-v12.5.tar.gz" -C "$DL_TMP"
  (
    cd "$DL_TMP/picom-12.5"
    meson setup --buildtype=release --prefix="$HOME/.local" -Dwith_docs=false build
    ninja -C build -j"$(nproc)"
    cp -f build/src/picom "$HOME/.local/bin/picom"
    chmod +x "$HOME/.local/bin/picom"
  )
fi

gcc -O3 -Wall -Wextra -Werror=implicit-function-declaration -Wno-deprecated-declarations "$REPO_ROOT/bin/sakura-petals.c" \
  -o "$HOME/.local/bin/sakura-petals" $(pkg-config --cflags --libs gtk+-3.0 gdk-x11-3.0 cairo x11 xext) -lm
gcc -O3 -Wall -Wextra -Werror=implicit-function-declaration -Wno-deprecated-declarations "$REPO_ROOT/bin/sakura-alttab.c" \
  -o "$HOME/.local/bin/sakura-alttab" $(pkg-config --cflags --libs gtk+-3.0 gdk-x11-3.0 libwnck-3.0 xcomposite x11 cairo) -lm
gcc -O3 -Wall -Wextra -Werror=implicit-function-declaration "$REPO_ROOT/bin/sakura-toggle.c" -o "$HOME/.local/bin/sakura-toggle"
strip --strip-unneeded "$HOME/.local/bin/"{sakura-petals,sakura-alttab,sakura-toggle} 2>/dev/null || true

# 6. Install scripts, symlinks, themes, icons, cursors & assets
echo "[6/8] Installing Midnight Sakura themes, icons, cursors & instant UI daemons..."
cp -f "$REPO_ROOT/bin/"{sakura-ui-daemon,sakura-fx-ctl,sakura-showcase} "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/"{sakura-ui-daemon,sakura-fx-ctl,sakura-showcase}
ln -sf sakura-toggle "$HOME/.local/bin/sakura-launcher"
ln -sf sakura-toggle "$HOME/.local/bin/sakura-control"

cp -f "$REPO_ROOT/assets/wallpapers/"* "$HOME/Pictures/wallpapers/"
cp -f "$REPO_ROOT/assets/mascot/"* "$HOME/.local/share/sakura/assets/"
cp -rf "$REPO_ROOT/themes/Midnight-Sakura" "$HOME/.local/share/themes/"

if [ ! -d "$HOME/.local/share/themes/Catppuccin-Mocha-Pink" ]; then
  curl -fL --retry 3 -o "$DL_TMP/catppuccin-mocha-pink.zip" \
    "https://github.com/catppuccin/gtk/releases/download/v1.0.3/catppuccin-mocha-pink-standard%2Bdefault.zip"
  unzip -q -o "$DL_TMP/catppuccin-mocha-pink.zip" -d "$DL_TMP/cat"
  cp -rf "$DL_TMP/cat/catppuccin-mocha-pink-standard+default" "$HOME/.local/share/themes/Catppuccin-Mocha-Pink"
  sed -i 's/Name=catppuccin-mocha-pink-standard+default/Name=Catppuccin-Mocha-Pink/' "$HOME/.local/share/themes/Catppuccin-Mocha-Pink/index.theme"
fi

if [ ! -d "$HOME/.local/share/icons/Oreo-Spark-Pink" ] && [ ! -d "/usr/share/icons/Oreo-Spark-Pink" ]; then
  git clone --depth=1 https://github.com/varlesh/oreo-cursors.git "$DL_TMP/oreo-cursors"
  if [ -d "$DL_TMP/oreo-cursors/dist/oreo_spark_pink_cursors" ]; then
    cp -rf "$DL_TMP/oreo-cursors/dist/oreo_spark_pink_cursors" "$HOME/.local/share/icons/Oreo-Spark-Pink"
  fi
fi

if [ -d "$HOME/.local/share/icons/Oreo-Spark-Pink" ] || [ -d "/usr/share/icons/Oreo-Spark-Pink" ]; then
  mkdir -p "$HOME/.icons/default"
  cat > "$HOME/.icons/default/index.theme" << 'EOF'
[Icon Theme]
Inherits=Oreo-Spark-Pink
EOF
fi

bash "$REPO_ROOT/scripts/setup-papirus-pink.sh"

# Pre-cache wallpaper thumbnails for instant Control Center open
/usr/bin/python3 - << 'PY'
import os
from PIL import Image
cdir = os.path.expanduser("~/.cache/sakura/thumbs")
wdir = os.path.expanduser("~/Pictures/wallpapers")
os.makedirs(cdir, exist_ok=True)
for fn in os.listdir(wdir):
    if not fn.lower().endswith((".jpg", ".jpeg", ".png")): continue
    p = os.path.join(wdir, fn)
    im = Image.open(p).convert("RGBA")
    iw, ih = im.size
    tr, cr = 108 / 56, iw / ih
    if cr > tr:
        nw = int(ih * tr)
        im = im.crop(((iw - nw) // 2, 0, (iw + nw) // 2, ih))
    else:
        nh = int(iw / tr)
        im = im.crop((0, (ih - nh) // 2, iw, (ih + nh) // 2))
    im.resize((108, 56), Image.LANCZOS).save(os.path.join(cdir, fn + ".png"), "PNG")
PY

# 7. Deploy Configs, Kitty Default Terminal, Flameshot, Autostart & Bashrc
echo "[7/8] Deploying configs, Kitty defaults, Flameshot, and autostart..."
mkdir -p "$HOME/.config/picom" "$HOME/.config/kitty" "$HOME/.config/fastfetch" \
         "$HOME/.config/btop/themes" "$HOME/.config/cava" "$HOME/.config/gtk-3.0" \
         "$HOME/.config/gtk-4.0" "$HOME/.config/xfce4" "$HOME/.config/flameshot"

cp -f "$REPO_ROOT/config/picom/picom.conf" "$HOME/.config/picom/picom.conf"
cp -f "$REPO_ROOT/config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
cp -f "$REPO_ROOT/config/starship.toml" "$HOME/.config/starship.toml"
cp -f "$REPO_ROOT/config/btop/themes/sakura-night.theme" "$HOME/.config/btop/themes/sakura-night.theme"
sed "s|__HOME__|$HOME|g" "$REPO_ROOT/config/btop/btop.conf" > "$HOME/.config/btop/btop.conf"
sed "s|__HOME__|$HOME|g" "$REPO_ROOT/config/fastfetch/config.jsonc" > "$HOME/.config/fastfetch/config.jsonc"
sed "s|__HOME__|$HOME|g" "$REPO_ROOT/config/flameshot/flameshot.ini" > "$HOME/.config/flameshot/flameshot.ini"
cp -f "$REPO_ROOT/config/cava/config" "$HOME/.config/cava/config"
cp -f "$REPO_ROOT/config/gtk-3.0/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
cp -f "$REPO_ROOT/config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"

ln -sf "$HOME/.local/share/themes/Catppuccin-Mocha-Pink/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
ln -sf "$HOME/.local/share/themes/Catppuccin-Mocha-Pink/gtk-4.0/gtk-dark.css" "$HOME/.config/gtk-4.0/gtk-dark.css"
ln -sfn "$HOME/.local/share/themes/Catppuccin-Mocha-Pink/gtk-4.0/assets" "$HOME/.config/gtk-4.0/assets"

if [ -f "$HOME/.config/xfce4/helpers.rc" ]; then
  sed -i '/^TerminalEmulator=/d' "$HOME/.config/xfce4/helpers.rc"
fi
echo "TerminalEmulator=kitty" >> "$HOME/.config/xfce4/helpers.rc"
echo "kitty.desktop" > "$HOME/.config/xdg-terminals.list"
if [ "$SKIP_APT" = false ] && [ -x "$HOME/.local/bin/kitty" ]; then
  sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator "$HOME/.local/bin/kitty" 90 2>/dev/null || true
  sudo update-alternatives --set x-terminal-emulator "$HOME/.local/bin/kitty" 2>/dev/null || true
fi

mkdir -p "$HOME/.local/share/xfce4/helpers"
cat > "$HOME/.local/share/xfce4/helpers/kitty.desktop" << EOF
[Desktop Entry]
NoDisplay=true
Version=1.0
Encoding=UTF-8
Type=X-XFCE-Helper
X-XFCE-Category=TerminalEmulator
X-XFCE-CommandsWithParameter=$HOME/.local/bin/kitty "%s"
Icon=$HOME/.local/opt/kitty/share/icons/hicolor/256x256/apps/kitty.png
Name=kitty
X-XFCE-Commands=$HOME/.local/bin/kitty
EOF

KITTY_ICON="$HOME/.local/opt/kitty/share/icons/hicolor/256x256/apps/kitty.png"
[ -f "$KITTY_ICON" ] || KITTY_ICON="utilities-terminal"

cat > "$HOME/.local/share/applications/kitty.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=kitty
GenericName=Terminal emulator
Comment=Fast, GPU-based terminal with clipboard & animations
TryExec=$HOME/.local/bin/kitty
Exec=$HOME/.local/bin/kitty
Icon=$KITTY_ICON
Categories=System;TerminalEmulator;
EOF

cat > "$HOME/.local/share/applications/btop.desktop" << EOF
[Desktop Entry]
Type=Application
Name=btop++ Monitor
Comment=Midnight Sakura System Resource Monitor
Exec=$HOME/.local/bin/kitty --title "btop++" $HOME/.local/bin/btop
Icon=utilities-system-monitor
Terminal=false
Categories=System;Monitor;
EOF

cat > "$HOME/.local/share/applications/sakura-launcher.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Midnight Sakura Hub
Comment=Super to toggle Hub · Search apps, modes, sliders & controls
Exec=$HOME/.local/bin/sakura-launcher
Icon=sakura-menu
Terminal=false
Categories=Utility;
EOF

rm -f "$HOME/.local/share/applications/sakura-fx-toggle.desktop" "$HOME/.config/xfce4/panel/launcher-13/sakura-fx-toggle.desktop"

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

rm -f "$HOME/.config/autostart/sakura-hud.desktop"
cat > "$HOME/.config/autostart/picom.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Picom Compositor
Comment=Animated GLX compositor with frosted blur and rounded corners
Exec=$HOME/.local/bin/picom --config $HOME/.config/picom/picom.conf
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
Hidden=false
EOF

cat > "$HOME/.config/autostart/sakura-ui.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Midnight Sakura UI Daemon
Comment=Instant Launcher, Control Center, and Desktop Anime HUD
Exec=$HOME/.local/bin/sakura-ui-daemon
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
Terminal=false
EOF

cat > "$HOME/.config/autostart/sakura-alttab.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Midnight Sakura Alt+Tab Switcher
Comment=Live window thumbnail switcher for Alt+Tab
Exec=$HOME/.local/bin/sakura-alttab
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
Terminal=false
EOF

cat > "$HOME/.config/autostart/sakura-petals.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Sakura Petals
Comment=Animated falling cherry blossoms desktop overlay
Exec=$HOME/.local/bin/sakura-petals
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
Terminal=false
EOF

touch "$HOME/.bashrc"
sed -i '/# >>> midnight-sakura >>>/,/# <<< midnight-sakura <<</d' "$HOME/.bashrc"
cat >> "$HOME/.bashrc" << 'EOF'
# >>> midnight-sakura >>>
export PATH="$HOME/.local/bin:$PATH"
if [[ $- == *i* ]] && [ -t 1 ] && [ -z "${AGY_SESSION:-}" ]; then
    command -v fastfetch >/dev/null 2>&1 && fastfetch
fi
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -alh --icons --group-directories-first'
    alias la='eza -a --icons --group-directories-first'
    alias lt='eza --tree --level=2 --icons'
fi
command -v bat >/dev/null 2>&1 && alias cat='bat --paging=never --style=plain'
alias sakura='sakura-fx-ctl'
alias fx='sakura-fx-ctl'
alias showcase='sakura-showcase'
if command -v fzf >/dev/null 2>&1; then
    eval "$(fzf --bash)" 2>/dev/null || true
    export FZF_DEFAULT_OPTS="--color=bg+:#2e1a32,bg:#140b16,spinner:#ff85b8,hl:#ff5c97,fg:#f8dfe9,header:#c49bff,info:#f5a9d0,pointer:#ff85b8,marker:#ff85b8,fg+:#ffffff,prompt:#ff85b8,hl+:#ffb3d9 --border=rounded"
fi
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
# <<< midnight-sakura <<<
EOF

# 8. Apply XFCE settings & start Midnight Sakura FX
echo "[8/8] Applying XFCE layout and launching Midnight Sakura..."
bash "$REPO_ROOT/scripts/apply-xfce.sh" "$HOME/Pictures/wallpapers/sakura-moonlight-girl.jpg"
if [ -n "${DISPLAY:-}" ]; then
  pkill -x picom 2>/dev/null || true
  pkill -x sakura-alttab 2>/dev/null || true
  pkill -x sakura-petals 2>/dev/null || true
  pkill -x sakura-ui-daemo 2>/dev/null || true
  if command -v xcape >/dev/null 2>&1 && ! pgrep -x xcape >/dev/null 2>&1; then
    xcape -e 'Super_L=Control_L|Escape' >/dev/null 2>&1 &
  fi
  "$HOME/.local/bin/sakura-fx-ctl" full || true
fi

# Optional Laptop Companion: WinPad-X11 Windows Precision Touchpad Gestures
HAS_TOUCHPAD=false
if grep -qiE "touchpad|synaptics|elan|alps" /proc/bus/input/devices 2>/dev/null || \
   udevadm info --export-db 2>/dev/null | grep -q "ID_INPUT_TOUCHPAD=1"; then
  HAS_TOUCHPAD=true
fi

INSTALL_WINPAD=false
if [ "$WITH_WINPAD" = "yes" ]; then
  INSTALL_WINPAD=true
elif [ -z "$WITH_WINPAD" ] && [ "$HAS_TOUCHPAD" = true ] && [ -t 0 ]; then
  echo ""
  read -r -p "Touchpad detected! Install WinPad-X11 precision touchpad gestures (with Sakura theme)? [y/N] " WINPAD_ANS
  case "$WINPAD_ANS" in
    [yY]|[yY][eE][sS]) INSTALL_WINPAD=true ;;
  esac
fi

if [ "$INSTALL_WINPAD" = true ]; then
  echo "[Optional] Installing WinPad-X11 with theme = sakura..."
  if [ "$SKIP_APT" = false ]; then
    sudo apt-get install -y gcc make pkg-config libx11-dev libxtst-dev libxrandr-dev libxrender-dev libcairo2-dev libgtk-3-dev libwnck-3-dev libxcomposite-dev || true
  fi
  WINPAD_DIR=""
  if [ -d "$HOME/winpad-x11/scripts" ]; then
    WINPAD_DIR="$HOME/winpad-x11"
  else
    WINPAD_DIR="$HOME/.local/share/winpad-x11"
    rm -rf "$WINPAD_DIR"
    git clone --depth=1 https://github.com/mudmini009/winpad-x11.git "$WINPAD_DIR"
  fi
  if [ -x "$WINPAD_DIR/scripts/setup.sh" ]; then
    bash "$WINPAD_DIR/scripts/setup.sh" || true
    if [ -f "$HOME/.config/winpad-gestures.conf" ]; then
      if grep -q '^#*\s*theme\s*=' "$HOME/.config/winpad-gestures.conf"; then
        sed -i 's/^#*\s*theme\s*=.*/theme = sakura/' "$HOME/.config/winpad-gestures.conf"
      else
        printf '\n# Match Midnight Sakura XFCE theme\ntheme = sakura\n' >> "$HOME/.config/winpad-gestures.conf"
      fi
      killall -HUP winpad-gestures 2>/dev/null || true
    fi
  fi
fi

echo "============================================================"
echo "  Midnight Sakura installed! Open Kitty to see fastfetch & prompt."
echo "  Shortcuts: Super (Unified Hub) | Alt+Tab (Window Previews)"
echo "             Super+Shift+S / Print (Flameshot) | Super+T (Kitty)"
echo "  Modes:     sakura-fx-ctl {full|chill|petals-above|perf}"
echo "============================================================"
