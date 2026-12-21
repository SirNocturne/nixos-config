# The only file that names this person: the account, and which home-manager aspects
# this person gets. Another account lists its own.
{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  accounts.glofink = {
    description = "Gregory";
    admin = true;
    extraGroups = [ "networkmanager" ];
    shell = "zsh";
    git = {
      name = "Sir Nocturne";
      email = "sirnocturne@gmail.com";
    };
    home = { config, ... }: {
      imports = with hm; [
        terminal
        tui
        desktop
        dev
      ];
      fastfetch.greeter = true;

      neticus.liveSource = "${config.home.homeDirectory}/projects/neticus-shell/shell";
    };
  };
}
