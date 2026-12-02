#!/usr/bin/env bash
# Cleanly stops Midnight Sakura daemons, removes installed files, and restores XFCE defaults.
set -euo pipefail

echo "Stopping Midnight Sakura daemons..."
systemctl --user stop sakura-ui.service sakura-hud.service sakura-petals.service sakura-alttab.service sakura-picom.service 2>/dev/null || true
pkill -u "$USER" -f '^/usr/bin/python3 .*/sakura-ui-daemon' 2>/dev/null || true
pkill -x sakura-alttab 2>/dev/null || true
pkill -x sakura-petals 2>/dev/null || true
pkill -x picom 2>/dev/null || true

rm -f "$HOME/.config/fontconfig/conf.d/10-midnight-sakura-emoji.conf"
rm -f "$HOME/.config/autostart/"{picom.desktop,sakura-ui.desktop,sakura-hud.desktop,sakura-alttab.desktop,sakura-petals.desktop}
rm -f "$HOME/.local/share/applications/"{sakura-launcher.desktop,sakura-fx-toggle.desktop,btop.desktop,kitty.desktop}
rm -f "$HOME/.local/bin/"{sakura-petals,sakura-petals.c,sakura-alttab,sakura-alttab.c,sakura-toggle,sakura-toggle.c,sakura-ui-daemon,sakura-hud,sakura-launcher,sakura-control,sakura-fx-ctl,sakura-showcase}
rm -rf "$HOME/.local/share/themes/Midnight-Sakura" "$HOME/.local/share/icons/Papirus-Sakura-Dark" "$HOME/.local/share/sakura" "$HOME/.cache/sakura"

if [ -f "$HOME/.bashrc" ]; then
  sed -i '/# >>> midnight-sakura >>>/,/# <<< midnight-sakura <<</d' "$HOME/.bashrc"
fi

if [ -n "${DISPLAY:-}" ]; then
  xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Alt>Tab" -n -t string -s "cycle_windows_key" 2>/dev/null || \
    xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Alt>Tab" -s "cycle_windows_key" 2>/dev/null || true
  xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Alt><Shift>Tab" -n -t string -s "cycle_reverse_windows_key" 2>/dev/null || \
    xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Alt><Shift>Tab" -s "cycle_reverse_windows_key" 2>/dev/null || true
  xfconf-query -c xfwm4 -p /general/theme -s "Default" 2>/dev/null || true
  xfconf-query -c xfwm4 -p /general/use_compositing -s true 2>/dev/null || true
  xfconf-query -c xsettings -p /Net/ThemeName -s "Greybird" 2>/dev/null || true
  xfconf-query -c xsettings -p /Net/IconThemeName -s "elementary-xfce-dark" 2>/dev/null || true
  xfce4-panel -r >/dev/null 2>&1 &
fi

echo "Midnight Sakura removed cleanly. Any backed-up configs remain in ~/.local/state/midnight-sakura-backup-*"
