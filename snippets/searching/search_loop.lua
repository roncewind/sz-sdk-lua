---- search_loop.lua -- Search for entities from a JSONL file
----
---- Usage: luajit snippets/searching/search_loop.lua
----
---- Note: Python/Lisp use concurrent futures for this snippet. LuaJIT is
---- single-threaded, so this uses a sequential loop instead.

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local script_dir = arg[0]:match("(.*/)")

local input_file = os.getenv("SENZING_SNIPPETS_RESOURCES")
if input_file then
    input_file = input_file .. "/data/search-50.jsonl"
else
    input_file = script_dir .. "../../resources/data/search-50.jsonl"
end

local function mock_logger(level, err, record)
    io.stderr:write(string.format("\n%s: %s\n", level, tostring(err)))
    if record then
        io.stderr:write(record .. "\n")
    end
end

local ok, err = pcall(function()
    sz.factory.with_factory("search-loop", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local success_recs = 0
        local error_recs = 0

        local f, open_err = io.open(input_file, "r")
        if not f then
            error("Cannot open input file: " .. input_file .. " (" .. tostring(open_err) .. ")")
        end

        for line in f:lines() do
            local search_ok, result = pcall(function()
                return engine:search_by_attributes(line)
            end)

            if search_ok then
                success_recs = success_recs + 1
                if success_recs % 100 == 0 then
                    print(string.format("Processed %d searches, with %d errors",
                        success_recs, error_recs))
                end
                print(string.format("\n------ Searched: %s", line))
                print(result)
            else
                if result.is_a and result:is_a(sz.errors.SzBadInputError) then
                    mock_logger("ERROR", result, line)
                    error_recs = error_recs + 1
                elseif result.is_a and result:is_a(sz.errors.SzRetryableError) then
                    mock_logger("WARN", result, line)
                    error_recs = error_recs + 1
                else
                    error(result, 0)
                end
            end
        end

        f:close()
        print(string.format("\nSuccessfully searched %d records, with %d errors",
            success_recs, error_recs))
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end
