---- purge_repository.lua -- Purge the Senzing datastore
----
---- Usage: luajit snippets/initialization/purge_repository.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

io.write([[
**************************************** WARNING ****************************************

This snippet will purge all currently loaded data from the Senzing datastore!
Before proceeding, all instances of Senzing (custom code, tools, etc.) must be shut down.

*****************************************************************************************

Are you sure you want to continue and purge the Senzing datastore? Type YESPURGESENZING to purge: ]])
io.flush()

local response = io.read("*l")
if response ~= "YESPURGESENZING" then
    os.exit(1)
end

local ok, err = pcall(function()
    sz.factory.with_factory("purge-repository", setup.settings, 0, 0, function(factory)
        local diagnostic = factory:create_diagnostic()
        diagnostic:purge_repository()
        print("\nSenzing datastore purged")
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
