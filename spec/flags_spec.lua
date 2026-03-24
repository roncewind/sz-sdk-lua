---- flags_spec.lua -- Flag constant tests
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local bit = require("bit")
local flags = require("sz.flags")
local constants = require("sz.constants")

describe("flags", function()

    it("SZ_NO_FLAGS is zero", function()
        assert.are.equal(0LL, flags.SZ_NO_FLAGS)
    end)

    it("individual bit positions are correct", function()
        assert.are.equal(bit.lshift(1LL, 0), flags.SZ_EXPORT_INCLUDE_MULTI_RECORD_ENTITIES)
        assert.are.equal(bit.lshift(1LL, 5), flags.SZ_EXPORT_INCLUDE_SINGLE_RECORD_ENTITIES)
        assert.are.equal(bit.lshift(1LL, 6), flags.SZ_ENTITY_INCLUDE_POSSIBLY_SAME_RELATIONS)
        assert.are.equal(bit.lshift(1LL, 12), flags.SZ_ENTITY_INCLUDE_ENTITY_NAME)
        assert.are.equal(bit.lshift(1LL, 16), flags.SZ_ENTITY_INCLUDE_RECORD_JSON_DATA)
        assert.are.equal(bit.lshift(1LL, 26), flags.SZ_INCLUDE_FEATURE_SCORES)
        assert.are.equal(bit.lshift(1LL, 30), flags.SZ_FIND_PATH_INCLUDE_MATCHING_INFO)
        assert.are.equal(bit.lshift(1LL, 33), flags.SZ_FIND_NETWORK_INCLUDE_MATCHING_INFO)
        assert.are.equal(bit.lshift(1LL, 34), flags.SZ_INCLUDE_MATCH_KEY_DETAILS)
        assert.are.equal(bit.lshift(1LL, 62), flags.SZ_WITH_INFO)
    end)

    it("composite: EXPORT_INCLUDE_ALL_ENTITIES", function()
        assert.are.equal(
            bit.bor(flags.SZ_EXPORT_INCLUDE_MULTI_RECORD_ENTITIES,
                    flags.SZ_EXPORT_INCLUDE_SINGLE_RECORD_ENTITIES),
            flags.SZ_EXPORT_INCLUDE_ALL_ENTITIES)
    end)

    it("composite: ENTITY_INCLUDE_ALL_RELATIONS", function()
        assert.are.equal(
            bit.bor(flags.SZ_ENTITY_INCLUDE_POSSIBLY_SAME_RELATIONS,
                    flags.SZ_ENTITY_INCLUDE_POSSIBLY_RELATED_RELATIONS,
                    flags.SZ_ENTITY_INCLUDE_NAME_ONLY_RELATIONS,
                    flags.SZ_ENTITY_INCLUDE_DISCLOSED_RELATIONS),
            flags.SZ_ENTITY_INCLUDE_ALL_RELATIONS)
    end)

    it("ENTITY_CORE_FLAGS contains expected flags", function()
        local core = flags.SZ_ENTITY_CORE_FLAGS
        assert.are_not.equal(0LL, bit.band(core, flags.SZ_ENTITY_INCLUDE_REPRESENTATIVE_FEATURES))
        assert.are_not.equal(0LL, bit.band(core, flags.SZ_ENTITY_INCLUDE_ENTITY_NAME))
        assert.are_not.equal(0LL, bit.band(core, flags.SZ_ENTITY_INCLUDE_RECORD_SUMMARY))
        assert.are_not.equal(0LL, bit.band(core, flags.SZ_ENTITY_INCLUDE_RECORD_DATA))
        assert.are_not.equal(0LL, bit.band(core, flags.SZ_ENTITY_INCLUDE_RECORD_MATCHING_INFO))
    end)

    it("ENTITY_DEFAULT_FLAGS includes core flags", function()
        local default = flags.SZ_ENTITY_DEFAULT_FLAGS
        local core = flags.SZ_ENTITY_CORE_FLAGS
        assert.are.equal(core, bit.band(default, core))
    end)

    it("search include aliases equal export includes", function()
        assert.are.equal(flags.SZ_EXPORT_INCLUDE_MULTI_RECORD_ENTITIES,
                         flags.SZ_SEARCH_INCLUDE_RESOLVED)
        assert.are.equal(flags.SZ_EXPORT_INCLUDE_POSSIBLY_SAME,
                         flags.SZ_SEARCH_INCLUDE_POSSIBLY_SAME)
        assert.are.equal(flags.SZ_EXPORT_INCLUDE_POSSIBLY_RELATED,
                         flags.SZ_SEARCH_INCLUDE_POSSIBLY_RELATED)
        assert.are.equal(flags.SZ_EXPORT_INCLUDE_NAME_ONLY,
                         flags.SZ_SEARCH_INCLUDE_NAME_ONLY)
    end)

    it("SZ_WITH_INFO can be OR'd with other flags", function()
        local combined = bit.bor(flags.SZ_ADD_RECORD_DEFAULT_FLAGS, flags.SZ_WITH_INFO)
        assert.are_not.equal(0LL, bit.band(combined, flags.SZ_WITH_INFO))
    end)

    it("why/how defaults include feature scores", function()
        assert.are_not.equal(0LL, bit.band(flags.SZ_WHY_ENTITIES_DEFAULT_FLAGS,
                                           flags.SZ_INCLUDE_FEATURE_SCORES))
        assert.are_not.equal(0LL, bit.band(flags.SZ_WHY_RECORDS_DEFAULT_FLAGS,
                                           flags.SZ_INCLUDE_FEATURE_SCORES))
        assert.are_not.equal(0LL, bit.band(flags.SZ_HOW_ENTITY_DEFAULT_FLAGS,
                                           flags.SZ_INCLUDE_FEATURE_SCORES))
    end)

    it("zero-value default flags", function()
        assert.are.equal(0LL, flags.SZ_ADD_RECORD_DEFAULT_FLAGS)
        assert.are.equal(0LL, flags.SZ_DELETE_RECORD_DEFAULT_FLAGS)
        assert.are.equal(0LL, flags.SZ_REDO_DEFAULT_FLAGS)
        assert.are.equal(0LL, flags.SZ_REEVALUATE_RECORD_DEFAULT_FLAGS)
        assert.are.equal(0LL, flags.SZ_FIND_INTERESTING_ENTITIES_DEFAULT_FLAGS)
    end)
end)

describe("constants", function()
    it("integer constants", function()
        assert.are.equal(0, constants.SZ_WITHOUT_INFO)
        assert.are.equal(0, constants.SZ_INITIALIZE_WITH_DEFAULT_CONFIGURATION)
        assert.are.equal(0, constants.SZ_NO_LOGGING)
        assert.are.equal(1, constants.SZ_VERBOSE_LOGGING)
    end)

    it("string constants", function()
        assert.are.equal("", constants.SZ_NO_ATTRIBUTES)
        assert.are.equal("", constants.SZ_NO_AVOIDANCES)
        assert.are.equal("", constants.SZ_NO_INFO)
        assert.are.equal("", constants.SZ_NO_REQUIRED_DATASOURCES)
        assert.are.equal("", constants.SZ_NO_SEARCH_PROFILE)
    end)
end)
