---@meta
-- Editor-only types: the parts of ElvUI, LibElvLook and Mod Todo the plugin touches, as their own
-- code defines them, and the plugin's own tables. Not in the .toc, not in releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [4] table<string, table> profile defaults (P)
---@field [5] table<string, {dev: ModTodoSkinDev}> global defaults (G)

---@type ElvUIGlobal
ElvUI = nil

---@class ElvUIEngine
---@field db table<string, any> the profile; the plugin's settings under its folder name
---@field global table<string, {dev: ModTodoSkinDev}>
---@field Libs {ACH: LibAceConfigHelper}
---@field Options {args: table<string, table>}
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): ModTodoSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)

---@class ModTodoSkinModule
---@field GetName fun(self: ModTodoSkinModule): string
---@field SecureHook fun(self: ModTodoSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): the handlers the plugin uses.
---@class ElvUISkins
---@field HandleButton fun(self: ElvUISkins, button: Frame)
---@field HandleCheckBox fun(self: ElvUISkins, checkBox: Frame)
---@field HandleCloseButton fun(self: ElvUISkins, button: Frame)
---@field HandleDropDownBox fun(self: ElvUISkins, dropDown: Frame, width: number?, template: string?, old: boolean?) old: a UIDropDownMenuTemplate
---@field HandleEditBox fun(self: ElvUISkins, editBox: Frame)
---@field HandleNextPrevButton fun(self: ElvUISkins, button: Frame, direction: string?)
---@field HandleScrollBar fun(self: ElvUISkins, scrollBar: Frame)
---@field HandleTab fun(self: ElvUISkins, tab: Frame)

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?, hidden: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table

---ElvUI's Toolkit adds these to every frame.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?)
---@field customBackdropAlpha? number how see-through ElvUI makes the backdrop, over its own setting

---A part of one of Mod Todo's windows, by the fields the skin knows it by: those of Blizzard's
---templates, and the two arrows of a row in the priority window.
---@class ModTodoPart : Frame
---@field Left? Texture
---@field LeftActive? Texture
---@field Button? Button
---@field NarrationGetName? function
---@field up? Button
---@field down? Button

---LibElvLook-1.0, the part the plugin calls. Libs/ is left out of the LS (.wowluarc.json): the
---library's own annotations declare ElvUI as possibly nil, which this plugin requires.
---@class LibElvLook
---@field HasShadowAddon fun(self: LibElvLook): boolean whether Eltruism or WindTools is loaded
---@field SetShadow fun(self: LibElvLook, frame: Frame, wanted: boolean?): boolean shows or hides the shadow

---The plugin's settings in the profile (Core.lua's P[NAME]).
---@class ModTodoSkinSettings
---@field opaque boolean the windows without ElvUI's see-through alpha
---@field shadow boolean Eltruism's or WindTools' shadow round the windows

---Skin.lua.
---@class ModTodoSkinSkin
---@field kinds table<string, string>
---@field Kind fun(frame: Frame): string?
---@field Part fun(frame: Frame)
---@field Window fun(window: Frame)
---@field Refresh fun()

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The addon's private namespace, shared by its files.
---@class ModTodoSkinNamespace
---@field NAME string
---@field db fun(): ModTodoSkinSettings
---@field InsertOptions fun()
---@field Skin ModTodoSkinSkin
---@field ModTodo {Start: fun()}
---@field Log fun(category: string, text: string, problem: string?)
---@field DevOptions? fun(): table only in a repository copy (Dev.lua)

---A window in the in-game tests, once ElvUI gave it a backdrop.
---@class ModTodoSkinWindow : Frame
---@field GetBackdropColor fun(self: ModTodoSkinWindow): number, number, number, number

---What Dev.lua keeps: the switch, and when each window was shot, which finds its screenshot.
---@class ModTodoSkinDev
---@field on boolean
---@field shots table<string, string>
