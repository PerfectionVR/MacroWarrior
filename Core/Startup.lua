-- Login: the saved settings, the minimap icon, the slash commands, and the events
-- after which the window is filled again.
local _, ns = ...

-- Gives a saved table whatever it lacks of the defaults.
local function FillIn(saved, defaults)
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            if type(saved[key]) ~= "table" then saved[key] = {} end
            FillIn(saved[key], value)
        elseif saved[key] == nil then
            saved[key] = value
        end
    end
end

local function Start()
    MacroWarriorDB = type(MacroWarriorDB) == "table" and MacroWarriorDB or {}
    local db = MacroWarriorDB
    FillIn(db, ns.defaults)
    if type(db.theme) ~= "table" then
        db.theme = CopyTable(ns.Themes[db.themePreset] or ns.Themes.DARK)
    end
    FillIn(db.theme, ns.Themes.DARK)
    ns.db = db

    ns.BuildMinimapIcon()
    if db.shown then ns.BuildWindow() end
end

-- /mw            show or hide the window
-- /mw battle     (or defensive, berserker, extras, settings) open that page
local PAGES = {
    battle = "Battle", bat = "Battle",
    defensive = "Defensive", defense = "Defensive", def = "Defensive", prot = "Defensive",
    berserker = "Berserker", zerk = "Berserker", fury = "Berserker",
    extras = "Extras", extra = "Extras",
    settings = "Settings", config = "Settings", options = "Settings",
}

SLASH_MACROWARRIOR1, SLASH_MACROWARRIOR2 = "/macrowarrior", "/mw"
SlashCmdList.MACROWARRIOR = function(message)
    if not ns.db then return end
    local word = (message or ""):lower():match("^%s*(%S*)")
    if word == "" then
        ns.ToggleWindow()
    elseif PAGES[word] then
        ns.ShowPage(PAGES[word])
    else
        ns.Print("/mw shows or hides the window. /mw battle, /mw defensive, /mw berserker, /mw extras and /mw settings open a page.")
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
-- (an event this client doesn't have must not stop the others)
for _, event in ipairs({ "UPDATE_MACROS", "SPELLS_CHANGED", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do
    pcall(frame.RegisterEvent, frame, event)
end
frame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        Start()
    elseif ns.db then
        -- New spells or talents: a requirement may have changed.
        if event ~= "UPDATE_MACROS" then ns.ForgetTooltips() end
        ns.Refresh()
    end
end)
