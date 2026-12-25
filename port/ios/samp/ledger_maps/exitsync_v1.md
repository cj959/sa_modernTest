# EXITSYNC_V1 (PORT-ONLY)
libsamp ba17472 sends unoccupied sync only from a passenger (44880). Nothing reports an empty vehicle after the driver leaves.

| port source | implementation | purpose | verification |
|---|---|---|---|
| open.mp fd3baca player_pool.hpp:1481-1531, vehicle.cpp:262-285 | seat 0, turn clamped to 1, roll/rotation normalised | server acceptance rules | read |
| SampGame.inc SampUnoccupiedPush | SampExitSync | report the empty vehicle | NOT CHECKED in game |
| samp_net_ios.cpp OWNPOS | samp_ios_exit_sync_pos | stored server position follows | NOT CHECKED in game |

NOT CHECKED: iOS build, non open.mp servers, server rejects when another player is closer, stream-out of a far plane, 3 s rest value (chosen).
