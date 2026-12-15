# Graphics. Import this and say which GPU vendors the machine has:
#
#   graphics.vendors = [ "nvidia" ];   # or [ "amd" ], or both for a hybrid laptop
#
# The vendor modules (nvidia/, amd/) are imported here and stay inert unless selected, so
# a profile such as `workstation` never has to name a driver and the choice is data that
# belongs to the host. A vendor's own knobs are options too (graphics.nvidia.open, ...).
{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.graphics =
    { config, lib, ... }:
    {
      imports = with nixos; [
        nvidia
        amd
      ];

      options.graphics.vendors = lib.mkOption {
        type = lib.types.listOf (
          lib.types.enum [
            "nvidia"
            "amd"
          ]
        );
        default = [ ];
        example = [ "nvidia" ];
        description = "GPU vendors in this machine.";
      };

      config = lib.mkIf (config.graphics.vendors != [ ]) {
        hardware.graphics.enable = true;
      };
    };
}
