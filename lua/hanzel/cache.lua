local M = {}

---@class BufferState
---@field content string
---@field modified_time number
---@field filetype string

---@type table<number, BufferState>
local buffer_cache = {}

---@param bufnr number
---@return BufferState
function M.get_or_create(bufnr)
	if not buffer_cache[bufnr] then
		buffer_cache[bufnr] = {
			content = "",
			modified_time = 0,
			filetype = "",
		}
	end

	return buffer_cache[bufnr]
end

---@param bufnr number
---@param config HanzelConfig
---@return boolean
function M.should_refresh(bufnr, config)
	local state = M.get_or_create(bufnr)
	local current_ft = vim.bo[bufnr].filetype

	if vim.tbl_contains(config.behavior.disabled_filetypes, current_ft) then
		return false
	end

	local modified_time = vim.fn.getftime(vim.api.nvim_buf_get_name(bufnr))

	return state.modified_time ~= modified_time or state.filetype ~= current_ft
end

---@param bufnr number
---@param content string
function M.update(bufnr, content)
	local state = M.get_or_create(bufnr)
	state.content = content
	state.modified_time = vim.fn.getftime(vim.api.nvim_buf_get_name(bufnr))
	state.filetype = vim.bo[bufnr].filetype
end

local function setup_autocmds()
	local group = vim.api.nvim_create_augroup("HanzelCache", { clear = true })
	vim.api.nvim_create_autocmd("BufDelete", {
		group = group,
		callback = function(args)
			buffer_cache[args.buf] = nil
		end,
	})
end

setup_autocmds()

return M
