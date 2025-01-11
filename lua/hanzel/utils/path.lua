local M = {}

---@param filepath string
---@return string[]
function M.get_parts(filepath)
	local cwd = vim.loop.cwd()
	if vim.fn.has("win32") == 1 then
		filepath = filepath:gsub("\\", "/")
		cwd = cwd:gsub("\\", "/")
	end
	local relative = filepath:sub(#cwd + 2)
	return vim.split(relative, "/")
end

---@param filetype string
---@param config Config
---@return boolean
function M.is_valid_buffer(filetype, config)
	return not vim.tbl_contains(config.disabled_filetypes, filetype)
end

---@return string
function M.get_current_file()
	return vim.fn.expand("%:p")
end

return M
