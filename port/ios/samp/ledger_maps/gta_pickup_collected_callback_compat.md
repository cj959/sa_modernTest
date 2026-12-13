# MAP: gta_pickup_collected_callback_compat (libsamp 36864-36912, ba17472)

PICKUPCB_V1. Awaiting test. Port has no collect hook; only type 1 (PICKSHOP_V1 touch test) stands in for this callback. Line numbers are after the patch.

| libsamp line | port SampGame.inc / status |
|---|---|
| 36864 | SKIPPED: x86 hook callback (stub at 44120); no hook in the port |
| 36865 | `now` from SampClock(), seconds. DIFFERENT type |
| 36866-36867 | SKIPPED: pool index and search loop (the port already holds the SA-MP id `i`) |
| 36869-36872, 36876-36879 | SKIPPED: CPickup pool address math |
| 36873 | samp_net_ios.cpp samp_ios_send_pickup returns -1 without g_c |
| 36874-36875 | DIFFERENT: samp_ios_spawned() at the send, no netgame_state test |
| 36880-36886 | g_sampPickNext[i] guard test. DIFFERENT shape |
| 36887-36891 | not reachable: the stand-in runs only for type 1 (PICKUP_IN_SHOP) |
| 36901-36903 | :1106 send, then 1.5 s guard only when it returns 0 |
| 36904-36910 | MISSING: trace text (samp_ios_send_pickup logs its own crumb) |

PORT-ONLY: the type 1 touch test. Other types use the poller (gta_process_pickups_compat hook-absent path), DIFFERENT from libsamp with its hook installed.
