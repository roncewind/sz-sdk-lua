---- abstract_factory_with_config_id.lua -- Factory with specific config ID
----
---- Usage: luajit examples/initialization/abstract_factory_with_config_id.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    -- First get the current default config ID
    sz.factory.with_factory("get-config-id", setup.settings, 0, 0, function(temp_factory)
        local config_manager = temp_factory:create_config_manager()
        local config_id = config_manager:get_default_config_id()
        print(string.format("Using config ID: %d", config_id))
    end)

    -- Now create a factory with that config ID
    -- (In practice, you'd pass the config_id directly)
    sz.factory.with_factory("abstract-factory-with-config-id", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local active_id = engine:get_active_config_id()
        print(string.format("Active config ID: %d", active_id))
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
