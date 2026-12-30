-- The plugin on the test client (tests/wow.lua): Mod Todo's windows however late they are made, the
-- rows they get later, the shadows and the options page.

---@param c table an ElvUI colour
---@param a number?
---@return number[]
local function rgba(c, a)
    return { c.r, c.g, c.b, a or 1 }
end

---A client on which one of Mod Todo's windows has been opened and found.
---@param window string the client's method that makes it
---@param opts TestClientOptions?
---@return table client, table window
local function opened(window, opts)
    local client = NewClient(opts)
    local frame = client[window](client)
    client:Tick()
    return client, frame
end

describe("the plugin", function()
    it("takes every name the game sees from its folder", function()
        local client = NewClient({ name = "Tester" })
        assert.are.equal("Tester", client.plugin)
        assert.are.equal("Tester", client.registered)
        assert.is_table(client.E.db.Tester)
        assert.is_table(client:LoadOptions())
    end)

    it("does nothing without Mod Todo", function()
        local client, tests = opened("Tests", { modTodo = false })
        client.E:UpdateMedia()
        assert.is_nil(tests.template)
    end)
end)

describe("a window", function()
    it("is looked for only now and then, and painted once", function()
        local client = NewClient()
        local tests = client:Tests()
        client:Tick(0.01)
        assert.is_nil(tests.template)
        client:Tick()
        client:Tick()
        assert.are.equal("Transparent", tests.template)
        assert.are.equal(1, tests.templated)
        assert.are.equal("HandleCloseButton", tests.close.handled)
    end)

    it("is on ElvUI's backdrop, whichever of the eight it is", function()
        local client = NewClient()
        local frames = client:All()
        client:Tick()
        assert.are.equal(8, #frames)
        for _, frame in ipairs(frames) do
            assert.are.equal("Transparent", frame.template, frame:GetName())
        end
        for _, frame in ipairs({ UIParent:GetChildren() }) do
            assert.is_nil(frame.scripts.OnUpdate, "still looking")
        end
    end)

    it("keeps its icon", function()
        local _, panel = opened("Panel")
        assert.are.equal(1, panel.icon.alpha)
        assert.is_true(panel.icon.shown)
    end)
end)

describe("the popup", function()
    it("has its answers and its note box in ElvUI's look", function()
        local _, panel = opened("Panel")
        local row = panel.rows[1]
        assert.are.equal("HandleButton", row.passed.handled)
        assert.are.equal("HandleEditBox", row.edit.handled)
        assert.is_nil(row.level.handled, "the level is text only")
    end)

    it("has the rows of a later popup painted before it shows", function()
        local _, panel = opened("Panel")
        panel:Layout(3)
        assert.are.equal("HandleButton", panel.rows[3].passed.handled)
        assert.are.equal("HandleButton", panel.rows[1].passed.handled)
    end)
end)

describe("the tests window", function()
    it("has its tick box, scroll bar and buttons in ElvUI's look", function()
        local _, tests = opened("Tests")
        assert.are.equal("HandleCheckBox", tests.showAll.handled)
        assert.are.equal("HandleScrollBar", tests.scroll.ScrollBar.handled)
        assert.are.equal("HandleButton", tests.done.handled)
    end)

    it("has a flat highlight on its column heads and rows, also those made later", function()
        local _, tests = opened("Tests")
        assert.are.same({ 1, 1, 1, 0.1 }, tests.head.highlight.color)
        tests:Layout(2)
        assert.are.same({ 1, 1, 1, 0.1 }, tests.rows[2].highlight.color)
    end)
end)

describe("the features window", function()
    it("has ElvUI's tabs", function()
        local _, features = opened("Features")
        for _, tab in ipairs(features.tabs) do
            assert.are.equal("HandleTab", tab.handled)
        end
    end)

    it("has ElvUI's buttons where the client has no tab template", function()
        local _, features = opened("Features", { plainTabs = true })
        assert.are.equal("HandleButton", features.tabs[1].handled)
    end)

    it("keeps the colours that tell how far a feature is", function()
        local _, features = opened("Features")
        assert.are.same({ 1, 0, 0, 1 }, features.row.bar.color)
    end)
end)

describe("the priority window", function()
    it("has ElvUI's arrows, each pointing its way, and the urgent button", function()
        local _, priority = opened("Priority")
        priority:Layout(2)
        for _, row in ipairs(priority.rows) do
            assert.are.equal("HandleNextPrevButton", row.up.handled)
            assert.are.equal("up", row.up.argument)
            assert.are.equal("down", row.down.argument)
            assert.are.equal("HandleButton", row.urgent.handled)
        end
    end)
end)

describe("the settings window", function()
    it("has ElvUI's dropdowns, in line with the buttons on the right", function()
        local _, settings = opened("Settings")
        assert.are.equal("HandleDropDownBox", settings.dropDown.handled)
        assert.are.equal(192, settings.dropDown.argument)
        assert.is_nil(settings.dropDown.Button.handled, "ElvUI does the dropdown's own button")
    end)
end)

describe("the export window", function()
    it("has ElvUI's scroll bar, and its text left alone", function()
        local _, export = opened("Export")
        assert.are.equal("HandleScrollBar", export.scroll.ScrollBar.handled)
        assert.is_nil(export.box.handled)
    end)
end)

describe("a change of ElvUI's colours", function()
    it("reaches the windows, and a new font from SharedMedia does not", function()
        local client, tests = opened("Tests")
        client.E.media.bordercolor = { r = 1, g = 0, b = 0 }
        client.E:UpdateMedia("font")
        assert.are.equal(1, tests.templated)
        client.E:UpdateMedia()
        assert.are.same(rgba(client.E.media.bordercolor), tests.borderColor)
    end)
end)

describe("the opaque switch", function()
    it("takes the see-through out of the windows, and puts it back", function()
        local client, tests = opened("Tests")
        assert.are.equal(0.8, tests.backdropColor[4])
        client:Set("opaque", true)
        assert.are.equal(1, tests.backdropColor[4])
        client:Set("opaque", false)
        assert.are.equal(0.8, tests.backdropColor[4])
    end)
end)

describe("the shadows", function()
    it("go round the windows, and follow the switch", function()
        local client, tests = opened("Tests", { eltruism = true })
        assert.is_true(tests.shadow.shown)
        client:Set("shadow", false)
        assert.is_false(tests.shadow.shown)
        client:Set("shadow", true)
        assert.is_true(tests.shadow.shown)
    end)

    it("are not there without Eltruism and WindTools", function()
        local _, tests = opened("Tests")
        assert.is_nil(tests.shadow)
    end)
end)

describe("the options page", function()
    it("greys out the shadow switch without Eltruism and WindTools", function()
        assert.is_true(NewClient():LoadOptions().args.shadow.disabled())
        assert.is_false(NewClient({ windtools = true }):LoadOptions().args.shadow.disabled())
    end)

    it("keeps each switch in the profile", function()
        local client = NewClient()
        client:Set("opaque", true)
        assert.is_true(client.E.db.ElvUI_ModTodoSkin.opaque)
        assert.is_true(client:LoadOptions().get({ "opaque" }))
    end)
end)
