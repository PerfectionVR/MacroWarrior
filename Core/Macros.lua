-- The macros themselves: what one is called, what it says, and making, finding and
-- deleting it.
--
-- A stance macro belongs to an ability and a primary stance (the stance you stay
-- in). It casts the ability when your current stance allows it; otherwise it
-- switches to your primary stance, or, when the ability can't be used there, to the
-- stance that can. Press it again after the switch to cast.
--
--   Overpower Defense       #showtooltip Overpower
--                           /cast [stance:1] Overpower; Battle Stance
--   Hamstring Berserker     #showtooltip Hamstring
--                           /cast [stance:1/3] Hamstring; Berserker Stance
--
-- The game only writes macros to disk when the interface is loaded again or you log
-- out, so ns.unsaved is set by every change (UI/Reload.lua offers the reload).
local _, ns = ...

local ICON = 134400     -- the question mark: #showtooltip then shows the ability's icon
local NAME_LIMIT = 16   -- the macro window's limit on a name

-- Where to go when the ability can't be used in the primary stance: first choice
-- first. (Leaving Defensive, Battle comes first; a damage dealer leaves for the
-- other damage stance before Defensive.)
local ELSEWHERE = { { 3, 2 }, { 1, 3 }, { 1, 2 } }

-- The stance the macro switches to.
local function Target(stances, primary)
    if stances:find(tostring(primary), 1, true) then return primary end
    for _, number in ipairs(ELSEWHERE[primary]) do
        if stances:find(tostring(number), 1, true) then return number end
    end
    return primary
end

function ns.MacroBody(ability, primary, stances)
    local allowed = {}
    for number in stances:gmatch("%d") do
        allowed[#allowed + 1] = ns.StanceIndex(tonumber(number))
    end
    local target = ns.STANCES[Target(stances, primary)].name
    return ("#showtooltip %s\n/cast [stance:%s] %s; %s"):format(ability.name, table.concat(allowed, "/"), ability.name, target)
end

-- The full name ("Overpower Berserker") and the one that fits the game's limit
-- ("Overpower Zerk"). The full name is used unless the game cuts it (see WriteMacro).
function ns.MacroNames(ability, primary)
    local stance = ns.STANCES[primary]
    local full = ability.name .. " " .. stance.suffix
    if #full <= NAME_LIMIT then return full, full end
    local name = ability.short or ability.name
    for _, ending in ipairs({ stance.suffix, stance.cut }) do
        if #name + 1 + #ending <= NAME_LIMIT then return full, name .. " " .. ending end
    end
    local cut = name:sub(1, NAME_LIMIT - 1 - #stance.cut):gsub("%s+$", "")
    return full, cut .. " " .. stance.cut
end

-- In the text of an extra macro (Data/Extras.lua), $1, $2 and $3 stand for the
-- numbers of Battle, Defensive and Berserker Stance on the stance bar.
function ns.FillStances(text)
    return (text:gsub("%$(%d)", function(number) return tostring(ns.StanceIndex(tonumber(number))) end))
end

-- The macro's place in the game's list and its name there, or nil. A macro goes by
-- its full name, or by its short one where the game cuts names.
function ns.FindMacro(full, short)
    for _, name in ipairs({ full, short }) do
        local index = GetMacroIndexByName(name)
        if index and index > 0 then return index, name end
    end
    return nil
end

-- Makes the macro, or rewrites it when it is there already. Returns true and its
-- name, or false and why not.
function ns.WriteMacro(full, short, body)
    if InCombatLockdown() then return false, "Macros can't be changed in combat." end
    local db = ns.db
    local want = db.shortNames and short or full
    local index = ns.FindMacro(full, short)
    if index then
        local ok, moved = pcall(EditMacro, index, want, ICON, body)
        if not ok then return false, "The game refused to change the macro " .. want .. "." end
        index = type(moved) == "number" and moved or GetMacroIndexByName(want)
    else
        local general, own = GetNumMacros()
        if db.perCharacter then
            if own >= (MAX_CHARACTER_MACROS or 18) then
                return false, "This character's macro slots are full. Delete a macro, or save to the general macros (Settings)."
            end
        elseif general >= (MAX_ACCOUNT_MACROS or 120) then
            return false, "The general macro slots are full. Delete a macro, or save to this character's macros (Settings)."
        end
        local ok, made = pcall(CreateMacro, want, ICON, body, db.perCharacter and 1 or nil)
        if not (ok and made) and want ~= short then
            -- A name the game won't take at all: the short one from now on.
            ok, made = pcall(CreateMacro, short, ICON, body, db.perCharacter and 1 or nil)
            if ok and made then db.shortNames, want = true, short end
        end
        if not (ok and made) then return false, "The game refused to make the macro " .. want .. "." end
        index = made
    end
    -- The game cut the name: rename this one, and use the short names from now on.
    local saved = index and GetMacroInfo(index)
    if saved and saved ~= want and want ~= short then
        db.shortNames = true
        pcall(EditMacro, index, short, nil, nil)
        want = short
    end
    ns.unsaved = true
    return true, want
end

-- Returns true and the name of the macro that was deleted, or false and why not.
function ns.DeleteMacro(full, short)
    if InCombatLockdown() then return false, "Macros can't be changed in combat." end
    local index, name = ns.FindMacro(full, short)
    if not index then return false, "There is no such macro." end
    DeleteMacro(index)
    ns.unsaved = true
    return true, name
end
