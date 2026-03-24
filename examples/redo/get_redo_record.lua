---- get_redo_record.lua -- Get and process a single redo record
----
---- Usage: luajit examples/redo/get_redo_record.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("get-redo-record", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local count = engine:count_redo_records()
        print(string.format("Redo records available: %d", count))
        if count > 0 then
            local redo = engine:get_redo_record()
            if #redo > 0 then
                print("Redo record: " .. redo)
                engine:process_redo_record(redo)
                print("Redo record processed")
            end
        end
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
