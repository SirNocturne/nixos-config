{
  flake.modules.nixos.television =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.television ];
    };

  flake.modules.homeManager.television = {
    programs.television = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };
  };
}
