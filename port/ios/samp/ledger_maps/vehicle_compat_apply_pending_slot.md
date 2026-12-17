# MAP: vehicle_compat_apply_pending_slot, constructor-fields block only (libsamp 10076-10086, ba17472)

Partial: the rest of the function (9989-10075 and 10087-10165) is NOT MAPPED here. Port head when written: edced06 + CTORFIELDS_V1. Port line numbers are in SampGame.inc after the patch. Nothing here is SAME.
CTORFIELDS_V1 ADAPTED (user approved "go lock"): the two raw writes at +0x4F8 and +0x4B0 become the engine fields at the same offsets (Vehicle.h:402 and :383, both public). Open: CreateCarForScript running the CAutomobile ctor (Automobile.cpp:431-435) and any later reset of the lock are NOT CHECKED.

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| 10076 | `constructor_fields_ok =` | NOT COPIED: constructor_fields_ok is a success flag only used by the trace at 10080-10085; adding it would be a compensating variable (rule 17) |
| 10077 | `vehicle_compat_write_u32(vehicle, SAMP_VEHICLE_OFFSET_DOOR_LOCK, 0u) &&` | SampGame.inc:1015 `v->m_eDoorLockState = (eCarLockState)0u;` DIFFERENT (ADAPTED): typed field (Vehicle.h:402, comment 0x4f8) instead of raw u32 write; 0 = CARLOCK_NONE (Vehicle.h:59); the && short-circuit on write success has no port line |
| 10078-10079 | `vehicle_compat_write_float(vehicle, SAMP_VEHICLE_OFFSET_DIRT_LEVEL, 0.0f);` | SampGame.inc:1016 `v->nBodyDirtLevel = 0.0f;` DIFFERENT (ADAPTED): typed field (Vehicle.h:383, comment 0x4b0) instead of raw float write |
| 10080-10085 | `runtime_tracef( "vehicle: constructor_fields id=%u gta=%lu ptr=0x%08lx " "door_lock=0 dirt=0.000 write=%d " "evidence=STATIC_037:samp.dll+0xB8588,+0xB8595", (unsigned)vehicle_id, (unsigned long)gta_id, (unsigned long)vehicle, constructor_fields_ok);` | NOT COPIED: log only, reads constructor_fields_ok |

Placement: libsamp writes these at 10076, after the creation script commands and before the matrix restore at 10090+. The port writes them at SampGame.inc:1015-1016, directly after the existing PORT-ONLY line 1014 (v->m_nVehicleFlags.bIsLocked = false), after CreateCarForScript and the SetPosition/SetHeading calls: DIFFERENT order.
Comment 10069-10075 (STATIC_037, no TODO_VERIFY mark) reported, not copied.
