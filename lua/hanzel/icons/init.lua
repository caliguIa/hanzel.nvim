local ICONS = require("hanzel.icons.constants")
local dependencies = require("hanzel.utils.dependencies")

local M = {}

---@param name string
---@param icon_type string
---@param config Config
---@return string
function M.get(name, icon_type, config)
	if not config.icons[ICONS[icon_type].config_key] then
		return ""
	end

	if not dependencies.has_mini_icons() then
		return ""
	end

	local mini = require("mini.icons")
	local icon = icon_type == "directory" and mini.get("directory", "default") or mini.get("file", name)

	if not icon then
		return ""
	end

	return string.format("%%#%s#%s%%#%s# ", ICONS[icon_type].highlight, icon, ICONS[icon_type].text_highlight)
end

return M
