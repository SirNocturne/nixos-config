{
  config,
  inputs,
  ...
}: let
  inherit (config.flake.modules) nixos homeManager;
in {
  flake.nixosConfigurations.noc-node = inputs.nixpkgs.lib.nixosSystem {
    modules = [nixos.noc-node];
  };

  flake.modules.nixos.noc-node = {
    imports = [
      ../../hardware/noc-node.nix
      nixos.core
      nixos.systemd-boot
      nixos.luks
      nixos.networking
      nixos.ssh
      nixos.nvidia
      nixos.desktop
      nixos.glofink
      nixos.neovim
      nixos.home-manager
    ];

    # Pick the home-manager roles this host gets. Drop an entry to opt out
    # (e.g. remove `fastfetch-greeter` to stop fastfetch on terminal start).
    home-manager.users.glofink.imports = with homeManager; [
      base
      glofink
      desktop
      shell
      fastfetch-greeter
      dev
      tui
      punkshell
    ];

    nixpkgs.hostPlatform = "x86_64-linux";
    networking.hostName = "noc-node";
    system.stateVersion = "26.05";
  };
}
