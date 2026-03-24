---- add_with_info.lua -- Add records with entity resolution info
----
---- Usage: luajit examples/loading/add_with_info.lua

local bit = require("bit")
local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local records = {
    {data_source = "TEST", record_id = "1001",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1001","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","PHONE_NUMBER":"702-919-1300"}'},
    {data_source = "TEST", record_id = "1002",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1002","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","DATE_OF_BIRTH":"11/12/1978","PHONE_NUMBER":"702-919-1300"}'},
}

local ok, err = pcall(function()
    sz.factory.with_factory("add-with-info", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local with_info_flags = bit.bor(sz.flags.SZ_ADD_RECORD_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO)
        for _, rec in ipairs(records) do
            local info = engine:add_record(rec.data_source, rec.record_id, rec.json, with_info_flags)
            print(string.format("Record %s added, info: %s", rec.record_id, info))
        end
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
