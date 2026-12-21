{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.terminal.imports = with nixos; [
    kitty
    shell
    fzf
    television
  ];
  flake.modules.homeManager.terminal.imports = with hm; [
    kitty
    shell
    starship
    fastfetch
    television
    nix-search-tv
  ];
}
