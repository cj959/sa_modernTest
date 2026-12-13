# MAP: gta_apply_pickup_event_compat (libsamp 36817-36850, ba17472)

PICKUPEV_V1. Awaiting test. Port: SampPickApply (samp_net_ios.cpp:488 on) stores the event in g_pick; SampWorldPickups (SampGame.inc) applies it. Line numbers are after the patch.

| libsamp line | port / status |
|---|---|
| 36817-36820 | DIFFERENT: split in two functions |
| 36821-36823 | samp_net_ios.cpp:490 bound 0..4095, same by reading (pickup_pool_compat.h:14, 22-25). event==NULL SKIPPED (reference). PORT-ONLY: e.seq == 0 |
| 36824-36825 | samp_net_ios.cpp:491; handle = g_sampPickH[i] with g_sampPickOn[i] |
| 36826 | type read from g_pick. DIFFERENT shape |
| 36827 | SampGame.inc:1062 |
| 36828-36831 | SampGame.inc:1060, 1061 (0215 = script3.cpp:221-224, index 0x215) |
| 36832-36837 | samp_net_ios.cpp SampPickApply DESTROY / CREATE tests |
| 36838-36841 | SampGame.inc:1068 SampModelReady. DIFFERENT: asynchronous request, no model > 0 / <= 14000 test, no LoadAll |
| 36842-36845 | SampGame.inc:1078 and the z rule above it (PICKUP_V1); failure retried after 1 s (PORT-ONLY) |
| 36846-36849 | handle and on flag stored on success. DIFFERENT shape |

PORT-ONLY: SampVecOk and model range reject in SampPickApply; 8 creations per tick; bad-model memory.
Caller 38280-38298: seq-gated event ring (samp_net_ios.cpp, g_pickSeq).
