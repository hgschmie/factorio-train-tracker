----------------------------------------------------------------------------------------------------
--- Initialize this mod's globals
----------------------------------------------------------------------------------------------------

local const = require('lib.constants')

---@class tt.Mod
---@field other_mods table<string, string>?
---@field remote_apis table<string, string>
---@field settings ff2.ModSettings
---@field TrainTracker tt.TrainTracker
---@field Console tt.Console
---@field Gui tt.Gui
local This = {
    remote_apis = {
        ['space-exploration'] = 'space-exploration',
        ['RiftRail'] = 'rift-rail',
    },
    settings = require('lib.settings')
}

function This.boot()
    This.TrainTracker = require('scripts.train-tracker')
    This.Console = require('scripts.console')
    This.Gui = require('scripts.gui')
end

--------------------------------------------------------------------------------
-- Framework intializer
--------------------------------------------------------------------------------

---@return FrameworkConfig config
function This.framework_init()
    return {
        -- prefix is the internal mod prefix
        prefix = const.prefix,
        -- prefix for log messages
        log_prefix = const.log_prefix,
        -- name is a human readable name
        name = const.name,
        -- The filesystem root.
        root = const.root,
    }
end

--- Setup the global data structures
function This:init()
    -- init data
    if not storage.tt_data then
        storage.tt_data = {
            trains = {},
            ships = {},
            ticker = {},
        }
    end
end

---@return tt.Storage
function This.storage()
    return assert(storage.tt_data)
end

return This
