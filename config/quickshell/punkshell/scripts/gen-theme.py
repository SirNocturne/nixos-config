#!/usr/bin/env python3
"""Generate Hyprland and kitty color files from palette.json."""

import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
palette = json.loads((ROOT / "theme/palette.json").read_text())
ansi = palette.pop("ansi")  # everything left in `palette` is a role color


def write(path, text):
    path = pathlib.Path(path).expanduser()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


# --- Hyprland ---------------------------------------------------------------
body = "\n".join(f'    {k} = "{v}",' for k, v in palette.items())
write(
    "~/nixos-dotfiles/config/hypr/colors.lua",
    f"-- generated from palette.json; do not edit\nreturn {{\n{body}\n}}\n",
)

# --- kitty ------------------------------------------------------------------
kitty = {
    "foreground": palette["text"],
    "background": palette["frame"],  # use "surface" for a lighter terminal
    "selection_foreground": palette["primaryContent"],
    "selection_background": palette["primary"],
    "cursor": palette["secondary"],
    "cursor_text_color": palette["secondaryContent"],
    "url_color": palette["secondary"],
    "active_border_color": palette["primary"],
    "inactive_border_color": palette["outline"],
    "tab_bar_background": palette["frame"],
    "active_tab_foreground": palette["primaryContent"],
    "active_tab_background": palette["primary"],
    "inactive_tab_foreground": palette["textMuted"],
    "inactive_tab_background": palette["surface"],
}

names = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]
for i, n in enumerate(names):
    kitty[f"color{i}"] = ansi[n]
    kitty[f"color{i + 8}"] = ansi["bright" + n.capitalize()]

lines = ["# generated from palette.json; do not edit"]
lines += [f"{k} #{v}" for k, v in kitty.items()]
write("~/nixos-dotfiles/config/kitty/colors.conf", "\n".join(lines) + "\n")
