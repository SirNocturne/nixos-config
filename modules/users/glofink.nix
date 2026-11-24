{
  flake.modules.nixos.glofink = { pkgs, ... }: {
    users.users.glofink = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      packages = [ pkgs.tree ];
    };
  };

  # base identity for the home-manager side
  flake.modules.homeManager.glofink = {
    home.username = "glofink";
    home.homeDirectory = "/home/glofink";
    home.stateVersion = "26.05";
  };
}
