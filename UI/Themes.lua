-- Looks for the window: the presets of RP Sheet. A theme is plain data; picking a
-- preset (Settings) copies it into the saved settings.
-- To add a preset: copy one block, give it a new key, and add the key to THEME_ORDER.
local _, ns = ...

local LSM = LibStub("LibSharedMedia-3.0")

-- Fonts are named as in LibSharedMedia; the ones the presets name ship with the game.
local FRIZ = "Friz Quadrata TT"

-- File path of a theme's font.
function ns.ThemeFont(theme)
    local font = theme.font or FRIZ
    if font:find("[/\\]") then return font end
    return LSM:Fetch("font", font)
end

-- Colours are { red, green, blue, alpha } from 0 to 1.
--   bg / border   window background and its 1px edge
--   accent        headings, the main button, the open page
--   text / muted  normal text and secondary text
--   highlight     wash under the row the mouse is on
-- The rest of a window's colours are worked out from these (UI/Tokens.lua).
ns.Themes = {
    DARK = {
        name = "Dark",
        bg = { 0.07, 0.08, 0.11, 0.96 }, border = { 0.17, 0.19, 0.24, 1 },
        accent = { 0.91, 0.72, 0.29, 1 }, text = { 0.93, 0.94, 0.96, 1 }, muted = { 0.50, 0.53, 0.60, 1 },
        highlight = { 1, 1, 1, 0.07 },
        font = FRIZ, fontSize = 12, scale = 1, shadow = false,
    },
    PARCHMENT = {
        name = "Parchment",
        bg = { 0.87, 0.80, 0.64, 0.96 }, border = { 0.35, 0.24, 0.12, 1 },
        accent = { 0.50, 0.14, 0.06, 1 }, text = { 0.16, 0.11, 0.06, 1 }, muted = { 0.42, 0.33, 0.22, 1 },
        highlight = { 0.16, 0.11, 0.06, 0.10 },
        font = "Morpheus", fontSize = 12, scale = 1, shadow = false,
    },
    ALLIANCE = {
        name = "Alliance",
        bg = { 0.04, 0.08, 0.18, 0.92 }, border = { 0.78, 0.65, 0.25, 1 },
        accent = { 0.95, 0.80, 0.35, 1 }, text = { 0.90, 0.94, 1.00, 1 }, muted = { 0.55, 0.62, 0.75, 1 },
        highlight = { 0.90, 0.94, 1.00, 0.08 },
        font = FRIZ, fontSize = 11, scale = 1, shadow = true,
    },
    HORDE = {
        name = "Horde",
        bg = { 0.16, 0.03, 0.03, 0.92 }, border = { 0.55, 0.10, 0.08, 1 },
        accent = { 1.00, 0.45, 0.20, 1 }, text = { 1.00, 0.93, 0.88, 1 }, muted = { 0.70, 0.50, 0.45, 1 },
        highlight = { 1.00, 0.93, 0.88, 0.08 },
        font = FRIZ, fontSize = 11, scale = 1, shadow = true,
    },
    FEL = {
        name = "Fel",
        bg = { 0.03, 0.09, 0.04, 0.92 }, border = { 0.30, 0.80, 0.20, 1 },
        accent = { 0.60, 1.00, 0.30, 1 }, text = { 0.90, 1.00, 0.88, 1 }, muted = { 0.50, 0.68, 0.48, 1 },
        highlight = { 0.90, 1.00, 0.88, 0.08 },
        font = FRIZ, fontSize = 11, scale = 1, shadow = true,
    },
    VOID = {
        name = "Void",
        bg = { 0.08, 0.04, 0.14, 0.92 }, border = { 0.50, 0.30, 0.80, 1 },
        accent = { 0.78, 0.60, 1.00, 1 }, text = { 0.94, 0.90, 1.00, 1 }, muted = { 0.60, 0.52, 0.72, 1 },
        highlight = { 0.94, 0.90, 1.00, 0.08 },
        font = FRIZ, fontSize = 11, scale = 1, shadow = true,
    },
    MINIMAL = {
        name = "Minimal",
        bg = { 0, 0, 0, 0.35 }, border = { 0, 0, 0, 0 },
        accent = { 1, 1, 1, 1 }, text = { 1, 1, 1, 1 }, muted = { 0.75, 0.75, 0.75, 1 },
        highlight = { 1, 1, 1, 0.10 },
        font = "Arial Narrow", fontSize = 12, scale = 1, shadow = true,
    },
}
ns.THEME_ORDER = { "DARK", "PARCHMENT", "ALLIANCE", "HORDE", "FEL", "VOID", "MINIMAL" }
