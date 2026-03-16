---Utility Functions that focus on pda mapspots
---Apart of `ag_utils` library
---@author antglobes
local MAPSPOTS = {}

---Cache table to save various fields
MAPSPOTS.cache = {}

---Check if mapspot exist
---@author antglobes
---@param id number
---@param icon string
---@return boolean
function MAPSPOTS.has_mapspot(id, icon)
    return level.map_has_object_spot(id, icon) ~= 0 and MAPSPOTS.cache[id]
end

---Add a mapspot to the pda
---@author antglobes
---@param id number
---@param icon string
---@param text string
---@param hint? string
---@param override? boolean
function MAPSPOTS.add_mapspot(id, icon, text, hint, override)
    if MAPSPOTS.has_mapspot(id, icon) and override then
        MAPSPOTS.remove_mapspot(id, icon)
    end

    if not MAPSPOTS.has_map_spot(id, icon) then
        --pr("adding map spot: %s", icon)
        level.map_add_object_spot_ser(id, icon, text)
        MAPSPOTS.cache[id] = icon
    
        if hint then
            --pr("adding map spot hint for: %s", id)
            MAPSPOTS.add_mapspot_hint(id, icon, hint)
        end
    end
end

---Add a hint to a mapspot
---@author antglobes
---@param id number
---@param icon string
---@param hint string
function MAPSPOTS.add_mapspot_hint(id, icon, hint)
    level.map_change_spot_hint(id, icon, hint)
end

---Remove a mapspot from the pda
---@author antglobes
---@param id number
---@param icon string
function MAPSPOTS.remove_mapspot(id, icon)
    if not MAPSPOTS.has_mapspot(id, icon) then return end
    --set_debug_level("all")
    --pr("removing map spot %s for: %s", icon, id)
    level.map_remove_object_spot(id, icon)
    level.map_remove_object_spot(id, icon)
    MAPSPOTS.cache[id] = nil
end

---Remove all mapspots from the pda
---@author antglobes
---@param id number
function remove_all_mapspots(id)
    for id, icon in pairs(MAPSPOTS.cache) do
        MAPSPOTS.remove_mapspot(id, icon)
    end
end

---Update an existing mapspot with new values
---@author antglobes
---@param id number
---@param icon string
---@param text string
---@param hint? string
---@param override? boolean
function update_mapspot(id, icon, text, hint, override)
    if not MAPSPOTS.cache[id] then return end
    local old_icon = MAPSPOTS.cache[id]
    if icon~= old_icon then
        MAPSPOTS.remove_mapspot(id, old_icon)
        MAPSPOTS.add_mapspot(id, icon, text, hint, override)
    end
end

return MAPSPOTS