# The prompt. The layout is yours, in config/starship/starship.toml; the colours come from
# the central palette. Starship reads one file and can't include another, so home-manager
# writes it: the layout is read from the repository when you rebuild, the palette is
# generated, and Stylix's own starship target stays off (see system/theme).
{
  config,
  lib,
  self,
  ...
}:
let
  p = config.theme.palette;

  # `hue` mixed with the background: the dark tint a segment is drawn on.
  channel = hex: i: lib.fromHexString (builtins.substring (2 * i) 2 hex);
  pad = s: if builtins.stringLength s == 1 then "0${s}" else s;
  tint =
    hue: amount:
    "#"
    +
      lib.concatMapStrings
        (
          i:
          pad (
            lib.toLower (
              lib.toHexString (
                builtins.floor (channel p.void i + (channel hue i - channel p.void i) * amount + 0.5)
              )
            )
          )
        )
        [
          0
          1
          2
        ];
  hash = hex: "#${hex}";
  shades = hue: {
    "0" = hash hue;
    "2" = tint hue 0.2;
  };
  named = prefix: hue: lib.mapAttrs' (n: v: lib.nameValuePair "${prefix}${n}" v) (shades hue);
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
            no0 = hash p.void;
            no1 = hash p.surface;
          }
          // named "re" p.signal
          // named "gr" p.green
          // named "ye" p.amber
          // named "bl" p.blue
          // named "pu" p.magenta
          // named "cy" p.cyan
          // named "wh" p.muted
          // named "me" p.faint
          // named "or" p.orange;
        };
      };
    };
}
