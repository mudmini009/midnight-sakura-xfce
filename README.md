# 🌸 Midnight Sakura XFCE

A low-RAM, eye-friendly **dark plum & pastel sakura anime** desktop setup for **Xubuntu / XFCE (X11)** — built for high-refresh displays, instant UI responsiveness, and 1-click Performance Mode when gaming, rendering 3D, or running heavy workloads.

## Features

- **Animated Compositor (`picom v12.5` GLX):** Spring window open/close/minimize/geometry animations, `dual_kawase` frosted glass blur, `14px` rounded corners, and soft sakura focus shadows.
- **Live `Alt+Tab` Window Thumbnails (`sakura-alttab`):** Native C/XComposite window switcher showing live preview cards of open windows (compatible with both keyboard and touchpad gestures).
- **Instant `<5ms` UI Daemon (`sakura-ui-daemon`):** Hosts the **Quick App Launcher** (`Super+Space`), **Control Center** (`Super+A`), and **Desktop Anime HUD** (circular CPU/RAM/GPU gauges + MPRIS click-to-play/pause) in one resident process.
- **Per-Monitor Sakura Petals (`sakura-petals`):** Click-through C/Cairo cherry blossoms & twilight sparkles across every connected monitor, automatically pausing when a fullscreen app is active.
- **Dark-Room Friendly Theme Stack:** `Catppuccin-Mocha-Pink` GTK3/GTK4 (styled context menus, popovers, headerbars, tabs, scrollbars, Thunar sidebar) + `26px` `Midnight-Sakura` SVG XFWM4 titlebars + `Papirus-Sakura-Dark` pink folder icons + `Oreo-Spark-Pink` cursors.
- **Auto-Installs Modern Kitty & Flameshot:** Replaces stock `xfce4-terminal` with **Kitty** (`copy_on_select clipboard`, animated `cursor_trail`, powerline tabs), installs **Flameshot** as the default screenshot tool (`Super+Shift+S` / `Print`), plus **Fastfetch**, **Starship**, **btop++**, **cava**, **eza**, **bat**, and **fzf**.

---

## Installation (Xubuntu 22.04 / 24.04 x86_64)

```bash
git clone https://github.com/<your-username>/midnight-sakura-xfce.git
cd midnight-sakura-xfce
./install.sh
```

> **Note:** `install.sh` backs up your existing configs to `~/.local/state/midnight-sakura-backup-*`. If `kitty` is missing or older than `0.37`, it installs the latest Kitty release automatically with clipboard support and sets it as the default XFCE terminal.

To remove Midnight Sakura and restore XFCE defaults:

```bash
./uninstall.sh
```

---

## Shortcuts & Commands

| Shortcut / Command | Action |
|---|---|
| `Super + Space` | Toggle **Quick App Launcher** (press again or `Esc` to close) |
| `Super + A` | Toggle **Control Center** (modes, sliders, wallpapers, key hints) |
| `Alt + Tab` / `Alt + Shift + Tab` | **Live Window Thumbnail Switcher** |
| `Super + Shift + S` / `Print` | **Flameshot** interactive screenshot (`flameshot gui`) |
| `Super + Enter` / `Ctrl + Alt + T` | Open **Kitty** terminal |
| `Super + Arrow Keys` | Snap / tile active window |
| `Ctrl + Alt + Left / Right` | Switch workspaces (`一 二 三 四`) |
| `Super + E` / `Super + W` / `Super + L` | Files (Thunar) / Web Browser / Lock Screen |
| `sakura-fx-ctl full` | **Full Visuals** (Picom + HUD + desktop-layer petals) |
| `sakura-fx-ctl chill` | **Minimal HUD** (Blur + HUD, petals off) |
| `sakura-fx-ctl petals-above` | **Petals Overlay** (click-through petals over all windows) |
| `sakura-fx-ctl perf` | **Performance Mode** (pauses petals & HUD for max FPS/battery) |
| `showcase` (`sakura-showcase`) | Open tiled Kitty layout (`fastfetch` + `btop` + `cava`) |
