---@class ValidationResult
---@field is_valid boolean
---@field warning string?

local M = {}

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

---@param value any
---@param valid_keys? string[]
---@param required_keys? string[]
---@return ValidationResult
function validators.table(value, valid_keys, required_keys)
	if type(value) ~= "table" then
		return {
			is_valid = false,
			warning = string.format("Expected table, got %s", type(value)),
		}
	end

	if valid_keys then
		for key, _ in pairs(value) do
			if not vim.tbl_contains(valid_keys, key) then
				return {
					is_valid = false,
					warning = string.format("Invalid key '%s' in table", key),
				}
			end
		end
	end

	if required_keys then
		for _, key in ipairs(required_keys) do
			if value[key] == nil then
				return {
					is_valid = false,
					warning = string.format("Missing required key '%s' in table", key),
				}
			end
		end
	end

	return { is_valid = true }
end

---@param provided_fields table
---@param valid_keys table
---@return  string|nil,   Config
local function parse_unknown_fields(provided_fields, valid_keys)
	local provided_keys = vim.tbl_keys(provided_fields)
	local parsed_data = {}
	local error = nil

	local parsed_keys = vim.tbl_filter(function(key)
		return vim.tbl_contains(valid_keys, key)
	end, provided_keys)

	for _, key in ipairs(parsed_keys) do
		parsed_data[key] = provided_fields[key]
	end

	if #parsed_keys < #provided_keys then
		error = "Unknown configuration options will be ignored"
	end

	return error, parsed_data
end

---@param key string
---@param value any
---@param field_validators table
---@return boolean, string?
local function validate_field(key, value, field_validators)
	local validator_info = field_validators[key]
	if not validator_info then
		return true
	end

	local validator_fn = validators[validator_info.validator]
	local result = validator_fn(value, unpack(validator_info.args))
	if not result.is_valid then
		return false, string.format("Invalid %s: %s. Using default value", key, result.warning)
	end

	return true
end

---@param user_fields Config
---@param valid_fields Config
---@param field_validators table
function M.parse(user_fields, valid_fields, field_validators)
	local parsed_data = valid_fields
	local errors = {}

	-- Filter out unknown fields
	local unknown_field_error, filtered_user_fields = parse_unknown_fields(user_fields, vim.tbl_keys(valid_fields))

	if unknown_field_error then
		table.insert(errors, unknown_field_error)
	end

	-- Parse valid fields
	for key, _ in pairs(valid_fields) do
		local user_value = filtered_user_fields[key]
		if user_value ~= nil then
			local is_valid, error = validate_field(key, user_value, field_validators)
			if is_valid then
				parsed_data[key] = user_value
			else
				table.insert(errors, error)
			end
		end
	end

	return { errors = errors, data = parsed_data }
end

return M
