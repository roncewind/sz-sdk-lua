---- add_truthset.lua -- Add all truthset records
----
---- Usage: luajit examples/loading/add_truthset.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local truthset = {
    {ds = "CUSTOMERS", id = "1001", json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1001","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","ADDR_LINE1":"123 Main Street","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","PHONE_NUMBER":"702-919-1300","EMAIL_ADDRESS":"bsmith@work.com"}'},
    {ds = "CUSTOMERS", id = "1002", json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1002","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","DATE_OF_BIRTH":"11/12/1978","ADDR_LINE1":"1515 Adela Lane","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","PHONE_NUMBER":"702-919-1300"}'},
    {ds = "CUSTOMERS", id = "1003", json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1003","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","PRIMARY_NAME_MIDDLE":"J","DATE_OF_BIRTH":"12/11/1978","EMAIL_ADDRESS":"bsmith@work.com"}'},
    {ds = "REFERENCE", id = "2001", json = '{"DATA_SOURCE":"REFERENCE","RECORD_ID":"2001","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","ADDR_LINE1":"123 Main Street","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","PHONE_NUMBER":"702-919-1300"}'},
    {ds = "WATCHLIST", id = "3001", json = '{"DATA_SOURCE":"WATCHLIST","RECORD_ID":"3001","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978"}'},
}

local ok, err = pcall(function()
    sz.factory.with_factory("add-truthset", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        for _, rec in ipairs(truthset) do
            engine:add_record(rec.ds, rec.id, rec.json)
            print(string.format("Record %s:%s added", rec.ds, rec.id))
        end
        print(string.format("\nLoaded %d records", #truthset))
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
