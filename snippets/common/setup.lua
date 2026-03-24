---- setup.lua -- Shared bootstrap for Senzing code snippets
----
---- Every snippet loads this file first via:
----   local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
----
---- It sets up the Lua path and provides the settings string.

-- Add the SDK source to the package path
local script_dir = arg[0]:match("(.*/)")
if not script_dir then script_dir = "./" end
package.path = script_dir .. "/../../lua/?.lua;" ..
               script_dir .. "/../../lua/?/init.lua;" ..
               package.path

local M = {}

M.settings = os.getenv("SENZING_ENGINE_CONFIGURATION_JSON")
if not M.settings then
    error("Set SENZING_ENGINE_CONFIGURATION_JSON environment variable")
end

return M
