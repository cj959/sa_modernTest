# apply_multiplayer_session_bridge_compat spawn finalize, libsamp 46339-46527 (SPAWNFIN_V1)

libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 3d9057dceca775f0e1aae7fce664350d6adcce95 + this patch. Helper ranges read: 38982-38992, 39583-39617, 45885-45893.
Port lines are in the PATCHED files. Status for the whole range stays IN PROGRESS; only the rows marked COPIED/ADAPTED changed.

Flag: PORT-ONLY SPAWNFIN (g_spawnfin samp_net_ios.cpp:100, set samp_net_ios.cpp:969, taken samp_net_ios.cpp:2014-2021, consumed SampGame.inc:3596-3612). Approved by the user as PORT-ONLY.

| libsamp line | statement (verbatim) | status | port line / reason |
|---|---|---|---|
| 46339 | `if (ped != 0u && spawn_ready && has_spawn_info && spawn_info_seq != 0 && spawn_info_seq != finalized_spawn_seq) {` | DIFFERENT | port gate samp_net_ios.cpp:960 `if (!g_spawned && g_step >= 3)`; equivalence to libsamp gate NOT CHECKED, not substituted |
| 46340 | `const uint8_t no_fade_patch[3] = {0xC2u, 0x08u, 0x00u};` | SKIPPED | item G no_fade patch, x86 bytes (rule 6) |
| 46341 | `float health = 100.0f;` | MISSING | health local, only used by 46380 |
| 46342 | `int32_t spawn_skin = g_runtime.raknet_spawn_skin;` | DIFFERENT | spawn skin: port queues it at samp_net_ios.cpp:1638-1661 (limits 0..311, not 74 at :1651), applied by SampApplyLocalLook SampGame.inc:2671-2736; model-info and env gate 31874 see ledger_maps/gta_player_ped_set_loaded_model_direct_compat.md |
| 46343 | `uintptr_t spawn_skin_model_info = object_compat_model_info_ptr(spawn_skin);` | DIFFERENT | spawn skin: port queues it at samp_net_ios.cpp:1638-1661 (limits 0..311, not 74 at :1651), applied by SampApplyLocalLook SampGame.inc:2671-2736; model-info and env gate 31874 see ledger_maps/gta_player_ped_set_loaded_model_direct_compat.md |
| 46344 | `int spawn_skin_apply = spawn_skin >= 0 && spawn_skin_model_info != 0u &&` | DIFFERENT | spawn skin: port queues it at samp_net_ios.cpp:1638-1661 (limits 0..311, not 74 at :1651), applied by SampApplyLocalLook SampGame.inc:2671-2736; model-info and env gate 31874 see ledger_maps/gta_player_ped_set_loaded_model_direct_compat.md |
| 46345 | `local_spawn_skin_apply_enabled_compat();` | DIFFERENT | spawn skin: port queues it at samp_net_ios.cpp:1638-1661 (limits 0..311, not 74 at :1651), applied by SampApplyLocalLook SampGame.inc:2671-2736; model-info and env gate 31874 see ledger_maps/gta_player_ped_set_loaded_model_direct_compat.md |
| 46346 | `int spawn_skin_applied = 0;` | DIFFERENT | spawn skin: port queues it at samp_net_ios.cpp:1638-1661 (limits 0..311, not 74 at :1651), applied by SampApplyLocalLook SampGame.inc:2671-2736; model-info and env gate 31874 see ledger_maps/gta_player_ped_set_loaded_model_direct_compat.md |
| 46353 | `g_runtime.object_create_hold_until_tick = GetTickCount() + SAMP_OBJECT_COMPAT_POST_SPAWN_HOLD_MS;` | MISSING | item E, object hold and scene flags, no port mechanism |
| 46354 | `InterlockedExchange(&g_runtime.mp_session_class_scene_player_pos_seq, 0);` | MISSING | item E, object hold and scene flags, no port mechanism |
| 46355 | `InterlockedExchange(&g_runtime.mp_session_scene_loaded, 0);` | MISSING | item E, object hold and scene flags, no port mechanism |
| 46356 | `InterlockedExchange(&g_runtime.mp_session_spawn_finalized, 1);` | MISSING | item E, object hold and scene flags, no port mechanism |
| 46357 | `InterlockedExchange(&g_runtime.mp_session_finalized_spawn_seq, spawn_info_seq);` | MISSING | item E, object hold and scene flags, no port mechanism |
| 46358 | `InterlockedExchange(&g_runtime.mp_session_post_spawn_camera_restored, 0);` | MISSING | item E, object hold and scene flags, no port mechanism |
| 46359 | `g_runtime.mp_session_spawn_finalize_tick = GetTickCount();` | MISSING | item E, object hold and scene flags, no port mechanism |
| 46361 | `runtime_tracef("mp_session_bridge: spawn_finalize_begin seq=%ld previous=%ld outcome=%ld skin=%ld "` | SKIPPED | trace log |
| 46362 | `"skin_model_info=0x%08lx skin_apply=%d skin_env=%s evidence=PROBE_TRACE,TODO_VERIFY",` | SKIPPED | trace log |
| 46363 | `(long)spawn_info_seq, (long)finalized_spawn_seq, (long)spawn_outcome, (long)spawn_skin,` | SKIPPED | trace log |
| 46364 | `(unsigned long)spawn_skin_model_info, spawn_skin_apply,` | SKIPPED | trace log |
| 46365 | `SAMP_LOCAL_SPAWN_SKIN_APPLY_ENV);` | SKIPPED | trace log |
| 46366 | `log_camera_mode_compat("spawn_finalize_begin");` | SKIPPED | trace log |
| 46374 | `write_game_u8(SAMP_ADDR_GAME_STARTED, 0u);` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46375 | `write_game_u8(SAMP_ADDR_STARTGAME, 0u);` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46376 | `write_game_u8(SAMP_ADDR_MENU, 0u);` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46377 | `write_game_u8(SAMP_ADDR_MENU2, 0u);` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46378 | `write_game_u8(SAMP_ADDR_MENU3, 0u);` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46379 | `(void)scoreboard_compat_write_hud_if_unowned(1u, 0u);` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46380 | `memcpy((void *)(ped + SAMP_PED_OFFSET_HEALTH), &health, sizeof(health));` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46381 | `textdraw_compat_clear_select_mode("spawn_finalize");` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46382 | `if (!scoreboard_compat_cursor_owned()) {` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46383 | `ui_compat_release_game_mouse("spawn_finalize");` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46384 | `} else {` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46385 | `runtime_tracef("ui_mouse: preserve scoreboard cursor reason=spawn_finalize "` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46386 | `"evidence=STATIC_037:samp.dll+0x6F3D0,+0x6E9E0,PROBE_TRACE");` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46387 | `}` | MISSING | entry/game_started/HUD/mouse state writes, not offered, not in A-D |
| 46389 | `if (has_spawn_info) {` | DIFFERENT | scene prep 04E4(x,y): port SampGame.inc RequestCollision at 3594 (earlier ledger note, line by line NOT CHECKED) |
| 46397 | `gta_prepare_scene_at_compat("spawn", target_pos[0], target_pos[1],` | DIFFERENT | scene prep 04E4(x,y): port SampGame.inc RequestCollision at 3594 (earlier ledger note, line by line NOT CHECKED) |
| 46398 | `target_z, -1);` | DIFFERENT | scene prep 04E4(x,y): port SampGame.inc RequestCollision at 3594 (earlier ledger note, line by line NOT CHECKED) |
| 46400 | `write_game_u8(SAMP_ADDR_GAME_STARTED, 0u);` | MISSING | entry/game_started/HUD writes |
| 46401 | `write_game_u8(SAMP_ADDR_STARTGAME, 0u);` | MISSING | entry/game_started/HUD writes |
| 46402 | `write_game_u8(SAMP_ADDR_MENU, 0u);` | MISSING | entry/game_started/HUD writes |
| 46403 | `write_game_u8(SAMP_ADDR_MENU2, 0u);` | MISSING | entry/game_started/HUD writes |
| 46404 | `write_game_u8(SAMP_ADDR_MENU3, 0u);` | MISSING | entry/game_started/HUD writes |
| 46405 | `(void)scoreboard_compat_write_hud_if_unowned(1u, 0u);` | MISSING | entry/game_started/HUD writes |
| 46409 | `g_runtime.object_create_hold_until_tick = GetTickCount() + SAMP_OBJECT_COMPAT_POST_SPAWN_HOLD_MS;` | MISSING | items E and F, closing brace |
| 46410 | `InterlockedExchange(&g_runtime.mp_session_scene_loaded, 1);` | MISSING | items E and F, closing brace |
| 46411 | `runtime_tracef("object: spawn_scene_ready spawn_seq=%ld hold_ms=%lu "` | MISSING | items E and F, closing brace |
| 46412 | `"evidence=PROBE_TRACE,GTA_REVERSED_REF,INFERRED,TODO_VERIFY",` | MISSING | items E and F, closing brace |
| 46413 | `(long)spawn_info_seq, (unsigned long)SAMP_OBJECT_COMPAT_POST_SPAWN_HOLD_MS);` | MISSING | items E and F, closing brace |
| 46414 | `samp_asset_warm_custom_assets_compat("spawn_finalize");` | MISSING | items E and F, closing brace |
| 46415 | `samp_asset_process_pending_registrations_compat("spawn_finalize");` | MISSING | items E and F, closing brace |
| 46416 | `}` | MISSING | items E and F, closing brace |
| 46418 | `if (has_spawn_info) {` | DIFFERENT | gate has_spawn_info; port flag samp_net_ios.cpp:969 set unconditionally in the first-spawn block; equivalence NOT CHECKED |
| 46424 | `runtime_tracef("mp_session_bridge: spawn_stream_begin seq=%ld pos=(%.3f,%.3f,%.3f) rot=%.3f "` | SKIPPED | trace log |
| 46425 | `"evidence=STATIC_037,PROBE_TRACE,TODO_VERIFY",` | SKIPPED | trace log |
| 46426 | `(long)spawn_info_seq, (double)target_pos[0], (double)target_pos[1], (double)target_pos[2],` | SKIPPED | trace log |
| 46427 | `(double)target_angle);` | SKIPPED | trace log |
| 46428 | `(void)gta_refresh_streaming_at_compat("spawn", target_pos[0], target_pos[1]);` | DIFFERENT | port RefreshStreamingAt equivalent exists (RequestCollision, SampGame.inc:3594); line by line NOT CHECKED |
| 46429 | `(void)gta_restart_if_wasted_at_compat("spawn", target_pos[0], target_pos[1], target_pos[2], target_angle);` | DIFFERENT (ADAPTED) | 0x016C is index 364 COMMAND_ADD_HOSPITAL_RESTART (commands.h:373); body script2.cpp:257-265 copied at SampGame.inc:3599-3607 (helper 38982-38992 line 38983); args from samp_net_ios.cpp:2020-2021 via take, NOT target_pos; trace 38989 SKIPPED |
| 46430 | `if (spawn_skin_apply) {` | DIFFERENT | corrected 2026-12-14: port applies the spawn skin through SampApplyLocalLook SampGame.inc:2695-2733 (request, wait, DeleteRwObject, SetModelIndex), not at finalize time; order vs A/B/C NOT CHECKED; see skin MAP |
| 46431 | `spawn_skin_applied =` | DIFFERENT | corrected 2026-12-14: port applies the spawn skin through SampApplyLocalLook SampGame.inc:2695-2733 (request, wait, DeleteRwObject, SetModelIndex), not at finalize time; order vs A/B/C NOT CHECKED; see skin MAP |
| 46432 | `gta_player_ped_set_loaded_model_direct_compat(` | DIFFERENT | corrected 2026-12-14: port applies the spawn skin through SampApplyLocalLook SampGame.inc:2695-2733 (request, wait, DeleteRwObject, SetModelIndex), not at finalize time; order vs A/B/C NOT CHECKED; see skin MAP |
| 46433 | `ped, spawn_skin, "spawn_skin");` | DIFFERENT | corrected 2026-12-14: port applies the spawn skin through SampApplyLocalLook SampGame.inc:2695-2733 (request, wait, DeleteRwObject, SetModelIndex), not at finalize time; order vs A/B/C NOT CHECKED; see skin MAP |
| 46434 | `}` | DIFFERENT | corrected 2026-12-14: port applies the spawn skin through SampApplyLocalLook SampGame.inc:2695-2733 (request, wait, DeleteRwObject, SetModelIndex), not at finalize time; order vs A/B/C NOT CHECKED; see skin MAP |
| 46435 | `runtime_tracef("mp_session_bridge: spawn_stream_end seq=%ld", (long)spawn_info_seq);` | SKIPPED | trace log / brace |
| 46436 | `}` | SKIPPED | trace log / brace |
| 46438 | `if (!patch_copy(SAMP_ADDR_CAMERA_FADE_PATCH, no_fade_patch, sizeof(no_fade_patch))) {` | SKIPPED | item G, writes x86 bytes (rule 6) |
| 46439 | `mp_bridge_record_script_failure("camera_fade_patch", (uint16_t)SAMP_ADDR_CAMERA_FADE_PATCH);` | SKIPPED | item G, writes x86 bytes (rule 6) |
| 46440 | `}` | SKIPPED | item G, writes x86 bytes (rule 6) |
| 46441 | `if (!gta_script_command_compat(0x015Au, "")) {` | DIFFERENT (ADAPTED) | 0x015A is index 346 COMMAND_RESTORE_CAMERA (commands.h:355); handler script2.cpp:170-172 TheCamera.Restore() at SampGame.inc:3608 |
| 46442 | `mp_bridge_record_script_failure("restore_camera", 0x015Au);` | DIFFERENT (ADAPTED) | 0x015A is index 346 COMMAND_RESTORE_CAMERA (commands.h:355); handler script2.cpp:170-172 TheCamera.Restore() at SampGame.inc:3608 |
| 46443 | `}` | DIFFERENT (ADAPTED) | 0x015A is index 346 COMMAND_RESTORE_CAMERA (commands.h:355); handler script2.cpp:170-172 TheCamera.Restore() at SampGame.inc:3608 |
| 46444 | `if (!gta_script_command_compat(0x02EBu, "")) {` | MISSING | 02EB and 0373 at spawn: port only runs them on camera-behind (SampGame.inc:3546-3547, SampGame.inc:3601 SetCameraDirectlyBehind); line by line NOT CHECKED |
| 46445 | `mp_bridge_record_script_failure("restore_camera_jumpcut", 0x02EBu);` | MISSING | 02EB and 0373 at spawn: port only runs them on camera-behind (SampGame.inc:3546-3547, SampGame.inc:3601 SetCameraDirectlyBehind); line by line NOT CHECKED |
| 46446 | `}` | MISSING | 02EB and 0373 at spawn: port only runs them on camera-behind (SampGame.inc:3546-3547, SampGame.inc:3601 SetCameraDirectlyBehind); line by line NOT CHECKED |
| 46447 | `if (!gta_script_command_compat(0x0373u, "")) {` | MISSING | 02EB and 0373 at spawn: port only runs them on camera-behind (SampGame.inc:3546-3547, SampGame.inc:3601 SetCameraDirectlyBehind); line by line NOT CHECKED |
| 46448 | `mp_bridge_record_script_failure("set_camera_behind_player", 0x0373u);` | MISSING | 02EB and 0373 at spawn: port only runs them on camera-behind (SampGame.inc:3546-3547, SampGame.inc:3601 SetCameraDirectlyBehind); line by line NOT CHECKED |
| 46449 | `}` | MISSING | 02EB and 0373 at spawn: port only runs them on camera-behind (SampGame.inc:3546-3547, SampGame.inc:3601 SetCameraDirectlyBehind); line by line NOT CHECKED |
| 46450 | `if (!gta_script_command_compat(0x01B4u, "ii", SAMP_GTA_PLAYER_LOCAL_ID, 1)) {` | DIFFERENT | 01B4/04D7: port SampGame.inc:3526-3543 runs on server controllable only, not tied to spawn; NOT CHECKED |
| 46451 | `mp_bridge_record_script_failure("toggle_player_controllable", 0x01B4u);` | DIFFERENT | 01B4/04D7: port SampGame.inc:3526-3543 runs on server controllable only, not tied to spawn; NOT CHECKED |
| 46452 | `}` | DIFFERENT | 01B4/04D7: port SampGame.inc:3526-3543 runs on server controllable only, not tied to spawn; NOT CHECKED |
| 46453 | `if (!gta_script_command_compat(0x04D7u, "ii", SAMP_GTA_ACTOR_LOCAL_ID, 0)) {` | DIFFERENT | 01B4/04D7: port SampGame.inc:3526-3543 runs on server controllable only, not tied to spawn; NOT CHECKED |
| 46454 | `mp_bridge_record_script_failure("unlock_actor_spawn", 0x04D7u);` | DIFFERENT | 01B4/04D7: port SampGame.inc:3526-3543 runs on server controllable only, not tied to spawn; NOT CHECKED |
| 46455 | `}` | DIFFERENT | 01B4/04D7: port SampGame.inc:3526-3543 runs on server controllable only, not tied to spawn; NOT CHECKED |
| 46456 | `if (has_spawn_info && spawn_skin >= 0 && !spawn_skin_applied) {` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46457 | `runtime_tracef(` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46458 | `"mp_session_bridge: defer_spawn_skin seq=%ld skin=%ld "` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46459 | `"model_info=0x%08lx enabled=%d "` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46460 | `"reason=model_not_ready_or_direct_apply_rejected env=%s "` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46461 | `"evidence=STATIC_037:samp.dll+0x9EF50,+0xAFF50,PROBE_TRACE,TODO_VERIFY",` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46462 | `(long)spawn_info_seq, (long)spawn_skin,` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46463 | `(unsigned long)spawn_skin_model_info, spawn_skin_apply,` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46464 | `SAMP_LOCAL_SPAWN_SKIN_APPLY_ENV);` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46465 | `}` | DIFFERENT | corrected 2026-12-14: no defer_spawn_skin trace; port requests the model SampGame.inc:2712 and logs skin_apply: requested (2715); see skin MAP |
| 46466 | `if (has_spawn_info) {` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46467 | `int i = 0;` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46468 | `for (i = 2; i >= 0; --i) {` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46469 | `int32_t weapon = g_runtime.raknet_spawn_weapons[i];` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46470 | `int32_t ammo = g_runtime.raknet_spawn_weapon_ammo[i];` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46471 | `if (weapon > 0 && ammo != 0) {` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46472 | `(void)gta_local_give_weapon_compat((uint32_t)weapon, ammo > 0 ? (uint32_t)ammo : 9999u,` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46473 | `"spawn_info");` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46474 | `}` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46475 | `}` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46476 | `}` | DIFFERENT | port SampSpawnWeapons("first_spawn") samp_net_ios.cpp:963, order and conditions NOT CHECKED |
| 46477 | `if (has_spawn_info) {` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46478 | `int teleport_ok = 0;` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46479 | `runtime_tracef("mp_session_bridge: spawn_teleport_begin seq=%ld ped=0x%08lx "` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46480 | `"pos=(%.3f,%.3f,%.3f) evidence=STATIC_037,PROBE_TRACE,TODO_VERIFY",` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46481 | `(long)spawn_info_seq, (unsigned long)ped, (double)target_pos[0], (double)target_pos[1],` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46482 | `(double)target_z);` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46483 | `teleport_ok = gta_entity_teleport_compat(ped, target_pos[0], target_pos[1], target_z);` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46484 | `if (!teleport_ok) {` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46485 | `mp_bridge_record_script_failure("spawn_teleport", 0x0000u);` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46486 | `}` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46487 | `runtime_tracef("mp_session_bridge: spawn_teleport_end seq=%ld ok=%d", (long)spawn_info_seq, teleport_ok);` | DIFFERENT | port teleport SampGame.inc:3610 gta_entity_teleport_compat(me, holdPos...) // LS:46621; z is lp[2] (= spawn z + 1, samp_net_ios.cpp:964-965) vs target_z 45888; order vs libsamp NOT CHECKED; trace and failure record MISSING |
| 46488 | `(void)gta_reset_ped_audio_attributes_compat(ped, "spawn_finalize");` | DIFFERENT (ADAPTED) | SampGame.inc:3612 m_PedSpeechAudioEntity.Initialise(me), AEPedSpeechAudioEntity.cpp:792; helper 39583-39617, ped+660 = Ped.h:313 0x294; address 0x4E68D0 equivalence NOT CHECKED; port flag is ungated (libsamp is inside has_spawn_info) |
| 46489 | `if (!gta_script_command_compat(0x0373u, "")) {` | DIFFERENT | 0373 after teleport: port SampGame.inc heading/SetCameraDirectlyBehind lines follow the teleport; NOT CHECKED |
| 46490 | `mp_bridge_record_script_failure("set_camera_behind_player_after_spawn_teleport", 0x0373u);` | DIFFERENT | 0373 after teleport: port SampGame.inc heading/SetCameraDirectlyBehind lines follow the teleport; NOT CHECKED |
| 46491 | `}` | DIFFERENT | 0373 after teleport: port SampGame.inc heading/SetCameraDirectlyBehind lines follow the teleport; NOT CHECKED |
| 46492 | `}` | DIFFERENT | 0373 after teleport: port SampGame.inc heading/SetCameraDirectlyBehind lines follow the teleport; NOT CHECKED |
| 46493 | `log_camera_mode_compat("spawn_finalize_after_camera_restore");` | SKIPPED | log_camera_mode_compat, log only |
| 46495 | `{` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46496 | `int spawn_notify_result = -1;` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46497 | `LONG respawn_pending = InterlockedCompareExchange(&g_runtime.local_respawn_pending, 0, 0);` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46499 | `if (respawn_pending != SAMP_LOCAL_RESPAWN_PENDING_APPLY &&` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46500 | `g_runtime.net_mgr.raknet_client != NULL) {` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46501 | `spawn_notify_result = samp_raknet_client_send_spawn_notification_for_seq(g_runtime.net_mgr.raknet_client,` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46502 | `(uint32_t)spawn_info_seq);` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46503 | `}` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46504 | `runtime_tracef("mp_session_bridge: spawn_notify_after_finalize seq=%ld result=%d respawn_pending=%ld",` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46505 | `(long)spawn_info_seq, spawn_notify_result, (long)respawn_pending);` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46506 | `}` | DIFFERENT | item H: port sends the notification before finalize (samp_net_ios.cpp:2874 area), restructure not approved |
| 46513 | `InterlockedExchange(&g_runtime.mp_session_applied_player_pos_seq,` | COPIED | samp_net_ios.cpp:970 g_pos_seq = s->player_pos_seq; // LS:46513-46514 |
| 46514 | `InterlockedCompareExchange(&g_runtime.raknet_player_pos_seq, 0, 0));` | COPIED | samp_net_ios.cpp:970 g_pos_seq = s->player_pos_seq; // LS:46513-46514 |
| 46515 | `InterlockedExchange(&g_runtime.mp_session_applied_player_facing_seq,` | COPIED | samp_net_ios.cpp:971 g_face_seq = s->player_facing_seq; // LS:46515-46516 |
| 46516 | `InterlockedCompareExchange(&g_runtime.raknet_player_facing_seq, 0, 0));` | COPIED | samp_net_ios.cpp:971 g_face_seq = s->player_facing_seq; // LS:46515-46516 |
| 46517 | `InterlockedExchange(&g_runtime.mp_session_teleport_count, 0);` | MISSING | teleport_count and stream_refresh_last_tick, not in approved scope |
| 46518 | `g_runtime.local_stream_refresh_last_tick = 0u;` | MISSING | teleport_count and stream_refresh_last_tick, not in approved scope |
| 46519 | `runtime_tracef("mp_session_bridge: spawn_finalize seq=%ld previous=%ld outcome=%ld info=%d team=%u skin=%ld "` | SKIPPED | trace log / brace |
| 46520 | `"pos=(%.3f,%.3f,%.3f) rot=%.3f entry=%ld game_started=%u object_hold_ms=%lu",` | SKIPPED | trace log / brace |
| 46521 | `(long)spawn_info_seq, (long)finalized_spawn_seq, (long)spawn_outcome, has_spawn_info,` | SKIPPED | trace log / brace |
| 46522 | `(unsigned)g_runtime.raknet_spawn_team,` | SKIPPED | trace log / brace |
| 46523 | `(long)g_runtime.raknet_spawn_skin, (double)target_pos[0], (double)target_pos[1],` | SKIPPED | trace log / brace |
| 46524 | `(double)target_z, (double)target_angle, (long)read_game_entry_gate_value(),` | SKIPPED | trace log / brace |
| 46525 | `(unsigned)read_game_u8(SAMP_ADDR_GAME_STARTED),` | SKIPPED | trace log / brace |
| 46526 | `(unsigned long)SAMP_OBJECT_COMPAT_POST_SPAWN_HOLD_MS);` | SKIPPED | trace log / brace |
| 46527 | `}` | SKIPPED | trace log / brace |

## Non-libsamp lines (PORT-ONLY SPAWNFIN)

- samp_net_ios.cpp:100 flag, :969 set, :2014-2021 take; SampGame.inc:69 extern, :3596-3598 and :3609 gate and braces, :3612 C gate. None of these exist in libsamp.

## NOT CHECKED

- AddHospitalRestartPoint has no bound check (MAX_RESTART_POINTS 10, restart.h:6); how many points the game already holds NOT CHECKED.
- Whether the appended hospital point changes where the player respawns at death NOT CHECKED. The death path (SampGame.inc:2495) uses OverrideNextRestart, not touched.
- 0x4E68D0 == CAEPedSpeechAudioEntity::Initialise NOT CHECKED (shape and offset match only).
- The flag is set only in the first-spawn block; respawn (samp_ios_send_respawn) does not set it, so A/B/C do not run on respawn.
- D can drop a server SetPlayerPos that arrived before the first-spawn block; libsamp comment 46508-46512 says this is intended.
