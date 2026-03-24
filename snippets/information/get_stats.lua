---- get_stats.lua -- Load records and periodically display engine stats
----
---- Usage: luajit snippets/information/get_stats.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local script_dir = arg[0]:match("(.*/)")

local input_file = os.getenv("SENZING_SNIPPETS_RESOURCES")
if input_file then
    input_file = input_file .. "/data/load-500.jsonl"
else
    input_file = script_dir .. "../../resources/data/load-500.jsonl"
end

local function mock_logger(level, err, record)
    io.stderr:write(string.format("\n%s: %s\n", level, tostring(err)))
    if record then
        io.stderr:write(record .. "\n")
    end
end

local function engine_stats(engine)
    local stat_ok, stat_err = pcall(function()
        print(string.format("\n%s\n", engine:get_stats()))
    end)
    if not stat_ok then
        if stat_err.is_a and stat_err:is_a(sz.errors.SzRetryableError) then
            mock_logger("WARN", stat_err)
        else
            mock_logger("CRITICAL", stat_err)
            error(stat_err, 0)
        end
    end
end

local ok, err = pcall(function()
    sz.factory.with_factory("get-stats", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local success_recs = 0
        local error_recs = 0

        local f, open_err = io.open(input_file, "r")
        if not f then
            error("Cannot open input file: " .. input_file .. " (" .. tostring(open_err) .. ")")
        end

        for line in f:lines() do
            local ds = line:match('"DATA_SOURCE"%s*:%s*"([^"]+)"')
            local rid = line:match('"RECORD_ID"%s*:%s*"([^"]+)"')

            if ds and rid then
                local add_ok, add_err = pcall(function()
                    engine:add_record(ds, rid, line)
                end)

                if add_ok then
                    success_recs = success_recs + 1
                    if success_recs % 100 == 0 then
                        print(string.format("Processed %d adds, with %d errors",
                            success_recs, error_recs))
                    end
                    if success_recs % 200 == 0 then
                        engine_stats(engine)
                    end
                else
                    if add_err.is_a and add_err:is_a(sz.errors.SzBadInputError) then
                        mock_logger("ERROR", add_err, line)
                        error_recs = error_recs + 1
                    elseif add_err.is_a and add_err:is_a(sz.errors.SzRetryableError) then
                        mock_logger("WARN", add_err, line)
                        error_recs = error_recs + 1
                    else
                        error(add_err, 0)
                    end
                end
            end
        end

        f:close()
        print(string.format("\nSuccessfully loaded %d records, with %d errors",
            success_recs, error_recs))
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end
