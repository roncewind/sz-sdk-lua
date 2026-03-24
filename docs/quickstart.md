# Getting Started with sz-sdk-lua

A step-by-step guide to using the Senzing SDK for Lua.

---

## Table of Contents

- [What Is Senzing?](#what-is-senzing)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Your First Search](#your-first-search)
- [Core Concepts for Newcomers](#core-concepts-for-newcomers)
- [Common Recipes](#common-recipes)
- [Python-to-Lua Quick Reference](#python-to-lua-quick-reference)
- [Running the Tests](#running-the-tests)
- [Learning Resources](#learning-resources)

---

## What Is Senzing?

[Senzing](https://senzing.com/) is an entity resolution engine. You feed it
records (people, companies, addresses) and it figures out which records
describe the same real-world entity. The SDK wraps the Senzing C library
(`libSz.so`) so you can call it from Lua.

Key ideas:
- **Record** — a JSON document with a data source and record ID
- **Entity** — one or more records that Senzing thinks refer to the same
  real-world thing
- **Data source** — a named collection of records (e.g. `"CUSTOMERS"`)

## Prerequisites

| Requirement | Purpose |
|-------------|---------|
| [LuaJIT](https://luajit.org/) | Runtime with built-in FFI and bit library |
| [LuaRocks](https://luarocks.org/) | Package manager (for installing busted) |
| [Senzing v4](https://senzing.com/docs/quickstart/quickstart_api/) | Entity resolution runtime (`/opt/senzing/er/`) |
| A Senzing project | Created via `sz_create_project` |

### Environment Variables

After creating a Senzing project, source its environment:

```bash
source ~/senzing/setupEnv
```

This sets `LD_LIBRARY_PATH` (for `libSz.so`) and
`SENZING_ENGINE_CONFIGURATION_JSON` (engine settings).

Verify:

```bash
echo "$SENZING_ENGINE_CONFIGURATION_JSON"
# Should print a JSON string with PIPELINE and SQL sections
```

## Installation

```bash
# 1. Install LuaJIT and LuaRocks
sudo apt install luajit luarocks

# 2. Install busted (test framework, optional)
sudo luarocks install busted

# 3. Create a Senzing project (one time)
/opt/senzing/er/bin/sz_create_project ~/senzing
```

To use the SDK in your code, add its `lua/` directory to `package.path`:

```lua
package.path = "/path/to/sz-sdk-lua/lua/?.lua;" ..
               "/path/to/sz-sdk-lua/lua/?/init.lua;" ..
               package.path

local sz = require("sz")
```

Verify the setup:

```bash
source ~/senzing/setupEnv
luajit snippets/information/get_version.lua
```

## Your First Search

Let's add some records and search for a person. We'll work through it
step by step.

### Step 1: Set Up Your Script

```lua
-- my_first_search.lua
local sz = require("sz")

local settings = os.getenv("SENZING_ENGINE_CONFIGURATION_JSON")
if not settings then
    error("Set SENZING_ENGINE_CONFIGURATION_JSON environment variable")
end
```

### Step 2: Create a Factory and Engine

The factory manages the lifecycle of all Senzing components. `with_factory`
guarantees cleanup even if an error occurs:

```lua
sz.factory.with_factory("my-first-search", settings, 0, 0, function(factory)
    local engine = factory:create_engine()

    -- Steps 3-5 go here...
end)
```

### Step 3: Add Records

```lua
    engine:add_record("CUSTOMERS", "1001",
        '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","PHONE_NUMBER":"702-919-1300"}')

    engine:add_record("CUSTOMERS", "1002",
        '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","DATE_OF_BIRTH":"11/12/1978","PHONE_NUMBER":"702-919-1300"}')

    print("Records added")
```

### Step 4: Search

```lua
    local results = engine:search_by_attributes(
        '{"NAME_FULL":"Robert Smith","PHONE_NUMBER":"702-919-1300"}')
    print(results)
```

### Step 5: Error Handling

Wrap the whole thing in `pcall`:

```lua
local ok, err = pcall(function()
    sz.factory.with_factory("my-first-search", settings, 0, 0, function(factory)
        local engine = factory:create_engine()
        -- ... add records, search, etc. ...
    end)
end)
if not ok then
    io.stderr:write("Error: " .. tostring(err) .. "\n")
end
```

### Complete Script

```lua
-- my_first_search.lua
package.path = "/path/to/sz-sdk-lua/lua/?.lua;" ..
               "/path/to/sz-sdk-lua/lua/?/init.lua;" ..
               package.path

local sz = require("sz")

local settings = os.getenv("SENZING_ENGINE_CONFIGURATION_JSON")

local ok, err = pcall(function()
    sz.factory.with_factory("my-first-search", settings, 0, 0, function(factory)
        local engine = factory:create_engine()

        engine:add_record("CUSTOMERS", "1001",
            '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert","DATE_OF_BIRTH":"12/11/1978","PHONE_NUMBER":"702-919-1300"}')

        engine:add_record("CUSTOMERS", "1002",
            '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Bob","DATE_OF_BIRTH":"11/12/1978","PHONE_NUMBER":"702-919-1300"}')

        local results = engine:search_by_attributes(
            '{"NAME_FULL":"Robert Smith","PHONE_NUMBER":"702-919-1300"}')
        print(results)
    end)
end)
if not ok then
    io.stderr:write("Error: " .. tostring(err) .. "\n")
end
```

Run it:

```bash
source ~/senzing/setupEnv
luajit my_first_search.lua
```

---

## Core Concepts for Newcomers

### Modules and Metatables

The SDK uses standard Lua patterns:

- **Umbrella module**: `require("sz")` loads everything — the factory, all
  component classes, flags, constants, and errors
- **Metatables**: Each component (engine, product, etc.) is a Lua table with
  a metatable providing methods via `__index`
- **Phantom objects**: Component instances carry only a `_destroyed` flag.
  The C library uses global state, so there's no C handle to track

### Error Handling with pcall

Lua uses `error()` / `pcall()` instead of try/except:

```lua
-- Python:
-- try:
--     engine.add_record(...)
-- except SzBadInputError as e:
--     print(e)

-- Lua:
local ok, err = pcall(function()
    engine:add_record(ds, rid, json)
end)
if not ok then
    if err:is_a(sz.errors.SzBadInputError) then
        print(tostring(err))
    else
        error(err, 0)  -- re-raise
    end
end
```

### Error Hierarchy

The SDK defines 14 error types mirroring the Python SDK:

```
SzError
├── SzBadInputError
│   ├── SzNotFoundError
│   └── SzUnknownDataSourceError
├── SzGeneralError
│   ├── SzConfigurationError
│   ├── SzReplaceConflictError
│   └── SzSdkError
├── SzRetryableError
│   ├── SzDatabaseConnectionLostError
│   ├── SzDatabaseTransientError
│   └── SzRetryTimeoutExceededError
└── SzUnrecoverableError
    ├── SzDatabaseError
    ├── SzLicenseError
    ├── SzNotInitializedError
    └── SzUnhandledError
```

Use `err:is_a(class)` to check types. It respects inheritance — catching
`SzBadInputError` also catches `SzNotFoundError`.

### Flags

Flags are 64-bit integer constants that control what data is included in
responses. Combine them with `bit.bor`:

```lua
local bit = require("bit")
local flags = sz.flags

-- Get entity with all details
local result = engine:get_entity_by_entity_id(entity_id,
    flags.SZ_ENTITY_DEFAULT_FLAGS)

-- Add a record and get resolution info back
local info = engine:add_record(ds, rid, json,
    bit.bor(flags.SZ_ADD_RECORD_DEFAULT_FLAGS, flags.SZ_WITH_INFO))
```

Pre-composed defaults cover most use cases:
- `SZ_ENTITY_DEFAULT_FLAGS` — standard entity detail
- `SZ_ENTITY_BRIEF_DEFAULT_FLAGS` — minimal entity info
- `SZ_SEARCH_BY_ATTRIBUTES_DEFAULT_FLAGS` — standard search results
- `SZ_EXPORT_DEFAULT_FLAGS` — standard export data

### Resource Management with with_factory

`with_factory` is the Lua equivalent of Python's context manager or Lisp's
`with-sz-factory`. It guarantees cleanup:

```lua
sz.factory.with_factory(name, settings, config_id, verbose_logging, function(factory)
    -- factory and all created components are automatically destroyed
    -- when this function returns (or errors out)
end)
```

For manual lifecycle control, use `SzAbstractFactory.new()` and `:destroy()`:

```lua
local factory = sz.SzAbstractFactory.new("my-app", settings, 0, 0)
local engine = factory:create_engine()
-- ... use engine ...
factory:destroy()  -- destroys engine and all other created components
```

---

## Common Recipes

### Add Records from a JSONL File

```lua
local sz = require("sz")

sz.factory.with_factory("loader", settings, 0, 0, function(factory)
    local engine = factory:create_engine()
    for line in io.lines("records.jsonl") do
        local ds = line:match('"DATA_SOURCE"%s*:%s*"([^"]+)"')
        local rid = line:match('"RECORD_ID"%s*:%s*"([^"]+)"')
        if ds and rid then
            engine:add_record(ds, rid, line)
        end
    end
end)
```

### Search for Entities

```lua
local results = engine:search_by_attributes(
    '{"NAME_FULL":"Robert Smith"}')
print(results)
```

### Add with Resolution Info

```lua
local bit = require("bit")
local info = engine:add_record(ds, rid, json,
    bit.bor(sz.flags.SZ_ADD_RECORD_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO))
print(info)  -- JSON with affected entities
```

### Manage Configuration (Register Data Sources)

```lua
sz.factory.with_factory("config-mgr", settings, 0, 0, function(factory)
    local cm = factory:create_config_manager()
    local current_id = cm:get_default_config_id()
    local config = cm:create_config_from_config_id(current_id)

    config:register_data_source("CUSTOMERS")
    config:register_data_source("REFERENCE")

    local new_def = config:export_config()
    config:destroy()
    local new_id = cm:register_config(new_def, "Added data sources")
    cm:replace_default_config_id(current_id, new_id)
end)
```

### Export All Entities (JSON)

```lua
local handle = engine:export_json_entity_report()
local ok, err = pcall(function()
    while true do
        local chunk = engine:fetch_next(handle)
        if #chunk == 0 then break end
        print(chunk)
    end
end)
engine:close_export_report(handle)
if not ok then error(err, 0) end
```

---

## Python-to-Lua Quick Reference

| Python | Lua |
|--------|-----|
| `SzAbstractFactoryCore(name, settings)` | `sz.SzAbstractFactory.new(name, settings, 0, 0)` |
| `with` context manager (implicit) | `sz.factory.with_factory(name, settings, 0, 0, fn)` |
| `factory.create_engine()` | `factory:create_engine()` |
| `engine.add_record(ds, rid, json)` | `engine:add_record(ds, rid, json)` |
| `engine.add_record(..., flags=SZ_WITH_INFO)` | `engine:add_record(..., bit.bor(flags.SZ_ADD_RECORD_DEFAULT_FLAGS, flags.SZ_WITH_INFO))` |
| `try: ... except SzError as e:` | `local ok, err = pcall(function() ... end)` |
| `isinstance(e, SzBadInputError)` | `err:is_a(sz.errors.SzBadInputError)` |
| `SzEngineFlags.SZ_WITH_INFO` | `sz.flags.SZ_WITH_INFO` |
| `import senzing` | `local sz = require("sz")` |
| `json.loads(s)` | `s:match('"KEY"%s*:%s*"([^"]+)"')` (pattern match) |
| `ThreadPoolExecutor` | N/A (LuaJIT is single-threaded) |
| `Path(__file__).stem` | `arg[0]:match("(.*/)")` |
| `os.getenv("VAR")` | `os.getenv("VAR")` |

---

## Running the Tests

The test suite uses [busted](https://lunarmodules.github.io/busted/):

```bash
source ~/senzing/setupEnv
cd sz-sdk-lua
busted spec/
```

Expected output: **132 successes / 0 failures / 0 errors**

Run a single suite:

```bash
busted spec/engine_spec.lua
```

The 9 spec files test:

| File | What it tests |
|------|--------------|
| `errors_spec.lua` | Error hierarchy and is_a() checking |
| `flags_spec.lua` | Flag constants and bit positions |
| `helpers_spec.lua` | Helper functions (JSON builders, etc.) |
| `product_spec.lua` | Version and license queries |
| `config_spec.lua` | Configuration creation and data source registration |
| `config_manager_spec.lua` | Config persistence and versioning |
| `engine_spec.lua` | All 31 engine methods (largest suite) |
| `diagnostic_spec.lua` | Repository diagnostics and purge |
| `factory_spec.lua` | Factory lifecycle and component creation |

---

## Learning Resources

### Lua

- [Programming in Lua](https://www.lua.org/pil/) — the definitive guide
- [LuaJIT FFI Tutorial](https://luajit.org/ext_ffi_tutorial.html) — how FFI
  works (essential for understanding bindings.lua)
- [LuaJIT bit Library](https://bitop.luajit.org/) — bit operations for flags

### Senzing

- [Senzing Quick Start](https://senzing.com/docs/quickstart/quickstart_api/)
- [Senzing Entity Resolution Concepts](https://senzing.com/docs/entity-resolution-concepts/)

### Code Snippets

The 35 snippets in `snippets/` cover every major operation. They are organized
by task:

| Directory | Count | What You'll Learn |
|-----------|-------|-------------------|
| `initialization/` | 10 | Factory creation, parameters, signals, priming |
| `loading/` | 6 | Adding records: inline, from file, queue, with-info |
| `searching/` | 2 | Search inline and from file |
| `information/` | 5 | Version, license, stats, performance |
| `deleting/` | 2 | Delete records from file, with-info |
| `redo/` | 4 | Redo processing: batch, continuous, with-info |
| `stewardship/` | 2 | Force resolve and unresolve |
| `configuration/` | 4 | Config registry, data sources |

Run any snippet:

```bash
source ~/senzing/setupEnv
luajit snippets/information/get_version.lua
```
