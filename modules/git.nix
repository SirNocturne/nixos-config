{
  flake.modules.homeManager.dev = {
    programs.git = {
      enable = true;
      settings = {
        user.name = "Sir Nocturne";
        user.email = "sirnocturne@gmail.com";

        init.defaultBranch = "main";
        core.editor = "nvim";
      };
    };
  };
}
