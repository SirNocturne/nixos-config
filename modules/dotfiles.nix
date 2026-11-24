# Live-editable dotfiles.
#
# `dotfile "hypr"` evaluates to an out-of-store symlink that points straight at
# ~/nixos-dotfiles/config/hypr in your checkout, so edits show up immediately
# with no rebuild. The target is an absolute *string* on purpose: a Nix path
# literal (./config/hypr) would be copied into the store and frozen.
{
  flake.modules.homeManager.base = { config, ... }:
    let
      root = "${config.home.homeDirectory}/nixos-dotfiles/config";
    in {
      _module.args.dotfile = sub:
        config.lib.file.mkOutOfStoreSymlink "${root}/${sub}";
    };
}
