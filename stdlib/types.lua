---@meta
----------------------------------------------------------------------------------------------------
--- stdlib types
----------------------------------------------------------------------------------------------------

---@class (partial) FactorioStorage
---@field forces table<string, stdlib.ForceData>?
---@field players table<integer, stdlib.PlayerData>?
---@field surfaces table<integer, stdlib.SurfaceData>?
---@field _print_queue string[]?
storage = {}

---@class stdlib.ForceData: table<string, any>
---@field index string
---@field name string

---@class stdlib.PlayerData: table<string, any>
---@field index integer
---@field name string
---@field force string

---@class stdlib.SurfaceData: table<string, any>
---@field index integer
---@field name string
