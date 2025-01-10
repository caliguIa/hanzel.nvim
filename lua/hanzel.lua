---@class IconsConfig
---@field dir boolean
---@field file boolean

---@class HighlightConfig
---@field file string|{fg:string?,bg:string?,bold:boolean?,italic:boolean?}
---@field directory string|{fg:string?,bg:string?,bold:boolean?,italic:boolean?}
---@field file_icon string|{fg:string?,bg:string?,bold:boolean?,italic:boolean?}
---@field folder_icon string|{fg:string?,bg:string?,bold:boolean?,italic:boolean?}
---@field separator string|{fg:string?,bg:string?,bold:boolean?,italic:boolean?}

---@class Config
---@field icons boolean|IconsConfig
---@field path_style "relative"|"filename" Path display style
---@field separator string|fun(next_is_file: boolean): string Path separator
---@field format_dirname? fun(dirname: string): string
---@field format_filename? fun(filename: string): string
---@field disabled_filetypes string[]
---@field highlights HighlightConfig

local M = {}

local ICON_TYPES = {
	file = {
		highlight = "HanzelFileIcon",
		text_highlight = "HanzelFile",
		config_key = "file",
	},
	directory = {
		highlight = "HanzelFolderIcon",
		text_highlight = "HanzelDirectory",
		config_key = "directory",
	},
}

local DEFAULT_CONFIG = {
	icons = true,
	path_style = "relative",
	separator = " > ",
	format_dirname = function(dir_name)
		return dir_name
	end,
	format_filename = function(file_name)
		return file_name
	end,
	highlights = {
		HanzelFile = "Directory",
		HanzelDirectory = "Directory",
		HanzelFileIcon = "Special",
		HanzelFolderIcon = "Special",
		HanzelSeparator = "Comment",
	},
    --stylua: ignore
    disabled_filetypes = {
        "help", "ministarter", "lazy", "mason", "oil", "alpha", "dashboard", "neo-tree",
        "nvim-tree", "nerdtree", "telescope", "qf", "trouble", "prompt", "NeogitStatus",
    },
}

local function get_icon(name, icon_type)
	if type(M.config.icons) == "boolean" and not M.config.icons then
		return ""
	end
	if type(M.config.icons) == "table" and not M.config.icons[ICON_TYPES[icon_type].config_key] then
		return ""
	end

	local ok, mini = pcall(require, "mini.icons")
	if not ok then
		return ""
	end

	local icon
	if icon_type == "directory" then
		icon = mini.get("directory", "default")
	else
		icon = mini.get("file", name)
	end

	if not icon then
		return ""
	end

	return string.format("%%#%s#%s%%#%s# ", ICON_TYPES[icon_type].highlight, icon, ICON_TYPES[icon_type].text_highlight)
end

local function setup_highlights()
	local function set_hl(name, val)
		if type(val) == "string" then
			vim.api.nvim_set_hl(0, name, { link = val })
		else
			vim.api.nvim_set_hl(0, name, val)
		end
	end

	for group, val in pairs(M.config.highlights) do
		set_hl(group, val)
	end
end

local function init_icons()
	local ok, mini = pcall(require, "mini.icons")
	if ok and mini.init then
		pcall(mini.init)
	end
end

local cache = {
	content = nil,
	bufnr = nil,
	filepath = nil,
}

local function should_refresh_cache()
	local bufnr = vim.api.nvim_get_current_buf()
	local filepath = vim.fn.expand("%:p")

	-- Early return for disabled filetypes
	local filetype = vim.bo.filetype
	if vim.tbl_contains(M.config.disabled_filetypes, filetype) then
		if cache.content == "" then
			return false
		end
		-- Reset cache for disabled filetypes
		cache.content = ""
		cache.bufnr = bufnr
		cache.filepath = filepath
		return true
	end

	return cache.bufnr ~= bufnr or cache.filepath ~= filepath
end

local function update_cache(content)
	cache.content = content
	cache.bufnr = vim.api.nvim_get_current_buf()
	cache.filepath = vim.fn.expand("%:p")
end

---@param filepath string
---@return string[]
local function get_path_parts(filepath)
	local cwd = vim.loop.cwd()
	if vim.fn.has("win32") == 1 then
		filepath = filepath:gsub("\\", "/")
		cwd = cwd:gsub("\\", "/")
	end
	local relative = filepath:sub(#cwd + 2)
	return vim.split(relative, "/")
end

---@param text string
---@param highlight string
---@return string
local function highlight_text(text, highlight)
	return string.format("%%#%s#%s", highlight, text)
end

---@param part string
---@param is_file boolean
---@return string
local function format_part(part, is_file)
	local formatted = is_file and M.config.format_filename(part) or M.config.format_dirname(part)

	local icon = get_icon(part, is_file and "file" or "directory")
	local highlight = is_file and "HanzelFile" or "HanzelDirectory"

	-- Only add icon highlight if icons are enabled and we have an icon
	local result = icon ~= "" and highlight_text(icon, is_file and "HanzelFileIcon" or "HanzelFolderIcon") or ""

	result = result .. highlight_text(formatted, highlight)

	if not is_file then
		result = result .. highlight_text(M.config.separator, "HanzelSeparator")
	end

	return result
end

---@return string
local function format_filename_only(parts)
	local filename = parts[#parts]
	return format_part(filename, true)
end

---@return string
local function format_full_path(parts)
	local result = {}
	for i, part in ipairs(parts) do
		table.insert(result, format_part(part, i == #parts))
	end
	return table.concat(result)
end

local function generate_content_string()
	if not should_refresh_cache() then
		return cache.content
	end

	local filetype = vim.bo.filetype
	if vim.tbl_contains(M.config.disabled_filetypes, filetype) then
		return ""
	end

	local file = vim.fn.expand("%:p")
	if file == "" then
		return ""
	end

	local parts = get_path_parts(file)
	local content = " "
		.. (M.config.path_style == "filename" and format_filename_only(parts) or format_full_path(parts))
		.. "%*"

	update_cache(content)
	return content
end

---@param config Config
---@return boolean, string?
local function validate_config(config)
	if config.path_style and not vim.tbl_contains({ "relative", "filename" }, config.path_style) then
		return false, "path_style must be either 'relative' or 'filename'"
	end

	if config.format_dirname and type(config.format_dirname) ~= "function" then
		return false, "format_dirname must be a function"
	end

	if config.format_filename and type(config.format_filename) ~= "function" then
		return false, "format_filename must be a function"
	end

	return true
end

---@param user_config? Config
---@return Config
local function merge_configs(user_config)
	local config = vim.tbl_deep_extend("force", DEFAULT_CONFIG, user_config or {})

	-- Process icons config
	if user_config and user_config.icons ~= nil then
		config.icons = type(user_config.icons) == "boolean" and { dir = user_config.icons, file = user_config.icons }
			or vim.tbl_deep_extend("force", DEFAULT_CONFIG.icons, user_config.icons or {})
	end

	return config
end

---Manually refresh the winbar
---@return string
function M.refresh()
	return generate_content_string()
end

---Setup the plugin with the provided configuration
---@param opts? Config
---@return nil
function M.setup(opts)
	local config = merge_configs(opts)
	local is_valid, error_msg = validate_config(config)

	if not is_valid then
		error(string.format("Invalid configuration: %s", error_msg))
	end

	M.config = config

	init_icons()
	setup_highlights()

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
