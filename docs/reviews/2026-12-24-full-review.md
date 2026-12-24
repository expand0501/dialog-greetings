# Review: Dialog Greetings 1.4.2 (full)

Commit a5dbdf8, clean tree, 2026-12-24. MO2 profile checked: `Claude Test` (active). Source and log review, no game run.
`mod-check`: 0 errors, 0 warnings.

Result: no crash, save-corruption or stuck-NPC defect found. One small behaviour bug, one wrongly recorded bug,
and outdated texts.

Follow-up: `2026-12-24-full-review-1.4.3.md`.

## Findings

### 1. Medium, fixed (1.4.3, run 20261224-031952): the "greeting memory lost after save + load" bug is a test fault, not a mod fault
- **Verified:** in run `20261222-203541` the save was never written. `reports/autotest-20261222-203541.xray.log` has no
  "successfully saved" line at all, though the engine prints one for each save
  (`alife_storage_manager.cpp:111`; run `20261223-234004` has it for the same save name). The scenario then loaded an
  older `claude_autotest`, which could not hold the greeting.
- **Inference:** Hardcore Saves blocked it. It was loaded in that run and drops scripted `save` commands without a
  grant (`zz_hardcore_saves.script`, `on_console_command`, "blocked scripted save").
- **Verified by reading:** the engine calls `on_game_start` before `load_state`, `load_state` puts the table back, and
  `reset_state` leaves it alone (`dlg_greet.script:923-946`). Whether it works in game: **unknown**, never tested.
- Consequence: 1.4.2 removed a probably true statement from the readmes and the MCM hint.
- Fix: the `saveload` scenario must fail when the save file was not written, and run with Hardcore Saves off.
  Its `greets_hours_off` step also needs `cooldown` 0.
- Settling check: `greeted_at[id]` present after a load that follows a "successfully saved" line. Without that line the
  result is inconclusive.

### 2. Low, fixed (1.4.3, run 20261224-031952): "No weapon warnings when walking past" also mutes an answer to the use key
- Trigger: `mute_warnings` on (default), weapon in hands, press use on the Zaton B5 stalker commander.
- **Verified:** his `snd_on_use = {=actor_has_weapon} meet_hide_weapon` (`zat_b5_stalker_commander.ltx:457`) goes through
  `xr_meet.notify_on_use` to `xr_sound.set_sound_play`, where `dlg_greet.script:570` drops the theme by name. He
  refuses to talk (`use = {=actor_has_weapon} false`) and no longer says why. With 123- Modular Tweaks, talk is always
  enabled, so there only the line is lost.
- The only such line in the vanilla configs.
- Fix: let the two warning themes through while `xr_meet.notify_on_use` runs, or accept it and leave it.

### 3. Low, fixed (2026-12-24): the Discord descriptions are wrong since 1.0.9 / 1.4.0
`docs/discord_en.md` (`discord_ru.md` not compared line by line):
- "the mod saves nothing": it saves `m_data.dlg_greet` since 1.4.0. Removing the mod is still safe.
- "default 60 s": the default is 6 game hours; the seconds count only with hours at 0.
- "So do traders": traders with their own greeting speak since 1.0.9.
- Missing: talk stop, Monolith, stop distance, goodbye, guard option.

### 4. Low, fixed (2026-12-24): outdated notes
- `CLAUDE.md`, "Possible bug": see finding 1. Its "readmes and MCM hint still say it is remembered" is no longer true (1.4.2).
- `docs/notes.md:73` "The mod saves nothing".
- `tests.md:48` expects a greeting after the load; since 1.4.0 silence is expected.
- `CLAUDE.md` holds old test runs and release history that belong in `docs/history.md`.

### 5. Low, fixed (1.4.3, not checked in game): Skadovsk guards are not covered by the guard option
**Verified:** `logic@zat_a2_guarder_1..3` (`zat_a2_logic.ltx:10,38,53`) use the same weapon check as the covered Rostok and Yanov
guards, but are missing from `GUARD_LOGIC_SECTIONS` (`dlg_greet.script:188`). The MCM hint names only the covered places,
so this is a gap, not a false claim. Fix: three table entries plus the texts. Gameplay change, needs a decision.

### 6. Low, fixed (1.4.3): the defaults exist twice
`DEFAULTS` (`dlg_greet.script:55`) and every `def` in `dlg_greet_mcm.script`. They match today. The workspace rule asks for one
table that MCM reads.

## Design notes (no defect)
- The goodbye has no cooldown: a trader says it on every dialog close, while his greeting waits 6 game hours.
- Talk stop still has no MCM switch (open since the 1.2.0 review).

## Checked and found sound
- Patches of `set_sound_play`, `init_meet`, `actor_has_weapon`: originals kept, installed once, all arguments and results passed on.
  D.O.G.M.A wraps `set_sound_play` on top and calls through.
- The `init_meet` early return is mirrored exactly; shared condlists are copied, never changed. Stealth Overhaul
  Reworked converts after us, and live MCM changes repeat that conversion.
- Trade and upgrade open above the dialog in the engine, so they trigger no goodbye.
- Monolith themes: the sound prefix is restored when files are missing; themes are dropped when the NPC goes offline.
- Every section in `GUARD_LOGIC_SECTIONS` exists in the vanilla configs. English and Russian string ids match.
- No per-frame work apart from the approved talk-stop evaluator.

## Order of work
1. Finding 1: fix the scenario, rerun `saveload`, then correct the texts.
2. Findings 3 and 4 (text only).
3. Findings 2 and 5 after a decision; 6 with the next script change.

## Coverage gaps
- Not run in game. Not judged: how lines sound, subtitles, the medic's voice.
- Not checked: Russian wording, sound file presence, R.U.D.E. pose interplay, a load order without Stealth Overhaul.
- Base GAMMA profile `G.A.M.M.A` was not indexed again; `gamma-main` and `gamma-dev2` both ship only the Modular
  Tweaks `xr_meet.script` and no `xr_sound.script` or `sound_theme.script`.
