--- SzConfig -- Configuration manipulation.
--
-- Provides methods for creating, modifying, and exporting Senzing
-- configurations. Config handles are managed internally; all operations
-- use pcall-protected open/close to prevent handle leaks.
--
-- @classmod SzConfig
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local ffi = require("ffi")
local C = require("sz.bindings")
local helpers = require("sz.helpers")

local SzConfig = {}
SzConfig.__index = SzConfig

-- Per-component exception function bindings
local get_exc_fn   = C.SzConfig_getLastException
local clear_exc_fn = C.SzConfig_clearLastException
local get_code_fn  = C.SzConfig_getLastExceptionCode

---------------------------------------------------------------------------
-- Constructor
---------------------------------------------------------------------------

--- Create a new SzConfig instance.
-- The instance must be initialized before use.
-- @return SzConfig A new uninitialized config instance
function SzConfig.new()
    return setmetatable({
        _destroyed = false,
        _config_definition = "",
    }, SzConfig)
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

--- Initialize the config component.
-- @param instance_name string The instance name for this component
-- @param settings string The Senzing engine configuration JSON
-- @param verbose_logging number Optional logging level (default 0)
-- @raise SzError on failure
function SzConfig:initialize(instance_name, settings, verbose_logging)
    verbose_logging = verbose_logging or 0
    local rc = C.SzConfig_init(instance_name, settings, verbose_logging)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Destroy the config component and release resources.
-- Safe to call multiple times (idempotent).
function SzConfig:destroy()
    if not self._destroyed then
        C.SzConfig_destroy()
        self._destroyed = true
    end
end

---------------------------------------------------------------------------
-- Config handle lifecycle helper
---------------------------------------------------------------------------

--- Execute a function with a config handle, ensuring cleanup.
-- Opens a handle (create from template if config_def is nil, load otherwise),
-- calls fn(config_handle), and always closes the handle afterward.
-- @param config_def string|nil Config JSON to load, or nil for template
-- @param fn function(config_handle) The body to execute
-- @return any The return value of fn
local function with_config_handle(config_def, fn)
    local handle_result
    if config_def then
        handle_result = C.SzConfig_load_helper(config_def)
    else
        handle_result = C.SzConfig_create_helper()
    end
    local config_handle = helpers.with_handle_result(
        handle_result, get_exc_fn, clear_exc_fn, get_code_fn)

    local ok, result = pcall(fn, config_handle)

    local close_rc = C.SzConfig_close_helper(config_handle)
    helpers.check_result(tonumber(close_rc), get_exc_fn, clear_exc_fn, get_code_fn)

    if not ok then error(result, 0) end
    return result
end

---------------------------------------------------------------------------
-- Public methods
---------------------------------------------------------------------------

--- Export the current config definition as a JSON string.
-- @return string The configuration JSON
function SzConfig:export_config()
    return self._config_definition
end

--- Import a config definition from a JSON string.
-- @param config_definition string The configuration JSON to import
function SzConfig:import_config_definition(config_definition)
    self._config_definition = config_definition
end

--- Import the default template configuration.
-- Creates an in-memory config from the template, exports it, and stores it.
-- @raise SzError on failure
function SzConfig:import_template()
    with_config_handle(nil, function(config_handle)
        local export_result = C.SzConfig_export_helper(config_handle)
        self._config_definition = helpers.with_string_result(
            export_result, get_exc_fn, clear_exc_fn, get_code_fn)
    end)
end

--- Verify that a config definition is valid by loading and exporting it.
-- @param config_definition string The configuration JSON to verify
-- @raise SzError if the config is invalid
function SzConfig:verify_config_definition(config_definition)
    with_config_handle(config_definition, function(config_handle)
        local export_result = C.SzConfig_export_helper(config_handle)
        helpers.with_string_result(export_result, get_exc_fn, clear_exc_fn, get_code_fn)
    end)
end

--- Get the data source registry from the current config.
-- @return string JSON containing the list of registered data sources
-- @raise SzError on failure
function SzConfig:get_data_source_registry()
    return with_config_handle(self._config_definition, function(config_handle)
        local reg_result = C.SzConfig_getDataSourceRegistry_helper(config_handle)
        return helpers.with_string_result(reg_result, get_exc_fn, clear_exc_fn, get_code_fn)
    end)
end

--- Register a new data source in the current config.
-- @param data_source_code string The data source code to register (e.g., "CUSTOMERS")
-- @return string JSON with the registered data source details
-- @raise SzError on failure
function SzConfig:register_data_source(data_source_code)
    return with_config_handle(self._config_definition, function(config_handle)
        local reg_result = C.SzConfig_registerDataSource_helper(
            config_handle, helpers.build_dsrc_code_json(data_source_code))
        local result_json = helpers.with_string_result(
            reg_result, get_exc_fn, clear_exc_fn, get_code_fn)

        local export_result = C.SzConfig_export_helper(config_handle)
        self._config_definition = helpers.with_string_result(
            export_result, get_exc_fn, clear_exc_fn, get_code_fn)

        return result_json
    end)
end

--- Unregister a data source from the current config.
-- @param data_source_code string The data source code to remove
-- @raise SzError on failure
function SzConfig:unregister_data_source(data_source_code)
    with_config_handle(self._config_definition, function(config_handle)
        local rc = C.SzConfig_unregisterDataSource_helper(
            config_handle, helpers.build_dsrc_code_json(data_source_code))
        helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)

        local export_result = C.SzConfig_export_helper(config_handle)
        self._config_definition = helpers.with_string_result(
            export_result, get_exc_fn, clear_exc_fn, get_code_fn)
    end)
end

return SzConfig
