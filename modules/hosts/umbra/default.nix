# The computer called umbra: the features it has, and the files and facts
# that belong to it alone. Each computer gets its own folder in
# modules/hosts/
#
# Switch to it: sudo nixos-rebuild switch --flake .#umbra
{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  hosts.umbra = {
    system = "x86_64-linux";
    module = {
      imports = with nixos; [
        workstation
        user
        systemd-boot
        dual-boot
        luks
        plymouth
        graphics
        ./_hardware-configuration.nix
      ];

      dualBoot.windows.efiDeviceHandle = "HD0b1";
      graphics.vendors = [ "nvidia" ];
      system.stateVersion = "26.05";
      neticus.bootSplash.earlyKms = false;

      display.monitors = {
        DP-1 = {
          mode = "2560x1440@144";
          position = "-1440x-565";
          transform = 1;
          wallpapers = "secondary";
        };
        DP-2 = {
          mode = "3840x2160@144";
          position = "0x0";
          scale = 1.5;
          primary = true;
          bar = true;
          wallpapers = "primary";
        };
      };
    };
  };
}
