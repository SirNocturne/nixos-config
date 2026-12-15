# Hosts are data: a system and a module for everything that belongs to that machine.
# The module imports aspects the plain way (`imports = with config.flake.modules.nixos;
# [ ... ]`). This turns hosts into nixosConfigurations and derives the flake's
# `systems` from them.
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
          module = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
            description = "NixOS configuration of this machine: the aspects it imports and its own facts.";
          };
        };
      }
    );
  };

  config = {
    systems = lib.unique (lib.mapAttrsToList (_: host: host.system) config.hosts);

    flake.nixosConfigurations = lib.mapAttrs (
      name: host:
      inputs.nixpkgs.lib.nixosSystem {
        modules = [
          config.flake.modules.nixos.nixpkgs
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
