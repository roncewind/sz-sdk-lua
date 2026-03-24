---- abstract_factory_with_debug.lua -- Factory with verbose logging enabled
----
---- Usage: luajit examples/initialization/abstract_factory_with_debug.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    -- Enable verbose logging (1) for debugging
    sz.factory.with_factory("abstract-factory-debug", setup.settings, 0, 1, function(factory)
        local engine = factory:create_engine()
        local product = factory:create_product()
        print("Version: " .. product:get_version())
        print("Debug logging enabled -- check Senzing log output")
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
