# Gazelle (NetworkManager TUI) comes from its own flake, not nixpkgs.
{ inputs, lib, ... }: {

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

      xdg.configFile."gazelle".source = dotfile "gazelle";
    };
}
