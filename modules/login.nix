{
  flake.modules.nixos.desktop = {
    services.displayManager.ly = {
      enable = true;
      settings.animation = "matrix";
    };
  };
}
