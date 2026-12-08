# Dialog Greetings by Expand

Goal: stalkers say their greeting line when the player opens a dialog with them, and (MCM, on by default) no longer
greet the player every time he walks past within 3 m. Standalone, no base GAMMA mod required, no replaced scripts.
Shipped readmes: `src/README_EN.txt`, `src/README_RU.txt` (cp1251).

## Files
- `src/gamedata/scripts/dlg_greet.script`: all logic (log tag `[DialogGreetings]`).
- `src/gamedata/scripts/dlg_greet_mcm.script`: MCM menu (id `dlg_greet`, single page). Defaults must match
  `DEFAULTS` in the main script.
- `src/gamedata/configs/misc/sound/script_sound_dlg_greet.ltx`: sound theme `[dlg_greet_hello]`, auto-included by
  vanilla `script_sound.ltx` (`#include "script_sound_*.ltx"`).
- `src/gamedata/configs/text/{eng,rus}/ui_st_dlg_greet_mcm.xml`: MCM strings (rus = Windows-1251).

## Version
In `mod.json`, both readme titles + history, script header, both MCM text files (comment line).

## How it works (keep)
- Dialog open hook: `pda.actor_menu_mode(10)` (vanilla `pda.script`; same code in the two enabled overrides
  "G.A.M.M.A. ZCP 1.4 Balanced Spawns" and "PDA REPLACER BTTR" (only in `v31.1 - radiation rework`)) loops
  `db.storage` for the talking NPC, `SetEvent("used_npc_id", id)`, calls `sound_theme:reset(id)` on his current
  sound, then `Register_UI("Dialog")` -> `GUI_on_show("Dialog")`. We read `GetEvent("used_npc_id")` there. Works for
  NPCs without use_callback (traders) too, which is why this hook and not `npc_on_use`; also `npc_on_use` fires
  before the reset, which would cut our line.
- Why our own theme instead of `meet_hello`: `npc_sound` keeps `played_time` / `idle_time` per THEME, not per NPC, so
  vanilla `meet_hello` (idle 7-10 s) has one cooldown shared by all stalkers. `xr_sound.set_sound_play` also refuses
  while `sound_table[id]` is set (pda's reset does not clear it). `[dlg_greet_hello]` = same path/communities,
  `idle = 0,0,100`, `play_always = true` (set_sound_play resets the current sound and plays).
  Inheriting `[dlg_greet_hello]:meet_hello` is NOT possible: script_sound.ltx includes `script_sound_*.ltx` at the
  top, before `[meet_hello]` is defined (parent must exist first).
- NPCs whose voice set has no meet_hello files (or community not listed) never get `theme.npc[id]`; we skip them
  (read-only look at `sound_theme.theme[THEME].npc`, vanilla script, not one of Quark's).
- Walking past: xr_meet (winner: "123- Modular Tweaks - Vintar0", both profiles) plays `close_snd_hello`
  (`meet_hello`, or `meet_stop` when the actor has a weapon on first meet) and `far_snd` (`meet_wait` /
  `meet_hide_weapon`) via `xr_sound.set_sound_play(id, snd)`. We wrap `xr_sound.set_sound_play` once in
  `on_game_start` (guard: `orig_set_sound_play`) and return nil for muted themes. Callers ignore the return value
  (and vanilla npc_sound has no `snd_obj`, so it is nil anyway). Our own theme name is never muted.
- Own greetings (1.0.9, Expand's yes 2026-12-08; replaces the 1.0.1 per-name list for meet lines): about 35
  story NPCs set `close_snd_hello` in their own meet section (Sakharov `yan_stalker_sakharov_greeting`, Rostok
  Duty tech `bar_mech_meet`, traders, techs, barmen; Zhorik `bar_guard_prohodi`, Garik `bar_guard_stop`). xr_meet
  plays it within `close_snd_distance` (default 3 m even when the section sets `close_distance = 0`), and our
  generic theme used the profile's `snd_config` (Sakharov `stalker_1`; tech, Petrenko and Voronin all `dolg_1`),
  so story NPCs greeted in the wrong voice and greeted when walked past.
  `record_meet` stores `hello_of[st]` (theme set of the own condlist, without meet_hello and weapon warnings,
  cached per memoized condlist) when `ini:line_exist(section, "close_snd_hello")`.
  - Dialog open: provider first, then `own_greeting` picks the condlist with `xr_logic.pick_section_from_condlist`
    (its effects run, as in xr_meet; `zat_b7` victims' `+zat_b7_sound_play` makes the second pick meet_hello).
    Own theme with sounds for the NPC -> played; `nil` + story id -> silent; `nil` without story id (companions'
    `beh_companion.ltx` meet) or meet_hello / warning / no sounds -> `dlg_greet_hello`. Only when
    `st.meet.close_snd_hello` is still the recorded list (Homestead-style writers fall back to generic).
  - Story themes lack `play_always`: `start_greeting` resets and clears `xr_sound.sound_table[id]` first (what
    set_sound_play does for play_always themes). Our call skips our filter via `unfiltered_id` (`play_unfiltered`,
    still through the whole wrapper chain).
  - Walking past (mute_hello on): `is_own_hello` mutes those themes for that NPC; ONCE_THEMES checked first. Any
    other path playing the same theme for that NPC is muted too (inference: none seen).
  Expand's 2026-11-15 objections to an init_meet hook, now resolved: dependency accepted in 1.0.4; live toggle works
  (checked at play time); story-state lines play on dialog open instead of being lost.
  Vanilla Anomaly configs (unpacked): `reference\anomaly-1.5.3\configs`.
  1.0.9: Expand confirmed it in game on 2026-12-08 ("everything works"); published as stable v1.0.9.
  Zhorik stands on the stairs to the bar (not the hangar catwalk). 1.0.2: the hangar catwalk guard is the Duty
  zoneguard (`bar_dolg_general_zoneguard_stalker`, name `GENERATE_NAME_senior_sergeant`, e.g. "Старшина Колмаков",
  has a dialog): `on_actor_in_zone = bar_angar_warn_zone | %=play_sound(bar_dolg_hangar_bridge_hello)%`, and
  `xr_effects.play_sound` also ends in `xr_sound.set_sound_play`, so logic-effect lines are muted the same way.
- Dialog partner (1.0.3): `actor:get_talking_npc()` (modded exes; in 0.9.5 and dev2 `lua_help_ex`) first, checked
  once with pcall; `used_npc_id` only as fallback, because pda's loop takes the first `is_talking()` NPC, which
  played other stalkers' greetings (Expand's report 2026-11-17; root cause = inference, confirm with debug line
  `used_npc_id X is not the dialog partner Y`).
- `ONCE_THEMES` (1.0.3): walking-past lines Expand wants kept but said once per level visit (Rostok informant
  `bar_informer_1_mlr`). Counted only when `xr_sound.sound_table[id]` is that theme after the call; `once_played`
  resets in `reset_state` (first update / net destroy), so a save load in the same level plays it again.
- Not touched (verified 2026-11-17): campfire stories/jokes/guitar, combat lines and zombied stalkers use other
  themes; mutant (zombie monster) sounds don't go through `xr_sound.set_sound_play`.
- Raised-weapon option (1.0.4, `no_weapon_reaction`, off by default; Expand asked for live apply 2026-11-17):
  wraps `xr_meet.init_meet` (guard `orig_init_meet`; same signature in vanilla, Modular Tweaks (winner, both
  profiles) and Great_Day's "108- Remove dropping weapons from damage"). After the original runs, for each of
  close/far distance, anim, close_snd_hello, far_snd that the NPC's meet section does NOT set (`ini:line_exist`)
  and that contains `actor_has_weapon`, we store the original condlist in `meet_records[st]` (weak keys, st =
  `db.storage[id].meet`) and put a filtered copy in st (entries with `=actor_has_weapon` dropped, `!` checks
  removed). Parsed condlists are memoized/shared by xr_logic, so never mutate them. init_meet returns early when the
  section is unchanged: `original_of` maps our copy back. Modular Tweaks' squad "commander_threat" follows,
  because the commander never enters `threat_na`. Expand accepted the dependency on xr_meet internals here (unlike
  the walking-past hello list); `section == "no_meet"` is skipped.
- Finding an unknown line: with MCM Debug log on, every `set_sound_play` call for a stalker within 20 m is logged
  as `[DialogGreetings] npc <id> (<name>) plays sound <theme>` (debug only; muted ones as `muted walking-past`).
- Save safety: Anomaly saves through marshal (`USE_MARSHAL`), `xr_sound.actor_save_state` stores theme state by
  section name, so adding/removing a theme is safe. The mod saves nothing; `last_greet` (per-NPC cooldown) lives
  for the session and is cleared on first update / net destroy.
- Public API (1.0.5, for Monolith Voice Greetings): `add_greeting_provider(fn)`; in `greet()`, after all checks,
  providers are asked (pcall, a broken one logs once per call) for a loaded theme name; that theme replaces
  `dlg_greet_hello` and skips our own `theme.npc` check. `walk_hello_muted()` returns `MUTE_HELLO`. Keep both
  stable: other mods call them.
- Checks before greeting: actor alive, NPC stalker and alive, not hostile (`npc:relation(actor)`), not a rescue-task
  hostage (`axr_task_manager.hostages_by_id[id]`, 1.0.9: hostage squads are companion squads, so the companion
  check missed them with companions allowed), not companion
  (`npcx_is_companion`, MCM), not wounded (`xr_wounded.is_wounded`), cooldown, chance.

- Greeting cooldown (1.0.7): set only when the requested theme enters `xr_sound.sound_table`, or when
  replaying a theme already in the slot flips `sound_theme.can_play_sound[id]` to false. PDA resets the flag
  when opening the dialog. Failed chance rolls and unconfirmed playback remain eligible on the next open.
  LuaJIT 2.0 fixtures: chance retry, refused playback retry, same-theme replay, provider playback all pass.
  Published as stable v1.0.7 at Expand's request. In-game verification is pending.

- 1.0.8 clears stale weapon-reaction records on `no_meet` and applies live changes only to the recorded
  section. It preserves `meet_wait` conversation prompts and skips provider NPC themes with no sounds for the
  partner. In the ambiguous same-theme replay case, it observes the Lua sound method's return during dispatch
  and restores the method immediately afterward. In-memory LuaJIT regression fixtures and mod-check passed.
  Expand confirmed the build in game on 2026-12-06. Published as stable v1.0.8 with the verified ZIP.
  The updated automated suite remains pending.

## Profiles
- `v31.1 - radiation rework` and `G.A.M.M.A`: no conflicting mods found (no enabled mod overrides `xr_sound.script`,
  `sound_theme.script` or `[meet_hello]`). GAMMA `dev2` (2026-11-14): same, Anti-Lag doesn't touch these scripts.
- Voiced Actor mods (actor voice) don't hook the dialog opening.

## Open items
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
