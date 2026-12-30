-- Screenshots for development (Dev.lua): only in a copy straight from the repository, never in a
-- release, off until switched on.

---A development copy with the screenshots switched on.
---@return table client, table dev its options
local function shooting()
    local client = NewClient({ dev = true })
    local dev = client:LoadOptions().args.dev.args
    assert.is_false(dev.on.get(), "off until switched on")
    dev.on.set(nil, true)
    return client, dev
end

---The kinds shot so far.
---@param client table
---@return table<string, string>
local function shots(client)
    return client.E.global.ElvUI_ModTodoSkin.dev.shots
end

---@param window table
local function reopen(window)
    window:Hide()
    window:Show()
end

describe("development screenshots", function()
    it("take one of a window, once, with the time kept", function()
        local client = shooting()
        local tests = client:Tests()
        client:Tick()
        assert.are.equal("|cff888888[ElvUI_ModTodoSkin dev] ModTodoTests|r", client.printed[1])
        assert.are.equal(0, client.screenshots, "not before it is drawn")
        client:Advance(3)
        reopen(tests)
        client:Advance(3)
        assert.are.equal(1, client.screenshots)
        assert.is_string(shots(client).ModTodoTests)
    end)

    it("wait two seconds between two, and can be forgotten", function()
        local client, dev = shooting()
        local tests, export = client:Tests(), client:Export()
        client:Tick()
        client:Advance(3)
        assert.are.equal(1, client.screenshots, "the second came too soon")
        reopen(tests)
        reopen(export)
        client:Advance(3)
        assert.are.equal(2, client.screenshots)
        dev.forget.func()
        assert.is_nil(next(shots(client)))
    end)

    it("take none while switched off", function()
        local client = NewClient({ dev = true })
        client:Tests()
        client:Tick()
        client:Advance(3)
        assert.are.equal(0, client.screenshots)
    end)

    it("are not there in a release", function()
        local client = NewClient()
        assert.is_nil(client.ns.DevOptions)
        assert.is_nil(client:LoadOptions().args.dev)
    end)
end)
