-- The minimap icon (also available to broker display addons).
local ADDON, ns = ...

function ns.BuildMinimapIcon()
    local broker = LibStub("LibDataBroker-1.1"):NewDataObject(ADDON, {
        type = "launcher",
        text = ns.TITLE,
        icon = "Interface\\Icons\\Ability_Warrior_OffensiveStance",
        OnClick = function(_, button)
            if button == "RightButton" then
                ns.ShowPage("Settings")
            else
                ns.ToggleWindow()
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine(ns.TITLE)
            tooltip:AddLine("Left-click: show or hide the window", 1, 1, 1)
            tooltip:AddLine("Right-click: settings", 1, 1, 1)
        end,
    })
    LibStub("LibDBIcon-1.0"):Register(ADDON, broker, ns.db.minimap)
end

function ns.SetMinimapIconShown(shown)
    ns.db.minimap.hide = not shown
    local icon = LibStub("LibDBIcon-1.0")
    if shown then icon:Show(ADDON) else icon:Hide(ADDON) end
end
