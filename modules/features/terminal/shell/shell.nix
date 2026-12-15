# The shell, and its one extension point: `shell.greeter`, the command an interactive shell
# runs on startup. Any aspect may set it (fastfetch does when asked); the account decides.
{
  flake.modules.nixos.shell =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.zsh ];
    };

  # `key` lets several aspects import this one (fastfetch needs it, the terminal composite
  # lists it) without the module system loading it twice and declaring its options twice.
  flake.modules.homeManager.shell = {
    key = "homeManager.shell";
    imports = [
      (
        { config, lib, ... }:
        let
          cfg = config.shell;
          root = config.dotfiles.root;
        in
        {
          options.shell.greeter = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            example = "fastfetch";
            description = ''
              Command run when an interactive shell starts, after your own config. Set
              NO_GREETER=1 in the environment to skip it once.
            '';
          };

          config = {
            programs.bash = {
              enable = true;
              shellAliases.btw = "echo I use nixos btw";
              initExtra = lib.mkIf (cfg.greeter != null) (
                lib.mkAfter ''[[ $- == *i* && -z "$NO_GREETER" ]] && ${cfg.greeter}''
              );
            };

            programs.zsh = {
              enable = true;
              defaultKeymap = "viins";
              history = {
                size = 1000;
                save = 1000;
                path = "${config.home.homeDirectory}/.histfile";
              };
              # Hand-edited zsh lives in config/zsh/zshrc and is sourced from here, so it still
              # needs no rebuild. Parts that Nix owns (the greeter) are ordered around it.
              initContent = lib.mkMerge [
                (lib.mkOrder 1000 ''[ -r "${root}/config/zsh/zshrc" ] && source "${root}/config/zsh/zshrc"'')
                (lib.mkIf (cfg.greeter != null) (
                  lib.mkOrder 1500 ''[[ -o interactive && -z "$NO_GREETER" ]] && ${cfg.greeter}''
                ))
              ];
            };
          };
        }
      )
    ];
  };
}
