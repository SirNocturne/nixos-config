# The screens of this machine, as facts. Hyprland, hyprpaper and the shell all read them, so
# a host states each monitor once:
#
#   display.monitors.DP-2 = { mode = "3840x2160@144"; scale = 1.5; primary = true; };
{
  flake.modules.nixos.display =
    { config, lib, ... }:
    {
      # Imported by every aspect that reads it; the key makes that harmless.
      key = "nixos.display";

      options.display.hyprlandLua = lib.mkOption {
        type = lib.types.lines;
        readOnly = true;
        description = "The monitors as Hyprland Lua, for the session and the greeter.";
      };

      options.display.monitors = lib.mkOption {
        default = { };
        description = "Monitors, by connector name.";
        type = lib.types.attrsOf (
          lib.types.submodule (
            { name, ... }:
            {
              options = {
                output = lib.mkOption {
                  type = lib.types.str;
                  default = name;
                };
                mode = lib.mkOption {
                  type = lib.types.str;
                  default = "preferred";
                  example = "3840x2160@144";
                };
                position = lib.mkOption {
                  type = lib.types.str;
                  default = "auto";
                  example = "0x0";
                };
                scale = lib.mkOption {
                  type = lib.types.numbers.positive;
                  default = 1;
                };
                transform = lib.mkOption {
                  type = lib.types.nullOr lib.types.int;
                  default = null;
                  description = "Rotation, 0-7 (1 is 90 degrees).";
                };
                primary = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Where the cursor starts and the desktop widgets live.";
                };
                bar = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = "Whether the shell's frame widens into the bar here.";
                };
                wallpapers = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  example = "primary";
                  description = "Directory under hypr/wallpapers/ cycled on this monitor.";
                };
              };
            }
          )
        );
      };

      config.display.hyprlandLua = lib.concatMapStrings (m: ''
        hl.monitor({
          output = ${builtins.toJSON m.output},
          mode = ${builtins.toJSON m.mode},
          position = ${builtins.toJSON m.position},
          scale = ${builtins.toJSON m.scale},${
            lib.optionalString (m.transform != null) "\n  transform = ${toString m.transform},"
          }
        })
      '') (lib.attrValues config.display.monitors);

      config.assertions = [
        {
          assertion = lib.length (lib.filter (m: m.primary) (lib.attrValues config.display.monitors)) <= 1;
          message = "display.monitors: at most one monitor can be primary.";
        }
      ];
    };
}
