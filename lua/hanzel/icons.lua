local get_config = require("hanzel.config").get

local M = {}

---@alias IconProvider "mini.icons"|"nvim-web-devicons"|"nerd-fonts"
---@alias IconType "file"|"directory"

---@class ProviderMethods
---@field file fun(name: string): string?
---@field directory fun(name: string): string?

---@class IconProviderConfig
---@field methods ProviderMethods
---@field setup fun(): boolean

---@type table<IconProvider, IconProviderConfig>
local providers = {
	["mini.icons"] = {
		setup = function()
			return pcall(require, "mini.icons")
		end,
		methods = {
			file = function(name)
				return require("mini.icons").get("file", name)
			end,
			directory = function()
				return require("mini.icons").get("directory", "default")
			end,
		},
	},
	["nvim-web-devicons"] = {
		setup = function()
			return pcall(require, "nvim-web-devicons")
		end,
		methods = {
			file = function(name)
				return require("nvim-web-devicons").get_icon(name)
			end,
			directory = function()
				return require("nvim-web-devicons").get_icon_by_filetype("directory")
			end,
		},
	},
}

---@type IconProviderConfig?
local active_provider = nil

function M.setup()
	local config = get_config()

	if not config.icons.enabled then
		return
	end

	local provider = providers[config.icons.provider]
	if provider and provider.setup() then
		active_provider = provider
	end
end

---@param name string
---@param type IconType
---@return string?
function M.get(name, type)
	local config = get_config().icons

	if not (config.enabled and config[type] and active_provider) then
		return nil
	end

	return active_provider.methods[type](name)
end

return M
