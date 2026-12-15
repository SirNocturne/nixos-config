{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.system.imports = with nixos; [
    core
    networking
    home-manager
    nh
  ];
}
