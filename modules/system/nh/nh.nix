{
  flake.modules.nixos.nh = {
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        dates = "daily";
        extraArgs = "--keep 5 --keep-since 7d";
      };
    };

    nix.gc.automatic = false;
  };
}
