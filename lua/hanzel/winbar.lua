local cache = require("hanzel.cache")
local formatter = require("hanzel.formatter")
local path = require("hanzel.utils.path")

local M = {}

---@param config Config
local function update_winbar(config)
	local filetype = vim.bo.filetype
	if vim.tbl_contains(config.disabled_filetypes, filetype) then
		vim.opt_local.winbar = nil
	else
		vim.opt_local.winbar = "%{%v:lua.require'hanzel.winbar'.refresh()%}"
	end
end

---@param config Config
function M.setup(config)
	local group = vim.api.nvim_create_augroup("Hanzel", { clear = true })
	vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType" }, {
		group = group,
		callback = function()
			update_winbar(config)
		end,
	})
end

---Refresh the winbar content
---@return string
function M.refresh()
	local config = require("hanzel").config

	if not cache.should_refresh(config) then
		return cache.state.content
	end

	if not path.is_valid_buffer(vim.bo.filetype, config) then
		return ""
	end

	local file = path.get_current_file()
	if file == "" then
		return ""
	end

	local content = formatter.generate_content(file, config)
	cache.update(content)

	return content
end

return M
