#!/usr/bin/env bash
# Apply XFCE theme, window manager, cursor, fonts, panels, dock, shortcuts, and wallpapers dynamically.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WALL="${1:-$HOME/Pictures/wallpapers/sakura-moonlight-girl.jpg}"

if [ -z "${DISPLAY:-}" ]; then
  echo "No DISPLAY detected; skipping live xfconf-query updates (run inside an XFCE X11 session)."
  exit 0
fi

# 1. GTK, Icons, Cursor, Typography
xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "Catppuccin-Mocha-Pink" 2>/dev/null || \
  xfconf-query -c xsettings -p /Net/ThemeName -s "Catppuccin-Mocha-Pink"
xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "Papirus-Sakura-Dark" 2>/dev/null || \
  xfconf-query -c xsettings -p /Net/IconThemeName -s "Papirus-Sakura-Dark"

if [ -d "$HOME/.local/share/icons/Oreo-Spark-Pink" ] || [ -d "/usr/share/icons/Oreo-Spark-Pink" ]; then
  xfconf-query -c xsettings -p /Gtk/CursorThemeName -n -t string -s "Oreo-Spark-Pink" 2>/dev/null || \
    xfconf-query -c xsettings -p /Gtk/CursorThemeName -s "Oreo-Spark-Pink"
fi
xfconf-query -c xsettings -p /Gtk/CursorThemeSize -n -t int -s 24 2>/dev/null || \
  xfconf-query -c xsettings -p /Gtk/CursorThemeSize -s 24
xfconf-query -c xsettings -p /Gtk/FontName -n -t string -s "Poppins 9" 2>/dev/null || \
  xfconf-query -c xsettings -p /Gtk/FontName -s "Poppins 9"
xfconf-query -c xsettings -p /Gtk/MonospaceFontName -n -t string -s "JetBrainsMono Nerd Font 10" 2>/dev/null || \
  xfconf-query -c xsettings -p /Gtk/MonospaceFontName -s "JetBrainsMono Nerd Font 10"
xfconf-query -c xsettings -p /Gtk/DecorationLayout -n -t string -s "menu:minimize,maximize,close" 2>/dev/null || \
  xfconf-query -c xsettings -p /Gtk/DecorationLayout -s "menu:minimize,maximize,close"

# 2. XFWM4 Midnight-Sakura Window Theme & Hover-Focus Default (Disable Built-in Compositor; picom handles compositing)
xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s false 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/use_compositing -s false
xfconf-query -c xfwm4 -p /general/click_to_focus -n -t bool -s false 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/click_to_focus -s false
xfconf-query -c xfwm4 -p /general/focus_delay -n -t int -s 250 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/focus_delay -s 250
xfconf-query -c xfwm4 -p /general/raise_on_focus -n -t bool -s false 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/raise_on_focus -s false
xfconf-query -c xfwm4 -p /general/raise_on_click -n -t bool -s true 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/raise_on_click -s true
xfconf-query -c xfwm4 -p /general/snap_to_border -n -t bool -s true 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/snap_to_border -s true
xfconf-query -c xfwm4 -p /general/snap_to_windows -n -t bool -s false 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/snap_to_windows -s false
xfconf-query -c xfwm4 -p /general/snap_width -n -t int -s 12 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/snap_width -s 12
xfconf-query -c xfwm4 -p /general/snap_resist -n -t bool -s true 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/snap_resist -s true
xfconf-query -c xfwm4 -p /general/wrap_windows -n -t bool -s false 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/wrap_windows -s false
xfconf-query -c xfwm4 -p /general/wrap_workspaces -n -t bool -s false 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/wrap_workspaces -s false
xfconf-query -c xfwm4 -p /general/tile_on_move -n -t bool -s true 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/tile_on_move -s true
xfconf-query -c xfwm4 -p /general/theme -n -t string -s "Midnight-Sakura" 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/theme -s "Midnight-Sakura"
xfconf-query -c xfwm4 -p /general/title_font -n -t string -s "Poppins SemiBold 9" 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/title_font -s "Poppins SemiBold 9"
xfconf-query -c xfwm4 -p /general/button_layout -n -t string -s "O|HMC" 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/button_layout -s "O|HMC"
xfconf-query -c xfwm4 -p /general/title_alignment -n -t string -s "center" 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/title_alignment -s "center"
xfconf-query -c xfwm4 -p /general/frame_opacity -s 100 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/inactive_opacity -s 100 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/show_frame_shadow -s false 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/show_dock_shadow -s false 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/workspace_count -n -t int -s 4 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/workspace_count -s 4
xfconf-query -c xfwm4 -p /general/workspace_names -n -t string -s "一" -t string -s "二" -t string -s "三" -t string -s "四" -a 2>/dev/null || \
  xfconf-query -c xfwm4 -p /general/workspace_names -t string -s "一" -t string -s "二" -t string -s "三" -t string -s "四" -a

# 3. Notifications (Midnight-Sakura theme for Volume/Brightness/Toasts), Thunar & Desktop Icons
xfconf-query -c xfce4-notifyd -p /theme -n -t string -s "Midnight-Sakura" 2>/dev/null || xfconf-query -c xfce4-notifyd -p /theme -s "Midnight-Sakura"
xfconf-query -c xfce4-notifyd -p /do-fadeout -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-notifyd -p /do-fadeout -s true
xfconf-query -c xfce4-notifyd -p /initial-opacity -n -t double -s 0.96 2>/dev/null || xfconf-query -c xfce4-notifyd -p /initial-opacity -s 0.96
xfconf-query -c xfce4-desktop -p /desktop-icons/icon-size -n -t uint -s 40 2>/dev/null || xfconf-query -c xfce4-desktop -p /desktop-icons/icon-size -s 40
xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-filesystem -n -t bool -s false 2>/dev/null || xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-filesystem -s false
xfconf-query -c thunar -p /misc-full-path-in-title -n -t bool -s true 2>/dev/null || xfconf-query -c thunar -p /misc-full-path-in-title -s true
xfconf-query -c thunar -p /misc-middle-click-in-tab -n -t bool -s true 2>/dev/null || xfconf-query -c thunar -p /misc-middle-click-in-tab -s true
xfconf-query -c thunar -p /shortcuts-icon-size -n -t string -s "THUNAR_ICON_SIZE_24" 2>/dev/null || xfconf-query -c thunar -p /shortcuts-icon-size -s "THUNAR_ICON_SIZE_24"

# 4. Wallpaper across ALL connected monitors & workspaces
if [ -f "$WALL" ]; then
  "$HOME/.local/bin/sakura-fx-ctl" wallpaper "$WALL" || true
fi

# 5. Panel Configuration (Clean 1-Button Top Bar + Floating Docklike Bottom Dock)
mkdir -p "$HOME/.config/xfce4/panel/launcher-12"
rm -rf "$HOME/.config/xfce4/panel/launcher-13"
cp -f "$HOME/.local/share/applications/sakura-launcher.desktop" "$HOME/.config/xfce4/panel/launcher-12/sakura-launcher.desktop"

PINNED="sakura-launcher;kitty;"
for app in brave-browser firefox chromium google-chrome discord xfce4-file-manager thunar btop flameshot org.flameshot.Flameshot xfce4-settings-manager; do
  if [ -f "/usr/share/applications/${app}.desktop" ] || [ -f "$HOME/.local/share/applications/${app}.desktop" ]; then
    if [ "$app" = "thunar" ] && [[ "$PINNED" == *"xfce4-file-manager;"* ]]; then continue; fi
    if [ "$app" = "org.flameshot.Flameshot" ] && [[ "$PINNED" == *"flameshot;"* ]]; then continue; fi
    PINNED="${PINNED}${app};"
  fi
done
sed "s|^pinned=.*|pinned=${PINNED}|" "$REPO_ROOT/config/xfce4/docklike.rc" > "$HOME/.config/xfce4/panel/docklike-14.rc"
cp -f "$HOME/.config/xfce4/panel/docklike-14.rc" "$HOME/.config/xfce4/panel/docklike.rc"

xfconf-query -c xfce4-panel -p /panels/dark-mode -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/dark-mode -s true
xfconf-query -c xfce4-panel -p /plugins/plugin-2 -n -t string -s "separator" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-2/expand -n -t bool -s false 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-2/style -n -t uint -s 0 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-3 -n -t string -s "tasklist" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-3/flat-buttons -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-3/flat-buttons -s true
xfconf-query -c xfce4-panel -p /plugins/plugin-3/show-handle -n -t bool -s false 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-3/show-handle -s false
xfconf-query -c xfce4-panel -p /plugins/plugin-3/grouping -n -t uint -s 1 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-3/grouping -s 1
xfconf-query -c xfce4-panel -p /plugins/plugin-3/include-all-workspaces -n -t bool -s false 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-3/include-all-workspaces -s false
xfconf-query -c xfce4-panel -p /plugins/plugin-4 -n -t string -s "separator" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-4/expand -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-4/expand -s true
xfconf-query -c xfce4-panel -p /plugins/plugin-4/style -n -t uint -s 0 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-5 -n -t string -s "systray" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-6 -n -t string -s "notification-plugin" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-8 -n -t string -s "power-manager-plugin" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-9 -n -t string -s "pulseaudio" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-10 -n -t string -s "clock" 2>/dev/null || true
xfconf-query -c xfce4-panel -p /plugins/plugin-10/digital-format -n -t string -s "%a %d %b · %H:%M" 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-10/digital-format -s "%a %d %b · %H:%M"
xfconf-query -c xfce4-panel -p /plugins/plugin-11 -n -t string -s "pager" 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-11 -s "pager"
xfconf-query -c xfce4-panel -p /plugins/plugin-11/rows -n -t uint -s 1 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-11/rows -s 1
xfconf-query -c xfce4-panel -p /plugins/plugin-11/miniature-view -n -t bool -s false 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-11/miniature-view -s false
xfconf-query -c xfce4-panel -p /plugins/plugin-11/workspace-scrolling -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-11/workspace-scrolling -s true
xfconf-query -c xfce4-panel -p /plugins/plugin-12 -n -t string -s "launcher" 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-12 -s "launcher"
xfconf-query -c xfce4-panel -p /plugins/plugin-12/items -n -t string -s "sakura-launcher.desktop" -a 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-12/items -t string -s "sakura-launcher.desktop" -a
xfconf-query -c xfce4-panel -p /plugins/plugin-13 -r -R 2>/dev/null || true

xfconf-query -c xfce4-panel -p /panels/panel-0/position -n -t string -s "p=6;x=0;y=0" 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-0/position -s "p=6;x=0;y=0"
xfconf-query -c xfce4-panel -p /panels/panel-0/length -n -t uint -s 100 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-0/length -s 100
xfconf-query -c xfce4-panel -p /panels/panel-0/size -n -t uint -s 36 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-0/size -s 36
xfconf-query -c xfce4-panel -p /panels/panel-0/background-style -n -t uint -s 0 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-0/background-style -s 0
xfconf-query -c xfce4-panel -p /panels/panel-0/position-locked -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-0/position-locked -s true
xfconf-query -c xfce4-panel -p /panels/panel-0/plugin-ids -n -t int -s 12 -t int -s 11 -t int -s 2 -t int -s 3 -t int -s 4 -t int -s 5 -t int -s 6 -t int -s 8 -t int -s 9 -t int -s 10 -a 2>/dev/null || \
  xfconf-query -c xfce4-panel -p /panels/panel-0/plugin-ids -t int -s 12 -t int -s 11 -t int -s 2 -t int -s 3 -t int -s 4 -t int -s 5 -t int -s 6 -t int -s 8 -t int -s 9 -t int -s 10 -a

if [ -f /usr/lib/x86_64-linux-gnu/xfce4/panel/plugins/libdocklike.so ] || [ -f /usr/lib/xfce4/panel/plugins/libdocklike.so ]; then
  xfconf-query -c xfce4-panel -p /plugins/plugin-14 -n -t string -s "docklike" 2>/dev/null || xfconf-query -c xfce4-panel -p /plugins/plugin-14 -s "docklike"
  xfconf-query -c xfce4-panel -p /panels/panel-1/position -n -t string -s "p=10;x=960;y=1020" 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/position -s "p=10;x=960;y=1020"
  xfconf-query -c xfce4-panel -p /panels/panel-1/length -n -t uint -s 1 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/length -s 1
  xfconf-query -c xfce4-panel -p /panels/panel-1/length-adjust -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/length-adjust -s true
  xfconf-query -c xfce4-panel -p /panels/panel-1/size -n -t uint -s 62 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/size -s 62
  xfconf-query -c xfce4-panel -p /panels/panel-1/nrows -n -t uint -s 1 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/nrows -s 1
  xfconf-query -c xfce4-panel -p /panels/panel-1/mode -n -t uint -s 0 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/mode -s 0
  xfconf-query -c xfce4-panel -p /panels/panel-1/autohide-behavior -n -t uint -s 2 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/autohide-behavior -s 2
  xfconf-query -c xfce4-panel -p /panels/panel-1/position-locked -n -t bool -s true 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/position-locked -s true
  xfconf-query -c xfce4-panel -p /panels/panel-1/background-style -n -t uint -s 0 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/background-style -s 0
  xfconf-query -c xfce4-panel -p /panels/panel-1/span-monitors -n -t bool -s false 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/span-monitors -s false
  xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -n -t int -s 14 -a 2>/dev/null || xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids -t int -s 14 -a
  xfconf-query -c xfce4-panel -p /panels -n -t int -s 0 -t int -s 1 -a 2>/dev/null || xfconf-query -c xfce4-panel -p /panels -t int -s 0 -t int -s 1 -a
else
  xfconf-query -c xfce4-panel -p /panels -n -t int -s 0 -a 2>/dev/null || xfconf-query -c xfce4-panel -p /panels -t int -s 0 -a
fi

# 6. Shortcuts: solo Super -> Unified Hub, Alt+Tab -> sakura-alttab, Super+Arrows -> clean XFWM4 tiling, Super+T -> Kitty, Super+Shift+S -> Flameshot!
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Alt>Tab" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Alt><Shift>Tab" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>space" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>Return" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>space" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>a" -r 2>/dev/null || true

# Remove duplicate NumPad KP_* tile entries that steal XFWM4 single-keyslot grabs for Super+Right/Up
for kp in "<Super>KP_Left" "<Super>KP_Right" "<Super>KP_Up" "<Super>KP_Down"; do
  xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/$kp" -r 2>/dev/null || true
done
for arr in "<Super>Left" "<Super>Right" "<Super>Up" "<Super>Down"; do
  xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/$arr" -r 2>/dev/null || true
done
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>Left" -n -t string -s "tile_left_key" 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>Right" -n -t string -s "tile_right_key" 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>Up" -n -t string -s "tile_up_key" 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>Down" -n -t string -s "tile_down_key" 2>/dev/null || true

xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>t" -n -t string -s "$HOME/.local/bin/kitty" 2>/dev/null || \
  xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>t" -s "$HOME/.local/bin/kitty"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>t" -n -t string -s "exo-open --launch TerminalEmulator" 2>/dev/null || \
  xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>t" -s "exo-open --launch TerminalEmulator"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>Escape" -n -t string -s "$HOME/.local/bin/sakura-launcher" 2>/dev/null || \
  xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary>Escape" -s "$HOME/.local/bin/sakura-launcher"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Shift><Super>s" -n -t string -s "flameshot gui" 2>/dev/null || \
  xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Shift><Super>s" -s "flameshot gui"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Print" -n -t string -s "flameshot gui" 2>/dev/null || \
  xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Print" -s "flameshot gui"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Shift>Print" -n -t string -s "flameshot gui" 2>/dev/null || \
  xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Shift>Print" -s "flameshot gui"

xfce4-panel -r >/dev/null 2>&1 &
