local winbar = require("hanzel.winbar")
local cache = require("hanzel.cache")
local config = require("hanzel.config")

local M = {}

---@param opts? HanzelConfig
function M.setup(opts)
	local group = vim.api.nvim_create_augroup("Hanzel", { clear = true })

	config.setup(opts)

	require("hanzel.highlights").setup()
	require("hanzel.icons").setup()

	cache.setup(group)
	winbar.setup(group)
end

---@param bufnr? number
function M.refresh(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()
	return winbar.refresh(bufnr)
end

return M
