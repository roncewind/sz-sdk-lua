--- SzConfigManager -- Configuration lifecycle management.
--
-- Provides methods for creating, registering, and managing Senzing
-- configurations in the repository. Creates `SzConfig` objects for
-- config manipulation.
--
-- @classmod SzConfigManager
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local C = require("sz.bindings")
local helpers = require("sz.helpers")
local SzConfig = require("sz.config")

local SzConfigManager = {}
SzConfigManager.__index = SzConfigManager

-- Per-component exception function bindings
local get_exc_fn   = C.SzConfigMgr_getLastException
local clear_exc_fn = C.SzConfigMgr_clearLastException
local get_code_fn  = C.SzConfigMgr_getLastExceptionCode

---------------------------------------------------------------------------
-- Constructor
---------------------------------------------------------------------------

--- Create a new SzConfigManager instance.
-- The instance must be initialized before use.
-- @return SzConfigManager A new uninitialized config manager instance
function SzConfigManager.new()
    return setmetatable({
        _destroyed = false,
        _instance_name = "",
        _settings = "",
        _verbose_logging = 0,
    }, SzConfigManager)
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

--- Initialize the config manager component.
-- @param instance_name string The instance name for this component
-- @param settings string The Senzing engine configuration JSON
-- @param verbose_logging number Optional logging level (default 0)
-- @raise SzError on failure
function SzConfigManager:initialize(instance_name, settings, verbose_logging)
    verbose_logging = verbose_logging or 0
    self._instance_name = instance_name
    self._settings = settings
    self._verbose_logging = verbose_logging
    local rc = C.SzConfigMgr_init(instance_name, settings, verbose_logging)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Destroy the config manager component and release resources.
-- Safe to call multiple times (idempotent).
function SzConfigManager:destroy()
    if not self._destroyed then
        C.SzConfigMgr_destroy()
        self._destroyed = true
    end
end

---------------------------------------------------------------------------
-- Public methods
---------------------------------------------------------------------------

--- Create an SzConfig from a registered config ID.
-- @param config_id number The configuration ID to load
-- @return SzConfig An initialized config object with the loaded definition
-- @raise SzError on failure
function SzConfigManager:create_config_from_config_id(config_id)
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local result = C.SzConfigMgr_getConfig_helper(config_id)
    local config_str = helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    local config = SzConfig.new()
    config:initialize(self._instance_name, self._settings, self._verbose_logging)
    config:verify_config_definition(config_str)
    config:import_config_definition(config_str)
    return config
end

--- Create an SzConfig from a JSON config definition string.
-- @param config_definition string The configuration JSON
-- @return SzConfig An initialized config object with the given definition
-- @raise SzError if the definition is invalid
function SzConfigManager:create_config_from_string(config_definition)
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local config = SzConfig.new()
    config:initialize(self._instance_name, self._settings, self._verbose_logging)
    config:verify_config_definition(config_definition)
    config:import_config_definition(config_definition)
    return config
end

--- Create an SzConfig from the default template.
-- @return SzConfig An initialized config object with the template definition
-- @raise SzError on failure
function SzConfigManager:create_config_from_template()
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local config = SzConfig.new()
    config:initialize(self._instance_name, self._settings, self._verbose_logging)
    config:import_template()
    return config
end

--- Get the configuration registry as a JSON string.
-- @return string JSON listing all registered configurations
-- @raise SzError on failure
function SzConfigManager:get_config_registry()
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local result = C.SzConfigMgr_getConfigRegistry_helper()
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get the default configuration ID.
-- @return number The default config ID
-- @raise SzError on failure
function SzConfigManager:get_default_config_id()
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local result = C.SzConfigMgr_getDefaultConfigID_helper()
    return helpers.with_int64_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Register a new configuration in the repository.
-- @param config_definition string The configuration JSON to register
-- @param config_comment string A description of the configuration
-- @return number The new config ID
-- @raise SzError on failure
function SzConfigManager:register_config(config_definition, config_comment)
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local result = C.SzConfigMgr_registerConfig_helper(config_definition, config_comment)
    return helpers.with_int64_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Atomically replace the default config ID (optimistic concurrency).
-- @param current_default_config_id number The expected current default ID
-- @param new_default_config_id number The new default ID to set
-- @raise SzReplaceConflictError if the current default has changed
-- @raise SzError on other failures
function SzConfigManager:replace_default_config_id(current_default_config_id, new_default_config_id)
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local rc = C.SzConfigMgr_replaceDefaultConfigID(current_default_config_id, new_default_config_id)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Register a config and set it as the default in one operation.
-- @param config_definition string The configuration JSON to register
-- @param config_comment string A description of the configuration
-- @return number The new config ID
-- @raise SzError on failure
function SzConfigManager:set_default_config(config_definition, config_comment)
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local new_id = self:register_config(config_definition, config_comment)
    local rc = C.SzConfigMgr_setDefaultConfigID(new_id)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
    return new_id
end

--- Set the default configuration ID to an already-registered config.
-- @param config_id number The config ID to set as default
-- @raise SzError on failure
function SzConfigManager:set_default_config_id(config_id)
    helpers.check_not_destroyed(self._destroyed, "ConfigManager")
    local rc = C.SzConfigMgr_setDefaultConfigID(config_id)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

return SzConfigManager
