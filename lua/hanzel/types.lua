---@class IconsConfig
---@field directory boolean
---@field file boolean

---@class HighlightConfig
---@field HanzelFile string|vim.api.keyset.highlight
---@field HanzelDirectory string|vim.api.keyset.highlight
---@field HanzelFileIcon string|vim.api.keyset.highlight
---@field HanzelFolderIcon string|vim.api.keyset.highlight
---@field HanzelSeparator string|vim.api.keyset.highlight

---@class Config
---@field icons IconsConfig
---@field path_style "relative"|"filename"
---@field separator string
---@field format_dirname fun(dirname: string): string
---@field format_filename fun(filename: string): string
---@field disabled_filetypes string[]
---@field highlights HighlightConfig

---@class WinbarState
---@field content string|nil
---@field bufnr number|nil
---@field filepath string|nil

---@class IconDefinition
---@field highlight string
---@field text_highlight string
---@field config_key string

return {}
