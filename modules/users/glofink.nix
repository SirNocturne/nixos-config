{config, ...}: {
  flake.modules.nixos.glofink = {
    users.users.glofink = {
      isNormalUser = true;
      description = "Gregory";
      extraGroups = ["networkmanager" "wheel"];
    };

    home-manager.users.glofink.imports = [config.flake.modules.homeManager.glofink];
  };

  flake.modules.homeManager.glofink = {pkgs, ...}: {
    home.packages = [
      pkgs.tree
    ];

    programs.git = {
      enable = true;
      settings = {
        user.name = "Sir Nocturne";
        user.email = "sirnocturne@gmail.com";
        init.defaultBranch = "main";
      };
    };

    programs.bash = {
      enable = true;
    };

    home.username = "glofink";
    home.homeDirectory = "/home/glofink";
    home.stateVersion = "26.05";
  };
}
