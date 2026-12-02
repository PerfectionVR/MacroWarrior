-- "MacroWarriorButton": an AceGUI widget for everything that is clicked in the
-- window, after RP Sheet's. Its looks are of two kinds:
--   a button    "on", "off" (greyed), "picked" (the main action, or the one of
--               several that is chosen): a filled shape, text centred
--   a row       "row", "rowoff": a line of a list. No box: a hairline under it and a
--               wash under the mouse. Text after two spaces ("Name  info") stands
--               on the right in the muted colour. SetIcon puts an icon before it.
-- Text that doesn't fit wraps and the widget grows with it.
-- Fires OnClick(button), OnEnter, OnLeave.
local _, ns = ...
local AceGUI = LibStub("AceGUI-3.0")
local Type, Version = "MacroWarriorButton", 1

--   gap / below   space kept free to the right and under it
--   pad / room    between its edge and the text: left and right, above and below together
--   split         text after two spaces stands on the right
local BUTTON = { gap = 4, below = 4, pad = 8, room = 12 }
local ROW = { gap = 8, below = 0, pad = 6, room = 14, split = true }

-- look = { kind, fill, text colour, side text colour, line under it }
local LOOKS = {
    on = { BUTTON, "wash", "text" },
    off = { BUTTON, "faint", "muted" },
    picked = { BUTTON, "accent", "onAccent" },
    row = { ROW, nil, "text", "muted", true },
    rowoff = { ROW, nil, "muted", "muted", true },
}

local function Font(region, theme, color)
    region:SetFont(ns.ThemeFont(theme), theme.fontSize, "")
    region:SetTextColor(color[1], color[2], color[3])
    region:SetShadowOffset(1, -1)
    region:SetShadowColor(0, 0, 0, theme.shadow and 1 or 0)
end

-- Paints the widget and returns the kind of its look.
local function Paint(self, theme, look)
    local tokens = ns.Tokens(theme)
    local style = LOOKS[look] or LOOKS.on
    local fill = style[2] == "faint" and { tokens.text[1], tokens.text[2], tokens.text[3], 0.03 } or tokens[style[2] or ""]
    if fill then
        self.fill:SetColorTexture(fill[1], fill[2], fill[3], fill[4] or 1)
    else
        self.fill:SetColorTexture(0, 0, 0, 0)
    end
    Font(self.text, theme, tokens[style[3]])
    Font(self.side, theme, tokens[style[4] or "muted"])
    self.line:SetShown(style[5] == true)
    self.line:SetColorTexture(unpack(tokens.line))
    self.hover:SetColorTexture(unpack(tokens.hover))
    return style[1]
end

-- The room the icon takes, with the space after it.
local function IconRoom(self)
    return self.hasIcon and self.lineHeight + 14 or 0
end

-- Gives the texts the width there is, and the widget the height they need.
local function Fit(self)
    if self.fitting then return end
    local kind = self.kind
    if not kind then return end
    local width = math.max(10, (self.frame.width or self.frame:GetWidth() or 0) - kind.gap - 2 * kind.pad - IconRoom(self))
    local side = 0
    if kind.split and (self.side:GetText() or "") ~= "" then
        side = math.min(self.side:GetStringWidth() or 0, width * 0.6)
        self.side:SetWidth(side)
        side = side + 8
    end
    self.text:SetWidth(math.max(10, width - side))
    local height = math.max(self.lineHeight, self.text:GetStringHeight() or 0)
    self.fitting = true
    self:SetHeight(height + kind.room + kind.below)
    self.fitting = nil
end

-- Where the icon and the texts stand for the kind of look.
local function Place(self)
    local kind, fill, text, side, icon = self.kind, self.fill, self.text, self.side, self.icon
    text:ClearAllPoints()
    side:ClearAllPoints()
    if kind.split then
        text:SetPoint("LEFT", fill, "LEFT", kind.pad + IconRoom(self), 0)
        side:SetPoint("RIGHT", fill, "RIGHT", -kind.pad, 0)
        text:SetJustifyH("LEFT")
        side:SetJustifyH("RIGHT")
        side:SetWordWrap(false)
    else
        text:SetPoint("CENTER", fill, "CENTER", IconRoom(self) / 2, 0)
        text:SetJustifyH("CENTER")
    end
    icon:ClearAllPoints()
    icon:SetPoint("LEFT", fill, "LEFT", kind.pad, 0)
    icon:SetSize(self.lineHeight + 8, self.lineHeight + 8)
    fill:ClearAllPoints()
    fill:SetPoint("TOPLEFT")
    fill:SetPoint("BOTTOMRIGHT", -kind.gap, kind.below)
end

local methods = {
    OnAcquire = function(self)
        self.kind, self.look, self.whole, self.hasIcon = nil, nil, nil, false
        self:SetDisabled(false)
        self:SetWidth(100)
        self:SetHeight(22)
        self.text:SetText("")
        self.side:SetText("")
        self.icon:Hide()
        self.hover:Hide()
    end,

    -- A row's text is split at the first two spaces.
    SetText = function(self, text)
        local kind = self.kind
        local main, side = text, ""
        if kind and kind.split then
            local left, right = text:match("^(.-)  +(.*)$")
            if left and left ~= "" and right ~= "" then main, side = left, right end
        end
        self.whole = text
        self.text:SetText(main)
        self.side:SetText(side)
        Fit(self)
    end,

    GetText = function(self)
        return self.whole or self.text:GetText()
    end,

    -- An icon before the text; `faded` greys it. nil takes it away.
    SetIcon = function(self, texture, faded)
        self.hasIcon = texture ~= nil
        self.icon:SetShown(self.hasIcon)
        if texture then
            self.icon:SetTexture(texture)
            self.icon:SetDesaturated(faded and true or false)
            self.icon:SetAlpha(faded and 0.5 or 1)
        end
        if self.kind then Place(self) end
        Fit(self)
    end,

    -- Switched off: it takes no click at all. (The "off" look alone still does.)
    SetDisabled = function(self, off)
        self.disabled = off and true or false
        if off then self.frame:Disable() else self.frame:Enable() end
    end,

    OnWidthSet = function(self)
        Fit(self)
    end,

    -- Colours, font and sizes from the theme. `look`: see the top of this file.
    SetStyle = function(self, theme, look)
        self.look = look
        self.kind = Paint(self, theme, look)
        self.lineHeight = theme.fontSize
        Place(self)
        if self.whole then self:SetText(self.whole) else Fit(self) end
    end,
}

local function Constructor()
    local frame = CreateFrame("Button", nil, UIParent)
    frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    frame:Hide()

    local fill = frame:CreateTexture(nil, "BACKGROUND")
    fill:SetPoint("TOPLEFT")
    fill:SetPoint("BOTTOMRIGHT")

    local hover = frame:CreateTexture(nil, "BORDER")
    hover:SetAllPoints(fill)

    -- The hairline under a row.
    local line = frame:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT", fill, "BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT", fill, "BOTTOMRIGHT")
    line:SetHeight(1)

    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) -- without the icon's own edge
    icon:Hide()

    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetWordWrap(true)
    local side = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")

    local widget = { type = Type, frame = frame, fill = fill, hover = hover, line = line, icon = icon, text = text, side = side }
    for name, method in pairs(methods) do widget[name] = method end

    frame:SetScript("OnClick", function(_, button) widget:Fire("OnClick", button) end)
    frame:SetScript("OnEnter", function()
        hover:Show()
        widget:Fire("OnEnter")
    end)
    frame:SetScript("OnLeave", function()
        hover:Hide()
        widget:Fire("OnLeave")
    end)

    return AceGUI:RegisterAsWidget(widget)
end

AceGUI:RegisterWidgetType(Type, Constructor, Version)
