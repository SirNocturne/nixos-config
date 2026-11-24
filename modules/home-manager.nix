# NixOS-side home-manager integration. Hosts opt in by importing nixos.home-manager.
{ inputs, ... }: {
  flake.modules.nixos.home-manager = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
    };
  };
}
