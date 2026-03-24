--- SzDiagnostic -- Repository diagnostics and maintenance.
--
-- Provides methods for checking repository performance, retrieving
-- repository info and features, and purging the repository.
--
-- @classmod SzDiagnostic
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local C = require("sz.bindings")
local helpers = require("sz.helpers")

local SzDiagnostic = {}
SzDiagnostic.__index = SzDiagnostic

-- Per-component exception function bindings
local get_exc_fn   = C.SzDiagnostic_getLastException
local clear_exc_fn = C.SzDiagnostic_clearLastException
local get_code_fn  = C.SzDiagnostic_getLastExceptionCode

---------------------------------------------------------------------------
-- Constructor
---------------------------------------------------------------------------

--- Create a new SzDiagnostic instance.
-- The instance must be initialized before use.
-- @return SzDiagnostic A new uninitialized diagnostic instance
function SzDiagnostic.new()
    return setmetatable({ _destroyed = false }, SzDiagnostic)
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

--- Initialize the diagnostic component.
-- @param instance_name string The instance name for this component
-- @param settings string The Senzing engine configuration JSON
-- @param config_id number Optional config ID (default 0 for default config)
-- @param verbose_logging number Optional logging level (default 0)
-- @raise SzError on failure
function SzDiagnostic:initialize(instance_name, settings, config_id, verbose_logging)
    config_id = config_id or 0
    verbose_logging = verbose_logging or 0
    local rc
    if config_id == 0 then
        rc = C.SzDiagnostic_init(instance_name, settings, verbose_logging)
    else
        rc = C.SzDiagnostic_initWithConfigID(instance_name, settings, config_id, verbose_logging)
    end
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Destroy the diagnostic component and release resources.
-- Safe to call multiple times (idempotent).
function SzDiagnostic:destroy()
    if not self._destroyed then
        C.SzDiagnostic_destroy()
        self._destroyed = true
    end
end

--- Reinitialize the diagnostic component with a new config ID.
-- @param config_id number The new configuration ID
-- @raise SzError on failure
function SzDiagnostic:reinitialize(config_id)
    helpers.check_not_destroyed(self._destroyed, "Diagnostic")
    local rc = C.SzDiagnostic_reinit(config_id)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Public methods
---------------------------------------------------------------------------

--- Run a performance check on the repository.
-- @param seconds_to_run number The number of seconds to run the test
-- @return string JSON containing performance metrics
-- @raise SzError on failure
function SzDiagnostic:check_repository_performance(seconds_to_run)
    helpers.check_not_destroyed(self._destroyed, "Diagnostic")
    local result = C.SzDiagnostic_checkRepositoryPerformance_helper(seconds_to_run)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get information about the repository.
-- @return string JSON containing repository statistics
-- @raise SzError on failure
function SzDiagnostic:get_repository_info()
    helpers.check_not_destroyed(self._destroyed, "Diagnostic")
    local result = C.SzDiagnostic_getRepositoryInfo_helper()
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get details about a specific feature by its library feature ID.
-- @param feature_id number The library feature ID
-- @return string JSON containing feature details
-- @raise SzError on failure
function SzDiagnostic:get_feature(feature_id)
    helpers.check_not_destroyed(self._destroyed, "Diagnostic")
    local result = C.SzDiagnostic_getFeature_helper(feature_id)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Purge all data from the repository.
-- WARNING: This permanently removes all loaded records!
-- @raise SzError on failure
function SzDiagnostic:purge_repository()
    helpers.check_not_destroyed(self._destroyed, "Diagnostic")
    local rc = C.SzDiagnostic_purgeRepository()
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

return SzDiagnostic
