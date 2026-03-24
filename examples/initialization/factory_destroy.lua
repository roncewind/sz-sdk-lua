---- factory_destroy.lua -- Explicit factory destruction (vs with_factory)
----
---- Usage: luajit examples/initialization/factory_destroy.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    local factory = sz.SzAbstractFactory.new("factory-destroy", setup.settings, 0, 0)
    local engine = factory:create_engine()
    local product = factory:create_product()
    print("Version: " .. product:get_version())
    factory:destroy()
    print("Factory destroyed successfully")
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
