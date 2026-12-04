{ config, ... }:

{
  imports = [
    ./desktop
    ./labwc
    ./packages/flatpakapps2.nix
    ./terminal
  ];

  home.username = "dex2";
  home.homeDirectory = "/home/dex2";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  xdg.configFile."home-manager".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.nixconf";
}
