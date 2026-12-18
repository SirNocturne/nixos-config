# Hyprland. The compositor is the host's; the configuration is Lua, split into drop-in
# modules in config/hypr (see config/hypr/autoload.lua) and live-editable. What Nix knows
# and Lua can't (the screens, the programs, other aspects' snippets) is generated into
# ~/.config/hypr-generated and loaded first.
#
# Other aspects add Lua without touching the live files:
#   hyprland.lua.myfeature = ''hl.bind(...)'';
{ config, ... }:
let
  nixos = config.flake.modules.nixos;
in
{
  flake.modules.nixos.hyprland =
    { pkgs, ... }:
    {
      imports = [ nixos.display ];

      programs.hyprland = {
        enable = true;
        xwayland.enable = true;
      };
      environment.sessionVariables.NIXOS_OZONE_WL = "1";
      environment.systemPackages = [ pkgs.hyprpaper ];
    };

  # Declares options and is imported by aspects that build on it (neticus), so it has a key.
  flake.modules.homeManager.hyprland = {
    key = "homeManager.hyprland";
    imports = [
      (
        {
          config,
          lib,
          pkgs,
          osConfig,
          dotfile,
          ...
        }:
        let
          cfg = config.hyprland;
          monitors = lib.attrValues osConfig.display.monitors;
          q = builtins.toJSON;
          primary = lib.findFirst (m: m.primary) null monitors;
        in
        {
          options.hyprland = {
            programs = {
              terminal = lib.mkOption {
                type = lib.types.str;
                default = "kitty";
              };
              fileManager = lib.mkOption {
                type = lib.types.str;
                default = ''${cfg.programs.terminal} --title "Yazi" -e yazi'';
              };
              menu = lib.mkOption {
                type = lib.types.str;
                default = "hyprlauncher";
              };
              browser = lib.mkOption {
                type = lib.types.str;
                default = "firefox";
              };
            };
            lua = lib.mkOption {
              type = lib.types.attrsOf lib.types.lines;
              default = { };
              description = "Lua snippets other aspects contribute, loaded after the generated facts.";
            };
          };

          config = {
            home.packages = [ pkgs.wl-clipboard ];

            home.sessionVariables = {
              HYPRLAND_ROOT = "${config.xdg.configHome}/hypr";
              HYPRLAND_GENERATED = "${config.xdg.configHome}/hypr-generated";
            };

            xdg.configFile = {
              "hypr".source = dotfile "hypr";

              "hypr-generated/00-programs.lua".text = ''
                Hypr.programs = {
                ${lib.concatStrings (lib.mapAttrsToList (n: v: "  ${n} = ${q v},\n") cfg.programs)}}
              '';

              "hypr-generated/10-monitors.lua".text =
                lib.optionalString (primary != null) "Hypr.primary = ${q primary.output}\n"
                + lib.concatMapStrings (m: ''
                  hl.monitor({
                    output = ${q m.output},
                    mode = ${q m.mode},
                    position = ${q m.position},
                    scale = ${builtins.toJSON m.scale},${
                      lib.optionalString (m.transform != null) "\n  transform = ${toString m.transform},"
                    }
                  })
                '') monitors;

              "hypr-generated/hyprpaper.conf".text =
                lib.concatMapStrings (m: ''
                  wallpaper {
                    monitor = ${m.output}
                    path = ~/.config/hypr/wallpapers/${m.wallpapers}/
                    fit_mode = fill
                    timeout = 1800
                  }
                '') (lib.filter (m: m.wallpapers != null) monitors)
                + "splash = false\n";
            }
            // lib.mapAttrs' (
              name: text: lib.nameValuePair "hypr-generated/50-${name}.lua" { inherit text; }
            ) cfg.lua;
          };
        }
      )
    ];
  };
}
