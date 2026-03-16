-- Library Imports

local ag_maths = require "ag_utils.lib.maths"

---Utility Functions that focus on debugging GIZMOS
---Apart of `ag_utils` library
---@author antglobes
local GIZMOS = {}

---@type table cache table to hold various fields
GIZMOS.cache = {}
---@type table cache table to hold various fields
GIZMOS.gizmo_id = 1

---Enum holding fcolors
GIZMOS.colors ={
    green = fcolor():set(0, 1, 0, 1),
    red   = fcolor():set(1, 0, 0, 1),
    blue  = fcolor():set(0, 0, 1, 1),
    white = fcolor():set(1, 1, 1, 1),
    black = fcolor():set(0, 0, 0, 1),
} 

---Draw a debug line between two positional vectors
---@author antglobes
---@param id number
---@param color fcolor
---@param start_pos vector
---@param end_pos vector
---@return DBG_ScriptObject.line
function GIZMOS.draw_line(id, color, start_pos, end_pos)
    local line = debug_render.add_object(id, DBG_ScriptObject.line):cast_dbg_line()
    line.color = GIZMOS.colors[color]
    line.point_a = start_pos
    line.point_b = end_pos
    GIZMOS.cache[id] = line
    return line
end

---Draw a cube 
---@author antglobes
---@param dist number
---@param height number
function vis_cube(dist, height)
    dist = dist or 5
    height = height or dist
    local points = ag_maths.create_cuboid(dist, height)
    for i=1, (#points/2) do
        --pr("Creating gizmo from %s to %s", vec_to_str(points[i]), vec_to_str(points[i+4]))
        local line_v = GIZMOS.draw_line(GIZMOS.gizmo_id, "green", points[i], points[i+4])
        line_v.visible = true
        GIZMOS.gizmo_id = GIZMOS.gizmo_id + 1

        local k = i+1 < 5 and i + 1 or 1
        local line_b = GIZMOS.draw_line(GIZMOS.gizmo_id, "red", points[i], points[k])
        line_b.visible = true
        GIZMOS.gizmo_id = GIZMOS.gizmo_id + 1

        local l = i+4 < 8 and i+4 + 1 or 5 
        local line_t = GIZMOS.draw_line(GIZMOS.gizmo_id, "blue", points[i+4], points[l])
        line_t.visible = true
        GIZMOS.gizmo_id = GIZMOS.gizmo_id + 1
    end
end

---Remove a gizmo
---@author antglobes
---@param kill boolean
function stop_cache(kill)
    kill = kill or false
    for id, gizmo in pairs(GIZMOS.cache) do
        gizmo.visible = false
        if kill then GIZMOS.cache[id] = nil end
    end
end

return GIZMOS