local highlights = require("hanzel.highlights")
local icons = require("hanzel.icons")
local path = require("hanzel.utils.path")

local M = {}

---@param part string
---@param is_file boolean
---@param config Config
---@return string
function M.format_part(part, is_file, config)
	local formatted = is_file and config.format_filename(part) or config.format_dirname(part)

	local icon = icons.get(part, is_file and "file" or "directory", config)
	local highlight = is_file and "HanzelFile" or "HanzelDirectory"

	local result = icon ~= "" and highlights.wrap_text(icon, is_file and "HanzelFileIcon" or "HanzelFolderIcon") or ""

	result = result .. highlights.wrap_text(formatted, highlight)

	if not is_file then
		result = result .. highlights.wrap_text(config.separator, "HanzelSeparator")
	end

	return result
end

---@param parts string[]
---@param config Config
---@return string
function M.format_filename_only(parts, config)
	local filename = parts[#parts]
	return M.format_part(filename, true, config)
end

---@param parts string[]
---@param config Config
---@return string
function M.format_full_path(parts, config)
	local result = {}
	for i, part in ipairs(parts) do
		table.insert(result, M.format_part(part, i == #parts, config))
	end
	return table.concat(result)
end

---@param config Config
---@return string
function M.generate_content(config)
	local filetype = vim.bo.filetype
	if not path.is_valid_buffer(filetype, config) then
		return ""
	end

	local file = path.get_current_file()
	if file == "" then
		return ""
	end

	local parts = path.get_parts(file)
	return " "
		.. (config.path_style == "filename" and M.format_filename_only(parts, config) or M.format_full_path(
			parts,
			config
		))
		.. "%*"
end

return M
