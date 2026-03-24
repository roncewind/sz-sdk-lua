---- add_with_redo.lua -- Add records then process all redo records
----
---- Usage: luajit snippets/redo/add_with_redo.lua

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
    print(string.format("Loaded %d records, with %d errors", success_recs, error_recs))
end

local function process_redo(engine)
    local success_recs = 0
    local error_recs = 0

    while true do
        local redo_ok, redo = pcall(function()
            return engine:get_redo_record()
        end)

        if not redo_ok or not redo or #redo == 0 then
            break
        end

        local proc_ok, proc_err = pcall(function()
            engine:process_redo_record(redo)
        end)

        if proc_ok then
            success_recs = success_recs + 1
        else
            if proc_err.is_a and proc_err:is_a(sz.errors.SzBadInputError) then
                mock_logger("ERROR", proc_err)
                error_recs = error_recs + 1
            elseif proc_err.is_a and proc_err:is_a(sz.errors.SzRetryableError) then
                mock_logger("WARN", proc_err)
                error_recs = error_recs + 1
            else
                error(proc_err, 0)
            end
        end
    end

    print(string.format("\nProcessed %d redo records, with %d errors",
        success_recs, error_recs))
end

local ok, err = pcall(function()
    sz.factory.with_factory("add-with-redo", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()

        -- Load truthset files
        for _, path in ipairs(input_files) do
            add_records_from_file(engine, path)
        end

        -- Process redo records
        local count = engine:count_redo_records()
        print(string.format("\nRedo records available: %d", count))
        if count > 0 then
            process_redo(engine)
        end
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end
