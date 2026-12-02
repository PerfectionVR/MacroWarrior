-- Everything that is asked of the game about spells and stances. The calls are
-- wrapped, so a client that lacks one (or hides its answer) falls back on the data
-- in Data/Abilities.lua instead of raising an error.
local _, ns = ...

local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

-- The id and icon of a spell by name, or nil when it isn't in the spellbook: the
-- game only answers by name for spells the character has.
function ns.SpellInfo(name)
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, name)
        if ok and type(info) == "table" and info.spellID then return info.spellID, info.iconID end
    elseif GetSpellInfo then
        local ok, found, _, icon, _, _, _, id = pcall(GetSpellInfo, name)
        if ok and found and id then return id, icon end
    end
    return nil
end

local function SpellName(id)
    if C_Spell and C_Spell.GetSpellName then
        local ok, name = pcall(C_Spell.GetSpellName, id)
        return ok and name or nil
    elseif GetSpellInfo then
        local ok, name = pcall(GetSpellInfo, id)
        return ok and name or nil
    end
end

-- The number a macro's [stance:N] takes for one of our stances (1 Battle,
-- 2 Defensive, 3 Berserker): its place on the stance bar. For a warrior with all
-- three that is the same number, and it is what is used when the bar can't be read.
function ns.StanceIndex(number)
    local wanted = ns.STANCES[number].name
    local ok, count = pcall(GetNumShapeshiftForms)
    if ok and type(count) == "number" then
        for index = 1, count do
            local read, _, _, _, id = pcall(GetShapeshiftFormInfo, index)
            if read and id and SpellName(id) == wanted then return index end
        end
    end
    return number
end

-- "Requires %s" as a pattern that catches what is required.
local required = (SPELL_REQUIRED_FORM or "Requires %s"):gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0")
required = "^" .. required:gsub("%%s", "(.+)") .. "$"

-- The stances a spell's tooltip asks for, as in Data/Abilities.lua ("13"), or nil
-- when the tooltip names none.
local function ReadTooltip(id)
    if not (C_TooltipInfo and C_TooltipInfo.GetSpellByID) then return nil end
    local data = C_TooltipInfo.GetSpellByID(id)
    if type(data) ~= "table" or type(data.lines) ~= "table" then return nil end
    for _, line in ipairs(data.lines) do
        local text = line.leftText
        local need = type(text) == "string" and text:match(required)
        if need then
            local stances = ""
            for number, stance in ipairs(ns.STANCES) do
                if need:find(stance.name, 1, true) then stances = stances .. number end
            end
            if stances ~= "" then return stances end
        end
    end
    return nil
end

local read = {} -- spell id -> stances read from its tooltip, or false

function ns.ForgetTooltips()
    wipe(read)
end

-- How many abilities had their stances read from the game, for the settings page.
function ns.TooltipCount()
    local count = 0
    for _, stances in pairs(read) do
        if stances then count = count + 1 end
    end
    return count
end

-- The stances an ability can be used in: the game's word when it gives one.
local function Stances(ability, id)
    if id then
        local found = read[id]
        if found == nil then
            local ok, stances = pcall(ReadTooltip, id)
            found = ok and stances or false
            read[id] = found
        end
        if found then return found end
    end
    return ability.stances
end

-- Every ability that needs a stance, in the order of Data/Abilities.lua:
--   { ability, stances, known (it is in the spellbook), icon }
function ns.ListAbilities()
    local list = {}
    for _, ability in ipairs(ns.ABILITIES) do
        local id, icon = ns.SpellInfo(ability.name)
        local stances = Stances(ability, id)
        if stances ~= "" and stances ~= "123" then
            list[#list + 1] = { ability = ability, stances = stances, known = id ~= nil, icon = icon or ability.icon or QUESTION }
        end
    end
    return list
end

-- "13" as "Battle, Berserker".
function ns.StanceNames(stances)
    local names = {}
    for number in stances:gmatch("%d") do
        names[#names + 1] = ns.STANCES[tonumber(number)].label
    end
    return table.concat(names, ", ")
end
