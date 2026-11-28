{ config, ... }:
let
  p = config.theme.palette;
in
{
  flake.modules.nixos.system = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.kitty ];
  };

  flake.modules.homeManager.system = { dotfile, ... }: {
    xdg.configFile."kitty".source = dotfile "kitty";

    # Generated from theme.palette. Include it from your live kitty.conf:
    #   include ${HOME}/.config/theme/kitty.conf
    xdg.configFile."theme/kitty.conf".text = ''
      foreground              ${p.fg}
      background              ${p.frame}
      selection_foreground    ${p.frame}
      selection_background    ${p.primary}
      cursor                  ${p.secondary}
      cursor_text_color       ${p.frame}
      url_color               ${p.secondary}

      active_border_color     ${p.primary}
      inactive_border_color   ${p.border}
      bell_border_color       ${p.accent}

      tab_bar_background      ${p.frame}
      active_tab_foreground   ${p.frame}
      active_tab_background   ${p.accent}
      inactive_tab_foreground ${p.fgDim}
      inactive_tab_background ${p.surface}

      color0  ${p.surface}
      color8  ${p.border}
      color1  ${p.error}
      color9  ${p.primary}
      color2  ${p.ok}
      color10 ${p.ok}
      color3  ${p.warn}
      color11 ${p.accent}
      color4  ${p.info}
      color12 ${p.info}
      color5  ${p.magenta}
      color13 ${p.magenta}
      color6  ${p.secondaryDim}
      color14 ${p.secondary}
      color7  ${p.fgDim}
      color15 ${p.fg}
    '';
  };
}
