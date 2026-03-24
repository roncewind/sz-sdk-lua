---- diagnostic_spec.lua -- SzDiagnostic tests
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local setup = require("spec.helpers.setup")
local errors = require("sz.errors")

describe("SzDiagnostic", function()

    it("check_repository_performance", function()
        local diag = setup.make_test_diagnostic()
        local result = diag:check_repository_performance(1)
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("numRecordsInserted"))
        diag:destroy()
    end)

    it("get_repository_info", function()
        local diag = setup.make_test_diagnostic()
        local result = diag:get_repository_info()
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("dataStores"))
        diag:destroy()
    end)

    it("get_feature with loaded data", function()
        local diag = setup.make_test_diagnostic()
        -- Feature may or may not exist depending on data state
        local ok, result = pcall(function()
            return diag:get_feature(1)
        end)
        if ok then
            assert.is_true(type(result) == "string")
        else
            -- Acceptable to fail for non-existent feature
            assert.is_true(result:is_a(errors.SzError))
        end
        diag:destroy()
    end)

    it("get_feature with unknown ID signals error", function()
        local diag = setup.make_test_diagnostic()
        local ok, err = pcall(function()
            diag:get_feature(999999999)
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
        diag:destroy()
    end)

    it("reinitialize with current config ID", function()
        local diag = setup.make_test_diagnostic()
        local engine = setup.make_test_engine()
        local config_id = engine:get_active_config_id()
        assert.has_no.errors(function()
            diag:reinitialize(config_id)
        end)
        engine:destroy()
        diag:destroy()
    end)

    it("reinitialize with bad config ID signals error", function()
        local diag = setup.make_test_diagnostic()
        local ok, err = pcall(function()
            diag:reinitialize(999999999)
        end)
        assert.is_false(ok)
        assert.is_true(err:is_a(errors.SzError))
        diag:destroy()
    end)
end)
