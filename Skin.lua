-- The painters. A part of a window is known by the Blizzard template it comes from (Skin.Kind), and is
-- painted once, nearly always by ElvUI's own handler for that template. Colours that mean something
-- in Mod Todo, such as how far a feature is, are left alone.

local _, ns = ... ---@type string, ModTodoSkinNamespace
local S = ElvUI[1]:GetModule("Skins") ---@type ElvUISkins
local look = LibStub("LibElvLook-1.0") ---@type LibElvLook

local Skin = {}
ns.Skin = Skin

-- The parts the skin knows.
Skin.kinds = {
    arrowDown = "arrowDown",
    arrowUp = "arrowUp",
    button = "button",
    checkBox = "checkBox",
    close = "close",
    dropDown = "dropDown",
    editBox = "editBox",
    holder = "holder",
    row = "row",
    scrollBar = "scrollBar",
    tab = "tab",
}
local kinds = Skin.kinds

-- ElvUI's dropdown is a little wider than Blizzard's of the same width: this much off, and it ends
-- where the buttons above and below it end.
local DROPDOWN_EXTRA = 8
local HIGHLIGHT_ALPHA = 0.1 -- of the row under the mouse

-- The windows painted.
local windows = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>
-- The parts already painted.
local seen = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>

---What a button is. Mod Todo's own arrows have only their place in the row to be known by.
---@param frame Frame
---@return string
local function buttonKind(frame)
    local button = frame --[[@as ModTodoPart]]
    local parent = frame:GetParent() --[[@as ModTodoPart]]
    if parent.up == button then return kinds.arrowUp end
    if parent.down == button then return kinds.arrowDown end
    if button.NarrationGetName then return kinds.close end -- UIPanelCloseButton
    if button.LeftActive then return kinds.tab end -- PanelTabButtonTemplate
    if button.Left then return kinds.button end -- UIPanelButtonTemplate
    return kinds.row
end

---What kind of part a frame is.
---@param frame Frame
---@return string? kind one of Skin.kinds
function Skin.Kind(frame)
    local part = frame --[[@as ModTodoPart]]
    if frame:IsObjectType("CheckButton") then return kinds.checkBox end
    if frame:IsObjectType("Button") then return buttonKind(frame) end
    if frame:IsObjectType("Slider") then return kinds.scrollBar end
    if frame:IsObjectType("EditBox") then return part.Left and kinds.editBox or nil end
    return part.Button and kinds.dropDown or kinds.holder
end

---Paints what is in a frame now, and what it gets later. Mod Todo makes rows as it needs them, and
---each time it has laid them out it sets the height of what holds them, before they are on the screen.
---@param holder Frame
local function paintParts(holder)
    local count = 0
    local function visit()
        if holder:GetNumChildren() == count then return end
        count = holder:GetNumChildren()
        for _, child in ipairs({ holder:GetChildren() }) do
            ---@cast child Frame
            if not seen[child] then
                seen[child] = true
                Skin.Part(child)
            end
        end
    end
    visit()
    hooksecurefunc(holder, "SetHeight", visit)
end

-- How each kind is painted.
local painters = {
    ---@param frame Frame
    [kinds.arrowDown] = function(frame)
        S:HandleNextPrevButton(frame, "down")
    end,
    ---@param frame Frame
    [kinds.arrowUp] = function(frame)
        S:HandleNextPrevButton(frame, "up")
    end,
    ---@param frame Frame
    [kinds.button] = function(frame)
        S:HandleButton(frame)
    end,
    ---@param frame Frame
    [kinds.checkBox] = function(frame)
        S:HandleCheckBox(frame)
    end,
    ---@param frame Frame
    [kinds.close] = function(frame)
        S:HandleCloseButton(frame)
    end,
    ---@param frame Frame
    [kinds.dropDown] = function(frame)
        S:HandleDropDownBox(frame, frame:GetWidth() - DROPDOWN_EXTRA, nil, true)
    end,
    ---@param frame Frame
    [kinds.editBox] = function(frame)
        S:HandleEditBox(frame)
    end,
    [kinds.holder] = paintParts,
    -- A row or column head that lights up, or text that can be clicked, which has no highlight.
    ---@param frame Frame
    [kinds.row] = function(frame)
        local highlight = (frame --[[@as Button]]):GetHighlightTexture()
        if highlight then highlight:SetColorTexture(1, 1, 1, HIGHLIGHT_ALPHA) end
    end,
    ---@param frame Frame
    [kinds.scrollBar] = function(frame)
        S:HandleScrollBar(frame)
    end,
    ---@param frame Frame
    [kinds.tab] = function(frame)
        S:HandleTab(frame)
    end,
} ---@type table<string, fun(frame: Frame)>

---A part of a window.
---@param frame Frame
function Skin.Part(frame)
    local kind = Skin.Kind(frame)
    if kind then painters[kind](frame) end
end

---ElvUI's see-through backdrop, or without the see-through, and the shadow.
---@param window Frame
local function paintWindow(window)
    window.customBackdropAlpha = ns.db().opaque and 1 or nil
    window:SetTemplate("Transparent")
    look:SetShadow(window, ns.db().shadow)
end

---One of Mod Todo's windows. Its border and background are one backdrop, which ElvUI's replaces.
---@param window Frame
function Skin.Window(window)
    windows[window] = true
    paintParts(window)
    paintWindow(window)
end

---Paints every window again, after ElvUI's media or a setting changed.
function Skin.Refresh()
    for window in pairs(windows) do
        paintWindow(window)
    end
end
