-- The settings page: the window's look, where new macros are saved, the minimap
-- button, and reading the stance requirements again.
local _, ns = ...
local UI = ns.UI

function UI.SettingsPage(body)
    local db = ns.db

    UI.AddTitle(body, "Settings")

    UI.AddHeading(body, "Look")
    for _, key in ipairs(ns.THEME_ORDER) do
        UI.AddButton(body, 0.25, ns.Themes[key].name, function()
            ns.LoadTheme(key)
        end, db.themePreset == key and "picked" or "on")
    end

    local general, own = GetNumMacros()
    UI.AddHeading(body, "New macros are saved")
    UI.AddButton(body, 0.5, ("For all characters  (%d of %d)"):format(general, MAX_ACCOUNT_MACROS or 120), function()
        db.perCharacter = false
        ns.Refresh()
    end, db.perCharacter and "on" or "picked", "General macros", "Shared by all your characters. There is room for a full set of all three stances.")
    UI.AddButton(body, 0.5, ("For this character  (%d of %d)"):format(own, MAX_CHARACTER_MACROS or 18), function()
        db.perCharacter = true
        ns.Refresh()
    end, db.perCharacter and "picked" or "on", "Character macros", "Only on this character. There are few of these slots: one stance's set may not fit.")
    UI.AddNote(body, "Macros that are made already stay where they are.")

    UI.AddHeading(body, "Minimap button")
    UI.AddButton(body, 0.5, "Shown", function()
        ns.SetMinimapIconShown(true)
        ns.Refresh()
    end, db.minimap.hide and "on" or "picked")
    UI.AddButton(body, 0.5, "Hidden", function()
        ns.SetMinimapIconShown(false)
        ns.Refresh()
    end, db.minimap.hide and "picked" or "on")

    UI.AddHeading(body, "Stance requirements")
    UI.AddNote(body, ("%d abilities had their stances read from the game's own tooltips; the rest use the list that ships with the addon. They are read again when your spells change."):format(ns.TooltipCount()))
    UI.AddButton(body, 0.5, "Read them again now", function()
        ns.ForgetTooltips()
        ns.ListAbilities()
        ns.Print(("Stances read from the game for %d abilities."):format(ns.TooltipCount()))
        ns.Refresh()
    end)

    UI.AddHeading(body, "Macro names")
    UI.AddNote(body, db.shortNames
        and "The game cuts macro names at 16 letters, so the long ones are shortened: \"Overpower Zerk\" for Overpower Berserker."
        or "Macros are named after the ability and the stance: \"Overpower Berserker\". If the game cuts a name, shortened ones are used from then on.")
end
