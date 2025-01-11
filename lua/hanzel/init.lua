local Highlights = require("hanzel.highlights")
local Winbar = require("hanzel.winbar")
local parse_config = require("hanzel.config").process

local M = {}

---@type HanzelConfig
_G.Config = nil

---@param opts? HanzelConfig
function M.setup(opts)
	_G.Config = parse_config(opts)
	Highlights.setup()
	Winbar.setup()
end

---@param bufnr? number
function M.refresh(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()
	return Winbar.refresh(bufnr)
end

return M
