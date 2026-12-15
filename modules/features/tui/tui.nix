{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.tui.imports = with hm; [
    btop
    cava
    yazi
    wiremix
    gazelle
  ];
}
