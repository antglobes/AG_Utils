local ag_tables = require "ag_utils.lib.tables"

---Utility Functions that focus on script lights
---Apart of `ag_utils` library
---@author antglobes
local SCRIPT_LIGHTS = {}

SCRIPT_LIGHTS.cache = {}

---@enum LANIMS
SCRIPT_LIGHTS.LANIMS = {
    halogen_broken = "light_galogen_br_01",
    halogen_broken_idle = "light_galogen_br_idle",
    halogen_idle = "light_galogen_idle"
}

---@enum SCRIPT_LIGHT_FIELDS
SCRIPT_LIGHTS.SCRIPT_LIGHT_FIELDS = {
    "color", 
    "shadow ",
    "volumetric",
    "volumetric_quality", 
    "volumetric_distance",
    "volumetric_intensity",
    "range", 
    "type", 
    "lanim", 
    "hud_mode", 
    "enabled", 
}

---Initalise a script light class
---@author antglobes
---@param data table
---@return table<script_light | vector>
function SCRIPT_LIGHTS.create_script_light(data)
    local sl = {}
    sl.pos = data["pos"]
    sl.dir = data["dir"]

    sl.light = script_light()
    sl.light.texture = data["texture"]
    sl.light.color = data["color"]
    sl.light.shadow = data["shadow"]
    sl.light.volumetric = data["volumetric"]
    sl.light.volumetric_quality = data["volumetric_quality"]
    sl.light.volumetric_distance = data["volumetric_distance"]
    sl.light.volumetric_intensity = data["volumetric_intensity"]
    sl.light.range = data["range"]
    sl.light.type = data["type"] -- 0 direct 1 point 2 spot 3 omnipart 4 reflected
    sl.light.lanim = data["lanim"]
    sl.light.lanim_brightness = data["brightness"]
    sl.light.hud_mode = data["hud_mode"]
    sl.light.enabled = data["enabled"]

    sl.light:set_position(sl.pos)
    sl.light:set_direction(sl.dir)
    return sl
end

---Check script light id is in the cache
---@author antglobes
---@param id number
---@return boolean
function SCRIPT_LIGHTS.in_SCRIPT_LIGHTS(id)
    return ag_tables.contains(SCRIPT_LIGHTS.cache, id, true)
end

---Check script light id is in the cache
---@author antglobes
---@param id number
---@param data table
---@return boolean
function SCRIPT_LIGHTS.init_script_light(id, data)
    if SCRIPT_LIGHTS.in_SCRIPT_LIGHTS(id) then return false end
    local sl = SCRIPT_LIGHTS.create_script_light(data)
    SCRIPT_LIGHTS.cache[id] = sl
    return true
end

---Changes the values for script_light fields
---@author antglobes
---@param id number
---@param data table
---@return boolean
function SCRIPT_LIGHTS.update_script_light(id, data)
    if SCRIPT_LIGHTS.in_SCRIPT_LIGHTS(id) then return end
    for k, v in pairs(data) do
        if ag_tables.contains(SCRIPT_LIGHTS.SCRIPT_LIGHT_FIELDS, k) then
            SCRIPT_LIGHTS.cache[id]["light"][k] = v
        else
            SCRIPT_LIGHTS.cache[id][k] = v
        end
    end
end

---Removes a script light if id is in the cache
---@author antglobes
---@param id number
---@return boolean
function SCRIPT_LIGHTS.remove_script_light(id)
    if SCRIPT_LIGHTS.in_SCRIPT_LIGHTS(id) then return end
    SCRIPT_LIGHTS.cache[id].enabled = false
    SCRIPT_LIGHTS.cache[id] = nil
end

---wrapper for init script light
---@author antglobes
---@param id number
---@param data table
---@return script_light
function SCRIPT_LIGHTS.spawn_script_light(id, data)    
    return SCRIPT_LIGHTS.init_script_light(id, data)   
end

--- Update script_light class per tick
---@author antglobes
function SCRIPT_LIGHTS.update_sl()
    if is_empty(SCRIPT_LIGHTS.cache) then return end
    for id, sl in pairs(SCRIPT_LIGHTS.cache) do
        if sl.light.enabled then
            sl.light:update()
        end
    end
end

return SCRIPT_LIGHTS