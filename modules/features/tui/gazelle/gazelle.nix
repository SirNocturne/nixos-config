# Gazelle (NetworkManager TUI) comes from its own flake, not nixpkgs.
#
# Its theme is a file in its config directory, so the directory can't be one live link:
# config.json is linked live, theme.toml is generated from the palette.
{
  config,
  inputs,
  lib,
  ...
}:
let
  p = config.theme.palette;
  c = name: ''"#${p.${name}}"'';
in
{
  flake-file.inputs.gazelle = {
    url = lib.mkDefault "github:Zeus-Deus/gazelle-tui";
  };

  flake.modules.homeManager.gazelle =
    {
      pkgs,
      dotfile,
      ...
    }:
    {
      home.packages = [
        inputs.gazelle.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      xdg.configFile."gazelle/config.json".source = dotfile "gazelle/config.json";

      xdg.configFile."gazelle/theme.toml".text = ''
        [colors.primary]
        foreground = ${c "code"}
        background = ${c "void"}

        [colors.normal]
        black = ${c "raised"}
        red = ${c "signalHot"}
        green = ${c "green"}
        yellow = ${c "orange"}
        blue = ${c "blue"}
        magenta = ${c "magenta"}
        cyan = ${c "cyanDim"}
        white = ${c "dim"}

        [colors.bright]
        black = ${c "faint"}
        red = ${c "signal"}
        green = ${c "green"}
        yellow = ${c "amber"}
        blue = ${c "blue"}
        magenta = ${c "magenta"}
        cyan = ${c "cyan"}
        white = ${c "ink"}
      '';
    };
}
