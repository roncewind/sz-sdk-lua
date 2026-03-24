---- abstract_factory_parameters.lua -- Factory with programmatic settings
----
---- Usage: luajit snippets/initialization/abstract_factory_parameters.lua

-- Build settings as a JSON string programmatically
local settings = string.format(
    '{"PIPELINE":{"CONFIGPATH":"%s","RESOURCEPATH":"%s","SUPPORTPATH":"%s"},"SQL":{"CONNECTION":"%s"}}',
    "/etc/opt/senzing",
    "/opt/senzing/er/resources",
    "/opt/senzing/data",
    "sqlite3://na:na@/tmp/sqlite/G2C.db")

-- Add the SDK source to the package path
local script_dir = arg[0]:match("(.*/)")
if not script_dir then script_dir = "./" end
package.path = script_dir .. "/../../lua/?.lua;" ..
               script_dir .. "/../../lua/?/init.lua;" ..
               package.path

local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("abstract-factory-parameters", settings, 0, 0, function(factory)
        local config_manager = factory:create_config_manager()
        local diagnostic = factory:create_diagnostic()
        local engine = factory:create_engine()
        local product = factory:create_product()
        print("Factory created all components successfully")
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
