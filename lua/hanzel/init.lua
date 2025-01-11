local M = {}

---@type Config
M.config = nil

---Setup the plugin with the provided configuration
---@param opts? Config
function M.setup(opts)
	M.config = require("hanzel.config").process(opts)
	require("hanzel.highlights").setup(M.config)
	require("hanzel.winbar").setup(M.config)
end

return M
