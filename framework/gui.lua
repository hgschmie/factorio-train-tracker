------------------------------------------------------------------------
-- Represents a single, open gui, loosely inspired by flib
------------------------------------------------------------------------
---@cast script +?
assert(script)

local util = require('util')

local table = require('stdlib.utils.table')

require('stdlib.utils.string')

------------------------------------------------------------------------
-- types
------------------------------------------------------------------------

---@alias framework.gui.element_definitions framework.gui.element_definition|framework.gui.element_definition[]

---@class framework.gui.custominput_data
---@field player_index integer player information
---@field input_name string the input event that was fired
---@field tick uint32 the tick for the event

---@class framework.gui.element_extras
---@field children framework.gui.element_definition[]? Children to add to this element.
---@field style_mods table<string, any>? Post-creation modifications to the element's style.
---@field elem_mods table<string, any>? Post-creation modifications to the element itself.
---@field drag_target string? Set the element's drag target to the element whose name matches this string. The drag target must be present in the UI component tree before assigning it.
---@field handler table<defines.events, string>? Handlers to assign to this element.
---@field elem_tags table<string, any>? Post-creation modifications to the element tags.

---@class framework.gui.definition.button: LuaGuiElement.add_param.button, framework.gui.element_extras

---@class framework.gui.definition.sprite_button: LuaGuiElement.add_param.sprite_button, framework.gui.element_extras

---@class framework.gui.definition.checkbox: LuaGuiElement.add_param.checkbox, framework.gui.element_extras

---@class framework.gui.definition.flow: LuaGuiElement.add_param.flow, framework.gui.element_extras

---@class framework.gui.definition.frame: LuaGuiElement.add_param.frame, framework.gui.element_extras

---@class framework.gui.definition.line: LuaGuiElement.add_param.line, framework.gui.element_extras

---@class framework.gui.definition.progressbar: LuaGuiElement.add_param.progressbar, framework.gui.element_extras

---@class framework.gui.definition.table: LuaGuiElement.add_param.table, framework.gui.element_extras

---@class framework.gui.definition.textfield: LuaGuiElement.add_param.textfield, framework.gui.element_extras

---@class framework.gui.definition.radiobutton: LuaGuiElement.add_param.radiobutton, framework.gui.element_extras

---@class framework.gui.definition.sprite: LuaGuiElement.add_param.sprite, framework.gui.element_extras

---@class framework.gui.definition.scroll_pane: LuaGuiElement.add_param.scroll_pane, framework.gui.element_extras

---@class framework.gui.definition.drop_down: LuaGuiElement.add_param.drop_down, framework.gui.element_extras

---@class framework.gui.definition.list_box: LuaGuiElement.add_param.list_box, framework.gui.element_extras

---@class framework.gui.definition.camera: LuaGuiElement.add_param.camera, framework.gui.element_extras

---@class framework.gui.definition.choose_elem_button: LuaGuiElement.add_param.choose_elem_button, framework.gui.element_extras

---@class framework.gui.definition.text_box: LuaGuiElement.add_param.text_box, framework.gui.element_extras

---@class framework.gui.definition.slider: LuaGuiElement.add_param.slider, framework.gui.element_extras

---@class framework.gui.definition.minimap: LuaGuiElement.add_param.minimap, framework.gui.element_extras

---@class framework.gui.definition.tab: LuaGuiElement.add_param.tab, framework.gui.element_extras

---@class framework.gui.definition.switch: LuaGuiElement.add_param.switch, framework.gui.element_extras

---@class framework.gui.definition.inventory: LuaGuiElement.add_param.inventory, framework.gui.element_extras

--- These four element types have no extra construction parameters.
---@class framework.gui.definition.common: LuaGuiElement.add_param.base, framework.gui.element_extras
---@field type "label"|"entity-preview"|"empty-widget"|"tabbed-pane"

--- One Factorio GUI element with the framework fields available on every variant.
---@alias framework.gui.single_element_definition
---| framework.gui.definition.button
---| framework.gui.definition.sprite_button
---| framework.gui.definition.checkbox
---| framework.gui.definition.flow
---| framework.gui.definition.frame
---| framework.gui.definition.line
---| framework.gui.definition.progressbar
---| framework.gui.definition.table
---| framework.gui.definition.textfield
---| framework.gui.definition.radiobutton
---| framework.gui.definition.sprite
---| framework.gui.definition.scroll_pane
---| framework.gui.definition.drop_down
---| framework.gui.definition.list_box
---| framework.gui.definition.camera
---| framework.gui.definition.choose_elem_button
---| framework.gui.definition.text_box
---| framework.gui.definition.slider
---| framework.gui.definition.minimap
---| framework.gui.definition.tab
---| framework.gui.definition.switch
---| framework.gui.definition.inventory
---| framework.gui.definition.common

--- A GUI tab element contains only a tab and content which in turn are definitions
---@class framework.gui.tab_element_definition
---@field tab framework.gui.single_element_definition To add a tab, specify `tab` and `content`
---@field content framework.gui.single_element_definition To add a tab, specify `tab` and `content`

---@alias framework.gui.element_definition framework.gui.single_element_definition|framework.gui.tab_element_definition

---@class framework.gui.create
---@field type string GUI type
---@field prefix string
---@field gui_events framework.gui_events? All known events for this GUI.
---@field custominput_events framework.custominput_events? Map of all known custom input events
---@field context framework.gui.context? Context element
---@field entity_id uint64? The entity for which a gui is created
---@field player_index integer

---@class framework.gui
---@field type string The GUI type for dispatching events.
---@field prefix string The internal prefix for all names.
---@field gui_events framework.gui_events All known events for this GUI.
---@field custominput_events framework.custominput_events All known custom inputs for this GUI.
---@field count number A running count for autogenerated names.
---@field ui_elements table<string, LuaGuiElement> All known elements in the UI.
---@field root LuaGuiElement? Root element of the tree.
---@field event_handlers table<defines.events, table<string, string>> -- map from the event to the handler name. The handler can not be stored here because it is not serializable
---@field entity_id integer? The entity for which the Gui has been opened
---@field player_index integer
---@field context framework.gui.context?
local FrameworkGui = {
    count = 0,
}

local FrameworkGui_MT = {
    __index = FrameworkGui
}

local event_handler_template = {
}

-- predefine arrays for all supported events
for name, id in pairs(defines.events) do
    ---@diagnostic disable-next-line: undefined-field
    if name:starts_with('on_gui_') then
        event_handler_template[id] = {}
    end
end

------------------------------------------------------------------------
-- helper methods
------------------------------------------------------------------------

---@return string gui_name
function FrameworkGui:generateName()
    self.count = self.count + 1
    return tostring(self.count)
end

--- Adds the internal prefix to the given name unless it is already prefixed.
---@param name string
---@return string prefixed name
function FrameworkGui:generateGuiName(name)
    if name.sub(1, #self.prefix) == self.prefix then
        return name
    else
        return self.prefix .. name
    end
end

--- Registers all defined handlers after a LuaGuiElement has been created.
---@param gui_element LuaGuiElement
---@param extras framework.gui.element_extras
function FrameworkGui:registerHandlers(gui_element, extras)
    if not extras.handler then return end

    local handlers = extras.handler
    local handler_name = gui_element.name

    for event, handler in pairs(handlers) do
        local event_handlers = self.event_handlers[event]
        assert(event_handlers, 'Handler for event ' .. tostring(event) .. ' is not supported!')
        assert(not event_handlers[handler_name], 'Already registered a handler for ' .. handler_name)
        event_handlers[handler_name] = handler
    end
end

------------------------------------------------------------------------


---@param tags Tags?
---@return Tags
function FrameworkGui:addTags(tags)

    local result = tags or {}
    -- must match the tag in gui_manager
    result['__GUI_TYPE'] = self.type

    return result
end

local extra_fields = {
    'children',    -- gui elements attached as children to this element
    'elem_mods',   -- set of attributes that should be set on the created LuaGuiElement
    'style_mods',  -- set of attributes that should be set on the LuaStyle field of the LuaGuiElement
    'elem_tags',   -- add an extra tag to the gui element
    'handler',     -- event handlers for this element
    'drag_target', -- drag target reference (must be another Gui element) when dragging an element
}

--- Creates a new LuaGuiElement from a Framework element definition. Any defined children will recursively created and attached.
---@param parent LuaGuiElement The parent element that this child will be attached to.
---@param child framework.gui.single_element_definition A gui element definition. May have additional children.
---@return LuaGuiElement gui_element The new gui element
function FrameworkGui:createChildElement(parent, child)
    ---@type framework.gui.element_extras
    local extras = {}

    for _, key in pairs(extra_fields) do
        extras[key] = child[key]
        child[key] = nil
    end

    child.name = self:generateGuiName(child.name or self:generateName())
    assert(not self.ui_elements[child.name], "A UI element named '" .. child.name .. "' was already defined!")

    local gui_element = parent.add(child)

    -- register with the framework.gui object
    self.ui_elements[child.name] = gui_element

    -- add tag for event dispatching
    local tags = gui_element.tags

    if extras.elem_tags then
        for key, value in pairs(extras.elem_tags) do
            tags[key] = value
        end
    end

    gui_element.tags = self:addTags(tags)

    -- process additional attributes

    if extras.style_mods then
        for key, value in pairs(extras.style_mods) do
            gui_element.style[key] = value
        end
    end

    if extras.elem_mods then
        for key, value in pairs(extras.elem_mods) do
            gui_element[key] = value
        end
    end

    if extras.drag_target then
        local drag_name = self:generateGuiName(extras.drag_target)
        local target = self.ui_elements[drag_name]
        assert(target, "Drag target '" .. extras.drag_target .. "' not found.")

        gui_element.drag_target = target
    end

    if extras.handler then
        self:registerHandlers(gui_element, extras)
    end

    if extras.children then
        self:addChildElements(gui_element, extras.children)
    end

    return gui_element
end

--- Adds a child in a new tab to an existing tab group.
---@param parent LuaGuiElement
---@param child framework.gui.tab_element_definition The elements that are added to the tab.
---@return LuaGuiElement gui_element The content of the tab.
function FrameworkGui:addTab(parent, child)
    local tab = self:createChildElement(parent, assert(child.tab))
    local gui_element = self:createChildElement(parent, assert(child.content))
    parent.add_tab(tab, gui_element)

    return gui_element
end

------------------------------------------------------------------------

--- Add a new child or children to the given GUI element.
---@param parent LuaGuiElement
---@param children framework.gui.element_definitions? The element definition, or an array of element definitions.
---@param existing_elements table<string, LuaGuiElement>? Optional set of existing GUI elements.
---@return LuaGuiElement? root The root for the child elements
function FrameworkGui:addChildElements(parent, children, existing_elements)
    assert(parent and parent.valid, 'Parent element is missing or invalid')

    if existing_elements then
        -- validate and move existing elements into the internal ui_elements array
        for _, element in pairs(existing_elements) do
            assert(element and element.valid)
            local gui_name = self:generateGuiName(element.name)

            assert(not self.ui_elements[gui_name], "A UI element named '" .. gui_name .. "' was already defined!")
            self.ui_elements[gui_name] = element
        end
    end

    if not children then return nil end

    -- If a single def was passed, wrap it in an array
    children = #children > 0
        and children --[[@as framework.gui.element_definition[] ]]
        or { children --[[@as framework.gui.element_definition ]] }

    ---@cast children framework.gui.element_definition[]
    local root
    for _, child in pairs(children) do
        ---@diagnostic disable-next-line: undefined-field
        assert(not child[1], 'children as arrays are not supported, use the children attribute!')

        ---@type LuaGuiElement
        local gui_element
        if child.type then
            ---@cast child framework.gui.single_element_definition
            gui_element = self:createChildElement(parent, child)
        elseif child.tab and child.content then
            ---@cast child framework.gui.tab_element_definition
            gui_element = self:addTab(parent, child)
        elseif table_size(child) > 0 then
            error('Invalid element: ' .. serpent.line(child))
        end
        root = root or gui_element
    end

    return root
end

------------------------------------------------------------------------

--- Creates a new framework.gui instance and registers it with the manager.
---@param map framework.gui.create parameters
---@return framework.gui gui A FrameworkGui instance that can be used for creating a Gui.
function FrameworkGui.create(map)
    ---@diagnostic disable-next-line: missing-fields
    ---@type framework.gui
    local gui = {
        -- elements
        count = 1,
        type = map.type,
        prefix = map.prefix,
        gui_events = map.gui_events or {},
        custominput_events = map.custominput_events or {},
        entity_id = map.entity_id,
        player_index = map.player_index,
        context = map.context,
        ui_elements = {},
        root = nil,
        event_handlers = util.copy(event_handler_template),
    }

    setmetatable(gui, FrameworkGui_MT)
    return gui
end

--- Finds a registered element in this Gui by name.
---@param name string
---@return LuaGuiElement? gui_element A registered gui element or nil.
function FrameworkGui:findElement(name)
    local ui_name = self:generateGuiName(name)
    return self.ui_elements[ui_name]
end

------------------------------------------------------------------------

--- Removes all children from an UI element
---@param name string The name of the UI element
---@return LuaGuiElement? ui_element The GUI element without children or nil.
function FrameworkGui:removeChildren(name)
    local ui_element = self:findElement(name)
    return self:removeChildrenAndHandlers(ui_element)
end

---@param ui_element LuaGuiElement?
---@return LuaGuiElement? ui_element The GUI element without children or nil.
function FrameworkGui:removeChildrenAndHandlers(ui_element)
    if ui_element then
        local child_names = util.copy(ui_element.children_names)
        if #child_names > 0 then
            for _, child_name in pairs(child_names) do
                if self.ui_elements[child_name] then
                    self:removeChildrenAndHandlers(self.ui_elements[child_name])
                end
                for _, event_handlers in pairs(self.event_handlers) do
                    event_handlers[child_name] = nil
                end
            end
        end

        ui_element.clear()
        table.remove_keys(self.ui_elements, child_names)
    end

    return ui_element
end

--- Replace the children of an UI element with a new set of children.
---@param name string The name of the UI element.
---@param children framework.gui.element_definitions
---@return LuaGuiElement? ui_element The GUI element with new children or nil.
function FrameworkGui:replaceChildren(name, children)
    local parent = self:removeChildren(name)
    if parent then
        self:addChildElements(parent, children)
    end

    return parent
end

script.register_metatable('framework_gui', FrameworkGui_MT)

return FrameworkGui
