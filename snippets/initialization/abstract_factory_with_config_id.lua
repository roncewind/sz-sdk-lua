---- abstract_factory_with_config_id.lua -- Factory with explicit config ID
----
---- Usage: luajit snippets/initialization/abstract_factory_with_config_id.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

-- First get the default config ID
local config_id = 0
sz.factory.with_factory("get-config-id", setup.settings, 0, 0, function(factory)
    local config_manager = factory:create_config_manager()
    config_id = config_manager:get_default_config_id()
end)

-- Now create a factory using the specific config ID
local ok, err = pcall(function()
    sz.factory.with_factory("abstract-factory-with-config-id", setup.settings, config_id, 0, function(factory)
        local engine = factory:create_engine()
        local active_id = engine:get_active_config_id()
        print(string.format("Requested config ID: %d", config_id))
        print(string.format("Active config ID:    %d", active_id))
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
