---- check_repository_performance.lua -- Run a Senzing performance check
----
---- Usage: luajit snippets/information/check_repository_performance.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local SECONDS_TO_RUN = 3

local ok, err = pcall(function()
    sz.factory.with_factory("check-repository-performance", setup.settings, 0, 0, function(factory)
        local diagnostic = factory:create_diagnostic()
        print(diagnostic:check_repository_performance(SECONDS_TO_RUN))
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
