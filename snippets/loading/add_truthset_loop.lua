---- add_truthset_loop.lua -- Load all truthset files
----
---- Usage: luajit snippets/loading/add_truthset_loop.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local script_dir = arg[0]:match("(.*/)")

local resources_dir = os.getenv("SENZING_SNIPPETS_RESOURCES")
if not resources_dir then
    resources_dir = script_dir .. "../../resources"
end

local input_files = {
    resources_dir .. "/data/truthset/customers.jsonl",
    resources_dir .. "/data/truthset/reference.jsonl",
    resources_dir .. "/data/truthset/watchlist.jsonl",
}

local function mock_logger(level, err, record)
    io.stderr:write(string.format("\n%s: %s\n", level, tostring(err)))
    if record then
        io.stderr:write(record .. "\n")
    end
end

local function add_records_from_file(engine, path)
    local success_recs = 0
    local error_recs = 0

    local f, open_err = io.open(path, "r")
    if not f then
        error("Cannot open input file: " .. path .. " (" .. tostring(open_err) .. ")")
    end

    print(string.format("\nAdding records from %s", path))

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
end

local ok, err = pcall(function()
    sz.factory.with_factory("add-truthset-loop", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        for _, path in ipairs(input_files) do
            add_records_from_file(engine, path)
        end
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end
