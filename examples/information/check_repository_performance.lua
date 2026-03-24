---- check_repository_performance.lua -- Check Senzing repository performance
----
---- Usage: luajit examples/information/check_repository_performance.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("check-perf", setup.settings, 0, 0, function(factory)
        local diag = factory:create_diagnostic()
        print(diag:check_repository_performance(3))
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
