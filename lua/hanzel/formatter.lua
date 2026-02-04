local get_config = require("hanzel.config").get
local path = require("hanzel.utils.path")
local icons = require("hanzel.icons")
local highlights = require("hanzel.highlights")

---@class FormattedPart
---@field content string
---@field separator? string

local M = {}

---@param text string
---@param highlight string
---@return string
local function wrap_string(text, highlight)
	return string.format("%%#%s#%s", highlight, text)
end

---@param text string
---@param icon? string
---@param type "file"|"directory"
---@return string
local function format_with_highlights(text, icon, type)
	local parts = {}

	if icon then
		table.insert(parts, wrap_string(icon .. " ", highlights.groups[type].icon))
	end

	table.insert(parts, wrap_string(text, highlights.groups[type].text))

	return table.concat(parts)
end

---@param part string
---@param type "file"|"directory"
---@return FormattedPart
local function format_part(part, type)
	local config = get_config()

	local formatter = type == "file" and config.behavior.format_filename or config.behavior.format_dirname

	local formatted = formatter(part)
	local icon = icons.get(part, type)

	return {
		content = format_with_highlights(formatted, icon, type),
		separator = type == "directory" and config.appearance.separator or nil,
	}
end

---@param parts table<string>
---@return string
local function format_content(parts)
	local config = get_config()

	if config.appearance.style == "filename" then
		parts = { parts[#parts] }
	end

	local result = {}
	for i, part in ipairs(parts) do
		local is_last = i == #parts
		local formatted = format_part(part, is_last and "file" or "directory")
		table.insert(result, formatted.content)

		if formatted.separator then
			table.insert(result, wrap_string(formatted.separator, "HanzelSeparator"))
		end
	end

	return table.concat(result)
end

---@param filepath string
---@return string
function M.generate_content(filepath)
	local parts = path.parse(filepath)

	if #parts.directories == 0 and parts.filename == "" then
		return ""
	end

	local all_parts = vim.deepcopy(parts.directories)
	table.insert(all_parts, parts.filename)

	local content = format_content(all_parts)

	return " " .. content .. "%*"
end

return M
