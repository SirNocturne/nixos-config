{ lib, ... }:
{
  options.nixosVersion = lib.mkOption {
    type = lib.types.str;
    default = "26.11";
    description = "Target NixOS release branch used across flake inputs and modules.";
  };
}
