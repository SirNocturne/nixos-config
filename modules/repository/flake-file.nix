# flake.nix is generated from the `flake-file.*` options declared across modules.
#   nix run .#write-flake    regenerate it
#   nix flake check          fails when it is stale
{ inputs, config, ... }: {
  imports = [ inputs.flake-file.flakeModules.dendritic ];

  flake-file.inputs = {
    flake-file.url = "github:denful/flake-file";
  };

  flake-file = {
    description = "Dendritic NixOS config";
    inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-${config.nixosVersion}";
    formatter = pkgs: pkgs.alejandra;
  };
}
