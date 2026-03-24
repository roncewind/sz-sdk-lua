---- redo_with_info.lua -- Process redo records with entity resolution info
----
---- Usage: luajit examples/redo/redo_with_info.lua

local bit = require("bit")
local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("redo-with-info", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        local with_info_flags = bit.bor(sz.flags.SZ_REDO_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO)

        local count = engine:count_redo_records()
        print(string.format("Redo records available: %d", count))

        while count > 0 do
            local redo = engine:get_redo_record()
            if #redo == 0 then break end
            local info = engine:process_redo_record(redo, with_info_flags)
            print(string.format("Processed redo, info: %s", info))
            count = count - 1
        end
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end
