{ pkgs, ... }:

{

  home.pointerCursor = {
    package = pkgs.vanilla-dmz;
    name = "DMZ-White";
    size = 20;
  };
}
