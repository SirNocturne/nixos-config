{
  flake.modules.homeManager.nix-search-tv = { config, lib, ... }: {
    programs.nix-search-tv = {
      enable = true;
      enableTelevisionIntegration = config.programs.television.enable;
    };

    home.shellAliases = lib.mkIf config.programs.television.enable {
      ns = "tv nix-search-tv";
    };
  };
}
