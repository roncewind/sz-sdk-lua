# sz-sdk-lua Architecture and Design Guide

This document describes the internal architecture, design patterns, and
testing infrastructure of the Lua SDK for Senzing.

**Version:** 0.1.0 · **License:** Apache-2.0

---

## Table of Contents

- [Project Overview](#project-overview)
- [Architectural Layers](#architectural-layers)
- [Design Patterns](#design-patterns)
  - [Phantom Objects](#phantom-objects)
  - [Per-Component Exception Bindings](#per-component-exception-bindings)
  - [Config Handle Lifecycle](#config-handle-lifecycle)
  - [SDK-Only Flags](#sdk-only-flags)
  - [WITH_INFO Flag Branching](#with_info-flag-branching)
  - [Memory Management](#memory-management)
- [Module Hierarchy](#module-hierarchy)
- [Testing Architecture](#testing-architecture)
- [Snippets Architecture](#snippets-architecture)
- [Future Work](#future-work)

---

## Project Overview

`sz-sdk-lua` is a Lua SDK for Senzing entity resolution. It wraps the Senzing
C library (`libSz.so`) via LuaJIT's built-in FFI, providing idiomatic Lua
access to all five Senzing subsystems: Product, Engine, Config, Config Manager,
and Diagnostic.

**Design goals:**

- **Idiomatic Lua**: Metatables, pcall/error, local scope, snake_case
- **Same API surface**: Every method from the Python SDK is available
- **Same error semantics**: Hierarchical error types with identical error codes
- **Minimal dependencies**: Only LuaJIT (built-in FFI and bit library)
- **Test parity**: Comprehensive busted test suite

---

## Architectural Layers

The SDK is organized into 7 layers, each building on the one below:

```
Layer 7:  User code / Snippets / Examples
              │
Layer 6:  sz (umbrella module — re-exports public API)
              │
Layer 5:  Component modules
              │   sz.engine (31 methods)
              │   sz.product (2 methods)
              │   sz.config (7 methods)
              │   sz.config_manager (9 methods)
              │   sz.diagnostic (4 methods)
              │   sz.factory (factory + with_factory)
              │
Layer 4:  sz.helpers
              │   Result checking (check_result)
              │   Memory cleanup (with_string_result, etc.)
              │   JSON builders (build_entities_json, etc.)
              │   Destroyed-object guard (check_not_destroyed)
              │
Layer 3:  sz.flags + sz.constants
              │   68 flag constants (64-bit integers)
              │   25 pre-composed defaults
              │   Sentinel constants
              │
Layer 2:  sz.errors
              │   14-type error hierarchy
              │   200+ error code map
              │   is_a() type checking
              │
Layer 1:  sz.bindings
              │   ffi.cdef declarations (~80 C functions)
              │   ffi.load("Sz")
              │   3 result struct types
```

### Layer 1: FFI Bindings (`bindings.lua`)

The lowest layer declares all C types and functions via `ffi.cdef`:

- **Three result structs:**
  - `SzStringResult { const char* response; int64_t return_code; }` — most methods
  - `SzInt64Result { int64_t response; int64_t return_code; }` — counts, config IDs
  - `SzHandleResult { uintptr_t response; int64_t return_code; }` — export/config handles

- **~80 C function declarations** across 5 subsystems

- `ffi.load("Sz")` loads `libSz.so` at require time

### Layer 2: Errors (`errors.lua`)

Defines 14 error types in a tree hierarchy mirroring the Python SDK. Each
error is a Lua table with:

- `message` — error text from Senzing
- `code` — numeric error code
- `error_type` — class name string
- `is_a(class)` — inheritance-aware type checking
- `__tostring` metamethod

The `ENGINE_EXCEPTION_MAP` maps 200+ error codes to specific error classes.

### Layer 3: Flags and Constants (`flags.lua`, `constants.lua`)

- 68 flag constants as 64-bit integers (`1LL << n` via `bit.lshift`)
- 25 pre-composed defaults for common use cases
- Sentinel constants for self-documenting nil/default values

### Layer 4: Helpers (`helpers.lua`)

The helper layer provides the FFI result-checking infrastructure:

```lua
function helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    local ptr = result.response
    local ok, val = pcall(function()
        helpers.check_result(tonumber(result.return_code), ...)
        if ptr == nil then return "" end
        return ffi.string(ptr)  -- copy before free
    end)
    if ptr ~= nil then
        C.SzHelper_free(ffi.cast("void*", ptr))  -- always free
    end
    if not ok then error(val, 0) end
    return val
end
```

Key principle: **always free C memory** regardless of whether `check_result`
raised an error. The `pcall` + cleanup pattern is Lua's equivalent of
`unwind-protect` or `try/finally`.

### Layer 5: Component Modules

Five component classes plus the factory:

| Module | Methods | Description |
|--------|---------|-------------|
| `product.lua` | 2 | Version and license information |
| `engine.lua` | 31 | Entity resolution engine (largest) |
| `config.lua` | 7 | In-memory configuration editing |
| `config_manager.lua` | 9 | Configuration persistence and versioning |
| `diagnostic.lua` | 4 | Repository diagnostics and maintenance |
| `factory.lua` | 6 | Component creation and lifecycle |

### Layer 6: Umbrella Module (`init.lua`)

`require("sz")` loads and re-exports everything:

```lua
local sz = {
    errors = require("sz.errors"),
    flags = require("sz.flags"),
    constants = require("sz.constants"),
    helpers = require("sz.helpers"),
    SzProduct = require("sz.product"),
    SzEngine = require("sz.engine"),
    SzConfig = require("sz.config"),
    SzConfigManager = require("sz.config_manager"),
    SzDiagnostic = require("sz.diagnostic"),
    SzAbstractFactory = require("sz.factory").SzAbstractFactory,
    factory = require("sz.factory"),
}
```

---

## Design Patterns

### Phantom Objects

Each component class (SzEngine, SzProduct, etc.) is a "phantom object" — an
instance that carries only a `_destroyed` boolean flag. The C library uses
global state, so there's no per-instance C handle to store.

```lua
function SzEngine.new()
    return setmetatable({ _destroyed = false }, SzEngine)
end
```

Methods check `_destroyed` before calling C:

```lua
function SzEngine:get_stats()
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local result = C.Sz_stats_helper()
    return helpers.with_string_result(result, ...)
end
```

### Per-Component Exception Bindings

Each component binds its own triple of exception functions as module-level
locals. This avoids repeating these in every method call:

```lua
-- In engine.lua
local get_exc_fn   = C.Sz_getLastException
local clear_exc_fn = C.Sz_clearLastException
local get_code_fn  = C.Sz_getLastExceptionCode

-- In product.lua
local get_exc_fn   = C.SzProduct_getLastException
local clear_exc_fn = C.SzProduct_clearLastException
local get_code_fn  = C.SzProduct_getLastExceptionCode
```

These are passed to `check_result` and `with_string_result` to retrieve
component-specific error messages when a C call fails.

### Config Handle Lifecycle

`SzConfig` methods that operate on the C config handle use a
`with_config_handle` helper — the same closure-based RAII pattern as
`with_factory`. The helper opens a handle, calls the body function, and
always closes the handle afterward (even on error):

```lua
local function with_config_handle(config_def, fn)
    local handle_result
    if config_def then
        handle_result = C.SzConfig_load_helper(config_def)
    else
        handle_result = C.SzConfig_create_helper()
    end
    local config_handle = helpers.with_handle_result(handle_result, ...)

    local ok, result = pcall(fn, config_handle)

    local close_rc = C.SzConfig_close_helper(config_handle)
    helpers.check_result(tonumber(close_rc), ...)

    if not ok then error(result, 0) end
    return result
end
```

Methods like `register_data_source` become simple closures:

```lua
function SzConfig:register_data_source(data_source_code)
    return with_config_handle(self._config_definition, function(config_handle)
        -- register, export, return result
    end)
end
```

### SDK-Only Flags

The `SZ_WITH_INFO` flag (bit 62) exists only in the SDK layer. It controls
method behavior (which C function to call) but must be stripped before
passing flags to C:

```lua
local function strip_sdk_flags(f)
    return bit.band(f, bit.bnot(flags.SZ_WITH_INFO))
end
```

### WITH_INFO Flag Branching

All mutating methods (`add_record`, `delete_record`, `reevaluate_*`,
`process_redo_record`) branch on `SZ_WITH_INFO`. The branching logic is
centralized in a `call_with_info` helper that takes two thunks — one for
the WITH_INFO path (returns a string result) and one for the standard path
(returns a return code):

```lua
local function call_with_info(f, info_fn, plain_fn)
    if bit.band(f, flags.SZ_WITH_INFO) ~= 0LL then
        local result = info_fn()
        return helpers.with_string_result(result, ...)
    else
        local rc = plain_fn()
        helpers.check_result(tonumber(rc), ...)
        return ""
    end
end
```

Each mutating method provides the two C-function thunks via closures:

```lua
function SzEngine:add_record(ds, rid, json, f)
    f = f or flags.SZ_ADD_RECORD_DEFAULT_FLAGS
    return call_with_info(f,
        function() return C.Sz_addRecordWithInfo_helper(
            ds, rid, json, strip_sdk_flags(f)) end,
        function() return C.Sz_addRecord(ds, rid, json) end)
end
```

### Memory Management

The C library allocates strings that must be freed via `SzHelper_free`. The
`with_string_result` helper always frees the pointer, even if an error
occurs:

1. Copy the string pointer from the result struct
2. Check the return code (may raise an error via `pcall`)
3. If the pointer is non-null, copy to a Lua string via `ffi.string()`
4. **Always** free the pointer via `SzHelper_free`
5. Re-raise any captured error

---

## Module Hierarchy

```
sz (init.lua)
├── sz.bindings      — C FFI declarations + ffi.load("Sz")
├── sz.errors        — 14-type error hierarchy
├── sz.flags         — 68 flag constants + 25 defaults
├── sz.constants     — Sentinel constants
├── sz.helpers       — Result checking, memory mgmt, JSON builders
├── sz.product       — SzProduct class
├── sz.engine        — SzEngine class (31 methods)
├── sz.config        — SzConfig class (7 methods)
├── sz.config_manager — SzConfigManager class (9 methods)
├── sz.diagnostic    — SzDiagnostic class (4 methods)
└── sz.factory       — SzAbstractFactory class + with_factory()
```

Dependencies flow strictly downward:
- Components depend on helpers, flags, errors, bindings
- Helpers depend on errors and bindings
- Errors and flags depend on nothing (pure Lua + bit library)
- Bindings depend on nothing (pure ffi.cdef + ffi.load)

---

## Testing Architecture

The test suite uses [busted](https://lunarmodules.github.io/busted/), a
BDD-style testing framework for Lua.

### Test Files

| File | What it covers |
|------|----------------|
| `errors_spec.lua` | Error hierarchy, is_a() inheritance, code lookup |
| `flags_spec.lua` | Flag values, bit positions, composed defaults |
| `helpers_spec.lua` | JSON builders, utility functions |
| `product_spec.lua` | get_version, get_license |
| `config_spec.lua` | Config creation, data source registration, export |
| `config_manager_spec.lua` | Config persistence, default config ID, registry |
| `engine_spec.lua` | All 31 engine methods (largest suite) |
| `diagnostic_spec.lua` | Repository info, performance, purge |
| `factory_spec.lua` | Factory creation, component lifecycle, destroy |

### Test Infrastructure

`spec/helpers/setup.lua` provides:
- Senzing engine configuration from environment
- Factory and component creation for integration tests
- Truthset records for test data
- Database setup utilities

### Running Tests

```bash
source ~/senzing/setupEnv
cd sz-sdk-lua
busted spec/           # all tests
busted spec/engine_spec.lua  # single suite
```

Expected: **132 successes / 0 failures / 0 errors**

---

## Snippets Architecture

The SDK includes 35 standalone code snippets in `snippets/`, organized
by task category. These mirror the patterns from the canonical
[code-snippets-v4](https://github.com/senzing-garage/code-snippets-v4)
repository, but are fully self-contained — all required data files are
bundled in `resources/`.

### Structure

```
snippets/
├── common/setup.lua           — Shared bootstrap
├── initialization/ (10)       — Factory creation, parameters, signals
├── loading/ (6)               — Adding records from inline/file/queue
├── searching/ (2)             — Search inline and from file
├── information/ (5)           — Version, license, stats, performance
├── deleting/ (2)              — Delete from file, with-info
├── redo/ (4)                  — Redo processing: batch, continuous
├── stewardship/ (2)           — Force resolve, force unresolve
└── configuration/ (4)         — Config registry, data sources
```

### Concurrency Note

Python and Common Lisp snippets include "futures" variants using
`ThreadPoolExecutor` and `lparallel` respectively. LuaJIT is single-threaded,
so these are implemented as sequential loops instead. The API usage and error
handling patterns are identical — only the concurrency mechanism differs.

### Common Patterns

Every snippet follows this structure:

```lua
---- snippet_name.lua -- Description
---- Usage: luajit snippets/category/snippet_name.lua

local setup = dofile(arg[0]:match("(.*/)")  .. "../common/setup.lua")
local sz = require("sz")

local ok, err = pcall(function()
    sz.factory.with_factory("snippet-name", setup.settings, 0, 0, function(factory)
        -- ... snippet logic ...
    end)
end)
if not ok then
    io.stderr:write(string.format("\nCRITICAL: %s\n", tostring(err)))
end
```

---

## Future Work

### 1. LuaRocks Distribution

Package the SDK as a proper LuaRocks rock so users can install via:

```bash
luarocks install sz-sdk-lua
```

### 2. JSON Library Integration

Currently, snippets use Lua pattern matching to extract JSON fields. A future
version could optionally integrate a JSON library (e.g., `cjson` or `dkjson`)
for proper parsing.

### 3. LDoc HTML Generation

The source files include LDoc annotations. Future work includes generating
HTML documentation via:

```bash
ldoc lua/sz/
```

### 4. Concurrent Snippets

If LuaJIT gains coroutine-based or FFI-based threading support (e.g., via
`lanes` or `luv`), the sequential snippets could be upgraded to concurrent
versions matching the Python/Lisp originals.

