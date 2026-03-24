---- search_records.lua -- Search for entities by attributes
----
---- Usage: luajit snippets/searching/search_records.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local search_records = {
    '{"NAME_FULL":"Susan Moony","DATE_OF_BIRTH":"15/6/1998","SSN_NUMBER":"521212123"}',
    '{"NAME_FIRST":"Robert","NAME_LAST":"Smith","ADDR_FULL":"123 Main Street Las Vegas NV 89132"}',
    '{"NAME_FIRST":"Makio","NAME_LAST":"Yamanaka","ADDR_FULL":"787 Rotary Drive Rotorville FL 78720"}',
}

local ok, err = pcall(function()
    sz.factory.with_factory("search-records", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        for _, record_str in ipairs(search_records) do
            local search_ok, search_result = pcall(function()
                return engine:search_by_attributes(record_str)
            end)
            if search_ok then
                print(string.format("\n------ Searched: %s", record_str))
                print(search_result)
            else
                if search_result:is_a(sz.errors.SzBadInputError) then
                    io.stderr:write(string.format("ERROR: %s\n", tostring(search_result)))
                elseif search_result:is_a(sz.errors.SzRetryableError) then
                    io.stderr:write(string.format("WARN: %s\n", tostring(search_result)))
                else
                    error(search_result, 0)
                end
            end
        end
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
