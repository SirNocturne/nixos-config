{
  config,
  lib,
  ...
}:
let
  p = config.theme.palette;

  luaEntries = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: value: "  ${name} = \"${value}\",") p
  );
in
{
  flake.modules.nixos.hyprland = { pkgs, ... }: {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
    environment.systemPackages = [ pkgs.hyprpaper ];
  };

  flake.modules.homeManager.hyprland =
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
