-- Library Imports

local ag_strings = require "ag_utils.lib.strings"
local gts = ag_strings.get_translation

---Utility Functions that focus on smart terrians
---Apart of `ag_utils` library
---@author antglobes
local SMARTS = {}

---Get the smart terrain closest to a given position
---@author antglobes
---@deprecated
---@param pos vector
---@return game_object
function SMARTS._get_closest_smart(pos)
    local closest_smart_id = false
    local closest_dist
    for name, smart in pairs(SIMBOARD.smarts_by_names) do
        if simulation_objects.is_on_the_same_level(alife():actor(), smart) then
            local dist = smart.position:distance_to(pos or db.actor:position())
            local tbl = SIMBOARD.smarts[smart.id]
            if tbl and (not closest_smart_id or (dist < closest_dist)) then
                closest_smart_id = tbl.smrt.id
                closest_dist = dist
            end
        end
    end

    return SIMBOARD.smarts[closest_smart_id].smrt
end

---Get the smart terrain closest to a given position
---@author antglobes
---@param targ_obj game_object
---@param pos vector
---@param same_level boolean
---@param as_obj boolean
---@return game_object | table
function SMARTS.get_closest_smart(targ_obj, pos, same_level, as_obj)
    local closest_smart = false
    local closest_dist
    for name, smart in pairs(SIMBOARD.smarts_by_names) do
        if same_level and not simulation_objects.is_on_the_same_level(targ_obj, smart) then
            goto continue
        end
        local dist = smart.position:distance_to(pos)
        local tbl = SIMBOARD.smarts[smart.id]
        if tbl and (not closest_smart or (dist < closest_dist)) then
            closest_smart = as_obj and SIMBOARD.smarts[tbl.smrt.id].smrt or smart
            closest_dist = dist
            -- printf("new closest smart: %s, dist:%s", closest_smart:name(), closest_dist)
        end
        ::continue::
    end
    
    return closest_smart
end

---Get the section or the name of a smart
---@author antglobes
---@param smart? table|game_object
---@param pos? vector
---@param as_sect boolean
---@return string
function SMARTS.get_smart_name(smart, pos, as_sect)
    pos = pos or db.actor:position()
    smart = smart or SMARTS.get_closest_smart(pos)
    local smart_name = smart:name()
    if as_sect then
        return smart_name
    end
    return gts(smart_name)
end

---Get the positional info about a smart terrain
---@author antglobes
---@param targ_smart table|game_object
---@return table[string, vector|number|string]
function SMARTS.get_smart_info(targ_smart)
    for name, smart in pairs(SIMBOARD.smarts_by_names) do
        if smart:name() == targ_smart:name() then
            return {
                pos=smart.position or SIMBOARD.smarts[smart.id].smrt:position(),
                lvid=smart.m_level_vertex_id,
                gvid=smart.m_game_vertex_id,
                name=smart:name(),
                xml=gts,
                radius=SMARTS.get_smart_radius(smart),
                id=smart.id
            }
        end
    end
end

--- Check whether the given smart is within a structure
---@author antglobes
---@param smart table|game_object
---@return boolean
function SMARTS.is_inside(smart)
    -- From XCVB's Toxic Air Addon
    local safe_smarts = {
        --dead city
            ["cit_killers"] = true,
            ["cit_killers_vs_bandits"] = true,
        --pripyat
            ["pri_monolith"] = true,
            ["mlr_terrain"] = true,
        --pripyat outskirts
            ["pri_a18_smart_terrain"] = true,
            ["pri_a16_mlr_copy"] = true,
            ["pri_a16"] = true,
            ["pri_a17"] = true,
        --mil warehouse
            ["mil_smart_terrain_7_10"] = 51,
            ["mil_smart_terrain_7_7"] = 71,
            ["mil_smart_terrain_7_12"] = 60,
            ["mil_smart_terrain_7_8"] = 56,
        --yantar
            ["yan_smart_terrain_6_4"] = 51,
        --agroprom
            ["agr_smart_terrain_1_6_near_1"] = true,
            ["agr_smart_terrain_1_6_near_2"] = true,
            ["agr_smart_terrain_1_6"] = true,
            ["agr_smart_terrain_4_4_near_2"] = true,
            ["agr_smart_terrain_4_4_near_3"] = true,
            ["agr_smart_terrain_4_4_near_1"] = true,
            ["agr_smart_terrain_4_4"] = true,
        --garbage
            ["gar_smart_terrain_3_5"] = true,
            ["gar_smart_terrain_5_2"] = true,
        --dark valley
            ["val_smart_terrain_7_4"] = true,
            ["val_smart_terrain_7_3"] = true,
            ["val_smart_terrain_7_5"] = true,
            ["val_smart_terrain_8_6"] = true,
        --darkscape
            ["ds2_domik_st"] = true,
        --escape
            ["esc_smart_terrain_5_7"] = true,
            ["esc_smart_terrain_2_12"] = true,
        --marsh
            ["mar_smart_terrain_10_5"] = true,
            ["mar_smart_terrain_3_3"] = true,
            ["mar_smart_terrain_doc"] = true,
            ["mar_smart_terrain_base"] = true,
        --zaton
            ["zat_stalker_base_smart"] = true,
            ["zat_b18"] = 12,
            ["zat_b40_smart_terrain"] = true,
        -- jupiter
            ["jup_a6"] = true,
            ["jup_b41"] = true,
        -- bar
            ["bar_zastava"] = true,
            ["bar_visitors"] = true,
            ["bar_zastava_2"] = true,
            ["bar_dolg_general"] =  true,
            ["bar_dolg_bunker"] =  true,
        -- red forest
            ["red_smart_terrain_3_2"] = true,
    }
    return safe_smarts[smart:name()]
end

---Check if smart is not inside a structure
---@author antglobes
---@param smart table|game_object
---@return boolean
function SMARTS.is_outside(smart)
    return not SMARTS.is_inside(smart)
end

---Get the radius of a smart
---@author antglobes
---@deprecated
---@param smart table|game_object
---@return number
function SMARTS._get_smart_radius(smart)
    local smart_pos = smart:position()
    local smart_name = smart:name()
    local r = 0
    local max_dist = 45
    for i=0, max_dist do
        smart_pos.x = smart_pos.x + i
        local new_smart = SMARTS._get_closest_smart(smart)
        r = i
        if i == max_dist or new_smart:name() ~= smart_name then break end
    end
    return r
end

---Get the radius of a smart
---@author antglobes
---@param smart table
---@return number
function SMARTS.get_smart_radius(smart)
    local smart_pos = smart.position
    local smart_name = SIMBOARD.smarts[smart.id].smrt:name()
    local smart_name_xml = gts(smart_name)
    --printf("Getting radius for: %s", smart_name)
    local r = 0
    local max_dist = 300
    for i=1, max_dist do
        smart_pos.z = smart_pos.z + i
        local new_smart = SMARTS.get_closest_smart(smart, smart_pos, true)
        r = i
        --printf("new radius:%s, new smart:%s, level name:%s", r, new_smart and new_smart:name() or "not found", smart_to_level_name(new_smart))
        if i == max_dist or (new_smart and new_smart:name() ~= smart_name) then break end
    end
    --printf("final radius: %s\n", r)
    return r
end

---Get the level name of a smart
---@author antglobes
---@param smart table
---@return string
function SMARTS.smart_to_level_name(smart)
    local cvertex = game_graph():vertex(smart.m_game_vertex_id)
    local lvl_name = alife():level_name(cvertex:level_id())
    return lvl_name
end

return SMARTS