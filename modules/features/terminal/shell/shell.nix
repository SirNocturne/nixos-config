{
  flake.modules.nixos.shell = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.zsh ];
  };

  flake.modules.homeManager.shell = { dotfile, ... }: {
    programs.bash = {
      enable = true;
      shellAliases.btw = "echo I use nixos btw";
    };

    # Live .zshrc. To pick up optional Nix-generated snippets (e.g. the fastfetch
    # greeter), add this line at the end of config/.zshrc:
    #   for f in "$HOME"/.config/zsh/conf.d/*.zsh(N); do source "$f"; done
    home.file.".zshrc".source = dotfile ".zshrc";
  };
}
