local wezterm = require("wezterm")

-- Use the config builder object if using a newer version of wezterm
local config
if wezterm.config_builder then
	config = wezterm.config_builder()
else
	config = {}
end

-- =========================================================
-- Modules (each exports apply_to_config(config))
-- =========================================================
require("appearance").apply_to_config(config)
require("behavior").apply_to_config(config)
require("keybindings").apply_to_config(config)

return config
