local icons = require("hanzel.icons")
local highlights = require("hanzel.highlights")

local M = {}

---@class FormattedPart
---@field content string
---@field separator? string

---@param part string
---@param type "file"|"directory"
---@param config HanzelConfig
---@return FormattedPart
function M.format_part(part, type, config)
	local formatter = type == "file" and config.behavior.format_filename or config.behavior.format_dirname

	local formatted = formatter(part)
	local icon = icons.get(part, type, config.icons)
	local highlight = type == "file" and "HanzelFile" or "HanzelDirectory"

	local parts = {}
	if icon ~= "" then
		table.insert(parts, icon)
	end
	table.insert(parts, highlights.wrap_text(formatted, highlight))

	return {
		content = table.concat(parts),
		separator = type == "directory" and config.appearance.separator or nil,
	}
end

---@param parts string[]
---@param config HanzelConfig
---@return string
function M.format_filename_only(parts, config)
	local filename = parts[#parts]
	local formatted = M.format_part(filename, "file", config)
	return formatted.content
end

---@param parts string[]
---@param config HanzelConfig
---@return string
function M.format_full_path(parts, config)
	local result = {}

	-- Format directories
	for i = 1, #parts - 1 do
		local formatted = M.format_part(parts[i], "directory", config)
		table.insert(result, formatted.content)
		table.insert(result, highlights.wrap_text(formatted.separator, "HanzelSeparator"))
	end

	-- Format filename
	local filename_part = M.format_part(parts[#parts], "file", config)
	table.insert(result, filename_part.content)

	return table.concat(result)
end

---@param filepath string
---@param config HanzelConfig
---@return string
function M.generate_content(filepath, config)
	local path = require("hanzel.utils.path")
	local parts = path.parse(filepath)

	if #parts.directories == 0 and parts.filename == "" then
		return ""
	end

	local all_parts = vim.deepcopy(parts.directories)
	table.insert(all_parts, parts.filename)

	local content = config.appearance.style == "filename" and M.format_filename_only(all_parts, config)
		or M.format_full_path(all_parts, config)

	return " " .. content .. "%*"
end

return M
