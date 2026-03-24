---- purge_repository.lua -- Purge all data from the Senzing repository
----
---- Usage: luajit examples/initialization/purge_repository.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

io.write([[
**************************************** WARNING ****************************************

This example will purge all currently loaded data from the Senzing datastore!
Before proceeding, all instances of Senzing (custom code, tools, etc.) must be shut down.

*****************************************************************************************

Are you sure you want to continue and purge the Senzing datastore? Type YESPURGESENZING to purge: ]])
io.flush()

local response = io.read("*l")
if response ~= "YESPURGESENZING" then
    print("Aborting.")
    os.exit(0)
end

local ok, err = pcall(function()
    sz.factory.with_factory("purge-repository", setup.settings, 0, 0, function(factory)
        local diagnostic = factory:create_diagnostic()
        diagnostic:purge_repository()
        print("Repository purged successfully")
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
