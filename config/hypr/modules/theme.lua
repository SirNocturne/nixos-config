-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Colours and geometry come from the Neticus design tokens, which Nix generates
-- (neticus-shell: theme/palette.nix). Change the look there, not here.
local c = dofile(Hypr.neticus .. "/colors.lua")
local g = dofile(Hypr.neticus .. "/geometry.lua")

local function rgba(hex, alpha)
  return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

hl.config({
  general = {
    border_size = g.windows.border,
    col = {
      inactive_border = rgba(c.line),
      active_border = { colors = { rgba(c.signal), rgba(c.signalDim) }, angle = 45 },
    },
    gaps_in = g.windows.gapsIn,
    gaps_out = g.windows.gapsOut,
  },
  decoration = {
    rounding = g.windows.rounding,
    rounding_power = g.windows.roundingPower or 1.0, -- 1.0 cuts the corner diagonally: a chamfer
    active_opacity = 1,
    inactive_opacity = 1,
    blur = {
      enabled = true,
      size = 2,
      passes = 2,
      noise = 0.05,
      ignore_opacity = true,
      new_optimizations = true,
      xray = false,
      popups = true,
    },
    shadow = {
      enabled = false,
    },
    dim_inactive = false,
  },
  misc = {
    background_color = rgba(c.void), -- what shows until the wallpaper is up
  },
  cursor = {
    default_monitor = Hypr.primary,
  },
})
