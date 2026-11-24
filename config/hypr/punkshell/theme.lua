local colors = require("punkshell.colors")
local c = require("colors")

local function rgba(hex, alpha)
	return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
	general = {
		border_size = 2,
		col = {
			inactive_border = rgba(c.outline),
			active_border = { colors = { rgba(c.primary), rgba(c.secondary) }, angle = 45 },
		},
		gaps_in = 4,
		gaps_out = 4,
	},
	decoration = {
		rounding = 24,
		rounding_power = 1.0,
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
	cursor = {
		default_monitor = "DP-2",
	},
})
