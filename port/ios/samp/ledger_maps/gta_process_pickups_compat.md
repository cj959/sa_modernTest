# MAP: gta_process_pickups_compat (libsamp runtime_bridge.c:36914-36970, ba17472)

Port head when written: 22f53f7fd (pre-patch line numbers). Nothing here is SAME. Port: SampWorldPickups (SampGame.inc:1044-1112), samp_ios_send_pickup (samp_net_ios.cpp:621-628).

| libsamp line | port / status |
|---|---|
| 36915-36917 | :1046 SampClock() seconds. DIFFERENT type |
| 36919 | samp_net_ios.cpp:623 g_c |
| 36920-36921 | MISSING: connected test before the send |
| 36922 | DIFFERENT: samp_ios_spawned() (:1102, :1107); spawn_finalized equivalence not shown |
| 36925-36926, 36939-36941 | DIFFERENT: port has no collect hook, so every type is polled (libsamp's hook-absent path) |
| 36928 | :1049, 4096 |
| 36929-36932 | g_sampPickH / g_sampPickNext / type |
| 36935-36938 | :1062, :1107 |
| 36951-36953 | :1107 CPickups::IsPickUpPickedUp (equivalence to 0214 not re-verified) |
| 36954-36958 | samp_net_ios.cpp:624 |
| 36959-36960 | PICKUP_V2: guard only when the send returns 0 |
| 36961-36967 | :626 shorter text. DIFFERENT |

PORT-ONLY: :1090-1106 PICKSHOP_V1 touch test for type 1 (still sets its guard without testing the result; it stands in for 36864, not mapped here).
