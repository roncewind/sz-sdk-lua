# Senzing C API Binding Reference

This document maps every C function in `libSz.so` to its LuaJIT FFI binding
and public Lua API method. It serves as a reference for SDK maintainers and
contributors.

**Version:** 0.1.0 · **License:** Apache-2.0

---

## Table of Contents

- [Overview](#overview)
- [Return Type Structures](#return-type-structures)
- [Memory Management](#memory-management)
- [Type Mapping](#type-mapping)
- [API by Component](#api-by-component)
  - [SzProduct](#szproduct)
  - [Sz (Engine)](#sz-engine)
  - [SzConfig](#szconfig)
  - [SzConfigMgr](#szconfigmgr)
  - [SzDiagnostic](#szdiagnostic)
- [Function Consolidation](#function-consolidation)

---

## Overview

The SDK maps C functions through a three-layer model:

```
C functions (libSz.so)
    → FFI bindings (bindings.lua, ~80 declarations)
        → Public Lua API (component modules, ~53 methods)
```

The C library exposes separate functions for "standard" and "with-info"
variants, for "V1" and "V2" (flagged) variants, and for "with-avoids" and
"with-avoids-including-source" variants. The Lua SDK consolidates these into
single methods with optional parameters.

---

## Return Type Structures

Three struct types handle all C function returns:

### `SzStringResult`

```c
typedef struct {
    const char* response;
    int64_t return_code;
} SzStringResult;
```

Used by most methods. The `response` pointer must be freed via
`SzHelper_free()` after copying the string.

### `SzInt64Result`

```c
typedef struct {
    int64_t response;
    int64_t return_code;
} SzInt64Result;
```

Used by methods returning integer values (config IDs, entity IDs, counts).

### `SzHandleResult`

```c
typedef struct {
    uintptr_t response;
    int64_t return_code;
} SzHandleResult;
```

Used by methods returning opaque handles (export handles, config handles).

---

## Memory Management

### String Results

1. C allocates a string, returns pointer in `SzStringResult.response`
2. Lua copies the string via `ffi.string(ptr)`
3. Lua frees the original via `SzHelper_free(ffi.cast("void*", ptr))`
4. Cleanup happens in `pcall` + cleanup pattern — always frees, even on error

### Config Handles

Config handles are opened by `SzConfig_importConfig_helper` (and similar)
and must be closed by `SzConfig_close`. The `SzConfig:destroy()` method
handles this with pcall-protected cleanup.

### Export Handles

Export handles from `Sz_exportJSONEntityReport_helper` must be closed via
`Sz_closeExportReport_helper`. User code is responsible for calling
`engine:close_export_report(handle)`.

---

## Type Mapping

| C Type | FFI Type | Lua Type | Notes |
|--------|----------|----------|-------|
| `int64_t` | `int64_t` | `cdata` | 64-bit integer |
| `size_t` | `size_t` | `cdata` | Unsigned size |
| `uintptr_t` | `uintptr_t` | `cdata` | Opaque handle |
| `const char*` | `const char*` | `string` | Copied via `ffi.string()` |
| `char*` | `char*` | `string` | Exception message buffer |
| `SzStringResult` | struct | table | By-value return |
| `SzInt64Result` | struct | table | By-value return |
| `SzHandleResult` | struct | table | By-value return |

---

## API by Component

### SzProduct

9 C functions → 2 Lua methods + lifecycle

| C Function | Return Type | Lua Method |
|------------|-------------|------------|
| `SzProduct_init` | `int64_t` | `product:initialize()` |
| `SzProduct_destroy` | `int64_t` | `product:destroy()` |
| `SzProduct_getVersion_helper` | `SzStringResult` | `product:get_version()` |
| `SzProduct_getLicense_helper` | `SzStringResult` | `product:get_license()` |
| `SzProduct_getLastException` | `int64_t` | (internal) |
| `SzProduct_clearLastException` | `int64_t` | (internal) |
| `SzProduct_getLastExceptionCode` | `int64_t` | (internal) |

### Sz (Engine)

~40 C functions → 31 Lua methods + lifecycle

| C Function | Return Type | Lua Method |
|------------|-------------|------------|
| `Sz_init` | `int64_t` | `engine:initialize()` |
| `Sz_initWithConfigID` | `int64_t` | `engine:initialize(_, _, config_id)` |
| `Sz_reinit` | `int64_t` | `engine:reinitialize()` |
| `Sz_destroy` | `int64_t` | `engine:destroy()` |
| `Sz_primeEngine` | `int64_t` | `engine:prime_engine()` |
| `Sz_addRecord` | `int64_t` | `engine:add_record()` (no info) |
| `Sz_addRecordWithInfo_helper` | `SzStringResult` | `engine:add_record()` (with info) |
| `Sz_deleteRecord` | `int64_t` | `engine:delete_record()` (no info) |
| `Sz_deleteRecordWithInfo_helper` | `SzStringResult` | `engine:delete_record()` (with info) |
| `Sz_getEntityByEntityID_V2_helper` | `SzStringResult` | `engine:get_entity_by_entity_id()` |
| `Sz_getEntityByRecordID_V2_helper` | `SzStringResult` | `engine:get_entity_by_record_id()` |
| `Sz_getRecord_V2_helper` | `SzStringResult` | `engine:get_record()` |
| `Sz_getRecordPreview_helper` | `SzStringResult` | `engine:get_record_preview()` |
| `Sz_getRedoRecord_helper` | `SzStringResult` | `engine:get_redo_record()` |
| `Sz_getVirtualEntityByRecordID_V2_helper` | `SzStringResult` | `engine:get_virtual_entity_by_record_id()` |
| `Sz_searchByAttributes_V3_helper` | `SzStringResult` | `engine:search_by_attributes()` |
| `Sz_countRedoRecords` | `int64_t` | `engine:count_redo_records()` |
| `Sz_processRedoRecord` | `int64_t` | `engine:process_redo_record()` (no info) |
| `Sz_processRedoRecordWithInfo_helper` | `SzStringResult` | `engine:process_redo_record()` (with info) |
| `Sz_reevaluateEntity` | `int64_t` | `engine:reevaluate_entity()` (no info) |
| `Sz_reevaluateEntityWithInfo_helper` | `SzStringResult` | `engine:reevaluate_entity()` (with info) |
| `Sz_reevaluateRecord` | `int64_t` | `engine:reevaluate_record()` (no info) |
| `Sz_reevaluateRecordWithInfo_helper` | `SzStringResult` | `engine:reevaluate_record()` (with info) |
| `Sz_exportCSVEntityReport_helper` | `SzHandleResult` | `engine:export_csv_entity_report()` |
| `Sz_exportJSONEntityReport_helper` | `SzHandleResult` | `engine:export_json_entity_report()` |
| `Sz_fetchNext_helper` | `SzStringResult` | `engine:fetch_next()` |
| `Sz_closeExportReport_helper` | `int64_t` | `engine:close_export_report()` |
| `Sz_findPathByEntityID_V2_helper` | `SzStringResult` | `engine:find_path_by_entity_id()` |
| `Sz_findPathByEntityIDWithAvoids_V2_helper` | `SzStringResult` | `engine:find_path_by_entity_id()` (with avoids) |
| `Sz_findPathByEntityIDIncludingSource_V2_helper` | `SzStringResult` | `engine:find_path_by_entity_id()` (with sources) |
| `Sz_findPathByRecordID_V2_helper` | `SzStringResult` | `engine:find_path_by_record_id()` |
| `Sz_findPathByRecordIDWithAvoids_V2_helper` | `SzStringResult` | `engine:find_path_by_record_id()` (with avoids) |
| `Sz_findPathByRecordIDIncludingSource_V2_helper` | `SzStringResult` | `engine:find_path_by_record_id()` (with sources) |
| `Sz_findNetworkByEntityID_V2_helper` | `SzStringResult` | `engine:find_network_by_entity_id()` |
| `Sz_findNetworkByRecordID_V2_helper` | `SzStringResult` | `engine:find_network_by_record_id()` |
| `Sz_findInterestingEntitiesByEntityID_helper` | `SzStringResult` | `engine:find_interesting_entities_by_entity_id()` |
| `Sz_findInterestingEntitiesByRecordID_helper` | `SzStringResult` | `engine:find_interesting_entities_by_record_id()` |
| `Sz_whyEntities_V2_helper` | `SzStringResult` | `engine:why_entities()` |
| `Sz_whyRecords_V2_helper` | `SzStringResult` | `engine:why_records()` |
| `Sz_whyRecordInEntity_V2_helper` | `SzStringResult` | `engine:why_record_in_entity()` |
| `Sz_whySearch_V2_helper` | `SzStringResult` | `engine:why_search()` |
| `Sz_howEntityByEntityID_V2_helper` | `SzStringResult` | `engine:how_entity_by_entity_id()` |
| `Sz_getActiveConfigID_helper` | `SzInt64Result` | `engine:get_active_config_id()` |
| `Sz_stats_helper` | `SzStringResult` | `engine:get_stats()` |
| `Sz_getLastException` | `int64_t` | (internal) |
| `Sz_clearLastException` | `int64_t` | (internal) |
| `Sz_getLastExceptionCode` | `int64_t` | (internal) |

### SzConfig

12 C functions → 7 Lua methods + lifecycle

| C Function | Return Type | Lua Method |
|------------|-------------|------------|
| `SzConfig_init` | `int64_t` | `config:initialize()` |
| `SzConfig_destroy` | `int64_t` | `config:destroy()` (component) |
| `SzConfig_close` | `int64_t` | `config:destroy()` (handle) |
| `SzConfig_importConfig_helper` | `SzHandleResult` | (internal, create from string) |
| `SzConfig_importTemplateConfig_helper` | `SzHandleResult` | (internal, create from template) |
| `SzConfig_exportConfig_helper` | `SzStringResult` | `config:export_config()` |
| `SzConfig_getDataSourceRegistry_helper` | `SzStringResult` | `config:get_data_source_registry()` |
| `SzConfig_registerDataSource_helper` | `SzStringResult` | `config:register_data_source()` |
| `SzConfig_unregisterDataSource_helper` | `SzStringResult` | `config:unregister_data_source()` |
| `SzConfig_verifyConfigDefinition_helper` | `SzStringResult` | `config:verify_config_definition()` |
| `SzConfig_getLastException` | `int64_t` | (internal) |
| `SzConfig_clearLastException` | `int64_t` | (internal) |

### SzConfigMgr

10 C functions → 9 Lua methods + lifecycle

| C Function | Return Type | Lua Method |
|------------|-------------|------------|
| `SzConfigMgr_init` | `int64_t` | `config_manager:initialize()` |
| `SzConfigMgr_destroy` | `int64_t` | `config_manager:destroy()` |
| `SzConfigMgr_getDefaultConfigID_helper` | `SzInt64Result` | `config_manager:get_default_config_id()` |
| `SzConfigMgr_setDefaultConfigID` | `int64_t` | `config_manager:set_default_config_id()` |
| `SzConfigMgr_replaceDefaultConfigID` | `int64_t` | `config_manager:replace_default_config_id()` |
| `SzConfigMgr_getConfigRegistry_helper` | `SzStringResult` | `config_manager:get_config_registry()` |
| `SzConfigMgr_registerConfig_helper` | `SzInt64Result` | `config_manager:register_config()` |
| `SzConfigMgr_setDefaultConfig_helper` | `SzInt64Result` | `config_manager:set_default_config()` |
| `SzConfigMgr_getLastException` | `int64_t` | (internal) |
| `SzConfigMgr_clearLastException` | `int64_t` | (internal) |

### SzDiagnostic

11 C functions → 4 Lua methods + lifecycle

| C Function | Return Type | Lua Method |
|------------|-------------|------------|
| `SzDiagnostic_init` | `int64_t` | `diagnostic:initialize()` |
| `SzDiagnostic_initWithConfigID` | `int64_t` | `diagnostic:initialize(_, _, config_id)` |
| `SzDiagnostic_reinit` | `int64_t` | `diagnostic:reinitialize()` |
| `SzDiagnostic_destroy` | `int64_t` | `diagnostic:destroy()` |
| `SzDiagnostic_checkRepositoryPerformance_helper` | `SzStringResult` | `diagnostic:check_repository_performance()` |
| `SzDiagnostic_getRepositoryInfo_helper` | `SzStringResult` | `diagnostic:get_repository_info()` |
| `SzDiagnostic_getFeature_helper` | `SzStringResult` | `diagnostic:get_feature()` |
| `SzDiagnostic_purgeRepository` | `int64_t` | `diagnostic:purge_repository()` |
| `SzDiagnostic_getLastException` | `int64_t` | (internal) |
| `SzDiagnostic_clearLastException` | `int64_t` | (internal) |
| `SzDiagnostic_getLastExceptionCode` | `int64_t` | (internal) |

---

## Function Consolidation

The SDK consolidates multiple C functions into single Lua methods through
parameter dispatch:

| Lua Method | C Functions Consolidated | Dispatch |
|------------|------------------------|----------|
| `add_record` | `Sz_addRecord`, `Sz_addRecordWithInfo_helper` | `SZ_WITH_INFO` flag |
| `delete_record` | `Sz_deleteRecord`, `Sz_deleteRecordWithInfo_helper` | `SZ_WITH_INFO` flag |
| `reevaluate_entity` | `Sz_reevaluateEntity`, `Sz_reevaluateEntityWithInfo_helper` | `SZ_WITH_INFO` flag |
| `reevaluate_record` | `Sz_reevaluateRecord`, `Sz_reevaluateRecordWithInfo_helper` | `SZ_WITH_INFO` flag |
| `process_redo_record` | `Sz_processRedoRecord`, `Sz_processRedoRecordWithInfo_helper` | `SZ_WITH_INFO` flag |
| `initialize` (engine) | `Sz_init`, `Sz_initWithConfigID` | `config_id == 0` |
| `find_path_by_entity_id` | 3 C functions | `avoid_entity_ids`, `required_data_sources` |
| `find_path_by_record_id` | 3 C functions | `avoid_record_keys`, `required_data_sources` |

This consolidation reduces the public API from ~80 C functions to ~53 Lua
methods while preserving full functionality.
