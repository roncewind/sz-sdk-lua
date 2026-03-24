--- Raw LuaJIT FFI declarations for libSz.so.
--
-- This module declares all C types and functions from the Senzing C API
-- using LuaJIT's FFI. It is not intended for direct use; higher-level
-- modules (`sz.engine`, `sz.product`, etc.) wrap these bindings with
-- idiomatic Lua interfaces.
--
-- @module sz.bindings
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local ffi = require("ffi")

---------------------------------------------------------------------------
-- C type declarations
---------------------------------------------------------------------------

ffi.cdef[[
// Result structs returned by helper functions
typedef struct {
    const char* response;
    int64_t     return_code;
} SzStringResult;

typedef struct {
    int64_t response;
    int64_t return_code;
} SzInt64Result;

typedef struct {
    uintptr_t response;
    int64_t   return_code;
} SzHandleResult;

// Memory management
void SzHelper_free(void* ptr);

// -----------------------------------------------------------------------
// SzProduct
// -----------------------------------------------------------------------
int64_t     SzProduct_init(const char* instance_name, const char* settings, int64_t verbose_logging);
int64_t     SzProduct_destroy(void);
const char* SzProduct_getLicense(void);
const char* SzProduct_getVersion(void);
int64_t     SzProduct_getLastException(char* buf, size_t buf_size);
void        SzProduct_clearLastException(void);
int64_t     SzProduct_getLastExceptionCode(void);

// -----------------------------------------------------------------------
// Sz (Engine)
// -----------------------------------------------------------------------

// Lifecycle
int64_t Sz_init(const char* instance_name, const char* settings, int64_t verbose_logging);
int64_t Sz_initWithConfigID(const char* instance_name, const char* settings, int64_t config_id, int64_t verbose_logging);
int64_t Sz_destroy(void);
int64_t Sz_primeEngine(void);
int64_t Sz_reinit(int64_t config_id);

// Exception handling
int64_t Sz_getLastException(char* buf, size_t buf_size);
void    Sz_clearLastException(void);
int64_t Sz_getLastExceptionCode(void);

// Record operations
int64_t        Sz_addRecord(const char* data_source_code, const char* record_id, const char* json_data);
SzStringResult Sz_addRecordWithInfo_helper(const char* data_source_code, const char* record_id, const char* json_data, int64_t flags);
int64_t        Sz_deleteRecord(const char* data_source_code, const char* record_id);
SzStringResult Sz_deleteRecordWithInfo_helper(const char* data_source_code, const char* record_id, int64_t flags);

// Entity retrieval
SzStringResult Sz_getEntityByEntityID_V2_helper(int64_t entity_id, int64_t flags);
SzStringResult Sz_getEntityByRecordID_V2_helper(const char* data_source_code, const char* record_id, int64_t flags);
SzStringResult Sz_getRecord_V2_helper(const char* data_source_code, const char* record_id, int64_t flags);
SzStringResult Sz_getRecordPreview_helper(const char* json_data, int64_t flags);
SzStringResult Sz_getRedoRecord_helper(void);
SzStringResult Sz_getVirtualEntityByRecordID_V2_helper(const char* record_list, int64_t flags);

// Search
SzStringResult Sz_searchByAttributes_V3_helper(const char* json_data, const char* profile, int64_t flags);

// Redo queue
int64_t        Sz_countRedoRecords(void);
int64_t        Sz_processRedoRecord(const char* json_data);
SzStringResult Sz_processRedoRecordWithInfo_helper(const char* json_data);

// Reevaluation
int64_t        Sz_reevaluateEntity(int64_t entity_id, int64_t flags);
SzStringResult Sz_reevaluateEntityWithInfo_helper(int64_t entity_id, int64_t flags);
int64_t        Sz_reevaluateRecord(const char* data_source_code, const char* record_id, int64_t flags);
SzStringResult Sz_reevaluateRecordWithInfo_helper(const char* data_source_code, const char* record_id, int64_t flags);

// Export
SzHandleResult Sz_exportCSVEntityReport_helper(const char* csv_column_list, int64_t flags);
SzHandleResult Sz_exportJSONEntityReport_helper(int64_t flags);
SzStringResult Sz_fetchNext_helper(uintptr_t export_handle);
int64_t        Sz_closeExportReport_helper(uintptr_t export_handle);

// Path finding
SzStringResult Sz_findPathByEntityID_V2_helper(int64_t entity_id_1, int64_t entity_id_2, int64_t max_degree, int64_t flags);
SzStringResult Sz_findPathByEntityIDWithAvoids_V2_helper(int64_t entity_id_1, int64_t entity_id_2, int64_t max_degree, const char* avoided_entities, int64_t flags);
SzStringResult Sz_findPathByEntityIDIncludingSource_V2_helper(int64_t entity_id_1, int64_t entity_id_2, int64_t max_degree, const char* avoided_entities, const char* required_dsrcs, int64_t flags);
SzStringResult Sz_findPathByRecordID_V2_helper(const char* data_source_code_1, const char* record_id_1, const char* data_source_code_2, const char* record_id_2, int64_t max_degree, int64_t flags);
SzStringResult Sz_findPathByRecordIDWithAvoids_V2_helper(const char* data_source_code_1, const char* record_id_1, const char* data_source_code_2, const char* record_id_2, int64_t max_degree, const char* avoided_records, int64_t flags);
SzStringResult Sz_findPathByRecordIDIncludingSource_V2_helper(const char* data_source_code_1, const char* record_id_1, const char* data_source_code_2, const char* record_id_2, int64_t max_degree, const char* avoided_records, const char* required_dsrcs, int64_t flags);

// Network finding
SzStringResult Sz_findNetworkByEntityID_V2_helper(const char* entity_list, int64_t max_degree, int64_t build_out_degree, int64_t max_entities, int64_t flags);
SzStringResult Sz_findNetworkByRecordID_V2_helper(const char* record_list, int64_t max_degree, int64_t build_out_degree, int64_t max_entities, int64_t flags);

// Interesting entities
SzStringResult Sz_findInterestingEntitiesByEntityID_helper(int64_t entity_id, int64_t flags);
SzStringResult Sz_findInterestingEntitiesByRecordID_helper(const char* data_source_code, const char* record_id, int64_t flags);

// Why / How analysis
SzStringResult Sz_whyEntities_V2_helper(int64_t entity_id_1, int64_t entity_id_2, int64_t flags);
SzStringResult Sz_whyRecords_V2_helper(const char* data_source_code_1, const char* record_id_1, const char* data_source_code_2, const char* record_id_2, int64_t flags);
SzStringResult Sz_whyRecordInEntity_V2_helper(const char* data_source_code, const char* record_id, int64_t flags);
SzStringResult Sz_whySearch_V2_helper(const char* json_data, int64_t entity_id, const char* search_profile, int64_t flags);
SzStringResult Sz_howEntityByEntityID_V2_helper(int64_t entity_id, int64_t flags);

// Statistics / Config
SzInt64Result  Sz_getActiveConfigID_helper(void);
SzStringResult Sz_stats_helper(void);

// -----------------------------------------------------------------------
// SzConfig
// -----------------------------------------------------------------------
int64_t        SzConfig_init(const char* instance_name, const char* settings, int64_t verbose_logging);
int64_t        SzConfig_destroy(void);
SzHandleResult SzConfig_create_helper(void);
SzHandleResult SzConfig_load_helper(const char* input_json);
SzStringResult SzConfig_export_helper(uintptr_t config_handle);
int64_t        SzConfig_close_helper(uintptr_t config_handle);
SzStringResult SzConfig_getDataSourceRegistry_helper(uintptr_t config_handle);
SzStringResult SzConfig_registerDataSource_helper(uintptr_t config_handle, const char* input_json);
int64_t        SzConfig_unregisterDataSource_helper(uintptr_t config_handle, const char* input_json);
int64_t        SzConfig_getLastException(char* buf, size_t buf_size);
void           SzConfig_clearLastException(void);
int64_t        SzConfig_getLastExceptionCode(void);

// -----------------------------------------------------------------------
// SzConfigMgr (Config Manager)
// -----------------------------------------------------------------------
int64_t        SzConfigMgr_init(const char* instance_name, const char* settings, int64_t verbose_logging);
int64_t        SzConfigMgr_destroy(void);
SzInt64Result  SzConfigMgr_registerConfig_helper(const char* config_str, const char* config_comments);
SzStringResult SzConfigMgr_getConfig_helper(int64_t config_id);
SzStringResult SzConfigMgr_getConfigRegistry_helper(void);
SzInt64Result  SzConfigMgr_getDefaultConfigID_helper(void);
int64_t        SzConfigMgr_setDefaultConfigID(int64_t config_id);
int64_t        SzConfigMgr_replaceDefaultConfigID(int64_t current_default_config_id, int64_t new_default_config_id);
int64_t        SzConfigMgr_getLastException(char* buf, size_t buf_size);
void           SzConfigMgr_clearLastException(void);
int64_t        SzConfigMgr_getLastExceptionCode(void);

// -----------------------------------------------------------------------
// SzDiagnostic
// -----------------------------------------------------------------------
int64_t        SzDiagnostic_init(const char* instance_name, const char* settings, int64_t verbose_logging);
int64_t        SzDiagnostic_initWithConfigID(const char* instance_name, const char* settings, int64_t config_id, int64_t verbose_logging);
int64_t        SzDiagnostic_destroy(void);
int64_t        SzDiagnostic_reinit(int64_t config_id);
int64_t        SzDiagnostic_purgeRepository(void);
SzStringResult SzDiagnostic_checkRepositoryPerformance_helper(int64_t seconds_to_run);
SzStringResult SzDiagnostic_getRepositoryInfo_helper(void);
SzStringResult SzDiagnostic_getFeature_helper(int64_t lib_feat_id);
int64_t        SzDiagnostic_getLastException(char* buf, size_t buf_size);
void           SzDiagnostic_clearLastException(void);
int64_t        SzDiagnostic_getLastExceptionCode(void);
]]

---------------------------------------------------------------------------
-- Load library
---------------------------------------------------------------------------

local C = ffi.load("Sz")

return C
