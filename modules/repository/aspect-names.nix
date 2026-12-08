# Convention: a file in features/ or system/ defines only aspects named after
# the folder that contains it (features/terminal/kitty/*.nix -> `kitty`).
# Folders above that only group. Files and folders starting with _ and *.pkg.nix
# are ignored, like import-tree ignores them.
{
  lib,
  self,
  ...
}:
let
  root = "${self}/modules";
  relative = file: lib.removePrefix "${root}/" (toString file);

  files = lib.concatMap (kind: lib.filesystem.listFilesRecursive (root + "/${kind}")) [
    "features"
    "system"
  ];
  modules = lib.filter (
    file:
    let
      path = relative file;
    in
    lib.hasSuffix ".nix" path
    && !(lib.hasSuffix ".pkg.nix" path)
    && !(lib.hasPrefix "_" (baseNameOf file))
    && !(lib.hasInfix "/_" path)
  ) files;

  aspectsDefinedBy =
    file:
    lib.pipe (builtins.readFile file) [
      (builtins.split "flake\\.modules\\.(nixos|homeManager)\\.([A-Za-z0-9_-]+)")
      (lib.filter builtins.isList)
      (map (match: builtins.elemAt match 1))
      lib.unique
    ];

  problems = lib.concatMap (
    file:
    let
      folder = baseNameOf (dirOf file);
    in
    map (aspect: "${relative file}: defines `${aspect}`, expected `${folder}`") (
      lib.filter (aspect: aspect != folder) (aspectsDefinedBy file)
    )
  ) modules;
in
{
  perSystem = { pkgs, ... }: {
    checks.aspect-names =
      if problems == [ ] then
        pkgs.runCommand "aspect-names" { } "touch $out"
      else
        pkgs.runCommand "aspect-names" { } ''
          cat >&2 <<'MESSAGE'
          ${lib.concatLines problems}
          MESSAGE
          exit 1
        '';
  };
}
