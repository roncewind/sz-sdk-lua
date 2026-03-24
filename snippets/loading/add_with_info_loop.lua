---- add_with_info_loop.lua -- Add records with entity resolution info
----
---- Usage: luajit snippets/loading/add_with_info_loop.lua
----
---- Note: Python/Lisp use concurrent futures for this snippet. LuaJIT is
---- single-threaded, so this uses a sequential loop instead.

local bit = require("bit")
local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local script_dir = arg[0]:match("(.*/)")

local input_file = os.getenv("SENZING_SNIPPETS_RESOURCES")
if input_file then
    input_file = input_file .. "/data/load-500.jsonl"
else
    input_file = script_dir .. "../../resources/data/load-500.jsonl"
end

local output_file = os.getenv("SENZING_SNIPPETS_OUTPUT")
if not output_file then
    output_file = script_dir .. "../../resources/output/add_with_info_loop.jsonl"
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
    sz.factory.with_factory("add-with-info-loop", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local with_info_flags = bit.bor(sz.flags.SZ_ADD_RECORD_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO)
        local success_recs = 0
        local error_recs = 0

        -- Ensure output directory exists
        local out_dir = output_file:match("(.*/)")
        if out_dir then os.execute("mkdir -p " .. out_dir) end

        local out_f, out_err = io.open(output_file, "w")
        if not out_f then
            error("Cannot open output file: " .. output_file .. " (" .. tostring(out_err) .. ")")
        end

        local in_f, in_err = io.open(input_file, "r")
        if not in_f then
            out_f:close()
            error("Cannot open input file: " .. input_file .. " (" .. tostring(in_err) .. ")")
        end

        for line in in_f:lines() do
            local ds = line:match('"DATA_SOURCE"%s*:%s*"([^"]+)"')
            local rid = line:match('"RECORD_ID"%s*:%s*"([^"]+)"')

            if ds and rid then
                local add_ok, result = pcall(function()
                    return engine:add_record(ds, rid, line, with_info_flags)
                end)

                if add_ok then
                    out_f:write(result .. "\n")
                    success_recs = success_recs + 1
                    if success_recs % 100 == 0 then
                        print(string.format("Processed %d adds, with %d errors",
                            success_recs, error_recs))
                    end
                    if success_recs % 200 == 0 then
                        engine_stats(engine)
                    end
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
        end

        in_f:close()
        out_f:close()
        print(string.format("\nSuccessfully loaded %d records, with %d errors",
            success_recs, error_recs))
        print(string.format("\nWith info responses written to %s", output_file))
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end
