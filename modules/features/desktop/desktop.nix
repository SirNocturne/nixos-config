# The desktop: the compositor, the shell, the theme, and what a graphical session needs.
# A composite aspect is plain imports; the user decides who gets the home-manager half.
{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.desktop.imports = with nixos; [
    hyprland
    neticus
    theme
    firefox
    login
    fonts
    audio
    dconf
  ];
  flake.modules.homeManager.desktop.imports = with hm; [
    hyprland
    neticus
    theme
    dconf
  ];
}
