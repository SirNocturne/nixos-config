# Boot splash: Neticus Shell's, set up for this machine. It draws only on the primary
# monitor (display.monitors).
{
  config,
  inputs,
  lib,
  ...
}:
let
  nixos = config.flake.modules.nixos;
  p = config.theme.palette;
in
{
  flake.modules.nixos.plymouth =
    { config, ... }:
    let
      monitors = lib.attrValues config.display.monitors;
    in
    {
      imports = [
        inputs.neticus.nixosModules.bootSplash
        # Imported for display.monitors.
        nixos.display
      ];

      neticus.bootSplash = {
        enable = true;
        palette = p;
        ignoreOutputs = lib.optionals (lib.any (m: m.primary) monitors) (
          map (m: m.output) (lib.filter (m: !m.primary) monitors)
        );
      };
    };
}
