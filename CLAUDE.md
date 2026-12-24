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
- `src/gamedata/scripts/dlg_greet_mcm.script`: MCM menu (id `dlg_greet`, single page). Its `def` values are read
  from `dlg_greet.DEFAULTS`, the only defaults table.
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

## Zhorik on the bar stairs (1.4.4, Expand 2026-12-24)

- `mute_hello` on: "Come in! Don't stand there" once, if the player is still within 5 m and in his sight after 6 s
  (**fixed**, `LINGER_THEMES`); again only after 30 m away. Off: vanilla.

## Open items
- 1.4.4 released 2026-12-24 (GitHub), not tested in game (`tests.md`, "Not automated"): are 6 s right for walking down the stairs?
- 1.4.3 released 2026-12-24 (GitHub). Not tested in game: Skadovsk guards, Zaton B5 commander, the Stealth Overhaul
  guard fix, debug log. Runs `20261224-061806` + `-062405` (before those last fixes) PASS (`docs/history.md`).
- Low, open (third review, Expand decides; recommended to leave): a story NPC can skip his line when a dialog is
  reopened within the theme's pause (`docs/reviews/2026-12-24-full-review-1.4.3-third.md`).
- The game-hours greeting **is** remembered after save + load (run `20261224-031952`).
- 1.4.1 automatic run 2026-12-22: farewell, game hours (same session), stop distance PASS (`docs/history.md`).
  Medic voice not checked by ear.
- Talk stop has no MCM switch (open since the 1.2.0 review). The goodbye has no cooldown (by design so far).
- Possible: does the NPC's greeting overlap with the first line of a story dialog that plays its own voice?
- GitHub: `expand0501/dialog-greetings` (public). Discord descriptions: `docs/discord_en.md`, `docs/discord_ru.md`.

## More detail (read only the section the task needs)
- `docs/notes.md` (design details, technical findings): "How it works (keep)"
