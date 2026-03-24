---- factory_destroy.lua -- Explicit factory destruction (vs with_factory)
----
---- Usage: luajit snippets/initialization/factory_destroy.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local factory = sz.SzAbstractFactory.new("factory-destroy", setup.settings, 0, 0)
local ok, err = pcall(function()
    local engine = factory:create_engine()
    local product = factory:create_product()
    print("Version: " .. product:get_version())
end)
factory:destroy()
print("Factory destroyed successfully")
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
