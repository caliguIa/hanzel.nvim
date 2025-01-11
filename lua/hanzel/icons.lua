local M = {}

---@alias IconProvider "mini.icons"|"nvim-web-devicons"|"nerd-fonts"
---@alias IconType "file"|"directory"

---@class IconProviderConfig
---@field get_icon fun(name: string, type: IconType): string?

---@type table<string, fun(): boolean>
local providers = {
	["mini.icons"] = function()
		return pcall(require, "mini.icons")
	end,
	["nvim-web-devicons"] = function()
		return pcall(require, "nvim-web-devicons")
	end,
}

---@param name string
---@param type IconType
---@return string?
function M.get(name, type)
	local config = _G.Config.icons

	if not (config.enabled and config[type]) then
		return nil
	end

	local provider = providers[config.provider]
	if not provider or not provider() then
		return nil
	end

	if config.provider == "mini.icons" then
		local mini = require("mini.icons")
		return type == "directory" and mini.get("directory", "default") or mini.get("file", name)
	elseif config.provider == "nvim-web-devicons" then
		local devicons = require("nvim-web-devicons")
		return type == "directory" and devicons.get_icon_by_filetype("directory") or devicons.get_icon(name)
	end
end

return M
