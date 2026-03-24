---- engine_spec.lua -- SzEngine tests
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local bit = require("bit")
local setup = require("spec.helpers.setup")
local errors = require("sz.errors")
local flags = require("sz.flags")

describe("SzEngine", function()

    -- Shared state across ordered tests
    local engine
    local config_mgr

    ---------------------------------------------------------------------------
    -- Setup: register data sources and load truthset
    ---------------------------------------------------------------------------

    it("setup: register data sources", function()
        config_mgr = setup.make_test_config_manager()
        setup.setup_truthset_datasources(config_mgr)
        config_mgr:destroy()
    end)

    it("setup: create engine and load truthset", function()
        engine = setup.make_test_engine()
        assert.has_no.errors(function()
            setup.add_truthset_records(engine)
        end)
    end)

    ---------------------------------------------------------------------------
    -- Record operations
    ---------------------------------------------------------------------------

    it("add_record returns empty string", function()
        local result = engine:add_record("CUSTOMERS", "9999",
            '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"9999","PRIMARY_NAME_LAST":"Test","PRIMARY_NAME_FIRST":"Record"}')
        assert.are.equal("", result)
    end)

    it("add_record with SZ_WITH_INFO returns JSON", function()
        local result = engine:add_record("CUSTOMERS", "9998",
            '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"9998","PRIMARY_NAME_LAST":"Info","PRIMARY_NAME_FIRST":"Test"}',
            bit.bor(flags.SZ_ADD_RECORD_DEFAULT_FLAGS, flags.SZ_WITH_INFO))
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("DATA_SOURCE"))
        assert.truthy(result:find("RECORD_ID"))
    end)

    it("delete_record returns empty string", function()
        local result = engine:delete_record("CUSTOMERS", "9999")
        assert.are.equal("", result)
    end)

    it("delete_record with SZ_WITH_INFO returns JSON", function()
        local result = engine:delete_record("CUSTOMERS", "9998",
            bit.bor(flags.SZ_DELETE_RECORD_DEFAULT_FLAGS, flags.SZ_WITH_INFO))
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    it("add_record with bad data source signals SzUnknownDataSourceError", function()
        local ok, err = pcall(function()
            engine:add_record("BOGUS_SOURCE", "1",
                '{"DATA_SOURCE":"BOGUS_SOURCE","RECORD_ID":"1","PRIMARY_NAME_LAST":"Test"}')
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzUnknownDataSourceError))
    end)

    it("delete_record with bad data source signals error", function()
        local ok, err = pcall(function()
            engine:delete_record("BOGUS_SOURCE", "1")
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    it("delete_record with non-existent record ID is idempotent", function()
        local result = engine:delete_record("CUSTOMERS", "999999999")
        assert.are.equal("", result)
    end)

    it("add_record with bad JSON signals error", function()
        local ok, err = pcall(function()
            engine:add_record("CUSTOMERS", "BAD", "THIS IS NOT JSON")
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    ---------------------------------------------------------------------------
    -- Entity retrieval
    ---------------------------------------------------------------------------

    it("get_entity_by_entity_id", function()
        local entity_id = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local result = engine:get_entity_by_entity_id(entity_id)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("RESOLVED_ENTITY"))
        assert.truthy(result:find("ENTITY_ID"))
    end)

    it("get_entity_by_record_id", function()
        local result = engine:get_entity_by_record_id("CUSTOMERS", "1001")
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("RESOLVED_ENTITY"))
    end)

    it("get_entity_by_record_id with bad data source signals error", function()
        local ok, err = pcall(function()
            engine:get_entity_by_record_id("BOGUS_SOURCE", "1001")
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    it("get_entity_by_record_id with bad record ID signals SzNotFoundError", function()
        local ok, err = pcall(function()
            engine:get_entity_by_record_id("CUSTOMERS", "999999999")
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzNotFoundError))
    end)

    it("get_record", function()
        local result = engine:get_record("CUSTOMERS", "1001")
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("DATA_SOURCE"))
        assert.truthy(result:find("RECORD_ID"))
        assert.truthy(result:find("JSON_DATA"))
    end)

    it("get_record with bad record ID signals SzNotFoundError", function()
        local ok, err = pcall(function()
            engine:get_record("CUSTOMERS", "999999999")
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzNotFoundError))
    end)

    it("get_record_preview", function()
        local result = engine:get_record_preview(
            '{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"PREVIEW","PRIMARY_NAME_LAST":"Preview","PRIMARY_NAME_FIRST":"Test"}')
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    ---------------------------------------------------------------------------
    -- Search
    ---------------------------------------------------------------------------

    it("search_by_attributes", function()
        local result = engine:search_by_attributes(
            '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert"}')
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("RESOLVED_ENTITIES"))
    end)

    it("search_by_attributes with bad JSON signals error", function()
        local ok, err = pcall(function()
            engine:search_by_attributes("NOT JSON")
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    ---------------------------------------------------------------------------
    -- Redo queue
    ---------------------------------------------------------------------------

    it("count_redo_records", function()
        local count = engine:count_redo_records()
        assert.is_true(type(count) == "number")
        assert.is_true(count >= 0)
    end)

    it("process_redo_record when available", function()
        local count = engine:count_redo_records()
        if count > 0 then
            local redo = engine:get_redo_record()
            if #redo > 0 then
                assert.has_no.errors(function()
                    engine:process_redo_record(redo)
                end)
            end
        end
    end)

    ---------------------------------------------------------------------------
    -- Reevaluation
    ---------------------------------------------------------------------------

    it("reevaluate_entity", function()
        local entity_id = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        assert.has_no.errors(function()
            engine:reevaluate_entity(entity_id)
        end)
    end)

    it("reevaluate_entity with SZ_WITH_INFO", function()
        local entity_id = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local result = engine:reevaluate_entity(entity_id,
            bit.bor(flags.SZ_REEVALUATE_ENTITY_DEFAULT_FLAGS, flags.SZ_WITH_INFO))
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    it("reevaluate_record", function()
        assert.has_no.errors(function()
            engine:reevaluate_record("CUSTOMERS", "1001")
        end)
    end)

    it("reevaluate_record with SZ_WITH_INFO", function()
        local result = engine:reevaluate_record("CUSTOMERS", "1001",
            bit.bor(flags.SZ_REEVALUATE_RECORD_DEFAULT_FLAGS, flags.SZ_WITH_INFO))
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    ---------------------------------------------------------------------------
    -- Export
    ---------------------------------------------------------------------------

    it("export_json_entity_report", function()
        local handle = engine:export_json_entity_report()
        assert.is_not_nil(handle)
        local chunk = engine:fetch_next(handle)
        assert.is_true(type(chunk) == "string")
        engine:close_export_report(handle)
    end)

    it("export_csv_entity_report", function()
        local handle = engine:export_csv_entity_report("RESOLVED_ENTITY_ID,RELATED_ENTITY_ID,MATCH_LEVEL_CODE")
        assert.is_not_nil(handle)
        local chunk = engine:fetch_next(handle)
        assert.is_true(type(chunk) == "string")
        engine:close_export_report(handle)
    end)

    ---------------------------------------------------------------------------
    -- Path finding
    ---------------------------------------------------------------------------

    it("find_path_by_entity_id", function()
        local entity_id_1 = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local entity_id_2 = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1005")
        local result = engine:find_path_by_entity_id(entity_id_1, entity_id_2, 10)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    it("find_path_by_record_id", function()
        local result = engine:find_path_by_record_id(
            "CUSTOMERS", "1001", "CUSTOMERS", "1005", 10)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    it("find_path_by_entity_id with bad entity signals error", function()
        local ok, err = pcall(function()
            engine:find_path_by_entity_id(0, 0, 10)
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    it("find_path_by_record_id with bad data source signals error", function()
        local ok, err = pcall(function()
            engine:find_path_by_record_id("BOGUS", "1", "BOGUS", "2", 10)
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    ---------------------------------------------------------------------------
    -- Network finding
    ---------------------------------------------------------------------------

    it("find_network_by_entity_id", function()
        local entity_id_1 = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local entity_id_2 = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1005")
        local result = engine:find_network_by_entity_id(
            {entity_id_1, entity_id_2}, 10, 3, 1000)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    it("find_network_by_record_id", function()
        local result = engine:find_network_by_record_id(
            {{"CUSTOMERS", "1001"}, {"CUSTOMERS", "1005"}}, 10, 3, 1000)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    ---------------------------------------------------------------------------
    -- Interesting entities
    ---------------------------------------------------------------------------

    it("find_interesting_entities_by_entity_id", function()
        local entity_id = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local result = engine:find_interesting_entities_by_entity_id(entity_id)
        assert.is_true(type(result) == "string")
    end)

    it("find_interesting_entities_by_record_id", function()
        local result = engine:find_interesting_entities_by_record_id("CUSTOMERS", "1001")
        assert.is_true(type(result) == "string")
    end)

    ---------------------------------------------------------------------------
    -- Why / How analysis
    ---------------------------------------------------------------------------

    it("why_entities", function()
        local entity_id_1 = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local entity_id_2 = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1005")
        local result = engine:why_entities(entity_id_1, entity_id_2)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("WHY_RESULTS"))
    end)

    it("why_records", function()
        local result = engine:why_records("CUSTOMERS", "1001", "CUSTOMERS", "1002")
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("WHY_RESULTS"))
    end)

    it("why_record_in_entity", function()
        local result = engine:why_record_in_entity("CUSTOMERS", "1001")
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("WHY_RESULTS"))
    end)

    it("why_search", function()
        local entity_id = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local result = engine:why_search(
            '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert"}',
            entity_id)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    it("how_entity_by_entity_id", function()
        local entity_id = setup.get_entity_id_from_record_id(engine, "CUSTOMERS", "1001")
        local result = engine:how_entity_by_entity_id(entity_id)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("HOW_RESULTS"))
    end)

    it("why_entities with bad entity signals error", function()
        local ok, err = pcall(function()
            engine:why_entities(0, 0)
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    it("why_records with bad data source signals error", function()
        local ok, err = pcall(function()
            engine:why_records("BOGUS", "1", "BOGUS", "2")
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    it("how_entity_by_entity_id with bad entity signals error", function()
        local ok, err = pcall(function()
            engine:how_entity_by_entity_id(0)
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    ---------------------------------------------------------------------------
    -- Statistics / Config
    ---------------------------------------------------------------------------

    it("get_active_config_id", function()
        local id = engine:get_active_config_id()
        assert.is_true(type(id) == "number")
        assert.is_true(id > 0)
    end)

    it("get_stats", function()
        local result = engine:get_stats()
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    it("prime_engine", function()
        assert.has_no.errors(function()
            engine:prime_engine()
        end)
    end)

    ---------------------------------------------------------------------------
    -- Lifecycle
    ---------------------------------------------------------------------------

    it("reinitialize with current config ID", function()
        local config_id = engine:get_active_config_id()
        assert.has_no.errors(function()
            engine:reinitialize(config_id)
        end)
    end)

    it("reinitialize with bad config ID signals error", function()
        local ok, err = pcall(function()
            engine:reinitialize(999999999)
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
    end)

    ---------------------------------------------------------------------------
    -- Virtual entity
    ---------------------------------------------------------------------------

    it("get_virtual_entity_by_record_id", function()
        local result = engine:get_virtual_entity_by_record_id(
            {{"CUSTOMERS", "1001"}, {"CUSTOMERS", "1002"}})
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
    end)

    ---------------------------------------------------------------------------
    -- Cleanup: delete truthset records
    ---------------------------------------------------------------------------

    it("cleanup: delete truthset records", function()
        assert.has_no.errors(function()
            setup.delete_truthset_records(engine)
        end)
        engine:destroy()
    end)
end)
