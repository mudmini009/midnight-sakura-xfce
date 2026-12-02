<div align="center">

<img src="assets/mascot/sakura-mascot-card.png" alt="Midnight Sakura XFCE Mascot" width="128" />

# 🌸 Midnight Sakura XFCE — Dark Pink Anime Desktop Rice for Xubuntu & XFCE4

**Low-RAM, dark-room friendly anime XFCE rice with Picom v12.5 GLX blur & animations, Kitty terminal, live Alt+Tab thumbnails, dual-monitor CPU/RAM/GPU HUD, and 1-click Performance Mode.**

![Primary OS](https://img.shields.io/badge/Main%20Dev%20OS-Xubuntu%2022.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Supported](https://img.shields.io/badge/Works%20On-Xubuntu%2022.04%20%7C%2024.04%20%7C%20XFCE%204.16%2F4.18-2284F2?style=for-the-badge&logo=xfce&logoColor=white)
![Compositor](https://img.shields.io/badge/Picom-v12.5%20GLX-ff85b8?style=for-the-badge)
![Theme](https://img.shields.io/badge/Catppuccin-Mocha%20Pink-f5a9d0?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-c49bff?style=for-the-badge)

[**✨ Highlights**](#-highlights) · [**🎛️ Performance Modes**](#%EF%B8%8F-visual--performance-modes) · [**⌨️ Shortcuts**](#%EF%B8%8F-keyboard-shortcuts--aliases) · [**🚀 One-Step Install**](#-installation-xubuntu--xfce-linux) · [**🗂️ Stack**](#%EF%B8%8F-whats-included)

<br/>

<img src="assets/wallpapers/sakura-moonlight-girl.jpg" alt="Midnight Sakura Dark Anime XFCE Wallpaper" width="90%" />

</div>

---

> [!IMPORTANT]
> **Built & Developed Primarily on Xubuntu 22.04 LTS (XFCE on X11)**
> All themes, compositor rules, hybrid GPU safety settings, panel plugins, and hardware backlight hooks are developed and tested on **Xubuntu 22.04 LTS** as the main target, with automated compatibility for **Xubuntu 24.04 LTS** and modern Debian/Ubuntu XFCE desktops.

---

## ✨ Highlights

If you want a modern, animated **Linux anime desktop** that feels far snappier than Windows 11 or heavy desktop environments without burning your eyes in dark rooms:

- **🌙 Dark-Room Friendly Plum & Sakura Palette:** Deep frosted plum glass (`#140b16`) accented by soft sakura pink (`#ff85b8`) and twilight lavender (`#c49bff`) with zero harsh white glare, plus a custom **Midnight Sakura** `xfce4-notifyd` theme for Volume/Brightness & toast popups.
- **🪟 Native `picom v12.5` GLX Compositing & Hover-Focus Default:** Smooth spring open/close/minimize/tile window animations, `dual_kawase` frosted blur, `14px` rounded corners, and **hover/hold cursor to focus** (`click_to_focus = false`, `250ms`) enabled out of the box.
- **🖱️ Ergonomic `34×30` Titlebar Controls & Polished Thunar:** Upgraded `Midnight-Sakura` XFWM4 SVG theme with oversized, high-contrast close/maximize/minimize pill buttons plus styled **Thunar File Manager** breadcrumbs, sidebars, settings dialogs, and frosted notifications.
- **🖼️ Native C `Alt+Tab` Live Window Previews (`sakura-alttab`):** XComposite live window thumbnail cards cycling smoothly left-to-right across multi-monitor setups and precision touchpad gestures.
- **⚡ Sub-5ms Unified Command Hub (`sakura-ui-daemon`):** Merges **Quick App & Action Search** + **Control Center** (`Modes`, `Sliders`, `Wallpapers`, `Shortcuts`) into one clean dark-plum surface toggled cleanly by `Super` or the single top-left lotus bar button — plus a **Dual-Monitor Desktop HUD** (CPU / RAM / GPU circular gauges + MPRIS media control).
- **🖼️ 3 Portable Dark-Room Wallpapers Included:** Ships **Moonlight** (`sakura-moonlight-girl.jpg`), **Torii Night** (`sakura-shrine-night.jpg`), and **Twilight Mist** (`sakura-twilight-mist.jpg`) directly inside `assets/wallpapers/` so every install works 100% out of the box.
- **🎨 Full Color Emoji & Bottom Slide-Up Dock:** Enforces **Google Noto Color Emoji** over monochrome Xubuntu fallback symbols cleanly in Fontconfig, paired with a rounded floating slide-up **Docklike** bar with clear pink/lavender running app indicators.
- **🌸 Zero-Lag Falling Sakura Petals (`sakura-petals`):** Click-through C/Cairo cherry blossoms across all monitors that pause automatically in fullscreen apps and hide safely if compositing stops.
- **💡 Real Hardware Backlight & Flameshot Default:** Control Center drives real laptop panel brightness (sysfs / `xfpm-power-backlight-helper`) alongside **Flameshot** (`Super+Shift+S` / `Print`).
- **🧰 Modern Linux CLI & Kitty Terminal Auto-Installed:** Automatically provisions **Kitty** (`>=0.37` with clipboard copy-on-select, cursor trails, and powerline tabs), **Fastfetch**, **Starship**, **btop++**, **cava**, **eza**, **bat**, and **fzf**.

---

## 🎛️ Visual & Performance Modes

Switch instantaneously from the **Unified Hub (`Super`)** or CLI (`sakura-fx-ctl <mode>`):

| Mode | Command | What It Does | Best For |
|---|---|---|---|
| 🌸 **Full Visuals** | `sakura-fx-ctl full` | Desktop-layer petals + dual-monitor HUD + Picom blur & animations | Everyday coding, ricing & anime vibes |
| 🌙 **Minimal HUD** | `sakura-fx-ctl chill` | Keeps Picom glass blur & CPU/RAM/GPU HUD while pausing falling petals | Focused work, reading & battery saving |
| 🌨️ **Petals Overlay** | `sakura-fx-ctl petals-above` | Sparse lightweight petals float click-through over windows + HUD | Desktop showcases & ambient chill |
| ⚡ **Performance Mode** | `sakura-fx-ctl perf` | Pauses petals & HUD (`0%` overlay CPU) while keeping the dark theme | Gaming, 3D rendering, Gazebo / ROS headroom |

---

## ⌨️ Keyboard Shortcuts & Aliases

| Shortcut / Command | Action |
|---|---|
| `Super` | Toggle **Unified Midnight Sakura Hub** (App/mode search, `=2+2` math, `>cmd`, sliders, 3 bundled wallpapers & tools) |
| `Alt + Tab` / `Alt + Shift + Tab` | **Live Window Thumbnail Switcher** (left-to-right card cycling) |
| `Super + Shift + S` / `Print` | **Flameshot** interactive screenshot & annotation (`flameshot gui`) |
| `Super + T` / `Ctrl + Alt + T` | Open **Kitty** terminal (keeps Xubuntu's native `Super+T` terminal shortcut) |
| `Super + Arrow Keys` | Snap / tile active window |
| `Ctrl + Alt + Left / Right` | Switch workspaces (`一 二 三 四`) |
| `Super + E` / `Super + W` / `Super + L` | Thunar File Manager / Web Browser / Lock Screen |
| `showcase` (`sakura-showcase`) | Open tiled Kitty showcase (`fastfetch` + `btop++` + `cava`) |

---

## 🚀 Installation (Xubuntu / XFCE Linux)

```bash
git clone https://github.com/mudmini009/midnight-sakura-xfce.git
cd midnight-sakura-xfce
./install.sh
```

Want Windows-11-style Precision Touchpad gestures (**[winpad-x11](https://github.com/mudmini009/winpad-x11)**) themed to match (`theme = sakura`) on a laptop? Accept the installer prompt when a touchpad is detected, or pass `--with-winpad`:

```bash
./install.sh --with-winpad
```

> [!NOTE]
> - `install.sh` safely backs up your existing `.config` and XFCE settings to `~/.local/state/midnight-sakura-backup-*`.
> - Tested primarily on **Xubuntu 22.04 LTS** (`x86_64`).
> - If **Kitty** is missing or older than `0.37`, the installer automatically installs the latest official Kitty release and sets it as the default Xubuntu terminal emulator alongside **Flameshot**.

### Uninstall / Restore XFCE Defaults

```bash
./uninstall.sh
```

---

## 🗂️ What's Included

```text
midnight-sakura-xfce/
├── assets/          # Custom dark anime art, SVG panel icons & wallpapers
├── bin/             # Native C tools (sakura-petals, sakura-alttab, sakura-toggle) & UI daemon
├── config/          # Picom v12.5, Kitty, GTK3 (Thunar/panels/dialogs), Starship, Fastfetch, btop++, cava, Flameshot
├── scripts/         # Papirus-Sakura-Dark icon builder & xfconf-query desktop applier
├── themes/          # Midnight-Sakura SVG XFWM4 theme (30px bars + 34x30 pill window buttons)
├── install.sh       # Automated installer & backup script
└── uninstall.sh     # Clean removal & XFCE restore script
```

---

<p align="center">
  <sub>If Midnight Sakura upgrades your XFCE desktop, consider leaving a ⭐ on GitHub · made by mudmini009</sub>
</p>
