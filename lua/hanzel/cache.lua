local M = {}

M.state = {
	content = nil,
	bufnr = nil,
	filepath = nil,
}

---@param config Config
---@return boolean
function M.should_refresh(config)
	local bufnr = vim.api.nvim_get_current_buf()
	local filepath = vim.fn.expand("%:p")
	local filetype = vim.bo.filetype

	if vim.tbl_contains(config.disabled_filetypes, filetype) then
		if M.state.content == "" then
			return false
		end
		M.update("", bufnr, filepath)
		return true
	end

	return M.state.bufnr ~= bufnr or M.state.filepath ~= filepath
end

---@param content string
---@param bufnr number
---@param filepath string
function M.update(content, bufnr, filepath)
	M.state.content = content
	M.state.bufnr = bufnr
	M.state.filepath = filepath
end

return M
