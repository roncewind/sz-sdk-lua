---- init_default_config.lua -- Initialize default configuration from template
----
---- Usage: luajit examples/configuration/init_default_config.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("init-default-config", setup.settings, 0, 0, function(factory)
        local config_manager = factory:create_config_manager()
        local config = config_manager:create_config_from_template()
        local config_str = config:export_config()
        config:destroy()
        local new_id = config_manager:set_default_config(config_str, "Initial default configuration")
        print(string.format("Default config ID set to: %d", new_id))
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
