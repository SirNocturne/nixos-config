# Windows on a second drive, with its own EFI partition, in the systemd-boot menu.
# Import it on hosts that dual boot; leave it out on hosts that don't.
#
# systemd-boot only auto-detects Windows on its own EFI partition, so this entry
# goes through the EDK2 UEFI shell, which needs the firmware's handle for the
# Windows partition. While the handle is unset, the menu offers the shell so you
# can find it: run `map -c`, then `ls HD0b:\EFI` for each handle until you see
# `Microsoft`.
{
  flake.modules.nixos.dual-boot =
    { config, lib, ... }:
    let
      cfg = config.dualBoot.windows;
    in
    {
      options.dualBoot.windows = {
        efiDeviceHandle = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "HD0b";
          description = "EDK2 shell handle of the EFI partition that holds Windows.";
        };
        title = lib.mkOption {
          type = lib.types.str;
          default = "Windows";
          description = "Name shown in the boot menu.";
        };
      };

      config = {
        assertions = [
          {
            assertion = config.boot.loader.systemd-boot.enable;
            message = "The dual-boot aspect needs the systemd-boot aspect.";
          }
        ];

        boot.loader.systemd-boot = {
          # Discovery only: the Windows entry brings its own copy of the shell.
          edk2-uefi-shell.enable = cfg.efiDeviceHandle == null;

          windows = lib.mkIf (cfg.efiDeviceHandle != null) {
            windows = {
              inherit (cfg) title efiDeviceHandle;
            };
          };
        };
      };
    };
}
