-- A stance's page: every ability that needs a stance, as a macro for a warrior who
-- stays in this one. A row's square is lit once its macro is made.
--   click         makes the macro; once it is made, picks it up to drop on a bar
--   shift-click   writes the macro again
--   right-click   deletes it
local _, ns = ...
local UI = ns.UI

local function Report(ok, message, done)
    if ok then ns.Print(done:format(message)) else ns.Print(message) end
    ns.Refresh()
end

local function Click(entry, primary, mouse)
    local ability = entry.ability
    if not entry.known then
        return ns.Print(ability.name .. " isn't in your spellbook yet.")
    end
    local index, name = ns.FindMacro(ability, primary)
    if mouse == "RightButton" then
        if index then
            local ok, message = ns.DeleteMacro(ability, primary)
            Report(ok, message, "Deleted %s.")
        end
    elseif not index or IsShiftKeyDown() then
        local ok, message = ns.MakeMacro(ability, primary, entry.stances)
        Report(ok, message, index and "Wrote %s again." or "Made %s. Click it again to pick it up.")
    elseif InCombatLockdown() then
        ns.Print("Leave combat to put a macro on your bars.")
    else
        PickupMacro(name)
    end
end

local function Tip(entry, primary)
    local ability = entry.ability
    return function()
        local theme = ns.db.theme
        local muted = UI.Hex(theme.muted)
        if not entry.known then
            return { muted .. "Not in your spellbook yet.|r" }
        end
        local index, name = ns.FindMacro(ability, primary)
        local full, short = ns.MacroNames(ability, primary)
        local lines = {
            muted .. "Macro|r  " .. (name or (ns.db.shortNames and short or full)),
            muted .. "Usable in|r  " .. ns.StanceNames(entry.stances),
            " ",
        }
        for line in ns.MacroBody(ability, primary, entry.stances):gmatch("[^\n]+") do
            lines[#lines + 1] = line
        end
        lines[#lines + 1] = " "
        if index then
            lines[#lines + 1] = muted .. "Click to pick it up for your bars.|r"
            lines[#lines + 1] = muted .. "Shift-click to write it again. Right-click to delete.|r"
        else
            lines[#lines + 1] = muted .. "Click to make this macro.|r"
        end
        return lines
    end
end

local function Rows(body, entries, primary)
    local theme = ns.db.theme
    for _, entry in ipairs(entries) do
        local made = ns.FindMacro(entry.ability, primary) ~= nil
        local pip = made and UI.Pip(theme.accent) or UI.Pip(theme.muted, 0.45)
        local info = entry.known and ns.StanceNames(entry.stances) or "not learned"
        local row = UI.AddRow(body, entry.icon, entry.ability.name .. "  " .. info .. "  " .. pip, function(mouse)
            Click(entry, primary, mouse)
        end, not entry.known)
        UI.AttachTooltip(row, entry.ability.name, Tip(entry, primary))
    end
end

local function MakeAll(entries, primary)
    local made = 0
    for _, entry in ipairs(entries) do
        if entry.known then
            local ok, message = ns.MakeMacro(entry.ability, primary, entry.stances)
            if not ok then
                ns.Print(message)
                break
            end
            made = made + 1
        end
    end
    ns.Print(("%d %s macros written."):format(made, ns.STANCES[primary].suffix))
    ns.Refresh()
end

local function DeleteAll(entries, primary)
    local gone = 0
    for _, entry in ipairs(entries) do
        if ns.FindMacro(entry.ability, primary) then
            local ok, message = ns.DeleteMacro(entry.ability, primary)
            if not ok then
                ns.Print(message)
                break
            end
            gone = gone + 1
        end
    end
    ns.Print(("%d %s macros deleted."):format(gone, ns.STANCES[primary].suffix))
    ns.Refresh()
end

function UI.StancePage(body, primary)
    local stance = ns.STANCES[primary]
    local entries = ns.ListAbilities()
    local here, away, known, made = {}, {}, 0, 0
    for _, entry in ipairs(entries) do
        local list = entry.stances:find(tostring(primary), 1, true) and here or away
        list[#list + 1] = entry
        if entry.known then known = known + 1 end
        if ns.FindMacro(entry.ability, primary) then made = made + 1 end
    end

    UI.AddTitle(body, stance.label .. " primary")
    UI.AddNote(body, ("Macros for a warrior who stays in %s. Each one casts its ability when your stance allows it; otherwise it switches stance, and a second press casts. They are named after the ability, ending in %s."):format(stance.name, stance.suffix))
    UI.AddGap(body)

    local _, class = UnitClass("player")
    if class ~= "WARRIOR" then
        UI.AddNote(body, UI.Hex(ns.db.theme.accent) .. "This character isn't a warrior, so none of these abilities are in its spellbook.|r")
        UI.AddGap(body)
    end

    UI.AddButton(body, 0.6, ("Make all  (%d of %d made)"):format(made, known), function()
        MakeAll(entries, primary)
    end, known > 0 and "picked" or "off", "Make all", "Makes a macro for every ability on this page that is in your spellbook, and writes the ones that are there again.")
    UI.AddButton(body, 0.4, "Delete all", function()
        DeleteAll(entries, primary)
    end, made > 0 and "on" or "off", "Delete all", ("Deletes the %s macros this addon made. Your other macros are left alone."):format(stance.suffix))

    if #here > 0 then
        UI.AddHeading(body, "Used in " .. stance.name)
        Rows(body, here, primary)
    end
    if #away > 0 then
        UI.AddHeading(body, "Needs another stance")
        Rows(body, away, primary)
    end
end
