# Review: Dialog Greetings 1.4.3 (full, follow-up to the 1.4.2 review)

Uncommitted working copy on top of a5dbdf8 (1.4.2), 2026-12-24. MO2 profiles: `Claude Test` (active) and `G.A.M.M.A`,
the latter only for the winner of `xr_meet.script`. Source and log review, no game run. `mod-check`: 0 errors, 0 warnings.

Result: no crash, save-corruption or stuck-NPC defect found. The six findings of the 1.4.2 review are addressed in
the files. One small option bug remains (inherited from 1.2.2), plus outdated texts and one wrong test check.

## Findings

### 1. Low, open: "No reaction to a raised weapon" also changes the checkpoint guards
- Where: `dlg_greet.script:323`, `rec.guard and NO_GUARD_WEAPON_REACTION or NO_WEAPON_REACTION`. For a guard with the
  guard option off, the expression falls through to the generic option.
- Trigger: `no_weapon_reaction` on, `no_guard_weapon_reaction` off, a guard with a meet section from
  `GUARD_MEET_SECTIONS` (Rostok).
- Consequence (**verified by reading**): his own `close_snd_hello` loses its weapon entry, so he picks `meet_hello`
  instead of `meet_hide_weapon`. `README.md` says guards keep their rules. With the default mutes neither line is
  heard; it shows when `mute_warnings` or `mute_hello` is off. Aiming and warnings from the guards' logic sections
  are not affected.
- Fix: choose the option with `if rec.guard then ... else ... end`.
- Settling check: options as above, `mute_warnings` off, walk up to a neutral checkpoint guard with a weapon drawn: he
  must say the hide-weapon line. A guard who is hostile or not the squad commander says nothing: inconclusive.

### 2. Low, open: two readmes are outdated
**Verified.**
- `README.md` (GitHub): "voiceless characters (traders) stay silent" (traders with their own greeting speak since
  1.0.9); "no per-frame work" (the talk stop checks each stalker on planner updates; the shipped readme was corrected
  in 1.2.1); the stop distance and the guard option are missing.
- `src/README_EN.txt:79`: weapon warnings are muted "wherever they are played". Since 1.4.3 not on the use key.
  `README_RU.txt` was not compared.

### 3. Low, open: the `talkstop` test fails a stalker who does stand still
- **Verified:** run `20261222-203541` failed `stands` with 0.00 m moved, because `movement_type()` read 0 (walk).
- **Verified by reading:** the engine refreshes that value only while movement is enabled
  (`stalker_movement_manager_base::update`), and R.U.D.E. calls `movement_enabled(false)` for its pose.
- **Inference:** the value was left over from the walk; the mod worked.
- Fix: judge `stands` by the distance alone (`tools/autotest`, `zzz_claude_autotest_dg.script:1401`).

### 4. Low, open: outdated note
`docs/parts/npc-talk-stop/overview.md` still says "0.1.0 untested in game"; `CLAUDE.md` records that Expand ran it.

## Open question
**Unknown:** can the talk stop make a sitting stalker stand up? It takes over anyone whose `movement_type()` is not
"stand", and that value also freezes while an animation controls the NPC (`CustomMonster.cpp:1410`). It would need an NPC
who sat down with "walk" still stored and whose meet scheme is not handling him. Check: log `movement_type()` for
campfire and animpoint NPCs. All 2 (stand) = no problem on that save.

## Checked and found sound
- Use-key exception: `used_id` is set only during `xr_meet.notify_on_use`, arguments and results pass through, and
  `xr_motivator` calls it through the module table. Run `20261224-031952` heard the line on use and not walking past.
- Greeting times survive save + load (same run, save file confirmed written).
- MCM ids, ranges and defaults are unchanged from 1.4.2 and now read from `DEFAULTS`.
- The three Skadovsk logic sections exist in vanilla and in gamma-main's HUBs Tweaks, with the weapon check we cover.
- Stealth Overhaul Reworked 5.43 converts the meet lists after us; its member conditions stay consistent with ours.
- English and Russian string ids match (54 each). Game files have CRLF line ends.

## Order of work
1. Finding 1, before 1.4.3 is built.
2. Findings 2 to 4 (texts and test code).

## Coverage gaps
- No game run in this review. The Skadovsk guards and the Zaton B5 commander were never checked in play.
- Not judged: how lines sound, the medic's voice, Russian wording, sound file presence.
