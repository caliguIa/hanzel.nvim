local config = require("hanzel.config")
local cache = require("hanzel.cache")
local highlights = require("hanzel.highlights")
local formatter = require("hanzel.formatter")

local M = {}

---@type Config
M.config = config

---Manually refresh the winbar
---@return string
function M.refresh()
	if not cache.should_refresh(M.config) then
		return cache.state.content
	end

	local content = formatter.generate_content(M.config)
	cache.update(content, vim.api.nvim_get_current_buf(), vim.fn.expand("%:p"))

	return content
end

---Setup the plugin with the provided configuration
---@param opts? Config
---@return nil
function M.setup(opts)
	M.config = config.process(opts)
	highlights.setup(M.config)

	vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType" }, {
		callback = function()
			local filetype = vim.bo.filetype
			if vim.tbl_contains(M.config.disabled_filetypes, filetype) then
				vim.opt_local.winbar = nil
			else
				vim.opt_local.winbar = "%{%v:lua.require'hanzel'.refresh()%}"
			end
		end,
	})
end

return M
