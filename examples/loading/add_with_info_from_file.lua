---- add_with_info_from_file.lua -- Load records from a JSONL file with info
----
---- Usage: luajit examples/loading/add_with_info_from_file.lua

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

local ok, err = pcall(function()
    sz.factory.with_factory("add-with-info-file", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()

        local f, open_err = io.open(input_file, "r")
        if not f then
            error("Cannot open input file: " .. input_file .. " (" .. tostring(open_err) .. ")")
        end

        local success_count = 0
        local error_count = 0

        for line in f:lines() do
            local data_source = line:match('"DATA_SOURCE"%s*:%s*"([^"]+)"')
            local record_id = line:match('"RECORD_ID"%s*:%s*"([^"]+)"')

            if data_source and record_id then
                local add_ok, info = pcall(function()
                    return engine:add_record(data_source, record_id, line,
                        sz.flags.SZ_WITH_INFO)
                end)

                if add_ok then
                    success_count = success_count + 1
                    if success_count % 100 == 0 then
                        print(string.format("Processed %d adds, with %d errors",
                            success_count, error_count))
                    end
                    -- Process info response (e.g., entity affected)
                    if info and info ~= "" then
                        local entity_id = info:match('"ENTITY_ID":(%d+)')
                        if entity_id and success_count <= 5 then
                            print(string.format("  Record %s:%s -> entity %s",
                                data_source, record_id, entity_id))
                        end
                    end
                else
                    mock_logger("ERROR", info, line)
                    error_count = error_count + 1
                end
            end
        end

        f:close()
        print(string.format("\nSuccessfully loaded %d records, with %d errors",
            success_count, error_count))
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end
