---- add_queue.lua -- Add records from a file via a queue-like pattern
----
---- Usage: luajit snippets/loading/add_queue.lua
----
---- Note: Python uses multiprocessing.Queue + ThreadPoolExecutor. LuaJIT is
---- single-threaded, so this simulates the producer/consumer pattern by
---- reading a batch of records into a table (queue), then processing them.

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local script_dir = arg[0]:match("(.*/)")

local input_file = os.getenv("SENZING_SNIPPETS_RESOURCES")
if input_file then
    input_file = input_file .. "/data/load-500.jsonl"
else
    input_file = script_dir .. "../../resources/data/load-500.jsonl"
end

local BATCH_SIZE = 200

local function mock_logger(level, err, record)
    io.stderr:write(string.format("\n%s: %s\n", level, tostring(err)))
    if record then
        io.stderr:write(record .. "\n")
    end
end

local function add_record(engine, line)
    local ds = line:match('"DATA_SOURCE"%s*:%s*"([^"]+)"')
    local rid = line:match('"RECORD_ID"%s*:%s*"([^"]+)"')
    if ds and rid then
        engine:add_record(ds, rid, line)
        return true
    end
    return false
end

local ok, err = pcall(function()
    sz.factory.with_factory("add-queue", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local success_recs = 0
        local error_recs = 0

        local f, open_err = io.open(input_file, "r")
        if not f then
            error("Cannot open input file: " .. input_file .. " (" .. tostring(open_err) .. ")")
        end

        -- Read and process in batches (simulating producer/consumer)
        while true do
            -- Producer: read a batch into a queue table
            local queue = {}
            for _ = 1, BATCH_SIZE do
                local line = f:read("*l")
                if not line then break end
                queue[#queue + 1] = line
            end
            if #queue == 0 then break end

            -- Consumer: process the batch
            for _, line in ipairs(queue) do
                local add_ok, add_err = pcall(add_record, engine, line)
                if add_ok then
                    success_recs = success_recs + 1
                    if success_recs % 100 == 0 then
                        print(string.format("Processed %d adds, with %d errors",
                            success_recs, error_recs))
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
