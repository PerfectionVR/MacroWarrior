-- The extras page: the macros of Data/Extras.lua, which pick between abilities by
-- stance, by combat or by a held key (the rows themselves are in UI/MacroRows.lua).
local _, ns = ...
local UI = ns.UI

local function Item(extra)
    local known, icon = false, nil
    for _, spell in ipairs(extra.spells) do
        local id, texture = ns.SpellInfo(spell)
        if id then
            known = true
            icon = icon or texture
        end
    end
    return {
        title = extra.name, icon = icon or extra.icon, known = known,
        info = known and table.concat(extra.spells, ", ") or "not learned",
        full = extra.name, short = extra.name,
        body = function() return ns.FillStances(extra.text) end,
        facts = { { "Does", extra.about } },
    }
end

function UI.ExtrasPage(body)
    local items = {}
    for index, extra in ipairs(ns.EXTRAS) do
        items[index] = Item(extra)
    end

    UI.AddReloadButton(body)
    UI.AddTitle(body, "Extras")
    UI.AddNote(body, "Keys that pick between abilities for you: by the stance you are in, by whether you are in combat, or by a held Shift. They work whatever your primary stance is. Hover a row to read its macro.")
    UI.AddGap(body)

    UI.AddMacroButtons(body, items, "extra")
    UI.AddHeading(body, "Suggested macros")
    UI.AddMacroRows(body, items)
end
