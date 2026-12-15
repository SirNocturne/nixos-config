{
  # Names (lib.getName) of what the proprietary driver needs; see framework/unfree.nix.
  unfree.packages = [
    "nvidia-x11"
    "nvidia-kernel-modules"
    "nvidia-settings"
    "nvidia-persistenced"
  ];

  flake.modules.nixos.nvidia =
    { config, lib, ... }:
    let
      cfg = config.graphics.nvidia;
    in
    {
      options.graphics.nvidia.open = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Use NVIDIA's open kernel modules (Turing and newer).";
      };

      config = lib.mkIf (builtins.elem "nvidia" config.graphics.vendors) {
        services.xserver.videoDrivers = [ "nvidia" ];
        hardware.nvidia = {
          modesetting.enable = true;
          nvidiaSettings = true;
          inherit (cfg) open;
          package = config.boot.kernelPackages.nvidiaPackages.stable;
        };
      };
    };
}
