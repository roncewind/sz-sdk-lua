--- Result checking, C memory freeing, and JSON building helpers.
--
-- Provides the core infrastructure for safe FFI result handling:
-- exception message retrieval, return code checking, automatic memory
-- management for C-allocated strings, and JSON building for composite
-- API parameters.
--
-- @module sz.helpers
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local ffi = require("ffi")
local C = require("sz.bindings")
local errors = require("sz.errors")

local M = {}

---------------------------------------------------------------------------
-- Exception message retrieval
---------------------------------------------------------------------------

local EXCEPTION_BUFFER_SIZE = 4096

--- Retrieve and clear the last exception message from a Senzing component.
-- @param get_exc_fn cdata The component's getLastException function
-- @param clear_exc_fn cdata The component's clearLastException function
-- @return string The exception message
function M.get_last_exception_message(get_exc_fn, clear_exc_fn)
    local buf = ffi.new("char[?]", EXCEPTION_BUFFER_SIZE)
    get_exc_fn(buf, EXCEPTION_BUFFER_SIZE)
    local msg = ffi.string(buf)
    clear_exc_fn()
    return msg
end

---------------------------------------------------------------------------
-- Result checking -- raises appropriate errors on failure
---------------------------------------------------------------------------

--- Check a C return code and raise a typed Senzing error on failure.
-- @param return_code number The return code from a C function (0 = success)
-- @param get_exc_fn cdata The component's getLastException function
-- @param clear_exc_fn cdata The component's clearLastException function
-- @param get_code_fn cdata The component's getLastExceptionCode function
-- @raise SzError (or subclass) if return_code is non-zero
function M.check_result(return_code, get_exc_fn, clear_exc_fn, get_code_fn)
    if return_code ~= 0 then
        local error_code = tonumber(get_code_fn())
        local error_message = M.get_last_exception_message(get_exc_fn, clear_exc_fn)
        local error_class = errors.lookup_exception_class(error_code)
        error(error_class.new(error_code, error_message), 0)
    end
end

---------------------------------------------------------------------------
-- Safe result handling with automatic memory management
---------------------------------------------------------------------------

--- Process an SzStringResult: check for errors, copy the string, free C memory.
-- The C-allocated string is always freed, even if an error occurs.
-- @param result cdata An SzStringResult from the C library
-- @param get_exc_fn cdata The component's getLastException function
-- @param clear_exc_fn cdata The component's clearLastException function
-- @param get_code_fn cdata The component's getLastExceptionCode function
-- @return string The response string (empty string if NULL)
-- @raise SzError (or subclass) on failure
function M.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    local ptr = result.response
    local ok, val = pcall(function()
        M.check_result(tonumber(result.return_code), get_exc_fn, clear_exc_fn, get_code_fn)
        if ptr == nil then return "" end
        return ffi.string(ptr)  -- copy before free
    end)
    if ptr ~= nil then
        C.SzHelper_free(ffi.cast("void*", ptr))  -- always free
    end
    if not ok then error(val, 0) end
    return val
end

--- Process an SzInt64Result: check for errors and return the integer value.
-- @param result cdata An SzInt64Result from the C library
-- @param get_exc_fn cdata The component's getLastException function
-- @param clear_exc_fn cdata The component's clearLastException function
-- @param get_code_fn cdata The component's getLastExceptionCode function
-- @return number The response integer
-- @raise SzError (or subclass) on failure
function M.with_int64_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    M.check_result(tonumber(result.return_code), get_exc_fn, clear_exc_fn, get_code_fn)
    return tonumber(result.response)
end

--- Process an SzHandleResult: check for errors and return the handle.
-- @param result cdata An SzHandleResult from the C library
-- @param get_exc_fn cdata The component's getLastException function
-- @param clear_exc_fn cdata The component's clearLastException function
-- @param get_code_fn cdata The component's getLastExceptionCode function
-- @return cdata The uintptr_t handle value
-- @raise SzError (or subclass) on failure
function M.with_handle_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    M.check_result(tonumber(result.return_code), get_exc_fn, clear_exc_fn, get_code_fn)
    return result.response  -- uintptr_t, keep as cdata
end

---------------------------------------------------------------------------
-- Destroyed-object guard
---------------------------------------------------------------------------

--- Raise an error if a component has been destroyed.
-- @param destroyed boolean The component's _destroyed flag
-- @param component_name string The name of the component (for the error message)
-- @raise SzNotInitializedError if destroyed is true
function M.check_not_destroyed(destroyed, component_name)
    if destroyed then
        error(errors.SzNotInitializedError.new(0,
            component_name .. " has been destroyed"), 0)
    end
end

---------------------------------------------------------------------------
-- JSON building helpers
---------------------------------------------------------------------------

local function json_escape(s)
    local result = s:gsub('[\\"]', {
        ["\\"] = "\\\\",
        ['"'] = '\\"',
    })
    result = result:gsub("%c", function(c)
        local b = string.byte(c)
        if b == 10 then return "\\n"
        elseif b == 13 then return "\\r"
        elseif b == 9 then return "\\t"
        elseif b == 8 then return "\\b"
        elseif b == 12 then return "\\f"
        else return string.format("\\u%04X", b)
        end
    end)
    return result
end

--- Build a JSON object containing an ENTITIES array from entity IDs.
-- @param entity_ids table A list of integer entity IDs
-- @return string JSON string like `{"ENTITIES":[{"ENTITY_ID":1},...]}`
function M.build_entities_json(entity_ids)
    if entity_ids == nil or #entity_ids == 0 then return "{}" end
    local parts = {}
    for _, id in ipairs(entity_ids) do
        parts[#parts + 1] = string.format('{"ENTITY_ID":%d}', id)
    end
    return '{"ENTITIES":[' .. table.concat(parts, ",") .. ']}'
end

--- Build a JSON object containing a RECORDS array from record key pairs.
-- @param record_keys table A list of `{data_source_code, record_id}` pairs
-- @return string JSON string like `{"RECORDS":[{"DATA_SOURCE":"X","RECORD_ID":"Y"},...]}`
function M.build_records_json(record_keys)
    if record_keys == nil or #record_keys == 0 then return "{}" end
    local parts = {}
    for _, pair in ipairs(record_keys) do
        parts[#parts + 1] = string.format(
            '{"DATA_SOURCE":"%s","RECORD_ID":"%s"}',
            json_escape(pair[1]), json_escape(pair[2]))
    end
    return '{"RECORDS":[' .. table.concat(parts, ",") .. ']}'
end

--- Build a JSON object containing a DATA_SOURCES array from data source codes.
-- @param data_source_codes table A list of data source code strings
-- @return string JSON string like `{"DATA_SOURCES":["CUSTOMERS","WATCHLIST"]}`
function M.build_data_sources_json(data_source_codes)
    if data_source_codes == nil or #data_source_codes == 0 then return "{}" end
    local parts = {}
    for _, ds in ipairs(data_source_codes) do
        parts[#parts + 1] = '"' .. json_escape(ds) .. '"'
    end
    return '{"DATA_SOURCES":[' .. table.concat(parts, ",") .. ']}'
end

--- Build a JSON object with a DSRC_CODE key from a data source code.
-- @param data_source_code string The data source code
-- @return string JSON string like `{"DSRC_CODE":"CUSTOMERS"}`
function M.build_dsrc_code_json(data_source_code)
    return string.format('{"DSRC_CODE":"%s"}', json_escape(data_source_code))
end

return M
