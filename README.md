# ElvUI Mod Todo Skin

An ElvUI plugin that puts ViperXpyro's **[Mod Todo](https://www.curseforge.com/wow/addons/mod-todo)**
(offers the tests of the addons you develop while you play) in ElvUI's look, for WoW: Forever.

> [!NOTE]
> **Inspiration:** I test my addons with Mod Todo in an ElvUI interface, and wanted its popup to look
> like the rest of it.

All of its windows are done: the popup with tests, `/mtd tasks`, `/mtd features`, `/mtd priority`,
`/mtd settings`, `/mtd export`, What's new and the demo tour. They get ElvUI's backdrop, buttons,
tick boxes, scroll bars, dropdowns, tabs and arrows. The colours that tell you something, such as how
far a feature is or what blocks a release, stay Mod Todo's own.

With Eltruism or WindTools loaded and that addon's own shadows on, the windows get its shadow.

## Use

`/ec` > **Mod Todo Skin**: opaque or see-through, and the shadows. `/mtd demo` shows most of the windows
with made-up tests.

## How it works

Mod Todo has no skin API and keeps its code in a private namespace, but gives every window a global
name.

- `ModTodo.lua` finds the windows. Each is made on first use, so ten times a second it looks for the
  ones still awaited, and stops when it has them all.
- `Skin.lua` knows a part of a window by the Blizzard template it comes from (`Skin.Kind`), and hands it
  to ElvUI's own handler for that template, once. Mod Todo makes rows as it needs them, and sets the
  height of what holds them each time it has laid them out. That is when new rows are painted: before
  they are on the screen, with nothing running in between.
- The shadows come from [LibElvLook-1.0](https://github.com/Langmans/LibElvLook-1.0), which reads
  Eltruism's and WindTools' options and makes the shadow as that addon does.
- `Debug.lua` logs what the plugin finds, with _DebugLog installed: a tab of its own under `/dl`.

The windows are painted again after `E:UpdateMedia` and after an option changes.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. Before the tests, `Libs/` is
fetched from the `.pkgmeta` externals, at the tag a release packs. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI and
Blizzard's templates; it is only in development builds.

So is `Dev.lua`: with "Dev screenshots" on under `/ec` > Mod Todo Skin, the first time each of Mod
Todo's windows comes up painted, it says so in chat and takes a screenshot.

## License

MIT, see [LICENSE](LICENSE).
