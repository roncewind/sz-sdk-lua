# sz-sdk-lua API Reference

Lua SDK for Senzing Entity Resolution — Public API Reference

**Version:** 0.1.0 · **License:** Apache-2.0

> This document covers every public symbol exported from the `sz` umbrella
> module. For architectural details see the [Architecture Guide](guide.md).

---

## Table of Contents

- [Factory](#factory)
- [Product](#product)
- [Engine](#engine)
  - [Record Operations](#record-operations)
  - [Entity Retrieval](#entity-retrieval)
  - [Search](#search)
  - [Redo Queue](#redo-queue)
  - [Reevaluation](#reevaluation)
  - [Export](#export)
  - [Path Finding](#path-finding)
  - [Network Finding](#network-finding)
  - [Interesting Entities](#interesting-entities)
  - [Why / How Analysis](#why--how-analysis)
  - [Statistics / Config](#statistics--config)
- [Config](#config)
- [Config Manager](#config-manager)
- [Diagnostic](#diagnostic)
- [Errors](#errors)
- [Flags](#flags)
  - [Base](#base)
  - [Feature Inclusion](#feature-inclusion)
  - [Export Flags](#export-flags)
  - [Entity Relation Flags](#entity-relation-flags)
  - [Entity Feature Flags](#entity-feature-flags)
  - [Entity Info Flags](#entity-info-flags)
  - [Related Entity Flags](#related-entity-flags)
  - [Path / Network Flags](#path--network-flags)
  - [Search Flags](#search-flags)
  - [Recommended Defaults](#recommended-defaults)
  - [With-Info Flag](#with-info-flag)
- [Constants](#constants)

---

## Factory

The factory is the primary entry point for using the SDK. It creates, tracks,
and destroys all Senzing subsystem components.

### Class: `SzAbstractFactory`

```lua
local factory = sz.SzAbstractFactory.new(instance_name, settings, config_id, verbose_logging)
```

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `instance_name` | `string` | `""` | Application instance name |
| `settings` | `string` | `""` | Senzing engine configuration JSON |
| `config_id` | `number` | `0` | Configuration ID (0 = default) |
| `verbose_logging` | `number` | `0` | Logging level (0 = off, 1 = verbose) |

### Function: `with_factory`

```lua
sz.factory.with_factory(instance_name, settings, config_id, verbose_logging, fn)
```

Creates an `SzAbstractFactory`, passes it to `fn`, and guarantees `:destroy()`
is called via `pcall`. This is the recommended way to use the SDK.

**Example:**

```lua
sz.factory.with_factory("my-app", settings, 0, 0, function(factory)
    local engine = factory:create_engine()
    print(engine:get_stats())
end)
```

### Method: `create_engine`

```lua
factory:create_engine() → SzEngine
```

Create and initialize an `SzEngine` using the factory's settings.

### Method: `create_product`

```lua
factory:create_product() → SzProduct
```

Create and initialize an `SzProduct` using the factory's settings.

### Method: `create_config_manager`

```lua
factory:create_config_manager() → SzConfigManager
```

Create and initialize an `SzConfigManager` using the factory's settings.

### Method: `create_diagnostic`

```lua
factory:create_diagnostic() → SzDiagnostic
```

Create and initialize an `SzDiagnostic` using the factory's settings.

### Method: `destroy`

```lua
factory:destroy()
```

Destroy all components created by this factory, then mark the factory as
destroyed. Uses `pcall` per component for resilience — partial failures do
not prevent other components from being cleaned up.

### Method: `reinitialize`

```lua
factory:reinitialize(config_id)
```

Reinitialize all components that support it (engine, diagnostic) with a new
configuration ID.

---

## Product

Product information interface — version and license queries.

### Class: `SzProduct`

Phantom object created via `factory:create_product()`. Carries only a
`_destroyed` flag.

### Method: `get_license`

```lua
product:get_license() → string
```

Return license information as a JSON string.

### Method: `get_version`

```lua
product:get_version() → string
```

Return version and build information as a JSON string.

**Example:**

```lua
sz.factory.with_factory("my-app", settings, 0, 0, function(factory)
    local product = factory:create_product()
    print(product:get_version())
end)
```

---

## Engine

The entity resolution engine — the largest and most-used component. All
methods accept an `SzEngine` instance as `self` (colon syntax).

### Class: `SzEngine`

Phantom object created via `factory:create_engine()`. Carries only a
`_destroyed` flag.

### Method: `prime_engine`

```lua
engine:prime_engine()
```

Prime the engine for faster initial operations. Call this after creation if
you want to pre-warm internal caches.

---

### Record Operations

#### Method: `add_record`

```lua
engine:add_record(data_source_code, record_id, record_definition, f) → string
```

Add a record to the repository.

| Parameter | Type | Description |
|-----------|------|-------------|
| `data_source_code` | `string` | Data source name (e.g. `"CUSTOMERS"`) |
| `record_id` | `string` | Unique record identifier within the data source |
| `record_definition` | `string` | JSON document containing the record data |
| `f` | `cdata` | Optional flags (default: `SZ_ADD_RECORD_DEFAULT_FLAGS`) |

**Returns:** Empty string normally. If `SZ_WITH_INFO` is included in flags
(via `bit.bor`), returns a JSON string containing resolution info (affected
entities, interesting entities, etc.).

**Example:**

```lua
-- Simple add
engine:add_record("CUSTOMERS", "1001",
    '{"PRIMARY_NAME_LAST":"Smith","PRIMARY_NAME_FIRST":"Robert"}')

-- Add with info
local bit = require("bit")
local info = engine:add_record("CUSTOMERS", "1001",
    '{"PRIMARY_NAME_LAST":"Smith"}',
    bit.bor(sz.flags.SZ_ADD_RECORD_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO))
print("Info: " .. info)
```

#### Method: `delete_record`

```lua
engine:delete_record(data_source_code, record_id, f) → string
```

Delete a record from the repository. Idempotent — deleting a non-existent
record does not raise an error.

| Parameter | Type | Description |
|-----------|------|-------------|
| `data_source_code` | `string` | Data source name |
| `record_id` | `string` | Record identifier |
| `f` | `cdata` | Optional flags (default: `SZ_DELETE_RECORD_DEFAULT_FLAGS`) |

**Returns:** Empty string normally; JSON with-info string if `SZ_WITH_INFO`
is set.

---

### Entity Retrieval

#### Method: `get_entity_by_entity_id`

```lua
engine:get_entity_by_entity_id(entity_id, f) → string
```

Get entity data by entity ID. Returns a JSON string.

| Parameter | Type | Description |
|-----------|------|-------------|
| `entity_id` | `number` | The entity ID |
| `f` | `cdata` | Optional flags (default: `SZ_ENTITY_DEFAULT_FLAGS`) |

#### Method: `get_entity_by_record_id`

```lua
engine:get_entity_by_record_id(data_source_code, record_id, f) → string
```

Get entity data by data source and record ID. Returns a JSON string.

| Parameter | Type | Description |
|-----------|------|-------------|
| `data_source_code` | `string` | Data source name |
| `record_id` | `string` | Record identifier |
| `f` | `cdata` | Optional flags (default: `SZ_ENTITY_DEFAULT_FLAGS`) |

#### Method: `get_record`

```lua
engine:get_record(data_source_code, record_id, f) → string
```

Get a specific record. Returns a JSON string.

| Parameter | Type | Description |
|-----------|------|-------------|
| `data_source_code` | `string` | Data source name |
| `record_id` | `string` | Record identifier |
| `f` | `cdata` | Optional flags (default: `SZ_RECORD_DEFAULT_FLAGS`) |

#### Method: `get_record_preview`

```lua
engine:get_record_preview(record_definition, f) → string
```

Preview how a record would be processed without adding it.

| Parameter | Type | Description |
|-----------|------|-------------|
| `record_definition` | `string` | JSON record document |
| `f` | `cdata` | Optional flags (default: `SZ_RECORD_PREVIEW_DEFAULT_FLAGS`) |

#### Method: `get_redo_record`

```lua
engine:get_redo_record() → string
```

Get the next redo record from the redo queue. Returns a JSON string, or
empty string if queue is empty.

#### Method: `get_virtual_entity_by_record_id`

```lua
engine:get_virtual_entity_by_record_id(record_keys, f) → string
```

Get a virtual entity composed of the given records.

| Parameter | Type | Description |
|-----------|------|-------------|
| `record_keys` | `table` | List of `{data_source_code, record_id}` pairs |
| `f` | `cdata` | Optional flags (default: `SZ_VIRTUAL_ENTITY_DEFAULT_FLAGS`) |

**Example:**

```lua
engine:get_virtual_entity_by_record_id({
    {"CUSTOMERS", "1001"},
    {"CUSTOMERS", "1002"},
})
```

---

### Search

#### Method: `search_by_attributes`

```lua
engine:search_by_attributes(attributes, f, search_profile) → string
```

Search for entities matching the given attributes. Returns a JSON string.

| Parameter | Type | Description |
|-----------|------|-------------|
| `attributes` | `string` | JSON search attributes |
| `f` | `cdata` | Optional flags (default: `SZ_SEARCH_BY_ATTRIBUTES_DEFAULT_FLAGS`) |
| `search_profile` | `string` | Optional search profile name (default `""`) |

**Example:**

```lua
local results = engine:search_by_attributes(
    '{"NAME_FULL":"Robert Smith"}')
```

---

### Redo Queue

#### Method: `count_redo_records`

```lua
engine:count_redo_records() → number
```

Return the number of redo records in the queue.

#### Method: `process_redo_record`

```lua
engine:process_redo_record(redo_record, f) → string
```

Process a redo record.

| Parameter | Type | Description |
|-----------|------|-------------|
| `redo_record` | `string` | Redo record JSON (from `get_redo_record`) |
| `f` | `cdata` | Optional flags (default: `SZ_REDO_DEFAULT_FLAGS`) |

**Returns:** Empty string normally; JSON with-info if `SZ_WITH_INFO` is set.

---

### Reevaluation

#### Method: `reevaluate_entity`

```lua
engine:reevaluate_entity(entity_id, f) → string
```

Reevaluate an entity.

| Parameter | Type | Description |
|-----------|------|-------------|
| `entity_id` | `number` | Entity ID to reevaluate |
| `f` | `cdata` | Optional flags (default: `SZ_REEVALUATE_ENTITY_DEFAULT_FLAGS`) |

**Returns:** Empty string normally; JSON with-info if `SZ_WITH_INFO` is set.

#### Method: `reevaluate_record`

```lua
engine:reevaluate_record(data_source_code, record_id, f) → string
```

Reevaluate a record.

| Parameter | Type | Description |
|-----------|------|-------------|
| `data_source_code` | `string` | Data source name |
| `record_id` | `string` | Record identifier |
| `f` | `cdata` | Optional flags (default: `SZ_REEVALUATE_RECORD_DEFAULT_FLAGS`) |

**Returns:** Empty string normally; JSON with-info if `SZ_WITH_INFO` is set.

---

### Export

Export functions produce bulk entity reports. The workflow is:
1. Start an export (CSV or JSON) — returns an export handle
2. Call `fetch_next` in a loop until it returns an empty string
3. Call `close_export_report` to release the handle

#### Method: `export_csv_entity_report`

```lua
engine:export_csv_entity_report(csv_column_list, f) → handle
```

Start a CSV export. Returns an opaque export handle.

| Parameter | Type | Description |
|-----------|------|-------------|
| `csv_column_list` | `string` | Comma-separated list of column names |
| `f` | `cdata` | Optional flags (default: `SZ_EXPORT_DEFAULT_FLAGS`) |

#### Method: `export_json_entity_report`

```lua
engine:export_json_entity_report(f) → handle
```

Start a JSON export. Returns an opaque export handle.

| Parameter | Type | Description |
|-----------|------|-------------|
| `f` | `cdata` | Optional flags (default: `SZ_EXPORT_DEFAULT_FLAGS`) |

#### Method: `fetch_next`

```lua
engine:fetch_next(export_handle) → string
```

Fetch the next chunk from an active export. Empty string signals end.

#### Method: `close_export_report`

```lua
engine:close_export_report(export_handle)
```

Close an active export handle and release resources.

**Example:**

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

### Path Finding

#### Method: `find_path_by_entity_id`

```lua
engine:find_path_by_entity_id(start_entity_id, end_entity_id, max_degrees,
                               avoid_entity_ids, required_data_sources, f) → string
```

Find relationship path between two entities.

| Parameter | Type | Description |
|-----------|------|-------------|
| `start_entity_id` | `number` | Starting entity ID |
| `end_entity_id` | `number` | Ending entity ID |
| `max_degrees` | `number` | Maximum path length |
| `avoid_entity_ids` | `table/nil` | Optional entity IDs to avoid |
| `required_data_sources` | `table/nil` | Optional required data source codes |
| `f` | `cdata` | Optional flags (default: `SZ_FIND_PATH_DEFAULT_FLAGS`) |

#### Method: `find_path_by_record_id`

```lua
engine:find_path_by_record_id(start_ds, start_rid, end_ds, end_rid,
                               max_degrees, avoid_record_keys,
                               required_data_sources, f) → string
```

Find relationship path between records.

| Parameter | Type | Description |
|-----------|------|-------------|
| `start_ds` | `string` | Data source of start record |
| `start_rid` | `string` | Record ID of start record |
| `end_ds` | `string` | Data source of end record |
| `end_rid` | `string` | Record ID of end record |
| `max_degrees` | `number` | Maximum path length |
| `avoid_record_keys` | `table/nil` | Optional `{ds, rid}` pairs to avoid |
| `required_data_sources` | `table/nil` | Optional required data source codes |
| `f` | `cdata` | Optional flags (default: `SZ_FIND_PATH_DEFAULT_FLAGS`) |

---

### Network Finding

#### Method: `find_network_by_entity_id`

```lua
engine:find_network_by_entity_id(entity_ids, max_degrees,
                                  build_out_degrees, build_out_max_entities, f) → string
```

Find a network of related entities.

| Parameter | Type | Description |
|-----------|------|-------------|
| `entity_ids` | `table` | List of entity IDs |
| `max_degrees` | `number` | Maximum path length |
| `build_out_degrees` | `number` | Degrees to build out |
| `build_out_max_entities` | `number` | Max entities for build-out |
| `f` | `cdata` | Optional flags (default: `SZ_FIND_NETWORK_DEFAULT_FLAGS`) |

#### Method: `find_network_by_record_id`

```lua
engine:find_network_by_record_id(record_keys, max_degrees,
                                  build_out_degrees, build_out_max_entities, f) → string
```

Find a network of related entities by record ID.

| Parameter | Type | Description |
|-----------|------|-------------|
| `record_keys` | `table` | List of `{ds, rid}` pairs |
| `max_degrees` | `number` | Maximum path length |
| `build_out_degrees` | `number` | Degrees to build out |
| `build_out_max_entities` | `number` | Max entities for build-out |
| `f` | `cdata` | Optional flags (default: `SZ_FIND_NETWORK_DEFAULT_FLAGS`) |

---

### Interesting Entities

#### Method: `find_interesting_entities_by_entity_id`

```lua
engine:find_interesting_entities_by_entity_id(entity_id, f) → string
```

Find interesting entities related to a given entity.

#### Method: `find_interesting_entities_by_record_id`

```lua
engine:find_interesting_entities_by_record_id(data_source_code, record_id, f) → string
```

Find interesting entities related to a given record.

---

### Why / How Analysis

#### Method: `why_entities`

```lua
engine:why_entities(entity_id_1, entity_id_2, f) → string
```

Analyze why two entities resolved or did not resolve together.

#### Method: `why_records`

```lua
engine:why_records(ds_1, rid_1, ds_2, rid_2, f) → string
```

Analyze why two records resolved or did not resolve together.

#### Method: `why_record_in_entity`

```lua
engine:why_record_in_entity(data_source_code, record_id, f) → string
```

Analyze why a record is part of its entity.

#### Method: `why_search`

```lua
engine:why_search(attributes, entity_id, f, search_profile) → string
```

Analyze why a search matched an entity.

#### Method: `how_entity_by_entity_id`

```lua
engine:how_entity_by_entity_id(entity_id, f) → string
```

Get the step-by-step resolution history for an entity.

---

### Statistics / Config

#### Method: `get_stats`

```lua
engine:get_stats() → string
```

Get engine statistics as a JSON string.

#### Method: `get_active_config_id`

```lua
engine:get_active_config_id() → number
```

Get the active configuration ID.

---

## Config

In-memory configuration editing. All methods accept an `SzConfig` instance.

### Class: `SzConfig`

Created via `config_manager:create_config_from_config_id()`,
`config_manager:create_config_from_string()`, or
`config_manager:create_config_from_template()`.

### Method: `destroy`

```lua
config:destroy()
```

Close and release the config handle. Must be called when done editing.

### Method: `export_config`

```lua
config:export_config() → string
```

Export config to a JSON string.

### Method: `get_data_source_registry`

```lua
config:get_data_source_registry() → string
```

Get the data source registry as a JSON string.

### Method: `register_data_source`

```lua
config:register_data_source(data_source_code) → string
```

Register a new data source. Returns JSON response.

### Method: `unregister_data_source`

```lua
config:unregister_data_source(data_source_code) → string
```

Unregister a data source. Returns JSON response.

### Method: `verify_config_definition`

```lua
config:verify_config_definition() → string
```

Verify the config definition. Returns JSON response.

---

## Config Manager

Manages multiple named configurations in a persistent store.

### Class: `SzConfigManager`

Created via `factory:create_config_manager()`.

### Method: `create_config_from_config_id`

```lua
config_manager:create_config_from_config_id(config_id) → SzConfig
```

Retrieve a configuration by ID. Returns an `SzConfig` which must be
destroyed with `:destroy()`.

### Method: `create_config_from_string`

```lua
config_manager:create_config_from_string(config_definition) → SzConfig
```

Create a config from a JSON string.

### Method: `create_config_from_template`

```lua
config_manager:create_config_from_template() → SzConfig
```

Create a config from the built-in template.

### Method: `get_config_registry`

```lua
config_manager:get_config_registry() → string
```

List all configuration IDs as a JSON string.

### Method: `get_default_config_id`

```lua
config_manager:get_default_config_id() → number
```

Get the default configuration ID.

### Method: `register_config`

```lua
config_manager:register_config(config_definition, config_comment) → number
```

Register a new config from a JSON string. Returns the new config ID.

### Method: `replace_default_config_id`

```lua
config_manager:replace_default_config_id(current_default_config_id, new_default_config_id)
```

Atomically replace the default config ID. Fails if the current default has
changed since you read it (optimistic locking).

### Method: `set_default_config`

```lua
config_manager:set_default_config(config_definition, config_comment) → number
```

Register a config and set it as the default in one step. Returns the new
config ID.

### Method: `set_default_config_id`

```lua
config_manager:set_default_config_id(config_id)
```

Set the default config ID directly.

---

## Diagnostic

Diagnostic tools for engine troubleshooting and inspection.

### Class: `SzDiagnostic`

Created via `factory:create_diagnostic()`.

### Method: `check_repository_performance`

```lua
diagnostic:check_repository_performance(seconds_to_run) → string
```

Run a performance check for the given number of seconds. Returns a JSON
string with results.

### Method: `get_repository_info`

```lua
diagnostic:get_repository_info() → string
```

Get repository info as a JSON string.

### Method: `get_feature`

```lua
diagnostic:get_feature(feature_id) → string
```

Get feature information by feature ID. Returns a JSON string.

### Method: `purge_repository`

```lua
diagnostic:purge_repository()
```

Purge all data from the repository. **Destructive operation.**

---

## Errors

The SDK defines 14 error types for structured error handling. All are
table-based objects with these fields:

| Field | Description |
|-------|-------------|
| `message` | Error message from Senzing |
| `code` | Numeric error code |
| `error_type` | String name of the error class |

### Method: `is_a`

```lua
err:is_a(error_class) → boolean
```

Check if an error is of a given type (respects inheritance).

### Error Hierarchy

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

**Example:**

```lua
local ok, err = pcall(function()
    engine:add_record("UNKNOWN", "1", "{}")
end)
if not ok then
    if err:is_a(sz.errors.SzBadInputError) then
        print("Bad input: " .. tostring(err))
    elseif err:is_a(sz.errors.SzRetryableError) then
        print("Retryable: " .. tostring(err))
    else
        error(err, 0)  -- re-raise
    end
end
```

---

## Flags

Flags are 64-bit integer constants (`int64_t` cdata) that control function
behavior. Many methods accept an optional flags parameter. Combine flags
with `bit.bor()`:

```lua
local bit = require("bit")
local f = bit.bor(sz.flags.SZ_ENTITY_INCLUDE_ENTITY_NAME,
                  sz.flags.SZ_ENTITY_INCLUDE_RECORD_SUMMARY)
```

### Base

| Flag | Bit | Value | Description |
|------|-----|-------|-------------|
| `SZ_NO_FLAGS` | — | `0` | No flags set |

### Feature Inclusion

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_INCLUDE_FEATURE_SCORES` | 26 | Include feature scores in results |
| `SZ_INCLUDE_MATCH_KEY_DETAILS` | 34 | Include match key details |

### Export Flags

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_EXPORT_INCLUDE_MULTI_RECORD_ENTITIES` | 0 | Include multi-record entities |
| `SZ_EXPORT_INCLUDE_POSSIBLY_SAME` | 1 | Include possibly-same relationships |
| `SZ_EXPORT_INCLUDE_POSSIBLY_RELATED` | 2 | Include possibly-related relationships |
| `SZ_EXPORT_INCLUDE_NAME_ONLY` | 3 | Include name-only relationships |
| `SZ_EXPORT_INCLUDE_DISCLOSED` | 4 | Include disclosed relationships |
| `SZ_EXPORT_INCLUDE_SINGLE_RECORD_ENTITIES` | 5 | Include single-record entities |
| `SZ_EXPORT_INCLUDE_ALL_ENTITIES` | 0+5 | Multi + single record entities |
| `SZ_EXPORT_INCLUDE_ALL_HAVING_RELATIONSHIPS` | 1-4 | All relationship types |

### Entity Relation Flags

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_ENTITY_INCLUDE_POSSIBLY_SAME_RELATIONS` | 6 | Possibly-same relations |
| `SZ_ENTITY_INCLUDE_POSSIBLY_RELATED_RELATIONS` | 7 | Possibly-related relations |
| `SZ_ENTITY_INCLUDE_NAME_ONLY_RELATIONS` | 8 | Name-only relations |
| `SZ_ENTITY_INCLUDE_DISCLOSED_RELATIONS` | 9 | Disclosed relations |
| `SZ_ENTITY_INCLUDE_ALL_RELATIONS` | 6-9 | All relation types |

### Entity Feature Flags

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_ENTITY_INCLUDE_ALL_FEATURES` | 10 | Include all features |
| `SZ_ENTITY_INCLUDE_REPRESENTATIVE_FEATURES` | 11 | Include representative features only |

### Entity Info Flags

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_ENTITY_INCLUDE_ENTITY_NAME` | 12 | Entity name |
| `SZ_ENTITY_INCLUDE_RECORD_SUMMARY` | 13 | Record summary |
| `SZ_ENTITY_INCLUDE_RECORD_DATA` | 14 | Record data |
| `SZ_ENTITY_INCLUDE_RECORD_MATCHING_INFO` | 15 | Record matching info |
| `SZ_ENTITY_INCLUDE_RECORD_JSON_DATA` | 16 | Record JSON data |
| `SZ_ENTITY_INCLUDE_RECORD_FEATURES` | 18 | Record features |
| `SZ_ENTITY_INCLUDE_RECORD_UNMAPPED_DATA` | 31 | Unmapped record data |
| `SZ_ENTITY_INCLUDE_RECORD_TYPES` | 28 | Record types |
| `SZ_ENTITY_INCLUDE_RECORD_DATES` | 39 | Record dates |
| `SZ_ENTITY_INCLUDE_RECORD_FEATURE_DETAILS` | 35 | Feature details |
| `SZ_ENTITY_INCLUDE_RECORD_FEATURE_STATS` | 36 | Feature stats |

### Related Entity Flags

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_ENTITY_INCLUDE_RELATED_ENTITY_NAME` | 19 | Related entity name |
| `SZ_ENTITY_INCLUDE_RELATED_MATCHING_INFO` | 20 | Related matching info |
| `SZ_ENTITY_INCLUDE_RELATED_RECORD_SUMMARY` | 21 | Related record summary |
| `SZ_ENTITY_INCLUDE_RELATED_RECORD_TYPES` | 29 | Related record types |
| `SZ_ENTITY_INCLUDE_RELATED_RECORD_DATA` | 22 | Related record data |

### Path / Network Flags

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_FIND_PATH_STRICT_AVOID` | 25 | Strict avoidance in path finding |
| `SZ_FIND_PATH_INCLUDE_MATCHING_INFO` | 30 | Matching info in path results |
| `SZ_FIND_NETWORK_INCLUDE_MATCHING_INFO` | 33 | Matching info in network results |

### Search Flags

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_SEARCH_INCLUDE_STATS` | 27 | Include search statistics |
| `SZ_SEARCH_INCLUDE_RESOLVED` | 0 | Include resolved entities |
| `SZ_SEARCH_INCLUDE_POSSIBLY_SAME` | 1 | Include possibly-same |
| `SZ_SEARCH_INCLUDE_POSSIBLY_RELATED` | 2 | Include possibly-related |
| `SZ_SEARCH_INCLUDE_NAME_ONLY` | 3 | Include name-only |
| `SZ_SEARCH_INCLUDE_ALL_ENTITIES` | 0-3 | All entity types |
| `SZ_SEARCH_INCLUDE_ALL_CANDIDATES` | 32 | All candidates |
| `SZ_SEARCH_INCLUDE_REQUEST` | 37 | Include search request |
| `SZ_SEARCH_INCLUDE_REQUEST_DETAILS` | 38 | Include request details |

### Recommended Defaults

| Flag | Composition | Used by |
|------|-------------|---------|
| `SZ_RECORD_DEFAULT_FLAGS` | `RECORD_JSON_DATA` | `get_record` |
| `SZ_ENTITY_CORE_FLAGS` | Representative features + name + summary + data + matching | Core entity fields |
| `SZ_ENTITY_DEFAULT_FLAGS` | Core + all relations + related info | `get_entity_by_*` |
| `SZ_ENTITY_BRIEF_DEFAULT_FLAGS` | Matching info + relations | Brief entity queries |
| `SZ_EXPORT_DEFAULT_FLAGS` | All entities + entity defaults | `export_*_entity_report` |
| `SZ_FIND_PATH_DEFAULT_FLAGS` | Matching info + name + summary | `find_path_by_*` |
| `SZ_FIND_NETWORK_DEFAULT_FLAGS` | Matching info + name + summary | `find_network_by_*` |
| `SZ_WHY_ENTITIES_DEFAULT_FLAGS` | Feature scores | `why_entities` |
| `SZ_WHY_RECORDS_DEFAULT_FLAGS` | Feature scores | `why_records` |
| `SZ_WHY_RECORD_IN_ENTITY_DEFAULT_FLAGS` | Feature scores | `why_record_in_entity` |
| `SZ_WHY_SEARCH_DEFAULT_FLAGS` | Feature scores + request details + stats | `why_search` |
| `SZ_HOW_ENTITY_DEFAULT_FLAGS` | Feature scores | `how_entity_by_entity_id` |
| `SZ_VIRTUAL_ENTITY_DEFAULT_FLAGS` | Entity core flags | `get_virtual_entity_by_record_id` |
| `SZ_ADD_RECORD_DEFAULT_FLAGS` | No flags | `add_record` |
| `SZ_DELETE_RECORD_DEFAULT_FLAGS` | No flags | `delete_record` |
| `SZ_RECORD_PREVIEW_DEFAULT_FLAGS` | Feature details | `get_record_preview` |
| `SZ_REDO_DEFAULT_FLAGS` | No flags | `process_redo_record` |
| `SZ_REEVALUATE_RECORD_DEFAULT_FLAGS` | No flags | `reevaluate_record` |
| `SZ_REEVALUATE_ENTITY_DEFAULT_FLAGS` | No flags | `reevaluate_entity` |
| `SZ_FIND_INTERESTING_ENTITIES_DEFAULT_FLAGS` | No flags | `find_interesting_entities_by_*` |
| `SZ_SEARCH_BY_ATTRIBUTES_ALL` | All entities + features + scores + stats | Full search |
| `SZ_SEARCH_BY_ATTRIBUTES_STRONG` | Resolved + possibly-same + features + scores | Strong search |
| `SZ_SEARCH_BY_ATTRIBUTES_MINIMAL_ALL` | All entities + stats | Minimal search |
| `SZ_SEARCH_BY_ATTRIBUTES_MINIMAL_STRONG` | Resolved + possibly-same + stats | Minimal strong |
| `SZ_SEARCH_BY_ATTRIBUTES_DEFAULT_FLAGS` | = `SZ_SEARCH_BY_ATTRIBUTES_ALL` | `search_by_attributes` |

### With-Info Flag

| Flag | Bit | Description |
|------|-----|-------------|
| `SZ_WITH_INFO` | 62 | Request additional info from mutating operations |

This is an SDK-only flag — it is stripped before passing to the C library.
When set, `add_record`, `delete_record`, `reevaluate_*`, and
`process_redo_record` return JSON resolution info instead of empty strings.

**Example:**

```lua
local bit = require("bit")
local info = engine:add_record("CUSTOMERS", "123",
    '{"NAME":"Smith"}',
    bit.bor(sz.flags.SZ_ADD_RECORD_DEFAULT_FLAGS, sz.flags.SZ_WITH_INFO))
print("Resolution info: " .. info)
```

---

## Constants

Sentinel constants for self-documenting default parameters.

### Integer Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `SZ_WITHOUT_INFO` | `0` | Explicit no-info flag value |
| `SZ_INITIALIZE_WITH_DEFAULT_CONFIGURATION` | `0` | Use default config |
| `SZ_NO_LOGGING` | `0` | Disable verbose logging |
| `SZ_VERBOSE_LOGGING` | `1` | Enable verbose logging |

### String Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `SZ_NO_ATTRIBUTES` | `""` | Empty attributes (no search attributes) |
| `SZ_NO_AVOIDANCES` | `""` | Empty avoidance list |
| `SZ_NO_SEARCH_PROFILE` | `""` | Default search profile |
| `SZ_NO_FLAGS` | `""` | Empty flags string |

---

Generated from the sz-sdk-lua SDK v0.1.0.
