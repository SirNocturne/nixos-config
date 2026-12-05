# Optional feature = optional import. Hosts that list
# `homeManager.fastfetch-greeter` get fastfetch in every new interactive zsh;
# hosts that don't, don't. Requires the conf.d loop line in your live .zshrc
# (see modules/shell.nix). Skip it for one shell with:  NO_FASTFETCH=1 zsh
{
  flake.modules.homeManager.fastfetch-greeter = {
    xdg.configFile."zsh/conf.d/50-fastfetch.zsh".text = ''
      if [[ -o interactive && -z "$NO_FASTFETCH" ]] && (( $+commands[fastfetch] )); then
        fastfetch
      fi
    '';
  };
}
