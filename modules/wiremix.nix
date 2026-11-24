{
  flake.modules.homeManager.tui = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [pkgs.wiremix];
    xdg.configFile."wiremix".source = dotfile "wiremix";
  };
}
