---- add_records_loop.lua -- Add records from a JSONL file
----
---- Usage: luajit examples/loading/add_records_loop.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local script_dir = arg[0]:match("(.*/)")

local input_file = os.getenv("SENZING_SNIPPETS_INPUT_FILE")
if not input_file then
    input_file = script_dir .. "../../resources/data/load-500.jsonl"
end

local ok, err = pcall(function()
    sz.factory.with_factory("add-records-loop", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local success_recs = 0
        local error_recs = 0

        for line in io.lines(input_file) do
            local rec_ok, rec_err = pcall(function()
                local ds = line:match('"DATA_SOURCE"%s*:%s*"([^"]+)"')
                local rid = line:match('"RECORD_ID"%s*:%s*"([^"]+)"')
                if ds and rid then
                    engine:add_record(ds, rid, line)
                    success_recs = success_recs + 1
                end
            end)
            if not rec_ok then
                error_recs = error_recs + 1
                io.stderr:write(string.format("ERROR: %s\n", tostring(rec_err)))
            end
            if success_recs % 100 == 0 and success_recs > 0 then
                print(string.format("Processed %d records, with %d errors", success_recs, error_recs))
            end
        end
        print(string.format("\nSuccessfully loaded %d records, with %d errors", success_recs, error_recs))
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
