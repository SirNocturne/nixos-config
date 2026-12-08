# NixOS-side home-manager integration. Hosts opt in by importing nixos.home-manager.
{
  inputs,
  config,
  lib,
  ...
}:
{

  flake-file.inputs.home-manager = {
    url = lib.mkDefault "github:nix-community/home-manager/release-${config.nixosVersion}";
    inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
  };

  flake.modules.nixos.home-manager = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      overwriteBackup = true;
    };
  };
}
