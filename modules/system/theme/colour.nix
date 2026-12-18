# Colour helpers for features that write their own theme from the palette.
#   { colour, ... }: colour.hash p.signal        -> "#ff1f3a"
#                    colour.tint p.green 0.4     -> green mixed into the background, 40% green
{ config, lib, ... }:
let
  background = config.theme.palette.void;
  channel = hex: i: lib.fromHexString (builtins.substring (2 * i) 2 hex);
  pad = s: if builtins.stringLength s == 1 then "0${s}" else s;
in
{
  _module.args.colour = {
    hash = hex: "#${hex}";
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
                  builtins.floor (channel background i + (channel hue i - channel background i) * amount + 0.5)
                )
              )
            )
          )
          [
            0
            1
            2
          ];
  };
}
