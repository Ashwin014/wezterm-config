-- Appearance: font, window styling, padding, background image options
local wezterm = require("wezterm")

local module = {}

function module.apply_to_config(config)
	-- Font
	config.font = wezterm.font("JetBrains Mono")
	-- config.font = wezterm.font("Fira Code")
	-- config.font = wezterm.font("Annotation Mono")
	-- config.font = wezterm.font("Kode Mono")
	-- config.font = wezterm.font("0xProto Nerd Font")
	-- config.font = wezterm.font("Lilex Nerd Font")
	-- config.font = wezterm.font("Hurmit Nerd Font")
	-- config.font = wezterm.font("VictorMono NF")
	-- config.font = wezterm.font("psudoFont Liga Mono")
	-- config.font = wezterm.font("Fragment Mono")
	-- config.font = wezterm.font("Buena Mono")
	config.font_size = 11.0

	-- Color presets: add dark and light colors for the themes you use regularly.
	-- Each variant sets background, foreground, and cursor colors for readability.
	local background_presets = {
		ember = {
			dark = {
				background = "#1c1b19",
				foreground = "#d8d0c0",
				cursor_bg = "#d8d0c0",
				cursor_fg = "#1c1b19",
			},
			light = {
				background = "#e6dac4",
				foreground = "#1c1b19",
				cursor_bg = "#1c1b19",
				cursor_fg = "#e6dac4",
			},
		},
		vscode = {
			dark = {
				background = "#1f1f1f",
				foreground = "#d4d4d4",
				cursor_bg = "#ffffff",
				cursor_fg = "#1f1f1f",
			},
			light = {
				background = "#ffffff",
				foreground = "#1f1f1f",
				cursor_bg = "#1f1f1f",
				cursor_fg = "#ffffff",
			},
		},
		soviet = {
			dark = {
				background = "#292727",
				foreground = "#ddd0b8",
				cursor_bg = "#ddd0b8",
				cursor_fg = "#292727",
			},
			light = {
				background = "#ddd0b8",
				foreground = "#292727",
				cursor_bg = "#292727",
				cursor_fg = "#ddd0b8",
			},
		},
		mellifluous = {
			dark = {
				background = "#1a1a1a",
				foreground = "#d9d9d9",
				cursor_bg = "#d9d9d9",
				cursor_fg = "#1a1a1a",
			},
			light = {
				background = "#d9d9d9",
				foreground = "#1a1a1a",
				cursor_bg = "#1a1a1a",
				cursor_fg = "#d9d9d9",
			},
		},
		-- Helix themes
		onedark = {
			dark = {
				background = "#282c34",
				foreground = "#abb2bf",
				-- cursor_bg = "#abb2bf",
				cursor_bg = "#ffffff",
				cursor_fg = "#282c34",
			},
			light = {
				background = "#282c34",
				foreground = "#abb2bf",
				-- cursor_bg = "#abb2bf",
				cursor_bg = "#ffffff",
				cursor_fg = "#282c34",
			},
		},

		compline = {
			dark = {
				background = "#1a1d21",
				foreground = "#f0efeb",
				cursor_bg = "#f0efeb",
				cursor_fg = "#a1d21",
			},
			light = {
				background = "#1a1d21",
				foreground = "#f0efeb",
				cursor_bg = "#f0efeb",
				cursor_fg = "#a1d21",
			},
		},
	}

	-- Change this to match your current neovim theme (use a key from the table above).
	-- You can also override without editing this file via env vars:
	--   WEZTERM_BACKGROUND_PRESET=catppuccin
	local theme_preset = os.getenv("WEZTERM_BACKGROUND_PRESET") or "mellifluous"

	local function colors_for_appearance(appearance)
		local preset = background_presets[theme_preset] or background_presets.ember
		if appearance and appearance:find("Dark") then
			return preset.dark
		end
		return preset.light
	end

	local function apply_appearance_colors(target, desired)
		local changed = false
		for k, v in pairs(desired) do
			if target[k] ~= v then
				target[k] = v
				changed = true
			end
		end
		return changed
	end

	local function get_system_appearance()
		if wezterm.gui then
			local ok, res = pcall(wezterm.gui.get_appearance)
			if ok and res then
				return res
			end
		end
		return nil
	end

	local function sync_appearance_colors(window)
		local appearance = get_system_appearance()
		if not appearance then
			return
		end
		local desired = colors_for_appearance(appearance)
		local overrides = window:get_config_overrides() or {}
		local current = overrides.colors
		if not current then
			current = {}
			for k, v in pairs(window:effective_config().colors or {}) do
				current[k] = v
			end
		end
		if apply_appearance_colors(current, desired) then
			overrides.colors = current
			window:set_config_overrides(overrides)
		end
	end

	local system_appearance = get_system_appearance() or "Light"
	config.colors = config.colors or {}
	apply_appearance_colors(config.colors, colors_for_appearance(system_appearance))

	-- Live update theme colors when the OS theme changes.
	wezterm.on("window-config-reloaded", function(window, pane)
		sync_appearance_colors(window)
	end)

	-- Polling fallback: keep theme colors in sync with the system theme.
	-- Throttled to run every 5th update-status event (~every 5s) to reduce CPU overhead.
	local _update_status_tick = 0
	wezterm.on("update-status", function(window, pane)
		_update_status_tick = _update_status_tick + 1
		if _update_status_tick % 5 ~= 0 then
			return
		end
		sync_appearance_colors(window)
	end)

	-- Window styling
	config.adjust_window_size_when_changing_font_size = false
	-- config.window_background_opacity = 0.98
	config.window_decorations = "RESIZE"
	config.hide_tab_bar_if_only_one_tab = true
	config.window_padding = {
		left = 0,
		right = 0,
		top = 0,
		bottom = 0,
	}

	config.enable_scroll_bar = false

	-- Enable Windows backdrop effects (Windows 11)
	-- config.win32_system_backdrop = "Acrylic" -- Options: 'Acrylic', 'Mica', 'Tabbed'

	-- Enable macOS native blur
	-- config.macos_window_background_blur = 20
end

return module
