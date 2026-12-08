# The computer called umbra: the features it has, and the files and facts
# that belong to it alone. Each computer gets its own folder in
# modules/hosts/
#
# Switch to it: sudo nixos-rebuild switch --flake .#umbra
{
  hosts.umbra = {
    system = "x86_64-linux";
    bundles = [
      "workstation"
      "user"
      "systemd-boot"
      "luks"
      "graphics"
    ];
    module = {
      imports = [ ./_hardware-configuration.nix ];
      system.stateVersion = "26.05";
      home-manager.sharedModules = [
        {
          neticus = {
            primaryOutput = "DP-2";
            outputs.DP-2.bar = true;
          };
        }
      ];
    };
  };
}
