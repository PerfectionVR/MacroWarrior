-- A stance's page: every ability that needs a stance, as a macro for a warrior who
-- stays in this one (the rows themselves are in UI/MacroRows.lua).
local _, ns = ...
local UI = ns.UI

local function Item(entry, primary)
    local ability = entry.ability
    local full, short = ns.MacroNames(ability, primary)
    local stances = ns.StanceNames(entry.stances)
    return {
        title = ability.name, icon = entry.icon, known = entry.known,
        info = entry.known and stances or "not learned",
        full = full, short = short,
        body = function() return ns.MacroBody(ability, primary, entry.stances) end,
        facts = { { "Usable in", stances } },
    }
end

function UI.StancePage(body, primary)
    local stance = ns.STANCES[primary]
    local all, here, away = {}, {}, {}
    for _, entry in ipairs(ns.ListAbilities()) do
        local item = Item(entry, primary)
        local list = entry.stances:find(tostring(primary), 1, true) and here or away
        list[#list + 1] = item
        all[#all + 1] = item
    end

    UI.AddReloadButton(body)
    UI.AddTitle(body, stance.label .. " primary")
    UI.AddNote(body, ("Macros for a warrior who stays in %s. Each one casts its ability when your stance allows it; otherwise it switches stance, and a second press casts. They are named after the ability, ending in %s."):format(stance.name, stance.suffix))
    UI.AddGap(body)

    local _, class = UnitClass("player")
    if class ~= "WARRIOR" then
        UI.AddNote(body, UI.Hex(ns.db.theme.accent) .. "This character isn't a warrior, so none of these abilities are in its spellbook.|r")
        UI.AddGap(body)
    end

    UI.AddMacroButtons(body, all, stance.suffix)
    if #here > 0 then
        UI.AddHeading(body, "Used in " .. stance.name)
        UI.AddMacroRows(body, here)
    end
    if #away > 0 then
        UI.AddHeading(body, "Needs another stance")
        UI.AddMacroRows(body, away)
    end
end
