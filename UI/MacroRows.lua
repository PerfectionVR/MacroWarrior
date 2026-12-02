-- A list of macros as rows, shared by the stance pages and the extras. A row's
-- square is lit once its macro is made.
--   click         makes the macro; once it is made, picks it up to drop on a bar
--   shift-click   writes the macro again
--   right-click   deletes it
--
-- An item is one macro:
--   title, icon   what the row shows           info    its right side
--   known         it can be made (its spell is in the spellbook)
--   full, short   the macro's names (Core/Macros.lua)
--   body()        the macro's text             facts   { { label, text }, ... } for the tooltip
local _, ns = ...
local UI = ns.UI

local function Report(ok, message, done)
    if ok then ns.Print(done:format(message)) else ns.Print(message) end
    ns.Refresh()
end

local function Click(item, mouse)
    if not item.known then
        return ns.Print(item.title .. ": not in your spellbook yet.")
    end
    local index, name = ns.FindMacro(item.full, item.short)
    if mouse == "RightButton" then
        if index then
            local ok, message = ns.DeleteMacro(item.full, item.short)
            Report(ok, message, "Deleted %s. Reload to save.")
        end
    elseif not index or IsShiftKeyDown() then
        local ok, message = ns.WriteMacro(item.full, item.short, item.body())
        Report(ok, message, index and "Wrote %s again. Reload to save." or "Made %s. Click it again to pick it up; reload to save.")
    elseif InCombatLockdown() then
        ns.Print("Leave combat to put a macro on your bars.")
    else
        PickupMacro(name)
    end
end

local function Tip(item)
    return function()
        local muted = UI.Hex(ns.db.theme.muted)
        if not item.known then
            return { muted .. "Not in your spellbook yet.|r" }
        end
        local index, name = ns.FindMacro(item.full, item.short)
        local lines = { muted .. "Macro|r  " .. (name or (ns.db.shortNames and item.short or item.full)) }
        for _, fact in ipairs(item.facts or {}) do
            lines[#lines + 1] = muted .. fact[1] .. "|r  " .. fact[2]
        end
        lines[#lines + 1] = " "
        for line in item.body():gmatch("[^\n]+") do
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

function UI.AddMacroRows(body, items)
    local theme = ns.db.theme
    for _, item in ipairs(items) do
        local made = ns.FindMacro(item.full, item.short) ~= nil
        local pip = made and UI.Pip(theme.accent) or UI.Pip(theme.muted, 0.45)
        local row = UI.AddRow(body, item.icon, item.title .. "  " .. item.info .. "  " .. pip, function(mouse)
            Click(item, mouse)
        end, not item.known)
        UI.AttachTooltip(row, item.title, Tip(item))
    end
end

local function MakeAll(items, what)
    local made = 0
    for _, item in ipairs(items) do
        if item.known then
            local ok, message = ns.WriteMacro(item.full, item.short, item.body())
            if not ok then
                ns.Print(message)
                break
            end
            made = made + 1
        end
    end
    ns.Print(("%d %s macros written."):format(made, what))
    ns.Refresh()
    ns.AskReload()
end

local function DeleteAll(items, what)
    local gone = 0
    for _, item in ipairs(items) do
        if ns.FindMacro(item.full, item.short) then
            local ok, message = ns.DeleteMacro(item.full, item.short)
            if not ok then
                ns.Print(message)
                break
            end
            gone = gone + 1
        end
    end
    ns.Print(("%d %s macros deleted."):format(gone, what))
    ns.Refresh()
    ns.AskReload()
end

-- "Make all" and "Delete all" for the macros of a page; `what` names them
-- ("Berserker", "extra").
function UI.AddMacroButtons(body, items, what)
    local known, made = 0, 0
    for _, item in ipairs(items) do
        if item.known then known = known + 1 end
        if ns.FindMacro(item.full, item.short) then made = made + 1 end
    end
    UI.AddButton(body, 0.6, ("Make all  (%d of %d made)"):format(made, known), function()
        MakeAll(items, what)
    end, known > 0 and "picked" or "off", "Make all", "Makes every macro on this page that your spellbook allows, and writes the ones that are there again. Then asks to reload, which is when the game saves them.")
    UI.AddButton(body, 0.4, "Delete all", function()
        DeleteAll(items, what)
    end, made > 0 and "on" or "off", "Delete all", ("Deletes the %s macros this addon made. Your other macros are left alone."):format(what))
end
