# MangoWM desktop

My MangoWM desktop: the compositor config, mangobar, rofi/fuzzel, helper
scripts, the rest of my dotfiles, and the full wallpaper library.

This repository is private because `wallpapers/nsfw` contains adult material.
Keep it private.

## Layout

| Path | What it is |
| --- | --- |
| `config.nix` | NixOS system configuration |
| `flake.nix` | Flake inputs and the `larry` NixOS configuration |
| `home.nix` | Home Manager config: symlinks dotfiles and wallpapers |
| `mango/` | MangoWM config |
| `mangobar/` | mangobar config and power menu |
| `rofi/` | rofi launcher and power menu theme |
| `fuzzel/` | fuzzel screen-share chooser |
| `home/.config/dwl/` | dwl session startup hook (portals, refresh rates, bar, wallpaper) |
| `home/.config/xdg-desktop-portal/` | Mango and dwl screen-share portal backends |
| `quickshell/` | Island wallpaper setter script and palettes |
| `bin/` | shell-switch, shell-cmd, wallpaper-gui, wallpaper-picker |
| `home/` | The rest of the dotfiles: zsh, foot, kitty, nvim, btop, cava, fastfetch, GTK, Noctalia, Island settings, local scripts |
| `themes/` | adw-gtk3, MacTahoe, WhiteSur and BreezeX themes used by the dotfiles |
| `sddm/` | Archived Island SDDM theme (Ly is used now) |
| `wayland-sessions/` | dwl session entry for Ly/SDDM |
| `wallpapers/main/` | The themed wallpaper set used by the picker |
| `wallpapers/not-solo/` | Wallpapers without a solo subject |
| `wallpapers/nsfw/` | Adult wallpapers, private |
| `cachyos/` | CachyOS package list and installer |
| `install.sh` | Gentoo installer for the Mango config and scripts |

## CachyOS install

CachyOS uses its normal repos for almost everything. Only `mangobar-git` is
built from the AUR. Themes that are not packaged in the CachyOS repos come
from `themes/`.

Install CachyOS first, including the NVIDIA option if needed. Then get the
repo to `~/mangowm`:

```sh
# from the Ventoy drive
mkdir -p ~/mangowm
tar -xf /run/media/$USER/Ventoy/mangowm-cachyos.tar -C ~/mangowm

# or from GitHub
git clone git@github.com:ItsFennik/mangowm.git ~/mangowm
```

Run the installer as your user, not root:

```sh
cd ~/mangowm
./cachyos/install.sh
```

It updates the package database, installs what the configured CachyOS/Arch
repos provide, builds `mangobar-git` from the AUR, copies the dotfiles with a
backup under `~/.local/share/backups/mangowm-cachyos-*`, links the wallpaper
folders, installs the GTK theme and the dwl Wayland session, sets zsh as the
login shell, and enables Ly, NetworkManager, and Bluetooth.

Reboot and pick Mango or dwl at the Ly login screen. To switch the current
machine from SDDM to Ly without reinstalling everything:

```sh
bash cachyos/switch-to-ly.sh
```

CachyOS packages the important pieces: `mangowm` 0.19.x, `awww`,
`quickshell`, `noctalia`, `rofi` 2.1.x, `mpvpaper`, `librewolf`, `brave-bin`,
`vesktop-bin`, and `heroic-games-launcher-bin`. The installer checks every
name with `pacman -Si` and skips anything that is not available in the
configured repos.

## NixOS install (optional)

Clone the repo to `~/mangowm`. `home.nix` uses that path for the writable
dotfile symlinks.

```sh
git clone git@github.com:ItsFennik/mangowm.git ~/mangowm
cd ~/mangowm
```

On a fresh install, generate the hardware file and put it next to
`config.nix`:

```sh
sudo nixos-generate-config --root /mnt
cp /mnt/etc/nixos/hardware-configuration.nix ~/mangowm/
sudo nixos-install --flake ~/mangowm#larry
```

On an existing NixOS install:

```sh
cd ~/mangowm
sudo nixos-rebuild switch --flake .#larry
```

Home Manager is wired into the flake, so there is no separate
`home-manager switch` step.

Review these before the first rebuild:

- `networking.hostName`, time zone, and locale in `config.nix`
- `boot.loader.systemd-boot` if the machine still boots with GRUB
- `hardware.nvidia` if the GPU is not an RTX 4060
- the `larry` username and home path in `config.nix`, `flake.nix`, and `home.nix`

The MangoWM config was written against 0.18.6. nixpkgs unstable currently
ships 0.19.x, so run `mango -p` after the first switch and adjust any option
that was renamed. `flake.lock` pins the exact nixpkgs, Home Manager, mangobar,
and Noctalia revisions used during testing.

The checkout is about 4.9 GB because of the wallpapers and themes, so the
first clone takes a while.

`mango` comes from nixpkgs. `mangobar` and `noctalia` come from their flakes.
`home.nix` symlinks `~/Pictures/Wallpapers` and the two other wallpaper
folders to this checkout.

## Wallpapers

`wallpapers/main` is the folder the wallpaper GUI reads by default. The
`home.nix` symlinks make the repo checkout look like the old layout:

```text
~/Pictures/Wallpapers           -> ~/mangowm/wallpapers/main
~/Pictures/Wallpapers-not-solo  -> ~/mangowm/wallpapers/not-solo
~/Pictures/Wallpapers-nsfw      -> ~/mangowm/wallpapers/nsfw
```

The picker still reads `wallDir` from `~/.config/island/settings.json`.

## Gentoo install

```sh
./install.sh
```

The installer backs up the current `mango`, `mangobar`, `fuzzel`, `rofi`, and
bin scripts to `~/.local/share/backups/mangowm-<timestamp>`. It installs the
compositor config and scripts only. The `home/` and `wallpapers/` trees are
used by the NixOS Home Manager config.

Then reload MangoWM:

```sh
mmsg dispatch reload_config
```

## Dependencies

- `mango` / MangoWM
- `mangobar` (`mangowm/mangobar`)
- `rofi` for the launcher, power menu, and shell-switch menu
- `fuzzel` optional, only for the screen-share portal chooser
- `awww`, `mpvpaper`, `ffmpeg` for images and video wallpapers
- `jq`, `grim`, `slurp`, `wl-clipboard`, `cliphist`
- Python 3 with GTK4 and GdkPixbuf for `wallpaper-gui`
- A Nerd Font for the bar and fuzzel icons

## Keybinds and behavior

- `Super+D` / `Super+A`: rofi launcher, MangoBar-rofi theme
- `Super+W`: wallpaper GUI, grouped by theme folder
- `Super+Ctrl+Shift+S`: `shell-switch` menu
- Video wallpapers are played with `mpvpaper`; images use `awww`
- The wallpaper GUI reads `wallDir` and `videoDir` from
  `~/.config/island/settings.json`, with `WALLPAPER_DIR` and
  `WALLPAPER_VIDEO_DIR` as overrides

## Notes

- The snapshot uses `/home/larry` in a few absolute paths. Change those for
  another user or machine.
- `theme.conf`, `settings.conf`, and `shell-mode.conf` are generated files
  from Island, Noctalia, and `shell-switch`; the copies here are a snapshot and
  may be rewritten by those tools.
- No browser profiles, cookies, SSH keys, GPG keys, or API keys are included.

## Credits

The bar layout and visual style are adapted from **Zei**'s MangoWM rice:

**https://github.com/Zeibytes/MangoWM**

All credit for the original mangobar design goes to Zei. This repo records the
local changes on top of that base.

Built on:

- **MangoWM**: https://github.com/DreamMaoMao/mango
- **mangobar**: https://github.com/mangowm/mangobar
- **fuzzel**: https://codeberg.org/dnkl/fuzzel
- **Island / Quickshell wallpaper setter**: the current Kiroshi setup
