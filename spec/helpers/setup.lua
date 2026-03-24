---- setup.lua -- Test infrastructure: settings, truthset, DB setup
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local SzEngine = require("sz.engine")
local SzProduct = require("sz.product")
local SzConfig = require("sz.config")
local SzConfigManager = require("sz.config_manager")
local SzDiagnostic = require("sz.diagnostic")
local factory_mod = require("sz.factory")

local M = {}

---------------------------------------------------------------------------
-- Test configuration
---------------------------------------------------------------------------

M.TEST_INSTANCE_NAME = "Testing"
M.TEST_SETTINGS = '{"PIPELINE":{"CONFIGPATH":"/etc/opt/senzing","RESOURCEPATH":"/opt/senzing/er/resources","SUPPORTPATH":"/opt/senzing/data"},"SQL":{"CONNECTION":"sqlite3://na:na@/tmp/sqlite/G2C.db"}}'

---------------------------------------------------------------------------
-- Truthset data sources
---------------------------------------------------------------------------

M.TRUTHSET_DATASOURCES = {"CUSTOMERS", "REFERENCE", "WATCHLIST"}

---------------------------------------------------------------------------
-- Truthset records -- CUSTOMERS
---------------------------------------------------------------------------

M.TRUTHSET_CUSTOMER_RECORDS = {
    {data_source = "CUSTOMERS", id = "1001",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1001","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","ADDR_TYPE":"MAILING","ADDR_LINE1":"123 Main Street","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89132","PHONE_TYPE":"HOME","PHONE_NUMBER":"702-919-1300","EMAIL_ADDRESS":"bsmith@work.com","DATE":"1/2/18","STATUS":"Active","AMOUNT":"100"}'},
    {data_source = "CUSTOMERS", id = "1002",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1002","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","DATE_OF_BIRTH":"11/12/1978","ADDR_TYPE":"HOME","ADDR_LINE1":"1515 Adela Lane","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89111","PHONE_TYPE":"MOBILE","PHONE_NUMBER":"702-919-1300","DATE":"3/10/17","STATUS":"Inactive","AMOUNT":"200"}'},
    {data_source = "CUSTOMERS", id = "1003",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1003","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","PRIMARY_NAME_MIDDLE":"J","DATE_OF_BIRTH":"12/11/1978","EMAIL_ADDRESS":"bsmith@work.com","DATE":"4/9/16","STATUS":"Active","AMOUNT":"300"}'},
    {data_source = "CUSTOMERS", id = "1004",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1004","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"B","DATE_OF_BIRTH":"12/11/1978","ADDR_TYPE":"MAILING","ADDR_LINE1":"123 Main Street","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89132","EMAIL_ADDRESS":"bsmith@work.com","DATE":"1/5/15","STATUS":"Inactive","AMOUNT":"400"}'},
    {data_source = "CUSTOMERS", id = "1005",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1005","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Jones","PRIMARY_NAME_FIRST":"Margaret","DATE_OF_BIRTH":"05/03/1975","ADDR_TYPE":"HOME","ADDR_LINE1":"500 Oak Blvd","ADDR_CITY":"Henderson","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89015","PHONE_TYPE":"HOME","PHONE_NUMBER":"702-555-1234","DATE":"2/2/19","STATUS":"Active","AMOUNT":"500"}'},
    {data_source = "CUSTOMERS", id = "1006",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1006","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Jones","PRIMARY_NAME_FIRST":"Maggie","DATE_OF_BIRTH":"03/05/1975","ADDR_TYPE":"MAILING","ADDR_LINE1":"500 Oak Boulevard","ADDR_CITY":"Henderson","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89015","DATE":"5/7/18","STATUS":"Active","AMOUNT":"600"}'},
    {data_source = "CUSTOMERS", id = "1007",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1007","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Williams","PRIMARY_NAME_FIRST":"John","DATE_OF_BIRTH":"06/15/1980","ADDR_TYPE":"HOME","ADDR_LINE1":"200 Elm Ave","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89101","PHONE_TYPE":"WORK","PHONE_NUMBER":"702-555-5678","DATE":"8/12/17","STATUS":"Active","AMOUNT":"700"}'},
    {data_source = "CUSTOMERS", id = "1008",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1008","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Davis","PRIMARY_NAME_FIRST":"Jennifer","DATE_OF_BIRTH":"09/22/1985","ADDR_TYPE":"HOME","ADDR_LINE1":"750 Pine St","ADDR_CITY":"Henderson","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89011","EMAIL_ADDRESS":"jdavis@email.com","DATE":"6/1/18","STATUS":"Inactive","AMOUNT":"800"}'},
    {data_source = "CUSTOMERS", id = "1009",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1009","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Garcia","PRIMARY_NAME_FIRST":"Carlos","DATE_OF_BIRTH":"03/17/1990","ADDR_TYPE":"HOME","ADDR_LINE1":"300 Maple Dr","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89102","PHONE_TYPE":"MOBILE","PHONE_NUMBER":"702-555-9999","DATE":"9/20/17","STATUS":"Active","AMOUNT":"900"}'},
    {data_source = "CUSTOMERS", id = "1010",
     json = '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1010","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Brown","PRIMARY_NAME_FIRST":"Lisa","DATE_OF_BIRTH":"07/04/1982","ADDR_TYPE":"HOME","ADDR_LINE1":"425 Cherry Lane","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89103","EMAIL_ADDRESS":"lbrown@email.com","DATE":"3/15/19","STATUS":"Active","AMOUNT":"1000"}'},
}

---------------------------------------------------------------------------
-- Truthset records -- REFERENCE
---------------------------------------------------------------------------

M.TRUTHSET_REFERENCE_RECORDS = {
    {data_source = "REFERENCE", id = "2001",
     json = '{"DATA_SOURCE":"REFERENCE","RECORD_ID":"2001","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","ADDR_TYPE":"MAILING","ADDR_LINE1":"123 Main Street","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89132","PHONE_TYPE":"HOME","PHONE_NUMBER":"702-919-1300"}'},
    {data_source = "REFERENCE", id = "2002",
     json = '{"DATA_SOURCE":"REFERENCE","RECORD_ID":"2002","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Williams","PRIMARY_NAME_FIRST":"John","DATE_OF_BIRTH":"06/15/1980","ADDR_TYPE":"HOME","ADDR_LINE1":"200 Elm Avenue","ADDR_CITY":"Las Vegas","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89101"}'},
    {data_source = "REFERENCE", id = "2003",
     json = '{"DATA_SOURCE":"REFERENCE","RECORD_ID":"2003","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Garcia","PRIMARY_NAME_FIRST":"Carlos","DATE_OF_BIRTH":"03/17/1990","PHONE_TYPE":"MOBILE","PHONE_NUMBER":"702-555-9999"}'},
}

---------------------------------------------------------------------------
-- Truthset records -- WATCHLIST
---------------------------------------------------------------------------

M.TRUTHSET_WATCHLIST_RECORDS = {
    {data_source = "WATCHLIST", id = "3001",
     json = '{"DATA_SOURCE":"WATCHLIST","RECORD_ID":"3001","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978"}'},
    {data_source = "WATCHLIST", id = "3002",
     json = '{"DATA_SOURCE":"WATCHLIST","RECORD_ID":"3002","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Jones","PRIMARY_NAME_FIRST":"Margaret","DATE_OF_BIRTH":"05/03/1975","ADDR_TYPE":"HOME","ADDR_LINE1":"500 Oak Blvd","ADDR_CITY":"Henderson","ADDR_STATE":"NV","ADDR_POSTAL_CODE":"89015"}'},
    {data_source = "WATCHLIST", id = "3003",
     json = '{"DATA_SOURCE":"WATCHLIST","RECORD_ID":"3003","RECORD_TYPE":"PERSON","PRIMARY_NAME_LAST":"Davis","PRIMARY_NAME_FIRST":"Jennifer","EMAIL_ADDRESS":"jdavis@email.com"}'},
}

---------------------------------------------------------------------------
-- Aggregate all data sources
---------------------------------------------------------------------------

M.ALL_DATA_SOURCES = {
    {name = "CUSTOMERS", records = M.TRUTHSET_CUSTOMER_RECORDS},
    {name = "REFERENCE", records = M.TRUTHSET_REFERENCE_RECORDS},
    {name = "WATCHLIST", records = M.TRUTHSET_WATCHLIST_RECORDS},
}

---------------------------------------------------------------------------
-- Database setup
---------------------------------------------------------------------------

local test_database_initialized = false

function M.ensure_test_database()
    if test_database_initialized then return end

    -- Copy template DB
    os.execute("mkdir -p /tmp/sqlite")
    os.execute("cp /opt/senzing/er/resources/templates/G2C.db /tmp/sqlite/G2C.db")

    -- Create a config manager and set initial default config
    local mgr = SzConfigManager.new()
    mgr:initialize(M.TEST_INSTANCE_NAME, M.TEST_SETTINGS, 0)

    local ok, err = pcall(function()
        local config = mgr:create_config_from_template()
        local config_str = config:export_config()
        config:destroy()
        mgr:set_default_config(config_str, "Initial test configuration")
    end)

    mgr:destroy()
    if not ok then error(err, 0) end

    test_database_initialized = true
end

---------------------------------------------------------------------------
-- Component creation helpers
---------------------------------------------------------------------------

function M.make_test_engine()
    M.ensure_test_database()
    local engine = SzEngine.new()
    engine:initialize(M.TEST_INSTANCE_NAME, M.TEST_SETTINGS)
    return engine
end

function M.make_test_product()
    M.ensure_test_database()
    local product = SzProduct.new()
    product:initialize(M.TEST_INSTANCE_NAME, M.TEST_SETTINGS)
    return product
end

function M.make_test_config_manager()
    M.ensure_test_database()
    local mgr = SzConfigManager.new()
    mgr:initialize(M.TEST_INSTANCE_NAME, M.TEST_SETTINGS)
    return mgr
end

function M.make_test_config()
    M.ensure_test_database()
    local config = SzConfig.new()
    config:initialize(M.TEST_INSTANCE_NAME, M.TEST_SETTINGS)
    return config
end

function M.make_test_diagnostic()
    M.ensure_test_database()
    local diag = SzDiagnostic.new()
    diag:initialize(M.TEST_INSTANCE_NAME, M.TEST_SETTINGS)
    return diag
end

function M.make_test_factory()
    M.ensure_test_database()
    return factory_mod.SzAbstractFactory.new(
        M.TEST_INSTANCE_NAME, M.TEST_SETTINGS, 0, 0)
end

---------------------------------------------------------------------------
-- Record management helpers
---------------------------------------------------------------------------

function M.add_records(engine, records)
    for _, rec in ipairs(records) do
        engine:add_record(rec.data_source, rec.id, rec.json)
    end
end

function M.delete_records(engine, records)
    for _, rec in ipairs(records) do
        pcall(function()
            engine:delete_record(rec.data_source, rec.id)
        end)
    end
end

function M.add_truthset_records(engine)
    for _, ds in ipairs(M.ALL_DATA_SOURCES) do
        M.add_records(engine, ds.records)
    end
end

function M.delete_truthset_records(engine)
    for _, ds in ipairs(M.ALL_DATA_SOURCES) do
        M.delete_records(engine, ds.records)
    end
end

---------------------------------------------------------------------------
-- Utility helpers
---------------------------------------------------------------------------

function M.get_entity_id_from_record_id(engine, data_source, record_id)
    local result = engine:get_entity_by_record_id(data_source, record_id)
    local id_str = result:match('"ENTITY_ID":(%d+)')
    return tonumber(id_str)
end

function M.setup_truthset_datasources(config_manager)
    local config = config_manager:create_config_from_template()
    local ok, err = pcall(function()
        for _, ds_name in ipairs(M.TRUTHSET_DATASOURCES) do
            config:register_data_source(ds_name)
        end
        local config_str = config:export_config()
        config_manager:set_default_config(config_str, "Test truthset data sources")
    end)
    config:destroy()
    if not ok then error(err, 0) end
end

return M
