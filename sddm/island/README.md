# Island SDDM theme

Dark, two-monitor login theme for the Mango / Noctalia desktop.

Based on [sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme)
by Keyitdev (GPL-3.0-or-later), with layout and colour changes for this setup.

Install with `cachyos/install.sh`, or manually:

```sh
sudo cp -a sddm/island /usr/share/sddm/themes/island
sudo install -d /etc/sddm.conf.d
printf '[Theme]\nCurrent=island\nCursorTheme=Breeze_Light\nCursorSize=24\n' |
  sudo tee /etc/sddm.conf.d/10-island.conf
```
