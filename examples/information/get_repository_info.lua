---- get_repository_info.lua -- Get Senzing repository information
----
---- Usage: luajit examples/information/get_repository_info.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("get-repository-info", setup.settings, 0, 0, function(factory)
        local diag = factory:create_diagnostic()
        print(diag:get_repository_info())
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
