---@meta

---@class tt.FreightItem
---@field type 'item'|'fluid'
---@field name string
---@field quality string?
---@field count number

---@alias tt.Freight table<string, tt.FreightItem>

---@class tt.TrainInfo
---@field last_state defines.train_state?      Last state seen for the train. Updated continously
---@field last_station LuaEntity?              Last observed stop
---@field current_station LuaEntity?           Current train stop
---@field current_is_temporary boolean?
---@field current_signal LuaEntity?            Current signal where the train stops
---@field current_distance number?             Total distance that the train will travel between two stops
---@field next_station (LuaEntity|string)?     Next station anticipated
---@field last_tick integer                    Last recorded event tick
---@field last_tick_state defines.train_state? Train state when the last event tick was recorded. Different from last_state
---@field total_distance number                Total distance stat (in ticks)
---@field total_runtime integer                Total runtime stat (in ticks)
---@field total_waittime integer               Total wait time stat (in ticks)
---@field signal_waittime integer              Total signal wait time stat (in ticks)
---@field stop_waittime integer                Total stop wait time stat (in ticks)
---@field train_name string?                   Current train name
---@field train_id integer                     Current train id
---@field current_freight tt.Freight           Current freight on the train
---@field total_freight tt.Freight             Total freight moved by the train
---@field total_stop_count integer?            Number of times stopped at train stop
---@field total_signal_count integer?          Number of times stopped at a signal
---@field lock_time integer?                   Lock timestamp to protect from deletion (needed for teleport)

---@class tt.Ticker
---@field entity_type string?
---@field last_tick_index integer?

---@class tt.TabState
---@field tab_index integer?
---@field sort tt.SortColumn
---@field sort_mode table<tt.SortColumn, boolean>
---@field limit tt.limit_dropdown
---@field filter tt.filter_dropdown
---@field search string

---@class tt.PlayerStorage : table<string, any>
---@field tab_state table<string, tt.TabState>
---@field tab string
---@field toggle boolean?

---@class tt.GuiPane
---@field init fun(): tt.TabState
---@field getGui fun(gui: framework.gui) : framework.gui.element_definition[]
---@field onSort fun(event: EventData.on_gui_checked_state_changed, gui: framework.gui)
---@field onClickEntity fun(event: EventData.on_gui_click, gui: framework.gui)
---@field onClickLastStation fun(event: EventData.on_gui_click, gui: framework.gui)
---@field onClickCurrentStation fun(event: EventData.on_gui_click, gui: framework.gui)
---@field onClickNextStation fun(event: EventData.on_gui_click, gui: framework.gui)
---@field updateGuiPane fun(gui: framework.gui, tab_name: string): boolean
---@field refreshGuiPane fun(gui: framework.gui, tab_name: string): boolean

---@alias tt.DropDownFunction fun(train_info: tt.TrainInfo, entity_type: string, player: LuaPlayer): string?

---@class (partial) FactorioStorage
---@field tt_data tt.Storage?
storage = {}

---@class tt.Storage
---@field trains table<integer, tt.TrainInfo>
---@field ships table<integer, tt.TrainInfo>
---@field ticker tt.Ticker
