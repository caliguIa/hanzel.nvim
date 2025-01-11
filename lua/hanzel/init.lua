local Config = require("hanzel.config")
local Highlights = require("hanzel.highlights")
local Winbar = require("hanzel.winbar")

local M = {}

---@type HanzelConfig
M.config = nil

---@param opts? HanzelConfig
function M.setup(opts)
	M.config = Config.process(opts)
	Highlights.setup(M.config)
	Winbar.setup(M.config)
end

---@param bufnr? number
function M.refresh(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()
	return Winbar.refresh(bufnr)
end

return M
