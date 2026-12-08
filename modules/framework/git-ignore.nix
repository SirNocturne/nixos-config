# .gitignore is generated from the `git.ignore` list that modules contribute to.
#   nix run .#write-gitignore    regenerate it
#   nix flake check              fails when it is stale
{
  config,
  lib,
  self,
  ...
}:
{
  options.git.ignore = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Lines of the generated .gitignore.";
  };

  config = {
    git.ignore = [
      "result"
      "result-*"
    ];

    perSystem =
      { pkgs, ... }:
      let
        generated = pkgs.writeText ".gitignore" (
          lib.concatLines (lib.sort lib.lessThan (lib.unique config.git.ignore))
        );
        # Only this file, so the check reruns when .gitignore changes and not on every edit.
        committed = builtins.path {
          path = "${self}/.gitignore";
          name = "gitignore";
        };
      in
      {
        packages.write-gitignore = pkgs.writeShellApplication {
          name = "write-gitignore";
          text = "cat ${generated} > .gitignore";
        };
        checks.gitignore = pkgs.runCommand "gitignore-up-to-date" { } ''
          diff ${generated} ${committed}
          touch $out
        '';
      };
  };
}
