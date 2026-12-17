# MAP: remote_player_compat_apply_vehicle_sync (libsamp runtime_bridge.c, ledger row 19429, ba17472211ee60b211d5b564f8150a0e80367177)

Nothing here is SAME. Items: VEH_POS_R5, VEH_SIREN, VEH_TRAIN_SKIP and VEH_LATCH ADAPTED (user: "go all"). VEH_SEAT NOT DONE (question open).
Supersedes the partial MAP; PASSENGER_V3 note kept at the end.
Port lines are in the patched SampGame.inc / samp_net_ios.cpp.

### Function body 19429-19709

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| runtime_bridge.c:19429-19430 | `remote_player_compat_apply_vehicle_sync( const samp_raknet_remote_vehicle_sync *sync) {` | DIFFERENT: no per-packet function; the port applies every frame in SampVehicles SampGame.inc:1014 |
| runtime_bridge.c:19431-19438 | `samp_remote_player_slot_compat *player_slot = NULL; samp_vehicle_slot_compat *vehicle_slot = NULL; uintptr_t vehicle = 0u; uintptr_t ped = 0u; uint32_t driver32 = 0u; uint32_t live_trailer32 = 0u; uint16_t previous_trailer_id = 0xFFFFu; float normalized_quaternion[4] = {1.0f, 0.0f, 0.0f, 0.0f};` | MISSING: declarations not used by the copied part (port keeps the raw quaternion, SampVehSetQuat) |
| runtime_bridge.c:19439 | `float position_delta[3] = {0.0f, 0.0f, 0.0f};` | COPIED/ADAPTED: SampGame.inc:1193 |
| runtime_bridge.c:19440 | `float yaw = 0.0f;` | MISSING |
| runtime_bridge.c:19441 | `samp_remote_vehicle_position_mode_compat position_mode =` | COPIED/ADAPTED: SampGame.inc:1194 |
| runtime_bridge.c:19442 | `SAMP_REMOTE_VEHICLE_POSITION_FAILED;` | COPIED/ADAPTED: SampGame.inc:1195 |
| runtime_bridge.c:19444-19452 | `if (sync == NULL \|\| !remote_player_compat_id_valid(sync->player_id) \|\| remote_player_compat_is_local(sync->player_id) \|\| !vehicle_compat_id_valid(sync->vehicle_id) \|\| !remote_player_compat_vec_plausible(sync->position) \|\| !remote_edge_speed_plausible_compat(sync->move_speed, 100.0f) \|\| !remote_vehicle_normalize_quaternion_compat( sync->rotation, normalized_quaternion)) { return SAMP_REMOTE_EDGE_DROP; }` | MISSING: validity gates; helpers 19711 remote_edge_speed_plausible_compat / id_valid / vec_plausible / is_local not read this session |
| runtime_bridge.c:19453 | `yaw = remote_player_compat_vehicle_yaw(normalized_quaternion);` | MISSING: yaw from quaternion; port applies the quaternion directly, PORT-ONLY |
| runtime_bridge.c:19454-19465 | `player_slot = &g_runtime.remote_player_slots[sync->player_id]; if (InterlockedCompareExchange(&player_slot->active, 0, 0) == 0 && InterlockedCompareExchange(&player_slot->pending, 0, 0) == 0) { if (!remote_player_compat_bootstrap_from_vehicle_sync(sync, player_slot, yaw)) { if (InterlockedCompareExchange(&g_runtime.remote_player_orphan_sync_logged, 1, 0) == 0) { runtime_tracef("remote_player: orphan_vehicle_sync id=%u vehicle=%u ignored until player metadata " "evidence=OPENMP_REF,PROBE_TRACE,TODO_VERIFY", (unsigned)sync->player_id, (unsigned)sync->vehicle_id); } return SAMP_REMOTE_EDGE_DROP; } }` | MISSING: bootstrap_from_vehicle_sync is ledger row 18572 |
| runtime_bridge.c:19467 | `previous_trailer_id = player_slot->trailer_id;` | DIFFERENT: port keeps this state in g_veh/g_rp at samp_net_ios.cpp (driver branch of the movement drain); sequence number stored as PORT-ONLY VEH_LATCH |
| runtime_bridge.c:19468 | `player_slot->sync_seq = sync->seq;` | COPIED/ADAPTED: SampGame.inc:80, SampGame.inc:1189, samp_net_ios.cpp:117, samp_net_ios.cpp:737, samp_net_ios.cpp:2264 |
| runtime_bridge.c:19469-19478 | `player_slot->health = sync->health; player_slot->armour = sync->armour; player_slot->current_weapon = sync->current_weapon; player_slot->left_right_keys = sync->left_right_keys; player_slot->up_down_keys = sync->up_down_keys; player_slot->keys = sync->keys; player_slot->vehicle_id = sync->vehicle_id; player_slot->trailer_id = sync->trailer_id; player_slot->vehicle_seat = 0u; player_slot->in_vehicle = 0u;` | DIFFERENT: port keeps this state in g_veh/g_rp at samp_net_ios.cpp (driver branch of the movement drain); sequence number stored as PORT-ONLY VEH_LATCH |
| runtime_bridge.c:19479 | `player_slot->drive_by = 0u;` | COPIED/ADAPTED: samp_net_ios.cpp:743 |
| runtime_bridge.c:19480-19492 | `player_slot->cuffed = 0u; player_slot->additional_key = sync->additional_key; memcpy(player_slot->pos, sync->position, sizeof(player_slot->pos)); player_slot->rotation = yaw; memcpy(player_slot->move_speed, sync->move_speed, sizeof(player_slot->move_speed)); memcpy(player_slot->vehicle_target_quaternion, normalized_quaternion, sizeof(player_slot->vehicle_target_quaternion)); memcpy(player_slot->vehicle_target_position, sync->position, sizeof(player_slot->vehicle_target_position)); memcpy(player_slot->vehicle_target_speed, sync->move_speed, sizeof(player_slot->vehicle_target_speed)); player_slot->vehicle_target_valid = 1u; player_slot->last_sync_tick = GetTickCount();` | DIFFERENT: port keeps this state in g_veh/g_rp at samp_net_ios.cpp (driver branch of the movement drain); sequence number stored as PORT-ONLY VEH_LATCH |
| runtime_bridge.c:19494-19497 | `if (InterlockedCompareExchange(&player_slot->active, 0, 0) == 0 && !remote_player_compat_create_slot(sync->player_id, player_slot)) { return SAMP_REMOTE_EDGE_DEFER; }` | DIFFERENT: port creates the car in the SampVehicles creation path (CreateCarForScript) |
| runtime_bridge.c:19498 | `remote_player_compat_stop_aim_task(player_slot, "vehicle_sync");` | MISSING |
| runtime_bridge.c:19499-19506 | `if (!vehicle_compat_ensure_active(sync->vehicle_id)) { runtime_tracef("remote_vehicle: sync_deferred seq=%lu player=%u vehicle=%u reason=vehicle_inactive", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned)sync->vehicle_id); return InterlockedCompareExchange( &g_runtime.vehicle_slots[sync->vehicle_id].pending, 0, 0) != 0 ? SAMP_REMOTE_EDGE_DEFER : SAMP_REMOTE_EDGE_DROP; }` | DIFFERENT: port creates the car when absent; never DEFER or DROP |
| runtime_bridge.c:19507-19519 | `if (vehicle_compat_id_valid(sync->trailer_id) && sync->trailer_id != 0u && sync->trailer_id != 0xFFFFu && !vehicle_compat_ensure_active(sync->trailer_id)) { runtime_tracef( "remote_vehicle: sync_deferred seq=%lu player=%u vehicle=%u " "trailer=%u reason=trailer_inactive", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned)sync->vehicle_id, (unsigned)sync->trailer_id); return InterlockedCompareExchange( &g_runtime.vehicle_slots[sync->trailer_id].pending, 0, 0) != 0 ? SAMP_REMOTE_EDGE_DEFER : SAMP_REMOTE_EDGE_DROP; }` | MISSING: trailer ensure_active |
| runtime_bridge.c:19521-19549 | `vehicle_slot = &g_runtime.vehicle_slots[sync->vehicle_id]; if (samp_vehicle_attach_blocks_driver_sync( vehicle_slot->trailer_attach_timing_seq, vehicle_slot->trailer_attach_timing_vehicle_id, sync->trailer_id)) { /* * OBSERVED_037 + PROBE_TRACE: * The R5 run reaches RPC 148 / SetTowLink while both GTA vehicles are * still ABANDONED (raw packed status 0x22). Paced replacement creation * can leave the older RPC queued while Packet 200 is already present in * the aggregate snapshot. Applying that packet here would run opcode * 036A first and change the tractor to PLAYER (0x02), which changes * SetTowLink's input state and placement. Preserve the observed receive * order by retaining the movement cursor until the queued association is * applied; vehicle_compat_update_from_snapshot() runs before this unified * movement drain and clears the timing marker on success. */ if (vehicle_slot->trailer_attach_timing_logged < 2u) { vehicle_slot->trailer_attach_timing_logged = 2u; runtime_tracef( "remote_vehicle: sync_deferred seq=%lu player=%u vehicle=%u " "trailer=%u reason=preceding_rpc148_pending rpc_seq=%lu " "evidence=OBSERVED_037,PROBE_TRACE:receive_order", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned)sync->vehicle_id, (unsigned)sync->trailer_id, (unsigned long)vehicle_slot->trailer_attach_timing_seq); } return SAMP_REMOTE_EDGE_DEFER; }` | MISSING: trailer attach timing gate (19522 samp_vehicle_attach_blocks_driver_sync) |
| runtime_bridge.c:19550-19558 | `vehicle = vehicle_compat_game_pool_get_at(vehicle_slot->gta_id); ped = remote_player_compat_resolve_ped(player_slot); if (vehicle == 0u \|\| ped == 0u) { runtime_tracef("remote_vehicle: sync_deferred seq=%lu player=%u vehicle=%u gta=%lu " "ped=0x%08lx ptr=0x%08lx reason=pool_lookup", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned)sync->vehicle_id, (unsigned long)vehicle_slot->gta_id, (unsigned long)ped, (unsigned long)vehicle); return SAMP_REMOTE_EDGE_DEFER; }` | DIFFERENT: port uses g_sampVeh[i]; remote ped resolved elsewhere; no DEFER on missing pointers |
| runtime_bridge.c:19560-19567 | `/* * STATIC_037: * Packet 200 reaches samp.dll+0x17340, then the fresh driver branch at * +0x168E7 normalizes the complete quaternion and calls +0x155E0 followed * by +0x15140. Keep this playback independent from the optional vehicle * ProcessControl context hook: that hook models samp.dll+0xA3100 and does * not own packet transform correction. */` | comment, no code |
| runtime_bridge.c:19568-19572 | `memcpy(vehicle_slot->pos, sync->position, sizeof(vehicle_slot->pos)); vehicle_slot->rotation = yaw; vehicle_slot->health = (float)sync->vehicle_health; vehicle_slot->remote_unoccupied = 0u; vehicle_slot->unoccupied_owner_id = 0xFFFFu;` | MISSING: vehicle slot stores (pos, rotation, health, unoccupied owner) |
| runtime_bridge.c:19573 | `if (remote_vehicle_is_train_compat(vehicle, vehicle_slot)) {` | COPIED/ADAPTED: SampGame.inc:1196 |
| runtime_bridge.c:19574 | `position_mode =` | COPIED/ADAPTED: SampGame.inc:1197 |
| runtime_bridge.c:19575-19576 | `gta_entity_write_position_preserve_speed_compat( vehicle, sync->position) &&` | COPIED/ADAPTED: SampGame.inc:1198 |
| runtime_bridge.c:19577-19578 | `gta_entity_write_move_speed_compat( vehicle, sync->move_speed)` | COPIED/ADAPTED: SampGame.inc:1199 |
| runtime_bridge.c:19579 | `? SAMP_REMOTE_VEHICLE_POSITION_TRAIN` | COPIED/ADAPTED: SampGame.inc:1200 |
| runtime_bridge.c:19580 | `: SAMP_REMOTE_VEHICLE_POSITION_FAILED;` | COPIED/ADAPTED: SampGame.inc:1201 |
| runtime_bridge.c:19581 | `} else {` | COPIED/ADAPTED: SampGame.inc:1202 |
| runtime_bridge.c:19582-19583 | `position_mode = remote_vehicle_apply_position_r5_compat( vehicle, sync->position, sync->move_speed, position_delta);` | COPIED/ADAPTED: SampGame.inc:1203 |
| runtime_bridge.c:19584 | `}` | COPIED/ADAPTED: SampGame.inc:1204 |
| runtime_bridge.c:19585 | `(void)vehicle_compat_write_float(vehicle, SAMP_VEHICLE_OFFSET_HEALTH, (float)sync->vehicle_health);` | COPIED/ADAPTED: SampGame.inc:1205 |
| runtime_bridge.c:19586-19596 | `if (InterlockedCompareExchange(&g_runtime.gta_version, 0, 0) == SAMP_GTA_VERSION_USA10) { uint8_t siren_flags = 0u; if (vehicle_compat_read_u8( vehicle, SAMP_VEHICLE_OFFSET_SIREN_FLAGS, &siren_flags)) { /* * STATIC_037: * The fresh Packet-200 driver branch loads byte +0x50 and calls * samp.dll+0xB7540 at +0x16A13. The setter preserves bits 0..6 of * GTA CVehicle+0x42D and replaces bit 7 with the wire byte's low bit. */` | MISSING: gta_version USA10 gate and byte read dropped (DIFFERENT, ADAPTED) |
| runtime_bridge.c:19597-19598 | `siren_flags = (uint8_t)((siren_flags & 0x7Fu) \|` | COPIED/ADAPTED: SampGame.inc:1206 |
| runtime_bridge.c:19599 | `((sync->siren & 1u) << 7u));` | COPIED/ADAPTED: SampGame.inc:80, SampGame.inc:1189, SampGame.inc:1206, samp_net_ios.cpp:117, samp_net_ios.cpp:738, samp_net_ios.cpp:2264 |
| runtime_bridge.c:19600-19601 | `(void)vehicle_compat_write_u8( vehicle, SAMP_VEHICLE_OFFSET_SIREN_FLAGS, siren_flags);` | COPIED/ADAPTED: SampGame.inc:1206 |
| runtime_bridge.c:19602-19603 | `} }` | MISSING |
| runtime_bridge.c:19605-19626 | `(void)vehicle_compat_read_u32(vehicle, SAMP_VEHICLE_OFFSET_DRIVER, &driver32); if ((uintptr_t)driver32 == ped) { player_slot->in_vehicle = 1u; } else if (driver32 == 0u) { vehicle_compat_trace_lifecycle_state( "packet200_pre_seat", sync->seq, sync->vehicle_id, vehicle); if (gta_script_command_compat(0x036Au, "ii", (int)player_slot->gta_id, (int)vehicle_slot->gta_id)) { player_slot->in_vehicle = 1u; } else { runtime_tracef("remote_vehicle: driver_put_failed seq=%lu player=%u gta_actor=%lu vehicle=%u gta_vehicle=%lu", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned long)player_slot->gta_id, (unsigned)sync->vehicle_id, (unsigned long)vehicle_slot->gta_id); } vehicle_compat_trace_lifecycle_state( "packet200_post_seat", sync->seq, sync->vehicle_id, vehicle); } else if (sync->seq <= 3u \|\| (sync->seq % 64u) == 0u) { runtime_tracef("remote_vehicle: driver_occupied seq=%lu player=%u vehicle=%u driver=0x%08lx ped=0x%08lx " "evidence=PROBE_TRACE,TODO_VERIFY", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned)sync->vehicle_id, (unsigned long)driver32, (unsigned long)ped); }` | NOT DONE: VEH_SEAT held, question asked; port seats the driver in SampPedVehicle/SampWarpPedIn |
| runtime_bridge.c:19628-19681 | `/* * OBSERVED_037 + PROBE_TRACE: * In the golden run Packet 200 continues to advertise the trailer after GTA * loses the live association, but does not call SetTowLink. The following * Packet 210 observes association=0 and owns the single transition attach. */ if (!vehicle_compat_read_u32(vehicle, SAMP_VEHICLE_OFFSET_TRAILER, &live_trailer32)) { return SAMP_REMOTE_EDGE_DEFER; } if (vehicle_compat_id_valid(sync->trailer_id) && sync->trailer_id != 0u && sync->trailer_id != 0xFFFFu && vehicle_compat_ensure_active(sync->trailer_id)) { samp_vehicle_slot_compat *trailer_slot = &g_runtime.vehicle_slots[sync->trailer_id]; uintptr_t trailer = vehicle_compat_game_pool_get_at(trailer_slot->gta_id); if (trailer == 0u) { return SAMP_REMOTE_EDGE_DEFER; } vehicle_slot->trailer_vehicle_id = sync->trailer_id; vehicle_slot->trailer_attached = (uintptr_t)live_trailer32 == trailer ? 1u : 0u; if ((uintptr_t)live_trailer32 != trailer && (sync->seq <= 3u \|\| (sync->seq % 64u) == 0u)) { runtime_tracef( "remote_vehicle: trailer_transition_pending seq=%lu player=%u " "vehicle=%u trailer=%u live=0x%08lx expected=0x%08lx " "action=wait_packet210 evidence=OBSERVED_037,PROBE_TRACE", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned)sync->vehicle_id, (unsigned)sync->trailer_id, (unsigned long)(uintptr_t)live_trailer32, (unsigned long)trailer); } } else { uint16_t attached_id = vehicle_slot->trailer_attached != 0u ? vehicle_slot->trailer_vehicle_id : previous_trailer_id; if (live_trailer32 != 0u && vehicle_compat_id_valid(attached_id) && attached_id != 0u && attached_id != 0xFFFFu) { samp_vehicle_slot_compat *trailer_slot = &g_runtime.vehicle_slots[attached_id]; if (InterlockedCompareExchange(&trailer_slot->active, 0, 0) != 0 && trailer_slot->gta_id != 0u) { (void)gta_script_command_compat(0x07ACu, "ii", (int)trailer_slot->gta_id, (int)vehicle_slot->gta_id); } } vehicle_slot->trailer_vehicle_id = 0u; vehicle_slot->trailer_attached = 0u; vehicle_compat_clear_attach_timing(vehicle_slot); vehicle_compat_clear_trailer_transition(vehicle_slot); }` | MISSING: trailer link/unlink (07AC), separate item |
| runtime_bridge.c:19683-19684 | `remote_player_compat_apply_health_state(player_slot); (void)remote_player_compat_apply_weapon_state(player_slot);` | MISSING: health and weapon apply, other ledger rows |
| runtime_bridge.c:19685-19705 | `if (sync->seq <= 3u \|\| (sync->seq % 64u) == 0u \|\| position_mode == SAMP_REMOTE_VEHICLE_POSITION_FAILED) { runtime_tracef("remote_vehicle: apply seq=%lu player=%u vehicle=%u gta=%lu " "target_pos=(%.3f,%.3f,%.3f) delta=(%.3f,%.3f,%.3f) " "target_quat=(%.5f,%.5f,%.5f,%.5f) " "speed=(%.3f,%.3f,%.3f) position_mode=%s seated=%u " "evidence=STATIC_037:samp.dll+0x15140,+0x155E0,+0x168E7", (unsigned long)sync->seq, (unsigned)sync->player_id, (unsigned)sync->vehicle_id, (unsigned long)vehicle_slot->gta_id, (double)sync->position[0], (double)sync->position[1], (double)sync->position[2], (double)position_delta[0], (double)position_delta[1], (double)position_delta[2], (double)normalized_quaternion[0], (double)normalized_quaternion[1], (double)normalized_quaternion[2], (double)normalized_quaternion[3], (double)sync->move_speed[0], (double)sync->move_speed[1], (double)sync->move_speed[2], remote_vehicle_position_mode_name_compat(position_mode), (unsigned)player_slot->in_vehicle); }` | SKIPPED: trace logging only |
| runtime_bridge.c:19706-19709 | `return position_mode == SAMP_REMOTE_VEHICLE_POSITION_FAILED ? SAMP_REMOTE_EDGE_DEFER : SAMP_REMOTE_EDGE_APPLIED; }` | DIFFERENT: port does not use the DEFER/APPLIED result |

### Helpers 19267-19426

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| runtime_bridge.c:19267 | `typedef enum samp_remote_vehicle_position_mode_compat {` | COPIED/ADAPTED: SampGame.inc:875 |
| runtime_bridge.c:19268 | `SAMP_REMOTE_VEHICLE_POSITION_FAILED = 0,` | COPIED/ADAPTED: SampGame.inc:876 |
| runtime_bridge.c:19269 | `SAMP_REMOTE_VEHICLE_POSITION_NOT_ADDED,` | COPIED/ADAPTED: SampGame.inc:877 |
| runtime_bridge.c:19270 | `SAMP_REMOTE_VEHICLE_POSITION_NOOP,` | COPIED/ADAPTED: SampGame.inc:878 |
| runtime_bridge.c:19271 | `SAMP_REMOTE_VEHICLE_POSITION_CORRECT,` | COPIED/ADAPTED: SampGame.inc:879 |
| runtime_bridge.c:19272 | `SAMP_REMOTE_VEHICLE_POSITION_SNAP,` | COPIED/ADAPTED: SampGame.inc:880 |
| runtime_bridge.c:19273 | `SAMP_REMOTE_VEHICLE_POSITION_TRAIN` | COPIED/ADAPTED: SampGame.inc:881 |
| runtime_bridge.c:19274 | `} samp_remote_vehicle_position_mode_compat;` | COPIED/ADAPTED: SampGame.inc:882 |
| runtime_bridge.c:19276-19292 | `static const char *remote_vehicle_position_mode_name_compat( samp_remote_vehicle_position_mode_compat mode) { switch (mode) { case SAMP_REMOTE_VEHICLE_POSITION_NOT_ADDED: return "not_added"; case SAMP_REMOTE_VEHICLE_POSITION_NOOP: return "noop"; case SAMP_REMOTE_VEHICLE_POSITION_CORRECT: return "correct"; case SAMP_REMOTE_VEHICLE_POSITION_SNAP: return "snap"; case SAMP_REMOTE_VEHICLE_POSITION_TRAIN: return "train"; default: return "failed"; } }` | SKIPPED: trace name function |
| runtime_bridge.c:19294-19304 | `static int remote_vehicle_normalize_quaternion_compat( const float input[4], float output[4]) { return samp_gta_quaternion_normalize_wxyz(input, output); } static int remote_vehicle_slerp_quaternion_compat( const float current[4], const float target[4], float amount, float output[4]) { return samp_gta_quaternion_slerp_wxyz( current, target, amount, output); }` | MISSING: normalize/slerp helpers, used only by the orientation path not copied |
| runtime_bridge.c:19306-19317 | `static int remote_vehicle_live_model_compat( uintptr_t vehicle, const samp_vehicle_slot_compat *slot, uint16_t *model_out) { uint16_t model = 0u; if (model_out == NULL) { return 0; } if (vehicle >= 0x10000u && vehicle < 0x80000000u && memory_is_readable_compat( (const void *)(vehicle + SAMP_ENTITY_OFFSET_MODEL_INDEX), sizeof(model))) {` | DIFFERENT: Windows readability test and slot-model fallback (19314-19317, 19321-19325) not copied |
| runtime_bridge.c:19318-19320 | `memcpy(&model, (const void *)(vehicle + SAMP_ENTITY_OFFSET_MODEL_INDEX), sizeof(model));` | COPIED/ADAPTED: SampGame.inc:969 |
| runtime_bridge.c:19321-19328 | `} else if (slot != NULL && slot->model >= 0 && slot->model <= 65535) { model = (uint16_t)slot->model; } else { return 0; } *model_out = model; return 1; }` | DIFFERENT: Windows readability test and slot-model fallback (19314-19317, 19321-19325) not copied |
| runtime_bridge.c:19330-19331 | `static int remote_vehicle_is_train_compat( uintptr_t vehicle, const samp_vehicle_slot_compat *slot) {` | COPIED/ADAPTED: SampGame.inc:967 |
| runtime_bridge.c:19332 | `uint16_t model = 0u;` | COPIED/ADAPTED: SampGame.inc:968 |
| runtime_bridge.c:19334-19336 | `if (!remote_vehicle_live_model_compat(vehicle, slot, &model)) { return 0; }` | MISSING |
| runtime_bridge.c:19337 | `return model == 449u \|\| model == 537u \|\| model == 538u;` | COPIED/ADAPTED: SampGame.inc:970 |
| runtime_bridge.c:19338 | `}` | COPIED/ADAPTED: SampGame.inc:971 |
| runtime_bridge.c:19340-19355 | `static int remote_vehicle_entity_is_added_compat(uintptr_t vehicle) { uintptr_t vtable = 0u; uint32_t world_link = 0u; if (!vehicle_compat_read_vtable(vehicle, &vtable) \|\| vtable == (uintptr_t)SAMP_GTA_VTBL_CPLACEABLE \|\| !memory_is_readable_compat( (const void *)(vehicle + SAMP_ENTITY_OFFSET_WORLD_LINK), sizeof(world_link))) { return 0; } memcpy(&world_link, (const void *)(vehicle + SAMP_ENTITY_OFFSET_WORLD_LINK), sizeof(world_link)); return world_link != 0u; }` | NOT FOUND IN INSPECTED FILES: engine counterpart of CEntity+0xB4 world link (Entity.h has no such field); gate left uncopied, DIFFERENT |
| runtime_bridge.c:19357 | `static float remote_vehicle_position_snap_z_compat(uintptr_t vehicle) {` | COPIED/ADAPTED: SampGame.inc:959 |
| runtime_bridge.c:19358 | `uintptr_t vtable = 0u;` | MISSING |
| runtime_bridge.c:19360 | `if (vehicle_compat_read_vtable(vehicle, &vtable) &&` | COPIED/ADAPTED: SampGame.inc:960 |
| runtime_bridge.c:19361 | `(vtable == (uintptr_t)SAMP_GTA_VTBL_CHELI \|\|` | COPIED/ADAPTED: SampGame.inc:960, SampGame.inc:961 |
| runtime_bridge.c:19362-19363 | `vtable == (uintptr_t)SAMP_GTA_VTBL_CBOAT \|\| vtable == (uintptr_t)SAMP_GTA_VTBL_CPLANE)) {` | COPIED/ADAPTED: SampGame.inc:960, SampGame.inc:961, SampGame.inc:962 |
| runtime_bridge.c:19364 | `return SAMP_REMOTE_VEHICLE_POSITION_SNAP_Z_AIR_WATER;` | COPIED/ADAPTED: SampGame.inc:963 |
| runtime_bridge.c:19365 | `}` | COPIED/ADAPTED: SampGame.inc:964 |
| runtime_bridge.c:19366 | `return SAMP_REMOTE_VEHICLE_POSITION_SNAP_Z;` | COPIED/ADAPTED: SampGame.inc:965 |
| runtime_bridge.c:19367 | `}` | COPIED/ADAPTED: SampGame.inc:966 |
| runtime_bridge.c:19369 | `static samp_remote_vehicle_position_mode_compat` | COPIED/ADAPTED: SampGame.inc:972 |
| runtime_bridge.c:19370 | `remote_vehicle_apply_position_r5_compat(` | COPIED/ADAPTED: SampGame.inc:973 |
| runtime_bridge.c:19371 | `uintptr_t vehicle, const float target_position[3],` | COPIED/ADAPTED: SampGame.inc:974 |
| runtime_bridge.c:19372 | `const float target_speed[3], float delta_out[3]) {` | COPIED/ADAPTED: SampGame.inc:975 |
| runtime_bridge.c:19373 | `float current_position[3] = {0.0f, 0.0f, 0.0f};` | COPIED/ADAPTED: SampGame.inc:976 |
| runtime_bridge.c:19374 | `float corrected_speed[3] = {0.0f, 0.0f, 0.0f};` | COPIED/ADAPTED: SampGame.inc:977 |
| runtime_bridge.c:19375 | `float snap_z = 0.0f;` | COPIED/ADAPTED: SampGame.inc:978 |
| runtime_bridge.c:19376 | `int should_write_correction = 0;` | COPIED/ADAPTED: SampGame.inc:979 |
| runtime_bridge.c:19377 | `samp_remote_vehicle_position_decision_compat decision =` | COPIED/ADAPTED: SampGame.inc:980 |
| runtime_bridge.c:19378 | `SAMP_REMOTE_VEHICLE_DECISION_INVALID;` | COPIED/ADAPTED: SampGame.inc:981 |
| runtime_bridge.c:19380 | `if (target_position == NULL \|\| target_speed == NULL \|\|` | COPIED/ADAPTED: SampGame.inc:982 |
| runtime_bridge.c:19381 | `delta_out == NULL \|\|` | COPIED/ADAPTED: SampGame.inc:983 |
| runtime_bridge.c:19382 | `!gta_entity_write_move_speed_compat(vehicle, target_speed) \|\|` | COPIED/ADAPTED: SampGame.inc:984 |
| runtime_bridge.c:19383 | `!gta_entity_read_position_compat(` | COPIED/ADAPTED: SampGame.inc:985 |
| runtime_bridge.c:19384 | `vehicle, &current_position[0], &current_position[1],` | COPIED/ADAPTED: SampGame.inc:986 |
| runtime_bridge.c:19385 | `&current_position[2])) {` | COPIED/ADAPTED: SampGame.inc:987 |
| runtime_bridge.c:19386 | `return SAMP_REMOTE_VEHICLE_POSITION_FAILED;` | COPIED/ADAPTED: SampGame.inc:988 |
| runtime_bridge.c:19387 | `}` | COPIED/ADAPTED: SampGame.inc:989 |
| runtime_bridge.c:19388 | `snap_z = remote_vehicle_position_snap_z_compat(vehicle);` | COPIED/ADAPTED: SampGame.inc:990 |
| runtime_bridge.c:19389 | `decision = samp_remote_vehicle_position_decision_r5(` | COPIED/ADAPTED: SampGame.inc:991 |
| runtime_bridge.c:19390 | `current_position, target_position, target_speed, snap_z, delta_out,` | COPIED/ADAPTED: SampGame.inc:992 |
| runtime_bridge.c:19391 | `corrected_speed, &should_write_correction);` | COPIED/ADAPTED: SampGame.inc:993 |
| runtime_bridge.c:19392 | `if (decision == SAMP_REMOTE_VEHICLE_DECISION_INVALID) {` | COPIED/ADAPTED: SampGame.inc:994 |
| runtime_bridge.c:19393 | `return SAMP_REMOTE_VEHICLE_POSITION_FAILED;` | COPIED/ADAPTED: SampGame.inc:995 |
| runtime_bridge.c:19394 | `}` | COPIED/ADAPTED: SampGame.inc:996 |
| runtime_bridge.c:19396-19401 | `/* * STATIC_037: * This is samp.dll+0x15140 after +0x155E0 cached the target quaternion, * position and speed and called the exact move-speed setter. It deliberately * does not call ApplyMoveSpeed or CEntity::UpdateRwFrame. */` | comment, no code |
| runtime_bridge.c:19402-19407 | `if (!remote_vehicle_entity_is_added_compat(vehicle)) { return gta_entity_write_position_preserve_speed_compat( vehicle, target_position) ? SAMP_REMOTE_VEHICLE_POSITION_NOT_ADDED : SAMP_REMOTE_VEHICLE_POSITION_FAILED; }` | NOT FOUND IN INSPECTED FILES: engine counterpart of CEntity+0xB4 world link (Entity.h has no such field); gate left uncopied, DIFFERENT |
| runtime_bridge.c:19408 | `if (decision == SAMP_REMOTE_VEHICLE_DECISION_NOOP) {` | COPIED/ADAPTED: SampGame.inc:997 |
| runtime_bridge.c:19409 | `return SAMP_REMOTE_VEHICLE_POSITION_NOOP;` | COPIED/ADAPTED: SampGame.inc:998 |
| runtime_bridge.c:19410 | `}` | COPIED/ADAPTED: SampGame.inc:999 |
| runtime_bridge.c:19412 | `if (decision == SAMP_REMOTE_VEHICLE_DECISION_SNAP) {` | COPIED/ADAPTED: SampGame.inc:1000 |
| runtime_bridge.c:19413 | `if (!gta_entity_write_position_preserve_speed_compat(` | COPIED/ADAPTED: SampGame.inc:1001 |
| runtime_bridge.c:19414 | `vehicle, target_position) \|\|` | COPIED/ADAPTED: SampGame.inc:1002 |
| runtime_bridge.c:19415 | `!gta_entity_write_move_speed_compat(vehicle, target_speed)) {` | COPIED/ADAPTED: SampGame.inc:1003 |
| runtime_bridge.c:19416 | `return SAMP_REMOTE_VEHICLE_POSITION_FAILED;` | COPIED/ADAPTED: SampGame.inc:1004 |
| runtime_bridge.c:19417 | `}` | COPIED/ADAPTED: SampGame.inc:1005 |
| runtime_bridge.c:19418 | `return SAMP_REMOTE_VEHICLE_POSITION_SNAP;` | COPIED/ADAPTED: SampGame.inc:1006 |
| runtime_bridge.c:19419 | `}` | COPIED/ADAPTED: SampGame.inc:1007 |
| runtime_bridge.c:19421 | `if (should_write_correction &&` | COPIED/ADAPTED: SampGame.inc:1008 |
| runtime_bridge.c:19422 | `!gta_entity_write_move_speed_compat(vehicle, corrected_speed)) {` | COPIED/ADAPTED: SampGame.inc:1009 |
| runtime_bridge.c:19423 | `return SAMP_REMOTE_VEHICLE_POSITION_FAILED;` | COPIED/ADAPTED: SampGame.inc:1010 |
| runtime_bridge.c:19424 | `}` | COPIED/ADAPTED: SampGame.inc:1011 |
| runtime_bridge.c:19425 | `return SAMP_REMOTE_VEHICLE_POSITION_CORRECT;` | COPIED/ADAPTED: SampGame.inc:1012 |
| runtime_bridge.c:19426 | `}` | COPIED/ADAPTED: SampGame.inc:1013 |

### Helpers 39676-39900

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| runtime_bridge.c:39676-39677 | `static int gta_entity_write_position_preserve_speed_compat( uintptr_t entity, const float position[3]) {` | COPIED/ADAPTED: SampGame.inc:948 |
| runtime_bridge.c:39678 | `uintptr_t matrix = 0u;` | DIFFERENT: Windows pointer-range and writability checks not copied |
| runtime_bridge.c:39680-39681 | `if (position == NULL \|\| entity < 0x10000u \|\| entity >= 0x80000000u \|\| !isfinite(position[0]) \|\| !isfinite(position[1]) \|\|` | COPIED/ADAPTED: SampGame.inc:949 |
| runtime_bridge.c:39682 | `!isfinite(position[2]) \|\|` | COPIED/ADAPTED: SampGame.inc:950 |
| runtime_bridge.c:39683-39684 | `!memory_is_readable_compat( (const void *)(entity + SAMP_PED_OFFSET_MATRIX), sizeof(matrix))) {` | DIFFERENT: Windows pointer-range and writability checks not copied |
| runtime_bridge.c:39685 | `return 0;` | COPIED/ADAPTED: SampGame.inc:951 |
| runtime_bridge.c:39686 | `}` | COPIED/ADAPTED: SampGame.inc:952 |
| runtime_bridge.c:39687-39688 | `memcpy(&matrix, (const void *)(entity + SAMP_PED_OFFSET_MATRIX), sizeof(matrix));` | COPIED/ADAPTED: SampGame.inc:953 |
| runtime_bridge.c:39689-39694 | `if (matrix < 0x10000u \|\| matrix >= 0x80000000u \|\| !memory_is_writable_compat( (void *)(matrix + SAMP_MATRIX_OFFSET_POS), sizeof(float) * 3u)) { return 0; }` | DIFFERENT: Windows pointer-range and writability checks not copied |
| runtime_bridge.c:39696-39702 | `/* * STATIC_037: * samp.dll+0x9EBC0 copies the complete matrix basis/position without * advancing physics and without CEntity::UpdateRwFrame. Packet 200's * +0x15140 path changes only the position in a previously fetched matrix, * so preserve the existing basis and CPhysical move speed here. */` | comment, no code |
| runtime_bridge.c:39703-39704 | `memcpy((void *)(matrix + SAMP_MATRIX_OFFSET_POS), position, sizeof(float) * 3u);` | COPIED/ADAPTED: SampGame.inc:954, SampGame.inc:955, SampGame.inc:956 |
| runtime_bridge.c:39705 | `return 1;` | COPIED/ADAPTED: SampGame.inc:957 |
| runtime_bridge.c:39706 | `}` | COPIED/ADAPTED: SampGame.inc:958 |
| runtime_bridge.c:39862 | `static int gta_entity_read_position_compat(uintptr_t entity, float *x, float *y, float *z) {` | COPIED/ADAPTED: SampGame.inc:938 |
| runtime_bridge.c:39863 | `uintptr_t matrix = 0;` | DIFFERENT: matrix pointer / simple-position branch (39869-39881) not copied, engine vehicles always have a matrix |
| runtime_bridge.c:39865 | `if (x == NULL \|\| y == NULL \|\| z == NULL \|\| entity < 0x10000u \|\| entity >= 0x80000000u) {` | COPIED/ADAPTED: SampGame.inc:939 |
| runtime_bridge.c:39866 | `return 0;` | COPIED/ADAPTED: SampGame.inc:940 |
| runtime_bridge.c:39867 | `}` | COPIED/ADAPTED: SampGame.inc:941 |
| runtime_bridge.c:39869-39881 | `if (!memory_is_readable_compat((const void *)(entity + SAMP_PED_OFFSET_MATRIX), sizeof(matrix))) { return 0; } memcpy(&matrix, (const void *)(entity + SAMP_PED_OFFSET_MATRIX), sizeof(matrix)); if (matrix < 0x10000u \|\| matrix >= 0x80000000u) { if (!memory_is_readable_compat((const void *)(entity + SAMP_ENTITY_OFFSET_SIMPLE_POS), sizeof(float) * 3u)) { return 0; } memcpy(x, (const void *)(entity + SAMP_ENTITY_OFFSET_SIMPLE_POS), sizeof(*x)); memcpy(y, (const void *)(entity + SAMP_ENTITY_OFFSET_SIMPLE_POS + sizeof(float)), sizeof(*y)); memcpy(z, (const void *)(entity + SAMP_ENTITY_OFFSET_SIMPLE_POS + sizeof(float) * 2u), sizeof(*z)); return isfinite(*x) && isfinite(*y) && isfinite(*z); }` | DIFFERENT: matrix pointer / simple-position branch (39869-39881) not copied, engine vehicles always have a matrix |
| runtime_bridge.c:39882 | `if (!memory_is_readable_compat((const void *)(matrix + SAMP_MATRIX_OFFSET_POS), sizeof(float) * 3u)) return 0;` | COPIED/ADAPTED: SampGame.inc:4159 |
| runtime_bridge.c:39883 | `memcpy(x, (const void *)(matrix + SAMP_MATRIX_OFFSET_POS), sizeof(*x));` | COPIED/ADAPTED: SampGame.inc:942, SampGame.inc:943, SampGame.inc:3437, SampGame.inc:4159, SampGame.inc:4160 |
| runtime_bridge.c:39884 | `memcpy(y, (const void *)(matrix + SAMP_MATRIX_OFFSET_POS + sizeof(float)), sizeof(*y));` | COPIED/ADAPTED: SampGame.inc:942, SampGame.inc:944, SampGame.inc:3437, SampGame.inc:4159, SampGame.inc:4160 |
| runtime_bridge.c:39885 | `memcpy(z, (const void *)(matrix + SAMP_MATRIX_OFFSET_POS + (sizeof(float) * 2u)), sizeof(*z));` | COPIED/ADAPTED: SampGame.inc:942, SampGame.inc:945, SampGame.inc:3437, SampGame.inc:4159, SampGame.inc:4160 |
| runtime_bridge.c:39886 | `return isfinite(*x) && isfinite(*y) && isfinite(*z);` | COPIED/ADAPTED: SampGame.inc:946, SampGame.inc:3438, SampGame.inc:4161 |
| runtime_bridge.c:39887 | `}` | COPIED/ADAPTED: SampGame.inc:947 |
| runtime_bridge.c:39889 | `static int gta_entity_write_move_speed_compat(uintptr_t entity, const float speed[3]) {` | COPIED/ADAPTED: SampGame.inc:930 |
| runtime_bridge.c:39890 | `if (speed == NULL \|\| entity < 0x10000u \|\| entity >= 0x80000000u \|\|` | COPIED/ADAPTED: SampGame.inc:931 |
| runtime_bridge.c:39891 | `!isfinite(speed[0]) \|\| !isfinite(speed[1]) \|\| !isfinite(speed[2]) \|\|` | COPIED/ADAPTED: SampGame.inc:932, SampGame.inc:4178, SampGame.inc:4199 |
| runtime_bridge.c:39892-39893 | `!memory_is_writable_compat((void *)(entity + SAMP_ENTITY_OFFSET_MOVE_SPEED), sizeof(float) * 3u)) {` | MISSING |
| runtime_bridge.c:39894 | `return 0;` | COPIED/ADAPTED: SampGame.inc:933 |
| runtime_bridge.c:39895 | `}` | COPIED/ADAPTED: SampGame.inc:934 |
| runtime_bridge.c:39897 | `memcpy((void *)(entity + SAMP_ENTITY_OFFSET_MOVE_SPEED), speed, sizeof(float) * 3u);` | COPIED/ADAPTED: SampGame.inc:935, SampGame.inc:4179, SampGame.inc:4202 |
| runtime_bridge.c:39898 | `return 1;` | COPIED/ADAPTED: SampGame.inc:936 |
| runtime_bridge.c:39899 | `}` | COPIED/ADAPTED: SampGame.inc:937 |

### remote_vehicle_playback_compat.h 8-144

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| remote_vehicle_playback_compat.h:8 | `#define SAMP_REMOTE_VEHICLE_POSITION_EPSILON 0.05f` | COPIED/ADAPTED: SampGame.inc:863 |
| remote_vehicle_playback_compat.h:9 | `#define SAMP_REMOTE_VEHICLE_POSITION_SNAP_XY 8.0f` | COPIED/ADAPTED: SampGame.inc:864 |
| remote_vehicle_playback_compat.h:10 | `#define SAMP_REMOTE_VEHICLE_POSITION_SNAP_Z 0.5f` | COPIED/ADAPTED: SampGame.inc:865 |
| remote_vehicle_playback_compat.h:11 | `#define SAMP_REMOTE_VEHICLE_POSITION_SNAP_Z_AIR_WATER 2.0f` | COPIED/ADAPTED: SampGame.inc:866 |
| remote_vehicle_playback_compat.h:12 | `#define SAMP_REMOTE_VEHICLE_POSITION_CORRECTION 0.06f` | COPIED/ADAPTED: SampGame.inc:867 |
| remote_vehicle_playback_compat.h:13 | `#define SAMP_REMOTE_VEHICLE_CORRECTED_SPEED_EPSILON 0.01f` | COPIED/ADAPTED: SampGame.inc:868 |
| remote_vehicle_playback_compat.h:14-18 | `#define SAMP_REMOTE_VEHICLE_TURN_SPEED_LIMIT 0.02f #define SAMP_REMOTE_VEHICLE_QUATERNION_SLERP 0.75f #define SAMP_REMOTE_TRAILER_POSITION_EPSILON 0.5f #define SAMP_REMOTE_TRAILER_POSITION_SNAP_XY 6.0f #define SAMP_REMOTE_TRAILER_POSITION_SNAP_Z 3.0f` | MISSING: constants for turn speed, slerp and trailers, unused by the copied part |
| remote_vehicle_playback_compat.h:20 | `typedef enum samp_remote_vehicle_position_decision_compat {` | COPIED/ADAPTED: SampGame.inc:869 |
| remote_vehicle_playback_compat.h:21 | `SAMP_REMOTE_VEHICLE_DECISION_INVALID = 0,` | COPIED/ADAPTED: SampGame.inc:870 |
| remote_vehicle_playback_compat.h:22 | `SAMP_REMOTE_VEHICLE_DECISION_NOOP,` | COPIED/ADAPTED: SampGame.inc:871 |
| remote_vehicle_playback_compat.h:23 | `SAMP_REMOTE_VEHICLE_DECISION_CORRECT,` | COPIED/ADAPTED: SampGame.inc:872 |
| remote_vehicle_playback_compat.h:24 | `SAMP_REMOTE_VEHICLE_DECISION_SNAP` | COPIED/ADAPTED: SampGame.inc:873 |
| remote_vehicle_playback_compat.h:25 | `} samp_remote_vehicle_position_decision_compat;` | COPIED/ADAPTED: SampGame.inc:874 |
| remote_vehicle_playback_compat.h:27-88 | `typedef enum samp_remote_trailer_position_decision_compat { SAMP_REMOTE_TRAILER_DECISION_INVALID = 0, SAMP_REMOTE_TRAILER_DECISION_TRANSITION, SAMP_REMOTE_TRAILER_DECISION_NOOP, SAMP_REMOTE_TRAILER_DECISION_CORRECT, SAMP_REMOTE_TRAILER_DECISION_SNAP } samp_remote_trailer_position_decision_compat; /* * OBSERVED_037 + PROBE_TRACE: * A Packet-210 association transition is distinct from ordinary positional * correction. R5 calls SetTowLink and then publishes the exact Packet-210 * transform even when the position sampled before SetTowLink was inside the * normal 0.5-m deadband. */ static inline samp_remote_trailer_position_decision_compat samp_remote_trailer_position_decision_r5( const float current_position[3], const float target_position[3], int association_transition, float delta_out[3]) { unsigned int i = 0u; if (current_position == NULL \|\| target_position == NULL \|\| delta_out == NULL) { return SAMP_REMOTE_TRAILER_DECISION_INVALID; } for (i = 0u; i < 3u; ++i) { if (!isfinite(current_position[i]) \|\| !isfinite(target_position[i])) { return SAMP_REMOTE_TRAILER_DECISION_INVALID; } delta_out[i] = target_position[i] - current_position[i]; } if (association_transition) { return SAMP_REMOTE_TRAILER_DECISION_TRANSITION; } if (fabsf(delta_out[0]) <= SAMP_REMOTE_TRAILER_POSITION_EPSILON && fabsf(delta_out[1]) <= SAMP_REMOTE_TRAILER_POSITION_EPSILON && fabsf(delta_out[2]) <= SAMP_REMOTE_TRAILER_POSITION_EPSILON) { return SAMP_REMOTE_TRAILER_DECISION_NOOP; } if (fabsf(delta_out[0]) > SAMP_REMOTE_TRAILER_POSITION_SNAP_XY \|\| fabsf(delta_out[1]) > SAMP_REMOTE_TRAILER_POSITION_SNAP_XY \|\| fabsf(delta_out[2]) > SAMP_REMOTE_TRAILER_POSITION_SNAP_Z) { return SAMP_REMOTE_TRAILER_DECISION_SNAP; } return SAMP_REMOTE_TRAILER_DECISION_CORRECT; } static inline const char *samp_remote_trailer_position_decision_name( samp_remote_trailer_position_decision_compat decision) { switch (decision) { case SAMP_REMOTE_TRAILER_DECISION_TRANSITION: return "transition"; case SAMP_REMOTE_TRAILER_DECISION_NOOP: return "noop"; case SAMP_REMOTE_TRAILER_DECISION_CORRECT: return "correct"; case SAMP_REMOTE_TRAILER_DECISION_SNAP: return "snap"; default: return "invalid"; } }` | MISSING: trailer decision, separate item |
| remote_vehicle_playback_compat.h:90-94 | `/* * STATIC_037: * Pure math extracted from samp.dll+0x15140. The caller owns the preceding * exact move-speed setter and the not-added/full-matrix branches. */` | comment, no code |
| remote_vehicle_playback_compat.h:95 | `static inline samp_remote_vehicle_position_decision_compat` | COPIED/ADAPTED: SampGame.inc:883 |
| remote_vehicle_playback_compat.h:96 | `samp_remote_vehicle_position_decision_r5(` | COPIED/ADAPTED: SampGame.inc:884 |
| remote_vehicle_playback_compat.h:97 | `const float current_position[3], const float target_position[3],` | COPIED/ADAPTED: SampGame.inc:885 |
| remote_vehicle_playback_compat.h:98 | `const float target_speed[3], float snap_z, float delta_out[3],` | COPIED/ADAPTED: SampGame.inc:886 |
| remote_vehicle_playback_compat.h:99 | `float corrected_speed_out[3], int *write_corrected_speed_out) {` | COPIED/ADAPTED: SampGame.inc:887 |
| remote_vehicle_playback_compat.h:100 | `unsigned int i = 0u;` | COPIED/ADAPTED: SampGame.inc:888 |
| remote_vehicle_playback_compat.h:101 | `int write_corrected_speed = 0;` | COPIED/ADAPTED: SampGame.inc:889 |
| remote_vehicle_playback_compat.h:103 | `if (current_position == NULL \|\| target_position == NULL \|\|` | COPIED/ADAPTED: SampGame.inc:890 |
| remote_vehicle_playback_compat.h:104 | `target_speed == NULL \|\| delta_out == NULL \|\|` | COPIED/ADAPTED: SampGame.inc:891 |
| remote_vehicle_playback_compat.h:105 | `corrected_speed_out == NULL \|\|` | COPIED/ADAPTED: SampGame.inc:892 |
| remote_vehicle_playback_compat.h:106 | `write_corrected_speed_out == NULL \|\| !isfinite(snap_z) \|\|` | COPIED/ADAPTED: SampGame.inc:893 |
| remote_vehicle_playback_compat.h:107 | `snap_z <= 0.0f) {` | COPIED/ADAPTED: SampGame.inc:894 |
| remote_vehicle_playback_compat.h:108 | `return SAMP_REMOTE_VEHICLE_DECISION_INVALID;` | COPIED/ADAPTED: SampGame.inc:895 |
| remote_vehicle_playback_compat.h:109 | `}` | COPIED/ADAPTED: SampGame.inc:896 |
| remote_vehicle_playback_compat.h:110 | `for (i = 0u; i < 3u; ++i) {` | COPIED/ADAPTED: SampGame.inc:897 |
| remote_vehicle_playback_compat.h:111 | `if (!isfinite(current_position[i]) \|\|` | COPIED/ADAPTED: SampGame.inc:898 |
| remote_vehicle_playback_compat.h:112 | `!isfinite(target_position[i]) \|\| !isfinite(target_speed[i])) {` | COPIED/ADAPTED: SampGame.inc:899 |
| remote_vehicle_playback_compat.h:113 | `return SAMP_REMOTE_VEHICLE_DECISION_INVALID;` | COPIED/ADAPTED: SampGame.inc:900 |
| remote_vehicle_playback_compat.h:114 | `}` | COPIED/ADAPTED: SampGame.inc:901 |
| remote_vehicle_playback_compat.h:115 | `delta_out[i] = target_position[i] - current_position[i];` | COPIED/ADAPTED: SampGame.inc:902 |
| remote_vehicle_playback_compat.h:116 | `}` | COPIED/ADAPTED: SampGame.inc:903 |
| remote_vehicle_playback_compat.h:117 | `memcpy(corrected_speed_out, target_speed,` | COPIED/ADAPTED: SampGame.inc:904 |
| remote_vehicle_playback_compat.h:118 | `sizeof(float) * 3u);` | COPIED/ADAPTED: SampGame.inc:905 |
| remote_vehicle_playback_compat.h:119 | `*write_corrected_speed_out = 0;` | COPIED/ADAPTED: SampGame.inc:906 |
| remote_vehicle_playback_compat.h:121 | `if (fabsf(delta_out[0]) <= SAMP_REMOTE_VEHICLE_POSITION_EPSILON &&` | COPIED/ADAPTED: SampGame.inc:907 |
| remote_vehicle_playback_compat.h:122 | `fabsf(delta_out[1]) <= SAMP_REMOTE_VEHICLE_POSITION_EPSILON &&` | COPIED/ADAPTED: SampGame.inc:908 |
| remote_vehicle_playback_compat.h:123 | `fabsf(delta_out[2]) <= SAMP_REMOTE_VEHICLE_POSITION_EPSILON) {` | COPIED/ADAPTED: SampGame.inc:909 |
| remote_vehicle_playback_compat.h:124 | `return SAMP_REMOTE_VEHICLE_DECISION_NOOP;` | COPIED/ADAPTED: SampGame.inc:910 |
| remote_vehicle_playback_compat.h:125 | `}` | COPIED/ADAPTED: SampGame.inc:911 |
| remote_vehicle_playback_compat.h:126 | `if (fabsf(delta_out[0]) > SAMP_REMOTE_VEHICLE_POSITION_SNAP_XY \|\|` | COPIED/ADAPTED: SampGame.inc:912 |
| remote_vehicle_playback_compat.h:127 | `fabsf(delta_out[1]) > SAMP_REMOTE_VEHICLE_POSITION_SNAP_XY \|\|` | COPIED/ADAPTED: SampGame.inc:913 |
| remote_vehicle_playback_compat.h:128 | `fabsf(delta_out[2]) > snap_z) {` | COPIED/ADAPTED: SampGame.inc:914 |
| remote_vehicle_playback_compat.h:129 | `return SAMP_REMOTE_VEHICLE_DECISION_SNAP;` | COPIED/ADAPTED: SampGame.inc:915 |
| remote_vehicle_playback_compat.h:130 | `}` | COPIED/ADAPTED: SampGame.inc:916 |
| remote_vehicle_playback_compat.h:132 | `for (i = 0u; i < 3u; ++i) {` | COPIED/ADAPTED: SampGame.inc:917 |
| remote_vehicle_playback_compat.h:133 | `if (fabsf(delta_out[i]) > SAMP_REMOTE_VEHICLE_POSITION_EPSILON) {` | COPIED/ADAPTED: SampGame.inc:918 |
| remote_vehicle_playback_compat.h:134 | `corrected_speed_out[i] +=` | COPIED/ADAPTED: SampGame.inc:919 |
| remote_vehicle_playback_compat.h:135 | `delta_out[i] * SAMP_REMOTE_VEHICLE_POSITION_CORRECTION;` | COPIED/ADAPTED: SampGame.inc:920 |
| remote_vehicle_playback_compat.h:136 | `}` | COPIED/ADAPTED: SampGame.inc:921 |
| remote_vehicle_playback_compat.h:137 | `if (fabsf(corrected_speed_out[i]) >` | COPIED/ADAPTED: SampGame.inc:922 |
| remote_vehicle_playback_compat.h:138 | `SAMP_REMOTE_VEHICLE_CORRECTED_SPEED_EPSILON) {` | COPIED/ADAPTED: SampGame.inc:923 |
| remote_vehicle_playback_compat.h:139 | `write_corrected_speed = 1;` | COPIED/ADAPTED: SampGame.inc:924 |
| remote_vehicle_playback_compat.h:140 | `}` | COPIED/ADAPTED: SampGame.inc:925 |
| remote_vehicle_playback_compat.h:141 | `}` | COPIED/ADAPTED: SampGame.inc:926 |
| remote_vehicle_playback_compat.h:142 | `*write_corrected_speed_out = write_corrected_speed;` | COPIED/ADAPTED: SampGame.inc:927 |
| remote_vehicle_playback_compat.h:143 | `return SAMP_REMOTE_VEHICLE_DECISION_CORRECT;` | COPIED/ADAPTED: SampGame.inc:928 |
| remote_vehicle_playback_compat.h:144 | `}` | COPIED/ADAPTED: SampGame.inc:929 |

### Departures from the notice (all on the safe side)

- The PORT-ONLY dirty branch (SET_POS / SET_Z_ANGLE / SET_HEALTH RPC handling) is KEPT. libsamp handles those RPCs in other functions, so removing it would break them.
- SampVehSetQuat and UpdateRwFrame are KEPT every frame. libsamp 19429 only stores the quaternion (19485-19486); it is applied outside this function, so the port has no copy of that path.
- Removed per-frame writes: SetPosition, m_vecMoveSpeed and m_nHealth (replaced by the latched block).
- Not copied, NOT FOUND: the "added to world" gate 19402-19407 and 19340-19355.

### PASSENGER_V3 (from the earlier MAP)

PORT-ONLY PASSENGER_V3 (approved): `v->pDriver != me` in SampVehicles (was `v != me->m_pMyVehicle`). Reason for keeping a driver skip: the port re-applies cached state. libsamp applies the sync whether or not the local player occupies the vehicle.

