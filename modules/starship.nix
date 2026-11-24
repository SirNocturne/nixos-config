{
  config,
  inputs,
  lib,
  ...
}: let
  p = config.theme.palette;
  paletteLines = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: value: "${name} = \"${value}\"") p
  );
in {
  flake.modules.homeManager.shell = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [
      inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.starship
    ];
    xdg.configFile."starship".source = dotfile "starship";

    # Starship cannot include files, so this is a reference to paste into your
    # starship.toml (and set `palette = "punkshell"` at the top level).
    xdg.configFile."theme/starship-palette.toml".text = ''
      [palettes.punkshell]
      ${paletteLines}
    '';
  };
}
