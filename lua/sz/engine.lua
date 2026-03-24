--- SzEngine -- Entity resolution operations.
--
-- The main Senzing engine component providing record management, entity
-- retrieval, search, redo processing, path/network finding, why/how
-- analysis, export, and statistics.
--
-- For mutating operations (`add_record`, `delete_record`, `reevaluate_*`,
-- `process_redo_record`), pass `SZ_WITH_INFO` in the flags to receive
-- a JSON info response describing affected entities.
--
-- @classmod SzEngine
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local bit = require("bit")
local C = require("sz.bindings")
local helpers = require("sz.helpers")
local flags = require("sz.flags")

local SzEngine = {}
SzEngine.__index = SzEngine

-- Per-component exception function bindings
local get_exc_fn   = C.Sz_getLastException
local clear_exc_fn = C.Sz_clearLastException
local get_code_fn  = C.Sz_getLastExceptionCode

-- Mask for removing SDK-specific flags (SZ_WITH_INFO) before passing to C
local function strip_sdk_flags(f)
    return bit.band(f, bit.bnot(flags.SZ_WITH_INFO))
end

--- Dispatch a mutating operation based on the SZ_WITH_INFO flag.
-- info_fn() must return a SzStringResult; plain_fn() must return a return code.
-- @param f cdata The flags to inspect
-- @param info_fn function Thunk returning a SzStringResult (WITH_INFO path)
-- @param plain_fn function Thunk returning a return code (standard path)
-- @return string JSON info if WITH_INFO was set, empty string otherwise
local function call_with_info(f, info_fn, plain_fn)
    if bit.band(f, flags.SZ_WITH_INFO) ~= 0LL then
        local result = info_fn()
        return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    else
        local rc = plain_fn()
        helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
        return ""
    end
end

---------------------------------------------------------------------------
-- Constructor
---------------------------------------------------------------------------

--- Create a new SzEngine instance.
-- The instance must be initialized before use.
-- @return SzEngine A new uninitialized engine instance
function SzEngine.new()
    return setmetatable({ _destroyed = false }, SzEngine)
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

--- Initialize the engine component.
-- @param instance_name string The instance name for this component
-- @param settings string The Senzing engine configuration JSON
-- @param config_id number Optional config ID (default 0 for default config)
-- @param verbose_logging number Optional logging level (default 0)
-- @raise SzError on failure
function SzEngine:initialize(instance_name, settings, config_id, verbose_logging)
    config_id = config_id or 0
    verbose_logging = verbose_logging or 0
    local rc
    if config_id == 0 then
        rc = C.Sz_init(instance_name, settings, verbose_logging)
    else
        rc = C.Sz_initWithConfigID(instance_name, settings, config_id, verbose_logging)
    end
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Destroy the engine component and release resources.
-- Safe to call multiple times (idempotent).
function SzEngine:destroy()
    if not self._destroyed then
        C.Sz_destroy()
        self._destroyed = true
    end
end

--- Pre-initialize internal engine resources.
-- @raise SzError on failure
function SzEngine:prime_engine()
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local rc = C.Sz_primeEngine()
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Reinitialize the engine with a new config ID.
-- @param config_id number The new configuration ID
-- @raise SzError on failure
function SzEngine:reinitialize(config_id)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local rc = C.Sz_reinit(config_id)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Record operations
---------------------------------------------------------------------------

--- Add a record to the repository.
-- @param data_source_code string The data source code (e.g., "CUSTOMERS")
-- @param record_id string The record identifier
-- @param record_definition string The record JSON data
-- @param f cdata Optional flags (default `SZ_ADD_RECORD_DEFAULT_FLAGS`).
--   Pass `SZ_WITH_INFO` to receive entity info JSON.
-- @return string Empty string, or JSON info if `SZ_WITH_INFO` was set
-- @raise SzError on failure
function SzEngine:add_record(data_source_code, record_id, record_definition, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_ADD_RECORD_DEFAULT_FLAGS
    return call_with_info(f,
        function() return C.Sz_addRecordWithInfo_helper(
            data_source_code, record_id, record_definition, strip_sdk_flags(f)) end,
        function() return C.Sz_addRecord(
            data_source_code, record_id, record_definition) end)
end

--- Delete a record from the repository.
-- @param data_source_code string The data source code
-- @param record_id string The record identifier
-- @param f cdata Optional flags (default `SZ_DELETE_RECORD_DEFAULT_FLAGS`).
--   Pass `SZ_WITH_INFO` to receive entity info JSON.
-- @return string Empty string, or JSON info if `SZ_WITH_INFO` was set
-- @raise SzError on failure
function SzEngine:delete_record(data_source_code, record_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_DELETE_RECORD_DEFAULT_FLAGS
    return call_with_info(f,
        function() return C.Sz_deleteRecordWithInfo_helper(
            data_source_code, record_id, strip_sdk_flags(f)) end,
        function() return C.Sz_deleteRecord(
            data_source_code, record_id) end)
end

---------------------------------------------------------------------------
-- Entity retrieval
---------------------------------------------------------------------------

--- Get an entity by its entity ID.
-- @param entity_id number The entity ID
-- @param f cdata Optional flags (default `SZ_ENTITY_DEFAULT_FLAGS`)
-- @return string JSON containing the entity data
-- @raise SzError on failure
function SzEngine:get_entity_by_entity_id(entity_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_ENTITY_DEFAULT_FLAGS
    local result = C.Sz_getEntityByEntityID_V2_helper(entity_id, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get an entity by a record's data source and record ID.
-- @param data_source_code string The data source code
-- @param record_id string The record identifier
-- @param f cdata Optional flags (default `SZ_ENTITY_DEFAULT_FLAGS`)
-- @return string JSON containing the entity data
-- @raise SzError on failure
function SzEngine:get_entity_by_record_id(data_source_code, record_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_ENTITY_DEFAULT_FLAGS
    local result = C.Sz_getEntityByRecordID_V2_helper(data_source_code, record_id, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get a single record by data source and record ID.
-- @param data_source_code string The data source code
-- @param record_id string The record identifier
-- @param f cdata Optional flags (default `SZ_RECORD_DEFAULT_FLAGS`)
-- @return string JSON containing the record data
-- @raise SzError on failure
function SzEngine:get_record(data_source_code, record_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_RECORD_DEFAULT_FLAGS
    local result = C.Sz_getRecord_V2_helper(data_source_code, record_id, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Preview how a record would resolve without adding it.
-- @param record_definition string The record JSON data
-- @param f cdata Optional flags (default `SZ_RECORD_PREVIEW_DEFAULT_FLAGS`)
-- @return string JSON containing the preview result
-- @raise SzError on failure
function SzEngine:get_record_preview(record_definition, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_RECORD_PREVIEW_DEFAULT_FLAGS
    local result = C.Sz_getRecordPreview_helper(record_definition, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get the next redo record from the redo queue.
-- @return string JSON redo record, or empty string if queue is empty
-- @raise SzError on failure
function SzEngine:get_redo_record()
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local result = C.Sz_getRedoRecord_helper()
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get a virtual entity composed of the given records.
-- @param record_keys table A list of `{data_source_code, record_id}` pairs
-- @param f cdata Optional flags (default `SZ_VIRTUAL_ENTITY_DEFAULT_FLAGS`)
-- @return string JSON containing the virtual entity data
-- @raise SzError on failure
function SzEngine:get_virtual_entity_by_record_id(record_keys, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_VIRTUAL_ENTITY_DEFAULT_FLAGS
    local result = C.Sz_getVirtualEntityByRecordID_V2_helper(
        helpers.build_records_json(record_keys), f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Search
---------------------------------------------------------------------------

--- Search for entities matching the given attributes.
-- @param attributes string JSON attributes to search for
-- @param f cdata Optional flags (default `SZ_SEARCH_BY_ATTRIBUTES_DEFAULT_FLAGS`)
-- @param search_profile string Optional search profile name (default "")
-- @return string JSON containing search results
-- @raise SzError on failure
function SzEngine:search_by_attributes(attributes, f, search_profile)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_SEARCH_BY_ATTRIBUTES_DEFAULT_FLAGS
    search_profile = search_profile or ""
    local result = C.Sz_searchByAttributes_V3_helper(attributes, search_profile, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Redo queue
---------------------------------------------------------------------------

--- Count the number of records in the redo queue.
-- @return number The count of redo records
-- @raise SzError on failure
function SzEngine:count_redo_records()
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local result = tonumber(C.Sz_countRedoRecords())
    if result < 0 then
        helpers.check_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    end
    return result
end

--- Process a redo record.
-- @param redo_record string The redo record JSON (from `get_redo_record`)
-- @param f cdata Optional flags (default `SZ_REDO_DEFAULT_FLAGS`).
--   Pass `SZ_WITH_INFO` to receive entity info JSON.
-- @return string Empty string, or JSON info if `SZ_WITH_INFO` was set
-- @raise SzError on failure
function SzEngine:process_redo_record(redo_record, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_REDO_DEFAULT_FLAGS
    return call_with_info(f,
        function() return C.Sz_processRedoRecordWithInfo_helper(redo_record) end,
        function() return C.Sz_processRedoRecord(redo_record) end)
end

---------------------------------------------------------------------------
-- Reevaluation
---------------------------------------------------------------------------

--- Reevaluate an entity.
-- @param entity_id number The entity ID to reevaluate
-- @param f cdata Optional flags (default `SZ_REEVALUATE_ENTITY_DEFAULT_FLAGS`).
--   Pass `SZ_WITH_INFO` to receive entity info JSON.
-- @return string Empty string, or JSON info if `SZ_WITH_INFO` was set
-- @raise SzError on failure
function SzEngine:reevaluate_entity(entity_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_REEVALUATE_ENTITY_DEFAULT_FLAGS
    local sf = strip_sdk_flags(f)
    return call_with_info(f,
        function() return C.Sz_reevaluateEntityWithInfo_helper(entity_id, sf) end,
        function() return C.Sz_reevaluateEntity(entity_id, sf) end)
end

--- Reevaluate a specific record.
-- @param data_source_code string The data source code
-- @param record_id string The record identifier
-- @param f cdata Optional flags (default `SZ_REEVALUATE_RECORD_DEFAULT_FLAGS`).
--   Pass `SZ_WITH_INFO` to receive entity info JSON.
-- @return string Empty string, or JSON info if `SZ_WITH_INFO` was set
-- @raise SzError on failure
function SzEngine:reevaluate_record(data_source_code, record_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_REEVALUATE_RECORD_DEFAULT_FLAGS
    local sf = strip_sdk_flags(f)
    return call_with_info(f,
        function() return C.Sz_reevaluateRecordWithInfo_helper(
            data_source_code, record_id, sf) end,
        function() return C.Sz_reevaluateRecord(
            data_source_code, record_id, sf) end)
end

---------------------------------------------------------------------------
-- Export
---------------------------------------------------------------------------

--- Begin a CSV entity report export.
-- @param csv_column_list string Comma-separated list of column names
-- @param f cdata Optional flags (default `SZ_EXPORT_DEFAULT_FLAGS`)
-- @return cdata Export handle for use with `fetch_next` and `close_export_report`
-- @raise SzError on failure
function SzEngine:export_csv_entity_report(csv_column_list, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_EXPORT_DEFAULT_FLAGS
    local result = C.Sz_exportCSVEntityReport_helper(csv_column_list, f)
    return helpers.with_handle_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Begin a JSON entity report export.
-- @param f cdata Optional flags (default `SZ_EXPORT_DEFAULT_FLAGS`)
-- @return cdata Export handle for use with `fetch_next` and `close_export_report`
-- @raise SzError on failure
function SzEngine:export_json_entity_report(f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_EXPORT_DEFAULT_FLAGS
    local result = C.Sz_exportJSONEntityReport_helper(f)
    return helpers.with_handle_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Fetch the next chunk from an export.
-- @param export_handle cdata The export handle from `export_*_entity_report`
-- @return string The next chunk of data, or empty string when done
-- @raise SzError on failure
function SzEngine:fetch_next(export_handle)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local result = C.Sz_fetchNext_helper(export_handle)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Close an export report and release the handle.
-- @param export_handle cdata The export handle to close
-- @raise SzError on failure
function SzEngine:close_export_report(export_handle)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local rc = C.Sz_closeExportReport_helper(export_handle)
    helpers.check_result(tonumber(rc), get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Path finding
---------------------------------------------------------------------------

--- Find a path between two entities by entity ID.
-- @param start_entity_id number The starting entity ID
-- @param end_entity_id number The ending entity ID
-- @param max_degrees number The maximum number of degrees to search
-- @param avoid_entity_ids table Optional list of entity IDs to avoid
-- @param required_data_sources table Optional list of required data source codes
-- @param f cdata Optional flags (default `SZ_FIND_PATH_DEFAULT_FLAGS`)
-- @return string JSON containing the path result
-- @raise SzError on failure
function SzEngine:find_path_by_entity_id(start_entity_id, end_entity_id, max_degrees,
                                          avoid_entity_ids, required_data_sources, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_FIND_PATH_DEFAULT_FLAGS
    if required_data_sources then
        local result = C.Sz_findPathByEntityIDIncludingSource_V2_helper(
            start_entity_id, end_entity_id, max_degrees,
            helpers.build_entities_json(avoid_entity_ids),
            helpers.build_data_sources_json(required_data_sources), f)
        return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    elseif avoid_entity_ids then
        local result = C.Sz_findPathByEntityIDWithAvoids_V2_helper(
            start_entity_id, end_entity_id, max_degrees,
            helpers.build_entities_json(avoid_entity_ids), f)
        return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    else
        local result = C.Sz_findPathByEntityID_V2_helper(
            start_entity_id, end_entity_id, max_degrees, f)
        return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    end
end

--- Find a path between two entities by record ID.
-- @param start_data_source_code string The starting data source code
-- @param start_record_id string The starting record ID
-- @param end_data_source_code string The ending data source code
-- @param end_record_id string The ending record ID
-- @param max_degrees number The maximum number of degrees to search
-- @param avoid_record_keys table Optional list of `{data_source, record_id}` pairs to avoid
-- @param required_data_sources table Optional list of required data source codes
-- @param f cdata Optional flags (default `SZ_FIND_PATH_DEFAULT_FLAGS`)
-- @return string JSON containing the path result
-- @raise SzError on failure
function SzEngine:find_path_by_record_id(start_data_source_code, start_record_id,
                                          end_data_source_code, end_record_id,
                                          max_degrees,
                                          avoid_record_keys, required_data_sources, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_FIND_PATH_DEFAULT_FLAGS
    if required_data_sources then
        local result = C.Sz_findPathByRecordIDIncludingSource_V2_helper(
            start_data_source_code, start_record_id,
            end_data_source_code, end_record_id,
            max_degrees,
            helpers.build_records_json(avoid_record_keys),
            helpers.build_data_sources_json(required_data_sources), f)
        return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    elseif avoid_record_keys then
        local result = C.Sz_findPathByRecordIDWithAvoids_V2_helper(
            start_data_source_code, start_record_id,
            end_data_source_code, end_record_id,
            max_degrees,
            helpers.build_records_json(avoid_record_keys), f)
        return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    else
        local result = C.Sz_findPathByRecordID_V2_helper(
            start_data_source_code, start_record_id,
            end_data_source_code, end_record_id,
            max_degrees, f)
        return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
    end
end

---------------------------------------------------------------------------
-- Network finding
---------------------------------------------------------------------------

--- Find a network of entities by entity ID.
-- @param entity_ids table A list of entity IDs to include in the network
-- @param max_degrees number The maximum path length between entities
-- @param build_out_degrees number How many degrees to build out from found paths
-- @param build_out_max_entities number Maximum entities for build-out
-- @param f cdata Optional flags (default `SZ_FIND_NETWORK_DEFAULT_FLAGS`)
-- @return string JSON containing the network result
-- @raise SzError on failure
function SzEngine:find_network_by_entity_id(entity_ids, max_degrees,
                                             build_out_degrees, build_out_max_entities, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_FIND_NETWORK_DEFAULT_FLAGS
    local result = C.Sz_findNetworkByEntityID_V2_helper(
        helpers.build_entities_json(entity_ids),
        max_degrees, build_out_degrees, build_out_max_entities, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Find a network of entities by record ID.
-- @param record_keys table A list of `{data_source_code, record_id}` pairs
-- @param max_degrees number The maximum path length between entities
-- @param build_out_degrees number How many degrees to build out from found paths
-- @param build_out_max_entities number Maximum entities for build-out
-- @param f cdata Optional flags (default `SZ_FIND_NETWORK_DEFAULT_FLAGS`)
-- @return string JSON containing the network result
-- @raise SzError on failure
function SzEngine:find_network_by_record_id(record_keys, max_degrees,
                                             build_out_degrees, build_out_max_entities, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_FIND_NETWORK_DEFAULT_FLAGS
    local result = C.Sz_findNetworkByRecordID_V2_helper(
        helpers.build_records_json(record_keys),
        max_degrees, build_out_degrees, build_out_max_entities, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Interesting entities
---------------------------------------------------------------------------

--- Find interesting entities related to a given entity.
-- @param entity_id number The entity ID
-- @param f cdata Optional flags (default `SZ_FIND_INTERESTING_ENTITIES_DEFAULT_FLAGS`)
-- @return string JSON containing interesting entities
-- @raise SzError on failure
function SzEngine:find_interesting_entities_by_entity_id(entity_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_FIND_INTERESTING_ENTITIES_DEFAULT_FLAGS
    local result = C.Sz_findInterestingEntitiesByEntityID_helper(entity_id, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Find interesting entities related to a given record.
-- @param data_source_code string The data source code
-- @param record_id string The record identifier
-- @param f cdata Optional flags (default `SZ_FIND_INTERESTING_ENTITIES_DEFAULT_FLAGS`)
-- @return string JSON containing interesting entities
-- @raise SzError on failure
function SzEngine:find_interesting_entities_by_record_id(data_source_code, record_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_FIND_INTERESTING_ENTITIES_DEFAULT_FLAGS
    local result = C.Sz_findInterestingEntitiesByRecordID_helper(data_source_code, record_id, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Why / How analysis
---------------------------------------------------------------------------

--- Explain why two entities resolved or did not resolve together.
-- @param entity_id_1 number The first entity ID
-- @param entity_id_2 number The second entity ID
-- @param f cdata Optional flags (default `SZ_WHY_ENTITIES_DEFAULT_FLAGS`)
-- @return string JSON containing the why analysis
-- @raise SzError on failure
function SzEngine:why_entities(entity_id_1, entity_id_2, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_WHY_ENTITIES_DEFAULT_FLAGS
    local result = C.Sz_whyEntities_V2_helper(entity_id_1, entity_id_2, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Explain why two records resolved or did not resolve together.
-- @param data_source_code_1 string The first data source code
-- @param record_id_1 string The first record ID
-- @param data_source_code_2 string The second data source code
-- @param record_id_2 string The second record ID
-- @param f cdata Optional flags (default `SZ_WHY_RECORDS_DEFAULT_FLAGS`)
-- @return string JSON containing the why analysis
-- @raise SzError on failure
function SzEngine:why_records(data_source_code_1, record_id_1,
                               data_source_code_2, record_id_2, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_WHY_RECORDS_DEFAULT_FLAGS
    local result = C.Sz_whyRecords_V2_helper(
        data_source_code_1, record_id_1,
        data_source_code_2, record_id_2, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Explain why a record belongs to its entity.
-- @param data_source_code string The data source code
-- @param record_id string The record identifier
-- @param f cdata Optional flags (default `SZ_WHY_RECORD_IN_ENTITY_DEFAULT_FLAGS`)
-- @return string JSON containing the why analysis
-- @raise SzError on failure
function SzEngine:why_record_in_entity(data_source_code, record_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_WHY_RECORD_IN_ENTITY_DEFAULT_FLAGS
    local result = C.Sz_whyRecordInEntity_V2_helper(data_source_code, record_id, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Explain why a search matched an entity.
-- @param attributes string The search attributes JSON
-- @param entity_id number The entity ID that was matched
-- @param f cdata Optional flags (default `SZ_WHY_SEARCH_DEFAULT_FLAGS`)
-- @param search_profile string Optional search profile name (default "")
-- @return string JSON containing the why analysis
-- @raise SzError on failure
function SzEngine:why_search(attributes, entity_id, f, search_profile)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_WHY_SEARCH_DEFAULT_FLAGS
    search_profile = search_profile or ""
    local result = C.Sz_whySearch_V2_helper(attributes, entity_id, search_profile, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Explain how an entity was constructed from its records.
-- @param entity_id number The entity ID
-- @param f cdata Optional flags (default `SZ_HOW_ENTITY_DEFAULT_FLAGS`)
-- @return string JSON containing the how analysis
-- @raise SzError on failure
function SzEngine:how_entity_by_entity_id(entity_id, f)
    helpers.check_not_destroyed(self._destroyed, "Engine")
    f = f or flags.SZ_HOW_ENTITY_DEFAULT_FLAGS
    local result = C.Sz_howEntityByEntityID_V2_helper(entity_id, f)
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

---------------------------------------------------------------------------
-- Statistics / Config
---------------------------------------------------------------------------

--- Get the active configuration ID.
-- @return number The active config ID
-- @raise SzError on failure
function SzEngine:get_active_config_id()
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local result = C.Sz_getActiveConfigID_helper()
    return helpers.with_int64_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

--- Get engine workload statistics as a JSON string.
-- @return string JSON containing engine statistics
-- @raise SzError on failure
function SzEngine:get_stats()
    helpers.check_not_destroyed(self._destroyed, "Engine")
    local result = C.Sz_stats_helper()
    return helpers.with_string_result(result, get_exc_fn, clear_exc_fn, get_code_fn)
end

return SzEngine
