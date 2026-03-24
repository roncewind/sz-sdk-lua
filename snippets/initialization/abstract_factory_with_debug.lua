---- abstract_factory_with_debug.lua -- Factory with verbose logging
----
---- Usage: luajit snippets/initialization/abstract_factory_with_debug.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("abstract-factory-with-debug", setup.settings, 0, 1, function(factory)
        local engine = factory:create_engine()
        print("Factory created with verbose logging enabled")
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
