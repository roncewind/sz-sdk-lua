---- redo_continuous.lua -- Continuously process redo records
----
---- Usage: luajit examples/redo/redo_continuous.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")
local ffi = require("ffi")

ffi.cdef[[
unsigned int sleep(unsigned int seconds);
]]

local ok, err = pcall(function()
    sz.factory.with_factory("redo-continuous", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local success_recs = 0
        local error_recs = 0

        while true do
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
                    error_recs = error_recs + 1
                    if proc_err:is_a(sz.errors.SzBadInputError) then
                        io.stderr:write(string.format("ERROR: %s\n", tostring(proc_err)))
                    elseif proc_err:is_a(sz.errors.SzRetryableError) then
                        io.stderr:write(string.format("WARN: %s\n", tostring(proc_err)))
                    else
                        error(proc_err, 0)
                    end
                end
            end
        end
    end)
end)
if not ok then
    io.stderr:write(string.format("CRITICAL: %s\n", tostring(err)))
end
