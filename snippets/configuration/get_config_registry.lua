---- get_config_registry.lua -- Get the Senzing config registry
----
---- Usage: luajit snippets/configuration/get_config_registry.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("get-config-registry", setup.settings, 0, 0, function(factory)
        local config_manager = factory:create_config_manager()
        print(config_manager:get_config_registry())
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
