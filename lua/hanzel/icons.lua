local M = {}

---@alias IconProvider "mini.icons"|"nvim-web-devicons"|"nerd-fonts"
---@alias IconType "file"|"directory"

---@class IconHighlightGroups
---@field icon string
---@field text string

---@type table<string, fun(): boolean>
local providers = {
	["mini.icons"] = function()
		return pcall(require, "mini.icons")
	end,
	["nvim-web-devicons"] = function()
		return pcall(require, "nvim-web-devicons")
	end,
}

---@type table<IconType, IconHighlightGroups>
local highlight_groups = {
	file = {
		icon = "HanzelFileIcon",
		text = "HanzelFile",
	},
	directory = {
		icon = "HanzelFolderIcon",
		text = "HanzelDirectory",
	},
}

---@param name string
---@param type IconType
---@param config IconsConfig
---@return string
function M.get(name, type, config)
	if not (config.enabled and config[type]) then
		return ""
	end

	local provider = providers[config.provider]
	if not provider or not provider() then
		return ""
	end

	local icon = M.get_from_provider(config.provider, name, type)
	return icon and M.format_icon(icon, type) or ""
end

---@param provider IconProvider
---@param name string
---@param type IconType
---@return string?
function M.get_from_provider(provider, name, type)
	if provider == "mini.icons" then
		local mini = require("mini.icons")
		return type == "directory" and mini.get("directory", "default") or mini.get("file", name)
	elseif provider == "nvim-web-devicons" then
		local devicons = require("nvim-web-devicons")
		return type == "directory" and devicons.get_icon_by_filetype("directory") or devicons.get_icon(name)
	end
end

---@param icon string
---@param type IconType
---@return string
function M.format_icon(icon, type)
	local groups = highlight_groups[type]
	return string.format("%%#%s#%s%%#%s# ", groups.icon, icon, groups.text)
end

return M
