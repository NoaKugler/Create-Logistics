# Create Logistics

Private NeoForge 1.21.1 modpack, played by the author and one friend. Forked from All The Mods 10 (ATM10). This folder (`%APPDATA%\Silktouch\packs\create-logistics`, Silktouch's own storage) is a **Silktouch project**: the pack's source, kept in git (private GitHub remote). It is also the Orca project, so Claude sessions start here. The game runs from the Modrinth App profile `%APPDATA%\ModrinthApp\profiles\Create Logistics`, which Silktouch keeps in sync with this folder. That profile is only where the game runs. It holds the world, the backups, logs and per-player files, and has no git repo, no CLAUDE.md, and no Claude sessions.

## The pack's idea

- **All logistics via Create**: belts, funnels, chutes, trains, contraptions. No pipes, no AE2/ME networks, no teleporting items. The endgame is still crafting the ATM Star, but only through Create-style factories.
- Many non-Create mods (AE2, Refined Storage, pipes, etc.) are still installed as ATM10 leftovers or dependencies. Using them is "against the rules" on an honor-system basis — the pack isn't released, so they don't have to be removed or blocked. Don't lean on them in recipes or suggestions; it's fine to point out when something would open a new bypass.
- Long term the pack drifts away from ATM10 toward its own recipes and quests. It's a side project: the author would rather play than develop, so prefer small, low-maintenance changes over big systems. Don't rewrite quests unprompted.

## Layout (Silktouch format)

- `pack.toml`: name, version, Minecraft and NeoForge version, which game files count as changes (`[capture]`).
- `mods/`, `resourcepacks/`, `shaderpacks/`: one `<slug>.pm.toml` per item. Modrinth content is a link; jars and zips that aren't on Modrinth (CurseForge downloads, the patched Create jar) are stored in `files/`.
- `overrides/`: files copied as-is into the game folder: `config/`, `kubejs/`, `defaultconfigs/`, `schematics/`, shader settings, `servers.dat`.
- `groups.toml`: folders in Silktouch's Content tab (cosmetic).

## Working in this repo

- The author works in Silktouch: adding, updating and removing mods, recipes, configs, quests, commits, pushes and releases all happen there. Explain steps in Silktouch terms.
- Edit files here, never in the profile: Silktouch copies changes into the profile, and copies configs the game changes back here as uncommitted changes.
- Mods are added, updated and removed in Silktouch, not in the Modrinth App. Silktouch only copies `config/`, `defaultconfigs/` and `kubejs/` changes back from the profile. A mod added in the Modrinth App never reaches this project or the friend.
- **Commit every change you make, one logical change per commit**, with a clear message saying what changed in-game terms (e.g. "Restore ATM Star recipe from ATM10 6.x"). **Push to `origin` right after committing** (tags too).
- Releases are annotated git tags (`v0.2.6`, …) with in-game release notes in the tag message, each also published as a GitHub release (`gh release create vX --verify-tag --notes-from-tag --latest`, no attached files). The pack version shown in-game is `modpackVersion` in `overrides/config/bcc-common.toml`; bump it and `version` in `pack.toml` with each release tag. The friend gets an `.mrpack` from Silktouch's Settings › Export.
- Testing: `/reload` for `kubejs/server_scripts`, F3+T for `client_scripts`, full restart for `startup_scripts`. Errors show up in the profile's `logs/latest.log` and `logs/kubejs/`.
- Pack-specific KubeJS goes under a `modpack/` folder (e.g. `overrides/kubejs/server_scripts/modpack/`), not into the per-mod folders inherited from ATM10.
- History before the Silktouch format (mod jars committed directly) ends at the tag `pre-silktouch`.

## Safety — read before risky changes

- **Worlds are not in git** and not in this folder. Main world: `saves/Survival Create` in the profile. Reverting a file does not undo what already happened to a world.
- Before removing mods, changing worldgen, or anything that touches item/block IDs: remind the author to back up the world first, and test on a copy of it (Silktouch's Run uses its own test instance). Removing a mod silently deletes its blocks/items from a world on load — always warn about this.
- Changes must stay compatible with the existing world (no breaking item/block IDs or recipes the players' factories depend on) unless the author explicitly agrees.
- **Minecraft must be closed** before switching branches or reverting mod changes (Windows locks jars), and before copying world folders.
- Never touch the profile's `saves/`, `simplebackups/` or per-player files.
- The profile folder holds the only copy of the world, and its backups in `simplebackups/`. Never delete the profile or its Modrinth App instance. When removing it from a tool's list (GitHub Desktop, Orca), never choose an option that also deletes or recycles the folder.
- Don't rename the profile folder from outside the Modrinth App; the app's database (`ModrinthApp/app.db`, table `instances.path`) points to it.

## Licensing

ATM10's quests (`overrides/config/ftbquests/`) and KubeJS scripts are All Rights Reserved. The GitHub repo must stay private.
