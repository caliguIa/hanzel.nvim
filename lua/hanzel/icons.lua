local M = {}

local ICONS = {
	file = {
		highlight = "HanzelFileIcon",
		text_highlight = "HanzelFile",
		config_key = "file",
	},
	directory = {
		highlight = "HanzelFolderIcon",
		text_highlight = "HanzelDirectory",
		config_key = "directory",
	},
}

---@param name string
---@param icon_type string
---@param config Config
---@return string
function M.get(name, icon_type, config)
	if not config.icons[ICONS[icon_type].config_key] then
		return ""
	end

	local ok, mini = pcall(require, "mini.icons")
	if not ok then
		return ""
	end

	local icon = icon_type == "directory" and mini.get("directory", "default") or mini.get("file", name)

	if not icon then
		return ""
	end

	return string.format("%%#%s#%s%%#%s# ", ICONS[icon_type].highlight, icon, ICONS[icon_type].text_highlight)
end

return M
