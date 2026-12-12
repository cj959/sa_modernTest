# MAP: send_passenger_sync_compat (libsamp runtime_bridge.c:45055-45165, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: bf5c8ad7fc904a08d27ccf668863971f8c9cf3d5. Nothing here is SAME. Port function: samp_ios_send_passenger, samp_net_ios.cpp:2351-2384; caller SampGame.inc:1536-1548.
Patches: PASS_UNCH_V1 (45136-45142, 45157 ordering) and PASS_SEAT_V1 (removes port-only `seat < 1 || seat > 7`; libsamp seats are 1..8, 44835-44845; `seat < 1` cannot occur because the caller requires seat > 0, SampGame.inc:1541).
PORT-ONLY: SampSyncBlocked (:2353); `!connected`, `g_step < 3`, `vid` range (:2355); crumb (:2381); g_outPass; `seat 7` bound (removed by PASS_SEAT_V1).
INFERRED / TODO_VERIFY marks: none on the copied statements (45093-45097 and 45124-45128 are STATIC_037).

| libsamp line | statement | port / status |
|---|---|---|
| 45055 | `static void send_passenger_sync_compat(uintptr_t ped) {` | DIFFERENT: port samp_ios_send_passenger(vid,seat,pos,keys,lr,ud) samp_net_ios.cpp:2351 gets values from caller SampGame.inc:1538-1545; libsamp reads them inside. Signature not copied |
| 45056 | `samp_raknet_passenger_sync sync;` | NOT CHECKED |
| 45057 | `uintptr_t vehicle = 0u;` | NOT CHECKED |
| 45058 | `uint16_t vehicle_id = 0xFFFFu;` | NOT CHECKED |
| 45059 | `uint8_t seat_id = 0u;` | NOT CHECKED |
| 45060 | `float health = 100.0f;` | NOT CHECKED |
| 45061 | `float armour = 0.0f;` | NOT CHECKED |
| 45062 | `DWORD now = 0u;` | NOT CHECKED |
| 45063 | `DWORD interval_ms = 0u;` | NOT CHECKED |
| 45064 | `int result = 0;` | NOT CHECKED |
| 45065 | `LONG send_count = 0;` | NOT CHECKED |
| 45067 | `if (ped < 0x10000u \|\| g_runtime.net_mgr.raknet_client == NULL \|\|` | DIFFERENT: port gate = SampSyncBlocked (:2353) + `!g_c || g_step < 3 || !connected || vid < 0 || vid >= 2000 || seat < 1 || seat > 7` (:2355). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP). Left uncopied |
| 45068 | `InterlockedCompareExchange(` | DIFFERENT: port gate = SampSyncBlocked (:2353) + `!g_c || g_step < 3 || !connected || vid < 0 || vid >= 2000 || seat < 1 || seat > 7` (:2355). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP). Left uncopied |
| 45069 | `&g_runtime.mp_session_spawn_finalized, 0, 0) == 0 \|\|` | DIFFERENT: port gate = SampSyncBlocked (:2353) + `!g_c || g_step < 3 || !connected || vid < 0 || vid >= 2000 || seat < 1 || seat > 7` (:2355). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP). Left uncopied |
| 45070 | `!gta_ped_read_vehicle_compat(ped, &vehicle) \|\|` | DIFFERENT: libsamp reads ped state flag + vehicle pointer (39619-39650, 45070). Port caller uses `cv` from the ped's vehicle in SampGame.inc; equivalence NOT SHOWN |
| 45071 | `!vehicle_compat_local_passenger_seat(vehicle, ped, &seat_id)) {` | DIFFERENT: libsamp 44823-44849 = not local driver, then scan SAMP_VEHICLE_PASSENGER_COUNT (8u, line 560) slots at SAMP_VEHICLE_OFFSET_PASSENGERS, seat = i + 1 (1..8). Port SampGame.inc:1539-1540 scans cv->pPassengers[0..MAX_PASSENGERS-1] (MAX_PASSENGERS 8, src/Game/Vehicles/Vehicle.h:139), seat = k + 1, reached only on the not-driver branch (:1536). Offsets and driver test not compared: NOT CHECKED |
| 45072 | `g_runtime.passenger_sync_last_valid = 0u;` | DIFFERENT, NOT COPIED: `passenger_sync_last_valid = 0` on every gate failure. Port keeps `prevOk` as a function-static (:2378) that is only touched when called, so it is never cleared when the player stops being a passenger. Clearing it needs the static moved (rule 9/10); listed, not patched |
| 45073 | `return;` | -> :2355 `return;` |
| 45074 | `}` | NOT CHECKED |
| 45075 | `if (!vehicle_compat_find_id_from_gta_ptr(vehicle, &vehicle_id) \|\|` | DIFFERENT: libsamp looks up the id from the GTA pointer and validates; port takes `vid` from caller and checks 0..1999 at :2355. NOT CHECKED |
| 45076 | `!vehicle_compat_id_valid(vehicle_id)) {` | NOT CHECKED |
| 45077 | `InterlockedIncrement(&g_runtime.passenger_sync_failures);` | MISSING: passenger_sync_failures counter (no wire effect) |
| 45078 | `return;` | NOT CHECKED |
| 45079 | `}` | NOT CHECKED |
| 45081 | `now = GetTickCount();` | -> :2356 `double t = Now();` DIFFERENT type (DWORD vs double) |
| 45082 | `interval_ms = local_sync_interval_ms_compat(` | -> :2358-2359 index 2 (SAMP_SYNC_RATE_INCAR_INDEX), fallback 250, range 10..1000 match. DIFFERENT: double ms; array-bound test (43403) has no port line |
| 45083 | `SAMP_SYNC_RATE_INCAR_INDEX, SAMP_INCAR_SYNC_FALLBACK_INTERVAL_MS);` | NOT CHECKED |
| 45084 | `if (g_runtime.passenger_sync_poll_last_tick != 0u &&` | -> :2360 `if (last != 0 && (t - last) * 1000.0 < ms) return;` DIFFERENT: double vs DWORD wrap; storage = function static `last` vs passenger_sync_poll_last_tick |
| 45085 | `(DWORD)(now - g_runtime.passenger_sync_poll_last_tick) < interval_ms) {` | NOT CHECKED |
| 45086 | `return;` | -> :2360 return |
| 45087 | `}` | NOT CHECKED |
| 45088 | `g_runtime.passenger_sync_poll_last_tick = now;` | -> :2361 `last = t;` same position (before payload build) |
| 45090 | `memset(&sync, 0, sizeof(sync));` | -> :2365 `memset(&o, 0, sizeof(o));` |
| 45091 | `sync.vehicle_id = vehicle_id;` | -> :2366 `o.vehicle_id = (uint16_t)vid;` |
| 45098 | `sync.seat_flags = (uint8_t)(seat_id & 0x3Fu);` | -> :2367 `o.seat_flags = (uint8_t)(seat & 0x3F);` |
| 45099 | `sync.additional_key_weapon =` | -> :2374 `o.additional_key_weapon = (uint8_t)(g_lsWeapon & 0x3F);` DIFFERENT source: local_current_weapon_compat(ped) (not opened) vs g_lsWeapon set per frame at SampGame.inc:2075. NOT CHECKED |
| 45100 | `(uint8_t)(local_current_weapon_compat(ped) & 0x3Fu);` | NOT CHECKED |
| 45101 | `sync.keys = local_incar_keys_from_input_compat();` | -> :2370 `o.keys = (uint16_t)keys;` DIFFERENT: local_incar_keys_from_input_compat (not opened) vs keys built in caller SampGame.inc:1507-1512. NOT CHECKED |
| 45102 | `local_incar_analogs_from_input_compat(` | -> :2368-2369 DIFFERENT: port passes lr = LeftStickX, ud = 0 (SampGame.inc:1545). local_incar_analogs_from_input_compat not opened: NOT CHECKED |
| 45103 | `&sync.left_right_keys, &sync.up_down_keys);` | NOT CHECKED |
| 45104 | `if (memory_is_readable_compat(` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_HEALTH at send time; port g_lsHealth set per frame (SampGame.inc:2075) |
| 45105 | `(const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(health))) {` | NOT CHECKED |
| 45106 | `memcpy(&health, (const void *)(ped + SAMP_PED_OFFSET_HEALTH),` | NOT CHECKED |
| 45107 | `sizeof(health));` | NOT CHECKED |
| 45108 | `}` | NOT CHECKED |
| 45109 | `if (memory_is_readable_compat(` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_ARMOUR at send time; port g_lsArmour set per frame |
| 45110 | `(const void *)(ped + SAMP_PED_OFFSET_ARMOUR), sizeof(armour))) {` | NOT CHECKED |
| 45111 | `memcpy(&armour, (const void *)(ped + SAMP_PED_OFFSET_ARMOUR),` | NOT CHECKED |
| 45112 | `sizeof(armour));` | NOT CHECKED |
| 45113 | `}` | NOT CHECKED |
| 45114 | `sync.health = byte_from_percent_float_compat(health, 100u);` | -> :2372 `o.health = (uint8_t)g_lsHealth;` byte_from_percent_float_compat (42876-42887) vs SampPercentByte NOT CHECKED |
| 45115 | `sync.armour = byte_from_percent_float_compat(armour, 0u);` | -> :2373 `o.armour = (uint8_t)g_lsArmour;` same open item |
| 45116 | `if (!gta_entity_read_position_compat(` | -> :2371 `memcpy(o.position, pos, 12)`. DIFFERENT: libsamp gta_entity_read_position_compat(ped) (not opened); port `pos` = pp from caller (SampGame.inc:1544). NOT CHECKED |
| 45117 | `ped, &sync.position[0], &sync.position[1], &sync.position[2]) \|\|` | NOT CHECKED |
| 45118 | `!valid_world_position_compat(` | -> :2362-2363 inline bounds expression; valid_world_position_compat (40213) not re-opened this session: NOT CHECKED |
| 45119 | `sync.position[0], sync.position[1], sync.position[2])) {` | NOT CHECKED |
| 45120 | `InterlockedIncrement(&g_runtime.passenger_sync_failures);` | MISSING: passenger_sync_failures counter |
| 45121 | `return;` | -> :2363 `return;` |
| 45122 | `}` | NOT CHECKED |
| 45129 | `if (g_runtime.passenger_sync_last_valid != 0u &&` | -> :2379 `prevOk &&` (last_valid) |
| 45130 | `(DWORD)(now - g_runtime.passenger_sync_last_tick) <=` | -> :2379 `(t - prevAt) * 1000.0 <= 500.0` DIFFERENT: double; constant SAMP_PASSENGER_SYNC_UNCHANGED_MAX_MS 500u (483) matches |
| 45131 | `SAMP_PASSENGER_SYNC_UNCHANGED_MAX_MS &&` | NOT CHECKED |
| 45132 | `memcmp(&sync, &g_runtime.passenger_sync_last, sizeof(sync)) == 0) {` | -> :2379 `memcmp(&o, &prev, sizeof(o)) == 0` |
| 45133 | `return;` | -> :2379 `return;` |
| 45134 | `}` | NOT CHECKED |
| 45136 | `result = samp_raknet_client_send_passenger_sync(` | -> :2383 send (patch PASS_UNCH_V1 moves it into the same block as `prev`) |
| 45137 | `g_runtime.net_mgr.raknet_client, &sync);` | NOT CHECKED |
| 45138 | `if (result == 0) {` | -> :2383 `if (r_ == 0)` |
| 45139 | `send_count = InterlockedIncrement(&g_runtime.passenger_sync_send_count);` | -> :2383 `g_outPass++` DIFFERENT: counter g_outPass, not passenger_sync_send_count; counter only |
| 45140 | `g_runtime.passenger_sync_last = sync;` | DIFFERENT (patch PASS_UNCH_V1): libsamp stores last payload only after a successful send. Port :2380 stored it BEFORE the send, whatever the result |
| 45141 | `g_runtime.passenger_sync_last_tick = now;` | DIFFERENT (patch PASS_UNCH_V1): same, `prevAt = t` moved into the success branch |
| 45142 | `g_runtime.passenger_sync_last_valid = 1u;` | DIFFERENT (patch PASS_UNCH_V1): same, `prevOk = 1` moved into the success branch |
| 45143 | `if (InterlockedCompareExchange(` | MISSING: send log (crumb only; port has one-shot crumb :2381 at a different place) |
| 45144 | `&g_runtime.passenger_sync_logged, 1, 0) == 0 \|\|` | NOT CHECKED |
| 45145 | `(send_count % 20) == 0) {` | NOT CHECKED |
| 45146 | `runtime_tracef(` | NOT CHECKED |
| 45147 | `"passenger_sync: send #%ld vehicle=%u seat=%u interval_ms=%lu "` | NOT CHECKED |
| 45148 | `"pos=(%.3f,%.3f,%.3f) health=%u armour=%u weapon=%u "` | NOT CHECKED |
| 45149 | `"keys=0x%04x evidence=STATIC_037:samp.dll+0x5590",` | NOT CHECKED |
| 45150 | `(long)send_count, (unsigned)vehicle_id, (unsigned)seat_id,` | NOT CHECKED |
| 45151 | `(unsigned long)interval_ms, (double)sync.position[0],` | NOT CHECKED |
| 45152 | `(double)sync.position[1], (double)sync.position[2],` | NOT CHECKED |
| 45153 | `(unsigned)sync.health, (unsigned)sync.armour,` | NOT CHECKED |
| 45154 | `(unsigned)(sync.additional_key_weapon & 0x3Fu),` | NOT CHECKED |
| 45155 | `(unsigned)sync.keys);` | NOT CHECKED |
| 45156 | `}` | NOT CHECKED |
| 45157 | `} else {` | -> :2383 `else SampOutFail("passenger", r_)` |
| 45158 | `LONG failures = InterlockedIncrement(&g_runtime.passenger_sync_failures);` | MISSING: passenger_sync_failures counter |
| 45159 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: trace |
| 45160 | `runtime_tracef(` | MISSING: trace |
| 45161 | `"passenger_sync: send failed result=%d failures=%ld vehicle=%u",` | NOT CHECKED |
| 45162 | `result, (long)failures, (unsigned)vehicle_id);` | NOT CHECKED |
| 45163 | `}` | NOT CHECKED |
| 45164 | `}` | NOT CHECKED |
| 45165 | `}` | NOT CHECKED |
