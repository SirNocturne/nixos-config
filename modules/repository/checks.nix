{
  config,
  lib,
  ...
}: {
  flake.checks = lib.mkMerge (
    lib.mapAttrsToList (name: configuration: {
      ${configuration.pkgs.stdenv.hostPlatform.system}."nixos-${name}" =
        configuration.config.system.build.toplevel;
    })
    config.flake.nixosConfigurations
  );
}
