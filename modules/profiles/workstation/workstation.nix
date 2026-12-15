# A machine you sit at. Hosts say what the machine *is* (boot, disks, graphics, who
# logs in); this says what it does.
{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.workstation.imports = with nixos; [
    system
    ssh
    desktop
    terminal
    dev
  ];
}
