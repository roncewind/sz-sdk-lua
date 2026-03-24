---- delete_loop.lua -- Delete records from a JSONL file
----
---- Usage: luajit snippets/deleting/delete_loop.lua
----
---- Note: Python/Lisp use concurrent futures for the delete_futures variant.
---- LuaJIT is single-threaded, so this provides a sequential loop.

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local script_dir = arg[0]:match("(.*/)")

local input_file = os.getenv("SENZING_SNIPPETS_RESOURCES")
if input_file then
    input_file = input_file .. "/data/del-500.jsonl"
else
    input_file = script_dir .. "../../resources/data/del-500.jsonl"
end

local function mock_logger(level, err, record)
    io.stderr:write(string.format("\n%s: %s\n", level, tostring(err)))
    if record then
        io.stderr:write(record .. "\n")
    end
end

local function del_records_from_file(engine, path)
    local success_recs = 0
    local error_recs = 0

    local f, open_err = io.open(path, "r")
    if not f then
        error("Cannot open input file: " .. path .. " (" .. tostring(open_err) .. ")")
    end

    for line in f:lines() do
        local ds = line:match('"DATA_SOURCE"%s*:%s*"([^"]+)"')
        local rid = line:match('"RECORD_ID"%s*:%s*"([^"]+)"')

        if ds and rid then
            local del_ok, del_err = pcall(function()
                engine:delete_record(ds, rid)
            end)

            if del_ok then
                success_recs = success_recs + 1
                if success_recs % 100 == 0 then
                    print(string.format("Processed %d deletes, with %d errors",
                        success_recs, error_recs))
                end
            else
                if del_err.is_a and del_err:is_a(sz.errors.SzBadInputError) then
                    mock_logger("ERROR", del_err, line)
                    error_recs = error_recs + 1
                elseif del_err.is_a and del_err:is_a(sz.errors.SzRetryableError) then
                    mock_logger("WARN", del_err, line)
                    error_recs = error_recs + 1
                else
                    error(del_err, 0)
                end
            end
        end
    end

    f:close()
    print(string.format("\nSuccessfully deleted %d records, with %d errors",
        success_recs, error_recs))
end

local ok, err = pcall(function()
    sz.factory.with_factory("delete-loop", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        del_records_from_file(engine, input_file)
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end
