# MangoWM config

A snapshot of my current MangoWM desktop: the compositor config, mangobar,
fuzzel, and the wallpaper browser.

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

## What is here

| Path | Installs to |
| --- | --- |
| `mango/` | `~/.config/mango/` |
| `mangobar/` | `~/.config/mangobar/` |
| `fuzzel/` | `~/.config/fuzzel/` |
| `rofi/` | `~/.config/rofi/` |
| `bin/shell-switch`, `shell-cmd` | `~/.local/bin/` |
| `bin/wallpaper-gui`, `wallpaper-picker` | `~/.local/bin/` |
| `quickshell/island/scripts/wallpaper-set.sh` | `~/.config/quickshell/island/scripts/` |

The bar is mangobar, launched by `shell-switch --autostart` from Mango's
startup config. `shell-choice` is set to `mangobar`.

## Install

```sh
./install.sh
```

The installer backs up the current `mango`, `mangobar`, `fuzzel`, and bin
scripts to `~/.local/share/backups/mangowm-<timestamp>` first.

Then restart MangoWM or reload it:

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
- No Roblox/Nightcap credentials or caches are included.
