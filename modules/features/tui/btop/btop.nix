# btop in the cybr-btop style (github.com/cybrcore/cybr-btop): every box red, grey text,
# dark red dividers, red selection, and the usual green/yellow/orange, cyan, blue and violet
# gradients, all from the palette. Stylix's btop target stays off (see system/theme).
{
  config,
  colour,
  ...
}:
let
  p = config.theme.palette;
  h = colour.hash;
  dark = hue: colour.tint hue 0.4;

  gradient = name: start: mid: end: ''
    theme[${name}_start]="${start}"
    theme[${name}_mid]="${mid}"
    theme[${name}_end]="${end}"
  '';

  theme = ''
    # Generated from theme.palette (modules/features/tui/btop).
    theme[main_bg]="${h p.void}"
    theme[main_fg]="${h p.muted}"
    theme[title]="${h p.muted}"

    theme[hi_fg]="${h p.cyanDim}"
    theme[selected_bg]="${h p.signal}"
    theme[selected_fg]="${h p.void}"
    theme[proc_misc]="${h p.signal}"

    theme[inactive_fg]="${colour.tint p.signal 0.4}"
    theme[meter_bg]="${h p.raised}"
    theme[div_line]="${colour.tint p.signal 0.4}"

    theme[graph_bg]="${h p.void}"
    theme[graph_text]="${h p.signal}"
    theme[mem_box]="${h p.signal}"
    theme[net_box]="${h p.signal}"
    theme[proc_box]="${h p.signal}"
    theme[cpu_box]="${h p.signal}"

    ${gradient "temp" (h p.green) (h p.amber) (h p.orange)}
    ${gradient "cpu" (h p.signal) (colour.tint p.signal 0.4) (colour.tint p.signal 0.4)}
    ${gradient "free" (h p.green) (h p.green) (dark p.green)}
    ${gradient "cached" (h p.cyanDim) (h p.cyanDim) (dark p.cyanDim)}
    ${gradient "available" (h p.green) (h p.green) (dark p.green)}
    ${gradient "used" (h p.green) (h p.amber) (h p.signal)}
    ${gradient "download" (h p.blue) (h p.blue) (dark p.blue)}
    ${gradient "upload" (h p.magenta) (h p.magenta) (dark p.magenta)}
    ${gradient "process" (h p.signal) (h p.amber) (h p.orange)}
  '';
in
{
  flake.modules.homeManager.btop = {
    programs.btop = {
      enable = true;
      settings = {
        color_theme = "neticus";
        # Let the terminal's background (and its opacity) show, with square box corners.
        theme_background = false;
        rounded_corners = false;
        update_ms = 700;
        show_uptime = true;
      };
      themes.neticus = theme;
    };
  };
}
