---- engine_priming.lua -- Prime engine for faster initial operations
----
---- Usage: luajit snippets/initialization/engine_priming.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("engine-priming", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        print("Priming Senzing engine...")
        engine:prime_engine()
        print("Engine primed successfully")
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
