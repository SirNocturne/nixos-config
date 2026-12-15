{
  flake.modules.homeManager.dev-tools = { pkgs, ... }: {
    home.packages = with pkgs; [
      ripgrep
      nil
      nixpkgs-fmt
      nodejs
      gcc
    ];
  };
}
