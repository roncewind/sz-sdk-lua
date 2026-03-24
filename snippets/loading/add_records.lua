---- add_records.lua -- Add inline records to Senzing
----
---- Usage: luajit snippets/loading/add_records.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local records = {
    {data_source = "TEST", record_id = "1001",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1001","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","ADDR_FULL":"123 Main Street, Las Vegas NV 89132","PHONE_NUMBER":"702-919-1300","EMAIL_ADDRESS":"bsmith@work.com"}'},
    {data_source = "TEST", record_id = "1002",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1002","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith II","PRIMARY_NAME_FIRST":"Bob","DATE_OF_BIRTH":"11/12/1978","ADDR_LINE1":"1515 Adela Lane","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89111","PHONE_NUMBER":"702-919-1300"}'},
    {data_source = "TEST", record_id = "1003",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1003","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","PRIMARY_NAME_MIDDLE":"J","DATE_OF_BIRTH":"12/11/1978","EMAIL_ADDRESS":"bsmith@work.com"}'},
    {data_source = "TEST", record_id = "1004",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1004","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"B","ADDR_LINE1":"1515 Adela Ln","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89132","EMAIL_ADDRESS":"bsmith@work.com"}'},
    {data_source = "TEST", record_id = "1005",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1005","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Rob","PRIMARY_NAME_MIDDLE":"E","DRIVERS_LICENSE_NUMBER":"112233","DRIVERS_LICENSE_STATE":"NV","ADDR_LINE1":"123 E Main St","ADDR_CITY":"Henderson","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89132"}'},
}

local ok, err = pcall(function()
    sz.factory.with_factory("add-records", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        for _, rec in ipairs(records) do
            engine:add_record(rec.data_source, rec.record_id, rec.json)
            print(string.format("Record %s added", rec.record_id))
        end
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
