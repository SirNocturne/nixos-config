{
  flake.modules.nixos.amd =
    { config, lib, ... }:
    {
      config = lib.mkIf (builtins.elem "amd" config.graphics.vendors) {
        services.xserver.videoDrivers = [ "amdgpu" ];
        # Load amdgpu in the initrd, so the console and the LUKS prompt use it from the start.
        hardware.amdgpu.initrd.enable = lib.mkDefault true;
      };
    };
}
