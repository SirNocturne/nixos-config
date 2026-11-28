{
  config,
  lib,
  ...
}:
let
  p = config.theme.palette;
  hex = lib.removePrefix "#";
  committed = ../../config/quickshell/punkshell/theme/palette.json;
  target = "config/quickshell/punkshell/theme/palette.json";

  punkshell = {
    frame = hex p.frame;
    surface = hex p.surface;
    surfaceHigh = hex p.surfaceHi;
    outline = hex p.border;
    primary = hex p.primary;
    primaryContent = hex p.frame;
    secondary = hex p.secondary;
    secondaryContent = hex p.frame;
    warning = hex p.accent;
    text = hex p.fg;
    textMuted = hex p.fgDim;
    ansi = {
      black = hex p.border;
      red = hex p.primary;
      green = hex p.ok;
      yellow = hex p.accent;
      blue = hex p.info;
      magenta = hex p.magenta;
      cyan = hex p.secondary;
    }
    // lib.mapAttrs (_: hex) p.ansi;
  };
in
{
  perSystem =
    { pkgs, ... }:
    let
      generated = pkgs.writeText "palette.json" (builtins.toJSON punkshell);
    in
    {
      # Run from the repo root: nix run .#write-palette
      apps.write-palette.program = lib.getExe (
        pkgs.writeShellApplication {
          name = "write-palette";
          runtimeInputs = [ pkgs.jq ];
          text = "jq . ${generated} > ${target}";
        }
      );

      checks.palette-json = pkgs.runCommand "palette-json" { nativeBuildInputs = [ pkgs.jq ]; } ''
        diff <(jq -S . ${generated}) <(jq -S . ${committed})
        touch $out
      '';
    };
}
