# Dialog Greetings: design details and technical notes

Moved from `CLAUDE.md` on 2026-12-08. Read only the section the task needs; the current state stays in `CLAUDE.md`.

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
  section name, so adding/removing a theme is safe. The mod saves only `m_data.dlg_greet` (game time of each NPC's
  last greeting, since 1.4.0), which is ignored without the mod; `last_greet` (seconds cooldown) lives for the session
  and is cleared on first update / net destroy.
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
