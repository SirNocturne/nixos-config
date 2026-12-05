{
  flake.modules.nixos.core = {pkgs, ...}: {
    nix.settings.experimental-features = ["nix-command" "flakes"];
    time.timeZone = "America/Chicago";
    environment.systemPackages = with pkgs; [vim wget git];
  };
}
