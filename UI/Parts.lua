-- Building blocks of the pages: headings, notes, buttons, and the small coloured
-- square that shows a macro is made.
local _, ns = ...
local UI = ns.UI
local AceGUI = LibStub("AceGUI-3.0")

local function Theme()
    return ns.db.theme
end

local function Label(parent, text, color, size)
    local theme = Theme()
    local label = AceGUI:Create("Label")
    label:SetFont(ns.ThemeFont(theme), size, "")
    label:SetColor(color[1], color[2], color[3])
    label:SetText(text)
    label:SetFullWidth(true)
    parent:AddChild(label)
    return label
end

-- The name of a page, in the accent colour.
function UI.AddTitle(parent, text)
    local theme = Theme()
    return Label(parent, text, theme.accent, theme.fontSize + 4)
end

-- The name of a group of rows, with some air over it.
function UI.AddHeading(parent, text)
    local theme = Theme()
    UI.AddGap(parent)
    return Label(parent, text:upper(), theme.muted, math.max(9, theme.fontSize - 2))
end

-- A few lines of explanation.
function UI.AddNote(parent, text)
    local theme = Theme()
    return Label(parent, text, ns.Tokens(theme).dim, theme.fontSize)
end

function UI.AddGap(parent)
    return Label(parent, " ", Theme().text, 6)
end

-- A title and a few lines shown while the mouse is over the widget. `lines()` may
-- also be a function, asked each time.
function UI.AttachTooltip(widget, title, lines)
    widget:SetCallback("OnEnter", function(self)
        GameTooltip:SetOwner(self.frame, "ANCHOR_RIGHT")
        GameTooltip:AddLine(title)
        local body = type(lines) == "function" and lines() or lines
        if type(body) == "string" then body = { body } end
        for _, line in ipairs(body or {}) do
            GameTooltip:AddLine(line, 1, 1, 1, true)
        end
        GameTooltip:Show()
    end)
    widget:SetCallback("OnLeave", function() GameTooltip:Hide() end)
end

-- A button taking `relWidth` of the page's width. `look` is "on" (the default),
-- "off" (greyed) or "picked".
function UI.AddButton(parent, relWidth, text, onClick, look, tipTitle, tipLines)
    local button = AceGUI:Create("MacroWarriorButton")
    button:SetStyle(Theme(), look or "on")
    button:SetText(text)
    -- (a hair under the share: rounding must not push the last one of a row down)
    button:SetRelativeWidth(relWidth >= 1 and 1 or relWidth * 0.999)
    button:SetCallback("OnClick", function(_, _, mouse) onClick(mouse) end)
    if tipTitle then UI.AttachTooltip(button, tipTitle, tipLines) end
    parent:AddChild(button)
    return button
end

-- A line of a list with an icon: `text` may end in "  info" for its right side.
function UI.AddRow(parent, icon, text, onClick, off)
    local button = AceGUI:Create("MacroWarriorButton")
    button:SetStyle(Theme(), off and "rowoff" or "row")
    button:SetIcon(icon, off)
    button:SetText(text)
    button:SetFullWidth(true)
    button:SetCallback("OnClick", function(_, _, mouse) onClick(mouse) end)
    parent:AddChild(button)
    return button
end

-- A small filled square in a line of text.
function UI.Pip(color, dim)
    dim = dim or 1
    return ("|TInterface\\Buttons\\WHITE8x8:9:9:0:0:8:8:0:8:0:8:%d:%d:%d|t"):format(
        math.floor(color[1] * dim * 255), math.floor(color[2] * dim * 255), math.floor(color[3] * dim * 255))
end

-- A colour as the code that starts coloured text.
function UI.Hex(color)
    return ("|cff%02x%02x%02x"):format(math.floor(color[1] * 255 + 0.5), math.floor(color[2] * 255 + 0.5), math.floor(color[3] * 255 + 0.5))
end
