--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's handlers and colours, and what
-- Blizzard's templates are made of. The packager drops what is between the debug markers.
-- tests/ingame_spec.lua runs the same tests on the test client.

local NAME, ns = ... ---@type string, ModTodoSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual = Unit.AreEqual
local Tests = Unit(NAME, "PLAYER_LOGIN")

function Tests:ElvUIHasTheHandlersUsed()
    local S = E:GetModule("Skins") --[[@as table<string, function>]]
    for _, handler in ipairs({
        "HandleButton",
        "HandleCheckBox",
        "HandleCloseButton",
        "HandleDropDownBox",
        "HandleEditBox",
        "HandleNextPrevButton",
        "HandleScrollBar",
        "HandleTab",
    }) do
        AreEqual("function", type(S[handler]))
    end
end

-- The templates Mod Todo's windows are made from.
function Tests:BlizzardsTemplatesAreKnown()
    local kinds = ns.Skin.kinds
    local parent = CreateFrame("Frame", nil, UIParent)
    parent:Hide()
    for template, kind in pairs({
        PanelTabButtonTemplate = kinds.tab,
        UIPanelButtonTemplate = kinds.button,
        UIPanelCloseButton = kinds.close,
    }) do
        AreEqual(kind, ns.Skin.Kind(CreateFrame("Button", nil, parent, template)))
    end
    AreEqual(kinds.editBox, ns.Skin.Kind(CreateFrame("EditBox", nil, parent, "InputBoxTemplate")))
end

-- A window gets ElvUI's backdrop, see-through or not as the option says.
function Tests:AWindowGetsABackdrop()
    local window = CreateFrame("Frame", nil, UIParent, "BackdropTemplate") --[[@as ModTodoSkinWindow]]
    window:Hide()
    ns.Skin.Window(window)
    local _, _, _, alpha = window:GetBackdropColor()
    AreEqual(ns.db().opaque, alpha > 0.99)
end
--@end-debug@
