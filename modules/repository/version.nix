{ lib, ... }:
{
  options.nixosVersion = lib.mkOption {
    type = lib.types.str;
    default = "26.05";
    description = "Target NixOS release branch used across flake inputs and modules.";
  };
}
