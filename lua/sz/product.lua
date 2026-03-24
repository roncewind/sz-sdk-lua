--- SzProduct -- License and version information.
--
-- Provides methods to retrieve Senzing license and version information.
-- This is the simplest component in the SDK.
--
-- @classmod SzProduct
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local ffi = require("ffi")
local C = require("sz.bindings")
local helpers = require("sz.helpers")

local SzProduct = {}
SzProduct.__index = SzProduct

-- Per-component exception function bindings
local get_exc_fn   = C.SzProduct_getLastException
local clear_exc_fn = C.SzProduct_clearLastException
local get_code_fn  = C.SzProduct_getLastExceptionCode

---------------------------------------------------------------------------
-- Constructor
---------------------------------------------------------------------------

--- Create a new SzProduct instance.
-- The instance must be initialized before use.
-- @return SzProduct A new uninitialized product instance
function SzProduct.new()
    return setmetatable({ _destroyed = false }, SzProduct)
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

--- Initialize the product component.
-- @param instance_name string The instance name for this component
-- @param settings string The Senzing engine configuration JSON
-- @param verbose_logging number Optional logging level (default 0)
-- @raise SzError on failure
function SzProduct:initialize(instance_name, settings, verbose_logging)
    verbose_logging = verbose_logging or 0
    local rc = C.SzProduct_init(instance_name, settings, verbose_logging)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Destroy the product component and release resources.
-- Safe to call multiple times (idempotent).
function SzProduct:destroy()
    if not self._destroyed then
        C.SzProduct_destroy()
        self._destroyed = true
    end
end

---------------------------------------------------------------------------
-- Public methods
---------------------------------------------------------------------------

--- Get the Senzing license information as a JSON string.
-- @return string JSON containing license details
-- @raise SzNotInitializedError if destroyed
function SzProduct:get_license()
    helpers.check_not_destroyed(self._destroyed, "Product")
    return ffi.string(C.SzProduct_getLicense())
end

--- Get the Senzing version information as a JSON string.
-- @return string JSON containing version details
-- @raise SzNotInitializedError if destroyed
function SzProduct:get_version()
    helpers.check_not_destroyed(self._destroyed, "Product")
    return ffi.string(C.SzProduct_getVersion())
end

return SzProduct
