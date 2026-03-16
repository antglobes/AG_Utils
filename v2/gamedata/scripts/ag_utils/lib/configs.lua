---Utility Functions that focus on config files aka ini files delimetered by `.ltx`
---Apart of `ag_utils` library
---@author antglobes
local CONFIGS = {}

---Config File for medical items
CONFIGS.ini_medical = ini_file_ex("items\\items\\items_medical.ltx")
---Config File for drug items
CONFIGS.ini_drugs = ini_file_ex("items\\items\\items_drugs.ltx")
---Config File for drink items
CONFIGS.ini_drink = ini_file_ex("items\\items\\items_drink.ltx")
---Config File for items
CONFIGS.ini_manager = ini_file_ex("items\\settings\\itms_manager.ltx")
---Config File for food items
CONFIGS.ini_food = ini_file_ex("items\\items\\items_food.ltx")

---Return a lines of a section in a config files, as a table
---@param ini ini_file
---@param section string
---@return table<any, any>
function CONFIGS.get_section_lines(ini, section)
    local result = {}
    local ini = ini or ini_sys

    if ini:section_exist(section) == false then
        --printf("Section "..section.." was not found")
        return
    end

    local length = ini:line_count(section)
    --printf("Reading section "..section.." Lines: "..length)
    for i = 1,length do
        local res,key,value = ini:r_line(section,i)
        if key ~= nil and key ~= "" and value ~= nil and value ~= "" then       
            result[key] = value
        end        
    end

    return result
end

return CONFIGS