#!/usr/bin/env bash
# Switch this machine from SDDM to Ly and install the local dwl session.
#
# Run as your normal user; sudo is used for system files:
#   bash ~/mangowm/cachyos/switch-to-ly.sh
#
# The local dwl checkout defaults to ~/Projects/dwl. Override with DWL_DIR.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
home=${HOME:?}
dwl_dir=${DWL_DIR:-$home/Projects/dwl}
ly_unit=${LY_UNIT:-ly@tty1.service}
session_src="$repo/wayland-sessions/dwl.desktop"

say() { printf '\n==> %s\n' "$*"; }

[ -x "$dwl_dir/dwl" ] || {
    printf 'error: %s not found; build dwl first or set DWL_DIR\n' "$dwl_dir/dwl" >&2
    exit 1
}
[ -x "$dwl_dir/dwl-session" ] || {
    printf 'error: %s not found\n' "$dwl_dir/dwl-session" >&2
    exit 1
}
[ -f "$session_src" ] || {
    printf 'error: %s not found\n' "$session_src" >&2
    exit 1
}

say "Installing Ly"
sudo pacman -S --needed --noconfirm ly

say "Installing the local dwl build"
sudo install -d -m 755 /usr/local/bin
sudo ln -sfn "$dwl_dir/dwl" /usr/local/bin/dwl
sudo ln -sfn "$dwl_dir/dwl-session" /usr/local/bin/dwl-session

say "Installing the dwl Wayland session"
sudo install -Dm644 "$session_src" /usr/share/wayland-sessions/dwl.desktop

say "Switching SDDM -> Ly"
sudo systemctl disable --now sddm.service 2>/dev/null || true
sudo systemctl reset-failed "$ly_unit" 2>/dev/null || true
sudo systemctl enable "$ly_unit"

cat <<EOF

Done. Reboot and pick "dwl" at the Ly greeter on ${ly_unit#ly@}.

To try Ly now without rebooting, start a second instance on tty2:
  sudo systemctl start ly@tty2.service
Then press Ctrl+Alt+F2 and pick "dwl".

Ly's config is /etc/ly/config.ini. The default save = true already remembers
the last chosen session. SDDM is still installed as a fallback; remove it with:
  sudo pacman -Rns sddm
EOF
