---@type table<'file'|'directory', IconDefinition>
local ICONS = {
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

return ICONS
