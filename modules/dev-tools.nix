{
  flake.modules.homeManager.dev = {pkgs, ...}: {
    home.packages = with pkgs; [ripgrep nil nixpkgs-fmt nodejs gcc];
  };
}
