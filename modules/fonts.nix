# Nerd Font for kitty, TUIs and punkshell icons. Swap for whichever family you use.
{
  flake.modules.nixos.desktop = { pkgs, ... }: {
    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  };
}
