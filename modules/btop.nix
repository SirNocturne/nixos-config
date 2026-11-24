{config, ...}: let
  p = config.theme.palette;
  grad = name: a: b: c: ''
    theme[${name}_start]="${a}"
    theme[${name}_mid]="${b}"
    theme[${name}_end]="${c}"
  '';
in {
  flake.modules.homeManager.tui = {
    pkgs,
    dotfile,
    ...
  }: {
    home.packages = [pkgs.btop];

    # File-level link (not the whole dir) so the generated theme can live in btop/themes.
    # In your live btop.conf set:  color_theme = "punkshell"
    xdg.configFile."btop/btop.conf".source = dotfile "btop/btop.conf";
    xdg.configFile."btop/themes/punkshell.theme".text = ''
      theme[main_bg]="${p.bg}"
      theme[main_fg]="${p.fg}"
      theme[title]="${p.fg}"
      theme[hi_fg]="${p.primary}"
      theme[selected_bg]="${p.surfaceHi}"
      theme[selected_fg]="${p.accent}"
      theme[inactive_fg]="${p.fgDim}"
      theme[graph_text]="${p.fgDim}"
      theme[meter_bg]="${p.border}"
      theme[proc_misc]="${p.secondary}"
      theme[cpu_box]="${p.primary}"
      theme[mem_box]="${p.secondary}"
      theme[net_box]="${p.accent}"
      theme[proc_box]="${p.magenta}"
      theme[div_line]="${p.border}"
      ${grad "temp" p.ok p.warn p.error}
      ${grad "cpu" p.secondary p.accent p.primary}
      ${grad "free" p.ok p.secondaryDim p.info}
      ${grad "cached" p.secondaryDim p.info p.magenta}
      ${grad "available" p.ok p.accent p.warn}
      ${grad "used" p.secondary p.magenta p.primary}
      ${grad "download" p.secondaryDim p.secondary p.accent}
      ${grad "upload" p.primaryDim p.primary p.magenta}
    '';
  };
}
