# Nerd Font for kitty, TUIs and the shell's icons. Swap for whichever family you use.
{
  flake.modules.nixos.fonts = { pkgs, ... }: {
    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  };
}
