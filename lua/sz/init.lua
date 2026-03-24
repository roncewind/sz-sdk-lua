--- Umbrella module for the Senzing SDK for Lua.
--
-- Provides access to all Senzing components, flags, constants, and errors.
--
-- @module sz
-- @usage local sz = require("sz")
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local M = {}

--- Foundation modules.
-- @section foundation

--- Error hierarchy and error code map.
-- @see sz.errors
M.errors    = require("sz.errors")

--- Engine flags as 64-bit constants.
-- @see sz.flags
M.flags     = require("sz.flags")

--- Sentinel constants for default parameters.
-- @see sz.constants
M.constants = require("sz.constants")

--- Result checking, memory management, and JSON building helpers.
-- @see sz.helpers
M.helpers   = require("sz.helpers")

--- Component classes.
-- @section components

--- SzProduct class for license and version info.
-- @see sz.product
M.SzProduct       = require("sz.product")

--- SzEngine class for entity resolution operations.
-- @see sz.engine
M.SzEngine        = require("sz.engine")

--- SzConfig class for configuration manipulation.
-- @see sz.config
M.SzConfig        = require("sz.config")

--- SzConfigManager class for configuration lifecycle management.
-- @see sz.config_manager
M.SzConfigManager = require("sz.config_manager")

--- SzDiagnostic class for repository diagnostics.
-- @see sz.diagnostic
M.SzDiagnostic    = require("sz.diagnostic")

--- Factory.
-- @section factory

local factory_mod      = require("sz.factory")

--- SzAbstractFactory class for creating Senzing components.
-- @see sz.factory
M.SzAbstractFactory    = factory_mod.SzAbstractFactory

--- Factory module with `with_factory` convenience function.
-- @see sz.factory
M.factory              = factory_mod

return M
