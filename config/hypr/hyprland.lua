-- Hyprland configuration: an entry point and drop-in modules.
--
-- Every *.lua file below modules/ is loaded (autoload.lua), in sorted order, and so is
-- everything Nix generates for this machine into hypr-generated/ (monitors, programs,
-- hyprpaper). Add a concern by adding a file; disable one by prefixing its name with _.
-- A module that fails is reported and skipped; the others still load.
--
-- Where things are is decided here, from environment variables with the defaults Nix
-- sets up, so nothing below names a path or a user.

Hypr = {
  home = os.getenv("HOME"),
  mod = "SUPER", -- "Windows" key as main modifier
}
Hypr.root = os.getenv("HYPRLAND_ROOT") or (Hypr.home .. "/.config/hypr")
Hypr.generated = os.getenv("HYPRLAND_GENERATED") or (Hypr.home .. "/.config/hypr-generated")
Hypr.neticus = os.getenv("NETICUS_THEME_DIR") or (Hypr.home .. "/.config/theme/neticus")

local host = io.popen("hostname")
Hypr.hostname = host and host:read("*l") or "unknown"
if host then
  host:close()
end

dofile(Hypr.root .. "/autoload.lua")
