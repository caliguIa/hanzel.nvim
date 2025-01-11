local cache = require("hanzel.cache")
local formatter = require("hanzel.formatter")
local path = require("hanzel.utils.path")

local M = {}

---@param bufnr number
local function update_winbar(bufnr)
	if not path.is_valid_buffer(bufnr) then
		vim.opt_local.winbar = nil
		return
	end

	vim.opt_local.winbar = "%{%v:lua.require'hanzel'.refresh(" .. bufnr .. ")%}"
end

function M.setup()
	local group = vim.api.nvim_create_augroup("Hanzel", { clear = true })

	vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType" }, {
		group = group,
		callback = function(args)
			update_winbar(args.buf)
		end,
	})
end

---@param bufnr number
---@return string
function M.refresh(bufnr)
	if not cache.should_refresh(bufnr) then
		return cache.get_or_create(bufnr).content
	end

	if not path.is_valid_buffer(bufnr) then
		cache.update(bufnr, "")
		return ""
	end

	local filepath = path.get_buffer_path(bufnr)
	local content = formatter.generate_content(filepath)

	cache.update(bufnr, content)

	return content
end

return M
