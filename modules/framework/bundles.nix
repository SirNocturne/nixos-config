# Bundles: named lists of aspects.
#
#   bundles.desktop = ["hyprland" "kitty"];
#
# Each bundle becomes a NixOS aspect of the same name. For every member it
# imports the NixOS aspect (if one exists) and attaches the home-manager aspect
# (if one exists) to every home-manager user. Members may be other bundles.
{
  config,
  lib,
  ...
}:
let
  nixosAspects = config.flake.modules.nixos;
  hmAspects = config.flake.modules.homeManager;
  known = name: nixosAspects ? ${name} || hmAspects ? ${name};
in
{
  options.bundles = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.listOf lib.types.singleLineStr);
    default = { };
    description = "Bundle name -> aspect names (NixOS and/or home-manager).";
    apply = lib.mapAttrs (
      bundle: members:
      map (
        member: if known member then member else throw "bundle `${bundle}`: no aspect named `${member}`"
      ) members
    );
  };

  config.flake.modules.nixos = lib.mapAttrs (
    name: members:
    let
      pick =
        class: aspects:
        map (member: {
          key = "${class}:${member}";
          imports = [ aspects.${member} ];
        }) (lib.filter (member: aspects ? ${member}) members);
      homeModules = pick "homeManager" hmAspects;
    in
    {
      key = "bundle:${name}";
      imports = pick "nixos" nixosAspects;
    }
    # Only mention home-manager when there is something to attach, so a host
    # without home-manager can still use bundles. (mkIf would not do: an
    # undeclared option fails even when its definition is mkIf false.)
    // lib.optionalAttrs (homeModules != [ ]) {
      home-manager.sharedModules = homeModules;
    }
  ) config.bundles;
}
