# Packages from nixpkgs-unstable.
#
#   unstable.packages = ["yazi"];   # `pkgs.yazi` is now the unstable one
#
# `pkgs.unstable.<name>` is always available for one-off use, e.g.
# `environment.systemPackages = [pkgs.unstable.yazi];`.
{
  config,
  inputs,
  lib,
  ...
}: {
  options.unstable.packages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    description = "Top-level package names that come from nixpkgs-unstable.";
  };

  config = {
    flake-file.inputs.nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake.modules.nixos.nixpkgs.nixpkgs.overlays = [
      (final: _prev: let
        unstable = import inputs.nixpkgs-unstable {
          inherit (final.stdenv.hostPlatform) system;
          # Same unfree rules as the release channel.
          config = final.config;
        };
      in
        {inherit unstable;}
        // lib.genAttrs config.unstable.packages (name: unstable.${name}))
    ];
  };
}
