---- force_resolve.lua -- Force resolve records using TRUSTED_ID
----
---- Usage: luajit examples/stewardship/force_resolve.lua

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

local records = {
    {ds = "TEST", id = "1",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"1","PRIMARY_NAME_FULL":"Patrick Smith","AKA_NAME_FULL":"Paddy Smith","ADDR_FULL":"787 Rotary Dr, Rotorville, RI, 78720","PHONE_NUMBER":"787-767-2688","DATE_OF_BIRTH":"1/12/1990"}'},
    {ds = "TEST", id = "2",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"2","PRIMARY_NAME_FULL":"Patricia Smith","ADDR_FULL":"787 Rotary Dr, Rotorville, RI, 78720","PHONE_NUMBER":"787-767-2688","DATE_OF_BIRTH":"5/4/1994"}'},
    {ds = "TEST", id = "3",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"3","PRIMARY_NAME_FULL":"Pat Smith","ADDR_FULL":"787 Rotary Dr, Rotorville, RI, 78720","PHONE_NUMBER":"787-767-2688"}'},
}

local ok, err = pcall(function()
    sz.factory.with_factory("force-resolve", setup.settings, 0, 0, function(factory)
        local diagnostic = factory:create_diagnostic()
        local engine = factory:create_engine()

        diagnostic:purge_repository()
        print()

        -- Add records
        for _, rec in ipairs(records) do
            engine:add_record(rec.ds, rec.id, rec.json)
            print(string.format("Record %s added", rec.id))
        end
        print()

        -- Show current entity resolution
        for _, rec in ipairs(records) do
            local response = engine:get_entity_by_record_id("TEST", rec.id,
                sz.flags.SZ_ENTITY_BRIEF_DEFAULT_FLAGS)
            local entity_id = response:match('"ENTITY_ID":(%d+)')
            print(string.format("Record %s currently resolves to entity %s", rec.id, entity_id))
        end

        -- Update records with TRUSTED_ID to force resolve
        print("\nUpdating records with TRUSTED_ID to force resolve...\n")

        -- Get current record JSON and add TRUSTED_ID fields
        local rec1 = engine:get_record("TEST", "1")
        local json_data_1 = rec1:match('"JSON_DATA":(%b{})')
        -- Add TRUSTED_ID to records 1 and 3
        local updated_1 = json_data_1:sub(1, -2) .. ',"TRUSTED_ID_NUMBER":"TEST_R1-TEST_R3","TRUSTED_ID_TYPE":"FORCE_RESOLVE"}'
        engine:add_record("TEST", "1", updated_1)

        local rec3 = engine:get_record("TEST", "3")
        local json_data_3 = rec3:match('"JSON_DATA":(%b{})')
        local updated_3 = json_data_3:sub(1, -2) .. ',"TRUSTED_ID_NUMBER":"TEST_R1-TEST_R3","TRUSTED_ID_TYPE":"FORCE_RESOLVE"}'
        engine:add_record("TEST", "3", updated_3)

        -- Show updated entity resolution
        for _, rec in ipairs(records) do
            local response = engine:get_entity_by_record_id("TEST", rec.id,
                sz.flags.SZ_ENTITY_BRIEF_DEFAULT_FLAGS)
            local entity_id = response:match('"ENTITY_ID":(%d+)')
            print(string.format("Record %s now resolves to entity %s", rec.id, entity_id))
        end
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
