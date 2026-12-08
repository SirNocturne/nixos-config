# Unfree packages are allowed by name. Any module that needs one adds it:
#
#   unfree.packages = ["steam" "steam-unwrapped"];
{
  config,
  lib,
  ...
}:
{
  options.unfree.packages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Names (lib.getName) of unfree packages that may be installed.";
  };

  config.flake.modules.nixos.nixpkgs.nixpkgs.config.allowUnfreePredicate =
    pkg: builtins.elem (lib.getName pkg) config.unfree.packages;
}
