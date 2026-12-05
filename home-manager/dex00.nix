{ config, ... }:

{
  imports = [
    ./desktop/mime.nix
    ./desktop/others.nix
    ./desktop/rofi.nix
    ./desktop/swaylock.nix
    ./desktop/translate.nix
    ./desktop/userdirs.nix
    ./desktop/waybar.nix

    ./desktop/services/mako.nix
    ./desktop/services/wlsunset.nix

    ./labwc

    ./packages/flatpakapps.nix
    ./packages/uyap.nix

    ./terminal/fish.nix
    ./terminal/foot.nix
    ./terminal/git.nix
    ./terminal/helix.nix
    ./terminal/yazi.nix
    ./terminal/others.nix

    ./HP.dex00.nix
  ];

  home.username = "dex00";
  home.homeDirectory = "/home/dex00";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  xdg.configFile."home-manager".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.nixconf";
}
