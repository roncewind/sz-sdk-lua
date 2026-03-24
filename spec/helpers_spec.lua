---- helpers_spec.lua -- Helper function tests
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local helpers = require("sz.helpers")
local errors = require("sz.errors")

describe("helpers", function()

    describe("build_entities_json", function()
        it("single entity", function()
            assert.are.equal('{"ENTITIES":[{"ENTITY_ID":1}]}',
                             helpers.build_entities_json({1}))
        end)

        it("multiple entities", function()
            assert.are.equal('{"ENTITIES":[{"ENTITY_ID":1},{"ENTITY_ID":2}]}',
                             helpers.build_entities_json({1, 2}))
        end)

        it("nil returns empty object", function()
            assert.are.equal("{}", helpers.build_entities_json(nil))
        end)

        it("empty list returns empty object", function()
            assert.are.equal("{}", helpers.build_entities_json({}))
        end)
    end)

    describe("build_records_json", function()
        it("single record", function()
            assert.are.equal(
                '{"RECORDS":[{"DATA_SOURCE":"CUSTOMERS","RECORD_ID":"1001"}]}',
                helpers.build_records_json({{"CUSTOMERS", "1001"}}))
        end)

        it("multiple records", function()
            local result = helpers.build_records_json({
                {"CUSTOMERS", "1001"},
                {"REFERENCE", "2001"},
            })
            assert.truthy(result:find('"DATA_SOURCE":"CUSTOMERS"'))
            assert.truthy(result:find('"DATA_SOURCE":"REFERENCE"'))
        end)

        it("nil returns empty object", function()
            assert.are.equal("{}", helpers.build_records_json(nil))
        end)
    end)

    describe("build_data_sources_json", function()
        it("single data source", function()
            assert.are.equal('{"DATA_SOURCES":["CUSTOMERS"]}',
                             helpers.build_data_sources_json({"CUSTOMERS"}))
        end)

        it("multiple data sources", function()
            assert.are.equal('{"DATA_SOURCES":["CUSTOMERS","REFERENCE"]}',
                             helpers.build_data_sources_json({"CUSTOMERS", "REFERENCE"}))
        end)

        it("nil returns empty object", function()
            assert.are.equal("{}", helpers.build_data_sources_json(nil))
        end)
    end)

    describe("build_dsrc_code_json", function()
        it("builds correctly", function()
            assert.are.equal('{"DSRC_CODE":"CUSTOMERS"}',
                             helpers.build_dsrc_code_json("CUSTOMERS"))
        end)
    end)

    describe("check_not_destroyed", function()
        it("does nothing when not destroyed", function()
            assert.has_no.errors(function()
                helpers.check_not_destroyed(false, "Engine")
            end)
        end)

        it("raises SzNotInitializedError when destroyed", function()
            local ok, err = pcall(function()
                helpers.check_not_destroyed(true, "Engine")
            end)
            assert.is_false(ok)
            assert.is_true(err:is_a(errors.SzNotInitializedError))
            assert.truthy(tostring(err):find("Engine has been destroyed"))
        end)
    end)

    describe("check_result", function()
        it("does nothing for return code 0", function()
            -- Mock exception functions that should never be called
            local get_exc = function() end
            local clear_exc = function() end
            local get_code = function() return 0 end
            assert.has_no.errors(function()
                helpers.check_result(0, get_exc, clear_exc, get_code)
            end)
        end)

        it("raises SzError for non-zero return code", function()
            local ffi = require("ffi")
            local buf_written = false
            local get_exc = function(buf, size)
                ffi.copy(buf, "test error")
                buf_written = true
            end
            local clear_exc = function() end
            local get_code = function() return 42 end

            local ok, err = pcall(function()
                helpers.check_result(-1, get_exc, clear_exc, get_code)
            end)
            assert.is_false(ok)
            assert.is_true(err:is_a(errors.SzError))
            assert.are.equal(42, err.error_code)
        end)
    end)
end)
