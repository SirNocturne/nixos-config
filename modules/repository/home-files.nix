# home-manager cannot install a file inside a directory that is itself a link (a live
# out-of-store symlink, or any non-recursive directory link): the build dies with
# "Error installing file ... outside $HOME", and only on the first such file. This finds
# all of them at evaluation time. A parent with recursive = true is fine.
{
  config,
  lib,
  ...
}:
let
  collisions =
    files:
    let
      entries = lib.filter (entry: entry.enable) (lib.attrValues files);
      inside = parent: child: lib.hasPrefix "${parent.target}/" child.target;
    in
    lib.concatMap (
      parent:
      map (child: "${parent.target} is a link, and ${child.target} is inside it") (
        lib.filter (inside parent) entries
      )
    ) (lib.filter (entry: !entry.recursive) entries);

  problems = lib.concatLists (
    lib.mapAttrsToList (
      host: system:
      lib.concatLists (
        lib.mapAttrsToList (
          user: homeConfig: map (problem: "${host}/${user}: ${problem}") (collisions homeConfig.home.file)
        ) system.config.home-manager.users
      )
    ) config.flake.nixosConfigurations
  );
in
{
  perSystem = { pkgs, ... }: {
    checks.home-files =
      if problems == [ ] then
        pkgs.runCommand "home-files" { } "touch $out"
      else
        pkgs.runCommand "home-files" { } ''
          cat >&2 <<'MESSAGE'
          ${lib.concatLines problems}
          MESSAGE
          exit 1
        '';
  };
}
