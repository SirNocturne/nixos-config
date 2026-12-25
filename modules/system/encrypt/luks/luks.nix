# Import only on hosts whose root is on LUKS. The mapping name ("cryptroot")
# must match the host's `/` device (/dev/mapper/cryptroot).
{
  flake.modules.nixos.luks = { lib, ... }: {
    boot.initrd.kernelModules = [
      "dm-snapshot"
      "cryptd"
    ];
    boot.initrd.luks.devices."cryptroot".device = lib.mkDefault "/dev/disk/by-label/NIXOS_LUKS";

    # Wait at the passphrase prompt for as long as it takes. With LVM inside LUKS,
    # systemd would otherwise give up on the root device and drop to emergency mode.
    fileSystems."/".options = [ "x-systemd.device-timeout=infinity" ];
  };
}
