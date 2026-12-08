{ config, ... }:
let
  accounts = config.accounts;
in
{
  flake.modules.homeManager.git =
    { config, lib, ... }:
    let
      account = lib.findFirst (a: a.username == config.home.username) null (lib.attrValues accounts);
      identity = if account == null then { } else lib.filterAttrs (_: value: value != null) account.git;
    in
    {
      programs.git = {
        enable = true;
        settings = {
          init.defaultBranch = "main";
          user = identity;
        };
      };
    };
}
