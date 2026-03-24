---- get_data_source_registry.lua -- Get data sources from current config
----
---- Usage: luajit snippets/configuration/get_data_source_registry.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("get-data-source-registry", setup.settings, 0, 0, function(factory)
        local config_manager = factory:create_config_manager()
        local config_id = config_manager:get_default_config_id()
        local config = config_manager:create_config_from_config_id(config_id)
        print(config:get_data_source_registry())
        config:destroy()
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
