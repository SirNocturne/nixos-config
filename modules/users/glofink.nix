{ config, ... }: {
  flake.modules.nixos.glofink = { pkgs, ... }: {
    programs.zsh.enable = true;

    users.users.glofink = {
      isNormalUser = true;
      description = "Gregory";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      shell = pkgs.zsh;
    };

    home-manager.users.glofink.imports = with config.flake.modules.homeManager; [
      core
      glofink
      git
      shell
      system
    ];
  };

  flake.modules.homeManager.glofink = {
    home.username = "glofink";
    home.homeDirectory = "/home/glofink";
    home.stateVersion = "26.05";
  };

  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;
      settings = {
        user.name = "Sir Nocturne";
        user.email = "sirnocturne@gmail.com";
        init.defaultBranch = "main";
      };
    };
  };

  flake.modules.homeManager.shell = {
    programs.bash.enable = true;
  };

  flake.modules.homeManager.system = { pkgs, ... }: {
    home.packages = [
      pkgs.tree
    ];
  };
}
