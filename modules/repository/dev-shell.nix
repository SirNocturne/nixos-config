{inputs, ...}: {
  imports = [inputs.git-hooks.flakeModule];

  perSystem = {
    config,
    inputs',
    ...
  }: {
    # treefmt already provides a flake check, so skip the duplicate.
    pre-commit.check.enable = false;

    devShells.default = inputs'.nixpkgs.legacyPackages.mkShell {
      shellHook = config.pre-commit.installationScript;
    };
  };
}
