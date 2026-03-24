--- Error hierarchy and error code map for Senzing.
--
-- Provides a 14-type error hierarchy mirroring the Python SDK's `szerror.py`.
-- Each error type supports `is_a()` for hierarchical type checking.
--
-- @module sz.errors
-- @license Apache 2.0
-- @copyright 2024-2026 Senzing, Inc. All Rights Reserved.

local M = {}

---------------------------------------------------------------------------
-- Error class creation
---------------------------------------------------------------------------

--- Create a new error class with the given name and parent class.
-- @param name string The error class name (e.g., "SzBadInputError")
-- @param parent table|nil The parent error class, or nil for the root
-- @return table The new error class
local function make_error_class(name, parent)
    local cls = {
        _name = name,
        _parent = parent,
    }
    cls.__index = cls

    --- Create a new error instance.
    -- @param error_code number The Senzing error code
    -- @param error_message string The error message from the C library
    -- @return table A new error instance
    function cls.new(error_code, error_message)
        local self = setmetatable({}, cls)
        self.error_code = error_code or 0
        self.error_message = error_message or ""
        return self
    end

    --- Check if this error is an instance of the given class or any ancestor.
    -- @param target_class table The error class to check against
    -- @return boolean True if this error is_a target_class
    function cls:is_a(target_class)
        local c = getmetatable(self)
        while c do
            if c == target_class then return true end
            c = c._parent
        end
        return false
    end

    function cls:__tostring()
        return string.format("%s %d: %s", self._name, self.error_code, self.error_message)
    end

    return cls
end

---------------------------------------------------------------------------
-- Base error
---------------------------------------------------------------------------

--- Base error class for all Senzing errors.
-- @type SzError
M.SzError = make_error_class("SzError", nil)

---------------------------------------------------------------------------
-- Category errors
---------------------------------------------------------------------------

--- Bad input error (invalid parameters, unknown records, etc.).
-- @type SzBadInputError
M.SzBadInputError       = make_error_class("SzBadInputError", M.SzError)

--- General error (configuration, SDK, etc.).
-- @type SzGeneralError
M.SzGeneralError        = make_error_class("SzGeneralError", M.SzError)

--- Retryable error (transient database issues, timeouts).
-- @type SzRetryableError
M.SzRetryableError      = make_error_class("SzRetryableError", M.SzError)

--- Unrecoverable error (database failure, license, not initialized).
-- @type SzUnrecoverableError
M.SzUnrecoverableError  = make_error_class("SzUnrecoverableError", M.SzError)

---------------------------------------------------------------------------
-- Detail errors -- bad input
---------------------------------------------------------------------------

--- Entity or record not found.
-- @type SzNotFoundError
M.SzNotFoundError            = make_error_class("SzNotFoundError", M.SzBadInputError)

--- Unknown data source code.
-- @type SzUnknownDataSourceError
M.SzUnknownDataSourceError   = make_error_class("SzUnknownDataSourceError", M.SzBadInputError)

---------------------------------------------------------------------------
-- Detail errors -- general
---------------------------------------------------------------------------

--- Configuration error.
-- @type SzConfigurationError
M.SzConfigurationError   = make_error_class("SzConfigurationError", M.SzGeneralError)

--- Replace conflict (concurrent default config replacement).
-- @type SzReplaceConflictError
M.SzReplaceConflictError = make_error_class("SzReplaceConflictError", M.SzGeneralError)

--- SDK-level error.
-- @type SzSdkError
M.SzSdkError             = make_error_class("SzSdkError", M.SzGeneralError)

---------------------------------------------------------------------------
-- Detail errors -- retryable
---------------------------------------------------------------------------

--- Database connection lost (may reconnect).
-- @type SzDatabaseConnectionLostError
M.SzDatabaseConnectionLostError = make_error_class("SzDatabaseConnectionLostError", M.SzRetryableError)

--- Transient database error (deadlock, etc.).
-- @type SzDatabaseTransientError
M.SzDatabaseTransientError      = make_error_class("SzDatabaseTransientError", M.SzRetryableError)

--- Retry timeout exceeded.
-- @type SzRetryTimeoutExceededError
M.SzRetryTimeoutExceededError   = make_error_class("SzRetryTimeoutExceededError", M.SzRetryableError)

---------------------------------------------------------------------------
-- Detail errors -- unrecoverable
---------------------------------------------------------------------------

--- Unrecoverable database error.
-- @type SzDatabaseError
M.SzDatabaseError         = make_error_class("SzDatabaseError", M.SzUnrecoverableError)

--- License error.
-- @type SzLicenseError
M.SzLicenseError          = make_error_class("SzLicenseError", M.SzUnrecoverableError)

--- Component not initialized.
-- @type SzNotInitializedError
M.SzNotInitializedError   = make_error_class("SzNotInitializedError", M.SzUnrecoverableError)

--- Unhandled error.
-- @type SzUnhandledError
M.SzUnhandledError        = make_error_class("SzUnhandledError", M.SzUnrecoverableError)

---------------------------------------------------------------------------
-- Engine exception map -- maps error codes to error classes
-- Generated from sz-sdk-python/src/senzing/szerror.py ENGINE_EXCEPTION_MAP
---------------------------------------------------------------------------

--- Map from Senzing error codes to error classes.
-- @table ENGINE_EXCEPTION_MAP
M.ENGINE_EXCEPTION_MAP = {
    [2] = M.SzBadInputError,
    [5] = M.SzError,
    [7] = M.SzBadInputError,
    [10] = M.SzRetryTimeoutExceededError,
    [14] = M.SzConfigurationError,
    [18] = M.SzError,
    [19] = M.SzConfigurationError,
    [20] = M.SzConfigurationError,
    [21] = M.SzConfigurationError,
    [22] = M.SzBadInputError,
    [23] = M.SzBadInputError,
    [24] = M.SzBadInputError,
    [25] = M.SzBadInputError,
    [26] = M.SzBadInputError,
    [27] = M.SzError,
    [28] = M.SzConfigurationError,
    [29] = M.SzError,
    [30] = M.SzConfigurationError,
    [31] = M.SzError,
    [32] = M.SzError,
    [33] = M.SzNotFoundError,
    [34] = M.SzConfigurationError,
    [35] = M.SzConfigurationError,
    [36] = M.SzConfigurationError,
    [37] = M.SzNotFoundError,
    [38] = M.SzError,
    [39] = M.SzError,
    [40] = M.SzConfigurationError,
    [41] = M.SzError,
    [42] = M.SzError,
    [43] = M.SzError,
    [45] = M.SzError,
    [46] = M.SzError,
    [47] = M.SzError,
    [48] = M.SzNotInitializedError,
    [49] = M.SzNotInitializedError,
    [50] = M.SzNotInitializedError,
    [51] = M.SzBadInputError,
    [52] = M.SzError,
    [53] = M.SzNotInitializedError,
    [54] = M.SzDatabaseError,
    [55] = M.SzError,
    [56] = M.SzError,
    [57] = M.SzError,
    [58] = M.SzError,
    [60] = M.SzConfigurationError,
    [61] = M.SzConfigurationError,
    [62] = M.SzConfigurationError,
    [64] = M.SzConfigurationError,
    [65] = M.SzBadInputError,
    [66] = M.SzBadInputError,
    [67] = M.SzConfigurationError,
    [68] = M.SzError,
    [69] = M.SzError,
    [76] = M.SzError,
    [77] = M.SzError,
    [78] = M.SzError,
    [79] = M.SzError,
    [80] = M.SzError,
    [81] = M.SzError,
    [82] = M.SzError,
    [83] = M.SzError,
    [84] = M.SzError,
    [85] = M.SzError,
    [86] = M.SzError,
    [87] = M.SzUnhandledError,
    [88] = M.SzBadInputError,
    [89] = M.SzConfigurationError,
    [90] = M.SzConfigurationError,
    [91] = M.SzError,
    [92] = M.SzError,
    [93] = M.SzError,
    [94] = M.SzError,
    [95] = M.SzError,
    [96] = M.SzError,
    [97] = M.SzError,
    [98] = M.SzError,
    [999] = M.SzLicenseError,
    [1000] = M.SzDatabaseError,
    [1001] = M.SzDatabaseError,
    [1002] = M.SzDatabaseError,
    [1003] = M.SzDatabaseError,
    [1004] = M.SzDatabaseError,
    [1005] = M.SzDatabaseError,
    [1006] = M.SzDatabaseConnectionLostError,
    [1007] = M.SzDatabaseConnectionLostError,
    [1008] = M.SzDatabaseTransientError,
    [1009] = M.SzDatabaseError,
    [1010] = M.SzDatabaseError,
    [1011] = M.SzDatabaseError,
    [1012] = M.SzDatabaseError,
    [1013] = M.SzDatabaseError,
    [1014] = M.SzDatabaseError,
    [1015] = M.SzDatabaseError,
    [1016] = M.SzDatabaseError,
    [1017] = M.SzDatabaseError,
    [1018] = M.SzDatabaseError,
    [1019] = M.SzConfigurationError,
    [2001] = M.SzConfigurationError,
    [2002] = M.SzError,
    [2003] = M.SzError,
    [2005] = M.SzError,
    [2006] = M.SzError,
    [2007] = M.SzError,
    [2009] = M.SzError,
    [2010] = M.SzError,
    [2012] = M.SzConfigurationError,
    [2015] = M.SzConfigurationError,
    [2027] = M.SzError,
    [2029] = M.SzConfigurationError,
    [2034] = M.SzConfigurationError,
    [2036] = M.SzConfigurationError,
    [2037] = M.SzConfigurationError,
    [2038] = M.SzConfigurationError,
    [2041] = M.SzConfigurationError,
    [2045] = M.SzConfigurationError,
    [2047] = M.SzConfigurationError,
    [2048] = M.SzConfigurationError,
    [2049] = M.SzConfigurationError,
    [2050] = M.SzConfigurationError,
    [2051] = M.SzConfigurationError,
    [2057] = M.SzBadInputError,
    [2061] = M.SzConfigurationError,
    [2062] = M.SzConfigurationError,
    [2065] = M.SzConfigurationError,
    [2066] = M.SzConfigurationError,
    [2067] = M.SzConfigurationError,
    [2069] = M.SzConfigurationError,
    [2070] = M.SzConfigurationError,
    [2071] = M.SzConfigurationError,
    [2073] = M.SzError,
    [2074] = M.SzError,
    [2075] = M.SzConfigurationError,
    [2076] = M.SzConfigurationError,
    [2079] = M.SzConfigurationError,
    [2080] = M.SzConfigurationError,
    [2081] = M.SzConfigurationError,
    [2082] = M.SzConfigurationError,
    [2083] = M.SzConfigurationError,
    [2084] = M.SzConfigurationError,
    [2088] = M.SzConfigurationError,
    [2089] = M.SzConfigurationError,
    [2090] = M.SzConfigurationError,
    [2091] = M.SzConfigurationError,
    [2092] = M.SzConfigurationError,
    [2093] = M.SzConfigurationError,
    [2094] = M.SzConfigurationError,
    [2095] = M.SzConfigurationError,
    [2097] = M.SzError,
    [2099] = M.SzConfigurationError,
    [2101] = M.SzConfigurationError,
    [2102] = M.SzConfigurationError,
    [2103] = M.SzConfigurationError,
    [2104] = M.SzConfigurationError,
    [2105] = M.SzConfigurationError,
    [2106] = M.SzConfigurationError,
    [2107] = M.SzConfigurationError,
    [2108] = M.SzConfigurationError,
    [2109] = M.SzConfigurationError,
    [2110] = M.SzConfigurationError,
    [2111] = M.SzConfigurationError,
    [2112] = M.SzConfigurationError,
    [2113] = M.SzConfigurationError,
    [2114] = M.SzConfigurationError,
    [2116] = M.SzError,
    [2117] = M.SzConfigurationError,
    [2118] = M.SzConfigurationError,
    [2120] = M.SzConfigurationError,
    [2121] = M.SzConfigurationError,
    [2123] = M.SzConfigurationError,
    [2124] = M.SzError,
    [2131] = M.SzConfigurationError,
    [2135] = M.SzConfigurationError,
    [2136] = M.SzConfigurationError,
    [2137] = M.SzConfigurationError,
    [2138] = M.SzConfigurationError,
    [2139] = M.SzConfigurationError,
    [2205] = M.SzConfigurationError,
    [2206] = M.SzConfigurationError,
    [2207] = M.SzUnknownDataSourceError,
    [2209] = M.SzConfigurationError,
    [2210] = M.SzConfigurationError,
    [2211] = M.SzConfigurationError,
    [2212] = M.SzConfigurationError,
    [2213] = M.SzConfigurationError,
    [2214] = M.SzConfigurationError,
    [2215] = M.SzConfigurationError,
    [2216] = M.SzConfigurationError,
    [2217] = M.SzConfigurationError,
    [2218] = M.SzConfigurationError,
    [2219] = M.SzConfigurationError,
    [2220] = M.SzConfigurationError,
    [2221] = M.SzConfigurationError,
    [2222] = M.SzConfigurationError,
    [2223] = M.SzConfigurationError,
    [2224] = M.SzConfigurationError,
    [2225] = M.SzConfigurationError,
    [2226] = M.SzConfigurationError,
    [2227] = M.SzConfigurationError,
    [2228] = M.SzConfigurationError,
    [2230] = M.SzConfigurationError,
    [2231] = M.SzConfigurationError,
    [2232] = M.SzConfigurationError,
    [2233] = M.SzConfigurationError,
    [2234] = M.SzConfigurationError,
    [2235] = M.SzConfigurationError,
    [2236] = M.SzConfigurationError,
    [2237] = M.SzConfigurationError,
    [2238] = M.SzConfigurationError,
    [2239] = M.SzConfigurationError,
    [2240] = M.SzConfigurationError,
    [2241] = M.SzConfigurationError,
    [2242] = M.SzConfigurationError,
    [2243] = M.SzConfigurationError,
    [2244] = M.SzConfigurationError,
    [2245] = M.SzConfigurationError,
    [2246] = M.SzConfigurationError,
    [2247] = M.SzConfigurationError,
    [2248] = M.SzConfigurationError,
    [2249] = M.SzConfigurationError,
    [2250] = M.SzConfigurationError,
    [2251] = M.SzConfigurationError,
    [2252] = M.SzConfigurationError,
    [2253] = M.SzConfigurationError,
    [2254] = M.SzConfigurationError,
    [2255] = M.SzConfigurationError,
    [2256] = M.SzConfigurationError,
    [2257] = M.SzConfigurationError,
    [2258] = M.SzConfigurationError,
    [2259] = M.SzConfigurationError,
    [2260] = M.SzConfigurationError,
    [2261] = M.SzConfigurationError,
    [2262] = M.SzConfigurationError,
    [2263] = M.SzConfigurationError,
    [2264] = M.SzConfigurationError,
    [2266] = M.SzConfigurationError,
    [2267] = M.SzConfigurationError,
    [2268] = M.SzConfigurationError,
    [2269] = M.SzConfigurationError,
    [2270] = M.SzConfigurationError,
    [2271] = M.SzConfigurationError,
    [2272] = M.SzConfigurationError,
    [2273] = M.SzConfigurationError,
    [2274] = M.SzConfigurationError,
    [2275] = M.SzConfigurationError,
    [2276] = M.SzConfigurationError,
    [2277] = M.SzConfigurationError,
    [2278] = M.SzConfigurationError,
    [2279] = M.SzConfigurationError,
    [2280] = M.SzConfigurationError,
    [2281] = M.SzConfigurationError,
    [2282] = M.SzConfigurationError,
    [2283] = M.SzConfigurationError,
    [2285] = M.SzError,
    [2286] = M.SzError,
    [2287] = M.SzError,
    [2288] = M.SzError,
    [2289] = M.SzConfigurationError,
    [2290] = M.SzConfigurationError,
    [2291] = M.SzConfigurationError,
    [2292] = M.SzError,
    [2293] = M.SzError,
    [2294] = M.SzError,
    [3011] = M.SzError,
    [3101] = M.SzError,
    [3102] = M.SzError,
    [3103] = M.SzError,
    [3104] = M.SzError,
    [3110] = M.SzError,
    [3111] = M.SzError,
    [3112] = M.SzError,
    [3121] = M.SzBadInputError,
    [3122] = M.SzBadInputError,
    [3123] = M.SzBadInputError,
    [3124] = M.SzError,
    [3125] = M.SzError,
    [3131] = M.SzBadInputError,
    [7209] = M.SzConfigurationError,
    [7211] = M.SzConfigurationError,
    [7212] = M.SzConfigurationError,
    [7216] = M.SzConfigurationError,
    [7217] = M.SzConfigurationError,
    [7218] = M.SzConfigurationError,
    [7219] = M.SzError,
    [7220] = M.SzConfigurationError,
    [7221] = M.SzConfigurationError,
    [7222] = M.SzError,
    [7223] = M.SzConfigurationError,
    [7224] = M.SzConfigurationError,
    [7226] = M.SzConfigurationError,
    [7227] = M.SzConfigurationError,
    [7228] = M.SzConfigurationError,
    [7230] = M.SzConfigurationError,
    [7232] = M.SzConfigurationError,
    [7233] = M.SzConfigurationError,
    [7234] = M.SzConfigurationError,
    [7235] = M.SzConfigurationError,
    [7236] = M.SzConfigurationError,
    [7237] = M.SzConfigurationError,
    [7238] = M.SzError,
    [7239] = M.SzConfigurationError,
    [7240] = M.SzConfigurationError,
    [7241] = M.SzConfigurationError,
    [7242] = M.SzConfigurationError,
    [7243] = M.SzConfigurationError,
    [7244] = M.SzConfigurationError,
    [7245] = M.SzReplaceConflictError,
    [7246] = M.SzConfigurationError,
    [7247] = M.SzConfigurationError,
    [7303] = M.SzBadInputError,
    [7305] = M.SzBadInputError,
    [7313] = M.SzBadInputError,
    [7314] = M.SzBadInputError,
    [7317] = M.SzConfigurationError,
    [7344] = M.SzConfigurationError,
    [7426] = M.SzBadInputError,
    [7511] = M.SzError,
    [8000] = M.SzBadInputError,
    [8410] = M.SzError,
    [8501] = M.SzConfigurationError,
    [8502] = M.SzError,
    [8503] = M.SzError,
    [8504] = M.SzError,
    [8505] = M.SzError,
    [8508] = M.SzError,
    [8509] = M.SzError,
    [8514] = M.SzError,
    [8516] = M.SzConfigurationError,
    [8517] = M.SzConfigurationError,
    [8520] = M.SzError,
    [8521] = M.SzError,
    [8522] = M.SzConfigurationError,
    [8524] = M.SzError,
    [8525] = M.SzConfigurationError,
    [8526] = M.SzConfigurationError,
    [8527] = M.SzConfigurationError,
    [8528] = M.SzConfigurationError,
    [8529] = M.SzConfigurationError,
    [8530] = M.SzError,
    [8536] = M.SzConfigurationError,
    [8538] = M.SzConfigurationError,
    [8539] = M.SzError,
    [8540] = M.SzConfigurationError,
    [8541] = M.SzError,
    [8542] = M.SzError,
    [8543] = M.SzConfigurationError,
    [8544] = M.SzConfigurationError,
    [8545] = M.SzConfigurationError,
    [8556] = M.SzConfigurationError,
    [8557] = M.SzConfigurationError,
    [8593] = M.SzError,
    [8594] = M.SzError,
    [8595] = M.SzError,
    [8598] = M.SzError,
    [8599] = M.SzConfigurationError,
    [8601] = M.SzConfigurationError,
    [8602] = M.SzConfigurationError,
    [8603] = M.SzError,
    [8604] = M.SzConfigurationError,
    [8605] = M.SzConfigurationError,
    [8606] = M.SzConfigurationError,
    [8607] = M.SzConfigurationError,
    [8608] = M.SzConfigurationError,
    [8701] = M.SzConfigurationError,
    [8702] = M.SzConfigurationError,
    [9000] = M.SzLicenseError,
    [9107] = M.SzConfigurationError,
    [9110] = M.SzConfigurationError,
    [9111] = M.SzConfigurationError,
    [9112] = M.SzConfigurationError,
    [9113] = M.SzConfigurationError,
    [9115] = M.SzBadInputError,
    [9116] = M.SzConfigurationError,
    [9117] = M.SzConfigurationError,
    [9118] = M.SzConfigurationError,
    [9119] = M.SzConfigurationError,
    [9120] = M.SzConfigurationError,
    [9210] = M.SzConfigurationError,
    [9220] = M.SzConfigurationError,
    [9222] = M.SzConfigurationError,
    [9224] = M.SzConfigurationError,
    [9225] = M.SzConfigurationError,
    [9226] = M.SzBadInputError,
    [9227] = M.SzError,
    [9228] = M.SzConfigurationError,
    [9229] = M.SzError,
    [9240] = M.SzConfigurationError,
    [9241] = M.SzConfigurationError,
    [9250] = M.SzConfigurationError,
    [9251] = M.SzConfigurationError,
    [9252] = M.SzConfigurationError,
    [9253] = M.SzConfigurationError,
    [9254] = M.SzConfigurationError,
    [9255] = M.SzConfigurationError,
    [9256] = M.SzConfigurationError,
    [9257] = M.SzConfigurationError,
    [9258] = M.SzConfigurationError,
    [9259] = M.SzConfigurationError,
    [9260] = M.SzConfigurationError,
    [9261] = M.SzConfigurationError,
    [9264] = M.SzConfigurationError,
    [9265] = M.SzConfigurationError,
    [9266] = M.SzConfigurationError,
    [9267] = M.SzError,
    [9268] = M.SzError,
    [9269] = M.SzConfigurationError,
    [9270] = M.SzConfigurationError,
    [9271] = M.SzError,
    [9272] = M.SzError,
    [9273] = M.SzError,
    [9274] = M.SzError,
    [9275] = M.SzError,
    [9276] = M.SzError,
    [9277] = M.SzError,
    [9278] = M.SzError,
    [9279] = M.SzError,
    [9280] = M.SzError,
    [9281] = M.SzError,
    [9282] = M.SzError,
    [9283] = M.SzError,
    [9284] = M.SzConfigurationError,
    [9285] = M.SzConfigurationError,
    [9286] = M.SzConfigurationError,
    [9287] = M.SzError,
    [9288] = M.SzError,
    [9289] = M.SzError,
    [9290] = M.SzError,
    [9292] = M.SzConfigurationError,
    [9293] = M.SzConfigurationError,
    [9295] = M.SzConfigurationError,
    [9296] = M.SzConfigurationError,
    [9297] = M.SzConfigurationError,
    [9298] = M.SzConfigurationError,
    [9299] = M.SzError,
    [9300] = M.SzConfigurationError,
    [9301] = M.SzConfigurationError,
    [9305] = M.SzError,
    [9308] = M.SzConfigurationError,
    [9309] = M.SzConfigurationError,
    [9310] = M.SzConfigurationError,
    [9311] = M.SzError,
    [9406] = M.SzError,
    [9408] = M.SzConfigurationError,
    [9409] = M.SzConfigurationError,
    [9410] = M.SzError,
    [9411] = M.SzError,
    [9413] = M.SzConfigurationError,
    [9414] = M.SzBadInputError,
    [9500] = M.SzConfigurationError,
    [9501] = M.SzError,
    [9701] = M.SzError,
    [9802] = M.SzConfigurationError,
    [9803] = M.SzConfigurationError,
    [9804] = M.SzError,
    [9805] = M.SzError,
    [9806] = M.SzError,
}

--- Look up the error class for a given Senzing error code.
-- Falls back to `SzError` if the code is not in the map.
-- @param error_code number The Senzing error code
-- @return table The error class to instantiate
function M.lookup_exception_class(error_code)
    return M.ENGINE_EXCEPTION_MAP[error_code] or M.SzError
end

return M
