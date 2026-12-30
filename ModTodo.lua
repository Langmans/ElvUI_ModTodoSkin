-- Where Mod Todo's windows are. It makes each on first use and tells nobody, but gives each a global
-- name, so a few times a second this looks whether one has come, until all have.

local _, ns = ... ---@type string, ModTodoSkinNamespace

local ModTodo = {}
ns.ModTodo = ModTodo

local INTERVAL = 0.1 -- seconds between two looks

-- The windows not there yet, by global name.
local awaited = {
    ModTodoExport = true, -- /mtd export
    ModTodoFeatures = true, -- /mtd features
    ModTodoPanel = true, -- the popup with tests
    ModTodoPriority = true, -- /mtd priority
    ModTodoSettings = true, -- /mtd settings
    ModTodoTests = true, -- /mtd tasks
    ModTodoTour = true, -- /mtd demo
    ModTodoWhatsNew = true, -- /mtd whatsnew
}

---One look.
local function look()
    for name in pairs(awaited) do
        local window = _G[name] --[[@as Frame?]]
        if window then
            awaited[name] = nil
            ns.Log("found", name)
            ns.Skin.Window(window)
        end
    end
end

---Starts looking.
function ModTodo.Start()
    local wait = 0
    ---@param frame Frame
    ---@param elapsed number
    local function onUpdate(frame, elapsed)
        wait = wait + elapsed
        if wait < INTERVAL then return end
        wait = 0
        look()
        if not next(awaited) then frame:SetScript("OnUpdate", nil) end
    end
    CreateFrame("Frame", nil, UIParent):SetScript("OnUpdate", onUpdate)
end
