#!/usr/bin/env bash
# Install the MangoWM dotfiles on CachyOS.
#
# Run as your normal user, not root:
#   ./cachyos/install.sh
#
# Packages come from the configured CachyOS/Arch repos. mangobar-git is the
# only AUR build. Themes are copied from themes/ because adw-gtk3, MacTahoe,
# WhiteSur and BreezeX are not all packaged in the CachyOS repos.

set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
home=${HOME:?}
user=$(id -un)
target="$home/mangowm"
backup="$home/.local/share/backups/mangowm-cachyos-$(date +%Y%m%d-%H%M%S)"

say() { printf '\n==> %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

[ -f /etc/arch-release ] || die "This script is for CachyOS/Arch."
[ "$(id -u)" -ne 0 ] || die "Run as your user, not root."
command -v pacman >/dev/null 2>&1 || die "pacman not found."

export PATH="$home/.local/bin:$PATH"

if [ "$repo" != "$target" ]; then
  say "Copying the checkout to $target"
  mkdir -p "$target"
  tar -C "$repo" --exclude=.git -cf - . | tar -C "$target" -xf -
  repo=$target
fi

backup_item() {
  local path=$1 rel=${1#"$home"/}
  if [ -e "$path" ] || [ -L "$path" ]; then
    mkdir -p "$backup/$(dirname "$rel")"
    cp -a "$path" "$backup/$rel"
  fi
}

install_tree() {
  local src=$1 dst=$2
  [ -e "$src" ] || return 0
  backup_item "$dst"
  rm -rf "$dst"
  mkdir -p "$(dirname "$dst")"
  cp -a "$src" "$dst"
}

install_file() {
  local src=$1 dst=$2
  [ -e "$src" ] || return 0
  backup_item "$dst"
  mkdir -p "$(dirname "$dst")"
  cp -a "$src" "$dst"
}

say "Updating package databases"
sudo pacman -Syu --noconfirm
sudo pacman -S --needed --noconfirm base-devel git

say "Installing packages from CachyOS/Arch repos"
available=()
missing=()
while IFS= read -r pkg; do
  case "$pkg" in
    ""|\#*) continue ;;
  esac
  if pacman -Si "$pkg" >/dev/null 2>&1; then
    available+=("$pkg")
  else
    missing+=("$pkg")
  fi
done <"$repo/cachyos/packages.txt"

if ((${#available[@]})); then
  sudo pacman -S --needed --noconfirm "${available[@]}"
fi
if ((${#missing[@]})); then
  warn "Not in the configured pacman repos, skipped: ${missing[*]}"
fi

if ! command -v mangobar >/dev/null 2>&1; then
  say "Building mangobar-git from the AUR"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  git clone --depth 1 https://aur.archlinux.org/mangobar-git.git "$tmp/mangobar-git"
  (cd "$tmp/mangobar-git" && makepkg -si --noconfirm)
  rm -rf "$tmp"
  trap - EXIT
fi

say "Installing dotfiles (backup: $backup)"
for name in mango mangobar rofi fuzzel quickshell; do
  install_tree "$repo/$name" "$home/.config/$name"
done

for src in "$repo"/home/.config/*; do
  [ -e "$src" ] || continue
  install_tree "$src" "$home/.config/$(basename "$src")"
done

for src in "$repo"/bin/* "$repo"/home/.local/bin/*; do
  [ -e "$src" ] || continue
  install_file "$src" "$home/.local/bin/$(basename "$src")"
done

for src in "$repo"/home/.local/share/applications/*; do
  [ -e "$src" ] || continue
  install_file "$src" "$home/.local/share/applications/$(basename "$src")"
done

for file in .zshrc .zshenv .zprofile .bashrc .bash_profile; do
  install_file "$repo/home/$file" "$home/$file"
done

say "Installing themes"
for src in "$repo"/themes/icons/*; do
  [ -d "$src" ] || continue
  install_tree "$src" "$home/.local/share/icons/$(basename "$src")"
done
for src in "$repo"/themes/gtk/*; do
  [ -d "$src" ] || continue
  install_tree "$src" "$home/.local/share/themes/$(basename "$src")"
done

say "Installing SDDM theme"
if [ -d "$repo/sddm/island" ]; then
  sudo rm -rf /usr/share/sddm/themes/island
  sudo cp -a "$repo/sddm/island" /usr/share/sddm/themes/island
  sudo chown -R root:root /usr/share/sddm/themes/island
  sudo chmod -R u+rwX,go+rX,go-w /usr/share/sddm/themes/island
  sudo install -d -m 755 /etc/sddm.conf.d
  printf '%s\n' \
    '[Theme]' \
    'Current=island' \
    'CursorTheme=Breeze_Light' \
    'CursorSize=24' \
    'Font=JetBrainsMono Nerd Font Propo' \
    '' \
    '[General]' \
    'Numlock=on' |
    sudo tee /etc/sddm.conf.d/10-island.conf >/dev/null
fi

say "Linking wallpapers"
mkdir -p "$home/Pictures"
link_wallpapers() {
  local src=$1 dst=$2
  [ -d "$src" ] || return 0
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    backup_item "$dst"
    rm -rf "$dst"
  fi
  ln -sfn "$src" "$dst"
}
link_wallpapers "$repo/wallpapers/main" "$home/Pictures/Wallpapers"
link_wallpapers "$repo/wallpapers/not-solo" "$home/Pictures/Wallpapers-not-solo"
link_wallpapers "$repo/wallpapers/nsfw" "$home/Pictures/Wallpapers-nsfw"

say "Fixing paths and permissions"
# grep -Z emits NUL-delimited names, so this loop also works on bash 5.3 where
# `read -d ''` returns failure at EOF with only newline-separated input.
dotfile_paths=(
  "$home/.config/mango"
  "$home/.config/mangobar"
  "$home/.local/bin"
  "$home/.local/share/applications"
)
for src in "$repo"/home/.config/*; do
  dotfile_paths+=("$home/.config/$(basename "$src")")
done

while IFS= read -r -d '' file; do
  sed -i "s#/home/larry#$home#g" "$file"
done < <(grep -rIlZ '/home/larry' "${dotfile_paths[@]}" 2>/dev/null)

# Paths can also live in symlinks rather than file contents.
while IFS= read -r -d '' link; do
  target=$(readlink "$link")
  new_target="$home${target#/home/larry}"
  if [ -e "$new_target" ] || [ -L "$new_target" ]; then
    ln -sfn "$new_target" "$link"
  fi
done < <(find "${dotfile_paths[@]}" -type l -lname '/home/larry/*' -print0 2>/dev/null)

# The snapshot's GTK4 gtk.css points at an Island theme that is not shipped.
gtk4_css="$home/.config/gtk-4.0/gtk.css"
if [ -L "$gtk4_css" ] && [ ! -e "$gtk4_css" ] && [ -f "$gtk4_css.pre-island" ]; then
  rm -f "$gtk4_css"
  cp -a "$gtk4_css.pre-island" "$gtk4_css"
fi

# CachyOS manages PipeWire through systemd. The Gentoo workaround would start a
# second copy, so leave it disabled here.
island_conf="$home/.config/mango/modules/island.conf"
if [ -f "$island_conf" ]; then
  sed -i 's#^exec_once=.*island-audio-start.*#\# disabled on CachyOS: PipeWire is managed by systemd#' "$island_conf"
fi

find "$home/.local/bin" "$home/.config/mango/scripts" -type f \
  \( -name "*.sh" -o -name "*.py" \) -exec chmod +x {} + 2>/dev/null || true
chmod +x "$home/.local/bin/"* 2>/dev/null || true
chmod +x "$home/.config/mango/scripts/"* 2>/dev/null || true
chmod +x "$home/.config/quickshell/island/scripts/wallpaper-set.sh" 2>/dev/null || true

if [ -f "$home/.config/nyfetch/nyfetch.sh" ]; then
  ln -sfn "$home/.config/nyfetch/nyfetch.sh" "$home/.local/bin/nyfetch"
  chmod +x "$home/.local/bin/nyfetch" 2>/dev/null || true
fi

if [ "$(getent passwd "$user" | cut -d: -f7)" != "/usr/bin/zsh" ]; then
  say "Setting zsh as the login shell"
  sudo usermod -s /usr/bin/zsh "$user"
fi

say "Enabling services"
sudo systemctl enable sddm.service 2>/dev/null || true
sudo systemctl enable --now NetworkManager.service 2>/dev/null || true
sudo systemctl enable --now bluetooth.service 2>/dev/null || true
systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service 2>/dev/null || true

if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  for dir in "$home"/.local/share/icons/*; do
    [ -d "$dir" ] || continue
    gtk-update-icon-cache -f -t "$dir" >/dev/null 2>&1 || true
  done
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$home/.local/share/applications" >/dev/null 2>&1 || true
fi

cat <<EOF

Done. Backups are in:
  $backup

Log out, pick Mango at the SDDM login screen, then use:
  Super+D  launcher
  Super+W  wallpaper picker

If a Mango option was renamed in 0.19.x, run:
  mango -p

EOF
