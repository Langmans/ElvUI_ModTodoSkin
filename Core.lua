-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]). At login, with Mod Todo loaded, ModTodo.lua starts looking for its windows.

local NAME, ns = ... ---@type string, ModTodoSkinNamespace
local E, P = ElvUI[1], ElvUI[4]

ns.NAME = NAME

P[NAME] = {
    opaque = false,
    shadow = true,
}

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return ModTodoSkinSettings
function ns.db()
    return E.db[NAME] --[[@as ModTodoSkinSettings]]
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Skin.Refresh() end
end

function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
    if not C_AddOns.IsAddOnLoaded("ModTodo") then
        ns.Log("start", "Mod Todo", "not loaded")
        return
    end
    ns.Log("start", "Mod Todo found")
    ns.ModTodo.Start()
end

E:RegisterModule(M:GetName())
