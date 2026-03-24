---- abstract_factory_single_instance.lua -- Single instance factory pattern
----
---- Usage: luajit examples/initialization/abstract_factory_single_instance.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("single-instance", setup.settings, 0, 0, function(factory)
        -- Create only the components you need
        local engine = factory:create_engine()
        local product = factory:create_product()

        print("Version: " .. product:get_version())
        print(string.format("Active config ID: %d", engine:get_active_config_id()))
        -- Factory cleanup happens automatically via with_factory
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
