# sz-sdk-lua — Lua SDK for Senzing

Lua SDK for [Senzing](https://senzing.com/) entity resolution. Wraps the
Senzing C library (`libSz.so`) via LuaJIT FFI, providing idiomatic Lua
access to all Senzing subsystems.

**License:** Apache-2.0 | **Version:** 0.1.0

## Features

- Full coverage of all 5 Senzing components: Engine, Product, Config, Config
  Manager, Diagnostic
- Factory pattern with automatic cleanup (`with_factory`)
- 14-type error hierarchy mirroring the Python SDK's exceptions
- 68 flag constants with 25 pre-composed defaults
- 132 test checks across 9 busted spec suites
- 35 standalone code snippets

## Quick Example

```lua
local sz = require("sz")

local settings = os.getenv("SENZING_ENGINE_CONFIGURATION_JSON")

sz.factory.with_factory("my-app", settings, 0, 0, function(factory)
    local engine = factory:create_engine()

    -- Add a record
    engine:add_record("CUSTOMERS", "1001",
        '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert"}')

    -- Search
    print(engine:search_by_attributes('{"NAME_FULL":"Robert Smith"}'))
end)
```

## Prerequisites

- [LuaJIT](https://luajit.org/) (built-in FFI and bit library)
- [Senzing v4](https://senzing.com/docs/quickstart/quickstart_api/) installed
  at `/opt/senzing/er/`
- A Senzing project (created via `sz_create_project`)

## Installation

```bash
# 1. Install LuaJIT and LuaRocks
sudo apt install luajit luarocks

# 2. Install busted (test framework)
sudo luarocks install busted

# 3. Create a Senzing project (one time)
/opt/senzing/er/bin/sz_create_project ~/senzing

# 4. Source the project environment
source ~/senzing/setupEnv
```

```lua
-- 5. Load the SDK by adding its lua/ directory to package.path
package.path = "/path/to/sz-sdk-lua/lua/?.lua;" ..
               "/path/to/sz-sdk-lua/lua/?/init.lua;" ..
               package.path
local sz = require("sz")
```

## Running Tests

```bash
source ~/senzing/setupEnv

cd sz-sdk-lua
busted spec/
```

Run a single test file:

```bash
busted spec/engine_spec.lua
```

## Running Snippets

35 standalone snippets in `snippets/` demonstrate every major SDK operation:

```bash
source ~/senzing/setupEnv
luajit snippets/information/get_version.lua
```

| Directory | Topics |
|-----------|--------|
| `initialization/` | Factory creation, priming, config IDs, debug, signals |
| `loading/` | Adding records: inline, loop, queue, truthset, with-info |
| `searching/` | Search by attributes, search from file |
| `information/` | Version, license, stats, repository info, performance |
| `deleting/` | Delete loop, with-info |
| `redo/` | Redo processing: single, continuous, with-info |
| `stewardship/` | Force resolve, force unresolve |
| `configuration/` | Config registry, data sources, init default config |

## Documentation

- [Getting Started](docs/quickstart.md) — Installation, first search, core
  concepts, common recipes
- [API Reference](docs/api-reference.md) — Every public function, class,
  error type, flag, and constant
- [Architecture Guide](docs/guide.md) — Layer stack, design patterns, testing,
  future work

## Repository Layout

```
sz-sdk-lua/
  sz-sdk-lua-scm-1.rockspec     — LuaRocks package spec
  lua/
    sz/
      init.lua                   — Umbrella module (require "sz")
      bindings.lua               — Raw LuaJIT FFI bindings to libSz.so
      errors.lua                 — 14-type error hierarchy
      flags.lua                  — 68 flag constants
      constants.lua              — String/sentinel constants
      helpers.lua                — Result checking, memory management
      product.lua                — SzProduct (version, license)
      engine.lua                 — SzEngine (31 methods)
      config.lua                 — SzConfig (in-memory config editing)
      config_manager.lua         — SzConfigManager (persistent config registry)
      diagnostic.lua             — SzDiagnostic (repository maintenance)
      factory.lua                — SzAbstractFactory + with_factory
  spec/                          — busted test suite (9 files)
  snippets/                      — 35 standalone code snippets
  examples/                      — Additional example scripts
  resources/                     — Bundled data and config resources
    data/                        — JSONL files for loading/deleting/searching
    engine_config/               — Sample INI config
    output/                      — Output directory for with-info snippets
  docs/                          — Documentation
```

## Dependencies

| Dependency | Purpose | Required? |
|------------|---------|-----------|
| LuaJIT FFI | Foreign function interface (built-in) | Yes |
| LuaJIT bit | 64-bit flag operations (built-in) | Yes |
| busted | Test framework | Tests only |

## License

Copyright 2024-2026 Senzing, Inc. All Rights Reserved.

Licensed under the [Apache License, Version 2.0](http://www.apache.org/licenses/LICENSE-2.0).
