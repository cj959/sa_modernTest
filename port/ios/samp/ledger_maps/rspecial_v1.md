# MAP: RSPECIAL_V1 (COPY + PORT-ONLY), remote special actions

sa_modernTest ede89b8f, libsamp ba17472. Status: awaiting test.

| libsamp line | port (SampRemoteSpecial unless noted) | status |
|---|---|---|
| 20670 `slot->special_action = sync->special_action;` | samp_net_ios.cpp g_rpSpecial | ADAPTED |
| 20699 `(void)remote_player_compat_apply_special_action_state(slot);` | per-frame call, not per packet | DIFFERENT |
| 18450 `if (action == previous) {` | same test | SAME by reading |
| 18455 `(void)gta_script_command_compat(0x0729u, "ii", (int)slot->gta_id, 0);` | phone Stop | ADAPTED |
| 18459 `remote_player_compat_clear_simple_action_task(slot);` (18289-18291 rewrites position) | MakeAbortable URGENT on hands up | DIFFERENT |
| 18475 `if (!gta_script_command_compat(0x0729u, "ii", (int)slot->gta_id, 1)) {` | new CTaskComplexUseMobilePhone(-1) | ADAPTED; no failure return |
| 18479 `if (!gta_script_command_compat(0x05C4u, "ii", (int)slot->gta_id, -2)) {` | new CTaskSimpleHandsUp | ADAPTED; no failure return |
| 18461-18467, 18490-18495 jetpack | none | MISSING |
| 18457-18460 dance clear, 18482-18489 dances | none | MISSING |
| 18501 `slot->applied_special_action = action;` | applied[i] | SAME by reading |

PORT-ONLY: action 1 gives CTaskSimpleDuck DUCK_STANDALONE (script8.cpp:857) and aborts it on change; 0 while in a vehicle; latch reset on a new ped generation.

NOT CHECKED: iOS build; in game; whether per-frame move anim overrides the duck; crouch walking; a task dropped by another event is not given again.
