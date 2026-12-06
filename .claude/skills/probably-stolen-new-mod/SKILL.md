---
name: probably-stolen-new-mod
description: Bootstrap a new Probably Stolen mod in this repository (mod project, manifest, tests, solution, Local.props, starter content) after asking the author their choices. Use when the user says "Create new probably stolen mod", asks to create, start, set up or scaffold a new Probably Stolen mod, or runs /probably-stolen-new-mod.
---

# Bootstrap a Probably Stolen mod in this repository

Probably Stolen (Unity, Mono) has an official built-in mod loader. A mod is a C# class
library targeting `netstandard2.1` plus a `manifest.xml`, installed into
`<game>/Mods/<Folder>/`. Never use BepInEx or MelonLoader.

This repository came from **probably-stolen-mod-template**. It already has the workflows
(CI, docs, release), `Directory.Build.props`, `build/Package.targets`, `docs/`, `steam/` and
`tools/`. This skill adds the mod itself, in the layout those expect:

```
<Project>.sln
Local.props                     machine-specific GameDir (git ignores it)
src/<Project>/                  <Project>.csproj, manifest.xml, ModEntry.cs, preview.png,
                                Logic/, Textures/Items/, Sounds/, Localization/, LootTables/, Books/
tests/<Project>.Tests/          xUnit tests that need no game
```

Write every file yourself from `templates/` next to this file, replacing the `{{TOKENS}}`.
**Never download, copy or run the official `create-mod.bat`**, or any other script from the
modding repo. For starter content not covered here, read the matching section of the
developers' guide (https://github.com/dragonpan2/probably-stolen-modding, `ModdingGuide.md`)
as documentation only, and check `APIChanges.md` there if an API below seems to have changed.

## 0. Check the repository

- Work from the repository root: the folder with `Directory.Build.props` and
  `build/Package.targets`. If they are missing, this is not a template repository: stop and
  say so.
- If any `src/*/manifest.xml` exists, the mod is already bootstrapped (one mod per
  repository): stop and say so.

## 1. Settings

Look for these, in this order: what the author says in this conversation; a "Probably
Stolen modding settings" note in memory or CLAUDE.md; an existing `Local.props`; the
`PROBABLY_STOLEN_DIR` environment variable (game folder only).

| Setting | Meaning | If missing |
|---|---|---|
| Game folder | Folder containing `Probably Stolen.exe`, or any folder holding a copy of `Probably Stolen_Data/Managed/` (for example on a Mac) | Ask. You may suggest a path you found, but confirm it. Steam libraries are listed in `Steam/steamapps/libraryfolders.vdf`; the game is in `<library>/steamapps/common/Probably Stolen`. |
| Author | Default `<Author>` | Ask. Suggest the git `user.name`. |
| Use defaults without asking | `yes` lets you skip the questions in step 2 | Treat as `no`. |

Check that `<game folder>/Probably Stolen_Data/Managed/Assembly-CSharp.dll` exists. If it
does not, the mod cannot be compiled yet: carry on (the tests do not need the game) and say
so at the end. If you learned a setting by asking, offer to save it as a note:

```
Probably Stolen modding settings:
- Game folder: <path>
- Author: <name>
- Use defaults without asking: no
```

## 2. Ask the author

Ask every question below in **one** message, each with its default shown, and wait for the
reply. Skip a question only when the author already answered it or said to use defaults.

1. **Mod ID**: the permanent unique key (player approvals, saves and the Workshop use it).
   Lower case letters, digits, `_`, `-`, `.`; not starting with `.`; at most 64
   characters. Suggest `<author_name>_<mod_name>`: the author (question 4's default) and a
   short mod name from what the mod is about, each lower case with spaces and other
   characters turned into `_`, for example `mortedecai_synth_noodles`. The author prefix
   keeps IDs from different authors apart. If the author changes their name in question 4,
   update the suggested ID to match before the summary.
2. **Project name**: the C# namespace, DLL and `Mods/` folder name. Letters and digits,
   starting with a letter. Default: the mod name part of the ID (without the author
   prefix) in PascalCase, for example `SynthNoodles` (prefix `Mod` if it would start with
   a digit).
3. **Display name**. Default: the mod name part of the ID in title case, for example
   `Synth Noodles`.
4. **Author**. Default: the configured author.
5. **Mod version**. Default `0.1.0`. Release tags will be `v<version>`.
6. **One-line description**. Default: `A mod for Probably Stolen.`
7. **Target game version** for `<GameVersions>`. Default `1.0.0`: major.minor.patch, never
   one revision and never an open range like `1.0+`.
8. **Starter content**, any of:
   - a. Bare entry class only (logging in Init/OnEnable/OnDisable). *Default.*
   - b. An example item with a placeholder sprite in `Textures/Items/`.
   - c. An F9 dev-menu button that spawns that item (needs b).
   - d. An `OnGameLoadedInit` hook stub, for code that needs a loaded save.
   - e. An example Harmony postfix patch (needs Harmony, question 9).
   - f. Anything else the author names (localization, loot table JSON, game option...):
     build it from the matching `ModdingGuide.md` section.
9. **Reference Harmony** (`0Harmony.dll`)? Default no (not officially supported by the game).
10. **Build and install into the game now**? Default yes (only if the game folder was found).
11. **Commit the result**? Default yes.

Then show a short summary (paths, ID, names, extras) and ask to go ahead, unless the author
said to use defaults.

## 3. Write the files

Tokens: `{{PROJECT}}`, `{{MOD_ID}}`, `{{DISPLAY_NAME}}`, `{{AUTHOR}}`, `{{MOD_VERSION}}`,
`{{DESCRIPTION}}`, `{{GAME_VERSION}}`, and in the .sln `{{MOD_GUID}}` and `{{TESTS_GUID}}`
(two fresh upper-case GUIDs). Escape `&`, `<`, `>` in manifest text.

| Template | Write to |
|---|---|
| `templates/Project.sln` | `<Project>.sln` |
| `templates/mod/Project.csproj` | `src/<Project>/<Project>.csproj` |
| `templates/mod/manifest.xml` | `src/<Project>/manifest.xml` |
| `templates/mod/ModEntry.cs` | `src/<Project>/ModEntry.cs` |
| `templates/mod/Logic/PriceMath.cs` | `src/<Project>/Logic/PriceMath.cs` |
| `templates/mod/preview.png` | `src/<Project>/preview.png` (binary copy: the Workshop preview placeholder) |
| `templates/tests/Project.Tests.csproj` | `tests/<Project>.Tests/<Project>.Tests.csproj` |
| `templates/tests/*.cs` | `tests/<Project>.Tests/` |

Also:

- Create `src/<Project>/Textures/Items/`, `Sounds/`, `Localization/`, `LootTables/`, `Books/`,
  each with an empty `.gitkeep` unless starter content puts a file there.
- `Local.props` at the repository root (never committed; `.gitignore` covers it):

  ```xml
  <Project>
    <PropertyGroup>
      <GameDir>{{GAME FOLDER}}</GameDir>
    </PropertyGroup>
  </Project>
  ```

  Skip it if the game folder is unknown or `PROBABLY_STOLEN_DIR` already points to it.
- `README.md`: replace the first heading and the paragraph under it with the display name
  and description, and keep the rest.
- `CHANGELOG.md`: make the first released section `## [{{MOD_VERSION}}]` with `- First version.`
- Harmony (question 9): in the `.csproj`, uncomment the `0Harmony` reference.

### Starter content

Add only what the author chose, in `ModEntry.cs` unless said otherwise.

- **Example item (b)**: ask for the item's id, name and price if the author has not said;
  otherwise use a clearly placeholder item. Subscribe in `OnEnable`
  (`ModHook.OnModItemDirectoryInit += RegisterItems;`), unsubscribe in `OnDisable`
  (`-= RegisterItems`), and add:

  ```csharp
  void RegisterItems(ModItemDirectory dir)
  {
      dir.Add("{{ITEM ID}}", () =>
      {
          GameItem item = ItemDirectory.CreateEmptyItem("{{ITEM ID}}")
              .SetName("{{ITEM NAME}}")
              .SetSpriteAndShapeFromMod(ModId, "{{ITEM ID}}"); // (mod ID, PNG file name)
          item.unitValue = {{PRICE}};  // base price
          item.shortDescription = "{{SHORT DESCRIPTION}}";
          item.flavorText = "{{FLAVOR TEXT}}";
          return item;
      });
  }
  ```

- **Placeholder sprite** (with b): `src/<Project>/Textures/Items/{{ITEM ID}}.png`, directly
  in that folder (subfolders are ignored; the tests require lower-case names). The item's
  inventory shape comes from its non-transparent pixels. Draw a 32×32 flat block:
  transparent background, fill (162,114,172), 1 px outline (41,34,52), no anti-aliasing.
  Use whatever can draw it (Python + Pillow; on Windows, PowerShell with `System.Drawing`).
  If nothing can, leave the folder empty and say so.
- **F9 spawn button (c, needs b)**: in `OnEnable`

  ```csharp
  ModHelper.AddDebugFunction(ModId, ModHelper.DEBUG_CATEGORY_SPAWN, "Spawn {{ITEM NAME}}",
      () => ModHelper.MoveItemToInventory(ModHelper.SpawnItem("{{ITEM ID}}")));
  ```

  and `ModHelper.RemoveDebugFunctions(ModId);` in `OnDisable`.
- **Game-loaded hook (d)**: `ModHook.OnGameLoadedInit += OnGameLoaded;` in `OnEnable`,
  `-=` in `OnDisable`, and an empty `void OnGameLoaded() { }` with a comment that a save is
  loaded and game systems exist from there on.
- **Harmony patch (e, needs Harmony)**: `src/<Project>/Patches.cs` with `using HarmonyLib;`
  and a `[HarmonyPatch(typeof(<GameType>), "<Method>")]` static class whose `Postfix` only
  logs. The loader applies patches by itself; never call `PatchAll()`. Patch only game
  types: patching system or engine types counts as `reflection-external`, which the game
  refuses. Add a comment in `ModEntry` that the loader applies the assembly's patches.
- **Anything else (f)**: build it from the matching `ModdingGuide.md` section. Keep
  game-independent rules and maths in `Logic/` (no game or Unity types there) and add
  tests for them in `tests/<Project>.Tests/`.

The example `Logic/PriceMath.cs` and `LogicTests.cs` show the pattern: keep them unless the
author asks to remove them, and say they are examples.

## 4. Check

1. `dotnet test tests/<Project>.Tests` must pass (no game needed). Fix and rerun if not.
2. If the author chose to build: `dotnet build` from the repository root (builds the .sln and
   installs into `<game>/Mods/<Project>/`). A missing game folder is the usual error.
3. Optionally `dotnet build -c Release -p:PackageMod=true -p:InstallMod=false` to show the
   release zips in `artifacts/package/`.

If there is no shell (for example only a folder connection from a cloud session), write the
files and give the author these commands to run instead.

If `dotnet` is not on PATH, look for it in the usual install folders
(`~/.dotnet`, `C:\Program Files\dotnet`, `/usr/local/share/dotnet`) and say where you found it.

## 5. Commit and finish

If chosen: `git add -A` then `git commit -m "Bootstrap <Display name> mod"`. Do not push
unless the author asks.

Report what was created and the check results, then the next steps:

1. Open `<Project>.sln` in Rider or Visual Studio.
2. Start the game, open the Mods menu, activate the mod, restart the game.
3. With an empty `dev.txt` next to `Probably Stolen.exe`: the F8 console shows log lines
   starting with `[<Display name>]`; run `mod-scan <id>` before publishing; F9 has any debug
   button.
4. Replace `src/<Project>/preview.png` (the Workshop preview, under 1 MB).
5. Releasing, docs and the Workshop upload: `docs/developer/index.adoc`.
