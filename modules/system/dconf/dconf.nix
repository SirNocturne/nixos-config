{
  flake.modules.nixos.system = {
    programs.dconf.enable = true;
  };

  flake.modules.homeManager.system = {
    dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
  };
}
