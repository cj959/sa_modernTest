# MAP: vehicle_compat_resolve_attached_trailer (libsamp runtime_bridge.c:45287-45326, ba17472)

Port head when written: 2a6c4cb. Nothing here is SAME. No code change in this reply. Port line numbers are current.
Port: samp_ios_trailer_of samp_net_ios.cpp:2283-2288; caller SampGame.inc:1599 (`samp_ios_set_trailer((tt > 0 && g_sampVeh[tt]) ? tt : 0)`), arming samp_net_ios.cpp:2282, 2289, 2374, 2376; attach applied in SampVehStates SampGame.inc:764-793.
libsamp caller: 45504-45507 (in send_incar_sync_compat): `if (vehicle_compat_resolve_attached_trailer(vehicle_id, &trailer_vehicle_id, &trailer_vehicle)) { sync.trailer_id = trailer_vehicle_id; }`; second use 45518 `trailer_vehicle != 0u`.
Helpers opened: vehicle_compat_id_valid 9324-9326 (`vehicle_id < SAMP_RAKNET_MAX_VEHICLES`, 2000u raknet_client_adapter.h:321); vehicle_compat_game_pool_get_at 11003-11038 (x86 only: reads SAMP_ADDR_VEHICLE_TABLE, calls SAMP_ADDR_VEHICLE_FROM_ID; non-x86 returns 0u at 11035-11036; range test 11012 and 11030).
Slot fields read: samp_vehicle_slot_compat 2348-2380: trailer_vehicle_id 2372, trailer_attached 2373, active 2349, gta_id 2354.
Writers of trailer_vehicle_id / trailer_attached in libsamp: 9445-9446 (vehicle_compat_destroy_slot 9420, clear), 10713-10714 (attach RPC applied, after `applied && link_readback_ok` 10712), 10730-10731 (detach RPC), 19648-19649 and 19677-19678 (remote in-car sync), 20454-20455 (remote trailer sync).
Writers in the port: g_vs[id].trailer = related id at samp_net_ios.cpp:241 (ATTACH event, no apply condition), = -1 at :247 (DETACH event) and at :191 (vehicle CREATE). 9445 (towing slot cleared when the trailer is destroyed), 19648 / 19677 and 20454 NOT FOUND in the port. In SampGame.inc the link itself is applied after the event: want[i] = s[6] (:770), SetTowLink :788, linked[i] :790 (`attachWait` defers on vehicle age, :779).
PORT-ONLY (not touched): `g_veh[t].active` and `g_sampVeh[tt]` pointer null test; g_trailerId / g_trailerDue latch (:2282, :2289, :2292); negative ids (-1 as "no trailer").

| libsamp line | statement (verbatim) | port / status |
|---|---|---|
| 45287-45289 | `static int vehicle_compat_resolve_attached_trailer(uint16_t towing_vehicle_id, uint16_t *trailer_vehicle_id, uintptr_t *trailer_vehicle) {` | DIFFERENT: samp_ios_trailer_of(int vid) returns the id (:2283); the pointer half is the caller's `g_sampVeh[tt]` (SampGame.inc:1599). No out-parameters |
| 45290-45293 | locals `towing_slot`, `trailer_slot`, `trailer_id`, `trailer` | no one-to-one lines; `t` :2286 |
| 45295-45297 | `if (trailer_vehicle_id != NULL) { *trailer_vehicle_id = 0u; }` | MISSING (no out-parameter; failure returns 0 at :2285, :2287) |
| 45298-45300 | `if (trailer_vehicle != NULL) { *trailer_vehicle = 0u; }` | MISSING, same |
| 45301-45303 | `if (!vehicle_compat_id_valid(towing_vehicle_id)) { return 0; }` | :2285 `vid < 0 \|\| vid >= 2000` same by reading (9325 `< 2000u`); negative range PORT-ONLY (int) |
| 45304 | `towing_slot = &g_runtime.vehicle_slots[towing_vehicle_id];` | DIFFERENT: `g_vs[vid]` :2286 (struct SampVehState, samp_net_ios.cpp:113-118, no `active`/`pending`/`gta_id`) |
| 45305 | `trailer_id = towing_slot->trailer_vehicle_id;` | :2286 `int t = g_vs[vid].trailer`. DIFFERENT source and writers (see header): attach written at event time :241 where libsamp writes only after the link is applied (10712-10714); initial -1 :191 vs 0u |
| 45306-45307 | `if (towing_slot->trailer_attached == 0u \|\| trailer_id == 0u \|\| !vehicle_compat_id_valid(trailer_id)) {` | :2287 `t > 0 && t < 2000`. `trailer_id == 0u` and id test same by reading (negated). `trailer_attached == 0u` MISSING: the port has no attached flag in samp_ios_trailer_of; the port's applied-link state is `linked[i]` SampGame.inc:790, not read here, equivalence NOT SHOWN |
| 45308-45309 | `return 0; }` | :2287 `: 0` |
| 45310 | `trailer_slot = &g_runtime.vehicle_slots[trailer_id];` | DIFFERENT: `g_veh[t]` :2287 |
| 45311-45312 | `if (InterlockedCompareExchange(&trailer_slot->active, 0, 0) == 0 \|\| trailer_slot->gta_id == 0u) {` | DIFFERENT: `g_veh[t].active` :2287. Port writers of `active`: samp_net_ios.cpp:180 (CREATE) and :204 (DESTROY). libsamp vehicle-slot writers of `active`: 10136 (vehicle_compat_apply_pending_slot 9989) and 9463 (vehicle_compat_destroy_slot 9420); other `->active` writers 7403, 8378, 8420, 8893, 14479, 14564, 15623, 15736-15751, 15820, 17901, 18030, 20936, 20980 belong to other slot types, not opened. Equivalence NOT SHOWN, left as is. `gta_id == 0u` MISSING here: the caller tests `g_sampVeh[tt]` non-null instead (:1599), writers :834, :842, :923 not read |
| 45313-45314 | `return 0; }` | :2287 `: 0` |
| 45315 | `trailer = vehicle_compat_game_pool_get_at(trailer_slot->gta_id);` | DIFFERENT: `g_sampVeh[tt]` pointer, SampGame.inc:1599 (the helper is x86 asm against Windows addresses, 11004-11029, SKIPPED) |
| 45316-45318 | `if (trailer < 0x10000u \|\| trailer >= 0x80000000u) { return 0; }` | SKIPPED: Windows address range; the port's null test `g_sampVeh[tt]` is PORT-ONLY here |
| 45319-45321 | `if (trailer_vehicle_id != NULL) { *trailer_vehicle_id = trailer_id; }` | n/a: the id is the return value :2287 |
| 45322-45324 | `if (trailer_vehicle != NULL) { *trailer_vehicle = trailer; }` | n/a: pointer looked up again in SampGame.inc:1603-1605 (`g_sampVeh[td]`) |
| 45325 | `return 1;` | :2287 returns `t` (non-zero) |
| 45326 | `}` | n/a |
| 45504-45507 (caller) | `if (vehicle_compat_resolve_attached_trailer(vehicle_id, &trailer_vehicle_id, &trailer_vehicle)) { sync.trailer_id = trailer_vehicle_id; }` | DIFFERENT: SampGame.inc:1599 `samp_ios_set_trailer((tt > 0 && g_sampVeh[tt]) ? tt : 0)` then samp_net_ios.cpp:2374 `o.trailer_id = (uint16_t)g_trailerId`; libsamp 45503 `sync.trailer_id = 0u` precedes the call; its port counterpart was NOT READ in this session |

Conclusions: all rows classified, none SAME. No row can be copied 1:1 without a new attached flag or slot fields (rule 15, PORT-ONLY question, not shipped). Open and NOT CHECKED: trailer_attached gate against `linked[i]`; writers 9445, 19648, 19677, 20454 NOT FOUND in the port; `g_veh[t].active` and `g_sampVeh[t]` against `trailer_slot->active` and `gta_id` NOT SHOWN.
