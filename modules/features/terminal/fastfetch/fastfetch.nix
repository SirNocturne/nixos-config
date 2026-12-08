{
  flake.modules.homeManager.fastfetch =
    {
      pkgs,
      dotfile,
      ...
    }:
    {
      home.packages = [ pkgs.fastfetch ];
      xdg.configFile."fastfetch".source = dotfile "fastfetch";
    };
}
