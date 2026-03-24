---- force_unresolve.lua -- Force unresolve records using TRUSTED_ID
----
---- Usage: luajit snippets/stewardship/force_unresolve.lua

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
    print("Aborting.")
    os.exit(0)
end

local records = {
    {ds = "TEST", id = "4",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"4","PRIMARY_NAME_FULL":"Elizabeth Jones","ADDR_FULL":"787 Rotary Dr, Rotorville, RI, 78720","PHONE_NUMBER":"787-767-2688","DATE_OF_BIRTH":"1/12/1990"}'},
    {ds = "TEST", id = "5",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"5","PRIMARY_NAME_FULL":"Beth Jones","ADDR_FULL":"787 Rotary Dr, Rotorville, RI, 78720","PHONE_NUMBER":"787-767-2688","DATE_OF_BIRTH":"1/12/1990"}'},
    {ds = "TEST", id = "6",
     json = '{"DATA_SOURCE":"TEST","RECORD_ID":"6","PRIMARY_NAME_FULL":"Betsey Jones","ADDR_FULL":"787 Rotary Dr, Rotorville, RI, 78720","PHONE_NUMBER":"787-767-2688","DATE_OF_BIRTH":"1/12/1990"}'},
}

local ok, err = pcall(function()
    sz.factory.with_factory("force-unresolve", setup.settings, 0, 0, function(factory)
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
            local resp = engine:get_entity_by_record_id("TEST", rec.id,
                sz.flags.SZ_ENTITY_BRIEF_DEFAULT_FLAGS)
            local entity_id = resp:match('"ENTITY_ID":(%d+)')
            print(string.format("Record %s currently resolves to entity %s", rec.id, entity_id))
        end

        -- Update records with TRUSTED_ID to force unresolve
        print("\nUpdating records with TRUSTED_ID to force unresolve...\n")

        -- Each record gets a unique TRUSTED_ID to force them apart
        local rec4 = engine:get_record("TEST", "4")
        local json_data_4 = rec4:match('"JSON_DATA":(%b{})')
        local updated_4 = json_data_4:sub(1, -2) .. ',"TRUSTED_ID_NUMBER":"TEST_R4-TEST_R6","TRUSTED_ID_TYPE":"FORCE_UNRESOLVE"}'
        engine:add_record("TEST", "4", updated_4)

        local rec6 = engine:get_record("TEST", "6")
        local json_data_6 = rec6:match('"JSON_DATA":(%b{})')
        local updated_6 = json_data_6:sub(1, -2) .. ',"TRUSTED_ID_NUMBER":"TEST_R6-TEST_R4","TRUSTED_ID_TYPE":"FORCE_UNRESOLVE"}'
        engine:add_record("TEST", "6", updated_6)

        -- Show updated entity resolution
        for _, rec in ipairs(records) do
            local resp = engine:get_entity_by_record_id("TEST", rec.id,
                sz.flags.SZ_ENTITY_BRIEF_DEFAULT_FLAGS)
            local entity_id = resp:match('"ENTITY_ID":(%d+)')
            print(string.format("Record %s now resolves to entity %s", rec.id, entity_id))
        end
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
