--@debug@
-- Screenshots for development: the first time each of Mod Todo's windows comes up painted, a grey chat
-- line says which, then one screenshot. The whole file is a --@debug@ block, so only a copy straight
-- from the repository has it; off until switched on, English only.

local NAME, ns = ... ---@type string, ModTodoSkinNamespace
local E, G = ElvUI[1], ElvUI[5]

local SHOT_DELAY = 0.3 -- seconds for the game to draw what changed before the screenshot
local SHOT_GAP = 2 -- seconds at least between two screenshots
local lastShot = -SHOT_GAP

G[NAME] = { dev = { on = false, shots = {} } }

---@return ModTodoSkinDev
local function Dev()
    return E.global[NAME].dev
end

---The screenshot itself. C_Timer.After takes only a Lua function, not the client's Screenshot.
local function TakeScreenshot()
    Screenshot()
end

---Shoots a window that came up, when switched on and not shot yet. Within SHOT_GAP of the last one
---there is none, and the window stays unmarked, so it is shot the next time.
---@param name string
local function Shoot(name)
    local dev = Dev()
    if not dev.on or dev.shots[name] or GetTime() - lastShot < SHOT_GAP then return end
    dev.shots[name] = date("%Y-%m-%d %H:%M:%S")
    lastShot = GetTime()
    print("|cff888888[" .. NAME .. " dev] " .. name .. "|r")
    C_Timer.After(SHOT_DELAY, TakeScreenshot)
end

---@param window Frame
hooksecurefunc(ns.Skin, "Window", function(window)
    local function OnShow()
        Shoot(window:GetName())
    end
    window:HookScript("OnShow", OnShow)
    if window:IsShown() then OnShow() end
end)

---The switch and the forget button, a box on the options page.
---@return table
function ns.DevOptions()
    return {
        type = "group",
        inline = true,
        name = "Development",
        order = 100,
        args = {
            on = {
                type = "toggle",
                name = "Dev screenshots",
                desc = "A screenshot the first time each of Mod Todo's windows comes up. Repository copies only.",
                order = 1,
                get = function()
                    return Dev().on
                end,
                ---@param _ table AceConfig's info
                ---@param value boolean
                set = function(_, value)
                    Dev().on = value
                end,
            },
            forget = {
                type = "execute",
                name = "Forget the screenshots taken",
                order = 2,
                func = function()
                    wipe(Dev().shots)
                end,
            },
        },
    }
end
--@end-debug@
