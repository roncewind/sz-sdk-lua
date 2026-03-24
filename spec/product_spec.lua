---- product_spec.lua -- SzProduct tests
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local setup = require("spec.helpers.setup")

describe("SzProduct", function()

    it("creates and initializes", function()
        local product = setup.make_test_product()
        assert.is_not_nil(product)
        product:destroy()
    end)

    it("destroys without error", function()
        local product = setup.make_test_product()
        assert.has_no.errors(function()
            product:destroy()
        end)
    end)

    it("get_license returns JSON with expected keys", function()
        local product = setup.make_test_product()
        local result = product:get_license()
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("customer"))
        assert.truthy(result:find("contract"))
        assert.truthy(result:find("licenseType"))
        assert.truthy(result:find("expireDate"))
        product:destroy()
    end)

    it("get_version returns JSON with expected keys", function()
        local product = setup.make_test_product()
        local result = product:get_version()
        assert.is_true(type(result) == "string")
        assert.is_true(#result > 0)
        assert.truthy(result:find("PRODUCT_NAME"))
        assert.truthy(result:find("VERSION"))
        assert.truthy(result:find("BUILD_VERSION"))
        assert.truthy(result:find("BUILD_DATE"))
        product:destroy()
    end)
end)
