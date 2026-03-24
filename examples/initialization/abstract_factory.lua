---- abstract_factory.lua -- Basic factory creation
----
---- Usage: luajit examples/initialization/abstract_factory.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("abstract-factory", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local product = factory:create_product()
        local config_manager = factory:create_config_manager()
        local diagnostic = factory:create_diagnostic()
        print("Factory created all components successfully")
        print("Version: " .. product:get_version())
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
