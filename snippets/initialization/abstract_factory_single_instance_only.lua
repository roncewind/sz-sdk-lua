---- abstract_factory_single_instance_only.lua -- Demonstrates single-instance behavior
----
---- Usage: luajit snippets/initialization/abstract_factory_single_instance_only.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

-- Try creating 2 factories where arguments differ
local factory_1, engine_1

local ok1, err1 = pcall(function()
    print("\nCreating first abstract factory...")
    factory_1 = sz.SzAbstractFactory.new("ABSTRACT_FACTORY_1", setup.settings, 0, 0)
    engine_1 = factory_1:create_engine()
    print("\tFirst abstract factory and engine created")
    print(string.format("\tUsing engine_1: %d", engine_1:get_active_config_id()))

    print("\nCreating second abstract factory...")
    local factory_2 = sz.SzAbstractFactory.new("ABSTRACT_FACTORY_2", setup.settings, 0, 0)
    local engine_2 = factory_2:create_engine()
    print("\tSecond abstract factory and engine created")
    print(string.format("\tUsing engine_2: %d", engine_2:get_active_config_id()))
end)
if not ok1 then
    print(string.format("\t%s", tostring(err1)))
end

-- Destroy the first factory
factory_1:destroy()
print("\nFirst abstract factory has been destroyed")

-- Try to use the engine from the destroyed factory
local ok2, err2 = pcall(function()
    print("\nTrying engine_1 from first abstract factory again...")
    print(string.format("\tUsing engine_1: %d", engine_1:get_active_config_id()))
end)
if not ok2 then
    print(string.format("\t%s", tostring(err2)))
end

-- Now re-create the second factory successfully
local ok3, err3 = pcall(function()
    print("\nTrying second abstract factory again...")
    local factory_2 = sz.SzAbstractFactory.new("ABSTRACT_FACTORY_2", setup.settings, 0, 0)
    local engine_2 = factory_2:create_engine()
    print("\tCreated second abstract factory and engine after first was destroyed")
    print(string.format("\tUsing engine_2: %d", engine_2:get_active_config_id()))
    factory_2:destroy()
end)
if not ok3 then
    print(string.format("\t%s", tostring(err3)))
end
