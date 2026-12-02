# 🌸 Midnight Sakura XFCE

A low-RAM, eye-friendly **dark plum & pastel sakura anime** desktop setup for **Xubuntu / XFCE (X11)** — built for high-refresh displays, late-night coding, and instant performance toggling (e.g., ROS / Gazebo / Unity / gaming).

## Features

- **Animated Compositor (`picom v12.5` GLX):** Spring window open/close/minimize/geometry animations, `dual_kawase` frosted glass blur, `14px` rounded corners, and soft sakura focus shadows.
- **Dark-Room Friendly Theme Stack:** `Catppuccin-Mocha-Pink` GTK3/GTK4 + custom `26px` `Midnight-Sakura` SVG XFWM4 titlebars + `Papirus-Sakura-Dark` pink folder icons + `Oreo-Spark-Pink` cursors.
- **Top Glass Bar + Docklike Bottom Dock:** Custom Sakura Whisker Menu button, `一 二 三 四` workspace switcher, flat window pills, and intelligent auto-hiding Docklike taskbar with hover previews.
- **Per-Monitor Sakura Petals (`sakura-petals`):** Ultra-lightweight click-through C/Cairo cherry blossoms & twilight sparkles across every connected monitor, with automatic fullscreen pause.
- **Editorial Desktop HUD (`sakura-hud`):** Frosted glass widget with circular CPU / RAM / GPU gauges, clock/Japanese date, chibi mascot, and click-to-play/pause MPRIS now-playing bar.
- **Frosted Launcher (`sakura-launcher`):** Favorites-first fuzzy app launcher, inline math (`=2+2`), shell runner (`>cmd`), and quick FX chips (`Super+Space` / `Alt+Space`).
- **Control Center (`sakura-control`):** Quick visual/performance mode switcher, live Volume / Brightness / Blur / Kitty Opacity sliders, and multi-monitor wallpaper gallery (`Super+A`).
- **Upgraded Terminal Stack (Installs Kitty automatically!):** Replaces stock `xfce4-terminal` with **Kitty** (`copy_on_select clipboard`, animated `cursor_trail`, powerline tabs), **Fastfetch** (chibi mascot), **Starship**, **btop++**, **cava**, **eza**, **bat**, and **fzf**.

---

## Installation (Xubuntu 22.04 / 24.04 x86_64)

```bash
git clone https://github.com/<your-username>/midnight-sakura-xfce.git
cd midnight-sakura-xfce
./install.sh
```

> **Note:** `install.sh` automatically backs up your existing configs to `~/.local/state/midnight-sakura-backup-*`, installs Kitty (with clipboard support), fonts, CLI tools, builds `picom v12.5` + `sakura-petals`, and applies all XFCE settings across connected monitors.

To remove Midnight Sakura and restore XFCE defaults:

```bash
./uninstall.sh
```

---

## Shortcuts & Commands

| Shortcut / Command | Action |
|---|---|
| `Super + Space` / `Alt + Space` | Open / close **Sakura Launcher** |
| `Super + A` | Open **Midnight Sakura Control Center** |
| `Super + Enter` / `Ctrl + Alt + T` | Open **Kitty** terminal |
| `sakura-fx-ctl full` | Full visuals (Picom + HUD + desktop-layer petals) |
| `sakura-fx-ctl chill` | Blur + HUD only (petals paused) |
| `sakura-fx-ctl petals-above` | Click-through petals floating over all windows |
| `sakura-fx-ctl ros` | **ROS / Performance Mode** (pauses petals & HUD) |
| `showcase` (`sakura-showcase`) | Open tiled Kitty layout (`fastfetch` + `btop` + `cava`) |
