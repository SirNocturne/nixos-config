{ self, ... }:

{
  flake.modules.nixos.system = {
    imports = with self.modules.nixos; [
      audio
      bootloader
      encrypt
      graphics
      login
      network
      nh
    ];
  };
}
