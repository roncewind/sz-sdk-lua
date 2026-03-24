---- errors_spec.lua -- Error hierarchy tests
----
---- Copyright (C) 2024-2026 Senzing, Inc. All Rights Reserved.
---- Licensed under the Apache License, Version 2.0

local errors = require("sz.errors")

describe("errors", function()

    describe("base error", function()
        it("creates error with code and message", function()
            local err = errors.SzError.new(42, "test message")
            assert.are.equal(42, err.error_code)
            assert.are.equal("test message", err.error_message)
        end)

        it("defaults to code 0 and empty message", function()
            local err = errors.SzError.new()
            assert.are.equal(0, err.error_code)
            assert.are.equal("", err.error_message)
        end)

        it("has proper __tostring", function()
            local err = errors.SzError.new(42, "test")
            assert.are.equal("SzError 42: test", tostring(err))
        end)

        it("is_a itself", function()
            local err = errors.SzError.new(0, "")
            assert.is_true(err:is_a(errors.SzError))
        end)
    end)

    describe("hierarchy -- bad input", function()
        it("SzBadInputError is_a SzError", function()
            local err = errors.SzBadInputError.new(2, "bad input")
            assert.is_true(err:is_a(errors.SzError))
            assert.is_true(err:is_a(errors.SzBadInputError))
        end)

        it("SzNotFoundError is_a SzBadInputError", function()
            local err = errors.SzNotFoundError.new(33, "not found")
            assert.is_true(err:is_a(errors.SzBadInputError))
            assert.is_true(err:is_a(errors.SzError))
        end)

        it("SzUnknownDataSourceError is_a SzBadInputError", function()
            local err = errors.SzUnknownDataSourceError.new(2207, "unknown ds")
            assert.is_true(err:is_a(errors.SzBadInputError))
            assert.is_true(err:is_a(errors.SzError))
        end)
    end)

    describe("hierarchy -- general", function()
        it("SzGeneralError subtypes", function()
            local err = errors.SzConfigurationError.new(14, "config")
            assert.is_true(err:is_a(errors.SzGeneralError))
            assert.is_true(err:is_a(errors.SzError))
        end)

        it("SzReplaceConflictError is_a SzGeneralError", function()
            local err = errors.SzReplaceConflictError.new(7245, "conflict")
            assert.is_true(err:is_a(errors.SzGeneralError))
        end)

        it("SzSdkError is_a SzGeneralError", function()
            local err = errors.SzSdkError.new(0, "sdk error")
            assert.is_true(err:is_a(errors.SzGeneralError))
        end)
    end)

    describe("hierarchy -- retryable", function()
        it("SzRetryableError subtypes", function()
            local err = errors.SzDatabaseConnectionLostError.new(1006, "lost")
            assert.is_true(err:is_a(errors.SzRetryableError))
            assert.is_true(err:is_a(errors.SzError))
        end)

        it("SzDatabaseTransientError is_a SzRetryableError", function()
            local err = errors.SzDatabaseTransientError.new(1008, "transient")
            assert.is_true(err:is_a(errors.SzRetryableError))
        end)

        it("SzRetryTimeoutExceededError is_a SzRetryableError", function()
            local err = errors.SzRetryTimeoutExceededError.new(10, "timeout")
            assert.is_true(err:is_a(errors.SzRetryableError))
        end)
    end)

    describe("hierarchy -- unrecoverable", function()
        it("SzUnrecoverableError subtypes", function()
            local err = errors.SzDatabaseError.new(1000, "db error")
            assert.is_true(err:is_a(errors.SzUnrecoverableError))
            assert.is_true(err:is_a(errors.SzError))
        end)

        it("SzLicenseError is_a SzUnrecoverableError", function()
            local err = errors.SzLicenseError.new(999, "license")
            assert.is_true(err:is_a(errors.SzUnrecoverableError))
        end)

        it("SzNotInitializedError is_a SzUnrecoverableError", function()
            local err = errors.SzNotInitializedError.new(48, "not init")
            assert.is_true(err:is_a(errors.SzUnrecoverableError))
        end)

        it("SzUnhandledError is_a SzUnrecoverableError", function()
            local err = errors.SzUnhandledError.new(87, "unhandled")
            assert.is_true(err:is_a(errors.SzUnrecoverableError))
        end)
    end)

    describe("exception map", function()
        it("has entries", function()
            local count = 0
            for _ in pairs(errors.ENGINE_EXCEPTION_MAP) do count = count + 1 end
            assert.is_true(count > 100)
        end)

        it("maps known codes", function()
            assert.are.equal(errors.SzBadInputError, errors.lookup_exception_class(2))
            assert.are.equal(errors.SzNotFoundError, errors.lookup_exception_class(33))
            assert.are.equal(errors.SzLicenseError, errors.lookup_exception_class(999))
            assert.are.equal(errors.SzDatabaseError, errors.lookup_exception_class(1000))
            assert.are.equal(errors.SzUnknownDataSourceError, errors.lookup_exception_class(2207))
            assert.are.equal(errors.SzReplaceConflictError, errors.lookup_exception_class(7245))
        end)

        it("falls back to SzError for unknown codes", function()
            assert.are.equal(errors.SzError, errors.lookup_exception_class(99999))
        end)
    end)

    describe("report format", function()
        it("includes class name, code, and message", function()
            local err = errors.SzNotFoundError.new(33, "entity not found")
            local s = tostring(err)
            assert.truthy(s:find("SzNotFoundError"))
            assert.truthy(s:find("33"))
            assert.truthy(s:find("entity not found"))
        end)
    end)
end)
