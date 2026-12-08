#!/bin/sh
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin"
# Session bus and Secret Service keyring for GUI apps (ZapFast, etc.)
if [ -z "$DBUS_SESSION_BUS_ADDRESS" ]; then
  eval "$(dbus-launch --sh-syntax --exit-with-session)"
fi
if [ -z "$XDG_RUNTIME_DIR" ] && [ -d "/run/user/$(id -u)" ]; then
  export XDG_RUNTIME_DIR="/run/user/$(id -u)"
fi
eval "$(gnome-keyring-daemon --start --components=secrets)"
xrandr --output DP-0 --mode 2560x1440 --rate 74.97 --left-of DP-2 --output DP-2 --mode 2560x1440 --rate 74.97
# BLE proximity watcher: on phone detect, start X if not running, else log
if [ -x "$HOME/.local/bin/ble-watch" ]; then
  BLE_ON_DETECT="$HOME/.local/bin/ble-startx" "$HOME/.local/bin/ble-watch" >>"$HOME/.local/share/ble-unlock/ble-watch.out" 2>&1 &
fi
# XFCE desktop: reached via `desktop` or `SESSION=xfce startx`
if [ "${SESSION:-dwm}" = xfce ]; then
	exec startxfce4
fi
exec "$HOME/.local/bin/dwm-session-run"
