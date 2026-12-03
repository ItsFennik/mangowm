# CachyOS install

This installs the MangoWM desktop from this repo on CachyOS.

## What it uses

- CachyOS and Arch repos for `mangowm`, `awww`, `quickshell`, `noctalia`,
  `rofi` 2.1.x, `mpvpaper`, `librewolf`, `brave-bin`, `vesktop-bin`,
  `heroic-games-launcher-bin`, SDDM, and the rest in `packages.txt`
- AUR for `mangobar-git` only
- `themes/` for adw-gtk3, MacTahoe, WhiteSur, and BreezeX, because those are
  not all available in the CachyOS repos

`install.sh` checks every package with `pacman -Si`. Anything missing from the
configured repos is skipped with a warning instead of aborting the install.

## Steps

1. Install CachyOS normally. Choose the NVIDIA driver option if this machine
   needs it.
2. Get the repo to `~/mangowm`. From the Ventoy drive:

   ```sh
   mkdir -p ~/mangowm
   tar -xf /run/media/$USER/Ventoy/mangowm-cachyos.tar -C ~/mangowm
   ```

   Or clone it:

   ```sh
   git clone git@github.com:ItsFennik/mangowm.git ~/mangowm
   ```

3. Run the installer as your user:

   ```sh
   cd ~/mangowm
   ./cachyos/install.sh
   ```

4. Reboot and choose Mango at SDDM.

## What the installer changes

- Runs `pacman -Syu` and installs `base-devel` and `git`
- Installs the repo packages from `packages.txt`
- Builds and installs `mangobar-git` with `makepkg`
- Copies `mango`, `mangobar`, `rofi`, `fuzzel`, `quickshell`, `home/.config`,
  `home/.local/bin`, the shell dotfiles, and the desktop entries into `$HOME`
- Backs up replaced files to
  `~/.local/share/backups/mangowm-cachyos-<timestamp>`
- Installs the themes into `~/.local/share/icons` and
  `~/.local/share/themes`
- Links `~/Pictures/Wallpapers`, `Wallpapers-not-solo`, and
  `Wallpapers-nsfw` to the repo
- Rewrites `/home/larry` paths to the current `$HOME`
- Disables the Gentoo-only `island-audio-start` line, because CachyOS manages
  PipeWire through systemd
- Sets `/usr/bin/zsh` as the login shell
- Enables SDDM, NetworkManager, Bluetooth, and the PipeWire user sockets

## Troubleshooting

If Mango does not appear in SDDM, check that the package installed its session
file:

```sh
cat /usr/share/wayland-sessions/mango.desktop
```

If the config fails to start after a Mango update, run:

```sh
mango -p
```

The config was written against 0.18.6 and CachyOS currently ships 0.19.x.

If `mangobar` is missing:

```sh
cd ~/mangowm
git clone https://aur.archlinux.org/mangobar-git.git /tmp/mangobar-git
cd /tmp/mangobar-git
makepkg -si
```

The wallpaper picker reads `~/.config/island/settings.json`. If the wallpapers
do not show, confirm the symlinks:

```sh
ls -l ~/Pictures/Wallpapers
```
