# Boot splash in the Neticus colours: a quiet console, a themed LUKS prompt, and no
# black flash on the way to the greeter. Needs the theme aspect (Stylix).
#
# Press Esc during boot to see the log.
{
  config,
  inputs,
  lib,
  ...
}:
let
  p = config.theme.palette;
  channel = i: toString (lib.fromHexString (builtins.substring (2 * i) 2 p.void) / 255.0);
in
{
  flake.modules.nixos.plymouth =
    { config, pkgs, ... }:
    let
      fonts = "${inputs.neticus.lib.fonts pkgs}/share/fonts/truetype";

      theme =
        pkgs.runCommand "plymouth-theme-neticus"
          {
            nativeBuildInputs = [ pkgs.imagemagick ];
            inherit (p)
              ink
              muted
              off
              surface
              signal
              signalHot
              signalDim
              signalDeep
              ;
            dotFont = "${fonts}/Doto[ROND,wght].ttf";
            sansFont = "${fonts}/ChakraPetch-Medium.ttf";
            script = pkgs.replaceVars ./_neticus.script {
              bgR = channel 0;
              bgG = channel 1;
              bgB = channel 2;
            };
          }
          ''
            source ${./_theme.sh}
          '';
    in
    {
      options.bootSplash.earlyKms = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Load the NVIDIA driver in the initrd, so the passphrase prompt is drawn at native
          resolution on every monitor. Makes the initrd much bigger.
        '';
      };

      config = {
        boot.plymouth = {
          enable = true;
          theme = "neticus";
          themePackages = [ theme ];
        };

        # Otherwise Stylix installs its own splash.
        stylix.targets.plymouth.enable = false;

        boot = {
          initrd.kernelModules =
            lib.mkIf (config.bootSplash.earlyKms && lib.elem "nvidia" config.services.xserver.videoDrivers)
              [
                "nvidia"
                "nvidia_modeset"
                "nvidia_uvm"
                "nvidia_drm"
              ];

          consoleLogLevel = 3;
          kernelParams = [
            "quiet"
            "udev.log_level=3"
            "systemd.show_status=auto"
            "vt.global_cursor_default=0"
          ];
        };

        # Leave the splash on screen until the greeter draws over it.
        systemd.services.plymouth-quit.serviceConfig.ExecStart = [
          ""
          "-${lib.getExe' config.boot.plymouth.package "plymouth"} quit --retain-splash"
        ];
      };
    };
}
