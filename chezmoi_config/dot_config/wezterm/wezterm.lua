local wezterm = require("wezterm")

local config = wezterm.config_builder()

-- Editor settings
config.initial_rows = 32
config.initial_cols = 150
config.default_prog = { "zsh", "-l" }
config.window_decorations = "RESIZE"

config.window_padding = { left = 8, right = 8, top = 8, bottom = 5 }
-- Tab Appearance
config.enable_tab_bar = false

-- Font settings
config.font_size = 13

-- Color scheme
-- config.color_scheme_dirs = { os.getenv("HOME") .. "/.config/wezterm/colors" }
config.color_scheme = "Catppuccin Macchiato"

local blue = "#8aadf4"
local base = "#24273a"

config.colors = {
	cursor_bg = blue,
	cursor_border = blue,
	cursor_fg = base,
}

-- Keybindings

config.keys = {
	{
		key = "n",
		mods = "OPT",
		action = wezterm.action.SendString("~"),
	},
	{
		key = "-",
		mods = "OPT|SHIFT",
		action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
}

return config
