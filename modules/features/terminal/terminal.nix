{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.terminal.imports = with nixos; [
    kitty
    shell
  ];
  flake.modules.homeManager.terminal.imports = with hm; [
    kitty
    shell
    starship
    fastfetch
  ];
}
