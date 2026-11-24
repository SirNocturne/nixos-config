# The computer called umbra: the features it has, and the files and facts
# that belong to it alone. Each computer gets its own folder in
# modules/hosts/
#
# Switch to it: sudo nixos-rebuild switch --flake .#umbra
{
  config,
  inputs,
  ...
}: {
  flake.nixosConfigurations.umbra = inputs.nixpkgs.lib.nixosSystem {
    modules = with config.flake.modules.nixos; [
      core
      nvidia
      systemd-boot
      luks
      networking
      ssh
      glofink
      desktop
      home-manager
      neovim
      # umbra's own disks and drivers. import-tree loads every file in
      # modules/ by itself, as a flake-parts module, except those whose
      # names start with _. This file is a NixOS module for umbra alone, so
      # the _ keeps import-tree away from it and only this line loads it.
      ./_hardware-configuration.nix

      {
        networking.hostName = "umbra";
        system.stateVersion = "26.05";
      }
    ];
  };
}
