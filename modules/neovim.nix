# Installs the Neovim build from the separate `nvim` repo (flake input).
# `inputs'` is the per-system view of the inputs, so no ${system} plumbing.
{ moduleWithSystem, ... }: {
  flake.modules.nixos.neovim = moduleWithSystem (
    { inputs', ... }:
    { ... }: {
      environment.systemPackages = [ inputs'.nvim.packages.default ];
    }
  );
}
