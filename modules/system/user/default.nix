{ config, lib, ... }:
let
  accounts = config.accounts;
  homeAspects = config.flake.modules.homeManager;
in
{
  options.accounts = lib.mkOption {
    default = { };
    description = "People who log in.";
    type = lib.types.lazyAttrsOf (
      lib.types.submodule (
        { name, ... }: {
          options = {
            username = lib.mkOption {
              type = lib.types.str;
              default = name;
            };
            description = lib.mkOption {
              type = lib.types.str;
              default = "";
            };
            admin = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Member of wheel.";
            };
            extraGroups = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
            };
            shell = lib.mkOption {
              type = lib.types.enum [
                "bash"
                "zsh"
                "fish"
              ];
              default = "bash";
            };
            hashedPasswordFile = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Path outside the store holding a hashed password (mkpasswd).";
            };
            hosts = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf lib.types.str);
              default = null;
              description = "Hosts this account exists on; null means every host.";
            };
            git = {
              name = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
              };
              email = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
              };
            };
            home = lib.mkOption {
              type = lib.types.deferredModule;
              default = { };
              description = "home-manager configuration for this account alone.";
            };
          };
        }
      )
    );
  };

  config.flake.modules.nixos.user =
    { config, pkgs, ... }:
    let
      here = lib.filterAttrs (
        _: account: account.hosts == null || builtins.elem config.networking.hostName account.hosts
      ) accounts;
      uses = shell: lib.any (account: account.shell == shell) (lib.attrValues here);
    in
    {
      programs.zsh.enable = uses "zsh";
      programs.fish.enable = uses "fish";

      users.users = lib.mapAttrs' (
        _: account:
        lib.nameValuePair account.username {
          isNormalUser = true;
          inherit (account) description hashedPasswordFile;
          extraGroups = account.extraGroups ++ lib.optional account.admin "wheel";
          shell = pkgs.${account.shell};
        }
      ) here;

      home-manager.users = lib.mapAttrs' (
        _: account:
        lib.nameValuePair account.username {
          # dotfiles is plumbing every account's home needs; the rest is the account's choice.
          imports = [
            homeAspects.dotfiles
            account.home
          ];
          home = {
            inherit (account) username;
            homeDirectory = "/home/${account.username}";
            stateVersion = "26.05";
          };
        }
      ) here;
    };
}
