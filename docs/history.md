# Test history

## 2026-12-22, 1.4.1, automatic run 20261222-203541
Profile `Claude Test`, save `claude_test`, `Anomaly QUARK`, live link. Run automatically, not tested by Expand.
9 scenarios PASS (`greet`, `cooldown`, `regreet`, `farewell`, `farewell_named` = Cordon mechanic with
`esc_mech_meet_bye`, `stare`, `walk_vanilla`, `mcm_open`, `no_mcm`), 4 FAIL, 0 UNCLEAR. No Lua error from the mod
(the log's two are another mod's missing footstep sounds).
- `basics`, `walk_mute`: test bug, verified: the runner still expects the Zhorik / Garik names removed in 1.0.9 and
  knows no ranges for the new sliders.
- `saveload`: `greeted_at` empty after save + load, the stalker greeted again. Cause unknown; possible mod bug.
  Expand 2026-12-22: "Dont care", left as is. The `greets_hours_off` part is a test bug (60 s cooldown applied).
- `talkstop` (R.U.D.E. loaded): stalker stood (0 m), faced the actor, no state flicker, walked on afterwards.
  FAILs, inference: one spawn found no AI node, and the check requires movement type "stand" while it read walk.
