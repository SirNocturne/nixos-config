# punkshell: your custom Quickshell config, live-edited from the dotfiles repo.
# Launch from Hyprland with:  quickshell -c punkshell
{config, ...}: let
  p = config.theme.palette;
in {
  flake.modules.homeManager.punkshell = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [pkgs.quickshell];
    xdg.configFile."quickshell/punkshell".source = dotfile "quickshell/punkshell";

    # Palette for punkshell to read at runtime (see README for a FileView sketch).
    xdg.configFile."theme/palette.json".text = builtins.toJSON p;
  };
}
