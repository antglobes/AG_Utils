-- Code Sourced from: Thial, Reworked for sound objects by Antglobes

---========================================================
---Created by Thial#0001
---Date 26.01.2023
---
---Credit to Igigog#6387 for the CreateTimeEvent idea
---for removing the SOUNDS automatically by themselves
---========================================================

---Utility Functions that focus on sound mainpulation
---Apart of `ag_utils` library
---@author antglobes
---Adapted from the work of Thial
local SOUNDS = {}

---The cache collection used for storing the SOUNDS
SOUNDS.cache = { }

---The emergency timeout for SOUNDS that weren't given a timeout
---but don't have a time limit configured on them which will result
---in them playing forever with 0 SOUNDS.
---To clean those SOUNDS from memory a fallback timeout has to be used.
SOUNDS.fallback_timeout = 60000

---Gets the SOUNDS_object by the sound's id
---@param id string The id of the sound
---@return SOUNDS_object or nil
function SOUNDS.get(id)
    if id == nil or id == "" or SOUNDS.cache[id] == nil then
        return nil
    end

    return SOUNDS.cache[id].object
end

---Adds a new sound to the cache
---@param path string - The path of the sound
---@param position vector - The position on which the sound should be created
---@param timeout number - The amount of milliseconds after which the sound
---will be forcefully removed if it wasn't already. If this value is nil the sound
---will be removed once its done playing. (Make sure that the sound has a time limit set)
---@return string The id of the newly cached sound
function SOUNDS.add(game_object, path, position, vol, props)
    if path == nil or path == "" then
        log("[sound cache]: Invalid path")
        return nil
    end
    if position == nil then
        log("[sound cache]: Invalid position]")
        return nil
    end

    local time = time_global()
    local id = "sound" .. '_' .. time .. '_'
    for i=1, 5 do
        id = id .. math.random(0,9)
    end
    local snd = sound_object(path)
    SOUNDS.cache[id] = {
        object = snd,
        timeout = time + snd:length(),
        path = path,
        pos = position,
        props = props
    }
    --local timeout = time + SOUNDS.cache[id].object:length() or fallback_timeout
    --SOUNDS.cache[id].timeout = timeout 
    SOUNDS.cache[id].object:play_at_pos(game_object, position, 0, props)
    SOUNDS.cache[id].object.volume = vol or 0.7

    log("[sound_cache] Added: " .. id)    
    return id
end

---Removes a sound from the cache
---@param id string - The id of the sound
function SOUNDS.remove(id)
    if id == nil or id == "" then
        log("[sound_cache] Invalid Id")
        return
    end

    if SOUNDS.cache[id] ~= nil then
        log("[sound_cache] Attempting to remove: "..id)
        SOUNDS.cache[id].object:stop()
        SOUNDS.cache[id] = nil
        log("[sound_cache] Removed: "..id)
        return
    end    
    log("[sound_cache] Failed to remove: " .. id)
end

---Moves the sound to a new position
---@param id string - The id of the sound
---@param position vector - The new position to move the sound to
function SOUNDS.move_to(id, position)
    if id == nil or id == "" or position == nil then
        return
    end

    if SOUNDS.cache[id] ~= nil and SOUNDS.cache[id].object:playing() == true then
        SOUNDS.cache[id].object:move_to(position, vector():set(0,0,0))
    end
end

function SOUNDS.evaluate()
    if is_empty(SOUNDS.cache) then return end
    for id, details in pairs(SOUNDS.cache) do
        local tg = time_global()
        local snd = details.object
        if 
            not snd
            or snd and (
                not snd:playing()
                or tg >= details.timeout 
            )
        then
            SOUNDS.remove(id)
        end
    end
end