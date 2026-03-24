---- get_stats.lua -- Get Senzing engine statistics
----
---- Usage: luajit examples/information/get_stats.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("get-stats", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        print(engine:get_stats())
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
