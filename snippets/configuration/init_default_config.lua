---- init_default_config.lua -- Initialize default configuration from template
----
---- Usage: luajit snippets/configuration/init_default_config.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("init-default-config", setup.settings, 0, 0, function(factory)
        local config_manager = factory:create_config_manager()

        -- Check if a config already exists
        local current_config_id = config_manager:get_default_config_id()
        if current_config_id > 0 then
            io.write("\nA configuration exists in the repository, replace it with a template configuration? (y/n)  ")
            io.flush()
            local answer = io.read("*l")
            if answer ~= "y" and answer ~= "yes" then
                os.exit(1)
            end
        end

        local config = config_manager:create_config_from_template()
        local new_config_def = config:export_config()
        config:destroy()
        local new_config_id = config_manager:set_default_config(
            new_config_def, "Code snippet init_default_config example")
        print(string.format("New default config ID: %d", new_config_id))
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
