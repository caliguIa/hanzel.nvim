local M = {}

---@class ValidationResult
---@field is_valid boolean
---@field warning string?

---@class ParsedConfig
---@field data table
---@field errors string[]

local validators = {}

---@param value any
---@param valid_values string[]
---@return ValidationResult
function validators.enum(value, valid_values)
	if not vim.tbl_contains(valid_values, value) then
		return {
			is_valid = false,
			warning = string.format(
				"Invalid value '%s'. Valid options are: '%s'",
				value,
				table.concat(valid_values, "', '")
			),
		}
	end
	return { is_valid = true }
end

---@param value any
---@param expected_type string
---@return ValidationResult
function validators.type(value, expected_type)
	if type(value) ~= expected_type then
		return {
			is_valid = false,
			warning = string.format("Expected %s, got %s", expected_type, type(value)),
		}
	end
	return { is_valid = true }
end

---@param value function
---@param expected_return_type string
---@param test_input? any
---@return ValidationResult
function validators.func(value, expected_return_type, test_input)
	if type(value) ~= "function" then
		return {
			is_valid = false,
			warning = string.format("Expected function, got %s", type(value)),
		}
	end

	local ok, result = pcall(value, test_input or "test")
	if not ok then
		return {
			is_valid = false,
			warning = "Function threw an error when executed",
		}
	end

	if type(result) ~= expected_return_type then
		return {
			is_valid = false,
			warning = string.format("Function returned %s, expected %s", type(result), expected_return_type),
		}
	end

	return { is_valid = true }
end

---@param path string
---@param value any
---@param validation table<string, table>
---@return boolean, string?
local function validate_field(path, value, validation)
	local validator_info = validation[path]
	if not validator_info then
		return true
	end

	local validator_fn = validators[validator_info.validator]
	local result = validator_fn(value, unpack(validator_info.args))
	if not result.is_valid then
		return false, string.format("Invalid %s: %s. Using default value", path, result.warning)
	end

	return true
end

---@param user_config table
---@param default_config table
---@param validation table<string, table>
---@return ParsedConfig
function M.parse_nested(user_config, default_config, validation)
	local result = vim.deepcopy(default_config)
	local errors = {}

	local function merge(user, default, current_path)
		for k, v in pairs(user) do
			local path = current_path and (current_path .. "." .. k) or k

			if type(v) == "table" and type(default[k]) == "table" then
				merge(v, default[k], path)
			else
				local is_valid, error = validate_field(path, v, validation)
				if is_valid then
					default[k] = v
				else
					table.insert(errors, error)
				end
			end
		end
	end

	merge(user_config, result, "")

	return { data = result, errors = errors }
end

return M
