# The prompt. The layout is yours, in config/starship/starship.toml; the colours come from
# the central palette. Starship reads one file and can't include another, so home-manager
# writes it: the layout is read from the repository when you rebuild, the palette is
# generated, and Stylix's own starship target stays off (see system/theme).
{
  config,
  lib,
  self,
  colour,
  ...
}:
let
  p = config.theme.palette;
  shades = prefix: hue: {
    "${prefix}0" = colour.hash hue;
    "${prefix}2" = colour.tint hue 0.2;
  };
in
{
  flake.modules.homeManager.starship =
    { ... }:
    let
      layout = builtins.fromTOML (builtins.readFile "${self}/config/starship/starship.toml");
    in
    {
      programs.starship = {
        enable = true;
        settings = (removeAttrs layout [ "palettes" ]) // {
          palette = "neticus";
          palettes.neticus = {
            no0 = colour.hash p.void;
            no1 = colour.hash p.surface;
          }
          // shades "re" p.signal
          // shades "gr" p.green
          // shades "ye" p.amber
          // shades "bl" p.blue
          // shades "pu" p.magenta
          // shades "cy" p.cyan
          // shades "wh" p.muted
          // shades "me" p.faint
          // shades "or" p.orange;
        };
      };
    };
}
