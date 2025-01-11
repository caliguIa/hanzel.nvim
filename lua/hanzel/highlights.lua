local M = {}

---@param name string
---@param definition string|vim.api.keyset.highlight
local function set_hl(name, definition)
	if type(definition) == "string" then
		vim.api.nvim_set_hl(0, name, { link = definition })
	else
		vim.api.nvim_set_hl(0, name, definition)
	end
end

---@param config HanzelConfig
function M.setup(config)
	for group, definition in pairs(config.appearance.highlights) do
		set_hl(group, definition)
	end
end

---@param text string
---@param highlight string
---@return string
function M.wrap_text(text, highlight)
	return string.format("%%#%s#%s", highlight, text)
end

return M
