# MAP: send_unoccupied_sync_compat (libsamp runtime_bridge.c:45167-45285, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: 355cacc. Nothing here is SAME. Port function: samp_ios_send_unoccupied, samp_net_ios.cpp:2389-2422; caller SampUnoccupied, SampGame.inc:1410-1437 (called after samp_ios_send_passenger, :1546, same order as libsamp dispatcher 46678-46679).
Earlier patches UNOCC_V1/V2/V3 are already in the port (train check, seat bound removed); they are re-mapped here row by row.
Patch UNOCC_V4 copies 45254-45283 result handling only.
PORT-ONLY: SampSyncBlocked (:2392); `!connected`, `g_step < 3`, `vid` range (:2393); one-shot crumb :2421; the 0..999 g_sampPed scan in SampGame.inc:1420 is a port stand-in for the remote-slot test.
INFERRED / TODO_VERIFY marks in libsamp 45245-45253 (STATIC_037 + INFERRED + TODO_VERIFY: nearest-player-within-90-units arbitration deliberately omitted, cadence INFERRED): EXISTS, NO HIGHER VERSION: nearest-player arbitration. Marks reported, copied code unchanged.

| libsamp line | statement | port / status |
|---|---|---|
| 45167 | `static void send_unoccupied_sync_compat(uintptr_t ped) {` | DIFFERENT: port samp_ios_send_unoccupied(vid,seat,roll,rot,pos,spd,turn,health) samp_net_ios.cpp:2389 gets values from SampUnoccupied (SampGame.inc:1410-1437); libsamp reads them inside. Signature not copied |
| 45168 | `samp_raknet_unoccupied_sync sync;` | NOT CHECKED |
| 45169 | `samp_vehicle_slot_compat *slot = NULL;` | NOT CHECKED |
| 45170 | `uintptr_t vehicle = 0u;` | NOT CHECKED |
| 45171 | `uint16_t vehicle_id = 0xFFFFu;` | NOT CHECKED |
| 45172 | `uint8_t seat_id = 0u;` | NOT CHECKED |
| 45173 | `uint32_t driver32 = 0u;` | NOT CHECKED |
| 45174 | `DWORD now = 0u;` | NOT CHECKED |
| 45175 | `DWORD interval_ms = 0u;` | NOT CHECKED |
| 45176 | `float move_length_sq = 0.0f;` | NOT CHECKED |
| 45177 | `float turn_length_sq = 0.0f;` | NOT CHECKED |
| 45178 | `float vehicle_health = 1000.0f;` | NOT CHECKED |
| 45179 | `int result = 0;` | NOT CHECKED |
| 45180 | `LONG send_count = 0;` | NOT CHECKED |
| 45182 | `if (ped < 0x10000u \|\| g_runtime.net_mgr.raknet_client == NULL \|\|` | DIFFERENT: port gate = SampSyncBlocked (:2392) + `!g_c || g_step < 3 || !connected || vid < 0 || vid >= 2000` (:2393). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP). Left uncopied |
| 45183 | `InterlockedCompareExchange(` | DIFFERENT: port gate = SampSyncBlocked (:2392) + `!g_c || g_step < 3 || !connected || vid < 0 || vid >= 2000` (:2393). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP). Left uncopied |
| 45184 | `&g_runtime.mp_session_spawn_finalized, 0, 0) == 0 \|\|` | DIFFERENT: port gate = SampSyncBlocked (:2392) + `!g_c || g_step < 3 || !connected || vid < 0 || vid >= 2000` (:2393). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP). Left uncopied |
| 45185 | `!gta_ped_read_vehicle_compat(ped, &vehicle) \|\|` | DIFFERENT: libsamp reads ped state flag + vehicle pointer; port caller SampLocalSend (SampGame.inc) passes `cv`. NOT CHECKED |
| 45186 | `!vehicle_compat_local_is_first_player_passenger(` | -> SampGame.inc:1414-1426 SampUnoccupied seat loop. Same shape as 44880-44910: scan 8 passenger slots (SAMP_VEHICLE_PASSENGER_COUNT 8u), skip non-network occupants, first network occupant == local ped gives seat i + 1 else no send. Network test: libsamp ped_is_network_player_compat (44851-44876: range, == local, active+spawned remote slot ped, ped type == 0) vs port `o == me`, g_sampPed[0..999] match, `m_nPedType == 0` (:1419-1421). Remote-slot test compares ped pointers without the active/spawned flags: DIFFERENT, NOT CHECKED. Pointer-range test (vehicle < 0x10000 / >= 0x80000000) has no port line. Local-driver exclusion 44889: port gets it from the caller branch (:1536) |
| 45187 | `vehicle, ped, &seat_id) \|\|` | NOT CHECKED |
| 45188 | `!vehicle_compat_find_id_from_gta_ptr(vehicle, &vehicle_id) \|\|` | DIFFERENT: libsamp vehicle id lookup + validity; port takes `vid` from the caller and checks 0..1999 (:2393). NOT CHECKED |
| 45189 | `!vehicle_compat_id_valid(vehicle_id) \|\|` | NOT CHECKED |
| 45190 | `!vehicle_compat_read_u32(` | DIFFERENT: libsamp reads driver field at SAMP_VEHICLE_OFFSET_DRIVER and requires 0; port SampGame.inc:1412 `v->pDriver != NULL` returns. Offset vs CVehicle::pDriver equivalence NOT SHOWN |
| 45191 | `vehicle, SAMP_VEHICLE_OFFSET_DRIVER, &driver32) \|\|` | NOT CHECKED |
| 45192 | `driver32 != 0u) {` | -> SampGame.inc:1412 `return;` |
| 45193 | `return;` | NOT CHECKED |
| 45194 | `}` | NOT CHECKED |
| 45195 | `slot = &g_runtime.vehicle_slots[vehicle_id];` | MISSING: slot pointer; port reads g_veh[vid] per field (:2395, :2403) |
| 45196 | `if (vehicle_compat_is_train_model(slot->model)) {` | -> :2395 `{ int m = g_veh[vid].model; if (m == 538 || m == 537 || m == 570 || m == 569 || m == 449) return; }`; constants match 9333-9335 and 1075-1079 (SAMP_VEHICLE_COMPAT_TRAIN_*). g_veh[vid].model writers vs slot->model writers NOT CHECKED |
| 45197 | `return;` | NOT CHECKED |
| 45198 | `}` | -> :2395 return |
| 45200 | `memset(&sync, 0, sizeof(sync));` | -> :2411 `memset(&o, 0, sizeof(o));` (port runs it later, after the interval check; no field is read in between) |
| 45201 | `sync.vehicle_id = vehicle_id;` | -> :2412 `o.vehicle_id = (uint16_t)vid;` |
| 45202 | `sync.seat_id = seat_id;` | -> :2413 `o.seat_id = (uint8_t)seat;` seat = i + 1 for i in 0..7 (SampGame.inc:1423) |
| 45203 | `if (!gta_entity_read_unoccupied_axes_compat(` | -> :2414-2415 `memcpy(o.roll, roll, 12); memcpy(o.rotation, rot, 12);` DIFFERENT source: libsamp reads the matrix at SAMP_MATRIX_OFFSET_RIGHT / SAMP_MATRIX_OFFSET_FORWARD_AXIS (40173-40212); port passes cv->GetMatrix().GetRight() / GetForward() (SampGame.inc:1427-1432). Finite test on all 6 components (40205-40209) -> :2396-2397 |
| 45204 | `vehicle, sync.roll, sync.rotation) \|\|` | NOT CHECKED |
| 45205 | `!gta_entity_read_position_compat(` | DIFFERENT: libsamp gta_entity_read_position_compat (not opened); port pos = v->GetPosition() (SampGame.inc:1430). NOT CHECKED |
| 45206 | `vehicle, &sync.position[0], &sync.position[1],` | NOT CHECKED |
| 45207 | `&sync.position[2]) \|\|` | NOT CHECKED |
| 45208 | `!valid_world_position_compat(` | -> :2396-2398 pos finite + bounds -20000/20000, -1000/200000; valid_world_position_compat (40213) not re-opened: NOT CHECKED |
| 45209 | `sync.position[0], sync.position[1], sync.position[2]) \|\|` | NOT CHECKED |
| 45210 | `!gta_entity_read_move_speed_compat(vehicle, sync.move_speed) \|\|` | -> :2397 finite test on spd (40136-40148 returns 0 on non-finite). DIFFERENT source: caller passes v->m_vecMoveSpeed, libsamp reads entity+SAMP_ENTITY_OFFSET_MOVE_SPEED |
| 45211 | `!gta_entity_read_turn_speed_compat(vehicle, sync.turn_speed)) {` | -> :2397 finite test on turn (40152-40170). DIFFERENT source: v->m_vecTurnSpeed vs entity+SAMP_ENTITY_OFFSET_TURN_SPEED |
| 45212 | `InterlockedIncrement(&g_runtime.unoccupied_sync_failures);` | MISSING: unoccupied_sync_failures counter (no wire effect) |
| 45213 | `return;` | -> :2397/:2398 `return;` |
| 45214 | `}` | NOT CHECKED |
| 45215 | `move_length_sq =` | -> :2399 `float mv = spd[0]*spd[0] + spd[1]*spd[1] + spd[2]*spd[2];` same order |
| 45216 | `sync.move_speed[0] * sync.move_speed[0] +` | NOT CHECKED |
| 45217 | `sync.move_speed[1] * sync.move_speed[1] +` | NOT CHECKED |
| 45218 | `sync.move_speed[2] * sync.move_speed[2];` | NOT CHECKED |
| 45219 | `turn_length_sq =` | -> :2400 turn sum of squares, same order |
| 45220 | `sync.turn_speed[0] * sync.turn_speed[0] +` | NOT CHECKED |
| 45221 | `sync.turn_speed[1] * sync.turn_speed[1] +` | NOT CHECKED |
| 45222 | `sync.turn_speed[2] * sync.turn_speed[2];` | NOT CHECKED |
| 45223 | `if (!isfinite(move_length_sq) \|\| !isfinite(turn_length_sq) \|\|` | -> :2401 `!isfinite(mv) || !isfinite(tn) || (mv <= 0.000001f && tn <= 0.000001f)` same constants |
| 45224 | `(move_length_sq <= 0.000001f && turn_length_sq <= 0.000001f)) {` | NOT CHECKED |
| 45225 | `return;` | -> :2401 return |
| 45226 | `}` | NOT CHECKED |
| 45227 | `if (!vehicle_compat_read_live_health(vehicle, &vehicle_health) \|\|` | DIFFERENT: libsamp live health via vehicle_compat_read_live_health (9701); port caller passes v->m_nHealth. Plausibility test matches finite && 0..10000 (9348-9350) -> :2403 |
| 45228 | `!vehicle_compat_health_plausible(vehicle_health)) {` | NOT CHECKED |
| 45229 | `vehicle_health = slot->health;` | -> :2403 fallback g_veh[vid].health vs slot->health; writers NOT CHECKED |
| 45230 | `}` | NOT CHECKED |
| 45231 | `if (!vehicle_compat_health_plausible(vehicle_health)) {` | -> :2404 fallback 1000.0f |
| 45232 | `vehicle_health = 1000.0f;` | -> :2404 |
| 45233 | `}` | NOT CHECKED |
| 45234 | `sync.vehicle_health = vehicle_health;` | -> :2419 `o.vehicle_health = vh;` |
| 45236 | `now = GetTickCount();` | -> :2405 `double t = Now();` DIFFERENT type |
| 45237 | `interval_ms = local_sync_interval_ms_compat(` | -> :2406-2407 index 2, fallback 250, range 10..1000 match; DIFFERENT: double; array-bound test (43403) has no port line |
| 45238 | `SAMP_SYNC_RATE_INCAR_INDEX, SAMP_INCAR_SYNC_FALLBACK_INTERVAL_MS);` | NOT CHECKED |
| 45239 | `if (g_runtime.unoccupied_sync_last_tick != 0u &&` | -> :2408 `if (last != 0 && (t - last) * 1000.0 < ms) return;` DIFFERENT: double vs DWORD wrap; static `last` vs unoccupied_sync_last_tick |
| 45240 | `(DWORD)(now - g_runtime.unoccupied_sync_last_tick) < interval_ms) {` | NOT CHECKED |
| 45241 | `return;` | -> :2408 return |
| 45242 | `}` | NOT CHECKED |
| 45243 | `g_runtime.unoccupied_sync_last_tick = now;` | -> :2409 `last = t;` same position (after health, before send) |
| 45254 | `result = samp_raknet_client_send_unoccupied_sync(` | patch UNOCC_V4: -> :2420 send; result now kept in r_ (port ignored the result) |
| 45255 | `g_runtime.net_mgr.raknet_client, &sync);` | NOT CHECKED |
| 45256 | `if (result == 0) {` | patch UNOCC_V4: -> `if (r_ == 0)` (:2421); existing port crumb `unoccupied_sync: sending` kept (PORT-ONLY, at the success branch) |
| 45257 | `send_count =` | MISSING: unoccupied_sync_send_count (counter only) |
| 45258 | `InterlockedIncrement(&g_runtime.unoccupied_sync_send_count);` | NOT CHECKED |
| 45259 | `if (InterlockedCompareExchange(` | NOT CHECKED |
| 45260 | `&g_runtime.unoccupied_sync_logged, 1, 0) == 0 \|\|` | NOT CHECKED |
| 45261 | `(send_count % 20) == 0) {` | NOT CHECKED |
| 45262 | `runtime_tracef(` | NOT CHECKED |
| 45263 | `"unoccupied_sync: send #%ld vehicle=%u seat=%u interval_ms=%lu "` | NOT CHECKED |
| 45264 | `"pos=(%.3f,%.3f,%.3f) speed=(%.3f,%.3f,%.3f) health=%.3f "` | NOT CHECKED |
| 45265 | `"authority=first_local_player_passenger "` | NOT CHECKED |
| 45266 | `"evidence=STATIC_037:samp.dll+0x6E00,+0x4D30,"` | NOT CHECKED |
| 45267 | `"INFERRED:cadence,TODO_VERIFY:nearest_arbitration",` | NOT CHECKED |
| 45268 | `(long)send_count, (unsigned)vehicle_id, (unsigned)seat_id,` | NOT CHECKED |
| 45269 | `(unsigned long)interval_ms, (double)sync.position[0],` | NOT CHECKED |
| 45270 | `(double)sync.position[1], (double)sync.position[2],` | NOT CHECKED |
| 45271 | `(double)sync.move_speed[0], (double)sync.move_speed[1],` | NOT CHECKED |
| 45272 | `(double)sync.move_speed[2], (double)sync.vehicle_health);` | NOT CHECKED |
| 45273 | `}` | NOT CHECKED |
| 45274 | `} else {` | patch UNOCC_V4: -> `else SampOutFail("unoccupied", r_)`; the port's shared failure crumb replaces libsamp's failure trace |
| 45275 | `LONG failures =` | MISSING: unoccupied_sync_failures counter (SampOutFail counts g_outFail for all senders) |
| 45276 | `InterlockedIncrement(&g_runtime.unoccupied_sync_failures);` | NOT CHECKED |
| 45277 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: libsamp 3-then-every-20 trace gate; SampOutFail uses 20-then-every-100 over all senders. DIFFERENT, trace only |
| 45278 | `runtime_tracef(` | NOT CHECKED |
| 45279 | `"unoccupied_sync: send failed result=%d failures=%ld "` | NOT CHECKED |
| 45280 | `"vehicle=%u seat=%u",` | NOT CHECKED |
| 45281 | `result, (long)failures, (unsigned)vehicle_id,` | NOT CHECKED |
| 45282 | `(unsigned)seat_id);` | NOT CHECKED |
| 45283 | `}` | NOT CHECKED |
| 45284 | `}` | NOT CHECKED |
| 45285 | `}` | NOT CHECKED |
