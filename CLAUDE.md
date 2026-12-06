# Probably Stolen mod repository

This repository was made from probably-stolen-mod-template.

- When the user asks to create a new Probably Stolen mod (for example "Create new probably
  stolen mod", "start a new mod", "bootstrap the mod"), use the `probably-stolen-new-mod`
  skill in `.claude/skills/probably-stolen-new-mod/`.
- Never download, copy or run the official `create-mod.bat`. Never commit or upload the game's
  files (DLLs from `Probably Stolen_Data/Managed`, sprites, decompiled code).
- Keep game-independent code in `src/<Mod>/Logic/` and test it in `tests/<Mod>.Tests/`.
- Releasing, docs and the Workshop upload: `docs/developer/index.adoc`.
