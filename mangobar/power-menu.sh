#!/bin/sh
# MangoBar rofi power menu for OpenRC/elogind (no systemctl on this box).
choice=$(printf '%s\0icon\x1f%s\n' \
    "Cancel" "process-stop" \
    "Suspend" "system-suspend" \
    "Log out" "system-log-out" \
    "Reboot" "system-reboot" \
    "Shutdown" "system-shutdown" \
    | rofi -dmenu -show-icons -monitor DP-1 -theme "$HOME/.config/rofi/themes/mangobar.rasi" -p "Power" -l 5 2>/dev/null) || exit 0

case "$choice" in
    Suspend)   exec loginctl suspend ;;
    "Log out") exec loginctl terminate-session "$XDG_SESSION_ID" ;;
    Reboot)    exec loginctl reboot ;;
    Shutdown)  exec loginctl poweroff ;;
    *)         exit 0 ;;
esac
