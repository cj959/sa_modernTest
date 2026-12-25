# MAP: PORT-ONLY HANDSUP_CLEAR_V1

sa_modernTest 6215da652, libsamp ba17472. Status: PORT-ONLY (awaiting test).

libsamp 37529-37534 (local NONE): phone off, jetpack stop, position rewrite. 39651-39673 writes position and speed only, no task flush.

| port source | implementation | purpose | verification |
|---|---|---|---|
| SampGame.inc kind 3, NONE branch | FindTaskByType(TASK_SIMPLE_HANDS_UP) | find the task 10 created | code read |
| TaskAnims.cpp:54-100 MakeAbortable | ABORT_PRIORITY_URGENT | blend out and finish; ONFOOT_SPECIAL_V1 then sends 0 | code read |

NOT CHECKED: iOS build; in game; 10 then 0 in the same tick (task or anim not started yet).
