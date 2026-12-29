local wezterm = require("wezterm")

-- target_triple is a string WezTerm sets at runtime describing the platform,
-- e.g. "x86_64-pc-windows-msvc" or "x86_64-unknown-linux-gnu".
-- string.find returns the match position or nil, so `~= nil` gives us a boolean.
local is_windows = wezterm.target_triple:find("windows") ~= nil

-- Config root per OS: `cond and a or b` is Lua's ternary
-- (safe here because neither string can be nil/false)
local nvim_dir = wezterm.home_dir
  .. (is_windows and "/AppData/Local/nvim" or "/.config/nvim")
-- dofile = run a file by path and return its result
-- (WezTerm has no Neovim module path, so `require` can't find these files)
local palette = dofile(nvim_dir .. "/lua/lavet13/palette.lua")
local naysayer_theme = dofile(nvim_dir .. "/.wezterm/themes/naysayer.lua")

-- Declare the two OS-dependent values as locals FIRST...
local default_prog
local launch_menu

if is_windows then
	local bash = dofile(nvim_dir .. "/lua/lavet13/git-bash.lua")
	-- -i -l: an interactive login shell, like the "Git Bash" shortcut opens;
	-- no bash found: PowerShell, so the window still opens
	default_prog = bash and { bash, "-i", "-l" } or { "powershell.exe" }
	launch_menu = {
		{ label = "Debian", args = { "wsl.exe", "-d", "Debian", "--cd", "~" } },
		-- tmux inside WSL, on demand — mirror of the Linux "tmux" entry
		{
			label = "tmux",
			args = {
				"wsl.exe",
				"-d",
				"Debian",
				"--cd",
				"~",
				"--",
				"zsh",
				"-lic",
				"tmux new-session -A -s main; exec zsh",
			},
		},
	}
else
	default_prog = { "/usr/bin/zsh", "-l" }
	launch_menu = {
		{ label = "zsh", args = { "/usr/bin/zsh", "-l" } },
		{ label = "tmux", args = { "/usr/bin/zsh", "-lic", "tmux new-session -A -s main; exec zsh" } },
	}
end

return {
	-- General appearance
	font = wezterm.font("CaskaydiaMono Nerd Font"),
	-- disable ligatures
	harfbuzz_features = { "calt=0", "clig=0", "liga=0" },
	freetype_load_target = "Light",
	freetype_render_target = "HorizontalLcd",

	window_decorations = "NONE",
	-- window_background_image = "C:/Users/Ivan/Pictures/cyberpunk-2077-video-game-yorha-2b-wallpaper-2000x1333_39.jpg",
	-- Image adjustments
	-- window_background_image_hsb = {
	--   brightness = 0.01,
	--   hue = 1.0,
	--   saturation = 0.2,
	-- },
	initial_rows = 30,
	initial_cols = 120,
	enable_tab_bar = true,
	colors = naysayer_theme.colors(palette),
	window_frame = naysayer_theme.window_frame(palette),

	default_cursor_style = "SteadyBlock",

	-- Shell
	default_prog = default_prog,

	launch_menu = launch_menu,

	-- window_padding = { left = 0, right = 0, top = 0, bottom = 0 },

	scrollback_lines = 10000,

	-- useful when you change font size at runtime with Ctrl+Shift+=/-.
	-- Without it the window resizes instead of reflowing:
	adjust_window_size_when_changing_font_size = false,

	-- Key bindings
	keys = {
		-- Split panes
		{
			key = "|",
			mods = "CTRL|SHIFT",
			action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
		},
		{
			key = " ",
			mods = "CTRL",
			action = wezterm.action.SendKey({ key = " ", mods = "CTRL" }),
		},
		{
			key = "Minus",
			mods = "CTRL|SHIFT",
			action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
		},

		-- Navigating panes
		{ key = "h", mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection("Left") },
		{ key = "l", mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection("Right") },
		{ key = "k", mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection("Up") },
		{ key = "j", mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection("Down") },

		-- -- Resizing panes — ALT+h/j/k/l, amount 3 cols/rows per press
		{ key = "h", mods = "ALT", action = wezterm.action({ AdjustPaneSize = { "Left", 3 } }) },
		{ key = "l", mods = "ALT", action = wezterm.action({ AdjustPaneSize = { "Right", 3 } }) },
		{ key = "k", mods = "ALT", action = wezterm.action({ AdjustPaneSize = { "Up", 3 } }) },
		{ key = "j", mods = "ALT", action = wezterm.action({ AdjustPaneSize = { "Down", 3 } }) },

		-- Create new window
		{ key = "N", mods = "CTRL|SHIFT", action = wezterm.action.SpawnWindow },

		-- Scroll with Ctrl+Shift+u/d (half page, vim-like)
		-- Ctrl+Shift+K        scroll up one line
		-- Ctrl+Shift+J        scroll down one line
		-- Ctrl+Shift+PageUp   scroll up one page
		-- Ctrl+Shift+PageDown scroll down one page
		{
			key = "u",
			mods = "CTRL|SHIFT",
			action = wezterm.action.ScrollByPage(-0.5),
		},
		{
			key = "d",
			mods = "CTRL|SHIFT",
			action = wezterm.action.ScrollByPage(0.5),
		},

		-- Ctrl+Shift+L opens the launcher; arrow keys / typing to filter, Enter to pick.
		{ key = "o", mods = "CTRL|SHIFT", action = wezterm.action.ShowLauncher },
	},
}
