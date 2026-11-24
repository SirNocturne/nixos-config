{
  flake.modules.nixos.desktop = {
    programs.dconf.enable = true;
  };

  flake.modules.homeManager.desktop = {
    dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
  };
}
