# Import only on hosts whose root is on LUKS. The mapping name ("cryptroot")
# must match the host's `/` device (/dev/mapper/cryptroot).
{
  flake.modules.nixos.encrypt = { lib, ... }: {
    boot.initrd.kernelModules = [
      "dm-snapshot"
      "cryptd"
    ];
    boot.initrd.luks.devices."cryptroot".device = lib.mkDefault "/dev/disk/by-label/NIXOS_LUKS";
  };
}
