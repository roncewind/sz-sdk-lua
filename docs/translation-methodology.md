# Python-to-Lua Translation Methodology

This document describes how the Senzing Python SDK was translated into
idiomatic Lua for the `sz-sdk-lua` project.

**Version:** 0.1.0 · **License:** Apache-2.0

---

## Table of Contents

- [Introduction](#introduction)
- [Resources Consulted](#resources-consulted)
- [Translation Methodology](#translation-methodology)
- [Mapping Decisions](#mapping-decisions)
- [Lessons Learned](#lessons-learned)

---

## Introduction

### Guiding Principles

1. **Idiomatic Lua**: Use metatables, pcall/error, local scope, and
   snake_case naming — not Python transliterations
2. **Same API surface**: Every method from the Python SDK is available
3. **Same error semantics**: Hierarchical error types with identical codes
4. **Minimal dependencies**: Only LuaJIT (built-in FFI and bit library)
5. **Test parity**: Comprehensive busted test suite covering all methods

### Why Lua?

LuaJIT provides:
- **Built-in FFI**: Direct C interop without any external dependency
- **Built-in bit library**: 64-bit flag operations natively
- **Small footprint**: Ideal for embedded or constrained environments
- **Speed**: LuaJIT is one of the fastest dynamic language runtimes

---

## Resources Consulted

### Primary Sources

| Resource | Purpose |
|----------|---------|
| `sz-sdk-python/src/senzing/szengine.py` | Abstract method signatures and flags |
| `sz-sdk-python-core/src/senzing_core/_helpers.py` | C function signatures |
| `sz-sdk-python/src/senzing/szerror.py` | Error hierarchy definition |
| `senzing-garage/code-snippets-v4/python/` | Canonical snippet patterns |

### Reference SDK

| Resource | Purpose |
|----------|---------|
| `SzLisp/sz-sdk-lisp/` | Sister FFI-based SDK (same patterns, CFFI) |

### Lua References

| Resource | Purpose |
|----------|---------|
| [Programming in Lua](https://www.lua.org/pil/) | Language reference |
| [LuaJIT FFI Tutorial](https://luajit.org/ext_ffi_tutorial.html) | FFI patterns |
| [LuaJIT bit Operations](https://bitop.luajit.org/) | 64-bit flag operations |
| [busted Documentation](https://lunarmodules.github.io/busted/) | Test framework |

---

## Translation Methodology

The translation followed four phases:

### Phase 1: API Surface Analysis

Cataloged all Python abstract methods from `szengine.py`, `szproduct.py`,
`szconfig.py`, `szconfigmanager.py`, and `szdiagnostic.py`. Counted:
- 31 engine methods
- 2 product methods
- 7 config methods
- 9 config manager methods
- 4 diagnostic methods
- 53 total public methods

### Phase 2: FFI Binding Layer

Translated all C function declarations from `_helpers.py` to `ffi.cdef`
format. Key discovery: LuaJIT's FFI supports struct-by-value returns
natively (unlike CFFI which needs `cffi-libffi`), simplifying the binding
layer.

### Phase 3: Error Handling

Translated the Python exception hierarchy to Lua table-based errors:
- Python `class SzBadInputError(SzError):` → Lua table with `parent` chain
- Python `isinstance(e, SzBadInputError)` → Lua `err:is_a(SzBadInputError)`
- 200+ error codes mapped identically

### Phase 4: Core Design Decisions

- **Metatables for OOP**: Standard `__index` pattern vs Python classes
- **pcall for error handling**: Lua's only mechanism (no try/except)
- **Module-level locals**: Per-component exception function triples
- **Factory pattern**: `with_factory` function wrapping pcall-protected cleanup

---

## Mapping Decisions

### Classes and Objects

| Python | Lua | Notes |
|--------|-----|-------|
| `class SzEngine:` | `SzEngine = {}; SzEngine.__index = SzEngine` | Metatable OOP |
| `__init__` | `SzEngine.new()` + `:initialize()` | Separate creation and init |
| `__del__` | `:destroy()` | Explicit cleanup |
| Abstract methods | Direct implementation | No abstract base needed |
| `self.` | `self.` via colon syntax | Method calls use `:` |
| `isinstance(e, Cls)` | `e:is_a(Cls)` | Custom type checking |

### Error Handling

| Python | Lua | Notes |
|--------|-----|-------|
| `class SzError(Exception):` | Table with metatable | `__tostring` for display |
| `raise SzError(msg)` | `error(err_table, 0)` | `0` suppresses level info |
| `try: ... except:` | `pcall(function() ... end)` | Returns `ok, err` |
| `except SzBadInputError:` | `if err:is_a(SzBadInputError)` | Check after pcall |
| `except (A, B):` | `if err:is_a(A) or err:is_a(B)` | Multiple checks |
| Exception hierarchy | Parent chain in tables | Same inheritance tree |

### Concurrency

| Python | Lua | Notes |
|--------|-----|-------|
| `ThreadPoolExecutor` | Sequential loop | LuaJIT is single-threaded |
| `concurrent.futures` | N/A | No equivalent |
| `multiprocessing.Queue` | Table batch | Simulated producer/consumer |

### JSON

| Python | Lua | Notes |
|--------|-----|-------|
| `json.loads(s)` | `s:match('"KEY"%s*:%s*"([^"]+)"')` | Pattern matching |
| `json.dumps(d)` | `string.format(...)` | Manual formatting |
| `json.JSONDecodeError` | N/A | No JSON parsing needed |

### Flags

| Python | Lua | Notes |
|--------|-----|-------|
| `SzEngineFlags.SZ_WITH_INFO` | `sz.flags.SZ_WITH_INFO` | Module table |
| `flags=SzEngineFlags.SZ_WITH_INFO` | `bit.bor(DEFAULT, SZ_WITH_INFO)` | Explicit combine |
| `int` flag type | `int64_t` cdata | 64-bit via `1LL << n` |
| `\|` (bitwise or) | `bit.bor()` | LuaJIT bit library |
| `&` (bitwise and) | `bit.band()` | LuaJIT bit library |

### Configuration and I/O

| Python | Lua | Notes |
|--------|-----|-------|
| `os.getenv("VAR")` | `os.getenv("VAR")` | Identical |
| `Path(__file__).stem` | `arg[0]:match("(.*/)") ` | Script directory |
| `open(f) as fh:` | `io.open(f, "r")` | Manual close needed |
| `with open(...):` | `pcall + io.close` | No context managers |
| `configparser` | Custom INI parser | No stdlib equivalent |

### Naming Conventions

| Python | Lua | Notes |
|--------|-----|-------|
| `snake_case` methods | `snake_case` methods | Same convention |
| `PascalCase` classes | `PascalCase` classes | Same convention |
| `UPPER_SNAKE` constants | `UPPER_SNAKE` constants | Same convention |
| `_private` | `local` scope | Module-level locals |
| `__dunder__` | `__metamethods` | Lua metamethods |

### Snippets

| Python | Lua | Notes |
|--------|-----|-------|
| `Path(__file__).stem` instance name | String literal | Explicit names |
| `itertools.islice` + futures | Sequential loop | No concurrency |
| `f-string` formatting | `string.format()` | C-style format |
| `print(..., flush=True)` | `print() ; io.flush()` | Separate call |
| `sys.exit(0)` | `os.exit(0)` | Similar |

---

## Lessons Learned

### 1. LuaJIT FFI Handles struct-by-value Returns Natively

Unlike Common Lisp's CFFI (which requires the `cffi-libffi` extension for
struct-by-value returns), LuaJIT's FFI supports struct-by-value returns out
of the box. This simplified the binding layer significantly — no special
handling or alternative calling conventions needed.

### 2. 64-bit Integer Literals Require `LL` Suffix

LuaJIT requires `1LL` to create 64-bit integer cdata. Without the suffix,
`bit.lshift(1, 62)` overflows a 32-bit number. Every flag constant must
use `bit.lshift(1LL, n)`.

### 3. pcall Error Values Can Be Any Type

Unlike Python where caught exceptions are always Exception objects, Lua's
`pcall` can receive strings, tables, or any other value as the error.
Error-handling code must check for the presence of `:is_a()` before
calling it on the caught value.

### 4. No Built-in JSON Parser

Lua has no standard JSON library. The snippets use pattern matching
(`string.match`) to extract fields from JSON lines. This is sufficient for
the well-structured JSONL files used in snippets but would not handle
arbitrary JSON. A future version could optionally integrate `cjson` or
`dkjson`.

### 5. Module Loading Path Requires Explicit Setup

Unlike Python's `import` or Lisp's ASDF, Lua's `require` searches
`package.path`. Users must add the SDK's `lua/` directory to their path
before loading. The `common/setup.lua` bootstrap handles this for snippets.

### 6. Senzing's delete_record Is Idempotent

Deleting a non-existent record does not raise an error. This simplifies
cleanup code in tests and snippets — no need to check existence first.

### 7. Template Database Has No Registered Config

A fresh Senzing project starts with no registered configuration.
`get_default_config_id()` returns 0. Tests and snippets that need a
config must create one from template first.

### 8. The with_factory Pattern Maps Cleanly to Lua

Python uses context managers (`with`), Common Lisp uses macros
(`with-sz-factory`), and Lua uses higher-order functions
(`with_factory(name, settings, ..., fn)`). All three achieve the same
RAII-style cleanup guarantee. Lua's version is arguably the most explicit
about what happens — the cleanup is visible in the `with_factory`
implementation rather than hidden behind language syntax.
