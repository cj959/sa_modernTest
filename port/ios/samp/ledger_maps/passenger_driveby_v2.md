# remote passenger drive-by display (DRIVEBY_V2), PORT-ONLY

Repos: libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 38ac8ff2a90f9daee1d98acc47382b53e50d3000 (patched line numbers below assume only these patches on top), open.mp 2b4a69dd606dc2f93e98b0f1ffe8801cc01633f5.
Approved by the user: items 1-5 (store weapon and bit, getter, weapon in vehicle, task create and abort, aim target setter) and the damage guard (user: the drive-by ped must not damage the local player; players already do).
libsamp has no code that shows a remote drive-by: NOT FOUND IN INSPECTED FILES. runtime_bridge.c reads `drive_by` only at 19743 (trace).

## libsamp rows
| libsamp | statement | port (patched file:line) |
|---|---|---|
| 19479 (remote_player_compat_apply_vehicle_sync 19429-19709) | `player_slot->drive_by = 0u;` | samp_net_ios.cpp:735 `g_rpDriveBy[d.player_id] = 0u;` DIFFERENT: sits inside the port's existing driver gate (vehicle_id < 2000 and g_veh active) |
| 19882-19883 (remote_player_compat_apply_passenger_sync 19837-20018) | `player_slot->current_weapon = (uint8_t)(sync->additional_key_weapon & 0x3Fu);` | samp_net_ios.cpp:753 `g_rpWeapon[...] = (uint8_t)(ps.sync.additional_key_weapon & 0x3Fu);` DIFFERENT: g_rpWeapon is shared with the on-foot store (768), stored inside the port gate 747 |
| 19884-19885 | `player_slot->additional_key = (uint8_t)(sync->additional_key_weapon >> 6u);` | SKIPPED: no consumer asked for |
| 19886 | `player_slot->drive_by = (uint8_t)((sync->seat_flags >> 6u) & 1u);` | samp_net_ios.cpp:754 `g_rpDriveBy[ps.player_id] = (uint8_t)((ps.sync.seat_flags >> 6u) & 1u);` same statement, port variable |
| 19887 | `player_slot->cuffed = (uint8_t)((sync->seat_flags >> 7u) & 1u);` | MISSING, not asked for |
| 19743 | `(unsigned)player_slot->drive_by, (unsigned)player_slot->cuffed,` (trace only) | MISSING |
| 20659 | `slot->drive_by = 0u;` | MISSING: the port's slot clear is not mapped here; the getter samp_ios_remote_driveby (samp_net_ios.cpp:2253) returns 0 while g_rpVeh is 0 instead (PORT-ONLY) |

## PORT-ONLY rows
| source | what | port |
|---|---|---|
| open.mp Shared/NetCode/vehicle.hpp:496, vehicle.cpp:412 | wire: the bit is in the passenger packet | read via the adapter's seat_flags |
| SampGame.inc:2211-2214, 2216, 2222-2232 | weapon give while seated | SampGame.inc SampRemoteDriveBy (2293-2342), without the onFoot term |
| SampGame.inc:2258-2259, 2269-2270, 2284 | aim target from aim sync (camera + front * 50) | same function |
| TaskCar.cpp:3197, 3200-3206 | create the task | same function, ped/cv for me/cv |
| TaskAttack.cpp:5715 | abort when the bit clears | same function |
| TaskAttack.h:1065 | m_vecCoords has no setter | tools/ios/samp_main_hooks.py:21-25, build-time anchor on SetFromScriptCommand |
| TaskAttack.cpp:5959-5966, 6260-6263 | non-player ped targets m_vecCoords (target entity NULL) | basis of the aim target |
| samp_main_hooks.py:14 hook in ComputeDamageResponse | guard returns true (no damage) when the victim is the local ped and the inflictor is a remote ped whose primary task is TASK_SIMPLE_GANG_DRIVEBY | SampGame.inc:2199-2203 |

## NOT CHECKED
- compile and runtime; ghp.py calling convention
- whether a seated passenger sends aim sync (203) and the server relays it; without aim data the task is not created (crumb "remote driveby: no aim data")
- bullets from the ped hitting the local vehicle (guard covers only ped damage); the bullet hook SampBulletImpactHook ignores shots not fired by the local ped (SampGame.inc:2136)
- fire timing: the engine AI chooses bursts (TaskAttack.cpp:5834), not the remote fire key
- abort range 100 m (TaskCar.h:52) against a target 50 m from the camera; a task ended by END_NOW is created again while the bit stays set
- the SMG slot test of TaskCar.cpp:3196 is not copied (the weapon comes from the remote sync)
- whether the ped keeps the weapon after SampWarpPedIn; CanPedLeanOut for the remote seat
- the damage guard also blocks knock-back and the damage event from that ped
