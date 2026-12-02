#!/bin/sh
# Waybar power menu for OpenRC/elogind (no systemctl on this box).
choice=$(printf '%s\n' "Cancel" "Suspend" "Log out" "Reboot" "Shutdown" \
    | fuzzel --dmenu --prompt "Power: " --lines 5 --width 18) || exit 0

case "$choice" in
    Suspend)   exec loginctl suspend ;;
    "Log out") exec loginctl terminate-session "$XDG_SESSION_ID" ;;
    Reboot)    exec loginctl reboot ;;
    Shutdown)  exec loginctl poweroff ;;
    *)         exit 0 ;;
esac
