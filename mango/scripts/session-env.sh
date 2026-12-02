#!/bin/sh
# PAM/elogind may export a session bus address with no daemon listening on it
# (SteamRT then fails with "Can't find session bus"). Start one at that path.
case "${DBUS_SESSION_BUS_ADDRESS:-}" in
  unix:path=*)
    sock=${DBUS_SESSION_BUS_ADDRESS#unix:path=}
    sock=${sock%%,*}
    if [ ! -S "$sock" ]; then
      dbus-daemon --session --address="unix:path=$sock" --fork >/dev/null 2>&1 || true
    fi
    ;;
esac

# Give D-Bus-activated services this session's environment. Restart the portal only
# when a systemd user manager exists; Mango here runs without systemd.
export TERMINAL=foot

dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP TERMINAL \
  XDG_SESSION_DESKTOP XDG_SESSION_TYPE QT_QPA_PLATFORMTHEME QT_STYLE_OVERRIDE 2>/dev/null || true

# GLib apps (Noctalia, Flatpak helpers) look for the bus at $XDG_RUNTIME_DIR/bus.
# This session's bus is autolaunched under /tmp; link it into the standard path.
runtime="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ ! -S "$runtime/bus" ]; then
  for f in "$HOME"/.dbus/session-bus/*; do
    [ -r "$f" ] || continue
    addr=$(sed -n "s/^DBUS_SESSION_BUS_ADDRESS='\(.*\)'$/\1/p" "$f" 2>/dev/null | tail -n1)
    case $addr in
      unix:path=*)
        sock=${addr#unix:path=}
        sock=${sock%%,*}
        [ -S "$sock" ] || continue
        rm -f "$runtime/bus"
        ln -s "$sock" "$runtime/bus" 2>/dev/null || true
        break
        ;;
    esac
  done
fi

if [ -d /run/systemd/system ] && command -v systemctl >/dev/null 2>&1; then
  systemctl --user stop xdg-desktop-portal-hyprland 2>/dev/null || true
  systemctl --user restart xdg-desktop-portal 2>/dev/null || true
fi
