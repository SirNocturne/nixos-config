{ config, ... }:
let
  hm = config.flake.modules.homeManager;
  p = config.theme.palette;

  # The NixOS logo has six parts (the arms of the snowflake); alternate two reds.
  logo = [
    p.signalDim
    p.cyanDim
    p.signalDim
    p.cyanDim
    p.signalDim
    p.cyanDim
  ];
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
      # Flags, so the colours follow theme.palette while config.jsonc stays live-editable.
      # They override the file.
      fastfetch = pkgs.symlinkJoin {
        name = "fastfetch-neticus";
        paths = [ pkgs.fastfetch ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/fastfetch --add-flags ${
            lib.escapeShellArg (
              lib.escapeShellArgs (
                lib.concatLists (
                  lib.imap1 (i: hex: [
                    "--logo-color-${toString i}"
                    "#${hex}"
                  ]) logo
                )
              )
            )
          }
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
