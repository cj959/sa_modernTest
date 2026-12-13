# MAP: local_passenger_entry_compat (libsamp runtime_bridge.c:44912-45007, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: 793c8db227e9689670131fc98bb9b17334e625ea.
Port counterpart: NO FUNCTION. Two port places touch the feature:
- trigger: SampGame.inc:1467-1476 (when not in a vehicle and the game's own TASK_COMPLEX_ENTER_CAR_AS_PASSENGER is active, `samp_ios_send_enter(ev, 1)` once per vehicle via `enterVid`);
- send: samp_net_ios.cpp:2255-2261 `samp_ios_send_enter` (SEND_GATES_V1 gate, `samp_raknet_client_send_enter_vehicle(g_c, vid, passenger)` at :2259).
Caller in libsamp: 46672 (apply_multiplayer_session_bridge_compat, inside the not-spectating, not-dead, not-respawn branch).
Helpers opened: gta_ped_is_in_vehicle_compat 39619-39631, gta_entity_read_position_compat 39862-39885+, local_current_weapon_compat 40254 (calls script opcode 0470), gta_script_command_compat 38853-38861 (wraps gta_script_command_va_compat), vehicle_compat_game_pool_get_at 11003+ (i386 only, vehicle table SAMP_ADDR_VEHICLE_TABLE, GTA call 0x4048E0), samp_gta_control_set_compat (1787-1791, keys1/keys2 uint16 arrays).
Constants: SAMP_ADDR_INTERNAL_KEYS 0xB73458 (152), SAMP_PASSENGER_ENTRY_MAX_DISTANCE 4.0f (485), SAMP_RAKNET_MAX_VEHICLES 2000u (raknet_client_adapter.h:321), SAMP_GTA_ACTOR_LOCAL_ID 1 (611).
Opcodes 0x05CA and 0x01B9: no port line uses any script opcode (grep of the four port files found none), so no handler or command-table index was read. NOT CHECKED, no mapping claimed.
Patch: NONE.
- Key-edge test (44926-44927) needs the Windows control set at 0xB73458 (rule 6, SKIPPED). The port has no equivalent array, and a port pad predicate was not read.
- Nearest-vehicle scan (44939-44968) needs g_runtime.vehicle_slots, the GTA vehicle pool (SKIPPED) and gta_entity_read_position_compat; the port keeps g_sampVeh[] pointers, equivalence of the `active` and `gta_id` gates NOT SHOWN.
- 0x05CA / 0x01B9 would need a script-command mechanism the port does not have (rule 10, a new mechanism).
EXISTS, NO HIGHER VERSION: send of enter-vehicle RPC (samp_net_ios.cpp:2259) with passenger flag 1; the trigger is the game's own enter task, not libsamp's key edge.
PORT-ONLY: SampGame.inc:1469-1476 trigger by the game's own enter task and the `enterVid` once-per-vehicle latch (:1474, :1476); SEND_GATES_V1 (samp_net_ios.cpp:2257); `g_step < 3` and `vid >= 2000` tests (:2258) (libsamp bounds nearest_vehicle_id at 44971).
PASSENGER_V2 (approved A): the PORT-ONLY enter-task trigger and the enterVid latch described above are REMOVED; libsamp sends RPC 26 only at 44991; libsamp 46672 -> `SampLocalPassengerEntry(me); // LS:46672`. The enterVid declarator is left unused.
INFERRED / TODO_VERIFY marks in range: STATIC_037 (comments 44933-44938, 44986-44990, trace string 45003-45004). Code is not copied.

| libsamp line | statement | port / status |
|---|---|---|
| 44912 | `static void local_passenger_entry_compat(uintptr_t ped) {` | MISSING: no function; trigger inline SampGame.inc:1467-1476 |
| 44913 | `const samp_gta_control_set_compat *controls =` | SKIPPED: Windows control set, no port equivalent read |
| 44914 | `(const samp_gta_control_set_compat *)(uintptr_t)SAMP_ADDR_INTERNAL_KEYS;` | SKIPPED: address 0xB73458 (152) |
| 44915 | `uintptr_t nearest_vehicle = 0u;` | MISSING |
| 44916 | `uint16_t nearest_vehicle_id = 0xFFFFu;` | MISSING: port uses `ev` (:1473) from `GetTargetVehicle()` |
| 44917 | `float ped_pos[3] = {0.0f, 0.0f, 0.0f};` | MISSING |
| 44918 | `float nearest_distance_sq =` | MISSING |
| 44919 | `SAMP_PASSENGER_ENTRY_MAX_DISTANCE * SAMP_PASSENGER_ENTRY_MAX_DISTANCE;` | MISSING: 4.0f radius (485) has no port line |
| 44920 | `uint32_t i = 0u;` | MISSING |
| 44921 | `int script_ok = 0;` | MISSING |
| 44922 | `int send_result = -1;` | MISSING: port `int rc` local (samp_net_ios.cpp:2259) only for the crumb |
| 44924 | `if (ped < 0x10000u \|\| g_runtime.net_mgr.raknet_client == NULL \|\|` | DIFFERENT: ped range test MISSING; client test -> samp_net_ios.cpp:2258 `!g_c` (also `g_step < 3`, `samp_raknet_client_is_connected`, PORT-ONLY); equivalence of predicates NOT SHOWN |
| 44925 | `gta_ped_is_in_vehicle_compat(ped) \|\|` | DIFFERENT: port `if (!cv)` at SampGame.inc:1467 (cv from bInVehicle :1453/:1465); libsamp reads state flags, readability check SKIPPED; equivalence NOT SHOWN |
| 44926 | `!memory_is_readable_compat(controls, sizeof(*controls)) \|\|` | SKIPPED: Windows memory |
| 44927 | `controls->keys1[8] == 0u \|\| controls->keys2[8] != 0u \|\|` | SKIPPED: control index 8 first-pressed-frame edge, no port predicate read; port trigger is the game's own task (PORT-ONLY, DIFFERENT) |
| 44928 | `!gta_entity_read_position_compat(` | MISSING: port does not read the ped position here |
| 44929 | `ped, &ped_pos[0], &ped_pos[1], &ped_pos[2])) {` | MISSING |
| 44930 | `return;` | MISSING |
| 44931 | `}` | syntax, no code row |
| 44933-44938 | comment STATIC_037 | comment, mark reported |
| 44939 | `for (i = 0u; i < SAMP_RAKNET_MAX_VEHICLES; ++i) {` | MISSING: port has no nearest scan; SAMP_RAKNET_MAX_VEHICLES 2000 appears only as `vid >= 2000` (samp_net_ios.cpp:2258) |
| 44940 | `samp_vehicle_slot_compat *slot = &g_runtime.vehicle_slots[i];` | MISSING (port slot is g_veh[]/g_sampVeh[]) |
| 44941-44946 | `vehicle`, `vehicle_pos[3]`, `dx`, `dy`, `dz`, `distance_sq` declarations | MISSING |
| 44948 | `if (InterlockedCompareExchange(&slot->active, 0, 0) == 0 \|\|` | MISSING: gate, port predicate not read |
| 44949 | `slot->gta_id == 0u) {` | MISSING |
| 44950 | `continue;` | MISSING |
| 44951 | `}` | syntax, no code row |
| 44952 | `vehicle = vehicle_compat_game_pool_get_at(slot->gta_id);` | SKIPPED: GTA vehicle pool call 0x4048E0, i386 only |
| 44953 | `if (vehicle == 0u \|\|` | MISSING |
| 44954 | `!gta_entity_read_position_compat(` | MISSING |
| 44955 | `vehicle, &vehicle_pos[0], &vehicle_pos[1], &vehicle_pos[2])) {` | MISSING |
| 44956 | `continue;` | MISSING |
| 44957 | `}` | syntax, no code row |
| 44958-44960 | `dx`, `dy`, `dz` | MISSING |
| 44961 | `distance_sq = dx * dx + dy * dy + dz * dz;` | MISSING |
| 44962 | `if (!isfinite(distance_sq) \|\| distance_sq >= nearest_distance_sq) {` | MISSING: radius reject (>= 4.0) has no port line; the game's own task decides |
| 44963 | `continue;` | MISSING |
| 44964 | `}` | syntax, no code row |
| 44965-44967 | `nearest_distance_sq`, `nearest_vehicle`, `nearest_vehicle_id = (uint16_t)i;` | MISSING; port `ev = SampVehIdOf(tv)` (SampGame.inc:1473) DIFFERENT source of the id |
| 44968 | `}` | syntax, no code row |
| 44970 | `if (nearest_vehicle == 0u \|\|` | MISSING |
| 44971 | `nearest_vehicle_id >= SAMP_RAKNET_MAX_VEHICLES) {` | DIFFERENT: port `ev >= 0` (SampGame.inc:1474) and `vid < 0 \|\| vid >= 2000` (samp_net_ios.cpp:2258) |
| 44972-44974 | `runtime_tracef("passenger_entry: key_edge=1 result=no_vehicle ...` | MISSING (trace) |
| 44975 | `return;` | MISSING |
| 44976 | `}` | syntax, no code row |
| 44978 | `if (local_current_weapon_compat(ped) == 46u) {` | MISSING: weapon test needs script opcode 0470 (helper 40254-40271), no port script path |
| 44979-44980 | `(void)gta_script_command_compat(0x01B9u, "ii", SAMP_GTA_ACTOR_LOCAL_ID, 0);` | MISSING: opcode 0x01B9 not read, NOT CHECKED |
| 44981 | `}` | syntax, no code row |
| 44982 | `script_ok = gta_script_command_compat(` | MISSING: no port script mechanism |
| 44983 | `0x05CAu, "iiii", SAMP_GTA_ACTOR_LOCAL_ID,` | MISSING: opcode 0x05CA not read, NOT CHECKED |
| 44984 | `(int)g_runtime.vehicle_slots[nearest_vehicle_id].gta_id, 3000, -1);` | MISSING |
| 44985 | `if (script_ok) {` | DIFFERENT: port sends when the game's enter task is active (SampGame.inc:1469-1474), not on a script result |
| 44986-44990 | comment STATIC_037 | comment, mark reported |
| 44991 | `send_result = samp_raknet_client_send_enter_vehicle(` | -> samp_net_ios.cpp:2259 `int rc = samp_raknet_client_send_enter_vehicle(` EXISTS, NO HIGHER VERSION (assignment target differs, DIFFERENT gate and order) |
| 44992 | `g_runtime.net_mgr.raknet_client, nearest_vehicle_id, 1u);` | -> :2259 `g_c, (uint16_t)vid, (uint8_t)passenger` with passenger = 1 passed at SampGame.inc:1474; same call signature, `1` same by reading |
| 44993 | `g_runtime.passenger_entry_vehicle_id = nearest_vehicle_id;` | MISSING |
| 44994 | `g_runtime.passenger_entry_tick = GetTickCount();` | MISSING |
| 44995 | `g_runtime.passenger_entry_pending = 1u;` | MISSING (read by local_passenger_transition_compat 45009, next row) |
| 44996 | `g_runtime.passenger_entry_seen_seated = 0u;` | MISSING |
| 44997 | `if (send_result == 0) {` | MISSING: port logs `rc` only (samp_net_ios.cpp:2260 crumb) |
| 44998 | `InterlockedIncrement(&g_runtime.passenger_entry_send_count);` | MISSING |
| 44999 | `}` | syntax, no code row |
| 45000 | `}` | syntax, no code row |
| 45001-45006 | `runtime_tracef("passenger_entry: key_edge=1 vehicle=%u ...` | MISSING (trace); port crumb (samp_net_ios.cpp:2260) is the crumb log |
| 45007 | `}` | syntax, no code row |

Result: no row is SAME. SKIPPED: 44913-44914, 44926-44927, 44952. MISSING: nearest scan 44939-44968, opcodes 44978-44984, passenger_entry_* state 44993-44998. DIFFERENT: trigger and send gates.
