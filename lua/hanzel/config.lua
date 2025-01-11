local validators = require("hanzel.utils.validators")

local M = {}

---@class AppearanceConfig
---@field style "relative"|"filename"
---@field separator string
---@field highlights table<string, string|table>

---@class BehaviorConfig
---@field format_dirname fun(dirname: string): string
---@field format_filename fun(filename: string): string
---@field disabled_filetypes string[]

---@class IconsConfig
---@field enabled boolean
---@field provider "nvim-web-devicons"|"mini.icons"|"nerd-fonts"
---@field directory boolean
---@field file boolean

---@class HanzelConfig
---@field appearance AppearanceConfig
---@field behavior BehaviorConfig
---@field icons IconsConfig

local DEFAULT_HIGHLIGHTS = {
	HanzelFile = "Normal",
	HanzelDirectory = "Directory",
	HanzelFileIcon = "Special",
	HanzelFolderIcon = "Special",
	HanzelSeparator = "Comment",
}

local DEFAULT_DISABLED_FILETYPES = {
	"help",
	"ministarter",
	"lazy",
	"mason",
	"oil",
	"alpha",
	"dashboard",
	"neo-tree",
	"nvim-tree",
	"nerdtree",
	"telescope",
	"qf",
	"trouble",
	"prompt",
	"NeogitStatus",
}

local DEFAULT_CONFIG = {
	appearance = {
		style = "relative",
		separator = " > ",
		highlights = DEFAULT_HIGHLIGHTS,
	},
	behavior = {
		format_dirname = function(name)
			return name
		end,
		format_filename = function(name)
			return name
		end,
		disabled_filetypes = DEFAULT_DISABLED_FILETYPES,
	},
	icons = {
		enabled = true,
		provider = "mini.icons",
		directory = true,
		file = true,
	},
}

local VALIDATORS = {
	["appearance.style"] = {
		validator = "enum",
		args = { { "relative", "filename" } },
	},
	["appearance.separator"] = {
		validator = "type",
		args = { "string" },
	},
	["behavior.format_dirname"] = {
		validator = "func",
		args = { "string", "test_dir" },
	},
	["behavior.format_filename"] = {
		validator = "func",
		args = { "string", "test_file" },
	},
	["icons.provider"] = {
		validator = "enum",
		args = { { "mini.icons", "nvim-web-devicons", "nerd-fonts" } },
	},
}

---@param opts? table
---@return HanzelConfig
function M.process(opts)
	if not opts then
		return vim.deepcopy(DEFAULT_CONFIG)
	end

	local config = vim.deepcopy(DEFAULT_CONFIG)
	local parsed = validators.parse_nested(opts, config, VALIDATORS)

	if #parsed.errors > 0 then
		vim.schedule(function()
			vim.notify(
				"Hanzel configuration warnings:\n  - " .. table.concat(parsed.errors, "\n  - "),
				vim.log.levels.WARN
			)
		end)
	end

	return parsed.data
end

return M
