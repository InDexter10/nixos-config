{ config, ... }:

{
  imports = [
    ./labwc
    ./desktop/waybar.nix
    ./desktop/rofi.nix
    ./desktop/mime.nix
    ./desktop/swaylock.nix
    ./desktop/translate.nix
    ./desktop/userdirs.nix

    ./desktop/services/mako.nix
    ./desktop/services/wlsunset.nix

    ./packages/flatpakapps.nix

    ./terminal/claude-code.nix
    ./terminal/fish.nix
    ./terminal/helix.nix
    ./terminal/yazi.nix

    ./HP.dex4.nix
  ];

  home.username = "dex4";
  home.homeDirectory = "/home/dex4";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  xdg.configFile."home-manager".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.nixconf";
}
