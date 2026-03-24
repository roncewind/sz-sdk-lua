--- Sentinel constants for Senzing SDK default parameters.
--
-- Mirrors `constants.py` from the Python SDK.
-- Use these constants for self-documenting code when passing default values.
--
-- @module sz.constants
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local M = {}

--- Integer constants.
-- @section integers

--- Pass as flags when no WITH_INFO response is needed.
M.SZ_WITHOUT_INFO                         = 0

--- Pass as config_id to use the default configuration.
M.SZ_INITIALIZE_WITH_DEFAULT_CONFIGURATION = 0

--- Pass as verbose_logging to disable verbose logging.
M.SZ_NO_LOGGING                           = 0

--- Pass as verbose_logging to enable verbose logging.
M.SZ_VERBOSE_LOGGING                      = 1

--- String constants.
-- @section strings

--- Pass as attributes when no search attributes are needed.
M.SZ_NO_ATTRIBUTES          = ""

--- Pass as avoidances when no entity/record avoidances are needed.
M.SZ_NO_AVOIDANCES          = ""

--- Placeholder for empty info response.
M.SZ_NO_INFO                = ""

--- Pass as required_data_sources when none are required.
M.SZ_NO_REQUIRED_DATASOURCES = ""

--- Pass as search_profile when no search profile is needed.
M.SZ_NO_SEARCH_PROFILE      = ""

return M
