# Neticus Shell lives in its own repository; this is how umbra consumes it.
{
  config,
  inputs,
  ...
}: let
  palette = config.theme.palette;
in {
  flake-file.inputs.neticus = {
    url = "github:SirNocturne/neticus-shell";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.neticus = {
    imports = [inputs.neticus.nixosModules.default];
  };

  flake.modules.homeManager.neticus = {
    lib,
    options,
    ...
  }: {
    imports = [inputs.neticus.homeManagerModules.default];

    neticus = {
      enable = true;
      # The central palette wins; keys Neticus doesn't know are ignored.
      theme.palette = lib.intersectAttrs options.neticus.theme.palette palette;
    };
  };
}
