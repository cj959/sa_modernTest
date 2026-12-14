# vehicle_compat_apply_script_event (libsamp runtime_bridge.c:10576) - params arms only, PARTIAL MAP

libsamp ba17472, sa_modernTest 3afa973fc. Row 10576 stays TODO. No code change. Effect: none.
Mapped: SET_PARAMS_EX arm 10736-10749 and SET_PARAMS_FOR_PLAYER arm 10768-10778. NOT MAPPED: 10576-10586 prologue, SET_POS, SET_Z_ANGLE, ATTACH_TRAILER, DETACH_TRAILER, REMOVE_COMPONENT, LINK_INTERIOR, SET_NUMBER_PLATE, SET_TYRE_STATUS.
Port side: decode in samp_net_ios.cpp:255-265 into `st`, apply in SampGame.inc:758-760 (SampVehStates), a tick-driven state mask, not an immediate call.

## Engine lookups (command index = opcode, from enum count in src/Game/Control/commands.h, 2638 entries)
| opcode | index | handler | body |
|---|---|---|---|
| 0x0918 | 0x918 COMMAND_SET_CAR_ENGINE_ON | script12.cpp:1240-1244 | `pVehicle->SetEngineOn(ScriptParams[1]);` |
| 0x067F | 0x67f COMMAND_FORCE_CAR_LIGHTS | script9.cpp:1724-1729 | `pVehicle->OverrideLights = ScriptParams[1];` |
| 0x0519 | 0x519 COMMAND_FREEZE_CAR_POSITION | script7.cpp:794-810 | arg 1: bInfiniteMass, bInfiniteMassFixed, bCoorsFrozenByScript = true; SkipPhysics(); SetMoveSpeed(0,0,0); SetTurnSpeed(0,0,0). arg 0: the three flags = false |
| (not used by libsamp here) 0x020A | 0x20a COMMAND_LOCK_CAR_DOORS | script3.cpp:165-169 | `pVehicle->SetCarDoorLocks((eCarLockState)ScriptParams[1]);` |

## MAP: SET_PARAMS_EX
| libsamp | port |
|---|---|
| 10736 `if (event->action == SAMP_RAKNET_VEHICLE_ACTION_SET_PARAMS_EX) {` | samp_net_ios.cpp:255 same constant, same by reading |
| 10737 `int applied = 1;` | DIFFERENT: no return value, port queues state |
| 10738 `memcpy(slot->params, event->params, sizeof(slot->params));` | DIFFERENT: port stores only params 0,1,3 (258-260); params 2,4,5,6,7 not stored; consumers of slot->params NOT CHECKED |
| 10739 `if (event->params[0] <= 1u) {` | samp_net_ios.cpp:258 same condition |
| 10740 `applied &= gta_script_command_compat(0x0918u, "ii", (int)slot->gta_id, (int)event->params[0]);` | st.engine at 258, SampGame.inc:758 `v->SetEngineOn(s[0] != 0)`; handler body above, same call for values 0/1; timing DIFFERENT (mask, tick) |
| 10741 `}` | closing brace, no port row |
| 10742 `if (event->params[1] <= 1u) {` | samp_net_ios.cpp:259 same condition |
| 10743 `applied &= gta_script_command_compat(0x067Fu, "ii", (int)slot->gta_id, (int)event->params[1]);` | SampGame.inc:759 `OverrideLights = s[1] ? FORCE_CAR_LIGHTS_ON : FORCE_CAR_LIGHTS_OFF`. DIFFERENT, user's choice per SampGame.inc:695-696; handler assigns the value directly, enum values NOT CHECKED |
| 10744 `}` | closing brace |
| 10745 `if (event->params[3] <= 1u) {` | samp_net_ios.cpp:260 same condition |
| 10746 `applied &= gta_script_command_compat(0x0519u, "ii", (int)slot->gta_id, (int)event->params[3]);` | DIFFERENT, user's choice per SampGame.inc:695-696: port runs `v->SetCarDoorLocks(...)` (SampGame.inc:760). The 0x0519 handler body (freeze, infinite mass, zero speeds) is MISSING in the port |
| 10747 `}` | closing brace |
| 10748 `return applied;` | DIFFERENT as 10737 |

## MAP: SET_PARAMS_FOR_PLAYER
| libsamp | port |
|---|---|
| 10768 `if (event->action == SAMP_RAKNET_VEHICLE_ACTION_SET_PARAMS_FOR_PLAYER) {` | samp_net_ios.cpp:262 same constant |
| 10769 `int applied = 1;` | DIFFERENT as 10737 |
| 10770 `if (event->params[0] <= 1u) {` | samp_net_ios.cpp:264 same condition |
| 10771 `slot->params[6] = event->params[0];` | st.objective (264), DIFFERENT storage; consumer s[7] at SampGame.inc:803-810 NOT CHECKED against libsamp |
| 10773 `if (event->params[1] <= 1u) {` | samp_net_ios.cpp:265 same condition |
| 10774 `slot->params[3] = event->params[1];` | st.doors (265), DIFFERENT storage |
| 10775 `applied = gta_script_command_compat(0x0519u, "ii", (int)slot->gta_id, (int)event->params[1]);` | DIFFERENT as 10746, SampGame.inc:760 |
| 10777 `return applied;` | DIFFERENT as 10737 |

## ADAPTABLE (waiting for the user's go, nothing patched)
libsamp 10746 and 10775 -> engine FREEZE_CAR_POSITION body script7.cpp:794-810 | needs: engine calls added in SampVehStates beside the door lock, one per statement of the handler body, tagged | differs: a server-locked car would also be immovable (as libsamp), the port today only locks doors | risk: NOT CHECKED: effect on a car the player is already inside, whether the freeze is lifted by doors=0 for the local vehicle, interaction with user-chosen door lock

## NOT CHECKED
compile and runtime; consumers of slot->params; the FORCE_CAR_LIGHTS enum values; the ghp.py calling convention.
