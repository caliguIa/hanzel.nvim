local get_config = require("hanzel.config").get

local M = {}

---@class PathParts
---@field directories string[]
---@field filename string
---@field extension string
---@field full_path string
---@field is_relative boolean

---@param filepath string
---@return PathParts
function M.parse(filepath)
	local cwd = vim.loop.cwd()
	local normalized_path = filepath
	local is_relative = true

	-- Normalize path separators
	if vim.fn.has("win32") == 1 then
		normalized_path = normalized_path:gsub("\\", "/")
		cwd = cwd:gsub("\\", "/")
	end

	-- Check if path is relative to cwd
	if vim.startswith(normalized_path, cwd) then
		normalized_path = normalized_path:sub(#cwd + 2)
	else
		is_relative = false
	end

	local parts = vim.split(normalized_path, "/")
	local filename = table.remove(parts) or ""
	local extension = filename:match("%.([^%.]+)$") or ""

	return {
		directories = parts,
		filename = filename,
		extension = extension,
		full_path = filepath,
		is_relative = is_relative,
	}
end

---@param bufnr number
---@return boolean
function M.is_valid_buffer(bufnr)
	local config = get_config()

	local filetype = vim.bo[bufnr].filetype
	if vim.tbl_contains(config.behavior.disabled_filetypes, filetype) then
		return false
	end

	local buftype = vim.bo[bufnr].buftype
	if vim.tbl_contains(config.behavior.disabled_filetypes, buftype) or buftype ~= "" then
		return false
	end

	local name = vim.api.nvim_buf_get_name(bufnr)
	if name == "" or not vim.fn.filereadable(name) then
		return false
	end

	return true
end

---@param bufnr number
---@return string
function M.get_buffer_path(bufnr)
	return vim.api.nvim_buf_get_name(bufnr)
end

return M
