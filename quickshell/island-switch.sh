#!/bin/sh
# Switch Island to the version staged in ~/.config/quickshell/island-next
# (macOS System Settings, Control Centre, Window/Go/Help menus).
# Run when you're not in a game: it restarts the shell and reloads Hyprland.
#   Undo:  ~/.config/quickshell/island-switch.sh --undo
set -e
Q="$HOME/.config/quickshell"; H="$HOME/.config/hypr"
GOOD="$Q/island.bak-2026-11-14-macos"          # the version running before this switch

if [ "$1" = "--undo" ]; then
  [ -d "$GOOD" ] || { echo "no backup at $GOOD"; exit 1; }
  qs kill -c island >/dev/null 2>&1 || true
  rm -rf "$Q/island"; cp -a "$GOOD" "$Q/island"
  [ -f "$H/island.lua.before-switch" ] && cp "$H/island.lua.before-switch" "$H/island.lua"
  hyprctl reload >/dev/null; setsid -f qs -c island -n -d >/dev/null 2>&1
  echo "restored the previous Island"; exit 0
fi

[ -d "$Q/island-next" ] || { echo "no island-next to switch to"; exit 1; }
qs kill -c island >/dev/null 2>&1 || true
rm -rf "$Q/island"; mv "$Q/island-next" "$Q/island"

cp "$H/island.lua" "$H/island.lua.before-switch"
# The menu bar and dock resize when a menu opens; Hyprland's layer animation made the whole
# bar animate on close. Turn it off for those two surfaces.
grep -q 'island-bar-noanim' "$H/island.lua" || cat >> "$H/island.lua" <<'EOF'

-- ── No layer animation for the menu bar and dock (they resize when menus open) ──
hl.layer_rule({ name = "island-bar-noanim", match = { namespace = "island-bar" }, no_anim = true })
hl.layer_rule({ name = "island-dock-noanim", match = { namespace = "island-dock" }, no_anim = true })
EOF

hyprctl reload >/dev/null
setsid -f qs -c island -n -d >/dev/null 2>&1
echo "switched; undo with: $0 --undo"
