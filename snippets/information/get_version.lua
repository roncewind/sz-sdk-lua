---- get_version.lua -- Get Senzing version information
----
---- Usage: luajit snippets/information/get_version.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("get-version", setup.settings, 0, 0, function(factory)
        local product = factory:create_product()
        print(product:get_version())
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
