{ pkgs, ... }:

{
  imports = [
    ./services/default.nix
    ./mime.nix
    ./userdirs.nix
    ./waybar.nix
    ./rofi.nix
    ./swaylock.nix
    ./translate.nix
  ];

  home.packages = with pkgs; [
    wl-clipboard
    brightnessctl
  ];

  home.pointerCursor = {
    package = pkgs.vanilla-dmz;
    name = "DMZ-White";
    size = 20;
  };
}
