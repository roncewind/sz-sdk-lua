---- register_data_sources.lua -- Register data sources in Senzing configuration
----
---- Usage: luajit snippets/configuration/register_data_sources.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("register-data-sources", setup.settings, 0, 0, function(factory)
        local config_manager = factory:create_config_manager()
        local current_config_id = config_manager:get_default_config_id()
        local config = config_manager:create_config_from_config_id(current_config_id)

        -- Register data sources
        for _, data_source in ipairs({"CUSTOMERS", "REFERENCE", "WATCHLIST"}) do
            config:register_data_source(data_source)
        end

        -- Export, register, and atomically replace the default config
        local new_config = config:export_config()
        config:destroy()
        local new_config_id = config_manager:register_config(
            new_config, "Code snippet register_data_source example")
        config_manager:replace_default_config_id(current_config_id, new_config_id)
        print(string.format("New default config ID: %d", new_config_id))
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
