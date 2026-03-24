---- redo_with_info_continuous.lua -- Continuous redo processing with entity info
----
---- Usage: luajit snippets/redo/redo_with_info_continuous.lua

local bit = require("bit")
local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")
local ffi = require("ffi")

ffi.cdef[[
typedef void (*sighandler_t)(int);
sighandler_t signal(int signum, sighandler_t handler);
unsigned int sleep(unsigned int seconds);
]]

local SIGINT = 2
local caught_signal = false

local handler = ffi.cast("sighandler_t", function(signo)
    io.write("\nCaught ctrl-c, exiting\n")
    io.flush()
    caught_signal = true
end)

ffi.C.signal(SIGINT, handler)

local script_dir = arg[0]:match("(.*/)")

local output_file = os.getenv("SENZING_SNIPPETS_OUTPUT")
if not output_file then
    output_file = script_dir .. "../../resources/output/redo_with_info_continuous.jsonl"
end

local function mock_logger(level, err, record)
    io.stderr:write(string.format("\n%s: %s\n", level, tostring(err)))
    if record then
        io.stderr:write(record .. "\n")
    end
end

local ok, err = pcall(function()
    sz.factory.with_factory("redo-with-info-continuous", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local with_info_flags = bit.bor(sz.flags.SZ_REDO_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO)
        local success_recs = 0
        local error_recs = 0

        -- Ensure output directory exists
        local out_dir = output_file:match("(.*/)")
        if out_dir then os.execute("mkdir -p " .. out_dir) end

        local out_f, out_err = io.open(output_file, "w")
        if not out_f then
            error("Cannot open output file: " .. output_file .. " (" .. tostring(out_err) .. ")")
        end

        while not caught_signal do
            local redo_ok, redo = pcall(function()
                return engine:get_redo_record()
            end)

            if not redo_ok or not redo or #redo == 0 then
                print(string.format(
                    "No redo records to process, pausing for 30 seconds. Total processed: %d (ctrl-c to exit)...",
                    success_recs))
                io.flush()
                ffi.C.sleep(30)
            else
                local proc_ok, result = pcall(function()
                    return engine:process_redo_record(redo, with_info_flags)
                end)
                if proc_ok then
                    success_recs = success_recs + 1
                    out_f:write(result .. "\n")
                    out_f:flush()
                    if success_recs % 100 == 0 then
                        print(string.format("Processed %d redo records, with %d errors",
                            success_recs, error_recs))
                    end
                else
                    if result.is_a and result:is_a(sz.errors.SzBadInputError) then
                        mock_logger("ERROR", result)
                        error_recs = error_recs + 1
                    elseif result.is_a and result:is_a(sz.errors.SzRetryableError) then
                        mock_logger("WARN", result)
                        error_recs = error_recs + 1
                    else
                        out_f:close()
                        error(result, 0)
                    end
                end
            end
        end

        out_f:close()
        print(string.format("\nWith info responses written to %s", output_file))
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end

handler:free()
