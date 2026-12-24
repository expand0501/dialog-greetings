# Review: Dialog Greetings 1.4.3 (full, third pass)

Uncommitted working copy on top of a5dbdf8 (1.4.2), 2026-12-24, `dlg_greet.script` of 06:36. MO2 profile: `Claude Test`
(active). Source review, no game run. `mod-check`: 0 errors, 0 warnings. Offline tests: 10 of 10 pass.

Result: no crash, save-corruption or stuck-NPC defect found. The two fixes of the second pass are correct in the code.
One low finding, no fix needed before the build.

## Findings

### 1. Low, open (inherited): characters with their own line can stay silent when you reopen a dialog quickly
- Where: `dlg_greet.script:761`, `start_greeting`. It clears the line's pause only while the NPC's sound slot still holds
  a line. Once the line has ended, `xr_sound.update` empties the slot and the theme's own pause (`idle`) starts;
  `npc_sound:play` then refuses.
- **Verified by reading** (`sound_theme.script`, `xr_sound.script`, `script_sound*.ltx`): story greetings and goodbyes pause
  0-15 s, the Rostok informant (`bar_informer_1_mlr`) and the Skadovsk mechanic's `zat_b3_tech_drink_no_more` 100 s.
- Consequences:
  - Default settings: the informant says his line as you walk up; a dialog opened within 100 s of it has no greeting.
    He has just said the same line, so this is arguably better than repeating it.
  - Hours and seconds both 0: the MCM hint "0 = greets every time a dialog opens" is not true for these characters
    within the pause. A goodbye can be skipped the same way.
- Fix, only if wanted: clear the theme's `played_time` in `start_greeting` before playing. Recommendation: leave it.
- Settling check: debug log on, talk to the informant right after his line: "greeting playback not confirmed for
  bar_informer_1_mlr".

## Note (no defect known)
With Stealth Overhaul Reworked, an NPC whose own `close_snd_hello` has a weapon or squad-leader entry gets a converted
list, so `own_line` (`:803`) no longer recognises it and falls back to the generic greeting. In vanilla, `gamma-main` and
`gamma-dev2` that changes nothing audible: the Rostok guards use `meet_hello` anyway and Noah has no voice set. It would
matter only for a mod that mixes such an entry with a recorded line of its own.

## Checked and found sound
- Second-pass fix 1: the Stealth Overhaul wrapper uses the guard option for guards known by meet or logic section. The
  same rule as `record_meet`; the logic section is set before the meet scheme starts (`xr_logic.script:108`).
- Second-pass fix 2: a started line is logged only when the call started it, a muted one once until the theme changes.
- `init_meet` early return matches the winning `xr_meet.script` (123- Modular Tweaks); its fields, `bye_passed` and
  `set_start_distance` exist as used.
- Stealth Overhaul wraps `init_meet` after us and converts copies; live MCM changes repeat the conversion.
- No vanilla logic plays a story greeting theme outside the meet sections, so the per-NPC muting loses nothing else.
- Planner id 199401: no other hit in the index.
- English readme, MCM texts and defaults agree with the code; the first part of the Russian readme matches the English.

## Order of work
1. Build and test 1.4.3; the in-game check of the second-pass fixes is still missing.
2. Finding 1 only on Expand's decision.

## Coverage gaps
- No game run. Skadovsk guards, the Zaton B5 commander and the Stealth Overhaul guard fix were never checked in play.
- Not judged: how lines sound, sound file presence. The Russian readme's later part and MCM texts were not compared.
- Own greeting lists in installed mods outside base GAMMA were not searched. Profile `G.A.M.M.A` was not indexed.
