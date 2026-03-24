---- delete_record.lua -- Delete a single record
----
---- Usage: luajit examples/deleting/delete_record.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("delete-record", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        -- First add a record to delete
        engine:add_record("TEST", "DEL-1",
            '{"DATA_SOURCE":"TEST","RECORD_ID":"DEL-1","PRIMARY_NAME_LAST":"DeleteMe","PRIMARY_NAME_FIRST":"Test"}')
        print("Record DEL-1 added")
        -- Now delete it
        engine:delete_record("TEST", "DEL-1")
        print("Record DEL-1 deleted")
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
