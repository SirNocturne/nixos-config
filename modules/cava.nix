{config, ...}: let
  p = config.theme.palette;
in {
  flake.modules.homeManager.tui = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [pkgs.cava];
    xdg.configFile."cava".source = dotfile "cava";

    # cava has no include mechanism: paste this into the [color] section of your config.
    xdg.configFile."theme/cava-colors.ini".text = ''
      [color]
      gradient = 1
      gradient_color_1 = '${p.secondaryDim}'
      gradient_color_2 = '${p.secondary}'
      gradient_color_3 = '${p.info}'
      gradient_color_4 = '${p.magenta}'
      gradient_color_5 = '${p.primaryDim}'
      gradient_color_6 = '${p.primary}'
      gradient_color_7 = '${p.warn}'
      gradient_color_8 = '${p.accent}'
    '';
  };
}
