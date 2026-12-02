-- The game only saves macros when the interface is loaded again (or you log out):
-- one that was just made is lost if the game closes badly before that. So after
-- macros were written the addon asks for a reload, and a page shows a button for it
-- until it has happened (ns.unsaved, set in Core/Macros.lua).
local _, ns = ...
local UI = ns.UI

local DIALOG = "MACROWARRIOR_RELOAD"

local function Reload()
    if InCombatLockdown() then
        return ns.Print("Leave combat first, then reload to save your macros.")
    end
    local reload = C_UI and C_UI.Reload or ReloadUI
    reload()
end

StaticPopupDialogs[DIALOG] = {
    text = "MacroWarrior changed your macros. The game saves them when the interface is reloaded.\n\nReload now?",
    button1 = "Reload now",
    button2 = "Later",
    OnAccept = Reload,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-- Asks whether to reload now, when there is something to save.
function ns.AskReload()
    if ns.unsaved then StaticPopup_Show(DIALOG) end
end

-- The button on top of a page while macros are unsaved.
function UI.AddReloadButton(body)
    if not ns.unsaved then return end
    UI.AddButton(body, 1, "Reload to save your macros", Reload, "picked", "Reload",
        "The game writes macros to disk when the interface is loaded again. Until then the ones just made or deleted aren't saved.")
    UI.AddGap(body)
end
