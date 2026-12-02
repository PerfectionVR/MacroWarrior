-- Sets up what every other file shares through `ns` (the private table WoW passes to
-- each file):
--   ns.db          the saved settings (Core/Startup.lua)
--   ns.STANCES     the three stances             ns.ABILITIES   what a warrior casts (Data/)
--   ns.Themes      theme presets (UI/)           ns.UI          window building blocks (UI/)
--   ns.window      the window, once it is built  ns.body        its scrolling contents
local _, ns = ...

ns.TITLE = "MacroWarrior"
ns.UI = {}

function ns.Print(text)
    print("|cffe8b84aMacroWarrior|r  " .. text)
end

-- The saved settings; anything missing from a saved copy is filled in at login.
ns.defaults = {
    page = "Battle",        -- the page that is open: a stance, "Extras" or "Settings"
    perCharacter = false,   -- new macros go to this character's own macros
    shortNames = false,     -- set once the game turns out to cut long macro names
    themePreset = "DARK",
    window = { width = 520, height = 560 },
    minimap = { hide = false },
    locked = false,
    minimized = false,
    shown = false,
}
