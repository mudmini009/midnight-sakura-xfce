<div align="center">

<img src="assets/mascot/sakura-mascot-card.png" alt="Midnight Sakura Mascot" width="128" />

# 🌸 Midnight Sakura XFCE

**Dark-room friendly, anime-styled XFCE desktop rice with hardware-smooth animations, frosted glass blur, dual-monitor HUD widgets, live Alt+Tab thumbnails, and 1-click Performance Mode.**

![OS](https://img.shields.io/badge/Xubuntu-22.04%20%7C%2024.04-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![DE](https://img.shields.io/badge/XFCE-4.18%2B%20(X11)-2284F2?style=for-the-badge&logo=xfce&logoColor=white)
![Compositor](https://img.shields.io/badge/Picom-v12.5%20GLX-ff85b8?style=for-the-badge)
![Theme](https://img.shields.io/badge/Catppuccin-Mocha%20Pink-f5a9d0?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-c49bff?style=for-the-badge)

<br/>

<img src="assets/wallpapers/sakura-moonlight-girl.jpg" alt="Midnight Sakura Wallpaper" width="88%" />

</div>

---

## ✨ Highlights

- **🌙 Eye-Friendly Dark Plum Aesthetic:** Designed for dark rooms with deep plum glass (`#140b16`) accented by soft sakura pink (`#ff85b8`) and twilight lavender (`#c49bff`) — zero harsh white glare.
- **🪟 Native Compositor Animations (`picom v12.5` GLX):** Spring window open/close/minimize/tile transitions, `dual_kawase` frosted blur, `14px` rounded corners, and soft sakura focus glow.
- **🖼️ Live `Alt+Tab` Window Thumbnails (`sakura-alttab`):** C + XComposite switcher cycling cleanly left-to-right with live window previews, compatible with both keyboard shortcuts and precision touchpad gestures.
- **⚡ Sub-5ms Resident UI Daemon (`sakura-ui-daemon`):** Hosts the **Quick App Launcher** (`Super+Space`), **Control Center** (`Super+A`), and **Dual-Monitor Desktop Anime HUD** (CPU / RAM / GPU circular gauges + MPRIS media control) in a single shared runtime.
- **🌸 Zero-Lag Falling Petals (`sakura-petals`):** Click-through C/Cairo cherry blossoms & sparkles across every connected monitor, auto-pausing in fullscreen and switching modes instantaneously via POSIX signals.
- **💡 Real System Hardware Backlight + Flameshot Default:** Control Center drives real laptop panel backlight (via sysfs / `xfpm-power-backlight-helper`) and configures **Flameshot** (`Super+Shift+S` / `Print`) out of the box.
- **🧰 Modern Terminal Stack Auto-Installed:** Installs **Kitty** (`>=0.37` with clipboard copy-on-select, animated cursor trails, and powerline tabs), **Fastfetch**, **Starship**, **btop++**, **cava**, **eza**, **bat**, and **fzf**.

---

## 🎛️ Visual & Performance Modes

Switch instantaneously via **Control Center (`Super+A`)** or CLI (`sakura-fx-ctl <mode>`):

| Mode | Command | What It Does | Best For |
|---|---|---|---|
| 🌸 **Full Visuals** | `sakura-fx-ctl full` | Desktop-layer petals + dual-monitor HUD + Picom blur & animations | Everyday coding, browsing & anime vibes |
| 🌙 **Minimal HUD** | `sakura-fx-ctl chill` | Keeps Picom blur & CPU/RAM/GPU HUD while pausing falling petals | Focused reading or quiet battery saving |
| 🌨️ **Petals Overlay** | `sakura-fx-ctl petals-above` | Gentle sparse petals float click-through above apps + HUD | Showcasing the rice / ambient aesthetic |
| ⚡ **Performance Mode** | `sakura-fx-ctl perf` | Stops petals & HUD (`0%` overlay CPU) while keeping dark theme | Gaming, 3D rendering, or ROS simulation headroom |

---

## ⌨️ Keyboard Shortcuts & Aliases

| Shortcut / Command | Action |
|---|---|
| `Super + Space` | Toggle **Quick App Launcher** (press again or `Esc` to close; supports `=2+2` math & `>cmd`) |
| `Super + A` | Toggle **Control Center** (modes, volume, backlight, blur strength, Kitty opacity, wallpapers) |
| `Alt + Tab` / `Alt + Shift + Tab` | **Live Window Thumbnail Switcher** (left-to-right card cycling) |
| `Super + Shift + S` / `Print` | **Flameshot** region screenshot & annotation (`flameshot gui`) |
| `Super + Enter` / `Ctrl + Alt + T` | Launch **Kitty** terminal |
| `Super + Arrow Keys` | Snap / tile active window |
| `Ctrl + Alt + Left / Right` | Switch workspaces (`一 二 三 四`) |
| `Super + E` / `Super + W` / `Super + L` | Thunar File Manager / Web Browser / Lock Screen |
| `showcase` (`sakura-showcase`) | Open tiled Kitty showcase (`fastfetch` + `btop++` + `cava`) |

---

## 🚀 Installation (Xubuntu 22.04 / 24.04 x86_64)

```bash
git clone https://github.com/mudmini009/midnight-sakura-xfce.git
cd midnight-sakura-xfce
./install.sh
```

> [!NOTE]
> `install.sh` automatically backs up your previous `.config` and XFCE settings to `~/.local/state/midnight-sakura-backup-*`.
> If **Kitty** is missing or older than `0.37`, the installer fetches the latest official Kitty release (enabling `copy_on_select clipboard` and `cursor_trail`) and sets it as the default XFCE terminal alongside **Flameshot**.

### Uninstall / Restore Defaults

```bash
./uninstall.sh
```

---

## 🗂️ Repository Layout

```text
midnight-sakura-xfce/
├── assets/          # Custom dark anime art, SVG panel icons & wallpapers
├── bin/             # Native C tools (sakura-petals, sakura-alttab, sakura-toggle) & UI daemon
├── config/          # Picom v12.5, Kitty, GTK3, Starship, Fastfetch, btop++, cava, Flameshot, XFCE panel
├── scripts/         # Papirus-Sakura-Dark icon builder & xfconf-query desktop applier
├── themes/          # Midnight-Sakura SVG XFWM4 titlebar theme
├── install.sh       # Automated installer & backup script
└── uninstall.sh     # Clean removal & XFCE restore script
```

---

<p align="center">
  <sub>made by mudmini009</sub>
</p>
