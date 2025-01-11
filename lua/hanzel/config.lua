local parse_config = require("hanzel.utils.validators").parse

---@type Config
local DEFAULT_CONFIG = {
	icons = {
		file = true,
		directory = true,
	},
	path_style = "relative",
	separator = " > ",
	format_dirname = function(dir_name)
		return dir_name
	end,
	format_filename = function(file_name)
		return file_name
	end,
	highlights = {
		HanzelFile = "NvimNormal",
		HanzelDirectory = "Directory",
		HanzelFileIcon = "Special",
		HanzelFolderIcon = "Special",
		HanzelSeparator = "Comment",
	},
  --stylua: ignore
  disabled_filetypes = {
    "help", "ministarter", "lazy", "mason", "oil", "alpha", "dashboard",
    "neo-tree", "nvim-tree", "nerdtree", "telescope", "qf", "trouble",
    "prompt", "NeogitStatus",
  },
}

local FIELD_VALIDATORS = {
	path_style = {
		validator = "enum",
		args = { { "relative", "filename" } },
	},
	format_dirname = {
		validator = "func",
		args = { "string", "test_dir" },
	},
	format_filename = {
		validator = "func",
		args = { "string", "test_file" },
	},
	icons = {
		validator = "table",
		args = { { "directory", "file" }, { "directory", "file" } },
	},
	separator = {
		validator = "type",
		args = { "string" },
	},
	disabled_filetypes = {
		validator = "table",
		args = {},
	},
}

local M = {}

---@param opts? table
---@return Config
function M.process(opts)
	local processed_config = vim.deepcopy(DEFAULT_CONFIG)

	if not opts then
		return processed_config
	end

	local parsed_config = parse_config(opts, processed_config, FIELD_VALIDATORS)

	if #parsed_config.errors > 0 then
		vim.schedule(function()
			vim.notify(
				"Hanzel configuration warnings:\n  - " .. table.concat(parsed_config.errors, "\n  - "),
				vim.log.levels.WARN
			)
		end)
	end

	return parsed_config.data
end

return M
