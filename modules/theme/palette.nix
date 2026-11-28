# Central theme palette. Every colour used by punkshell, kitty, btop, ... is
# derived from these options. Edit values here (or override them from any other
# module, e.g. `theme.palette.primary = "#ff0044";`), then rebuild.
{ lib, ... }:
let
  colour =
    default:
    lib.mkOption {
      type = lib.types.strMatching "#[0-9a-fA-F]{6}";
      inherit default;
    };
in
{
  options.theme.palette = {
    # surfaces
    frame = colour "#080002";
    surface = colour "#14040a";
    surfaceHi = colour "#240812";
    border = colour "#4a1226";

    # text
    fg = colour "#f4e8ea";
    fgDim = colour "#a08389";

    # brand
    primary = colour "#ff2a4d"; # crimson
    primaryDim = colour "#b3182f";
    secondary = colour "#00e5ff"; # cyan
    secondaryDim = colour "#09a3b8";
    accent = colour "#fce300"; # yellow
    magenta = colour "#ff2bd6";
    info = colour "#3d7bff";

    # status
    ok = colour "#39ff88";
    warn = colour "#ff9e00";
    error = colour "#ff3b3b";

    ansi = lib.mapAttrs (_: colour) {
      white = "#d6c1c5";
      brightBlack = "#7d5d65";
      brightRed = "#ff6b81";
      brightGreen = "#7bffb4";
      brightYellow = "#fff77a";
      brightBlue = "#8aa9ff";
      brightMagenta = "#d6a0ff";
      brightCyan = "#7df9ff";
      brightWhite = "#f5e6e8";
    };
  };
}
