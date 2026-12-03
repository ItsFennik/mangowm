# The Mango session bus is autolaunched under /tmp and linked into the
# standard per-user path by mango/scripts/session-env.sh. Export it so
# Flatpak and GLib apps started from a terminal get the same bus.
_island_bus="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus"
if [ -S "$_island_bus" ]; then
  export DBUS_SESSION_BUS_ADDRESS="unix:path=$_island_bus"
fi
unset _island_bus

# Default terminal: foot (the frosted-glass one)
export TERMINAL=foot
