{
  flake.modules.homeManager.wiremix =
    {
      pkgs,
      dotfile,
      ...
    }:
    {
      home.packages = [ pkgs.wiremix ];
      xdg.configFile."wiremix".source = dotfile "wiremix";
    };
}
