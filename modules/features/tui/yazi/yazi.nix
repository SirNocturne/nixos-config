{
  flake.modules.homeManager.tui = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [pkgs.yazi];
    xdg.configFile."yazi".source = dotfile "yazi";
  };
}
