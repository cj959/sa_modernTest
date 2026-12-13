# MAP: send_passenger_sync_compat (libsamp runtime_bridge.c:45055-45165, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: bf5c8ad7fc904a08d27ccf668863971f8c9cf3d5. Updated at 415c81b5685bd0dde26b1fd7c7068ae83f080d81: every row classified; port function is now samp_net_ios.cpp:2379-2414, caller SampGame.inc:1546-1555; port line numbers in older rows are from earlier heads (+28). Nothing here is SAME. Port function: samp_ios_send_passenger, samp_net_ios.cpp:2351-2384; caller SampGame.inc:1536-1548.
Patches: PASS_UNCH_V1 (45136-45142, 45157 ordering) and PASS_SEAT_V1 (removes port-only `seat < 1 || seat > 7`; libsamp seats are 1..8, 44835-44845; `seat < 1` cannot occur because the caller requires seat > 0, SampGame.inc:1541).
PORT-ONLY: SampSyncBlocked (:2353); `!connected`, `g_step < 3`, `vid` range (:2355); crumb (:2381); g_outPass; `seat 7` bound (removed by PASS_SEAT_V1).
INFERRED / TODO_VERIFY marks: none on the copied statements (45093-45097 and 45124-45128 are STATIC_037).

| libsamp line | statement | port / status |
|---|---|---|
| 45055 | `static void send_passenger_sync_compat(uintptr_t ped) {` | DIFFERENT: port samp_ios_send_passenger(vid,seat,pos,keys,lr,ud) samp_net_ios.cpp:2351 gets values from caller SampGame.inc:1538-1545; libsamp reads them inside. Signature not copied |
| 45056 | `samp_raknet_passenger_sync sync;` | -> samp_net_ios.cpp:2392 `samp_raknet_passenger_sync o;` same type, name `o` |
| 45057 | `uintptr_t vehicle = 0u;` | DIFFERENT: no `vehicle` local in the port sender; caller `cv` (SampGame.inc:1553 area) passes values |
| 45058 | `uint16_t vehicle_id = 0xFFFFu;` | DIFFERENT: port parameter `int vid` (:2379), no 0xFFFF init |
| 45059 | `uint8_t seat_id = 0u;` | DIFFERENT: port parameter `int seat` (:2379), int, no uint8_t init |
| 45060 | `float health = 100.0f;` | MISSING: port uses g_lsHealth (:1907) set per frame, no local |
| 45061 | `float armour = 0.0f;` | MISSING: port uses g_lsArmour (:1907) set per frame, no local |
| 45062 | `DWORD now = 0u;` | DIFFERENT: port `double t` (:2384), libsamp DWORD |
| 45063 | `DWORD interval_ms = 0u;` | DIFFERENT: port `double ms` (:2386), libsamp DWORD |
| 45064 | `int result = 0;` | -> :2409 `int r_` |
| 45065 | `LONG send_count = 0;` | MISSING: port counts with g_outPass++ (:2410); no send_count value is read |
| 45067 | `if (ped < 0x10000u \|\| g_runtime.net_mgr.raknet_client == NULL \|\|` | DIFFERENT: libsamp `ped < 0x10000u \|\| raknet_client == NULL \|\| spawn_finalized == 0 \|\| !read_vehicle \|\| !passenger_seat` then reset last_valid. Port gate: SampSyncBlocked (:2381) then `!g_c \|\| g_step < 3 \|\| !samp_raknet_client_is_connected(g_c) \|\| vid < 0 \|\| vid >= 2000` (:2383; the old `seat < 1 \|\| seat > 7` term was removed by PASS_SEAT_V1). Terms: `raknet_client == NULL` ~ `!g_c` (port adds g_step and connected, PORT-ONLY); spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP rows 45660-45662); `ped < 0x10000u` no port term. Left uncopied |
| 45068 | `InterlockedCompareExchange(` | DIFFERENT: port gate = SampSyncBlocked (:2353) + `!g_c || g_step < 3 || !connected || vid < 0 || vid >= 2000 || seat < 1 || seat > 7` (:2355). spawn_finalized equivalence NOT SHOWN (see send_onfoot MAP). Left uncopied |
| 45069 | `&g_runtime.mp_session_spawn_finalized, 0, 0) == 0 \|\|` | see 45067 (spawn_finalized term): DIFFERENT, equivalence NOT SHOWN, left uncopied |
| 45070 | `!gta_ped_read_vehicle_compat(ped, &vehicle) \|\|` | DIFFERENT: gta_ped_read_vehicle_compat (39633-39649) requires gta_ped_is_in_vehicle_compat (state flag 0x100), readable ped+SAMP_PED_OFFSET_VEHICLE (1420, line 527) and a pointer in 0x10000..0x80000000. Port: caller SampLocalSend (SampGame.inc:1443) uses `cv` and `vid` from the ped's vehicle; equivalence NOT SHOWN, left uncopied |
| 45071 | `!vehicle_compat_local_passenger_seat(vehicle, ped, &seat_id)) {` | DIFFERENT: libsamp 44823-44849 = not local driver, then scan SAMP_VEHICLE_PASSENGER_COUNT (8u, line 560) slots at SAMP_VEHICLE_OFFSET_PASSENGERS, seat = i + 1 (1..8). Port SampGame.inc:1539-1540 scans cv->pPassengers[0..MAX_PASSENGERS-1] (MAX_PASSENGERS 8, src/Game/Vehicles/Vehicle.h:139), seat = k + 1, reached only on the not-driver branch (:1536). Offsets and driver test not compared: NOT CHECKED |
| 45072 | `g_runtime.passenger_sync_last_valid = 0u;` | DIFFERENT, NOT COPIED: `passenger_sync_last_valid = 0` on every gate failure. Port keeps `prevOk` as a function-static (:2378) that is only touched when called, so it is never cleared when the player stops being a passenger. Clearing it needs the static moved (rule 9/10); listed, not patched |
| 45073 | `return;` | -> :2355 `return;` |
| 45074 | `}` | syntax (brace/continuation), no code row |
| 45075 | `if (!vehicle_compat_find_id_from_gta_ptr(vehicle, &vehicle_id) \|\|` | DIFFERENT: libsamp looks up the id from the GTA pointer and validates; port takes `vid` from caller and checks 0..1999 at :2355. NOT CHECKED |
| 45076 | `!vehicle_compat_id_valid(vehicle_id)) {` | see 45075 |
| 45077 | `InterlockedIncrement(&g_runtime.passenger_sync_failures);` | MISSING: passenger_sync_failures counter (no wire effect) |
| 45078 | `return;` | MISSING: port has no return for a failed id lookup (caller SampVehIdOf -1 is caught by `vid < 0` at :2383 / caller, no counter) |
| 45079 | `}` | syntax (brace/continuation), no code row |
| 45081 | `now = GetTickCount();` | -> :2356 `double t = Now();` DIFFERENT type (DWORD vs double) |
| 45082 | `interval_ms = local_sync_interval_ms_compat(` | -> :2358-2359 index 2 (SAMP_SYNC_RATE_INCAR_INDEX), fallback 250, range 10..1000 match. DIFFERENT: double ms; array-bound test (43403) has no port line |
| 45083 | `SAMP_SYNC_RATE_INCAR_INDEX, SAMP_INCAR_SYNC_FALLBACK_INTERVAL_MS);` | -> :2387 `g_snap->init_send_rates[2]`: index 2 = SAMP_SYNC_RATE_INCAR_INDEX (475), fallback 250.0 (:2386, 480): same by reading |
| 45084 | `if (g_runtime.passenger_sync_poll_last_tick != 0u &&` | -> :2360 `if (last != 0 && (t - last) * 1000.0 < ms) return;` DIFFERENT: double vs DWORD wrap; storage = function static `last` vs passenger_sync_poll_last_tick |
| 45085 | `(DWORD)(now - g_runtime.passenger_sync_poll_last_tick) < interval_ms) {` | -> :2388 `(t - last) * 1000.0 < ms` DIFFERENT: double vs DWORD wrap, as 45084 |
| 45086 | `return;` | -> :2360 return |
| 45087 | `}` | syntax (brace/continuation), no code row |
| 45088 | `g_runtime.passenger_sync_poll_last_tick = now;` | -> :2361 `last = t;` same position (before payload build) |
| 45090 | `memset(&sync, 0, sizeof(sync));` | -> :2365 `memset(&o, 0, sizeof(o));` |
| 45091 | `sync.vehicle_id = vehicle_id;` | -> :2366 `o.vehicle_id = (uint16_t)vid;` |
| 45098 | `sync.seat_flags = (uint8_t)(seat_id & 0x3Fu);` | -> :2367 `o.seat_flags = (uint8_t)(seat & 0x3F);` |
| 45099 | `sync.additional_key_weapon =` | -> :2374 `o.additional_key_weapon = (uint8_t)(g_lsWeapon & 0x3F);` DIFFERENT source: local_current_weapon_compat(ped) (not opened) vs g_lsWeapon set per frame at SampGame.inc:2075. NOT CHECKED |
| 45100 | `(uint8_t)(local_current_weapon_compat(ped) & 0x3Fu);` | opened local_current_weapon_compat 40254-40296: 0470 script weapon if <= SAMP_REMOTE_PLAYER_MAX_WEAPON (46, line 1098); if that is 0 and the slot weapon (gta_ped_current_weapon_slot_compat 40218-40252) is non-zero use the slot weapon (40276-40279); else slot weapon (40280-40282); else server-armed weapon g_runtime.raknet_player_armed_weapon if <= 46 (40283-40286); trace on change (40288-40294). Port :2402 `g_lsWeapon & 0x3F` (mask same by reading), g_lsWeapon = me->GetWeapon()->m_eWeaponType (SampGame.inc:2084, clamp 0..255 at samp_net_ios.cpp:1912). Per send_onfoot MAP row 45710 (not re-verified here): equals the 0470 result for 0..46, DIFFERENT above 46; slot-nonzero path, slot fallback and server-armed fallback MISSING in the port, not copied; trace MISSING |
| 45101 | `sync.keys = local_incar_keys_from_input_compat();` | SKIPPED: Windows keyboard input (as send_onfoot 45708, send_incar 45458). libsamp 40307-40336; port keys built in the caller from the pad: accelerate=8, brake=32, handbrake=128 (values equal SAMP_KEY_SPRINT/JUMP/HANDBRAKE, 1124-1126). PORT-ONLY source; ACTION(1) and CROUCH(2) MISSING. Passed as `keys` (:2379, :2398) |
| 45102 | `local_incar_analogs_from_input_compat(` | lr: SKIPPED: Windows keyboard input; libsamp 40342-40363 gives -128/+128 by key, port passes raw `pad->NewState.LeftStickX` (SampGame.inc:1553), DIFFERENT. ud: libsamp 40361 sets 0, port passes literal 0 (SampGame.inc:1553): same by reading. Port :2396-2397 |
| 45103 | `&sync.left_right_keys, &sync.up_down_keys);` | see 45102 |
| 45104 | `if (memory_is_readable_compat(` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_HEALTH at send time; port g_lsHealth set per frame (SampGame.inc:2075) |
| 45105 | `(const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(health))) {` | DIFFERENT: send-time ped+SAMP_PED_OFFSET_HEALTH (1344) read vs per-frame g_lsHealth; see 45104 |
| 45106 | `memcpy(&health, (const void *)(ped + SAMP_PED_OFFSET_HEALTH),` | DIFFERENT: see 45104 |
| 45107 | `sizeof(health));` | DIFFERENT: see 45104 |
| 45108 | `}` | syntax (brace/continuation), no code row |
| 45109 | `if (memory_is_readable_compat(` | DIFFERENT: libsamp reads ped+SAMP_PED_OFFSET_ARMOUR at send time; port g_lsArmour set per frame |
| 45110 | `(const void *)(ped + SAMP_PED_OFFSET_ARMOUR), sizeof(armour))) {` | DIFFERENT: send-time ped+SAMP_PED_OFFSET_ARMOUR (1352) read vs per-frame g_lsArmour; see 45109 |
| 45111 | `memcpy(&armour, (const void *)(ped + SAMP_PED_OFFSET_ARMOUR),` | DIFFERENT: see 45109 |
| 45112 | `sizeof(armour));` | DIFFERENT: see 45109 |
| 45113 | `}` | syntax (brace/continuation), no code row |
| 45114 | `sync.health = byte_from_percent_float_compat(health, 100u);` | -> :2400 `o.health = (uint8_t)g_lsHealth;`. byte_from_percent_float_compat (42876-42887) vs SampPercentByte (SampGame.inc:2063-2070): same lines by reading, fallbacks 100u / 0u match SampGame.inc:2084. Value source DIFFERENT (45104). g_lsHealth set by samp_ios_set_local_state (samp_net_ios.cpp:1908-1911, clamp 0..255). PORT-ONLY crumb in SampPercentByte |
| 45115 | `sync.armour = byte_from_percent_float_compat(armour, 0u);` | -> :2401 `o.armour = (uint8_t)g_lsArmour;` same lines by reading as 45114 with fallback 0u; value source DIFFERENT (45109) |
| 45116 | `if (!gta_entity_read_position_compat(` | DIFFERENT: gta_entity_read_position_compat(ped) opened 39862-39887: ped matrix pointer, simple-position fallback when the pointer is out of range, requires isfinite x3. Port `pos` = `{ pp.x, pp.y, pp.z }` (SampGame.inc:1552) with pp = me->GetPosition() (SampGame.inc:3037, passed to SampLocalSend :3043); GetPosition not opened: equivalence NOT SHOWN. Port copies pos at :2399 |
| 45117 | `ped, &sync.position[0], &sync.position[1], &sync.position[2]) \|\|` | see 45116 |
| 45118 | `!valid_world_position_compat(` | -> :2390-2391. valid_world_position_compat (40213-40216) vs port negated bounds: same terms and constants by reading (as send_incar 45464) |
| 45119 | `sync.position[0], sync.position[1], sync.position[2])) {` | see 45118 |
| 45120 | `InterlockedIncrement(&g_runtime.passenger_sync_failures);` | MISSING: passenger_sync_failures counter |
| 45121 | `return;` | -> :2363 `return;` |
| 45122 | `}` | syntax (brace/continuation), no code row |
| 45129 | `if (g_runtime.passenger_sync_last_valid != 0u &&` | -> :2379 `prevOk &&` (last_valid) |
| 45130 | `(DWORD)(now - g_runtime.passenger_sync_last_tick) <=` | -> :2379 `(t - prevAt) * 1000.0 <= 500.0` DIFFERENT: double; constant SAMP_PASSENGER_SYNC_UNCHANGED_MAX_MS 500u (483) matches |
| 45131 | `SAMP_PASSENGER_SYNC_UNCHANGED_MAX_MS &&` | -> :2407 literal `500.0`; SAMP_PASSENGER_SYNC_UNCHANGED_MAX_MS = 500u (483): same value by reading |
| 45132 | `memcmp(&sync, &g_runtime.passenger_sync_last, sizeof(sync)) == 0) {` | -> :2379 `memcmp(&o, &prev, sizeof(o)) == 0` |
| 45133 | `return;` | -> :2379 `return;` |
| 45134 | `}` | syntax (brace/continuation), no code row |
| 45136 | `result = samp_raknet_client_send_passenger_sync(` | -> :2383 send (patch PASS_UNCH_V1 moves it into the same block as `prev`) |
| 45137 | `g_runtime.net_mgr.raknet_client, &sync);` | DIFFERENT: port `g_c, &o` (:2409); libsamp g_runtime.net_mgr.raknet_client (libsamp adapter handle, as send_onfoot 45733) |
| 45138 | `if (result == 0) {` | -> :2383 `if (r_ == 0)` |
| 45139 | `send_count = InterlockedIncrement(&g_runtime.passenger_sync_send_count);` | -> :2383 `g_outPass++` DIFFERENT: counter g_outPass, not passenger_sync_send_count; counter only |
| 45140 | `g_runtime.passenger_sync_last = sync;` | DIFFERENT (patch PASS_UNCH_V1): libsamp stores last payload only after a successful send. Port :2380 stored it BEFORE the send, whatever the result |
| 45141 | `g_runtime.passenger_sync_last_tick = now;` | DIFFERENT (patch PASS_UNCH_V1): same, `prevAt = t` moved into the success branch |
| 45142 | `g_runtime.passenger_sync_last_valid = 1u;` | DIFFERENT (patch PASS_UNCH_V1): same, `prevOk = 1` moved into the success branch |
| 45143 | `if (InterlockedCompareExchange(` | MISSING: send log (crumb only; port has one-shot crumb :2381 at a different place) |
| 45144 | `&g_runtime.passenger_sync_logged, 1, 0) == 0 \|\|` | MISSING: send log (crumb only) |
| 45145 | `(send_count % 20) == 0) {` | MISSING: send log (crumb only) |
| 45146 | `runtime_tracef(` | MISSING: send log text (crumb only, with 45143) |
| 45147 | `"passenger_sync: send #%ld vehicle=%u seat=%u interval_ms=%lu "` | MISSING: send log text (crumb only, with 45143) |
| 45148 | `"pos=(%.3f,%.3f,%.3f) health=%u armour=%u weapon=%u "` | MISSING: send log text (crumb only, with 45143) |
| 45149 | `"keys=0x%04x evidence=STATIC_037:samp.dll+0x5590",` | MISSING: send log text (crumb only, with 45143) |
| 45150 | `(long)send_count, (unsigned)vehicle_id, (unsigned)seat_id,` | MISSING: send log text (crumb only, with 45143) |
| 45151 | `(unsigned long)interval_ms, (double)sync.position[0],` | MISSING: send log text (crumb only, with 45143) |
| 45152 | `(double)sync.position[1], (double)sync.position[2],` | MISSING: send log text (crumb only, with 45143) |
| 45153 | `(unsigned)sync.health, (unsigned)sync.armour,` | MISSING: send log text (crumb only, with 45143) |
| 45154 | `(unsigned)(sync.additional_key_weapon & 0x3Fu),` | MISSING: send log text (crumb only, with 45143) |
| 45155 | `(unsigned)sync.keys);` | MISSING: send log text (crumb only, with 45143) |
| 45156 | `}` | syntax (brace/continuation), no code row |
| 45157 | `} else {` | -> :2383 `else SampOutFail("passenger", r_)` |
| 45158 | `LONG failures = InterlockedIncrement(&g_runtime.passenger_sync_failures);` | MISSING: passenger_sync_failures counter |
| 45159 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | MISSING: trace |
| 45160 | `runtime_tracef(` | MISSING: trace |
| 45161 | `"passenger_sync: send failed result=%d failures=%ld vehicle=%u",` | MISSING: trace text (trace only) |
| 45162 | `result, (long)failures, (unsigned)vehicle_id);` | MISSING: trace argument (trace only) |
| 45163 | `}` | syntax (brace/continuation), no code row |
| 45164 | `}` | syntax (brace/continuation), no code row |
| 45165 | `}` | syntax (brace/continuation), no code row |
