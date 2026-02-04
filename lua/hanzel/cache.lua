local get_config = require("hanzel.config").get

local M = {}

---@class BufferState
---@field content string
---@field path string
---@field filetype string

---@type table<number, BufferState>
local buffer_cache = {}

---@param bufnr number
local function cleanup(bufnr)
	buffer_cache[bufnr] = nil
end

---@param bufnr number
---@return BufferState
function M.get_or_create(bufnr)
	if not buffer_cache[bufnr] then
		buffer_cache[bufnr] = {
			content = "",
			path = "",
			filetype = "",
		}
	end

	return buffer_cache[bufnr]
end

---@param bufnr number
---@return boolean
function M.should_refresh(bufnr)
	local config = get_config()

	local state = M.get_or_create(bufnr)
	local current_ft = vim.bo[bufnr].filetype
	local current_path = vim.api.nvim_buf_get_name(bufnr)

	if vim.tbl_contains(config.behavior.disabled_filetypes, current_ft) then
		return false
	end

	return state.filetype ~= current_ft or state.path ~= current_path
end

---@param bufnr number
---@param content string
function M.update(bufnr, content)
	local state = M.get_or_create(bufnr)
	state.content = content
	state.path = vim.api.nvim_buf_get_name(bufnr)
	state.filetype = vim.bo[bufnr].filetype
end

function M.setup(group)
	vim.api.nvim_create_autocmd("BufDelete", {
		group = group,
		callback = function(args)
			cleanup(args.buf)
		end,
	})
end

return M
