local M = {}

---@return boolean
function M.has_mini_icons()
	return pcall(require, "mini.icons")
end

return M
