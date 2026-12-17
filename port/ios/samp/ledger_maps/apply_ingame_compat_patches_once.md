# MAP: apply_ingame_compat_patches_once, spray patch only (libsamp 35389, 35487-35488, ba17472)

Partial: every other statement of the function (35384-35545) is NOT MAPPED here. Port head when written: edced06 + SPRAY_V1. Nothing here is SAME.
SPRAY_V1 ADAPTED (user approved "go spray"): a Windows code patch at gta_sa.exe 0x44AC75 becomes an edit of the engine call site. Web posts (GTAForums "All Vehicles Pay'n'Spray", SannyBuilder) place the same five-byte patch at 0x44AC75; the engine has exactly one caller of CGarages::IsCarSprayable (garages.cpp:505). The address itself is NOT CHECKED against the engine.

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| 127 | `#define SAMP_ADDR_ALLOW_ALL_VEHICLES_SPRAYED 0x44AC75u` | constant only; port line: none, address replaced by the call site |
| 35389 | `const uint8_t return_true_patch[5] = {0xB0u, 0x01u, 0x90u, 0x90u, 0x90u};` | DIFFERENT (ADAPTED): bytes B0 01 90 90 90 = mov al,1 plus NOPs = the call returns true; port: the call expression becomes true |
| 35487-35488 | `SAMP_APPLY_PATCH(patch_copy(SAMP_ADDR_ALLOW_ALL_VEHICLES_SPRAYED, return_true_patch, sizeof(return_true_patch)));` | src/Game/Control/garages.cpp:505 `if (true)` replaces `if (CGarages::IsCarSprayable(FindPlayerVehicle()))`. DIFFERENT (ADAPTED): source edit instead of memory patch; SAMP_APPLY_PATCH failure handling has no port line |

Gate: libsamp runs this function once the in-game compat patches apply (MP session). The port edit applies in every mode, including a non-SAMP run of this build: gate NOT COPIED, NOT CHECKED.
Effect: IsCarSprayable (garages.cpp:1901-1921) is no longer reached from the garage, so BMX, fire truck, ambulance, bus, coach and law-enforcement vehicles pass. The function itself stays unchanged.
