# Create Logistics

Private NeoForge 1.21.1 modpack, played by the author and one friend. Forked from All The Mods 10 (ATM10). This folder is the live Modrinth App profile **and** the git repo (private GitHub remote, managed via GitHub Desktop). There is no separate dev copy.

## The pack's idea

- **All logistics via Create**: belts, funnels, chutes, trains, contraptions. No pipes, no AE2/ME networks, no teleporting items. The endgame is still crafting the ATM Star, but only through Create-style factories.
- Many non-Create mods (AE2, Refined Storage, pipes, etc.) are still installed as ATM10 leftovers or dependencies. Using them is "against the rules" on an honor-system basis — the pack isn't released, so they don't have to be removed or blocked. Don't lean on them in recipes or suggestions; it's fine to point out when something would open a new bypass.
- Long term the pack drifts away from ATM10 toward its own recipes and quests. It's a side project: the author would rather play than develop, so prefer small, low-maintenance changes over big systems. Don't rewrite quests unprompted.

## Working in this repo

- **Tracked:** `mods/` (jars committed directly — mods come from Modrinth and from CurseForge downloads), `config/`, `kubejs/`, `defaultconfigs/`, `datapacks/`, `resourcepacks/`, `shaderpacks/`, `schematics/`. Everything else is in `.gitignore` (worlds, backups, logs, caches, per-player files).
- **Commit every change you make, one logical change per commit**, with a clear message. The author reviews history and reverts in GitHub Desktop, so messages should say what changed in-game terms (e.g. "Restore ATM Star recipe from ATM10 6.x"). **Push to `origin` right after committing** (tags too); the author wants everything on GitHub without doing it by hand.
- The author doesn't use git commands — explain git steps in GitHub Desktop terms if they need to do something.
- Mods are added/removed by the author in the Modrinth App (or by dropping a CurseForge jar into `mods/`). After a mod change: launch once (generates configs), then commit everything together.
- Releases are annotated git tags (`v0.2.2`, `v0.2.3`, …) with in-game release notes in the tag message, each also published as a GitHub release (`gh release create vX --verify-tag --notes-from-tag --latest`, no attached files). The folder name has no version. Sharing with the friend: the author exports an `.mrpack` from the Modrinth App by hand (same folders git tracks; no saves, logs, `options.txt` or per-player data) and sends it via wormhole. Not the Modrinth App's built-in profile sharing (buggy), and not git. The pack version shown in-game is `modpackVersion` in `config/bcc-common.toml`; bump it with each release tag.
- Testing: `/reload` for `kubejs/server_scripts`, F3+T for `client_scripts`, full restart for `startup_scripts`. Errors show up in `logs/latest.log` and `logs/kubejs/`.
- Pack-specific KubeJS goes under a `modpack/` folder (e.g. `kubejs/server_scripts/modpack/`), not into the per-mod folders inherited from ATM10.

## Safety — read before risky changes

- **Worlds are not in git.** Main world: `saves/Survival Create`. Reverting a file does not undo what already happened to a world.
- Before removing mods, changing worldgen, or anything that touches item/block IDs: remind the author to back up the world first, and test on a copy of it. Removing a mod silently deletes its blocks/items from a world on load — always warn about this.
- Changes must stay compatible with the existing world (no breaking item/block IDs or recipes the players' factories depend on) unless the author explicitly agrees.
- **Minecraft must be closed** before switching branches, reverting mod changes, or copying world folders (Windows locks jars and world files).
- **Never run `git clean`** — with `-x` it deletes ignored files, i.e. the worlds and backups.
- Don't rename the profile folder from outside the Modrinth App; the app's database (`ModrinthApp/app.db`, table `instances.path`) points to it.

## Licensing

ATM10's quests (`config/ftbquests/`) and KubeJS scripts are All Rights Reserved. The GitHub repo must stay private.
