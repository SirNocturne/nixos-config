# Git hook and dev shell. `nix develop` installs the hook.
{ inputs, lib, ... }: {
  imports = [ (inputs.git-hooks.flakeModule or { }) ];

  flake-file.inputs.git-hooks = {
    url = lib.mkDefault "github:cachix/git-hooks.nix";
    inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
  };

  git.ignore = [ ".pre-commit-config.yaml" ];

  perSystem =
    {
      config,
      pkgs,
      ...
    }:
    {
      pre-commit = {
        # treefmt already provides a flake check.
        check.enable = false;
        settings.hooks.treefmt.enable = true;
      };

      devShells.default = pkgs.mkShell {
        shellHook = config.pre-commit.installationScript;
      };
    };
}
