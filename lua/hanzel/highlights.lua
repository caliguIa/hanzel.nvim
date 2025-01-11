local M = {}

---@param name string
---@param val string|vim.api.keyset.highlight
local function set_hl(name, val)
	if type(val) == "string" then
		vim.api.nvim_set_hl(0, name, { link = val })
	else
		vim.api.nvim_set_hl(0, name, val)
	end
end

---@param config Config
function M.setup(config)
	for group, val in pairs(config.highlights) do
		set_hl(group, val)
	end
end

---@param text string
---@param highlight string
---@return string
function M.wrap_text(text, highlight)
	return string.format("%%#%s#%s", highlight, text)
end

return M
