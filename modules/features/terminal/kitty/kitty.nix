{ config, ... }:
let
  p = config.theme.palette;
  c = name: "#${p.${name}}";
in
{
  flake.modules.nixos.kitty = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.kitty ];
  };

  flake.modules.homeManager.kitty = { dotfile, ... }: {
    xdg.configFile."kitty".source = dotfile "kitty";

    # Generated from theme.palette. Include it from your live kitty.conf:
    #   include ${HOME}/.config/theme/kitty.conf
    xdg.configFile."theme/kitty.conf".text = ''
      foreground              ${c "code"}
      background              ${c "void"}
      selection_foreground    ${c "void"}
      selection_background    ${c "signal"}
      cursor                  ${c "cyan"}
      cursor_text_color       ${c "void"}
      url_color               ${c "cyan"}

      active_border_color     ${c "signal"}
      inactive_border_color   ${c "line"}
      bell_border_color       ${c "amber"}

      tab_bar_background      ${c "void"}
      active_tab_foreground   ${c "void"}
      active_tab_background   ${c "signal"}
      inactive_tab_foreground ${c "dim"}
      inactive_tab_background ${c "surface"}

      color0  ${c "raised"}
      color8  ${c "faint"}
      color1  ${c "signalHot"}
      color9  ${c "signal"}
      color2  ${c "green"}
      color10 ${c "green"}
      color3  ${c "orange"}
      color11 ${c "amber"}
      color4  ${c "blue"}
      color12 ${c "blue"}
      color5  ${c "magenta"}
      color13 ${c "magenta"}
      color6  ${c "cyanDim"}
      color14 ${c "cyan"}
      color7  ${c "dim"}
      color15 ${c "ink"}
    '';
  };
}
