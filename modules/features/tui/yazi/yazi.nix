# yazi's only live file was theme.toml, which is all colour, so Stylix owns it now:
# programs.yazi.enable is what switches Stylix's yazi target on. To live-edit yazi.toml
# or keymap.toml later, link just those files:
#   xdg.configFile."yazi/yazi.toml".source = dotfile "yazi/yazi.toml";
{
  flake.modules.homeManager.yazi = {
    programs.yazi.enable = true;
  };
}
