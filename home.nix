# Home Manager configuration for the MangoWM desktop.
#
# The repo is expected at ~/mangowm. Change `repo` below if you clone it
# somewhere else.

{ config, pkgs, lib, ... }:

let
  repo = "${config.home.homeDirectory}/mangowm";

  # Keep the checkout writable so Mango, shell-switch, Island, and Noctalia can
  # rewrite their generated files instead of writing into the Nix store.
  out = path: config.lib.file.mkOutOfStoreSymlink path;

  configDirs = [
    "btop"
    "cava"
    "dwl"
    "fastfetch"
    "foot"
    "ghostty"
    "gtk-3.0"
    "gtk-4.0"
    "herdr"
    "island"
    "kitty"
    "Kvantum"
    "noctalia"
    "nvim"
    "nyfetch"
    "qt5ct"
    "qt6ct"
    "QtProject.conf"
    "starship.toml"
    "kiroshi.zsh"
    "mimeapps.list"
    "xdg-desktop-portal"
    "xdg-terminals.list"
  ];

  binScripts = [
    "shell-cmd"
    "shell-switch"
    "wallpaper-gui"
    "wallpaper-picker"
  ];

  extraScripts = [
    "ff"
    "foot-glass"
    "helium"
    "island-audio-start"
    "island-shell-start"
    "librewolf-bin"
    "opencode-clean"
    "opencode-clean-stale"
    "opencode-tidy"
    "shell-kill"
    "vivaldi"
  ];

  desktopFiles = [
    "app.fluxer.FluxerDesktopCanary.desktop"
    "epic-games-launcher.desktop"
    "fluxer-canary.desktop"
    "herdr-app.desktop"
    "island-notes.desktop"
    "Left 4 Dead 2.desktop"
    "OPERATOR.desktop"
    "Ready or Not.desktop"
    "shell-switch.desktop"
    "THE FINALS.desktop"
  ];
in
{
  home.username = "larry";
  home.homeDirectory = "/home/larry";
  home.stateVersion = "26.05";

  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  xdg.configFile =
    {
      "mango".source = out "${repo}/mango";
      "mangobar".source = out "${repo}/mangobar";
      "rofi".source = out "${repo}/rofi";
      "fuzzel".source = out "${repo}/fuzzel";
      "quickshell".source = out "${repo}/quickshell";
    }
    // lib.listToAttrs (map (name: {
      name = name;
      value.source = out "${repo}/home/.config/${name}";
    }) configDirs);

  home.file =
    {
      ".zshrc".source = out "${repo}/home/.zshrc";
      ".zshenv".source = out "${repo}/home/.zshenv";
      ".zprofile".source = out "${repo}/home/.zprofile";
      ".bashrc".source = out "${repo}/home/.bashrc";
      ".bash_profile".source = out "${repo}/home/.bash_profile";
      ".local/bin/nyfetch".source = out "${repo}/home/.config/nyfetch/nyfetch.sh";

      "Pictures/Wallpapers".source = out "${repo}/wallpapers/main";
      "Pictures/Wallpapers-not-solo".source = out "${repo}/wallpapers/not-solo";
      "Pictures/Wallpapers-nsfw".source = out "${repo}/wallpapers/nsfw";
    }
    // lib.listToAttrs (map (name: {
      name = ".local/bin/${name}";
      value.source = out "${repo}/bin/${name}";
    }) binScripts)
    // lib.listToAttrs (map (name: {
      name = ".local/bin/${name}";
      value.source = out "${repo}/home/.local/bin/${name}";
    }) extraScripts)
    // lib.listToAttrs (map (name: {
      name = ".local/share/applications/${name}";
      value.source = out "${repo}/home/.local/share/applications/${name}";
    }) desktopFiles);

  home.activation.updateDesktopDatabase =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -x ${pkgs.desktop-file-utils}/bin/update-desktop-database ]; then
        run ${pkgs.desktop-file-utils}/bin/update-desktop-database "$HOME/.local/share/applications" || true
      fi
    '';
}
