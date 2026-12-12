# MAP: send_incar_sync_compat (libsamp runtime_bridge.c:45414-45547, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: f8f7d9c32a2ef2916890c3e47ac7906ae599b60a. Nothing here is SAME. Port function: samp_ios_send_incar, samp_net_ios.cpp:2302-2348; caller SampGame.inc:1514-1524.
Patch INCAR_TRAILER_V1 copies 45516-45526 ordering only.
PORT-ONLY: SampSyncBlocked (:2304); `!connected`, `g_step < 3`, `vid` range (:2306); interval crumb (:2311); one-shot crumbs (:2318, :2341-2342); g_outIncar.
INFERRED / TODO_VERIFY marks in libsamp 45510-45514, 45531-45532: copied code carries the marks (trace text only).

| libsamp line | statement | port / status |
|---|---|---|
| 45414 | `static void send_incar_sync_compat(uintptr_t ped) {` | DIFFERENT: port samp_ios_send_incar(vid,q,pos,spd,vhealth,keys,lr,ud) samp_net_ios.cpp:2302 gets values from caller SampGame.inc:1514-1522; libsamp reads them inside. Signature not copied |
| 45415 | `samp_raknet_incar_sync sync;` | NOT CHECKED |
| 45416 | `samp_vehicle_slot_compat *slot = NULL;` | NOT CHECKED |
| 45417 | `uintptr_t vehicle = 0u;` | NOT CHECKED |
| 45418 | `uintptr_t trailer_vehicle = 0u;` | NOT CHECKED |
| 45419 | `uint16_t vehicle_id = 0xFFFFu;` | NOT CHECKED |
| 45420 | `uint16_t trailer_vehicle_id = 0u;` | NOT CHECKED |
| 45421 | `DWORD now = 0u;` | NOT CHECKED |
| 45422 | `DWORD last = 0u;` | NOT CHECKED |
| 45423 | `DWORD interval_ms = 0u;` | NOT CHECKED |
| 45424 | `float fallback_angle_rad = 0.0f;` | NOT CHECKED |
| 45425 | `float vehicle_health = 1000.0f;` | NOT CHECKED |
| 45426 | `float player_health = 100.0f;` | NOT CHECKED |
| 45427 | `float player_armour = 0.0f;` | NOT CHECKED |
| 45428 | `float speed_sq = 0.0f;` | NOT CHECKED |
| 45429 | `int result = 0;` | NOT CHECKED |
| 45430 | `LONG send_count = 0;` | NOT CHECKED |
| 45432 | `if (ped == 0u \|\| g_runtime.net_mgr.raknet_client == NULL \|\|` | DIFFERENT: port gate is `!g_c || g_step < 3 || !samp_raknet_client_is_connected(g_c) || vid < 0 || vid >= 2000` (samp_net_ios.cpp:2306) plus SampSyncBlocked (:2304). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP rows 45660-45662); left uncopied |
| 45433 | `InterlockedCompareExchange(&g_runtime.mp_session_spawn_finalized, 0, 0) == 0) {` | DIFFERENT: port gate is `!g_c || g_step < 3 || !samp_raknet_client_is_connected(g_c) || vid < 0 || vid >= 2000` (samp_net_ios.cpp:2306) plus SampSyncBlocked (:2304). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP rows 45660-45662); left uncopied |
| 45434 | `return;` | `return;` on gate: port :2306 return |
| 45435 | `}` | NOT CHECKED |
| 45436 | `if (!gta_ped_read_vehicle_compat(ped, &vehicle) \|\| !vehicle_compat_is_local_driver(vehic` | DIFFERENT: libsamp = ped state flag 0x100 + ped+vehicle ptr (39619-39650) and vehicle driver field via vehicle_compat_is_local_driver (11100-11108). Port caller SampGame.inc:1514 `cv->pDriver == me`. Equivalence NOT SHOWN; left uncopied |
| 45437 | `return;` | NOT CHECKED |
| 45438 | `}` | NOT CHECKED |
| 45439 | `if (!vehicle_compat_find_id_from_gta_ptr(vehicle, &vehicle_id) \|\| !vehicle_compat_id_val` | DIFFERENT: libsamp looks up the id from the GTA pointer and validates it; port takes `vid` from the caller and checks 0..1999 at :2306. Lookup helpers not opened: NOT CHECKED |
| 45440 | `LONG failures = InterlockedIncrement(&g_runtime.incar_sync_failures);` | MISSING: incar_sync_failures counter (crumb/trace only, no wire effect) |
| 45441 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: failure trace (crumb/trace only) |
| 45442 | `runtime_tracef("incar_sync: skip failures=%ld vehicle=0x%08lx reason=vehicle_id_lookup", (` | MISSING: failure trace (crumb/trace only) |
| 45443 | `(unsigned long)vehicle);` | NOT CHECKED |
| 45444 | `}` | NOT CHECKED |
| 45445 | `return;` | NOT CHECKED |
| 45446 | `}` | NOT CHECKED |
| 45448 | `now = GetTickCount();` | -> samp_net_ios.cpp:2307 `double t = Now();` DIFFERENT type: libsamp DWORD GetTickCount, port double |
| 45449 | `last = g_runtime.incar_sync_last_tick;` | DIFFERENT: libsamp reads g_runtime.incar_sync_last_tick; port function-static double `last` (:2305) |
| 45450 | `interval_ms = local_sync_interval_ms_compat(SAMP_SYNC_RATE_INCAR_INDEX, SAMP_INCAR_SYNC_FA` | -> :2308-2310 index 2 (SAMP_SYNC_RATE_INCAR_INDEX 2u, 475), fallback 250 (480), range 10..1000 (477-478, 43400-43417) all match. DIFFERENT: double ms; init_send_rates array-bound test (43403) has no port line |
| 45451 | `if (last != 0u && (DWORD)(now - last) < interval_ms) {` | -> :2312. DIFFERENT: double seconds*1000 vs DWORD wrap subtraction; not shown equivalent |
| 45452 | `return;` | NOT CHECKED |
| 45453 | `}` | NOT CHECKED |
| 45454 | `g_runtime.incar_sync_last_tick = now;` | -> :2313 `last = t;` same position (before position read). DIFFERENT storage (function static) |
| 45456 | `memset(&sync, 0, sizeof(sync));` | -> :2322 `memset(&o, 0, sizeof(o));` (port runs it after the position check, libsamp before; no field is read between) |
| 45457 | `sync.vehicle_id = vehicle_id;` | -> :2323 `o.vehicle_id = (uint16_t)vid;` |
| 45458 | `sync.keys = local_incar_keys_from_input_compat();` | DIFFERENT: libsamp local_incar_keys_from_input_compat (not opened); port keys built in caller SampGame.inc:1507-1512 (accel 8, brake 32, handbrake 128 ...). NOT CHECKED |
| 45459 | `local_incar_analogs_from_input_compat(&sync.left_right_keys, &sync.up_down_keys);` | DIFFERENT: port passes lr = pad->NewState.LeftStickX, ud = 0 (SampGame.inc:1522). libsamp local_incar_analogs_from_input_compat not opened: NOT CHECKED |
| 45460 | `slot = &g_runtime.vehicle_slots[vehicle_id];` | MISSING: slot pointer; port reads g_veh[vid] per field (:2336,:2340) |
| 45461 | `fallback_angle_rad = slot->rotation * SAMP_DEG_TO_RAD;` | MISSING: fallback_angle_rad (arg of 45481); port quaternion comes from SampVehGetQuat (SampGame.inc:421) |
| 45463 | `if (!gta_entity_read_position_compat(vehicle, &sync.position[0], &sync.position[1], &sync.` | DIFFERENT: libsamp reads position with gta_entity_read_position_compat (not opened); port receives `pos` from caller (`cv->GetPosition()`, SampGame.inc:1518) |
| 45464 | `!valid_world_position_compat(sync.position[0], sync.position[1], sync.position[2])) {` | -> :2315-2316 inline bounds expression (same constants -20000/20000, -1000/200000, isfinite). valid_world_position_compat (40213) not re-opened this session: NOT CHECKED |
| 45465 | `LONG failures = InterlockedIncrement(&g_runtime.incar_sync_failures);` | MISSING: incar_sync_failures counter |
| 45466 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: trace |
| 45467 | `runtime_tracef("incar_sync: skip failures=%ld id=%u vehicle=0x%08lx reason=position", (lon` | MISSING: trace |
| 45468 | `(unsigned)vehicle_id, (unsigned long)vehicle);` | NOT CHECKED |
| 45469 | `}` | NOT CHECKED |
| 45470 | `return;` | -> :2319 `return;` (port logs one-shot crumb :2318, PORT-ONLY) |
| 45471 | `}` | NOT CHECKED |
| 45473 | `(void)gta_entity_read_move_speed_compat(vehicle, sync.move_speed);` | DIFFERENT: libsamp gta_entity_read_move_speed_compat (not opened); port memcpy of caller `spd` = cv->m_vecMoveSpeed (:2329) |
| 45474 | `speed_sq = sync.move_speed[0] * sync.move_speed[0] + sync.move_speed[1] * sync.move_speed[` | -> :2331 same sum of squares, same order |
| 45475 | `sync.move_speed[2] * sync.move_speed[2];` | NOT CHECKED |
| 45476 | `if (!isfinite(speed_sq) \|\| speed_sq > 10000.0f) {` | -> :2332 `!isfinite(sq) || sq > 10000.0f` |
| 45477 | `sync.move_speed[0] = 0.0f;` | -> :2332 speed x zeroed |
| 45478 | `sync.move_speed[1] = 0.0f;` | -> :2332 speed y zeroed |
| 45479 | `sync.move_speed[2] = 0.0f;` | -> :2332 speed z zeroed |
| 45480 | `}` | NOT CHECKED |
| 45481 | `(void)gta_entity_read_yaw_quaternion_compat(vehicle, sync.quaternion, fallback_angle_rad);` | DIFFERENT: libsamp gta_entity_read_yaw_quaternion_compat(vehicle, q, fallback_angle_rad) (not opened); port memcpy of caller q from SampVehGetQuat (SampGame.inc:421-455, own matrix to quaternion). Equivalence NOT SHOWN |
| 45483 | `if (!vehicle_compat_read_live_health(vehicle, &vehicle_health) \|\|` | DIFFERENT: libsamp reads live health at SAMP_VEHICLE_OFFSET_HEALTH (9701-9703); port uses caller `vhealth` = cv->m_nHealth. Plausibility test matches: finite && 0..10000 (9348-9350) -> :2336 |
| 45484 | `!vehicle_compat_health_plausible(vehicle_health)) {` | NOT CHECKED |
| 45485 | `vehicle_health = slot->health;` | -> :2336 fallback source `g_veh[vid].health` vs slot->health; writers of both NOT CHECKED |
| 45486 | `}` | NOT CHECKED |
| 45487 | `if (!vehicle_compat_health_plausible(vehicle_health)) {` | -> :2337 fallback 1000.0f |
| 45488 | `vehicle_health = 1000.0f;` | -> :2337 |
| 45489 | `}` | NOT CHECKED |
| 45490 | `sync.vehicle_health = vehicle_health;` | -> :2338 `o.vehicle_health = vh;` |
| 45492 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(player_` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_HEALTH at send time; port uses g_lsHealth set per frame at SampGame.inc:2075 via SampPercentByte(me->m_nHealth,100) (SampPercentByte not opened vs 42876-42887: NOT CHECKED) |
| 45493 | `memcpy(&player_health, (const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(player_health)` | NOT CHECKED |
| 45494 | `}` | NOT CHECKED |
| 45495 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_ARMOUR), sizeof(player_` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_ARMOUR at send time; port g_lsArmour set at SampGame.inc:2075 |
| 45496 | `memcpy(&player_armour, (const void *)(ped + SAMP_PED_OFFSET_ARMOUR), sizeof(player_armour)` | NOT CHECKED |
| 45497 | `}` | NOT CHECKED |
| 45498 | `sync.player_health = byte_from_percent_float_compat(player_health, 100u);` | -> :2343 `o.player_health = (uint8_t)g_lsHealth;` byte_from_percent_float_compat (42876-42887) vs SampPercentByte NOT CHECKED |
| 45499 | `sync.player_armour = byte_from_percent_float_compat(player_armour, 0u);` | -> :2344 `o.player_armour = (uint8_t)g_lsArmour;` same open item |
| 45500 | `sync.additional_key_weapon = (uint8_t)(g_runtime.raknet_player_armed_weapon & 0x3Fu);` | -> :2339 `additional_key_weapon = (g_snap ? g_snap->player_armed_weapon : 0) & 0x3F`. DIFFERENT: g_snap null gives 0; g_runtime.raknet_player_armed_weapon vs snapshot field equivalence NOT CHECKED |
| 45501 | `sync.siren = slot->siren != 0u ? 1u : 0u;` | -> :2340 `o.siren = g_veh[vid].siren != 0 ? 1u : 0u;` slot->siren writers vs g_veh siren writers NOT CHECKED |
| 45502 | `sync.landing_gear = 0u;` | -> :2322 (zero by memset) |
| 45503 | `sync.trailer_id = 0u;` | -> :2322 (zero by memset) |
| 45504 | `if (vehicle_compat_resolve_attached_trailer(` | DIFFERENT: libsamp vehicle_compat_resolve_attached_trailer(vehicle_id,...) (not opened); port SampGame.inc:1519 `samp_ios_trailer_of(vid)` (samp_net_ios.cpp:2268, not opened) and `g_sampVeh[tt]` check. NOT CHECKED |
| 45505 | `vehicle_id, &trailer_vehicle_id, &trailer_vehicle)) {` | NOT CHECKED |
| 45506 | `sync.trailer_id = trailer_vehicle_id;` | -> :2345 `o.trailer_id = (uint16_t)g_trailerId;` (set by samp_ios_set_trailer :2274 before send) |
| 45507 | `}` | NOT CHECKED |
| 45508 | `sync.hydra_thrust_angle = 0u;` | -> :2322 (zero by memset) |
| 45515 | `result = samp_raknet_client_send_incar_sync(g_runtime.net_mgr.raknet_client, &sync);` | -> :2347 `samp_raknet_client_send_incar_sync(g_c, &o)` |
| 45516 | `if (result == 0) {` | -> :2347 `if (r_ == 0)` |
| 45517 | `send_count = InterlockedIncrement(&g_runtime.incar_sync_send_count);` | -> :2347 `g_outIncar++` DIFFERENT: port counter g_outIncar, not incar_sync_send_count; counter only |
| 45518 | `if (sync.trailer_id != 0u && trailer_vehicle != 0u) {` | DIFFERENT (patch INCAR_TRAILER_V1): libsamp trailer sync only after result == 0 and trailer_id != 0 && trailer_vehicle != 0. Port arms `g_trailerDue = g_trailerId` at :2346 BEFORE the send, whatever the result; caller sends via samp_ios_trailer_due (SampGame.inc:1523). Patch moves the assignment into the result == 0 branch. `trailer_vehicle != 0` has no port line (g_trailerId != 0 only): NOT SHOWN |
| 45524 | `send_trailer_sync_compat(` | -> caller SampGame.inc:1523-1524 samp_ios_trailer_due() then trailer send. send_trailer_sync_compat (not opened) vs port trailer send at samp_net_ios.cpp:2276-2300 NOT CHECKED. `now` argument has no port counterpart |
| 45525 | `sync.trailer_id, trailer_vehicle, now);` | NOT CHECKED |
| 45526 | `}` | NOT CHECKED |
| 45527 | `if (InterlockedCompareExchange(&g_runtime.incar_sync_logged, 1, 0) == 0 \|\| (send_count %` | MISSING: send log (crumb only) |
| 45528 | `runtime_tracef(` | NOT CHECKED |
| 45529 | `"incar_sync: send #%ld id=%u interval_ms=%lu pos=(%.3f,%.3f,%.3f) speed=(%.3f,%.3f,%.3f) "` | NOT CHECKED |
| 45530 | `"vhealth=%.3f phealth=%u keys=0x%04x lr=%d ud=%d trailer=%u "` | NOT CHECKED |
| 45531 | `"evidence=INFERRED,OPENMP_REF,PROBE_TRACE,"` | NOT CHECKED |
| 45532 | `"STATIC_037:trailer_id,TODO_VERIFY",` | NOT CHECKED |
| 45533 | `(long)send_count, (unsigned)vehicle_id, (unsigned long)interval_ms, (double)sync.position[` | NOT CHECKED |
| 45534 | `(double)sync.position[1], (double)sync.position[2], (double)sync.move_speed[0],` | NOT CHECKED |
| 45535 | `(double)sync.move_speed[1], (double)sync.move_speed[2], (double)sync.vehicle_health,` | NOT CHECKED |
| 45536 | `(unsigned)sync.player_health, (unsigned)sync.keys,` | NOT CHECKED |
| 45537 | `(int)(int16_t)sync.left_right_keys,` | NOT CHECKED |
| 45538 | `(int)(int16_t)sync.up_down_keys, (unsigned)sync.trailer_id);` | NOT CHECKED |
| 45539 | `}` | NOT CHECKED |
| 45540 | `} else {` | -> :2347 `else SampOutFail("incar", r_)` |
| 45541 | `LONG failures = InterlockedIncrement(&g_runtime.incar_sync_failures);` | MISSING: incar_sync_failures counter |
| 45542 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: trace |
| 45543 | `runtime_tracef("incar_sync: send failed result=%d failures=%ld id=%u", result, (long)failu` | MISSING: trace |
| 45544 | `(unsigned)vehicle_id);` | NOT CHECKED |
| 45545 | `}` | NOT CHECKED |
| 45546 | `}` | NOT CHECKED |
| 45547 | `}` | NOT CHECKED |
