---Utility Functions that focus on string mainpulation
---Apart of `ag_utils` library
---@author antglobes
local STRINGS = {}

--  Boolean Functions

---Check variable has type of string
---@author antglobes
---@param var any
---@return boolean
function STRINGS.is_string(var)
    return tostring(var) and type(var) == "string"
end

--- Check if pattern occurs only once within a string
---@author antglobes
---@type fun(str: string, pattern: string): boolean
function STRINGS.is_only_match(str, pattern)
	return true and STRINGS.all_matches(str, pattern) == 1 or false
end

--- Check string id for translation
---@author antglobes
---@type fun(str: string): boolean
function STRINGS.has_translation(str)
    return game.translate_string(str) ~= str
end

-- String Mainpulation

--- Get translation via string id
---@author NLTP ASHES
---@type fun(str: string, ...: any): string
function STRINGS.get_translation(str,...)
    if not STRINGS.has_translation(str) then return "No translation" end

    local string = game.translate_string(str)

    if (select('#',...) >= 1) then
        local i = 0
        local p = {...}
        local function sr()
            i = i + 1
            if (type(p[i]) == "userdata") then
                return "userdata"
            end
            return tostring(p[i])
        end
        string = string.gsub(string,"%%s",sr)
    end

    return string
end

--- Capitalise a string
---@author antglobes
---@type fun(str: string): string
function STRINGS.capitalise(str)
    return (str:gsub("^%l", string.upper))
end

--- Decapitalise a string
---@author antglobes
---@type fun(str: string): string
function STRINGS.decapitalise(str)
    return (str:gsub("^%l", string.lower))
end

--- Capitalise every word in a string
---@author antglobes
---@type fun(str: string): string
function STRINGS.sentence_case(str)
    local sentence = ""
     for word in string.gmatch(str, "%S+") do
        sentence = sentence.." ".. STRINGS.capitalise(word)
     end
    return sentence
end

---Change each char in a string to be uppercase
---@author antglobes
---@param str string
---@return string
function STRINGS.uppercase(str)
    return string.upper(str)
end

--- Split a string into tokens via separator
---@author antglobes
---@type fun(str: string, sep?: string): table
function STRINGS.split(str, sep)
    local tbl = {}
    if not sep then
        sep = "%s"
    end
    for ele in string.gmatch(str, "([^" .. sep .. "]+)") do
        tbl[#tbl + 1] = ele
    end
    return tbl
end

--- Search through a string for a pattern
---@author antglobes
---@type fun(str: string, pattern: string, limit?: number): table
function STRINGS.list_pattern_occurances(str, pattern, limit)
    local s = {}
    local function search(str, substr, callback, init)
       init = init or 1
       local first, last = str:find(substr, init)
       if first then
            if limit and first >= limit and init < limit then
                for i=1, #str, last do
                    s[#s + 1] = str:sub(i, i + first - 1)
                end
            end            
           --callback(str, first, last)
           return search(str, substr, callback, first + 1)
       end
    end
    search(str, pattern, printf)
    return s
end

--- Section a string into chunks every step
---@author antglobes
---@type fun(text: string, chunkSize: number): table
function STRINGS.split_by_chunk(text, chunkSize)
    local s = {}
    for i=1, #text, chunkSize do
        s[#s+1] = text:sub(i,i+chunkSize - 1)
    end
    return s
end

--- Section a string into chunks via ending marks
---@author antglobes
---@type fun(subtitle: string, CHAR_LIMT: number): table
function STRINGS.split_by_punc(subtitle, CHAR_LIMT)
	local tokens = STRINGS.list_pattern_occurances(subtitle, "[,!?.]", CHAR_LIMT)
	return #tokens >= 1 and tokens or {subtitle}
end

--- Replace every occurance of patterns found within a string
---@author antglobes
---@type fun(string: string, patterns: string, repl: string): string
function STRINGS.replace(string, patterns, repl)
	for _, pattern in pairs(patterns) do
		string = string:gsub(pattern, repl)
	end
	return string
end

--- Replace every slash with an underscore found within a string
---@author antglobes
---@type fun(string: string): string
function STRINGS.slashes_to_underscores(string)
	return STRINGS.replace(string, {"/", "\\"}, "_")
end

--- Remove every character except what's found in the pattern within a string
---@author antglobes
---@type fun(string: string, pattern: string): string
function STRINGS.exclude_str(string, pattern)
    if not string or not pattern then return end
	--pr(strformat("Finding %s in %s", pattern, string))
    local start, _end = string.find(string, pattern)
	if not (start or _end) then return false end
    local targ_str = {}

    for i=1, #string do
        if i < start or i > _end then
            table.insert(targ_str, i)
        end
    end

    local rlt_str = ""
    local min, max = math.min(unpack(targ_str)), math.max(unpack(targ_str))
    -- print("start end", start, _end)
    -- print("min max", min, max)
    
    if min > start and max > _end then
        return string.sub(string, min, max) 
    else
        if min < start then
            rlt_str = rlt_str .. string.sub(string, min, start - 1)   
        end

        if max > _end then
            rlt_str = rlt_str .. string.sub(string, _end + 1, max)  
        end
    end
    -- print(rlt_str)
    return rlt_str       
end

--- Remove every occurance of a pattern within a string
---@author antglobes
---@type fun(str: string, pattern: string, repl: string): string
function STRINGS.remove_pattern(str, pattern, repl)
	return str:gsub(pattern, repl)
end

--- Remove every occurance of a digit within a string
---@author antglobes
---@type fun(str: string, pattern: string, repl: string): string
function STRINGS.remove_digits(str, repl)
	return STRINGS.remove_pattern(str, "[%d]", repl)
end

--- Remove the digits at the end of a string
---@author antglobes
---@type fun(str: string, pattern: string, repl: string): string
function STRINGS.remove_end_digits(str, repl)
	return STRINGS.remove_pattern(str, '[%d+$]+', repl)
end

--- Remove the last underscore at the end of a string
---@author antglobes
---@type fun(str: string, pattern: string, repl: string): string
function STRINGS.remove_trailing_underscore(str, repl)
	return STRINGS.remove_pattern(str, '[_]$', repl)
end

--- Get a specific sub string embedded within a string
---@author antglobes
---@type fun(str: string, pattern: string, repl: string): string
function STRINGS.extract_str(str, pattern, repl)
	return STRINGS.remove_pattern(str, strformat("[^%s]", pattern), repl)
end

--- Get all matches of a pattern within a string
---@author antglobes
---@type fun(str: string, pattern: string): table
function STRINGS.all_matches(str, pattern)
	local m = {}
	for match in str:gmatch(pattern) do
		m[#m + 1] = match
	end
	return m
end

---Find all digits within a string
---@author antglobes
---@type fun(str: string, pattern: string): table
function STRINGS.find_digits(str, pattern)
    local nums = {}
    for m in string.gmatch(str, pattern or "(%d+)") do
        nums[#nums + 1] = tonumber(m)
    end
    return nums
end

--- Get the ending digits from the tail end of a string
---@author antglobes
---@type fun(str: string, pattern: string): table
function STRINGS.find_suffix_num(str)
	return STRINGS.find_digits(str, "(%d+)$")
end

return STRINGS