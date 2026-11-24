{
  flake.modules.homeManager.shell = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [pkgs.fastfetch];
    xdg.configFile."fastfetch".source = dotfile "fastfetch";
  };
}
