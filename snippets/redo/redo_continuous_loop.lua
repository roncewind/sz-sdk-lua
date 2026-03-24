---- redo_continuous_loop.lua -- Continuous redo processing (sequential loop)
----
---- Usage: luajit snippets/redo/redo_continuous_loop.lua
----
---- Note: Python/Lisp use concurrent futures for redo_continuous_futures.
---- LuaJIT is single-threaded, so this uses a sequential loop instead.
---- Functionally identical to redo_continuous.lua but named to match the
---- canonical futures variant.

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

local function mock_logger(level, err, record)
    io.stderr:write(string.format("\n%s: %s\n", level, tostring(err)))
    if record then
        io.stderr:write(record .. "\n")
    end
end

local function redo_count(engine)
    local count_ok, count = pcall(function()
        return engine:count_redo_records()
    end)
    if count_ok then return count end
    if count.is_a and count:is_a(sz.errors.SzRetryableError) then
        mock_logger("WARN", count)
        return 0
    end
    error(count, 0)
end

local ok, err = pcall(function()
    sz.factory.with_factory("redo-continuous-loop", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local success_recs = 0
        local error_recs = 0

        while not caught_signal do
            if redo_count(engine) == 0 then
                print(string.format(
                    "No redo records to process, pausing for 30 seconds. Total processed: %d (ctrl-c to exit)...",
                    success_recs))
                io.flush()
                ffi.C.sleep(30)
            else
                while not caught_signal do
                    local redo_ok, redo = pcall(function()
                        return engine:get_redo_record()
                    end)
                    if not redo_ok or not redo or #redo == 0 then break end

                    local proc_ok, proc_err = pcall(function()
                        engine:process_redo_record(redo)
                    end)
                    if proc_ok then
                        success_recs = success_recs + 1
                        if success_recs % 100 == 0 then
                            print(string.format("Processed %d redo records, with %d errors",
                                success_recs, error_recs))
                        end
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
            end
        end
    end)
end)
if not ok then
    mock_logger("CRITICAL", err)
end

handler:free()
