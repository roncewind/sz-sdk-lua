package = "sz-sdk-lua"
version = "scm-1"
source = {
   url = "git+https://github.com/senzing-garage/sz-sdk-lua.git",
}
description = {
   summary = "Senzing SDK for Lua — entity resolution via LuaJIT FFI",
   detailed = [[
      Lua SDK for Senzing entity resolution. Wraps the Senzing C library
      (libSz.so) via LuaJIT FFI, providing idiomatic Lua access to all
      Senzing subsystems: Product, Engine, Config, Config Manager,
      Diagnostic, and Factory.
   ]],
   homepage = "https://github.com/senzing-garage/sz-sdk-lua",
   license = "Apache-2.0",
}
dependencies = {
   "lua == 5.1",  -- LuaJIT is Lua 5.1 compatible
}
build = {
   type = "builtin",
   modules = {
      ["sz"]                = "lua/sz/init.lua",
      ["sz.bindings"]       = "lua/sz/bindings.lua",
      ["sz.errors"]         = "lua/sz/errors.lua",
      ["sz.flags"]          = "lua/sz/flags.lua",
      ["sz.constants"]      = "lua/sz/constants.lua",
      ["sz.helpers"]        = "lua/sz/helpers.lua",
      ["sz.product"]        = "lua/sz/product.lua",
      ["sz.engine"]         = "lua/sz/engine.lua",
      ["sz.config"]         = "lua/sz/config.lua",
      ["sz.config_manager"] = "lua/sz/config_manager.lua",
      ["sz.diagnostic"]     = "lua/sz/diagnostic.lua",
      ["sz.factory"]        = "lua/sz/factory.lua",
   },
}
