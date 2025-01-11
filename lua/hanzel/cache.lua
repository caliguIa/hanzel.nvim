local M = {}

---@class BufferState
---@field content string
---@field filetype string

---@type table<number, BufferState>
local buffer_cache = {}

---@param bufnr number
---@return BufferState
function M.get_or_create(bufnr)
	if not buffer_cache[bufnr] then
		buffer_cache[bufnr] = {
			content = "",
			filetype = "",
		}
	end

	return buffer_cache[bufnr]
end

---@param bufnr number
---@return boolean
function M.should_refresh(bufnr)
	local state = M.get_or_create(bufnr)
	local current_ft = vim.bo[bufnr].filetype

	if vim.tbl_contains(Config.behavior.disabled_filetypes, current_ft) then
		return false
	end

	return state.filetype ~= current_ft
end

---@param bufnr number
---@param content string
function M.update(bufnr, content)
	local state = M.get_or_create(bufnr)
	state.content = content
	state.filetype = vim.bo[bufnr].filetype
end

function M.cleanup(bufnr)
	buffer_cache[bufnr] = nil
end

return M
