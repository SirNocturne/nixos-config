{
  config,
  lib,
  self,
  ...
}:
let
  hm = config.flake.modules.homeManager;
  p = config.theme.palette;

  # The NixOS snowflake in braille dots, coloured like the boot splash: the art marks its
  # alternating arms $1 and $2.
  logo = [
    p.signal
    p.ink
  ];
  logoFlags = [
    "--logo-type"
    "file"
    "--logo"
    "${self}/config/fastfetch/nixos-dots.txt"
  ]
  ++ lib.concatLists (
    lib.imap1 (i: hex: [
      "--logo-color-${toString i}"
      "#${hex}"
    ]) logo
  );
in
{
  flake.modules.homeManager.fastfetch =
    {
      config,
      lib,
      pkgs,
      dotfile,
      ...
    }:
    let
      # Flags, so the logo and its colours follow theme.palette while config.jsonc stays live-editable.
      # They override the file.
      fastfetch = pkgs.symlinkJoin {
        name = "fastfetch-neticus";
        paths = [ pkgs.fastfetch ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/fastfetch --add-flags ${lib.escapeShellArg (lib.escapeShellArgs logoFlags)}
        '';
        meta.mainProgram = "fastfetch";
      };
    in
    {
      imports = [ hm.shell ];

      options.fastfetch.greeter = lib.mkEnableOption "fastfetch as the shell greeter";

      config = {
        home.packages = [ fastfetch ];
        xdg.configFile."fastfetch".source = dotfile "fastfetch";
        shell.greeter = lib.mkIf config.fastfetch.greeter (lib.getExe fastfetch);
      };
    };
}
