{
  config,
  lib,
  ...
}:
let
  p = config.theme.palette;

  flatPalette =
    (removeAttrs p [ "ansi" ])
    // (lib.mapAttrs' (name: value: lib.nameValuePair "ansi_${name}" value) p.ansi);

  luaEntries = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: value: "  ${name} = \"${value}\",") flatPalette
  );
in
{
  flake.modules.nixos.system = { pkgs, ... }: {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
    environment.systemPackages = [ pkgs.hyprpaper ];
  };

  flake.modules.homeManager.system =
    {
      pkgs,
      dotfile,
      ...
    }:
    {
      home.packages = [ pkgs.wl-clipboard ];
      xdg.configFile."hypr".source = dotfile "hypr";

      # Generated from theme.palette (plain Lua table). In your live Hyprland config:
      #   local c = dofile(os.getenv("HOME") .. "/.config/theme/colors.lua")
      xdg.configFile."theme/colors.lua".text = ''
        -- generated from theme.palette; edit modules/theme/palette.nix instead
        return {
        ${luaEntries}
        }
      '';
    };
}
