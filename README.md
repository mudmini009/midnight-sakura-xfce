<div align="center">

<img src="assets/mascot/sakura-mascot-card.png" alt="Midnight Sakura XFCE Mascot" width="118" />

# Midnight Sakura XFCE — Obsidian Plum & Sakura Anime Rice for Xubuntu

**A dark-room friendly, sub-250 MiB XFCE4 desktop setup built on Xubuntu 22.04 LTS — featuring Picom GLX frosted blur & animations, Kitty terminal, Cairo desktop telemetry HUD, crisp vector Command Hub, live Alt+Tab thumbnails, themed volume/notification toasts, and a native C cherry blossom overlay.**

![Primary OS](https://img.shields.io/badge/Built%20On-Xubuntu%2022.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![DE](https://img.shields.io/badge/Desktop-XFCE%204.16%2F4.18%20(X11)-2284F2?style=for-the-badge&logo=xfce&logoColor=white)
![Compositor](https://img.shields.io/badge/Picom-GLX%20Dual--Kawase-ff85b8?style=for-the-badge)
![Theme](https://img.shields.io/badge/Palette-Obsidian%20Plum%20%26%20Sakura-c49bff?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-9d91a3?style=for-the-badge)

[**Video Preview**](#-live-showcase--motion-preview) · [**Screenshots**](#-screenshots) · [**Palette**](#-obsidian-plum-palette) · [**Highlights**](#-highlights) · [**Performance**](#-lightweight-footprint--performance-modes) · [**Shortcuts**](#%EF%B8%8F-keyboard-shortcuts--aliases) · [**Install**](#-one-step-install-xubuntu--xfce-linux) · [**Touchpad (`winpad-x11`)**](#-optional-laptop-precision-touchpad-winpad-x11)

<br/>

<img src="assets/screenshots/desktop-showcase.png" alt="Midnight Sakura XFCE Desktop Rice Showcase with Fastfetch, btop++, Cava and Cairo HUD" width="96%" />

</div>

---

> [!IMPORTANT]
> **Built & Daily-Driven Primarily on Xubuntu 22.04 LTS (XFCE on X11)**
> All themes, Picom GLX hybrid-GPU tuning, XFWM4 window rules, notification styles, and sysfs backlight controls are developed and tested on **Xubuntu 22.04 LTS** as the main target, with compatibility for **Xubuntu 24.04 LTS** and Debian/Ubuntu XFCE desktops.

---

## 🎬 Live Showcase & Motion Preview

<div align="center">

<a href="assets/videos/midnight-sakura-showcase.mp4">
  <img src="assets/screenshots/showcase-preview.webp" alt="Midnight Sakura XFCE 60fps Animated Showcase — Petals, Kitty, Cava, btop++, Alt+Tab & Unified Hub" width="94%" />
</a>
<br/>
<sub><b>Live Motion Tour</b> — drifting <code>sakura-petals</code>, frosted <code>kitty</code> + <code>fastfetch</code> + <code>cava</code> + <code>btop++</code>, live <code>Alt+Tab</code> previews, Docklike bottom dock &amp; Unified Hub.<br/>👉 <a href="assets/videos/midnight-sakura-showcase.mp4"><b>Watch / Download Full 1080p 60 FPS Video (MP4 · 4.6 MB)</b></a></sub>

</div>

---

## 📸 Screenshots

<div align="center">

<img src="assets/screenshots/unified-hub.png" alt="Midnight Sakura Unified Hub with Cairo Vector Icons, Live Controls & Bundled Wallpapers" width="94%" />
<br/>
<sub><b>Unified Command Hub (<code>Super</code>)</b> — fuzzy app search, visual modes, real sysfs backlight &amp; audio sliders, frosted blur slider, 3 bundled wallpapers, and quick tools built with custom GTK3 + Cairo vector icons.</sub>

<br/><br/>

<table>
  <tr>
    <td align="center" width="33%"><img src="assets/wallpapers/sakura-moonlight-girl.jpg" alt="Moonlight Anime Girl Wallpaper" /><br/><sub><b>Moonlight</b> (Default)</sub></td>
    <td align="center" width="33%"><img src="assets/wallpapers/sakura-shrine-night.jpg" alt="Moonlit Torii Lake Night Wallpaper" /><br/><sub><b>Torii Night</b> (Bundled)</sub></td>
    <td align="center" width="33%"><img src="assets/wallpapers/sakura-twilight-mist.jpg" alt="Minimalist Twilight Sakura Mist Wallpaper" /><br/><sub><b>Twilight</b> (Bundled)</sub></td>
  </tr>
</table>

</div>

---

## 🎨 Obsidian-Plum Palette

| Role | Hex | Usage |
|---|---|---|
| **Base Obsidian Plum** | `#0d0911` | Kitty background, XFWM4 titlebars, Docklike dock, Unified Hub &amp; Cairo HUD |
| **Elevated Surface** | `#150f1c` | Active cards, `sakura-alttab` tiles &amp; `Midnight-Sakura` notification toasts |
| **Sakura Pink** | `#ff85b8` | Active borders, focus accents, sliders, progress rings &amp; `cava` base gradient |
| **Twilight Lavender** | `#c49bff` | Secondary accents, GPU/RAM rings, Starship prompt &amp; `cava` peak gradient |
| **Soft Blossom Text** | `#f8dfe9` | High-legibility dark-room typography (`Poppins` &amp; `JetBrainsMono Nerd Font`) |

---

## ✨ Highlights

- **🌙 Unified Obsidian-Plum Aesthetic (`#0d0911`):** Every surface — Kitty, Picom blur, Top Panel, Docklike Bottom Dock, Unified Hub, Desktop HUD, `btop++`, `cava`, and custom **`Midnight-Sakura` `xfce4-notifyd` volume/brightness popups** — shares one calm dark-room palette anchored by sakura pink (`#ff85b8`) and twilight lavender (`#c49bff`) with zero harsh glare.
- **🪟 Native `picom` GLX Dual-Kawase Blur & Smooth Animations:** Smooth spring open/close/show/hide window transitions and frosted glass blur tuned for hybrid AMD/NVIDIA GPUs without edge-snap dragging jitter (`snap_resist = true`, `wrap_windows = false`).
- **🖱️ Hover-to-Focus + Ergonomic `34×30` Titlebars:** Defaults cleanly to **hover/hold cursor to activate windows** (`click_to_focus = false`, `250ms` delay) paired with easy-to-click `34×30` SVG close/maximize/minimize pill buttons and polished Thunar styling.
- **🖼️ Native C Live `Alt+Tab` Window Previews (`sakura-alttab`):** Captures live `XComposite` window thumbnails on-demand with boundary-clamped left-to-right navigation across open workspace windows.
- **⚡ Sub-5ms Unified Hub & Desktop-Layer Telemetry HUD (`sakura-ui-daemon`):**
  - Solo **`Super`** (or the single top-left lotus button) opens the Unified Hub (`App Search`, `Modes`, `Volume`, `Real Hardware Backlight`, `Blur`, `Kitty Opacity`, `3 Wallpapers`, `Shortcuts`).
  - Dual-monitor **`SakuraHUD`** renders CPU, RAM, GPU circular gauges, clock, and MPRIS media controls in the top-right corner on the X11 desktop layer (`_NET_WM_WINDOW_TYPE_DESKTOP`), keeping left-side desktop icons and application windows cleanly unobstructed.
- **🎨 Clean Color Emoji Fallback & Modern Bottom Dock:** Fixes `sans-serif` font priority cleanly (`Noto Sans` before `Noto Color Emoji`) so UI labels stay crisp everywhere while emojis render in full color, paired with a floating rounded **Docklike** bottom dock.
- **🌸 Zero-Lag C Cherry Blossom Overlay (`sakura-petals`):** Click-through Cairo sakura petals (`~25 MiB` RSS) that auto-pause inside fullscreen apps and turn off in one click.
- **🧰 Complete Modern Linux CLI Out of the Box:** Auto-provisions **Kitty** (`>=0.37` with clipboard copy-on-select and cursor trails), **Fastfetch**, **Starship**, **btop++**, **cava**, **eza**, **bat**, and **fzf**.

---

## ⚡ Lightweight Footprint & Performance Modes

Measured live on **Xubuntu 22.04 LTS** (`16`-thread Ryzen 7 6800H + 15.2 GiB RAM):

| Component | Measured RSS | Role |
|---|---:|---|
| `picom` (GLX Dual-Kawase) | **~120 MiB** | Compositor, rounded corners, frosted glass & animations |
| `sakura-ui-daemon` | **~63 MiB** | Unified Hub + Dual-Monitor Desktop HUD |
| `sakura-alttab` | **~40 MiB** | Live `XComposite` `Alt+Tab` preview switcher |
| `sakura-petals` | **~25 MiB** | Click-through falling cherry blossoms |
| **Total FX Stack** | **~248 MiB** | **< 1.7% of 15 GiB RAM · < 1% total CPU** |

Switch visual modes instantaneously from the **Unified Hub (`Super`)** or via CLI (`sakura-fx-ctl <mode>`):

| Mode | Command | What It Does | Best For |
|---|---|---|---|
| **Full Visuals** | `sakura-fx-ctl full` | Desktop-layer petals + dual HUD + Picom blur & animations | Everyday coding, ricing & showcase vibes |
| **Minimal HUD** | `sakura-fx-ctl chill` | Keeps Picom glass blur & HUD while pausing falling petals | Focused reading & battery saving |
| **Petals Overlay** | `sakura-fx-ctl petals-above` | Sparse lightweight petals float click-through over windows + HUD | Ambient showcase |
| **Performance Mode** | `sakura-fx-ctl perf` | Pauses petals & HUD (`0%` overlay CPU) while keeping the dark theme | Gaming, 3D rendering, ROS / Gazebo workloads |

---

## ⌨️ Keyboard Shortcuts & Aliases

| Shortcut / Command | Action |
|---|---|
| `Super` | Toggle **Unified Midnight Sakura Hub** (Apps, Modes, Sliders, Wallpapers & Quick Tools) |
| `Alt + Tab` / `Alt + Shift + Tab` | **Live Window Thumbnail Switcher** (`sakura-alttab`) |
| `Super + Shift + S` / `Print` | **Flameshot** interactive screenshot & annotation (`flameshot gui`) |
| `Super + T` / `Ctrl + Alt + T` | Open **Kitty** terminal |
| `Super + Arrow Keys` | Snap / tile active window cleanly |
| `Ctrl + Alt + Left / Right` | Switch workspaces (`一 二 三 四`) |
| `Super + E` / `Super + W` / `Super + L` | Thunar File Manager / Web Browser / Lock Screen |
| `showcase` (`sakura-showcase`) | Open floating 3-pane Kitty showcase (`fastfetch` + `btop++` + `cava`) |

> [!TIP]
> Inside the Hub search box, hidden power shortcuts also work: type `=2+2` for instant math, or `>cmd` to run any quick shell command.

---

## 🚀 One-Step Install (Xubuntu / XFCE Linux)

```bash
git clone https://github.com/mudmini009/midnight-sakura-xfce.git
cd midnight-sakura-xfce
./install.sh
```

> [!NOTE]
> - Backs up your existing `.config` and XFCE setup safely to `~/.local/state/midnight-sakura-backup-*`.
> - Automatically installs **Kitty** (if missing or `<0.37`), **Flameshot**, modern CLI tools (`fastfetch`, `starship`, `btop++`, `cava`, `eza`, `bat`, `fzf`), Noto Color Emoji, and compiled C helpers.
> - **Uninstall / Restore XFCE Defaults anytime:** `./uninstall.sh`

---

## 🖱️ Optional Laptop Precision Touchpad (`winpad-x11`)

Pairs natively with **[winpad-x11](https://github.com/mudmini009/winpad-x11)** for **Windows 11–style 1/2/3/4-finger Precision Touchpad gestures**, Fluent/Sakura Workspace OSD (`Workspace 3 of 4`), Live `XComposite` Task View, and edge-locked 3-finger `Alt+Tab` scrubbing (~`5 MB` RSS, `0.0%` idle CPU).

When a touchpad is detected, `./install.sh` offers to install `winpad-x11` and configure `theme = sakura` automatically — or pass `--with-winpad`:

```bash
./install.sh --with-winpad
```

- **`winpad-x11` Companion Pairing:** Tested natively with [winpad-x11](https://github.com/mudmini009/winpad-x11) (`theme = sakura`).

---

<p align="center">
  <sub>If Midnight Sakura upgrades your XFCE desktop, consider leaving a ⭐ on GitHub · made by mudmini009</sub>
</p>
