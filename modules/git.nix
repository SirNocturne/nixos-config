{
  flake.modules.homeManager.dev = {
    programs.git = {
      enable = true;
      userName = "Sir Nocturne";
      userEmail = "SirNocturne@gmail.com";

      extraConfig = {
        init.defaultBranch = "main";
        core.editor = "nvim";
      };
    };
  };
}
