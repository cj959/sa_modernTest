# MAP: PORT-ONLY VEHSTATUS_V1

sa_modernTest f2a5d8970, libsamp ba17472. Status: PORT-ONLY (awaiting test). libsamp counterpart: runtime_bridge.c:17157 (swaps CPad context around ProcessControl; not copied).

| port source | implementation | purpose | verification |
|---|---|---|---|
| SampGame.inc: SampVehicles, `veh remote driven` line sets STATUS_PLAYER_REMOTE once (wasDriven latch) | check each tick | status is not restored after a later change | code read |
| SampWarpPedIn -> TaskCarAccessories.cpp:1682-1687 sets STATUS_PHYSICS for a non-player driver | `GetStatus() == STATUS_PHYSICS` | reclaim only that case (not WRECKED) | code read |
| Automobile.cpp STATUS_PHYSICS -> SteerAICarWithPhysics; carctrl.cpp MISSION_NONE: steer 0, gas 0, brake 0.5, handbrake on | `SetStatus(STATUS_PLAYER_REMOTE)` | keep the VEHKEYS pedals | code read |
| Automobile.cpp:4015, SampGame.inc:1198 bDisableRemoteDetonation = true | none | no local detonation under this status | code read |

NOT CHECKED: iOS build; that this is what is seen in game; bikes (REMOTE has no case in CBike::ProcessAI, so no held-upright flag); boats, heli, plane; other effects of STATUS_PLAYER_REMOTE in Vehicle.cpp.
