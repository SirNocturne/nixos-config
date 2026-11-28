{
  config,
  inputs,
  lib,
  ...
}:
let
  p = config.theme.palette;

  flatPalette =
    (removeAttrs p [ "ansi" ])
    // (lib.mapAttrs' (name: value: lib.nameValuePair "ansi_${name}" value) p.ansi);

  paletteLines = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: value: "${name} = \"${value}\"") flatPalette
  );
in
{
  flake.modules.homeManager.shell =
    {
      pkgs,
      dotfile,
      ...
    }:
    {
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
