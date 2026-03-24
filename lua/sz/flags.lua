--- Engine flags as 64-bit integer constants.
--
-- Mirrors `szengineflags.py` from the Python SDK exactly.
-- All flag constants are 64-bit integers (LuaJIT cdata `int64_t`).
-- Combine flags with `bit.bor()` and test with `bit.band()`.
--
-- @module sz.flags
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local bit = require("bit")

local M = {}

--- Create a 64-bit flag value from a bit position.
-- @param n number The bit position (0-62)
-- @return cdata int64_t The flag value
local function flag(n)
    -- 1LL creates a 64-bit integer literal in LuaJIT
    return bit.lshift(1LL, n)
end

---------------------------------------------------------------------------
-- Base
---------------------------------------------------------------------------

--- No flags set (zero value).
M.SZ_NO_FLAGS = 0LL

---------------------------------------------------------------------------
-- Feature inclusion
---------------------------------------------------------------------------

--- Include feature scores in results.
M.SZ_INCLUDE_FEATURE_SCORES    = flag(26)

--- Include match key details in results.
M.SZ_INCLUDE_MATCH_KEY_DETAILS = flag(34)

---------------------------------------------------------------------------
-- Export flags
---------------------------------------------------------------------------

--- Include multi-record entities in export.
M.SZ_EXPORT_INCLUDE_MULTI_RECORD_ENTITIES  = flag(0)

--- Include possibly-same relationships in export.
M.SZ_EXPORT_INCLUDE_POSSIBLY_SAME         = flag(1)

--- Include possibly-related relationships in export.
M.SZ_EXPORT_INCLUDE_POSSIBLY_RELATED      = flag(2)

--- Include name-only relationships in export.
M.SZ_EXPORT_INCLUDE_NAME_ONLY             = flag(3)

--- Include disclosed relationships in export.
M.SZ_EXPORT_INCLUDE_DISCLOSED             = flag(4)

--- Include single-record entities in export.
M.SZ_EXPORT_INCLUDE_SINGLE_RECORD_ENTITIES = flag(5)

--- Include all entities (multi-record + single-record).
M.SZ_EXPORT_INCLUDE_ALL_ENTITIES = bit.bor(
    M.SZ_EXPORT_INCLUDE_MULTI_RECORD_ENTITIES,
    M.SZ_EXPORT_INCLUDE_SINGLE_RECORD_ENTITIES)

--- Include all entities having relationships.
M.SZ_EXPORT_INCLUDE_ALL_HAVING_RELATIONSHIPS = bit.bor(
    M.SZ_EXPORT_INCLUDE_POSSIBLY_SAME,
    M.SZ_EXPORT_INCLUDE_POSSIBLY_RELATED,
    M.SZ_EXPORT_INCLUDE_NAME_ONLY,
    M.SZ_EXPORT_INCLUDE_DISCLOSED)

---------------------------------------------------------------------------
-- Entity relation flags
---------------------------------------------------------------------------

--- Include possibly-same relations on entities.
M.SZ_ENTITY_INCLUDE_POSSIBLY_SAME_RELATIONS    = flag(6)

--- Include possibly-related relations on entities.
M.SZ_ENTITY_INCLUDE_POSSIBLY_RELATED_RELATIONS = flag(7)

--- Include name-only relations on entities.
M.SZ_ENTITY_INCLUDE_NAME_ONLY_RELATIONS        = flag(8)

--- Include disclosed relations on entities.
M.SZ_ENTITY_INCLUDE_DISCLOSED_RELATIONS        = flag(9)

--- Include all relation types on entities.
M.SZ_ENTITY_INCLUDE_ALL_RELATIONS = bit.bor(
    M.SZ_ENTITY_INCLUDE_POSSIBLY_SAME_RELATIONS,
    M.SZ_ENTITY_INCLUDE_POSSIBLY_RELATED_RELATIONS,
    M.SZ_ENTITY_INCLUDE_NAME_ONLY_RELATIONS,
    M.SZ_ENTITY_INCLUDE_DISCLOSED_RELATIONS)

---------------------------------------------------------------------------
-- Entity feature flags
---------------------------------------------------------------------------

--- Include all features on entities.
M.SZ_ENTITY_INCLUDE_ALL_FEATURES            = flag(10)

--- Include representative features on entities.
M.SZ_ENTITY_INCLUDE_REPRESENTATIVE_FEATURES = flag(11)

---------------------------------------------------------------------------
-- Entity info flags
---------------------------------------------------------------------------

--- Include entity name.
M.SZ_ENTITY_INCLUDE_ENTITY_NAME          = flag(12)

--- Include record summary.
M.SZ_ENTITY_INCLUDE_RECORD_SUMMARY       = flag(13)

--- Include record data.
M.SZ_ENTITY_INCLUDE_RECORD_DATA          = flag(14)

--- Include record matching info.
M.SZ_ENTITY_INCLUDE_RECORD_MATCHING_INFO = flag(15)

--- Include record JSON data.
M.SZ_ENTITY_INCLUDE_RECORD_JSON_DATA     = flag(16)

--- Include record features.
M.SZ_ENTITY_INCLUDE_RECORD_FEATURES      = flag(18)

--- Include record feature details.
M.SZ_ENTITY_INCLUDE_RECORD_FEATURE_DETAILS = flag(35)

--- Include record feature stats.
M.SZ_ENTITY_INCLUDE_RECORD_FEATURE_STATS   = flag(36)

--- Include record unmapped data.
M.SZ_ENTITY_INCLUDE_RECORD_UNMAPPED_DATA = flag(31)

--- Include record types.
M.SZ_ENTITY_INCLUDE_RECORD_TYPES         = flag(28)

--- Include record dates.
M.SZ_ENTITY_INCLUDE_RECORD_DATES         = flag(39)

---------------------------------------------------------------------------
-- Related entity flags
---------------------------------------------------------------------------

--- Include related entity name.
M.SZ_ENTITY_INCLUDE_RELATED_ENTITY_NAME    = flag(19)

--- Include related matching info.
M.SZ_ENTITY_INCLUDE_RELATED_MATCHING_INFO  = flag(20)

--- Include related record summary.
M.SZ_ENTITY_INCLUDE_RELATED_RECORD_SUMMARY = flag(21)

--- Include related record types.
M.SZ_ENTITY_INCLUDE_RELATED_RECORD_TYPES   = flag(29)

--- Include related record data.
M.SZ_ENTITY_INCLUDE_RELATED_RECORD_DATA    = flag(22)

---------------------------------------------------------------------------
-- Extra feature data
---------------------------------------------------------------------------

--- Include internal features.
M.SZ_ENTITY_INCLUDE_INTERNAL_FEATURES = flag(23)

--- Include feature statistics.
M.SZ_ENTITY_INCLUDE_FEATURE_STATS     = flag(24)

---------------------------------------------------------------------------
-- Path / network flags
---------------------------------------------------------------------------

--- Use strict avoidance in path finding.
M.SZ_FIND_PATH_STRICT_AVOID             = flag(25)

--- Include matching info in path results.
M.SZ_FIND_PATH_INCLUDE_MATCHING_INFO    = flag(30)

--- Include matching info in network results.
M.SZ_FIND_NETWORK_INCLUDE_MATCHING_INFO = flag(33)

---------------------------------------------------------------------------
-- Search flags
---------------------------------------------------------------------------

--- Include search statistics.
M.SZ_SEARCH_INCLUDE_STATS = flag(27)

--- Include resolved entities in search (alias for export flag).
M.SZ_SEARCH_INCLUDE_RESOLVED         = M.SZ_EXPORT_INCLUDE_MULTI_RECORD_ENTITIES

--- Include possibly-same in search (alias for export flag).
M.SZ_SEARCH_INCLUDE_POSSIBLY_SAME    = M.SZ_EXPORT_INCLUDE_POSSIBLY_SAME

--- Include possibly-related in search (alias for export flag).
M.SZ_SEARCH_INCLUDE_POSSIBLY_RELATED = M.SZ_EXPORT_INCLUDE_POSSIBLY_RELATED

--- Include name-only in search (alias for export flag).
M.SZ_SEARCH_INCLUDE_NAME_ONLY        = M.SZ_EXPORT_INCLUDE_NAME_ONLY

--- Include all entity types in search results.
M.SZ_SEARCH_INCLUDE_ALL_ENTITIES = bit.bor(
    M.SZ_SEARCH_INCLUDE_RESOLVED,
    M.SZ_SEARCH_INCLUDE_POSSIBLY_SAME,
    M.SZ_SEARCH_INCLUDE_POSSIBLY_RELATED,
    M.SZ_SEARCH_INCLUDE_NAME_ONLY)

--- Include all candidates in search.
M.SZ_SEARCH_INCLUDE_ALL_CANDIDATES = flag(32)

--- Include search request in results.
M.SZ_SEARCH_INCLUDE_REQUEST         = flag(37)

--- Include search request details in results.
M.SZ_SEARCH_INCLUDE_REQUEST_DETAILS = flag(38)

---------------------------------------------------------------------------
-- Recommended default flag combinations
---------------------------------------------------------------------------

--- Default flags for `get_record`.
M.SZ_RECORD_DEFAULT_FLAGS = M.SZ_ENTITY_INCLUDE_RECORD_JSON_DATA

--- Core entity flags (name, summary, data, matching, representative features).
M.SZ_ENTITY_CORE_FLAGS = bit.bor(
    M.SZ_ENTITY_INCLUDE_REPRESENTATIVE_FEATURES,
    M.SZ_ENTITY_INCLUDE_ENTITY_NAME,
    M.SZ_ENTITY_INCLUDE_RECORD_SUMMARY,
    M.SZ_ENTITY_INCLUDE_RECORD_DATA,
    M.SZ_ENTITY_INCLUDE_RECORD_MATCHING_INFO)

--- Default flags for entity retrieval (core + relations + related info).
M.SZ_ENTITY_DEFAULT_FLAGS = bit.bor(
    M.SZ_ENTITY_CORE_FLAGS,
    M.SZ_ENTITY_INCLUDE_ALL_RELATIONS,
    M.SZ_ENTITY_INCLUDE_RELATED_ENTITY_NAME,
    M.SZ_ENTITY_INCLUDE_RELATED_RECORD_SUMMARY,
    M.SZ_ENTITY_INCLUDE_RELATED_MATCHING_INFO)

--- Brief entity flags (matching info + relations only).
M.SZ_ENTITY_BRIEF_DEFAULT_FLAGS = bit.bor(
    M.SZ_ENTITY_INCLUDE_RECORD_MATCHING_INFO,
    M.SZ_ENTITY_INCLUDE_ALL_RELATIONS,
    M.SZ_ENTITY_INCLUDE_RELATED_MATCHING_INFO)

--- Default flags for entity export.
M.SZ_EXPORT_DEFAULT_FLAGS = bit.bor(
    M.SZ_EXPORT_INCLUDE_ALL_ENTITIES,
    M.SZ_ENTITY_DEFAULT_FLAGS)

--- Default flags for `find_path_by_*`.
M.SZ_FIND_PATH_DEFAULT_FLAGS = bit.bor(
    M.SZ_FIND_PATH_INCLUDE_MATCHING_INFO,
    M.SZ_ENTITY_INCLUDE_ENTITY_NAME,
    M.SZ_ENTITY_INCLUDE_RECORD_SUMMARY)

--- Default flags for `find_network_by_*`.
M.SZ_FIND_NETWORK_DEFAULT_FLAGS = bit.bor(
    M.SZ_FIND_NETWORK_INCLUDE_MATCHING_INFO,
    M.SZ_ENTITY_INCLUDE_ENTITY_NAME,
    M.SZ_ENTITY_INCLUDE_RECORD_SUMMARY)

--- Default flags for `why_entities`.
M.SZ_WHY_ENTITIES_DEFAULT_FLAGS          = M.SZ_INCLUDE_FEATURE_SCORES

--- Default flags for `why_records`.
M.SZ_WHY_RECORDS_DEFAULT_FLAGS           = M.SZ_INCLUDE_FEATURE_SCORES

--- Default flags for `why_record_in_entity`.
M.SZ_WHY_RECORD_IN_ENTITY_DEFAULT_FLAGS  = M.SZ_INCLUDE_FEATURE_SCORES

--- Default flags for `why_search`.
M.SZ_WHY_SEARCH_DEFAULT_FLAGS = bit.bor(
    M.SZ_INCLUDE_FEATURE_SCORES,
    M.SZ_SEARCH_INCLUDE_REQUEST_DETAILS,
    M.SZ_SEARCH_INCLUDE_STATS)

--- Default flags for `how_entity_by_entity_id`.
M.SZ_HOW_ENTITY_DEFAULT_FLAGS     = M.SZ_INCLUDE_FEATURE_SCORES

--- Default flags for `get_virtual_entity_by_record_id`.
M.SZ_VIRTUAL_ENTITY_DEFAULT_FLAGS = M.SZ_ENTITY_CORE_FLAGS

--- Default flags for `add_record` (no flags).
M.SZ_ADD_RECORD_DEFAULT_FLAGS    = M.SZ_NO_FLAGS

--- Default flags for `delete_record` (no flags).
M.SZ_DELETE_RECORD_DEFAULT_FLAGS = M.SZ_NO_FLAGS

--- Default flags for `get_record_preview`.
M.SZ_RECORD_PREVIEW_DEFAULT_FLAGS = M.SZ_ENTITY_INCLUDE_RECORD_FEATURE_DETAILS

--- Default flags for `process_redo_record` (no flags).
M.SZ_REDO_DEFAULT_FLAGS                    = M.SZ_NO_FLAGS

--- Default flags for `reevaluate_record` (no flags).
M.SZ_REEVALUATE_RECORD_DEFAULT_FLAGS       = M.SZ_NO_FLAGS

--- Default flags for `reevaluate_entity` (no flags).
M.SZ_REEVALUATE_ENTITY_DEFAULT_FLAGS       = M.SZ_REEVALUATE_RECORD_DEFAULT_FLAGS

--- Default flags for `find_interesting_entities_by_*` (no flags).
M.SZ_FIND_INTERESTING_ENTITIES_DEFAULT_FLAGS = M.SZ_NO_FLAGS

--- Search with all entity types, features, names, summaries, scores, and stats.
M.SZ_SEARCH_BY_ATTRIBUTES_ALL = bit.bor(
    M.SZ_SEARCH_INCLUDE_ALL_ENTITIES,
    M.SZ_ENTITY_INCLUDE_REPRESENTATIVE_FEATURES,
    M.SZ_ENTITY_INCLUDE_ENTITY_NAME,
    M.SZ_ENTITY_INCLUDE_RECORD_SUMMARY,
    M.SZ_INCLUDE_FEATURE_SCORES,
    M.SZ_SEARCH_INCLUDE_STATS)

--- Search with resolved + possibly-same only, plus features and scores.
M.SZ_SEARCH_BY_ATTRIBUTES_STRONG = bit.bor(
    M.SZ_SEARCH_INCLUDE_RESOLVED,
    M.SZ_SEARCH_INCLUDE_POSSIBLY_SAME,
    M.SZ_ENTITY_INCLUDE_REPRESENTATIVE_FEATURES,
    M.SZ_ENTITY_INCLUDE_ENTITY_NAME,
    M.SZ_ENTITY_INCLUDE_RECORD_SUMMARY,
    M.SZ_INCLUDE_FEATURE_SCORES,
    M.SZ_SEARCH_INCLUDE_STATS)

--- Minimal search with all entity types and stats.
M.SZ_SEARCH_BY_ATTRIBUTES_MINIMAL_ALL = bit.bor(
    M.SZ_SEARCH_INCLUDE_ALL_ENTITIES,
    M.SZ_SEARCH_INCLUDE_STATS)

--- Minimal search with resolved + possibly-same and stats.
M.SZ_SEARCH_BY_ATTRIBUTES_MINIMAL_STRONG = bit.bor(
    M.SZ_SEARCH_INCLUDE_RESOLVED,
    M.SZ_SEARCH_INCLUDE_POSSIBLY_SAME,
    M.SZ_SEARCH_INCLUDE_STATS)

--- Default flags for `search_by_attributes`.
M.SZ_SEARCH_BY_ATTRIBUTES_DEFAULT_FLAGS = M.SZ_SEARCH_BY_ATTRIBUTES_ALL

---------------------------------------------------------------------------
-- With-info flag (bit 62) -- SDK-only, stripped before passing to C
---------------------------------------------------------------------------

--- Request detailed info from mutating operations.
-- This flag is SDK-only and stripped before passing to the C library.
M.SZ_WITH_INFO = flag(62)

return M
