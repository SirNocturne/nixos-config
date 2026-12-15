# Neticus Shell lives in its own repository; this is how umbra consumes it.
#
# The screens come from display.monitors (system/display), stated once by the host and read
# here through osConfig. Nothing is installed for an account that doesn't import this.
{ config, inputs, ... }:
let
  palette = config.theme.palette;
  nixos = config.flake.modules.nixos;
in
{
  flake-file.inputs.neticus = {
    url = "github:SirNocturne/neticus-shell";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.neticus = {
    imports = [
      inputs.neticus.nixosModules.default
      nixos.display
    ];
  };

  flake.modules.homeManager.neticus =
    {
      lib,
      options,
      osConfig,
      ...
    }:
    let
      primary = lib.findFirst (m: m.primary) null (lib.attrValues osConfig.display.monitors);
    in
    {
      imports = [ inputs.neticus.homeManagerModules.default ];

      neticus = {
        enable = true;
        # The central palette wins; keys Neticus doesn't know are ignored.
        theme.palette = lib.intersectAttrs options.neticus.theme.palette palette;
        primaryOutput = lib.optionalString (primary != null) primary.output;
        outputs = lib.mapAttrs (_: monitor: { bar = monitor.bar; }) osConfig.display.monitors;
      };
    };
}
