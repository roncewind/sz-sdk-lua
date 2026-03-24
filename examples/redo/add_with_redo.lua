---- add_with_redo.lua -- Add records then process all redo records
----
---- Usage: luajit examples/redo/add_with_redo.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local records = {
    {data_source = "TEST", record_id = "REDO-1",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"REDO-1","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","PHONE_NUMBER":"702-919-1300"}'},
    {data_source = "TEST", record_id = "REDO-2",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"REDO-2","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","PHONE_NUMBER":"702-919-1300"}'},
}

local ok, err = pcall(function()
    sz.factory.with_factory("add-with-redo", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()

        -- Add records
        for _, rec in ipairs(records) do
            engine:add_record(rec.data_source, rec.record_id, rec.json)
            print(string.format("Record %s added", rec.record_id))
        end

        -- Process redo records
        local count = engine:count_redo_records()
        print(string.format("\nRedo records available: %d", count))
        local processed = 0
        while true do
            local redo = engine:get_redo_record()
            if #redo == 0 then break end
            engine:process_redo_record(redo)
            processed = processed + 1
        end
        print(string.format("Processed %d redo records", processed))

        -- Cleanup
        for _, rec in ipairs(records) do
            engine:delete_record(rec.data_source, rec.record_id)
        end
        print("Records cleaned up")
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
