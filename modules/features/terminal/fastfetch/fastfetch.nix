{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.fastfetch =
    {
      config,
      lib,
      pkgs,
      dotfile,
      ...
    }:
    {
      imports = [ hm.shell ];

      options.fastfetch.greeter = lib.mkEnableOption "fastfetch as the shell greeter";

      config = {
        home.packages = [ pkgs.fastfetch ];
        xdg.configFile."fastfetch".source = dotfile "fastfetch";
        shell.greeter = lib.mkIf config.fastfetch.greeter (lib.getExe pkgs.fastfetch);
      };
    };
}
