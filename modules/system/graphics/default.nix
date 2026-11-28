{ self, ... }:

{
  flake.modules.nixos.graphics = {
    imports = with self.modules.nixos; [
      nvidia
    ];
  };
}
