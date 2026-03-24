--- SzAbstractFactory -- Factory for creating Senzing components.
--
-- Provides a factory pattern for creating and managing Senzing component
-- instances. The `with_factory` convenience function ensures proper
-- cleanup of all created components.
--
-- @module sz.factory
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local SzEngine = require("sz.engine")
local SzProduct = require("sz.product")
local SzConfigManager = require("sz.config_manager")
local SzDiagnostic = require("sz.diagnostic")

--- @type SzAbstractFactory
local SzAbstractFactory = {}
SzAbstractFactory.__index = SzAbstractFactory

---------------------------------------------------------------------------
-- Constructor
---------------------------------------------------------------------------

--- Create a new SzAbstractFactory instance.
-- @param instance_name string The instance name for created components
-- @param settings string The Senzing engine configuration JSON
-- @param config_id number Optional config ID (default 0 for default config)
-- @param verbose_logging number Optional logging level (default 0)
-- @return SzAbstractFactory A new factory instance
function SzAbstractFactory.new(instance_name, settings, config_id, verbose_logging)
    return setmetatable({
        _instance_name = instance_name or "",
        _settings = settings or "",
        _config_id = config_id or 0,
        _verbose_logging = verbose_logging or 0,
        _destroyed = false,
        _created_objects = {},
    }, SzAbstractFactory)
end

---------------------------------------------------------------------------
-- Factory methods
---------------------------------------------------------------------------

--- Create and initialize an SzEngine instance.
-- @return SzEngine An initialized engine instance
-- @raise SzError on failure
function SzAbstractFactory:create_engine()
    local engine = SzEngine.new()
    engine:initialize(self._instance_name, self._settings,
                      self._config_id, self._verbose_logging)
    self._created_objects[#self._created_objects + 1] = engine
    return engine
end

--- Create and initialize an SzProduct instance.
-- @return SzProduct An initialized product instance
-- @raise SzError on failure
function SzAbstractFactory:create_product()
    local product = SzProduct.new()
    product:initialize(self._instance_name, self._settings, self._verbose_logging)
    self._created_objects[#self._created_objects + 1] = product
    return product
end

--- Create and initialize an SzConfigManager instance.
-- @return SzConfigManager An initialized config manager instance
-- @raise SzError on failure
function SzAbstractFactory:create_config_manager()
    local mgr = SzConfigManager.new()
    mgr:initialize(self._instance_name, self._settings, self._verbose_logging)
    self._created_objects[#self._created_objects + 1] = mgr
    return mgr
end

--- Create and initialize an SzDiagnostic instance.
-- @return SzDiagnostic An initialized diagnostic instance
-- @raise SzError on failure
function SzAbstractFactory:create_diagnostic()
    local diag = SzDiagnostic.new()
    diag:initialize(self._instance_name, self._settings,
                    self._config_id, self._verbose_logging)
    self._created_objects[#self._created_objects + 1] = diag
    return diag
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

--- Destroy the factory and all created components.
-- Components are destroyed in order; errors during individual destroy
-- calls are silently ignored. Safe to call multiple times (idempotent).
function SzAbstractFactory:destroy()
    if not self._destroyed then
        for _, obj in ipairs(self._created_objects) do
            pcall(function() obj:destroy() end)
        end
        self._created_objects = {}
        self._destroyed = true
    end
end

--- Reinitialize all created components with a new config ID.
-- Only components that support reinitialize are affected.
-- @param config_id number The new configuration ID
-- @raise SzError on failure
function SzAbstractFactory:reinitialize(config_id)
    for _, obj in ipairs(self._created_objects) do
        if obj.reinitialize then
            obj:reinitialize(config_id)
        end
    end
end

---------------------------------------------------------------------------
-- Convenience function
---------------------------------------------------------------------------

--- Create a factory, call a function with it, and ensure cleanup.
-- The factory is always destroyed after the function returns or raises.
--
-- @param instance_name string The instance name for created components
-- @param settings string The Senzing engine configuration JSON
-- @param config_id number Config ID (0 for default)
-- @param verbose_logging number Logging level (0 = off, 1 = verbose)
-- @param fn function The function to call with the factory as its argument
-- @raise Reraises any error from fn after cleanup
-- @usage
--   sz.factory.with_factory("my-app", settings, 0, 0, function(factory)
--       local engine = factory:create_engine()
--       engine:add_record("TEST", "1", '{"RECORD_ID":"1"}')
--   end)
local function with_factory(instance_name, settings, config_id, verbose_logging, fn)
    local factory = SzAbstractFactory.new(instance_name, settings, config_id, verbose_logging)
    local ok, err = pcall(fn, factory)
    factory:destroy()
    if not ok then error(err, 0) end
end

return {
    SzAbstractFactory = SzAbstractFactory,
    with_factory = with_factory,
}
