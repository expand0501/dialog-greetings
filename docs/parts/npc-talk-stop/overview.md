# NPC Talk Stop

Goal: an NPC who is walking when a dialogue with the player starts (or starts walking during it) stands still and
faces the player until the dialogue ends, then resumes his job. Fixes NPCs whose logic has meet off (squads on
`reach_task`, walkers/patrols with `meet = no_meet`), which vanilla lets walk through the dialogue.

## Decisions

- One generic stalker scheme, `gamedata\scripts\nts_talk_stop.script` (`LoadScheme` at file scope, like xAGNA's PDA
  scheme). Log tag `[NTS]`; only error-path lines, no debug log.
- Planner pattern copied from vanilla `xr_meet`: evaluator/action id **199401** (fixed; free in the installed build
  on 2026-12-09, xAGNA uses 188501). Blocks `xr_actions_id.alife` and `state_mgr + 2` in `configure_actions`, and
  every logic scheme action through `npc_add_precondition` (called by `modules.add_common_precondition`).
- Evaluator: false when not talking; takes over only when the NPC moves (`movement_type() ~= move.stand`, not in
  smart cover), then latches until `is_talking()` is false. Sitting/standing NPCs stay with vanilla (fixed).
- Our action requires meet, `sidor_wounded` and `abuse` evaluators false (vanilla meet keeps priority) and no
  enemy/danger; combat and danger planners are not blocked, so no planner deadlock.
- Hold state `guard` with `look_object = actor`, set once in `initialize` (fixed), so RUDE's poses can still play.
- No MCM, no saved data (Expand agreed to the per-NPC evaluator cost, 2026-12-09: one `is_talking()` per planner
  update).
- No `configs\text` strings: the mod shows no text.
- Don't call `manager:action(id)` with an id that may be missing: the engine's `get_operator` uses `lower_bound`
  without an equality check and can return a different action.

## Dependencies and conflicts

- None required. Works with RUDE 1.2.3 (its own stop/pose code keeps running) and xAGNA 1.05.

## Related installed mods

- RUDE_-_Responsive_Unit_Dialogue_Engagement_v1.2.3: `npc_on_use` + `actor_on_update` stop/pose while talking.
- xAGNA_1.05: generic scheme `xagna_pda_idle` (188501), wraps `state_mgr.set_state` (approach poses).
- 123- Modular Tweaks - Vintar0: wins `xr_meet.script` (only micro-optimizations vs vanilla).

## Open items

- Stop behaviour run in game by Expand (told 2026-12-17).
- Squad leaders keep facing the player after the dialogue while within 2-3 m (vanilla meet `close_distance`); left
  as is unless Expand asks.
