---- ini_to_json.lua -- Parse an INI file and print as a JSON-like structure
----
---- Usage: luajit examples/initialization/ini_to_json.lua

local script_dir = arg[0]:match("(.*/)")

local ini_file = os.getenv("SENZING_SNIPPETS_RESOURCES")
if ini_file then
    ini_file = ini_file .. "/engine_config/sz_engine_config.ini"
else
    ini_file = script_dir .. "../../resources/engine_config/sz_engine_config.ini"
end

--- Parse an INI file into a table of {section = {key = value, ...}, ...}
local function parse_ini_file(path)
    local result = {}
    local order = {}  -- track section order
    local current_section = nil

    local f, err = io.open(path, "r")
    if not f then
        error("Cannot open INI file: " .. path .. " (" .. tostring(err) .. ")")
    end

    for line in f:lines() do
        local trimmed = line:match("^%s*(.-)%s*$")

        if trimmed == "" or trimmed:sub(1, 1) == ";" or trimmed:sub(1, 1) == "#" then
            -- Skip empty lines and comments
        elseif trimmed:match("^%[(.+)%]$") then
            -- Section header
            current_section = trimmed:match("^%[(.+)%]$")
            if not result[current_section] then
                result[current_section] = {}
                table.insert(order, current_section)
            end
        else
            -- Key=value pair
            local key, value = trimmed:match("^([^=]+)=(.*)$")
            if key and current_section then
                key = key:match("^%s*(.-)%s*$")
                value = value:match("^%s*(.-)%s*$")
                result[current_section][key] = value
            end
        end
    end

    f:close()
    return result, order
end

--- Print the parsed INI settings in a JSON-like format
local function print_settings(settings, order)
    io.write("{")
    for i, section in ipairs(order) do
        if i > 1 then io.write(", ") end
        io.write(string.format("'%s': {", section))
        local pairs_list = {}
        for key, value in pairs(settings[section]) do
            table.insert(pairs_list, string.format("'%s': '%s'", key, value))
        end
        io.write(table.concat(pairs_list, ", "))
        io.write("}")
    end
    io.write("}\n")
end

local settings, order = parse_ini_file(ini_file)
print_settings(settings, order)
