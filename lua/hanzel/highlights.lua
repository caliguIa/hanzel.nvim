local get_config = require("hanzel.config").get

local M = {}

M.groups = {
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
---@param definition string|vim.api.keyset.highlight
local function set_hl(name, definition)
	if type(definition) == "string" then
		vim.api.nvim_set_hl(0, name, { link = definition })
	else
		vim.api.nvim_set_hl(0, name, definition)
	end
end

function M.setup()
	local config = get_config()

	for group, definition in pairs(config.appearance.highlights) do
		set_hl(group, definition)
	end
end

return M
