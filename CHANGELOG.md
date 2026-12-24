# Changelog - Dialog Greetings by Expand

- 1.4.4: Zhorik (stairs to the Rostok bar, `bar_guard_prohodi`) says his "Come in! Don't stand there" line again, but
  with `mute_hello` on only if you are still within 5 m and in his sight 6 s after he noticed you (fixed values,
  `LINGER_THEMES`); once per approach, again after you were 30 m away. With `mute_hello` off: vanilla, unchanged.

- 1.4.3: `no_guard_weapon_reaction` also covers the three Skadovsk guards (`logic@zat_a2_guarder_1..3`).
  With `mute_warnings` on, a weapon warning answering the use key is no longer muted (Zaton B5 stalker
  commander). Fixed: with Stealth Overhaul Reworked, its squad weapon conditions follow the guard
  option for guards, not the generic one. Guards known by their logic section (Skadovsk) follow
  the guard option in the meet scheme too. Fixed: the debug log names only lines that started and writes a muted
  line once per stalker until the theme changes. Fixed: with `no_weapon_reaction` on and `no_guard_weapon_reaction` off, checkpoint guards lost
  their weapon reaction in the meet scheme (since 1.2.2). MCM defaults now come from the one `DEFAULTS` table. The readmes and the hint say again that the
  delay is remembered in the save. Automatic run `20261224-031952`: 4 of 4 scenarios PASS.

- 1.4.2: text only: the readmes and the `regreet_hours` hint no longer say the delay is remembered in the save (not
  confirmed after save + load).

- 1.4.1: the Rostok Duty medic (`bar_dolg_medic`) greets with the `dolg_3` lines (fixed): his `dolg_1` voice is
  also Petrenko's. Dialog and walking past; his other lines are unchanged.

- 1.4.0: NPCs with their own goodbye line (`close_snd_bye`) say it when the dialog closes (MCM `farewell`, on).
  New MCM `regreet_hours` (0-24, default 6): the same stalker greets again after that many game hours; above 0 it replaces `cooldown`.

- 1.3.0: Added MCM option "Change when stalkers stop to look at you" (`stare`, on by default) with a distance slider
  (`stare_dist`, 0-5 m, default 1 m, 0 = never): stalkers walking or standing around no longer stop and turn to you
  from 2-3 m away. Includes camp stalkers. Scripted NPCs' own distances and the weapon warning are unchanged.

- 1.2.2: Added MCM option "No 'what do you want?' chatter nearby" (`mute_wait`, off by default) to mute `meet_wait`
  lines within 5 m. Fixed "No reaction to a raised weapon" (`no_weapon_reaction`): it now also covers generic
  smart-terrain camp stalkers (`[meet@generic_lager]`) and Stealth Overhaul Reworked squad members (handled live in
  `dlg_greet.script` without modifying Stealth Overhaul). Added MCM option "No guard reaction to a drawn weapon"
  (`no_guard_weapon_reaction`, off by default) for Rostok Zastava checkpoints, Yanov guards, and Freedom base
  bodyguards. Added public helper `dlg_greet.no_weapon_reaction()`.

- 1.2.1: Readme performance note corrected (talk stop checks each stalker on planner updates). No code change.

- 1.2.0: NPC Talk Stop 0.1.0 merged in (`nts_talk_stop.script`): walking stalkers stop and face you during a dialogue. Remove the separate mod.

- 1.1.0: Monolith Voice Greetings merged in (new `dlg_greet_mono.script`, themes `dlg_greet_mono_*`, MCM section
  "Monolith greetings", defaults as before: Sin and Military). Walking past follows "No greeting when walking past";
  in the dialog an NPC's own meet greeting comes first, then the borrowed line. With the standalone mod still
  enabled, the built-in part stays off. Its MCM values are not read.
- 1.0.9: story NPCs greet in their own voice. When the NPC's own meet section sets `close_snd_hello`
  (Sakharov `yan_stalker_sakharov_greeting`, Rostok Duty technician `bar_mech_meet`, traders, techs, barmen),
  the dialog greeting is the line that condlist picks instead of `dlg_greet_hello`, whose voice set comes from the
  profile's `snd_config` (Sakharov `stalker_1`, the technician `dolg_1` = Petrenko's voice). A story NPC (story id)
  whose section picks `nil` stays silent. With "No greeting when walking past" on, these own lines are muted for
  that NPC when you pass (learned in the `xr_meet.init_meet` wrapper), so the per-name entries for Zhorik and Garik
  are gone. Hostages of rescue tasks (`axr_task_manager.hostages_by_id`) never greet, also with companions allowed.
- 1.0.8: count successful same-theme greeting restarts when the PDA resets another NPC. Clear obsolete
  weapon-reaction overrides on entering `no_meet`. Keep ordinary `meet_wait` prompts audible with weapon
  warnings muted. Skip provider themes that have no sounds for the current NPC.
- 1.0.7: failed chance rolls and refused sound requests no longer start the dialog greeting cooldown.
- 1.0.6: fixed a Lua error in the once-per-visit check (`play_once`): it compared `xr_sound.sound_table[id]` with the
  theme by `==`, and luabind `npc_sound` objects have no `==` operator, so asking for a `ONCE_THEMES` line while the NPC
  was saying another line threw `No such operator [__eq] defined in class [npc_sound]` into the caller (xr_meet). Now
  `rawequal`. Found by the automatic test suite (`run.ps1 -Suite dg`, 2026-11-26); full suite on 1.0.6: 18 of 18
  scenarios PASS, no Lua errors.
- 1.0.5: public API for other mods: `dlg_greet.add_greeting_provider(fn)` (fn(npc, npc_id) returns a sound theme
  the NPC plays as his dialog greeting instead of `dlg_greet_hello`; all our checks run first) and
  `dlg_greet.walk_hello_muted()`. Used by Monolith Voice Greetings, so Monolith stalkers (silent greeting files)
  greet with other factions' lines. No change for players without such a mod.
- 1.0.4: new MCM option "No reaction to a raised weapon" (`no_weapon_reaction`, off by default). Wraps
  `xr_meet.init_meet` once; for meet fields the NPC's own meet section doesn't set (the default meet of generic
  stalkers), the parsed condlists get a copy with `=actor_has_weapon` treated as false: no `threat_na` aiming, no
  bigger stop distance, talk animation kept, `meet_stop` / `meet_hide_weapon` replaced by the normal lines. Story
  NPCs with their own meet fields keep their weapon logic. The originals are kept per NPC, so changing the option
  re-applies it to every online NPC at once (one loop over `db.storage` on Apply only).
- 1.0.3: fixed the greeting sometimes coming from another stalker nearby. Vanilla `pda.actor_menu_mode(10)` stores
  the first NPC in `db.storage` whose `is_talking()` is true as `used_npc_id`, not always the dialog partner; the
  greeting now goes to the engine's talk partner (`actor:get_talking_npc()`, modded exes), `used_npc_id` only as a
  fallback. The Rostok informant (`bar_informator_mlr`, line `bar_informer_1_mlr`, 3 m, every 100 s) says his line
  only once per level visit with "No greeting when walking past" on (new list `ONCE_THEMES`; reset on level change
  and save load).
- 1.0.2: the Duty zoneguard on the Rostok hangar catwalk ("Иди своей дорогой, сталкер", random name such as
  "Старшина Колмаков") is muted with "No greeting when walking past". His line is not a meet sound: his logic
  plays `%=play_sound(bar_dolg_hangar_bridge_hello)%` every 16-25 s while you stand in `bar_angar_warn_zone`.
  Debug log now also names the sound theme of every voice line a stalker within 20 m starts. Fixed Zhorik's
  location in the 1.0.1 texts (stairs to the bar, not the hangar catwalk).
- 1.0.1: the Rostok guards Zhorik (stairs to the bar, `bar_guard_prohodi`, 5 m) and Garik (bar door, `bar_guard_stop`,
  2 m) no longer repeat their line every time you pass them. Their vanilla meet scheme plays its own story theme
  instead of `meet_hello`, so the walking-past filter missed it; both themes are now muted with "No greeting when
  walking past".
- 1.0.0: first public release. Version label only, no code changes.
- 0.1.1: MCM "No weapon warnings when walking past" is now on by default (stalkers no longer tell you to put your
  weapon away or to stop when you walk up to them). A value already saved in MCM stays as it is.
- 0.1.0: first version. When you open a dialog with a stalker he says one of his greeting lines (own sound section
  `dlg_greet_hello`: vanilla `meet_hello` voice files, no shared cooldown). Hostile, wounded and voiceless NPCs
  stay silent; companions only with the MCM option. Per-stalker cooldown (default 60 s) and chance. Optional
  muting of the walking-past greeting (on by default) and of the walking-past weapon warnings (off by default).
  No per-frame work, no replaced game scripts.
