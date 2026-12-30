-- A simulated client for the plugin. ElvUI: E with its media and profile, SetTemplate, CreateBackdrop
-- and CreateShadow as Toolkit.lua has them, the Skins module's handlers (each marks the frame with its
-- name), LibElvUIPlugin, AceLocale and LibAceConfigHelper. Eltruism and WindTools: their shadow
-- settings and makers. Mod Todo 1.0.0: its eight windows, each made on first use from the templates its
-- own code makes them from, empty of what they do.
-- NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_ModTodoSkin
---@field modTodo boolean? Mod Todo is loaded, default on
---@field plainTabs boolean? the client has no tab template, for which Mod Todo has plain buttons
---@field dev boolean? a copy straight from the repository: `--@debug@` blocks run (Dev.lua)
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field windtoolsShadow boolean? WindTools' own shadow option, default on

---A file's source as the client gets it: from a release, where the packager comments out every line
---between `--@debug@` and `--@end-debug@`, unless `dev`. The line count stays, so coverage still
---points at the right lines.
---@param file string
---@param dev boolean
---@return string
local function AsPackaged(file, dev)
    local handle = assert(io.open(file, "rb"))
    local source = handle:read("*a")
    handle:close()
    if dev or not source:find("--@debug@", 1, true) then return source end
    local lines, inDebug = {}, false
    for line in (source .. "\n"):gmatch("(.-)\r?\n") do
        if line:match("^%s*%-%-@end%-debug@") then
            inDebug = false
        elseif inDebug then
            line = "--" .. line
        elseif line:match("^%s*%-%-@debug@") then
            inDebug = true
        end
        lines[#lines + 1] = line
    end
    return table.concat(lines, "\n")
end

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

-- The global frames made so far, taken away again for every client.
local globals = {}

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_ModTodoSkin"
    local client = { modules = {}, ns = {}, NAME = name, now = 100, timers = {}, printed = {}, screenshots = 0 }
    for global in pairs(globals) do
        _G[global] = nil
    end
    globals = {}

    function GetTime()
        return client.now
    end
    C_Timer = {
        After = function(seconds, run)
            client.timers[#client.timers + 1] = { at = client.now + seconds, run = run }
        end,
    }
    function Screenshot()
        client.screenshots = client.screenshots + 1
    end
    date = os.date
    function print(line)
        client.printed[#client.printed + 1] = line
    end
    function wipe(t)
        for k in pairs(t) do
            t[k] = nil
        end
        return t
    end

    function hooksecurefunc(object, method, hook)
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    ---A region: a texture with its file, colour, alpha and whether it shows, or a font string with
    ---its text and colour.
    ---@param kind string
    ---@param parent table
    ---@param layer string?
    ---@return table
    local function Region(kind, parent, layer)
        local r = { kind = kind, parent = parent, layer = layer or "ARTWORK", shown = true, alpha = 1 }
        function r:IsObjectType(objectType)
            return self.kind == objectType
        end
        function r:GetDrawLayer()
            return self.layer
        end
        function r:SetAlpha(a)
            self.alpha = a
        end
        function r:Show()
            self.shown = true
        end
        function r:Hide()
            self.shown = false
        end
        function r:IsShown()
            return self.shown
        end
        function r:SetShown(shown)
            self.shown = shown and true or false
        end
        function r:SetAllPoints() end
        function r:SetTexture(file)
            self.file, self.color = file, nil
        end
        function r:GetTexture()
            return self.file
        end
        function r:SetColorTexture(...)
            self.file, self.color = nil, { ... }
        end
        function r:SetGradient(...)
            self.gradient = { ... }
        end
        function r:SetVertexColor(...)
            self.vertex = { ... }
        end
        function r:SetBlendMode(mode)
            self.blend = mode
        end
        function r:SetText(text)
            self.text = text
        end
        function r:GetText()
            return self.text
        end
        function r:FontTemplate(_, size, style)
            self.elvFont = { size, style }
        end
        function r:SetTextColor(...)
            self.textColor = { ... }
        end
        return r
    end

    ---Backdrop.lua's mixin, which keeps its pieces as textures of the frame itself; one will do here.
    ---@param f table
    local function Backdrop(f)
        function f:SetBackdrop(info)
            self.backdropInfo = info
            self.Center = self.Center or self:CreateTexture(nil, "BACKGROUND")
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
        end
        function f:GetBackdropColor()
            if self.backdropColor then return unpack(self.backdropColor) end
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
        end
        function f:GetBackdropBorderColor()
            if self.borderColor then return unpack(self.borderColor) end
        end
    end

    ---A frame as the client makes one, with the backdrop API on every frame but the ones on a
    ---Blizzard template without it (CreateFrame takes it off), ElvUI's toolkit, and the scripts a
    ---test can fire.
    ---@param objectType string? default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(objectType, parent, frameName)
        local f = { objectType = objectType or "Frame", children = {}, regions = {}, scripts = {}, shown = true }
        f.parent, f.enabled, f.alpha = parent, true, 1
        f.strata = parent and parent.strata or "MEDIUM"
        if parent then parent.children[#parent.children + 1] = f end
        if frameName then
            _G[frameName] = f
            globals[frameName] = true
        end
        function f:IsObjectType(kind)
            return self.objectType == kind or (kind == "Button" and self.objectType == "CheckButton")
        end
        function f:IsForbidden()
            return self.forbidden == true
        end
        function f:GetFrameStrata()
            return self.strata
        end
        function f:SetFrameStrata(strata)
            self.strata = strata
        end
        function f:GetChildren()
            return unpack(self.children)
        end
        function f:GetNumChildren()
            return #self.children
        end
        function f:GetRegions()
            return unpack(self.regions)
        end
        function f:CreateTexture(_, layer)
            local t = Region("Texture", self, layer)
            self.regions[#self.regions + 1] = t
            return t
        end
        function f:CreateFontString(_, layer)
            local fs = Region("FontString", self, layer)
            self.regions[#self.regions + 1] = fs
            return fs
        end
        function f:DisableDrawLayer(layer)
            self.disabledLayer = layer
        end
        function f:SetAlpha(alpha)
            self.alpha = alpha
        end
        function f:Show()
            local came = not self.shown
            self.shown = true
            if came and self.scripts.OnShow then self.scripts.OnShow(self) end
        end
        function f:IsShown()
            return self.shown
        end
        function f:GetName()
            return frameName
        end
        function f:HookScript(event, hook)
            assert(not self.scripts[event])
            self.scripts[event] = hook
        end
        function f:Hide()
            self.shown = false
        end
        function f:SetSize(width, height)
            self.width, self.height = width, height
        end
        function f:SetHeight(height)
            self.height = height
        end
        function f:GetWidth()
            return self.width
        end
        function f:GetParent()
            return self.parent
        end
        function f:IsVisible()
            return self.shown and (self.parent == nil or self.parent:IsVisible())
        end
        function f:IsEnabled()
            return self.enabled
        end
        function f:LockHighlight() end
        function f:UnlockHighlight() end
        function f:SetHighlightTexture(file)
            self.highlight = self.highlight or self:CreateTexture(nil, "HIGHLIGHT")
            self.highlight:SetTexture(file)
        end
        function f:GetHighlightTexture()
            return self.highlight
        end
        function f:SetFontString(fs)
            self.fontString = fs
        end
        function f:GetFontString()
            return self.fontString
        end
        function f:SetText(text)
            self.fontString:SetText(text)
        end
        function f:GetText()
            return self.fontString:GetText()
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        Backdrop(f)
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        function f:CreateBackdrop(template)
            self.backdrop = Frame("Frame", self)
            self.backdrop:SetTemplate(template)
        end
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow:SetBackdrop({ edgeSize = size })
            self.shadow.length = size
        end
        return f
    end

    -- The templates with a left, middle and right piece.
    local THREE_PIECES = {
        InputBoxTemplate = true,
        PanelTabButtonTemplate = true,
        UIDropDownMenuTemplate = true,
        UIPanelButtonTemplate = true,
    }

    UIParent = Frame("Frame")
    function CreateFrame(objectType, frameName, parent, template)
        local f = Frame(objectType, parent, frameName)
        if THREE_PIECES[template] then
            f.Left, f.Middle, f.Right = f:CreateTexture(), f:CreateTexture(), f:CreateTexture()
        end
        if template == "PanelTabButtonTemplate" then
            f.LeftActive = f:CreateTexture()
        elseif template == "UIDropDownMenuTemplate" then
            f.Button = Frame("Button", f)
        elseif template == "UIPanelCloseButton" then
            function f:NarrationGetName() end
        elseif template == "UIPanelScrollFrameTemplate" then
            f.ScrollBar = Frame("Slider", f)
            f.ScrollBar.ScrollUpButton = Frame("Button", f.ScrollBar)
        end
        return f
    end

    -- C_AddOns: whether Mod Todo is loaded.
    C_AddOns = {
        IsAddOnLoaded = function(addon)
            return addon == "ModTodo" and opts.modTodo ~= false
        end,
    }

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return { type = "group", name = groupName, desc = desc, order = order, get = get, set = set, args = {} }
    end
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = {}
                return locales[app]
            end,
            GetLocale = function(_, app)
                return locales[app]
            end,
        },
        ["LibElvUIPlugin-1.0"] = {
            RegisterPlugin = function(_, pluginName, callback)
                client.plugin = pluginName
                client.optionsCallback = callback
            end,
        },
    }
    -- ElvUI's LibStub: a call gets a library, NewLibrary registers one (the embedded LibElvLook).
    LibStub = setmetatable({
        NewLibrary = function(_, major)
            libs[major] = {}
            return libs[major]
        end,
    }, {
        __call = function(_, libName)
            return assert(libs[libName], "no library " .. libName)
        end,
    })

    -- ElvUI: the engine, its profile defaults (P) and media.
    local E = { Libs = { ACH = ACH }, Options = { args = {} }, private = {} }
    local P = {}
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        rgbvaluecolor = { r = 0.2, g = 0.6, b = 1 },
        blankTex = "Interface\\ElvUI\\Blank",
        normTex = "Interface\\ElvUI\\Norm",
    }
    client.E = E

    ---Toolkit.lua's SetTemplate: the backdrop API on a frame without it, ElvUI's blank backdrop, its
    ---colours (the faded one for "Transparent"), the border colour.
    function E:SetTemplate(frame, template, _, ignoreUpdates)
        if not frame.SetBackdrop then Backdrop(frame) end
        frame.template, frame.ignoreUpdates = template or "Default", ignoreUpdates
        frame.templated = (frame.templated or 0) + 1
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = self.media.blankTex, edgeSize = 1 })
        local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
        frame:SetBackdropColor(c.r, c.g, c.b, template == "Transparent" and frame.customBackdropAlpha or c.a or 1)
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
    end
    function E:UpdateMedia(_) end

    -- Skins.lua's handlers: each adds its name to the frame's list, and keeps its first argument.
    local S = {}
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
        S[handler] = function(_, frame, argument)
            frame.handled = (frame.handled and frame.handled .. " " or "") .. handler
            frame.argument = argument
        end
    end
    function E:GetModule(moduleName)
        return ({ Skins = S })[moduleName]
    end
    function E:NewModule(moduleName)
        local module = { name = moduleName }
        function module:GetName()
            return self.name
        end
        function module:SecureHook(object, method, handler)
            hooksecurefunc(object, method, function(...)
                self[handler](self, ...)
            end)
        end
        client.modules[moduleName] = module
        return module
    end
    function E:RegisterModule(moduleName)
        client.registered = moduleName
    end
    local G = {}
    ElvUI = { E, {}, {}, P, G }

    ---@param parent table
    ---@return table
    local function Button(parent)
        return CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    end

    ---A row or column head that lights up under the mouse.
    ---@param parent table
    ---@return table
    local function Lit(parent)
        local b = CreateFrame("Button", nil, parent)
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        return b
    end

    ---What every window starts from. With `row`, Layout(count) makes the rows still missing and then
    ---sets the height of what holds them, as each of Mod Todo's own layouts does.
    ---@param frameName string
    ---@param row (fun(holder: table): table)?
    ---@return table
    local function Window(frameName, row)
        local f = CreateFrame("Frame", frameName, UIParent, "BackdropTemplate")
        f:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border" })
        f.rows = {}
        function f:Layout(count)
            local parent = self.content or self
            for i = #self.rows + 1, count do
                self.rows[i] = row(parent)
            end
            parent:SetHeight(20 * count)
        end
        return f
    end

    ---@param f table
    local function Close(f)
        f.close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    end

    ---@param f table
    local function Scroll(f)
        f.scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
        f.content = CreateFrame("Frame", nil, f.scroll)
    end

    ---Panel.lua: the popup, with one test in it.
    ---@return table
    function client:Panel()
        local f = Window("ModTodoPanel", function(panel)
            local r = CreateFrame("Frame", nil, panel)
            r.level, r.passed = CreateFrame("Button", nil, r), Button(r)
            r.edit = CreateFrame("EditBox", nil, r, "InputBoxTemplate")
            return r
        end)
        f.icon = f:CreateTexture()
        Close(f)
        f:Layout(1)
        return f
    end

    ---TestsWindow.lua.
    ---@return table
    function client:Tests()
        local f = Window("ModTodoTests", Lit)
        Close(f)
        f.showAll = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
        f.head = Lit(CreateFrame("Frame", nil, f))
        Scroll(f)
        f.done = Button(f)
        return f
    end

    ---Features.lua, with one feature in it.
    ---@return table
    function client:Features()
        local f = Window("ModTodoFeatures")
        Scroll(f)
        f.row = CreateFrame("Frame", nil, f.content)
        f.row.bar = f.row:CreateTexture()
        f.row.bar:SetColorTexture(1, 0, 0, 1)
        f.tabs = {}
        for i = 1, 3 do
            local template = opts.plainTabs and "UIPanelButtonTemplate" or "PanelTabButtonTemplate"
            f.tabs[i] = CreateFrame("Button", nil, f, template)
        end
        return f
    end

    ---Priority.lua.
    ---@return table
    function client:Priority()
        return Window("ModTodoPriority", function(window)
            local r = CreateFrame("Frame", nil, window)
            r.urgent, r.down, r.up = Button(r), CreateFrame("Button", nil, r), CreateFrame("Button", nil, r)
            return r
        end)
    end

    ---Settings.lua's settings.
    ---@return table
    function client:Settings()
        local f = Window("ModTodoSettings")
        f.dropDown = CreateFrame("Frame", "ModTodoGap", f, "UIDropDownMenuTemplate")
        f.dropDown:SetSize(200, 32) -- UIDropDownMenu_SetWidth(150) adds 25 on both sides
        return f
    end

    ---Settings.lua's export.
    ---@return table
    function client:Export()
        local f = Window("ModTodoExport")
        Scroll(f)
        f.box = CreateFrame("EditBox", nil, f.scroll)
        return f
    end

    ---Every window, those with nothing of their own included.
    ---@return table[]
    function client:All()
        return {
            self:Panel(),
            self:Tests(),
            self:Features(),
            self:Priority(),
            self:Settings(),
            self:Export(),
            Window("ModTodoWhatsNew"),
            Window("ModTodoTour"),
        }
    end

    -- The plugin's files, then login: ElvUI reads the profile, defaults included.
    for _, file in ipairs(TOC_FILES) do
        assert(loadstring(AsPackaged(file, opts.dev), "@" .. file))(name, client.ns)
    end
    E.db, E.global = copy(P), copy(G)
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    -- WindTools: its skin settings and its Skins module's CreateShadow.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.private.WT = { skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false } }
        local W = {
            Modules = {
                Skins = {
                    CreateShadow = function(_, frame)
                        frame.shadow = Frame("Frame", frame)
                        frame.shadow.wind = true
                    end,
                },
            },
        }
        _G.WindTools = { W }
    end
    -- Eltruism: its shadow settings and ShadowColor.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = { skins = { shadow = { enable = opts.eltruism, length = 4 } } }
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
        }
    end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---Lets the clock run, and the timers with it.
    ---@param seconds number
    function client:Advance(seconds)
        self.now = self.now + seconds
        local due = self.timers
        self.timers = {}
        for _, timer in ipairs(due) do
            if timer.at <= self.now then
                timer.run()
            else
                self.timers[#self.timers + 1] = timer
            end
        end
    end
    ---Lets time pass: the OnUpdate of every frame on UIParent that shows.
    ---@param elapsed number? default 1 second
    function client:Tick(elapsed)
        for _, frame in ipairs({ UIParent:GetChildren() }) do
            local update = frame.scripts.OnUpdate
            if update and frame:IsVisible() then update(frame, elapsed or 1) end
        end
    end
    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        local page = self:LoadOptions();
        (page.args[key].set or page.set)({ key }, value)
    end
    return client
end
