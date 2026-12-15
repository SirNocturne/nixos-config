{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.dev.imports = with nixos; [ neovim ];
  flake.modules.homeManager.dev.imports = with hm; [
    git
    dev-tools
  ];
}
