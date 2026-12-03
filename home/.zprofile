# User-local tools should win in login shells and GUI sessions too, not just
# interactive shells where .zshrc runs.
export PATH="$HOME/.local/bin:$PATH"

# OpenCode leaves its background-service registration behind when the previous
# boot did not shut it down cleanly.  The client then waits 5 s on every first
# launch before starting a replacement, so drop the dead registration at login.
[ -x "$HOME/.local/bin/opencode-clean-stale" ] && "$HOME/.local/bin/opencode-clean-stale"

# Start MangoWM on tty1 when no display manager starts the session.
# SDDM's wayland-session also sources .zprofile, so require a bare TTY login.
if [ "$(tty)" = "/dev/tty1" ] && [ "${XDG_SESSION_TYPE:-tty}" = "tty" ] \
   && [ -z "${WAYLAND_DISPLAY:-}" ] && [ -z "${XDG_SESSION_DESKTOP:-}" ] \
   && [ -z "${SSH_CONNECTION:-}" ]; then
  export XDG_SESSION_TYPE=wayland
  export XDG_CURRENT_DESKTOP=mango
  export XDG_SESSION_DESKTOP=mango:wlroots
  export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
  dbus-run-session mango
  echo "MangoWM exited. Starting a shell; run 'mango' to retry." >&2
  exec zsh -i
fi
