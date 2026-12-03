#!/bin/sh
# Install the MangoWM config snapshot with backups.
set -eu

src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
bin="$HOME/.local/bin"
stamp=$(date +%Y%m%d-%H%M%S)
backup="$data/backups/mangowm-$stamp"

mkdir -p "$backup" "$config" "$bin"

for dir in mango mangobar fuzzel rofi; do
    [ -d "$src/$dir" ] || continue
    if [ -e "$config/$dir" ]; then
        cp -a "$config/$dir" "$backup/$dir"
    fi
    mkdir -p "$config/$dir"
    cp -a "$src/$dir/." "$config/$dir/"
done

if [ -d "$src/bin" ]; then
    mkdir -p "$backup/bin"
    for file in "$src"/bin/*; do
        name=$(basename "$file")
        if [ -e "$bin/$name" ]; then
            cp -a "$bin/$name" "$backup/bin/$name"
        fi
        cp -a "$file" "$bin/$name"
    done
    chmod +x "$bin/shell-switch" "$bin/shell-cmd" "$bin/wallpaper-gui" "$bin/wallpaper-picker" 2>/dev/null || true
fi

setter="$src/quickshell/island/scripts/wallpaper-set.sh"
if [ -f "$setter" ]; then
    target="$config/quickshell/island/scripts"
    mkdir -p "$backup/quickshell/island/scripts" "$target"
    if [ -e "$target/wallpaper-set.sh" ]; then
        cp -a "$target/wallpaper-set.sh" "$backup/quickshell/island/scripts/wallpaper-set.sh"
    fi
    cp -a "$setter" "$target/wallpaper-set.sh"
    chmod +x "$target/wallpaper-set.sh"
fi

chmod +x "$config/mangobar/power-menu.sh" 2>/dev/null || true

missing=
for cmd in mango mangobar fuzzel awww mpvpaper ffmpeg jq grim slurp; do
    command -v "$cmd" >/dev/null 2>&1 || missing="$missing $cmd"
done
if [ -n "$missing" ]; then
    echo "Missing commands:$missing" >&2
fi

echo "Backup: $backup"
echo "Installed. Reload with: mmsg dispatch reload_config"
