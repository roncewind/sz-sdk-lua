---- config_spec.lua -- SzConfig tests
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local setup = require("spec.helpers.setup")

describe("SzConfig", function()

    it("import_template and export_config", function()
        local config = setup.make_test_config()
        config:import_template()
        local result = config:export_config()
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("G2_CONFIG"))
        config:destroy()
    end)

    it("get_data_source_registry", function()
        local config = setup.make_test_config()
        config:import_template()
        local result = config:get_data_source_registry()
        assert.is_true(type(result) == "string")
        assert.truthy(result:find("DATA_SOURCES"))
        config:destroy()
    end)

    it("register_data_source", function()
        local config = setup.make_test_config()
        config:import_template()
        local result = config:register_data_source("TEST_DS")
        assert.is_true(type(result) == "string")
        assert.truthy(result:find("DSRC_ID"))
        -- Verify it shows in registry
        local registry = config:get_data_source_registry()
        assert.truthy(registry:find("TEST_DS"))
        config:destroy()
    end)

    it("unregister_data_source", function()
        local config = setup.make_test_config()
        config:import_template()
        config:register_data_source("TEMP_DS")
        -- Verify registered
        local before = config:get_data_source_registry()
        assert.truthy(before:find("TEMP_DS"))
        -- Unregister
        config:unregister_data_source("TEMP_DS")
        -- Verify gone
        local after = config:get_data_source_registry()
        assert.is_falsy(after:find("TEMP_DS"))
        config:destroy()
    end)

    it("import_config_definition round-trip", function()
        local config = setup.make_test_config()
        config:import_template()
        local exported1 = config:export_config()
        config:import_config_definition(exported1)
        local exported2 = config:export_config()
        assert.are.equal(exported1, exported2)
        config:destroy()
    end)

    it("verify_config_definition succeeds for valid config", function()
        local config = setup.make_test_config()
        config:import_template()
        local exported = config:export_config()
        assert.has_no.errors(function()
            config:verify_config_definition(exported)
        end)
        config:destroy()
    end)
end)
