---- signal_handler.lua -- SIGINT handler demonstration
----
---- Usage: luajit examples/initialization/signal_handler.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")
local ffi = require("ffi")

ffi.cdef[[
typedef void (*sighandler_t)(int);
sighandler_t signal(int signum, sighandler_t handler);
unsigned int sleep(unsigned int seconds);
]]

local SIGINT = 2

-- Install SIGINT handler
local caught_signal = false
local handler = ffi.cast("sighandler_t", function(signo)
    io.write("\nCaught ctrl-c, exiting\n")
    io.flush()
    caught_signal = true
end)

ffi.C.signal(SIGINT, handler)

local ok, err = pcall(function()
    sz.factory.with_factory("signal-handler", setup.settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        print("\nSimulating work, press ctrl-c to exit...")
        io.flush()
        while not caught_signal do
            ffi.C.sleep(1)
        end
    end)
end)
if not ok then
    io.stderr:write(tostring(err) .. "\n")
end

-- Clean up the callback to prevent GC issues
handler:free()
