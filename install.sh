#!/usr/bin/env bash
# ==============================================================================
#  Midnight Sakura XFCE — Automated Installer for Xubuntu / XFCE (22.04 / 24.04)
#  Installs Kitty, Picom v12.5, Dark Sakura themes, CLI tools, and custom FX.
# ==============================================================================
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARCH="$(uname -m)"
SKIP_APT=false
for arg in "$@"; do
  case "$arg" in
    --skip-apt) SKIP_APT=true ;;
    -h|--help)
      echo "Usage: ./install.sh [--skip-apt]"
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
  "$HOME/.config/fastfetch" \
  "$HOME/.config/btop" \
  "$HOME/.config/cava" \
  "$HOME/.config/starship.toml" \
  "$HOME/.bashrc"; do
  if [ -e "$item" ]; then
    cp -a "$item" "$BACKUP_DIR/" 2>/dev/null || true
  fi
done
echo "[1/7] Backed up existing configs to: $BACKUP_DIR"

# 2. System apt packages + picom build dependencies
if [ "$SKIP_APT" = false ]; then
  echo "[2/7] Installing system packages and build dependencies via apt..."
  sudo apt-get update
  if ! apt-cache show xfce4-docklike-plugin >/dev/null 2>&1; then
    echo "Adding ppa:xubuntu-dev/extras for xfce4-docklike-plugin (optional bottom dock)..."
    sudo apt-get install -y software-properties-common || true
    sudo add-apt-repository -y ppa:xubuntu-dev/extras || true
    sudo apt-get update || true
  fi

  PKGS=(
    curl git unzip xz-utils ca-certificates
    gcc g++ make cmake meson ninja-build pkg-config
    papirus-icon-theme cava imagemagick xclip wmctrl
    python3-gi python3-gi-cairo python3-cairo python3-pil
    libgtk-3-dev libcairo2-dev libx11-dev libxext-dev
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
  echo "[2/7] Skipping apt install (--skip-apt)."
fi

mkdir -p "$HOME/.local/bin" "$HOME/.local/opt" "$HOME/.local/share/fonts" \
         "$HOME/.local/share/themes" "$HOME/.local/share/icons" \
         "$HOME/.local/share/applications" "$HOME/.local/share/sakura/assets" \
         "$HOME/.local/state/sakura" "$HOME/.config/autostart" "$HOME/Pictures/wallpapers"

DL_TMP="$(mktemp -d)"
trap 'rm -rf "$DL_TMP"' EXIT

# 3. Install Fonts (JetBrainsMono Nerd Font + Poppins)
echo "[3/7] Installing JetBrainsMono Nerd Font & Poppins..."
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
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true

# 4. Install Kitty (since standard Xubuntu ships xfce4-terminal) + CLI Stack
echo "[4/7] Installing Kitty, Fastfetch, Starship, Btop, Eza, Fzf, Bat..."
KITTY_TAG="$(curl -fsSL https://api.github.com/repos/kovidgoyal/kitty/releases/latest | grep -m1 '"tag_name"' | cut -d'"' -f4 || echo "v0.51.1")"
[ -n "$KITTY_TAG" ] || KITTY_TAG="v0.51.1"
curl -fL --retry 3 -o "$DL_TMP/kitty.txz" \
  "https://github.com/kovidgoyal/kitty/releases/download/${KITTY_TAG}/kitty-${KITTY_TAG#v}-x86_64.txz"
rm -rf "$HOME/.local/opt/kitty"
mkdir -p "$HOME/.local/opt/kitty"
tar -xf "$DL_TMP/kitty.txz" -C "$HOME/.local/opt/kitty"
ln -sf "$HOME/.local/opt/kitty/bin/kitty" "$HOME/.local/bin/kitty"
ln -sf "$HOME/.local/opt/kitty/bin/kitten" "$HOME/.local/bin/kitten"

# Fastfetch
FF_URL="$(curl -fsSL https://api.github.com/repos/fastfetch-cli/fastfetch/releases/latest | grep browser_download_url | grep 'linux-amd64\.tar\.gz"' | head -n1 | cut -d'"' -f4)"
curl -fL --retry 3 -o "$DL_TMP/fastfetch.tar.gz" "$FF_URL"
tar -xzf "$DL_TMP/fastfetch.tar.gz" -C "$DL_TMP"
cp -f "$DL_TMP"/fastfetch-*/usr/bin/fastfetch "$HOME/.local/bin/fastfetch"

# Starship
curl -fL --retry 3 -o "$DL_TMP/starship.tar.gz" \
  "https://github.com/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-gnu.tar.gz"
tar -xzf "$DL_TMP/starship.tar.gz" -C "$HOME/.local/bin" starship

# Btop (static musl)
BTOP_URL="$(curl -fsSL https://api.github.com/repos/aristocratos/btop/releases/latest | grep browser_download_url | grep 'x86_64-unknown-linux-musl\.tar\.gz"' | head -n1 | cut -d'"' -f4)"
curl -fL --retry 3 -o "$DL_TMP/btop.tar.gz" "$BTOP_URL"
tar -xzf "$DL_TMP/btop.tar.gz" -C "$DL_TMP"
cp -f "$DL_TMP"/btop/bin/btop "$HOME/.local/bin/btop"

# Eza
EZA_URL="$(curl -fsSL https://api.github.com/repos/eza-community/eza/releases/latest | grep browser_download_url | grep 'x86_64-unknown-linux-gnu\.tar\.gz"' | head -n1 | cut -d'"' -f4)"
curl -fL --retry 3 -o "$DL_TMP/eza.tar.gz" "$EZA_URL"
tar -xzf "$DL_TMP/eza.tar.gz" -C "$HOME/.local/bin"

# Fzf
FZF_URL="$(curl -fsSL https://api.github.com/repos/junegunn/fzf/releases/latest | grep browser_download_url | grep 'linux_amd64\.tar\.gz"' | head -n1 | cut -d'"' -f4)"
curl -fL --retry 3 -o "$DL_TMP/fzf.tar.gz" "$FZF_URL"
tar -xzf "$DL_TMP/fzf.tar.gz" -C "$HOME/.local/bin" fzf

# Bat (static musl)
BAT_URL="$(curl -fsSL https://api.github.com/repos/sharkdp/bat/releases/latest | grep browser_download_url | grep 'x86_64-unknown-linux-musl\.tar\.gz"' | head -n1 | cut -d'"' -f4)"
curl -fL --retry 3 -o "$DL_TMP/bat.tar.gz" "$BAT_URL"
tar -xzf "$DL_TMP/bat.tar.gz" -C "$DL_TMP"
cp -f "$DL_TMP"/bat-*/bat "$HOME/.local/bin/bat"

chmod +x "$HOME/.local/bin/"{kitty,kitten,fastfetch,starship,btop,eza,fzf,bat}

# 5. Build picom v12.5 (native animations + dual_kawase) & sakura-petals
echo "[5/7] Building picom v12.5 and sakura-petals..."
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

gcc -O3 -Wall -Wextra -Wno-deprecated-declarations "$REPO_ROOT/bin/sakura-petals.c" \
  -o "$HOME/.local/bin/sakura-petals" $(pkg-config --cflags --libs gtk+-3.0 cairo x11 xext) -lm
strip --strip-unneeded "$HOME/.local/bin/sakura-petals" 2>/dev/null || true

# 6. Install Themes, Icons, Cursors, Assets, Scripts, and Configs
echo "[6/7] Installing themes, icons, cursors, wallpapers, and configs..."
cp -f "$REPO_ROOT/bin/"sakura-{hud,launcher,control,fx-ctl,showcase} "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/"sakura-{hud,launcher,control,fx-ctl,showcase}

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

bash "$REPO_ROOT/scripts/setup-papirus-pink.sh"

mkdir -p "$HOME/.config/picom" "$HOME/.config/kitty" "$HOME/.config/fastfetch" \
         "$HOME/.config/btop/themes" "$HOME/.config/cava" "$HOME/.config/gtk-3.0" \
         "$HOME/.config/gtk-4.0" "$HOME/.config/xfce4"

cp -f "$REPO_ROOT/config/picom/picom.conf" "$HOME/.config/picom/picom.conf"
cp -f "$REPO_ROOT/config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
cp -f "$REPO_ROOT/config/starship.toml" "$HOME/.config/starship.toml"
cp -f "$REPO_ROOT/config/btop/themes/sakura-night.theme" "$HOME/.config/btop/themes/sakura-night.theme"
sed "s|__HOME__|$HOME|g" "$REPO_ROOT/config/btop/btop.conf" > "$HOME/.config/btop/btop.conf"
sed "s|__HOME__|$HOME|g" "$REPO_ROOT/config/fastfetch/config.jsonc" > "$HOME/.config/fastfetch/config.jsonc"
cp -f "$REPO_ROOT/config/cava/config" "$HOME/.config/cava/config"
cp -f "$REPO_ROOT/config/gtk-3.0/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
cp -f "$REPO_ROOT/config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"

ln -sf "$HOME/.local/share/themes/Catppuccin-Mocha-Pink/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
ln -sf "$HOME/.local/share/themes/Catppuccin-Mocha-Pink/gtk-4.0/gtk-dark.css" "$HOME/.config/gtk-4.0/gtk-dark.css"
ln -sfn "$HOME/.local/share/themes/Catppuccin-Mocha-Pink/gtk-4.0/assets" "$HOME/.config/gtk-4.0/assets"

# Set Kitty as default XFCE terminal + desktop files
cat > "$HOME/.config/xfce4/helpers.rc" << 'EOF'
TerminalEmulator=kitty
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
Name=Sakura Launcher
Comment=Frosted glass anime app launcher
Exec=$HOME/.local/bin/sakura-launcher
Icon=sakura-launcher
Terminal=false
Categories=Utility;
EOF

cat > "$HOME/.local/share/applications/sakura-fx-toggle.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Midnight Sakura Control Center
Comment=Visual modes, wallpapers, volume, brightness, and blur sliders
Exec=$HOME/.local/bin/sakura-control
Icon=sakura-fx
Terminal=false
Categories=Utility;
EOF

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

# Autostart entries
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

cat > "$HOME/.config/autostart/sakura-hud.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Sakura HUD
Comment=Midnight Sakura frosted glass desktop widget
Exec=$HOME/.local/bin/sakura-hud
OnlyShowIn=XFCE;
X-GNOME-Autostart-enabled=true
Terminal=false
EOF

# Idempotent ~/.bashrc integration block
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

# 7. Apply XFCE settings & start Midnight Sakura FX
echo "[7/7] Applying XFCE layout and launching Midnight Sakura..."
bash "$REPO_ROOT/scripts/apply-xfce.sh" "$HOME/Pictures/wallpapers/sakura-moonlight-girl.jpg"
if [ -n "${DISPLAY:-}" ]; then
  pkill -x picom 2>/dev/null || true
  "$HOME/.local/bin/sakura-fx-ctl" full || true
fi

echo "============================================================"
echo "  Midnight Sakura installed! Open Kitty to see fastfetch & prompt."
echo "  Shortcuts: Super+Space (Launcher) | Super+A (Control Center)"
echo "  Modes:     sakura-fx-ctl {full|chill|petals-above|ros}"
echo "============================================================"
