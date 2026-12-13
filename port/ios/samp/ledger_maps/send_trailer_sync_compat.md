# MAP: send_trailer_sync_compat (libsamp runtime_bridge.c:45328-45412, ba17472)

Port head when written: 3cc20ad. Nothing here is SAME. Port line numbers are pre-patch. No code change in this reply.
Port: samp_ios_send_trailer samp_net_ios.cpp:2293-2318; call SampGame.inc:1534-1545; arming :2374, :2376 (INCAR_TRAILER_V1, TESTED in row 45414).
Helpers opened: vehicle_compat_id_valid 9324-9326 (id < 2000u, SAMP_RAKNET_MAX_VEHICLES raknet_client_adapter.h:321); gta_entity_read_position_compat 39862-39887; gta_entity_read_move_speed_compat 40136-40150; gta_entity_read_turn_speed_compat 40152-40171; gta_entity_read_full_quaternion_compat 40094-40134; gta_entity_read_yaw_quaternion_compat 40054-40092; valid_world_position_compat 40213-40216; samp_gta_matrix_quaternion_xyzw_to_wire_wxyz gta_quaternion_compat.h:41-62 (normalize :8-31). vehicle_compat_resolve_attached_trailer 45287-45326 is its own row (TODO), not mapped here.
Caller (libsamp 45516-45526): inside `result == 0` of the in-car send, `if (sync.trailer_id != 0u && trailer_vehicle != 0u) send_trailer_sync_compat(sync.trailer_id, trailer_vehicle, now);`.
PORT-ONLY (not touched): `g_step < 3`, is_connected test (:2298); g_trailerDue latch and g_trailerId (:2282, :2289, :2292); samp_ios_trailer_of requires g_veh[t].active (:2287); crumb :2316.
Marks in libsamp: STATIC_037 comment 45372-45376, reported, not code. Rows 40115-40123 STATIC_037 + GTA_REVERSED_REF, reported.

| libsamp line | statement (verbatim) | port / status |
|---|---|---|
| 45328-45329 | `static void send_trailer_sync_compat(uint16_t trailer_vehicle_id, uintptr_t trailer_vehicle, DWORD now) {` | DIFFERENT: samp_ios_send_trailer(int vid, pos, q, spd, turn) :2293. No `trailer_vehicle` pointer and no `now`; the caller passes the already-read values (SampGame.inc:1537-1544) |
| 45330-45336 | locals `sync`, `slot`, `fallback_angle_rad`, `speed_length_sq`, `full_quaternion`, `result`, `send_count` | no one-to-one lines; `o` :2302, `sq` :2309; `slot`, `fallback_angle_rad`, `full_quaternion`, `send_count` MISSING |
| 45338-45339 | `if (!vehicle_compat_id_valid(trailer_vehicle_id) \|\| trailer_vehicle_id == 0u \|\|` | `vid <= 0 \|\| vid >= 2000` :2298. Same by reading (9325 `< 2000u`, 321 = 2000u); negative range PORT-ONLY (int) |
| 45339-45340 | `trailer_vehicle < 0x10000u \|\| trailer_vehicle >= 0x80000000u \|\|` | SKIPPED: Windows address range; port has no pointer |
| 45341 | `g_runtime.net_mgr.raknet_client == NULL) {` | DIFFERENT: `!g_c` :2298. g_c writers not read, equivalence NOT SHOWN |
| 45342-45343 | `return; }` | :2298 `return` |
| 45344 | `slot = &g_runtime.vehicle_slots[trailer_vehicle_id];` | MISSING: port has no vehicle slot array read here |
| 45345 | `memset(&sync, 0, sizeof(sync));` | :2303 same by reading |
| 45346 | `sync.vehicle_id = trailer_vehicle_id;` | :2304 same by reading |
| 45347 | `fallback_angle_rad = slot->rotation * SAMP_DEG_TO_RAD;` | MISSING: slot->rotation writers 19569, 20233, 20541 MISSING in port (row 45414 note) |
| 45348-45350 | `if (!gta_entity_read_position_compat(trailer_vehicle, &sync.position[0], &sync.position[1], &sync.position[2]) \|\|` | DIFFERENT source: caller SampGame.inc:1540-1541 `tr->GetPosition()`, copied :2305. Readability and range tests (39865, 39869, 39873-39874, 39882) SKIPPED; finite test 39886 = :2300 same by reading |
| 45351-45352 | `!valid_world_position_compat(sync.position[0], sync.position[1], sync.position[2]) \|\|` | :2300-2301 same by reading against 40214-40215 (strict bounds -20000/20000, -1000/200000) |
| 45353-45354 | `!gta_entity_read_move_speed_compat(trailer_vehicle, sync.move_speed) \|\|` | DIFFERENT source: SampGame.inc:1542, copied :2307. Non-finite test 40143 = :2300 (spd); libsamp zeroes and returns 0, port returns, no send in both by reading |
| 45355-45356 | `!gta_entity_read_turn_speed_compat(trailer_vehicle, sync.turn_speed)) {` | DIFFERENT source: SampGame.inc:1543, copied :2308. Non-finite test 40163-40164 = :2300 (turn), same by reading |
| 45357 | `InterlockedIncrement(&g_runtime.trailer_sync_failures);` | MISSING: log counter only. Reset 37255 and 47208 belong to other rows |
| 45358-45359 | `return; }` | :2300, :2301 `return` |
| 45360-45361 | `full_quaternion = gta_entity_read_full_quaternion_compat(trailer_vehicle, sync.quaternion, fallback_angle_rad);` | DIFFERENT: q from SampVehGetQuat SampGame.inc:1539 (:424-457), copied :2306. ADAPTABLE, waiting for go (see reply). Rows 40094-40134 and 40054-40092 and gta_quaternion_compat.h:8-62 not copied |
| 45362-45365 | `speed_length_sq = sync.move_speed[0] * sync.move_speed[0] + ... [1] ... [2]...;` | :2309 same by reading |
| 45366-45370 | `if (!isfinite(speed_length_sq) \|\| speed_length_sq > 10000.0f) { sync.move_speed[0..2] = 0.0f; }` | :2310 same by reading (one line) |
| 45377-45382 | `if (g_runtime.trailer_sync_last_valid != 0u && (DWORD)(now - g_runtime.trailer_sync_last_tick) <= SAMP_TRAILER_SYNC_UNCHANGED_MAX_MS && memcmp(&sync, &g_runtime.trailer_sync_last, sizeof(sync)) == 0) { return; }` | :2312. 500 = 484 (500u) same by reading; memcmp same. DIFFERENT: static `last`, `lastAt`, `lastValid` :2295-2297 replace g_runtime fields; double ms replaces DWORD wrap; `t` from Now() :2311 replaces caller `now` (GetTickCount, 45449). Resets 37257-37260 and 47210-47213 are other rows, port statics have no reset NOT CHECKED |
| 45383-45384 | `result = samp_raknet_client_send_trailer_sync(g_runtime.net_mgr.raknet_client, &sync);` | :2313 same callee (raknet_client_adapter.h:137); client g_c DIFFERENT; `result` local MISSING (compared inline) |
| 45385 | `if (result == 0) {` | :2313 same by reading |
| 45386 | `send_count = InterlockedIncrement(&g_runtime.trailer_sync_send_count);` | MISSING: log counter only |
| 45387 | `g_runtime.trailer_sync_last = sync;` | :2315 `last = o` same by reading |
| 45388 | `g_runtime.trailer_sync_last_tick = now;` | :2315 `lastAt = t` DIFFERENT type and source |
| 45389 | `g_runtime.trailer_sync_last_valid = 1u;` | :2315 `lastValid = 1` same by reading |
| 45390-45403 | `if (InterlockedCompareExchange(&g_runtime.trailer_sync_logged, 1, 0) == 0 \|\| (send_count % 20) == 0) { runtime_tracef("trailer_sync: send #%ld ...") }` | MISSING. Port has a crumb once (:2316) PORT-ONLY |
| 45404-45411 | `} else { LONG failures = InterlockedIncrement(&g_runtime.trailer_sync_failures); if (failures <= 3 \|\| (failures % 20) == 0) { runtime_tracef("trailer_sync: send failed ...") } }` | MISSING: counter and failure log |
| 45412 | `}` | n/a |
| 45516-45526 (caller) | `if (sync.trailer_id != 0u && trailer_vehicle != 0u) { send_trailer_sync_compat(sync.trailer_id, trailer_vehicle, now); }` | DIFFERENT: arm :2376 (g_trailerDue = g_trailerId after send ok), call SampGame.inc:1534-1545 with `td > 0 && td < 2000 && g_sampVeh[td]`. Id source 45504-45507 is row 45287, NOT CHECKED |

SampVehGetQuat reading (SampGame.inc:424-457, not equal to libsamp by reading, NOT proven different either): output order w,x,y,z, W>=0 canonicalization (:455) matches 40125-40129 / gta_quaternion_compat.h:55-60 by reading. First-branch signs (:435) are the negatives of engine Quaternion.cpp:105-107, consistent with the conjugate w,-x,-y,-z (:48-51) by reading. Other branches and branch selection (engine Quaternion.cpp:100-134 tests t >= 0 in turn, port :432-447 picks the largest diagonal) NOT CHECKED. Failure of normalize (length_sq <= 0.000001f, :23) falls to the yaw fallback in libsamp; port returns identity (:453). DIFFERENT.
