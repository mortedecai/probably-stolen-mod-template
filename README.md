# Probably Stolen Mod

A mod for [Probably Stolen](https://store.steampowered.com/app/4348910/), built on
[probably-stolen-mod-template](https://github.com/mortedecai/probably-stolen-mod-template):
a C# (netstandard2.1) mod for the game's official mod loader, with tests, docs and release
packaging for the Steam Workshop, Nexus Mods and your own site.

## Quick start

1. **Use this template** on GitHub, then run **Actions > Initialize mod from template**
   (or `tools/init-mod.sh <ProjectName> <mod_id> "<Display Name>"` locally).
2. Copy `Local.props.example` to `Local.props` and set `GameDir` to the folder containing
   `Probably Stolen.exe` (or set `PROBABLY_STOLEN_DIR`).
3. `dotnet build` builds and installs into `<game>/Mods/`. `dotnet test` runs the tests.
4. **Settings > Pages > Source: GitHub Actions** to publish the docs.

## Workflows

| Workflow | When | What |
|---|---|---|
| CI | push, pull request | Tests that need no game, docs build, script checks. With your own runner: full build against the game. |
| Docs | push to `main` touching `docs/` | `docs/<section>/*.adoc` to GitHub Pages, plus HTML zips for your website. |
| Release | tag `v<ModVersion>` | Checks, tests, docs zips, mod zips (Workshop, manual install), checksums, GitHub release. |
| Initialize mod from template | manual, once | Renames the placeholders. |

The game's DLLs can't be uploaded anywhere (the modding Code of Conduct forbids redistributing
them), so GitHub's runners can't compile the mod itself. Either register your gaming PC as a
self-hosted runner, or build release zips locally and add them to the draft release. Details,
release steps and Workshop upload: [developer guide](docs/developer/index.adoc).

## Layout

```
src/ProbablyStolenMod/        the mod (manifest.xml, ModEntry.cs, Logic/, Textures/, ...)
tests/ProbablyStolenMod.Tests unit tests (Logic/) and manifest/asset checks, no game needed
docs/<section>/               AsciiDoc: user-guide, developer, design (+ images/, tools/)
build/Package.targets         release packaging
steam/                        Workshop upload script and item ID
tools/                        init, docs build, changelog helpers
```

Official modding guide: https://github.com/dragonpan2/probably-stolen-modding
