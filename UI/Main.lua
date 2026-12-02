-- The window: creating it, its pages (one for each stance, the extras, and the settings), and
-- filling it again when something changed.
local _, ns = ...
local UI = ns.UI
local AceGUI = LibStub("AceGUI-3.0")

local EXTRAS, SETTINGS = "Extras", "Settings"
local RAIL_HEAD = "The stance you stay in"

-- The pages of the side rail: a stance's page is named after the stance.
local function RailItems()
    local items = {}
    for number, stance in ipairs(ns.STANCES) do
        items[number] = { name = stance.label, icon = stance.icon, tip = "Macros for a warrior who stays in " .. stance.name .. "." }
    end
    items[#items + 1] = { name = EXTRAS, icon = "Interface\\Icons\\INV_Misc_Book_11", tip = "Suggested macros that pick between abilities for you: a gap closer, an interrupt, a mouseover taunt and more." }
    items[#items + 1] = { name = SETTINGS, icon = "Interface\\Icons\\Trade_Engineering", tip = "The window's look, where macros are saved, and the minimap button." }
    return items
end

-- The number of the stance whose page is open, or nil for the settings.
local function OpenStance()
    for number, stance in ipairs(ns.STANCES) do
        if stance.label == ns.db.page then return number end
    end
    return nil
end

function ns.OpenPage(name)
    ns.db.page = name
    if ns.window then ns.Populate() end
end

-- Builds the open page anew.
function ns.Populate()
    local window, body, db = ns.window, ns.body, ns.db
    if not (window and body) then return end
    GameTooltip:Hide()
    body:ReleaseChildren()
    window:SetRail(db.theme, RAIL_HEAD, RailItems(), db.page, ns.OpenPage)
    window:DoLayout()
    body:PauseLayout()
    local stance = OpenStance()
    if stance then
        UI.StancePage(body, stance)
    elseif db.page == EXTRAS then
        UI.ExtrasPage(body)
    else
        db.page = SETTINGS
        UI.SettingsPage(body)
    end
    body:ResumeLayout()
    body:DoLayout()
end

-- Fills the window again shortly, once for any number of changes. (Not at once: the
-- button that was clicked is still in use while its click is handled.)
local waiting = false
function ns.Refresh()
    if waiting or not ns.window or not ns.window.frame:IsShown() then return end
    waiting = true
    C_Timer.After(0.05, function()
        waiting = false
        if ns.window and ns.window.frame:IsShown() then ns.Populate() end
    end)
end

function ns.BuildWindow()
    local db = ns.db
    local window = AceGUI:Create("MacroWarriorWindow")
    window:SetStatusTable(db.window)
    window:SetTitle(ns.TITLE)
    window:SetLayout("Fill")
    window:SetTheme(db.theme)
    window:SetCallback("OnLockClick", function()
        db.locked = not db.locked
        window:SetLocked(db.locked)
    end)
    window:SetCallback("OnMinimizeClick", function()
        db.minimized = not db.minimized
        window:SetMinimized(db.minimized)
    end)
    window:SetCallback("OnEditClick", function() ns.OpenPage(SETTINGS) end)
    window:SetCallback("OnClose", function() db.shown = false end)
    window:SetCallback("OnShow", function()
        db.shown = true
        ns.Populate()
    end)
    ns.window = window

    local body = AceGUI:Create("ScrollFrame")
    body:SetLayout("Flow")
    window:AddChild(body)
    ns.body = body

    db.shown = true
    ns.Populate()
    window:SetLocked(db.locked)
    window:SetMinimized(db.minimized)
end

function ns.ToggleWindow()
    if not ns.window then return ns.BuildWindow() end
    if ns.window.frame:IsShown() then ns.window:Hide() else ns.window:Show() end
end

-- Opens the window on a page.
function ns.ShowPage(name)
    ns.db.page = name
    if not ns.window then return ns.BuildWindow() end
    if ns.window.frame:IsShown() then ns.Populate() else ns.window:Show() end
end

-- Replaces the look with a preset.
function ns.LoadTheme(key)
    local preset = ns.Themes[key]
    if not preset then return end
    ns.db.theme = CopyTable(preset)
    ns.db.themePreset = key
    if ns.window then
        ns.window:SetTheme(ns.db.theme)
        ns.Refresh()
    end
end
