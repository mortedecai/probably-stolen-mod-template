# Probably Stolen Mod

A mod for [Probably Stolen](https://store.steampowered.com/app/4348910/), built on
[probably-stolen-mod-template](https://github.com/mortedecai/probably-stolen-mod-template):
a C# (netstandard2.1) mod for the game's official mod loader, with tests, docs and release
packaging for the Steam Workshop, Nexus Mods and your own site.

## Quick start

1. **Use this template** on GitHub to create your mod's repository, and clone it.
2. Open the repository in [Claude Code](https://claude.com/claude-code) and run
   `/probably-stolen-new-mod`. The skill asks for the mod ID, names, version and starter
   content, finds your game folder, then writes the mod project, tests, solution and
   `Local.props`, and checks the result with `dotnet test`.
   (Without Claude Code, follow `.claude/skills/probably-stolen-new-mod/SKILL.md` by hand:
   the files to write are in its `templates/` folder.)
3. `dotnet build` builds and installs into `<game>/Mods/`. `dotnet test` runs the tests.
4. When the mod is public and ready, turn on GitHub Pages for the docs: Settings > Pages >
   Source: GitHub Actions, then the repository variable `PUBLISH_DOCS` = `true`.

## Workflows

| Workflow | When | What |
|---|---|---|
| CI | push, pull request | Tests that need no game, docs build, script checks. With your own runner: full build against the game. |
| Docs | push to `main` touching `docs/` | `docs/<section>/*.adoc` to HTML and PDF, zips for your website; GitHub Pages once `PUBLISH_DOCS` is `true`. |
| Release | tag `v<ModVersion>` | Checks, tests, docs zips, mod zips (Workshop, manual install), checksums, GitHub release. |

The game's DLLs can't be uploaded anywhere (the modding Code of Conduct forbids redistributing
them), so GitHub's runners can't compile the mod itself. Either register your gaming PC as a
self-hosted runner, or build release zips locally and add them to the draft release. Details,
release steps and Workshop upload: [developer guide](docs/developer/index.adoc).

## Layout

```
.claude/skills/probably-stolen-new-mod/   bootstrap skill and its file templates
docs/<section>/               AsciiDoc: user-guide, developer, design (+ images/, tools/)
build/Package.targets         release packaging
steam/                        Workshop upload script and item ID
tools/                        docs build, changelog helper
```

After bootstrapping, the mod adds:

```
<Project>.sln
src/<Project>/                the mod (manifest.xml, ModEntry.cs, Logic/, Textures/, ...)
tests/<Project>.Tests/        unit tests (Logic/) and manifest/asset checks, no game needed
```

Official modding guide: https://github.com/dragonpan2/probably-stolen-modding
