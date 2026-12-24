# Review: Dialog Greetings 1.4.3 (full, second pass)

Uncommitted working copy on top of a5dbdf8 (1.4.2), 2026-12-24. MO2 profile: `Claude Test` (active). Source and log
review, no game run. `mod-check`: 0 errors, 0 warnings. Offline test `guard_option_test.lua`: 5 of 5 pass.

Result: no crash, save-corruption or stuck-NPC defect found. Two small bugs, neither affects default settings.

## Findings

### 1. Low, fixed in 1.4.3 (offline test): with Stealth Overhaul Reworked, guards still follow the generic weapon option
- Where: `dlg_greet.script:481`. The wrapper around Stealth Overhaul's three weapon conditions looks only at
  `NO_WEAPON_REACTION`. 1.4.3 separated guards from the generic option in `apply_meet` (line 325), but not here.
  Inherited, same kind of fault as finding 1 of the previous 1.4.3 review.
- **Verified by reading** (`stealth_meet.script` of Stealth_Overhaul_Reworked_v5.43 converts every NPC's meet lists,
  the guards' own `close_snd_hello` too):
  - Generic option on, guard option off: the conditions return false for guards. Squad members no longer join the
    weapon warning, and the "one voice per camp" rule is off, so several guard leaders can warn at once.
  - Guard option on, generic option off: our filter removed the weapon entry, but a guard squad member with you
    in range still passes Stealth Overhaul's member gate and picks `meet_hello`, a greeting instead of silence.
- Audible only with "mute weapon warnings" (first case) or "mute greetings" (second case) switched off; both are on by default.
- Fix: in the wrapper, find the NPC's meet record and use `NO_GUARD_WEAPON_REACTION` when `rec.guard` is set.
- Check: extend the offline test with a stub condition and the four option combinations. The `guard_option` scenario
  in game tests the leader's lists only, so its PASS says nothing about this.

### 2. Low, fixed in 1.4.3 (offline test): the debug log is flooded and names lines that never started
- Where: `dlg_greet.script:598` (`log_played` runs before `set_sound_play`, whatever it answers) and `:579`.
- **Verified:** `xr_meet` asks for `far_snd` on every update of its action. In `reports/autotest-20261222-120321.xray.log`,
  619 of our 650 lines are `meet_wait` or weapon-warning requests, two stalkers alternating line after line. With
  "mute wait prompts" on, the `muted ...` line repeats the same way.
- The MCM hint promises the name of every line a stalker "starts". The extra lines bury the useful ones in a bug report.
- Only with the debug option on (off by default).
- Fix: log after the call and only when a line started; log a muted line once per NPC and theme until it changes.

## Checked and found sound
- Previous 1.4.3 review: finding 1 is fixed in the code (line 325) and covered by the offline test. Its findings 1
  to 4 are still marked "open" in that file.
- Muting cannot stall a scripted scene in vanilla Anomaly: no vanilla logic plays the muted themes as a line it waits
  for. The one-time Zaton B7 rescue lines have no sound theme in Anomaly, so nothing is lost there.
- Wrappers: installed once, all arguments and results passed on; D.O.G.M.A (`set_sound_play`) and Stealth Overhaul
  (`init_meet`) sit on top and call through.
- Shared condlists are copied, never changed. The early return of `init_meet` matches the winning `xr_meet.script`.
- Save data: plain numbers with a version field, old entries dropped, saves without the data accepted.
- Goodbye: only for a living, non-hostile, unwounded partner; walking off does not repeat it.
- Monolith themes: sound prefix restored when files are missing, entries dropped when the NPC goes offline.
- Talk stop: does not run in combat or danger, releases the NPC when the dialog ends.
- 54 string ids in both languages.

## Order of work
1. Finding 1, before 1.4.3 is built (one function plus an offline test).
2. Finding 2, in the same version.

## Coverage gaps
- No game run. Skadovsk guards and the Zaton B5 commander never checked in play.
- Not judged: how lines sound, the medic's voice, Russian wording, sound file presence.
- Not checked: base GAMMA profile `G.A.M.M.A` (Stealth Overhaul finding concerns `Claude Test`), dialogs that mods add.
