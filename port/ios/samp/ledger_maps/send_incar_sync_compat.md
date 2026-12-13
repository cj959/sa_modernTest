# MAP: send_incar_sync_compat (libsamp runtime_bridge.c:45414-45547, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: f8f7d9c32a2ef2916890c3e47ac7906ae599b60a. Updated at 08478851effc4ee98c286b1f2eb2059fe036022f: every row classified, port function now samp_net_ios.cpp:2316-2364, caller SampGame.inc:1519-1529; port line numbers in older rows below are from the earlier head (+14). Patch INCAR_QUAT_V1 (copied, awaiting test) covers 45461 and 45481 (see rows). Nothing here is SAME. Port function: samp_ios_send_incar, samp_net_ios.cpp:2302-2348; caller SampGame.inc:1514-1524.
Patch INCAR_TRAILER_V1 copies 45516-45526 ordering only.
PORT-ONLY: SampSyncBlocked (:2304); `!connected`, `g_step < 3`, `vid` range (:2306); interval crumb (:2311); one-shot crumbs (:2318, :2341-2342); g_outIncar.
INFERRED / TODO_VERIFY marks in libsamp 45510-45514, 45531-45532: copied code carries the marks (trace text only).

| libsamp line | statement | port / status |
|---|---|---|
| 45414 | `static void send_incar_sync_compat(uintptr_t ped) {` | DIFFERENT: port samp_ios_send_incar(vid,q,pos,spd,vhealth,keys,lr,ud) samp_net_ios.cpp:2302 gets values from caller SampGame.inc:1514-1522; libsamp reads them inside. Signature not copied |
| 45415 | `samp_raknet_incar_sync sync;` | -> samp_net_ios.cpp:2335 `samp_raknet_incar_sync o;` same type, name `o` |
| 45416 | `samp_vehicle_slot_compat *slot = NULL;` | MISSING: slot pointer; port reads g_veh[vid] per field (:2350, :2354) |
| 45417 | `uintptr_t vehicle = 0u;` | DIFFERENT: port has no `vehicle` local in the sender; caller `cv` (SampGame.inc:1519) passes values |
| 45418 | `uintptr_t trailer_vehicle = 0u;` | MISSING: no trailer_vehicle pointer in port; the `trailer_vehicle != 0u` term (45518) has no port line |
| 45419 | `uint16_t vehicle_id = 0xFFFFu;` | DIFFERENT: port parameter `int vid` (:2316), not uint16_t, no 0xFFFF init |
| 45420 | `uint16_t trailer_vehicle_id = 0u;` | MISSING: port keeps g_trailerId (:2281) set by samp_ios_set_trailer (:2288) |
| 45421 | `DWORD now = 0u;` | DIFFERENT: port `double t` (:2321), libsamp DWORD |
| 45422 | `DWORD last = 0u;` | DIFFERENT: port function-static `double last` (:2319), libsamp DWORD |
| 45423 | `DWORD interval_ms = 0u;` | DIFFERENT: port `double ms` (:2323), libsamp DWORD |
| 45424 | `float fallback_angle_rad = 0.0f;` | -> samp_net_ios.cpp:2344 `float angle_rad` (block-local, INCAR_QUAT_V1); libsamp 45424 names it fallback_angle_rad, passed into 40054 where it initialises angle_rad (40058): the two are merged in one local. DIFFERENT (merge) |
| 45425 | `float vehicle_health = 1000.0f;` | DIFFERENT: port `float vh = vhealth` (:2349), libsamp init 1000.0f |
| 45426 | `float player_health = 100.0f;` | MISSING: port uses g_lsHealth (:1907) set per frame, no local |
| 45427 | `float player_armour = 0.0f;` | MISSING: port uses g_lsArmour (:1907) set per frame, no local |
| 45428 | `float speed_sq = 0.0f;` | -> :2345 `float sq` (block-local) |
| 45429 | `int result = 0;` | -> :2360 `int r_` |
| 45430 | `LONG send_count = 0;` | MISSING: port counts with g_outIncar++ (:2361), no send_count value is read |
| 45432 | `if (ped == 0u \|\| g_runtime.net_mgr.raknet_client == NULL \|\|` | DIFFERENT: port gate is `!g_c || g_step < 3 || !samp_raknet_client_is_connected(g_c) || vid < 0 || vid >= 2000` (samp_net_ios.cpp:2306) plus SampSyncBlocked (:2304). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP rows 45660-45662); left uncopied |
| 45433 | `InterlockedCompareExchange(&g_runtime.mp_session_spawn_finalized, 0, 0) == 0) {` | DIFFERENT: port gate is `!g_c || g_step < 3 || !samp_raknet_client_is_connected(g_c) || vid < 0 || vid >= 2000` (samp_net_ios.cpp:2306) plus SampSyncBlocked (:2304). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP rows 45660-45662); left uncopied |
| 45434 | `return;` | `return;` on gate: port :2306 return |
| 45435 | `}` | syntax (brace/continuation), no code row |
| 45436 | `if (!gta_ped_read_vehicle_compat(ped, &vehicle) \|\| !vehicle_compat_is_local_driver(vehic` | DIFFERENT: libsamp = ped state flag 0x100 + ped+vehicle ptr (39619-39650) and vehicle driver field via vehicle_compat_is_local_driver (11100-11108). Port caller SampGame.inc:1514 `cv->pDriver == me`. Equivalence NOT SHOWN; left uncopied |
| 45437 | `return;` | DIFFERENT: libsamp returns when not local driver (see 45436); port has no such return, caller SampGame.inc:1519 `cv->pDriver == me` |
| 45438 | `}` | syntax (brace/continuation), no code row |
| 45439 | `if (!vehicle_compat_find_id_from_gta_ptr(vehicle, &vehicle_id) \|\| !vehicle_compat_id_val` | DIFFERENT: libsamp vehicle_compat_find_id_from_gta_ptr (11040-11064) scans g_runtime.vehicle_slots for active && gta_id != 0 whose vehicle_compat_game_pool_get_at(gta_id) == vehicle; vehicle_compat_id_valid (9324-9326) is `id < SAMP_RAKNET_MAX_VEHICLES` (2000, raknet_client_adapter.h:321). Port: vid from SampVehIdOf (SampGame.inc:1320-1325, scans g_sampVeh[0..1999] == v, else -1); range test :2320 `vid < 0 \|\| vid >= 2000`. `vid >= 2000` equals `!id_valid` by reading; `vid < 0` PORT-ONLY. Tables differ (vehicle_slots + pool vs g_sampVeh); equivalence NOT SHOWN, g_sampVeh writers NOT CHECKED. Left uncopied |
| 45440 | `LONG failures = InterlockedIncrement(&g_runtime.incar_sync_failures);` | MISSING: incar_sync_failures counter (crumb/trace only, no wire effect) |
| 45441 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: failure trace (crumb/trace only) |
| 45442 | `runtime_tracef("incar_sync: skip failures=%ld vehicle=0x%08lx reason=vehicle_id_lookup", (` | MISSING: failure trace (crumb/trace only) |
| 45443 | `(unsigned long)vehicle);` | MISSING: trace argument (trace only) |
| 45444 | `}` | syntax (brace/continuation), no code row |
| 45445 | `return;` | MISSING: port has no return for lookup failure (SampVehIdOf -1 is caught by `vid < 0` at :2320 / caller SampGame.inc:1483, without counter or trace) |
| 45446 | `}` | syntax (brace/continuation), no code row |
| 45448 | `now = GetTickCount();` | -> samp_net_ios.cpp:2307 `double t = Now();` DIFFERENT type: libsamp DWORD GetTickCount, port double |
| 45449 | `last = g_runtime.incar_sync_last_tick;` | DIFFERENT: libsamp reads g_runtime.incar_sync_last_tick; port function-static double `last` (:2305) |
| 45450 | `interval_ms = local_sync_interval_ms_compat(SAMP_SYNC_RATE_INCAR_INDEX, SAMP_INCAR_SYNC_FA` | -> :2308-2310 index 2 (SAMP_SYNC_RATE_INCAR_INDEX 2u, 475), fallback 250 (480), range 10..1000 (477-478, 43400-43417) all match. DIFFERENT: double ms; init_send_rates array-bound test (43403) has no port line |
| 45451 | `if (last != 0u && (DWORD)(now - last) < interval_ms) {` | -> :2312. DIFFERENT: double seconds*1000 vs DWORD wrap subtraction; not shown equivalent |
| 45452 | `return;` | -> :2326 `return;` |
| 45453 | `}` | syntax (brace/continuation), no code row |
| 45454 | `g_runtime.incar_sync_last_tick = now;` | -> :2313 `last = t;` same position (before position read). DIFFERENT storage (function static) |
| 45456 | `memset(&sync, 0, sizeof(sync));` | -> :2322 `memset(&o, 0, sizeof(o));` (port runs it after the position check, libsamp before; no field is read between) |
| 45457 | `sync.vehicle_id = vehicle_id;` | -> :2323 `o.vehicle_id = (uint16_t)vid;` |
| 45458 | `sync.keys = local_incar_keys_from_input_compat();` | SKIPPED: Windows keyboard input (same decision as send_onfoot rows 45708-45709). libsamp 40307-40336: ACTION(1) on VK_LBUTTON, SPRINT(8) on W/UP, JUMP(32) on S/DOWN, HANDBRAKE(128) on SPACE, CROUCH(2) on H (constants 1121-1126). Port keys come from the pad, SampGame.inc:1515-1518: accelerate=8, brake=32, handbrake=128 (values equal SPRINT, JUMP, HANDBRAKE). PORT-ONLY source (pad). ACTION(1) and CROUCH(2) MISSING in port |
| 45459 | `local_incar_analogs_from_input_compat(&sync.left_right_keys, &sync.up_down_keys);` | lr: SKIPPED: Windows keyboard input; libsamp 40342-40363 gives -128 / +128 (1117-1118), 0 when both or neither; port passes raw stick `pad->NewState.LeftStickX` (SampGame.inc:1528), DIFFERENT. ud: libsamp 40361 `*out_up_down = 0u`, port passes literal `0` (SampGame.inc:1528), same by reading |
| 45460 | `slot = &g_runtime.vehicle_slots[vehicle_id];` | MISSING: slot pointer; port reads g_veh[vid] per field (:2336,:2340) |
| 45461 | `fallback_angle_rad = slot->rotation * SAMP_DEG_TO_RAD;` | -> :2344 `g_veh[vid].rot * 0.01745329251994329577f` (INCAR_QUAT_V1). DIFFERENT source: libsamp slot->rotation writers 9594 (vehicle create, port :183 same), 10598 (set z angle, only when the 0175 script command applied; port :221 writes unconditionally), 19569 (remote in-car sync yaw), 20233 (remote unoccupied sync yaw), 20541 (trailer slot): no port writer for 19569, 20233, 20541, so the fallback value can be stale. Writers 16023 and 20675 belong to remote player slots (struct 1776), not vehicles. Constant is the literal of SAMP_DEG_TO_RAD (614) |
| 45463 | `if (!gta_entity_read_position_compat(vehicle, &sync.position[0], &sync.position[1], &sync.` | DIFFERENT: libsamp reads position with gta_entity_read_position_compat (not opened); port receives `pos` from caller (`cv->GetPosition()`, SampGame.inc:1518) UPDATE: gta_entity_read_position_compat opened 39862-39887: reads matrix ptr at ped matrix offset, falls back to simple position when the pointer is out of range, requires isfinite x3. Port `cv->GetPosition()` (SampGame.inc:1524) not opened: equivalence NOT SHOWN |
| 45464 | `!valid_world_position_compat(sync.position[0], sync.position[1], sync.position[2])) {` | -> :2329-2330. valid_world_position_compat (40213-40216) `isfinite x3 && x > -20000 && x < 20000 && y > -20000 && y < 20000 && z > -1000 && z < 200000`; port returns on `!isfinite x3 \|\| x <= -20000 \|\| x >= 20000 \|\| y <= -20000 \|\| y >= 20000 \|\| z <= -1000 \|\| z >= 200000`: negation, same constants, same by reading. Position source DIFFERENT, see 45463 |
| 45465 | `LONG failures = InterlockedIncrement(&g_runtime.incar_sync_failures);` | MISSING: incar_sync_failures counter |
| 45466 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: trace |
| 45467 | `runtime_tracef("incar_sync: skip failures=%ld id=%u vehicle=0x%08lx reason=position", (lon` | MISSING: trace |
| 45468 | `(unsigned)vehicle_id, (unsigned long)vehicle);` | MISSING: trace argument (trace only) |
| 45469 | `}` | syntax (brace/continuation), no code row |
| 45470 | `return;` | -> :2319 `return;` (port logs one-shot crumb :2318, PORT-ONLY) |
| 45471 | `}` | syntax (brace/continuation), no code row |
| 45473 | `(void)gta_entity_read_move_speed_compat(vehicle, sync.move_speed);` | DIFFERENT: libsamp gta_entity_read_move_speed_compat (not opened); port memcpy of caller `spd` = cv->m_vecMoveSpeed (:2329) UPDATE: gta_entity_read_move_speed_compat opened 40136-40150: also zeroes all three and returns 0 when any component is not finite (40143-40147). Port has no such line, but a non-finite component makes `sq` non-finite, so :2346 zeroes the same three values: same result by reading. Unreadable-memory case (40137-40139) SKIPPED |
| 45474 | `speed_sq = sync.move_speed[0] * sync.move_speed[0] + sync.move_speed[1] * sync.move_speed[` | -> :2331 same sum of squares, same order |
| 45475 | `sync.move_speed[2] * sync.move_speed[2];` | -> :2345 same continuation of the sum of squares (x*x + y*y + z*z) |
| 45476 | `if (!isfinite(speed_sq) \|\| speed_sq > 10000.0f) {` | -> :2332 `!isfinite(sq) || sq > 10000.0f` |
| 45477 | `sync.move_speed[0] = 0.0f;` | -> :2332 speed x zeroed |
| 45478 | `sync.move_speed[1] = 0.0f;` | -> :2332 speed y zeroed |
| 45479 | `sync.move_speed[2] = 0.0f;` | -> :2332 speed z zeroed |
| 45480 | `}` | syntax (brace/continuation), no code row |
| 45481 | `(void)gta_entity_read_yaw_quaternion_compat(vehicle, sync.quaternion, fallback_angle_rad);` | DIFFERENT: libsamp gta_entity_read_yaw_quaternion_compat(vehicle, q, fallback_angle_rad) (not opened); port memcpy of caller q from SampVehGetQuat (SampGame.inc:421-455, own matrix to quaternion). Equivalence NOT SHOWN UPDATE: gta_entity_read_yaw_quaternion_compat opened 40054-40092: yaw only, quaternion = (cosf(a*-0.5f), 0, 0, sinf(a*-0.5f)), a = atan2f(right.y, right.x) when right.x/right.y finite and x*x+y*y > 0.000001f, else fallback_angle_rad (slot->rotation * SAMP_DEG_TO_RAD, 45461), non-finite a -> 0. Port SampVehGetQuat (SampGame.inc:423-456) builds the full 3D matrix quaternion, normalised, w >= 0: DIFFERENT, values differ whenever the vehicle has pitch or roll. PORT-ONLY orientation. Not copied. Copy needs a source for slot->rotation (g_veh rotation field NOT CHECKED) UPDATE INCAR_QUAT_V1 COPIED (awaiting test): 40058 -> :2344, 40072 -> :2345, 40073 -> :2346, 40075 -> :2347, 40079 -> :2348, 40080 -> :2349, 40081 -> :2350, 40087-40090 -> :2351-2354 (all in the block at samp_net_ios.cpp:2343-2355). Matrix right x,y (40070-40071) read by the caller via cv->GetMatrix().GetRight() (SampGame.inc:1525) and passed with samp_ios_set_incar_right (samp_net_ios.cpp:2290): DIFFERENT, plumbing. Readability and range checks 40065-40069 SKIPPED. Matrix offset equivalence for a vehicle: same assumption as ONFOOT_V1 (45688-45689, TESTED for the ped), NOT CHECKED for vehicles. Full 3D memcpy of caller q removed from samp_ios_send_incar (PORT-ONLY removal); SampVehGetQuat call at SampGame.inc:1523 kept, its result q is no longer read by the sender (still read by the trailer path) |
| 45483 | `if (!vehicle_compat_read_live_health(vehicle, &vehicle_health) \|\|` | DIFFERENT: libsamp reads live health at SAMP_VEHICLE_OFFSET_HEALTH (9701-9703); port uses caller `vhealth` = cv->m_nHealth. Plausibility test matches: finite && 0..10000 (9348-9350) -> :2336 |
| 45484 | `!vehicle_compat_health_plausible(vehicle_health)) {` | -> :2350 `!(isfinite(vh) && vh >= 0 && vh <= 10000)`; vehicle_compat_health_plausible (9348-9350) same terms by reading |
| 45485 | `vehicle_health = slot->health;` | DIFFERENT: port `vh = g_veh[vid].health` (:2350); libsamp slot->health. Writers of g_veh[].health NOT CHECKED against slot->health writers |
| 45486 | `}` | syntax (brace/continuation), no code row |
| 45487 | `if (!vehicle_compat_health_plausible(vehicle_health)) {` | -> :2337 fallback 1000.0f |
| 45488 | `vehicle_health = 1000.0f;` | -> :2337 |
| 45489 | `}` | syntax (brace/continuation), no code row |
| 45490 | `sync.vehicle_health = vehicle_health;` | -> :2338 `o.vehicle_health = vh;` |
| 45492 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(player_` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_HEALTH at send time; port uses g_lsHealth set per frame at SampGame.inc:2075 via SampPercentByte(me->m_nHealth,100) (SampPercentByte not opened vs 42876-42887: NOT CHECKED) |
| 45493 | `memcpy(&player_health, (const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(player_health)` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_HEALTH (1344, line 519) at send time, readable-checked; port uses g_lsHealth set per frame (SampGame.inc:2082 -> samp_ios_set_local_state, clamp 0..255 at samp_net_ios.cpp:1910). Offset equivalence with me->m_nHealth NOT CHECKED |
| 45494 | `}` | syntax (brace/continuation), no code row |
| 45495 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_ARMOUR), sizeof(player_` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_ARMOUR at send time; port g_lsArmour set at SampGame.inc:2075 |
| 45496 | `memcpy(&player_armour, (const void *)(ped + SAMP_PED_OFFSET_ARMOUR), sizeof(player_armour)` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_ARMOUR (1352, line 520) at send time; port g_lsArmour (SampGame.inc:2082, samp_net_ios.cpp:1911). Offset equivalence with me->m_nArmour NOT CHECKED |
| 45497 | `}` | syntax (brace/continuation), no code row |
| 45498 | `sync.player_health = byte_from_percent_float_compat(player_health, 100u);` | -> :2357 `o.player_health = (uint8_t)g_lsHealth;`. byte_from_percent_float_compat (42876-42887) vs SampPercentByte (SampGame.inc:2063-2070): same lines by reading (non-finite -> fallback, <= 0 -> 0, >= 255 -> 255, (value + 0.5f) cast); fallbacks 100u / 0u match SampGame.inc:2082. PORT-ONLY crumb at :2065. Input value source DIFFERENT, see 45493 |
| 45499 | `sync.player_armour = byte_from_percent_float_compat(player_armour, 0u);` | -> :2344 `o.player_armour = (uint8_t)g_lsArmour;` same open item |
| 45500 | `sync.additional_key_weapon = (uint8_t)(g_runtime.raknet_player_armed_weapon & 0x3Fu);` | -> :2353 mask `& 0x3F` same by reading. Source DIFFERENT: libsamp g_runtime.raknet_player_armed_weapon; port g_snap->player_armed_weapon (0 when g_snap NULL). Writers of both NOT CHECKED |
| 45501 | `sync.siren = slot->siren != 0u ? 1u : 0u;` | -> :2354 `g_veh[vid].siren != 0 ? 1u : 0u` same expression by reading. Source DIFFERENT: libsamp slot->siren; port g_veh[].siren. Writers NOT CHECKED |
| 45502 | `sync.landing_gear = 0u;` | -> :2322 (zero by memset) |
| 45503 | `sync.trailer_id = 0u;` | -> :2322 (zero by memset) |
| 45504 | `if (vehicle_compat_resolve_attached_trailer(` | NOT CHECKED: vehicle_compat_resolve_attached_trailer is libsamp 45287, its own ledger row (TODO), not opened. Port resolves in caller SampGame.inc:1527 samp_ios_trailer_of(vid) |
| 45505 | `vehicle_id, &trailer_vehicle_id, &trailer_vehicle)) {` | NOT CHECKED: see 45504; port sets g_trailerId through samp_ios_set_trailer (samp_net_ios.cpp:2288) |
| 45506 | `sync.trailer_id = trailer_vehicle_id;` | -> :2345 `o.trailer_id = (uint16_t)g_trailerId;` (set by samp_ios_set_trailer :2274 before send) |
| 45507 | `}` | syntax (brace/continuation), no code row |
| 45508 | `sync.hydra_thrust_angle = 0u;` | -> :2322 (zero by memset) |
| 45515 | `result = samp_raknet_client_send_incar_sync(g_runtime.net_mgr.raknet_client, &sync);` | -> :2347 `samp_raknet_client_send_incar_sync(g_c, &o)` |
| 45516 | `if (result == 0) {` | -> :2347 `if (r_ == 0)` |
| 45517 | `send_count = InterlockedIncrement(&g_runtime.incar_sync_send_count);` | -> :2347 `g_outIncar++` DIFFERENT: port counter g_outIncar, not incar_sync_send_count; counter only |
| 45518 | `if (sync.trailer_id != 0u && trailer_vehicle != 0u) {` | DIFFERENT (patch INCAR_TRAILER_V1): libsamp trailer sync only after result == 0 and trailer_id != 0 && trailer_vehicle != 0. Port arms `g_trailerDue = g_trailerId` at :2346 BEFORE the send, whatever the result; caller sends via samp_ios_trailer_due (SampGame.inc:1523). Patch moves the assignment into the result == 0 branch. `trailer_vehicle != 0` has no port line (g_trailerId != 0 only): NOT SHOWN |
| 45524 | `send_trailer_sync_compat(` | -> caller SampGame.inc:1523-1524 samp_ios_trailer_due() then trailer send. send_trailer_sync_compat (not opened) vs port trailer send at samp_net_ios.cpp:2276-2300 NOT CHECKED. `now` argument has no port counterpart |
| 45525 | `sync.trailer_id, trailer_vehicle, now);` | NOT CHECKED: send_trailer_sync_compat is libsamp 45328, its own ledger row (TODO); `now` argument has no port counterpart (port trailer send via samp_ios_trailer_due, SampGame.inc:1529) |
| 45526 | `}` | syntax (brace/continuation), no code row |
| 45527 | `if (InterlockedCompareExchange(&g_runtime.incar_sync_logged, 1, 0) == 0 \|\| (send_count %` | MISSING: send log (crumb only) |
| 45528 | `runtime_tracef(` | MISSING: send log (trace only) |
| 45529 | `"incar_sync: send #%ld id=%u interval_ms=%lu pos=(%.3f,%.3f,%.3f) speed=(%.3f,%.3f,%.3f) "` | MISSING: send log text (trace only, with 45528) |
| 45530 | `"vhealth=%.3f phealth=%u keys=0x%04x lr=%d ud=%d trailer=%u "` | MISSING: send log text (trace only, with 45528) |
| 45531 | `"evidence=INFERRED,OPENMP_REF,PROBE_TRACE,"` | MISSING: send log text (trace only, with 45528) |
| 45532 | `"STATIC_037:trailer_id,TODO_VERIFY",` | MISSING: send log text (trace only, with 45528) |
| 45533 | `(long)send_count, (unsigned)vehicle_id, (unsigned long)interval_ms, (double)sync.position[` | MISSING: send log text (trace only, with 45528) |
| 45534 | `(double)sync.position[1], (double)sync.position[2], (double)sync.move_speed[0],` | MISSING: send log text (trace only, with 45528) |
| 45535 | `(double)sync.move_speed[1], (double)sync.move_speed[2], (double)sync.vehicle_health,` | MISSING: send log text (trace only, with 45528) |
| 45536 | `(unsigned)sync.player_health, (unsigned)sync.keys,` | MISSING: send log text (trace only, with 45528) |
| 45537 | `(int)(int16_t)sync.left_right_keys,` | MISSING: send log text (trace only, with 45528) |
| 45538 | `(int)(int16_t)sync.up_down_keys, (unsigned)sync.trailer_id);` | MISSING: send log text (trace only, with 45528) |
| 45539 | `}` | syntax (brace/continuation), no code row |
| 45540 | `} else {` | -> :2347 `else SampOutFail("incar", r_)` |
| 45541 | `LONG failures = InterlockedIncrement(&g_runtime.incar_sync_failures);` | MISSING: incar_sync_failures counter |
| 45542 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: trace |
| 45543 | `runtime_tracef("incar_sync: send failed result=%d failures=%ld id=%u", result, (long)failu` | MISSING: trace |
| 45544 | `(unsigned)vehicle_id);` | MISSING: trace argument (trace only) |
| 45545 | `}` | syntax (brace/continuation), no code row |
| 45546 | `}` | syntax (brace/continuation), no code row |
| 45547 | `}` | syntax (brace/continuation), no code row |
