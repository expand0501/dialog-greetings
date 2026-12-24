Dialog Greetings 1.4.4 by Expand
Stalkers greet you when you start talking to them - not every time you walk past.
For S.T.A.L.K.E.R. Anomaly / G.A.M.M.A.

WHAT IT DOES
- Walking stalkers (squads, patrols) stop and face you while you talk to them, then go back to their
  business (always on, from the former mod NPC Talk Stop: remove it if you have it). Standing, sitting and
  sleeping stalkers are left as they are.
- When you open a dialog with a stalker, he says one of his own greeting lines
  ("Hello", "Hi there"...), in his own voice and with subtitles, like the vanilla greeting.
  Story characters with their own greeting (Sakharov, traders, technicians, barmen) say
  that one.
- Optional (on by default): stalkers no longer say hello every time you come within
  3 m of them while you just walk past.
- Optional (on by default): stalkers also skip the "put your weapon away" / "stop"
  lines when you walk up to them with a weapon in your hands.
- Optional (on by default): stalkers stop and turn to look at you only within 1 m instead
  of 2-3 m (distance 0-5 m in MCM, 0 = never).
- Optional (off by default): stalkers don't react to your raised weapon at all - they
  don't aim at you or stop you, as if your weapon were lowered. Covers generic camp
  stalkers and Stealth Overhaul squad members.
- Optional (off by default): checkpoint and base guards (Rostok Zastava checkpoints,
  Yanov guards, Freedom base bodyguards, Skadovsk guards) don't react to a drawn weapon either.
- Optional (off by default): stalkers stop playing the repeated "what do you want? / wait"
  chatter when you stand within 5 m of them.

- Monolith (on by default): their own greeting files are silent, so Monolith stalkers greet
  you with the lines of other factions (Sin and Military by default, choose in MCM). Masked
  Monolith speak through their mask. This replaces the separate mod "Monolith Voice
  Greetings": disable it (while it is enabled, it keeps handling Monolith). Its MCM
  settings don't carry over.

- Optional (on by default): characters with their own goodbye line (many traders,
  technicians, barmen) say it when you close the dialog. Ordinary stalkers have no
  goodbye recordings and stay silent. Needs the dialog greeting to be on.
Hostile and wounded stalkers and hostages waiting for rescue stay silent. Characters
without greeting voice lines stay silent too. Companions don't greet by default (MCM).
The same stalker doesn't greet you again for 6 in-game hours (MCM, remembered in your
save). Set the hours to 0 to use a delay in seconds instead (default 60).

REQUIREMENTS
- Anomaly 1.5.2+ / G.A.M.M.A. No other mods needed.
- MCM (included in GAMMA) for the settings; without MCM the defaults below are used.

INSTALLATION (MO2)
1. Install this archive with MO2 ("Install a new mod from an archive") and enable it.
2. Restart the game. Safe to add or remove mid-playthrough.

MCM -> "Dialog Greetings" (all settings apply at once, no restart)
  When a dialog opens:
    Greet when a dialog opens                   - on
    Greeting chance (%)                         - 0..100, default 100
    Greet the same stalker again after (seconds) - 0..600, default 60 (0 = every time)
    Greet the same stalker again after (game hours) - 0..24, default 6
                                                  (above 0 replaces the seconds)
    Goodbye when the dialog closes              - on
    Companions greet too                        - off
  When you walk past:
    No greeting when walking past               - on
    No weapon warnings when walking past        - on
    No "what do you want?" chatter nearby       - off
    Change when stalkers stop to look at you    - on
    Stop and look distance (m)                  - 0..5, default 1 (0 = never)
    No reaction to a raised weapon              - off
    No guard reaction to a drawn weapon         - off
  Monolith greetings:
    Monolith stalkers greet too                 - on
    Lines of Sin, Military                      - on
    Lines of Loners, Clear Sky, Duty, Freedom,
      Bandits, Ecologists                       - off
  Other:
    Debug log                                   - off

COMPATIBILITY
- Doesn't replace any game script. Adds its own sound sections (dlg_greet_hello,
  dlg_greet_mono_*) that use the vanilla greeting voice files, so voice packs that replace
  those files are used too.
- Walking-past muting filters the vanilla greeting sound (meet_hello) and, if enabled, the
  weapon warnings (meet_hide_weapon, meet_stop) wherever they are played, except when a
  stalker answers the use key with one.
  It also mutes the walking-past lines of story characters with their own greeting
  (Sakharov, the Rostok Duty technician, Garik at the bar door...) and of the Duty
  guard on the Rostok hangar catwalk. The Rostok informant keeps his line, but says it only
  once per visit. Zhorik on the stairs to the bar says "Don't stand there" only if you
  really stand there: still within 5 m of him after about 6 seconds.

FOR MOD AUTHORS
- dlg_greet.add_greeting_provider(fn): fn(npc, npc_id) returns the name of a sound theme
  the stalker plays as his dialog greeting (or nil). Use play_always = true and
  register sounds for that stalker before returning an NPC sound theme.
- dlg_greet.walk_hello_muted(): true when walking-past greetings are muted.
- dlg_greet.no_weapon_reaction(): true when raised-weapon reactions for generic stalkers are off.

PERFORMANCE
One check when a dialog opens and one table lookup when a stalker starts a voice line. Stopping
walking stalkers adds one "is he talking?" check to each stalker's AI planner update.

VERSION HISTORY
1.4.4 - Zhorik on the stairs to the Rostok bar has his "Come in! Don't stand there" line back,
        but only if you stay near him for about 6 seconds. Walk past and he stays silent.
1.4.3 - "No guard reaction to a drawn weapon" also covers the Skadovsk guards. With weapon
        warnings muted, a stalker who refuses to talk still says why when you press use.
        Fixed: "No reaction to a raised weapon" no longer changes the guards' meet reaction.
        The hours between greetings are kept in your save (checked with a save and load).
        Fixed: with Stealth Overhaul Reworked, guards follow the guard weapon option.
1.4.2 - Text fix: the hours between greetings are no longer described as kept in your save.
1.4.1 - The Rostok Duty medic greets you in the other Duty voice, no longer in Petrenko's.
1.4.0 - Characters with their own goodbye line say it when you close the dialog. The same
        stalker greets you again after 6 in-game hours (MCM, 0 = the old seconds delay).
1.3.0 - New MCM option "Change when stalkers stop to look at you" (on by default) with a
        distance slider (default 1 m, 0 = never).
1.2.2 - Added MCM option "No 'what do you want?' chatter nearby" (off by default) to mute
        meet_wait lines within 5 m.
        Fixed "No reaction to a raised weapon": now also covers generic camp stalkers and
        Stealth Overhaul Reworked squad members.
        Added MCM option "No guard reaction to a drawn weapon" (off by default) for Rostok
        Zastava checkpoints, Yanov guards and Freedom base bodyguards.
1.2.1 - Readme: corrected the performance note.
1.2.0 - NPC Talk Stop is now part of this mod. Remove the separate mod.
1.1.0 - Monolith Voice Greetings is now part of this mod: Monolith stalkers greet you with
        other factions' lines. Disable the separate mod.
1.0.9 - Story characters (Sakharov, the Rostok Duty technician, traders, barmen...) greet
        with their own line and voice instead of a generic stalker voice.
        With "No greeting when walking past" on, they no longer greet you when you pass.
        Hostages waiting for rescue don't greet.
1.0.8 - The cooldown counts a greeting restart even if the PDA reset another NPC.
        The weapon-reaction option respects changes to an NPC's meet scheme.
        Ordinary conversation prompts stay audible with weapon warnings muted.
        If a provider lacks sounds for this NPC, other greetings stay available.
1.0.7 - The greeting cooldown starts only when a greeting plays.
1.0.6 - Fixed a script error when the Rostok informant's once-per-visit line was
        requested while he was saying another line.
1.0.5 - Other mods can now give a stalker a different dialog greeting line (used by
        Monolith Voice Greetings). Nothing changes without such a mod.
1.0.4 - New MCM option "No reaction to a raised weapon" (off by default): stalkers don't
        aim at you or stop you when your weapon is drawn. Applies at once to stalkers nearby.
1.0.3 - Fixed: opening a dialog sometimes played the greeting of another stalker nearby.
        The Rostok informant says his line only once per visit to Rostok (with "No greeting
        when walking past" on); it plays again after a level change or a save load.
1.0.2 - The Duty guard on the Rostok hangar catwalk no longer says "go your way, stalker"
        while you are near him (with "No greeting when walking past" on).
        Debug log also names every voice line of stalkers within 20 m.
1.0.1 - The Rostok guards Zhorik and Garik no longer repeat their line every time you pass
        them (with "No greeting when walking past" on).
1.0.0 - first public release (no code changes).
0.1.1 - "No weapon warnings when walking past" is now on by default.
0.1.0 - first version.

CREDITS
Author: Expand.
