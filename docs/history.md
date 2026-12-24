# Test history

## 2026-12-24, 1.4.3, automatic run 20261224-062405
Same profile, save and engine. `talkstop` (R.U.D.E. loaded), `weapon_reaction`, `weapon_live` PASS with the fixed
runner: all six scenarios of the follow-up have now passed. One `loot-claimed-corpses` file changed during the run.

## 2026-12-24, 1.4.3, automatic run 20261224-061806
Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link. Run automatically, not tested by Expand.
`basics`, `guard_option`, `sitters` PASS; `talkstop`, `weapon_reaction`, `weapon_live` FAIL; no mod Lua error.
- `sitters`: 5 sitting stalkers online, none with a stored "walk"; the one talked to stayed seated, the talk stop
  did not take over. The case of a sitter with "walk" stored did not occur.
- `talkstop`: test bug (a filler NPC found no AI node, then the runner script errored). All its mod checks passed.
- `weapon_reaction`, `weapon_live`: test bug (compared the storage, which Stealth Overhaul converts; old log text).
- The three test bugs are fixed in the runner, not run again yet.
- `pda-expanded` files changed on disk during the run (launcher warning).

## 2026-12-24, 1.4.3, follow-up review fixes (no game run)
Offline `guard_option_test.lua`: 5 PASS; with the old expression 2 FAIL (guard filtered with his option off).
Added `dg` scenarios `guard_option`, `sitters`; test fixes: `talkstop` judges standing by distance,
`weapon_reaction` / `weapon_live` set `stare` off (verified by reading: its copies broke their comparison). Not run yet.

## 2026-12-24, 1.4.3, automatic run 20261224-031952
Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link. Run automatically, not tested by Expand.
4 PASS (`basics`, `walk_mute`, `use_warning`, `saveload`), 0 FAIL, 0 UNCLEAR; no error line naming the mod in the log.
- `saveload`: save written with Hardcore Saves off in memory; `greeted_at` kept after the load, the stalker stayed silent.
  This settles review finding 1: the 2026-12-22 failure was the test's (no save written then).
- `use_warning`: `meet_hide_weapon` heard on the use key, muted walking past.
- Not covered: the Skadovsk guards in play (only their section names), the Zaton B5 commander himself.
- Files of `npc-subtitles` changed on disk during the run (the launcher warned); all results passed.

## 2026-12-22, 1.4.1, automatic run 20261222-203541
Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link. Run automatically, not tested by Expand.
9 scenarios PASS (`greet`, `cooldown`, `regreet`, `farewell`, `farewell_named` = Cordon mechanic with
`esc_mech_meet_bye`, `stare`, `walk_vanilla`, `mcm_open`, `no_mcm`), 4 FAIL, 0 UNCLEAR. No Lua error from the mod
(the log's two are another mod's missing footstep sounds).
- `basics`, `walk_mute`: test bug, verified: the runner still expects the Zhorik / Garik names removed in 1.0.9 and
  knows no ranges for the new sliders.
- `saveload`: `greeted_at` empty after save + load, the stalker greeted again. Cause unknown; possible mod bug.
  Expand 2026-12-22: "Dont care", left as is. The `greets_hours_off` part is a test bug (60 s cooldown applied).
- `talkstop` (R.U.D.E. loaded): stalker stood (0 m), faced the actor, no state flicker, walked on afterwards.
  FAILs, inference: one spawn found no AI node, and the check requires movement type "stand" while it read walk.

## Releases and test runs up to 1.0.7 (moved from CLAUDE.md 2026-12-24)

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
