# Dialog Greetings by Expand

## Merged mod

Also holds NPC Talk Stop since 1.2.0 (`nts_talk_stop.script`, log tag `[NTS]`, planner id 199401, no MCM). Expand has run the stop behaviour in game (told 2026-12-17). Decisions and history of the merged mod: `docs/parts/npc-talk-stop/`.

Goal: stalkers say their greeting line when the player opens a dialog with them, and (MCM, on by default) no longer
greet the player every time he walks past within 3 m. Standalone, no base GAMMA mod required, no replaced scripts.
Shipped readmes: `src/README_EN.txt`, `src/README_RU.txt` (cp1251).

## Files
- `src/gamedata/scripts/dlg_greet.script`: all logic (log tag `[DialogGreetings]`).
- `src/gamedata/scripts/dlg_greet_mono.script` + `configs/misc/sound/script_sound_dlg_greet_mono.ltx`: Monolith
  greetings (1.1.0, merged from `D:\Claude Mods\_retired-mods\monolith-voice-greetings`, whose `CLAUDE.md` holds the voice-file facts; that
  mod is obsolete, its GitHub repo unchanged). Faction = `pool[npc_id % #pool + 1]`; `_3` voice -> masked lines.
  Inactive while `mvg_greet` is loaded. Defaults on: master, Sin, Military (Expand's yes 2026-12-14).
- `src/gamedata/scripts/dlg_greet_mcm.script`: MCM menu (id `dlg_greet`, single page). Defaults must match
  `DEFAULTS` in the main script.
- `src/gamedata/configs/misc/sound/script_sound_dlg_greet.ltx`: sound theme `[dlg_greet_hello]`, auto-included by
  vanilla `script_sound.ltx` (`#include "script_sound_*.ltx"`).
- `src/gamedata/configs/text/{eng,rus}/ui_st_dlg_greet_mcm.xml`: MCM strings (rus = Windows-1251).

## Version
In `mod.json`, both readme titles + history, script header, both MCM text files (comment line).

## Profiles
- `v31.1 - radiation rework` and `G.A.M.M.A`: no conflicting mods found (no enabled mod overrides `xr_sound.script`,
  `sound_theme.script` or `[meet_hello]`). GAMMA `dev2` (2026-11-14): same, Anti-Lag doesn't touch these scripts.
- Voiced Actor mods (actor voice) don't hook the dialog opening.

## Stop-and-look option (1.3.0, Expand 2026-12-22)

- **MCM** `stare` (on) and `stare_dist` (0-5 m, step 0.5, default 1; 0 = never): replaces every non-zero, non-weapon
  entry of `close_distance` / `far_distance`, default meet and `[meet@generic_lager]`. Off = vanilla distances.
- Weapon warning entries keep their distances unless `no_weapon_reaction` is on (then the slider applies).
- Distances from an NPC's own meet section are left alone.

## Farewell, game hours, medic voice (1.4.0 / 1.4.1, Expand 2026-12-22)

- **MCM** `farewell` (on): an NPC whose own meet section sets `close_snd_bye` says it on dialog close; greeting chance;
  needs `enabled`. Generic stalkers have no goodbye recordings.
- **MCM** `regreet_hours` (0-24, default 6): above 0 replaces `cooldown`; saved in `m_data.dlg_greet`.
- **Fixed** (`SWAPPED` in `dlg_greet_mono.script`): `bar_dolg_medic` greets with `dolg_3` lines.
- R.U.D.E. (enabled in Expand's build): overlaps the talk stop by design (its poses play over ours); no problem seen
  in the automatic run.

## Open items
- 1.4.1 automatic run 2026-12-22: farewell, game hours (same session), stop distance PASS (`docs/history.md`).
  Medic voice not checked by ear.
- Possible bug: the game-hours greeting memory did not survive save + load (cause unknown). Expand: don't care.
  The readmes and MCM hint still say it is remembered: raise before a release.
- 1.1.0 (2026-12-14): Monolith merge released on Expand's request without an in-game test (static checks only).
- 1.0.0 released 2026-11-14 after Expand tested it in game (1.0.0 = version label only; 0.1.1: weapon warnings muted by default). Test list used: greeting on dialog open (normal stalker, Duty/Freedom base NPCs, a story NPC),
  subtitles, no greeting from traders/hostile/wounded/companions, cooldown after trade, chance 0, walking past is
  silent with mute on and vanilla with mute off, weapon warning muting, MCM live changes, debug lines in the log.
- 1.0.1 (2026-11-15): Zhorik confirmed silent in game; the catwalk guard still talked (different NPC, see 1.0.2).
- 1.0.2 (2026-11-15): catwalk zoneguard muted + debug logs nearby voice lines; needs an in-game check (catwalk guard
  and Garik silent with mute on, vanilla with mute off; debug lines appear).
- 1.0.3 + 1.0.4 (2026-11-17): Expand tested 1.0.4 in game ("works as far as I can tell"); released together as
  v1.0.4 (1.0.1-1.0.3 never got their own tag/release; last release before was v1.0.0).
- 1.0.5 (2026-11-17): greeting provider API for Monolith Voice Greetings; Expand tested the build in game,
  released as v1.0.5 together with Monolith Voice Greetings v0.1.0.
- Possible: does the NPC's greeting overlap with the first line of a story dialog that plays its own voice?
- GitHub: `expand0501/dialog-greetings` (public). Discord descriptions: `docs/discord_en.md`, `docs/discord_ru.md`.
- Automatic test suite 2026-11-26 (`run.ps1 -Suite dg`, plan `tests.md`; profile `Claude Test`, save `claude_test`,
  installed zip 1.0.5; runs `20261126-151342`, `-151509`, `-152147`): all 18 scenarios run, 17 PASS, 1 FAIL, 0 Lua errors
  from the mod in normal play. Run automatically, not tested by Expand.
  - **Bug, verified** (traceback): `play_once` (dlg_greet.script:277) compares `st[npc_id] == themes[sound]`; luabind
    `npc_sound` objects have no `==` operator, so when the NPC is already saying another line (sound_table holds another
    theme) a ONCE_THEMES line throws `No such operator [__eq] defined in class [npc_sound]` up through
    `xr_sound.set_sound_play` into the caller (xr_meet). Only with mute_hello on and only for the Rostok informant's line.
    What the engine does with that error in normal play (log only or crash) = unknown. Fix: `rawequal(st[npc_id], themes[sound])`.
  - Runner findings (not mod bugs): Expand's own MCM has mute_hello/mute_warnings off, companions on, cooldown 10;
    the suite now sets every option to its default in memory.
  - Not automated: how the greeting sounds / subtitles, story NPCs at their place, traders without voices.
- 1.0.6 (2026-11-26): `play_once` uses `rawequal` (the bug above). Built `dist\current\Dialog_Greetings_by_Expand_1.0.6.zip`,
  not released. Rerun `20261126-153559` (files copied into the `Claude Autotest` MO2 mod, which wins over the installed 1.0.5
  in `Claude Test`): basics, walk_mute, walk_vanilla PASS; `once_other_line` passes in the same state that failed before
  (sound_table held `dlg_greet_hello`).
  Full regression 2026-11-26 on 1.0.6 (profile `Claude Test`, save `claude_test`, runs `20261126-223601` + `-224013`, version
  checks read 1.0.6 from script and both text files): 18 of 18 PASS, 0 FAIL, 0 UNCLEAR, 0 Lua errors, 0 FATAL; `axr_options.ltx`
  md5 unchanged. Run automatically; Expand asked for this run instead of a manual check, then released v1.0.6.

## More detail (read only the section the task needs)
- `docs/notes.md` (design details, technical findings): "How it works (keep)"
