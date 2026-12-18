# Theme: the Neticus design tokens (from the neticus flake), applied to the desktop by
# Stylix. Specialised things stay out of Stylix: the shell and Hyprland read the tokens
# themselves (see features/desktop/neticus).
#
# Change a colour for this machine from any module:
#   theme.palette.signal = "ff0044";
{
  config,
  inputs,
  lib,
  ...
}:
let
  neticus = inputs.neticus.lib;
in
{
  options.theme.palette = lib.mapAttrs (
    _: default:
    lib.mkOption {
      type = lib.types.strMatching "[0-9a-fA-F]{6}";
      inherit default;
      description = "Six hex digits, no #.";
    }
  ) neticus.tokens.palette;

  config.flake-file.inputs.stylix = {
    url = "github:nix-community/stylix/release-${config.nixosVersion}";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  config.flake.modules.nixos.theme = { pkgs, ... }: {
    imports = [ inputs.stylix.nixosModules.stylix ];

    # Doto and Chakra Petch, for the shell, without making either the system's sans-serif.
    fonts.packages = [ (neticus.fonts pkgs) ];

    stylix = {
      enable = true;
      polarity = "dark";
      base16Scheme = neticus.mkBase16 { palette = config.theme.palette; };

      # Only the monospace face is Stylix's choice. The sans-serif stays the system default
      # (Firefox and GTK apps use it); Chakra Petch and Doto are the shell's, installed below.
      fonts = {
        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = neticus.tokens.fonts.mono;
        };
        sizes = {
          terminal = 11;
          applications = 11;
          desktop = 10;
          popups = 10;
        };
      };

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };

      opacity.popups = 0.92;
    };
  };

  # Specialised: Hyprland is configured by hand, with colours from the tokens. (Targets
  # for programs live on the home-manager side; bundles attach this to every user.)
  # Specialised: these are themed from the tokens by hand, not by Stylix.
  config.flake.modules.homeManager.theme = {
    stylix.targets.hyprland.enable = false;
    stylix.targets.starship.enable = false;
    stylix.targets.btop.enable = false;
  };
}
