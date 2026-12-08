# Hosts are data: a system, a list of bundles, and a module for everything that
# belongs to that machine alone. This turns them into nixosConfigurations and
# derives the flake's `systems` from them.
{
  config,
  inputs,
  lib,
  ...
}:
{
  options.hosts = lib.mkOption {
    default = { };
    description = "Machines.";
    type = lib.types.lazyAttrsOf (
      lib.types.submodule {
        options = {
          system = lib.mkOption {
            type = lib.types.str;
            example = "x86_64-linux";
          };
          bundles = lib.mkOption {
            type = lib.types.listOf lib.types.singleLineStr;
            default = [ ];
            description = "Bundles and aspects this machine gets.";
          };
          module = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
            description = "NixOS configuration specific to this machine.";
          };
        };
      }
    );
  };

  config = {
    systems = lib.unique (lib.mapAttrsToList (_: host: host.system) config.hosts);

    # A host is a bundle too, so it gets the same member checking.
    bundles = lib.mapAttrs' (name: host: lib.nameValuePair "host-${name}" host.bundles) config.hosts;

    flake.nixosConfigurations = lib.mapAttrs (
      name: host:
      inputs.nixpkgs.lib.nixosSystem {
        modules = [
          config.flake.modules.nixos.nixpkgs
          config.flake.modules.nixos."host-${name}"
          host.module
          {
            nixpkgs.hostPlatform = host.system;
            networking.hostName = lib.mkDefault name;
          }
        ];
      }
    ) config.hosts;
  };
}
