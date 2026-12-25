# MAP: DUCKFIX_V1 (PORT-ONLY), remote crouch task lifecycle

Base fb39a830, libsamp ba17472. Status: awaiting test. libsamp 18437-18503 has no duck action.

| port source | implementation (SampGame.inc) | purpose | verification |
|---|---|---|---|
| TaskSecondary.cpp MakeAbortable: IMMEDIATE leaves m_bIsFinished false and m_bNeedToSetDuckFlag true | release with URGENT | ped crouched again on the next ProcessPed | stub model |
| PedIntelligence.cpp GetTaskDuck reads only the secondary duck and the simplest active task | FindTaskByType(TASK_SIMPLE_DUCK) + DUCK_STANDALONE test | release a duck under an event response | stub model |
| SampGiveTask queues an event | ducked[] keeps releasing for 1 s after the last give | release right after give | stub model |
| task flushed without abort | clear bIsDucking when no duck task exists | vehicle warp, flush | stub model |
| task dropped or ped rebuilt | give again at most once per second; not during jump, air or named anim | recovery | stub model (jump/anim guard: by reading) |

NOT CHECKED: iOS build; in game; animation when released in a vehicle; other tasks that could be replaced by a re-given duck.
