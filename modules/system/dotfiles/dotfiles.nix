# Live-editable dotfiles.
#
# `dotfile "kitty"` is an out-of-store symlink to <root>/config/kitty in your checkout, so
# edits show up with no rebuild. The target is an absolute *string* on purpose: a Nix path
# literal would be copied into the store and frozen (the option's type rejects one).
#
# Where the checkout lives is stated once, in `dotfiles.root`, and exported as
# $NIXOS_CONFIG_ROOT for everything that runs later (shells, scripts, Lua and QML), so
# nothing else spells the location out.
{
  flake.modules.homeManager.dotfiles =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.dotfiles;
    in
    {
      options.dotfiles.root = lib.mkOption {
        type = lib.types.str;
        default = "${config.home.homeDirectory}/nixos-config";
        defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/nixos-config"'';
        example = "/home/me/src/nixos-config";
        description = "Absolute path of this repository's checkout.";
      };

      config = {
        assertions = [
          {
            assertion = lib.hasPrefix "/" cfg.root;
            message = "dotfiles.root must be an absolute path, got `${cfg.root}`.";
          }
        ];

        _module.args.dotfile = sub: config.lib.file.mkOutOfStoreSymlink "${cfg.root}/config/${sub}";

        home.sessionVariables.NIXOS_CONFIG_ROOT = cfg.root;
        systemd.user.sessionVariables.NIXOS_CONFIG_ROOT = cfg.root;
      };
    };
}
