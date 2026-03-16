---Utility Functions that focus on colour mainpulation in argb and fcolor format
---Apart of `ag_utils` library
---@author antglobes
local COLOURS = {}
COLOURS.clr_cache = {}

---Get vanilla colour
---@author antglobes
---@param name string
---@return string
function COLOURS.get_colour(name)
    return utils_xml.get_color(name)
end

--- Returns XML valid colour string
---@author antglobes
---@param name string
---@return string
function COLOURS.get_colour_string(name)
    return strformat("%c[%s]", name)
end

--- Get colour based on medpack's condition
---@author antglobes
---@param condition number
---@return string
function COLOURS.get_condition_colour(condition)
    condition = round(condition * 100)
    if condition > 75 then
        return COLOURS.get_colour_string("d_green")
    elseif condition <= 75 and condition >= 50  then
        return COLOURS.get_colour_string("pda_yellow")
    elseif condition < 50 and condition > 25 then
        return COLOURS.get_colour_string("d_orange")
    else
        return COLOURS.get_colour_string("d_red")
    end
end

---Change the alpha of an argb value represented as a 32 bit float
---@author antglobes
---@param clr number
---@param a number
---@return number
function COLOURS.change_alpha(clr, a)
    if not clr and a ~= nil then return end

    if not COLOURS.clr_cache[clr .. "_" .. a] then
        local b = bit.band(clr, 255)
        local g = bit.band(bit.rshift(clr, 8), 255)
        local r = bit.band(bit.rshift(clr, 16), 255)
        COLOURS.clr_cache[clr .. "_" .. a] = GetARGB(a, r, g, b)
    end

    return COLOURS.clr_cache[clr .. "_" .. a]
end

---Get an argb value represented as a 32 bit number or as a table from a float
---@author antglobes
---@param clr number
---@param as_table boolean
---@return number|table
function COLOURS.float2argb(clr, as_table)
    local argb = {
        [1] = bit.band(bit.rshift(clr, 24), 255),
        [2] = bit.band(bit.rshift(clr, 16), 255),
        [3] = bit.band(bit.rshift(clr, 8), 255),
        [4] = bit.band(clr, 255)
    }
    if as_table then
        return argb
    end
    return GetARGB(argb[1], argb[2], argb[3], argb[4])
end

-- Converting default_rgb to colorblind safe default_rgb
-- Sourced from https://create.roblox.com/store/asset/6219049766/rgbToColorblindRgb?assetType=Model&externalSource=www
COLOURS.colourblind_transform_matrices = {
	Normal = {
		R = {100, 0, 0},
		G = {0, 100, 0},
		B = {0, 0, 100}
	},
	Achromatopsia = {
		R = {29.9, 58.7, 11.4},
		G = {29.9, 58.7, 11.4},
		B = {29.9, 58.7, 11.4}
	},
	Achromatomaly = {
		R = {61.8, 32, 6.2},
		G = {16.3, 77.5, 6.2},
		B = {16.3, 32.0, 51.6}
	},
	Deuteranopia =  {
		R = {62.5, 37.5, 0},
		G = {70, 30, 0},
		B = {0, 30, 70}},
	Deuteranomaly = {
		R = {80, 20, 0},
		G = {25.833, 74.167, 0},
		B = {0, 14.167, 85.833}
	},
	Protanopia = {
		R = {56.667, 43.333, 0},
		G = {55.833, 44.167, 0},
		B =  {0, 24.167, 75.833}},
	Protanomaly = {
		R = {81.667, 18.333, 0},
		G = {33.333, 66.667, 0},
		B = {0, 12.5, 87.5}
	},
	Tritanopia = {
		R = {95, 5, 0},
		G = {0, 43.333, 56.667},
		B = {0, 47.5, 52.5}
	},
	Tritanomaly = {
		R = {96.667, 3.333, 0},
		G = {0, 73.333, 26.667},
		B = {0, 18.333, 81.667}
	},
}

---Get Transformation Matrix depending on the colourblind type
---@author antglobes
---@param matrix_name string
---@return table
function COLOURS.get_colourblind_transform_matrix(matrix_name)
    return COLOURS.colourblind_transform_matrices[matrix_name]
end

---Get a colour according to a specific colourblindness type
---@author antglobes
---@param matrix_name string
---@param r number
---@param g number
---@param b number
---@return number, number, number
function COLOURS.get_colourblind_default_rgb(matrix_name, r, g, b)
    local default_rgb = {0, 0, 0}
    if r == nil or g == nil or b == nil then
		return unpack(default_rgb)
	end
		
	if type(r) ~= 'number' or type(g) ~= 'number' or type(b) ~= 'number' then
		return unpack(default_rgb)
	end

    local matrix_entry = COLOURS.get_colourblind_transform_matrix(matrix_name)

    local converted_rgb_channel_vals = {
        (r * matrix_entry.R[1] / 100.0) + (g * matrix_entry.R[2] / 100.0) + (b * matrix_entry.R[3] / 100.0),
        (r * matrix_entry.G[1] / 100.0) + (g * matrix_entry.G[2] / 100.0) + (b * matrix_entry.G[3] / 100.0),
        (r * matrix_entry.B[1] / 100.0) + (g * matrix_entry.B[2] / 100.0) + (b * matrix_entry.B[3] / 100.0)
    }

    for idx = 1, 3 do
		converted_rgb_channel_vals[idx] = math.min(converted_rgb_channel_vals[idx], 255) -- to prevent invalid ranges
	end

    return unpack(converted_rgb_channel_vals)
end

-- HSL + HSV Conversion to and from rgb
-- Sourced from https://github.com/EmmanuelOga/columns/blob/master/utils/color.lua
-- Modified to accept alpha channel

---Table of <string, table<r, g, b>> values taken from utils_xml
COLOURS.clr_table = {
    -- Additional COLOURS
    ["black"]       = {0, 0, 0},
    ["blue"]        = {34, 106, 226},
    ["magenta"]     = {209, 74, 169},

    -- Base Game COLOURS
	["white"]       = {255,255,255},
	["green"]       = {0,255,0},
	["yellow"]      = {255,255,0},
	["red"]         = {255,0,0},
	["orange"]      = {250,150,0},
	["d_orange"]    = {238,153,26},
	["d_red"]       = {204,0,51},
	["d_cyan"]      = {153,255,255},
	["d_purple"]    = {93,0,116},
	["d_green"]     = {51,255,102},
	["d_blue"]      = {100,100,255},	
	["ui_gray_1"]   = {170,170,170},
	["ui_gray_2"]   = {140,140,140},
	["pda_green"]   = {56,209,115},
	["pda_blue"]    = {56,166,209},
	["pda_yellow"]  = {209,209,56},
	["pda_white"]   = {250,250,250},
}

---Set the opacity of a colour from clr_table
COLOURS.clr_table_opacity = {
    -- Additional COLOURS
    ["black"]       = function(opacity) return GetARGB(opacity, 0, 0, 0) end,
    ["blue"]        = function(opacity) return GetARGB(opacity, 34, 106, 226) end,
    ["magenta"]     = function(opacity) return GetARGB(opacity, 209, 74, 169) end,

    -- Base Game COLOURS
	["white"]       = function(opacity) return GetARGB(opacity,255,255,255) end,
	["green"]       = function(opacity) return GetARGB(opacity,0,255,0) end,
	["yellow"]      = function(opacity) return GetARGB(opacity,255,255,0) end,
	["red"]         = function(opacity) return GetARGB(opacity,255,0,0) end,
	["orange"]      = function(opacity) return GetARGB(opacity,250,150,0) end,
	["d_orange"]    = function(opacity) return GetARGB(opacity,238,153,26) end,
	["d_red"]       = function(opacity) return GetARGB(opacity,204,0,51) end,
	["d_cyan"]      = function(opacity) return GetARGB(opacity,153,255,255) end,
	["d_purple"]    = function(opacity) return GetARGB(opacity,93,0,116) end,
	["d_green"]     = function(opacity) return GetARGB(opacity,51,255,102) end,
	["d_blue"]      = function(opacity) return GetARGB(opacity,100,100,255) end,	
	["ui_gray_1"]   = function(opacity) return GetARGB(opacity,170,170,170) end,
	["ui_gray_2"]   = function(opacity) return GetARGB(opacity,140,140,140) end,
	["pda_green"]   = function(opacity) return GetARGB(opacity,56,209,115) end,
	["pda_blue"]    = function(opacity) return GetARGB(opacity,56,166,209) end,
	["pda_yellow"]  = function(opacity) return GetARGB(opacity,209,209,56) end,
	["pda_white"]   = function(opacity) return GetARGB(opacity,250,250,250) end,
}

---Table containing functions to set the opacity of faction_to_colour table
COLOURS.faction_to_colour_opacity = {
    ["stalker"]     = function(opacity) return GetARGB(opacity, 241, 196, 15) end,
    ["csky"]        = function(opacity) return GetARGB(opacity, 0, 191, 255) end,
    ["bandit"]      = function(opacity) return GetARGB(opacity, 194, 125, 14) end,
    ["army"]        = function(opacity) return GetARGB(opacity, 118, 139, 5) end,
    ["killer"]      = function(opacity) return GetARGB(opacity, 61, 104, 145) end,
    ["monolith"]    = function(opacity) return GetARGB(opacity, 33, 148, 150) end,
    ["ecolog"]      = function(opacity) return GetARGB(opacity, 122, 199, 184)end,
    ["dolg"]        = function(opacity) return GetARGB(opacity, 178, 34, 34) end,
    ["freedom"]     = function(opacity) return GetARGB(opacity, 34, 139, 34) end,
    ["greh"]        = function(opacity) return GetARGB(opacity, 14, 1, 1) end,
    ["renegade"]    = function(opacity) return GetARGB(opacity, 168, 67, 0) end,
    ["isg"]         = function(opacity) return GetARGB(opacity, 184, 102, 135) end,
    ["monster"]     = function(opacity) return GetARGB(opacity, 74, 46, 16) end,
    ["default"]     = function(opacity) return GetARGB(opacity, 250, 250, 250) end,
}

---Each faction's colour in rgb format
COLOURS.faction_to_colour = {
    ["stalker"]     = {241, 196, 15},
    ["csky"]        = {0, 191, 255},
    ["bandit"]      = {194, 125, 14},
    ["army"]        = {118, 139, 5},
    ["killer"]      = {61, 104, 145},
    ["monolith"]    = {33, 148, 150},
    ["ecolog"]      = {122, 199, 184},
    ["dolg"]        = {178, 34, 34},
    ["freedom"]     = {34, 139, 34},
    ["greh"]        = {14, 1, 1},
    ["renegade"]    = {168, 67, 0},
    ["isg"]         = {184, 102, 135},
    ["monster"]     = {74, 46, 16},
    ["default"]     = {250, 250, 250},
}

return COLOURS