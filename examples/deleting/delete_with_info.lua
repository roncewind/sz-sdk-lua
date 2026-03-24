---- delete_with_info.lua -- Delete records with entity resolution info
----
---- Usage: luajit examples/deleting/delete_with_info.lua

local bit = require("bit")
local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("delete-with-info", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        -- First add a record to delete
        engine:add_record("TEST", "DEL-INFO-1",
            '{"DATA_SOURCE":"TEST","RECORD_ID":"DEL-INFO-1","PRIMARY_NAME_LAST":"DeleteInfo","PRIMARY_NAME_FIRST":"Test"}')
        print("Record DEL-INFO-1 added")
        -- Delete with info
        local with_info_flags = bit.bor(sz.flags.SZ_DELETE_RECORD_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO)
        local info = engine:delete_record("TEST", "DEL-INFO-1", with_info_flags)
        print(string.format("Record DEL-INFO-1 deleted, info: %s", info))
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
