# Gazelle (NetworkManager TUI) comes from its own flake, not nixpkgs.
{inputs, ...}: {
  flake.modules.homeManager.tui = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [
      inputs.gazelle.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    xdg.configFile."gazelle".source = dotfile "gazelle";
  };
}
