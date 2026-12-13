# MAP: send_onfoot_sync_compat (libsamp runtime_bridge.c:45647-45764, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: f8f7d9c32a2ef2916890c3e47ac7906ae599b60a. Nothing here is SAME. Only the gate and interval rows (45647, 45660-45663, 45668-45670, 45673) were worked this session; every other row is NOT CHECKED.

## Dispatcher gate (libsamp 46665-46684, apply_multiplayer_session_bridge_compat), the caller of send_onfoot_sync_compat
| libsamp line | statement | port / status |
|---|---|---|
| 46665 | `if (ped != 0u && spawn_ready && InterlockedCompareExchange(&mp_session_spawn_finalized,0,0) != 0)` | DIFFERENT: spawn_ready (45858) and spawn_finalized have no proven port predicate. Port sends are not behind them |
| 46669 | `if (client_spectate_active != 0) client_spectator_sync_compat(); else if (...)` | EXISTS, port g_spec (SampGame.inc:99, written :2566/:2595) NOT CHECKED against 37228 writers |
| 46671-46672 | `local_death_reported == 0 && local_respawn_pending == 0` | DIFFERENT: port SampSyncBlocked (samp_net_ios.cpp:1921) = g_deathReported||g_respPend. g_deathReported writers :1962,:1988; g_respPend writers :1996,:2468,:2482 etc. Writers not mapped to libsamp (local_death_reported 24607/46546; local_respawn_pending APPLY/RPC states) |
| 46673-46680 | call order: passenger_entry, passenger_transition, aim, bullet, onfoot, incar, passenger, unoccupied | DIFFERENT: port sends are driven from SampGame.inc per-frame code (onfoot :1505, incar :1522, passenger :1545, unoccupied :1436, aim :1874); order and the two passenger_* calls not mapped |

## send_onfoot_sync_compat
| libsamp line | statement | port / status |
|---|---|---|
| 45647 | `static void send_onfoot_sync_compat(uintptr_t ped) {` | DIFFERENT: port samp_ios_send_onfoot(x,y,z,h,lr,ud) samp_net_ios.cpp:2507 takes values read by the caller (SampGame.inc:1505); libsamp reads them inside the function. Signature not copied |
| 45648 | `samp_raknet_onfoot_sync sync;` | NOT CHECKED |
| 45649 | `DWORD now = 0u;` | NOT CHECKED |
| 45650 | `DWORD last = 0u;` | NOT CHECKED |
| 45651 | `DWORD interval_ms = 0u;` | NOT CHECKED |
| 45652 | `DWORD actual_interval_ms = 0u;` | NOT CHECKED |
| 45653 | `float angle_rad = 0.0f;` | NOT CHECKED |
| 45654 | `float health = 100.0f;` | NOT CHECKED |
| 45655 | `int result = 0;` | NOT CHECKED |
| 45656 | `LONG send_count = 0;` | NOT CHECKED |
| 45657 | `samp_local_anim_assoc_compat local_anim;` | NOT CHECKED |
| 45658 | `int quaternion_from_matrix = 0;` | NOT CHECKED |
| 45660 | `if (ped == 0u \|\| g_runtime.net_mgr.raknet_client == NULL \|\|` | gates 1/4+2/4 `ped == 0u || raknet_client == NULL`. Term `ped == 0u`: DIFFERENT. Port has no ped test in samp_ios_send_onfoot; caller is SampGame.inc:1505; whether it guarantees a valid ped is NOT CHECKED. Left uncopied. Term `raknet_client == NULL`: DIFFERENT. Port samp_net_ios.cpp:2511 `!g_c`. Both are a null client pointer, but port also adds `g_step < 3` and `!samp_raknet_client_is_connected(g_c)` (PORT-ONLY terms, not in libsamp's gate) |
| 45661 | `InterlockedCompareExchange(&g_runtime.mp_session_spawn_finalized, 0, 0) == 0 \|\|` | gate 3/4 `mp_session_spawn_finalized == 0`: DIFFERENT, NOT COPIED. Closest port term is `g_step < 3` (samp_net_ios.cpp:2511). g_step is written at :2759 (=1) and :2767 (=3, set when request_spawn_outcome is 1 or 2) and never reset; libsamp writers: 24680 (0), 37173 (0), 38515 (0, new spawn_info_seq), 46356 (1, inside apply_multiplayer_session_bridge_compat spawn block), 47295 (0). Reset writers 24680/37173/38515/47295 have no port counterpart. Equivalence NOT SHOWN. g_spawned (samp_net_ios.cpp:94, written :941) is also never reset and is not read by any send path |
| 45662 | `gta_ped_is_in_vehicle_compat(ped)) {` | gate 4/4 `gta_ped_is_in_vehicle_compat(ped)` (39619-39629: ped range check, readable check, `state_flags & 0x100` at ped+1132): DIFFERENT. Port gates on `vid < 0` at SampGame.inc:1479 (caller), not on the ped state flag. Equivalence NOT SHOWN: left uncopied |
| 45663 | `return;` | `return;` on gate: port `return` at samp_net_ios.cpp:2509/2511 for its own gates |
| 45664 | `}` | NOT CHECKED |
| 45666 | `now = GetTickCount();` | NOT CHECKED |
| 45667 | `last = g_runtime.onfoot_sync_last_tick;` | NOT CHECKED |
| 45668 | `interval_ms = local_sync_interval_ms_compat(SAMP_SYNC_RATE_ONFOOT_INDEX, SAMP_ONFOOT_SYNC_...` | `interval_ms = local_sync_interval_ms_compat(0, 250)` (43400-43417: index bound, rate in 10..1000 else fallback 250, else rate): port samp_net_ios.cpp:2514-2515 `ms=250.0; rr=init_send_rates[0]; if (rr>=10&&rr<=1000)`. Same constants 10/1000/250. DIFFERENT types: double ms vs DWORD; array-bound test of libsamp 43403 has no port line. Not SAME |
| 45669 | `if (last != 0u && (DWORD)(now - last) < interval_ms) {` | `if (last != 0u && (DWORD)(now - last) < interval_ms) return;`: port :2517 `if (last != 0 && (t-last)*1000.0 < ms) return;`. DIFFERENT: double seconds from Now() vs DWORD GetTickCount wrap arithmetic. Not shown equivalent |
| 45670 | `return;` | NOT CHECKED |
| 45671 | `}` | NOT CHECKED |
| 45672 | `actual_interval_ms = last != 0u ? (DWORD)(now - last) : 0u;` | NOT CHECKED |
| 45673 | `g_runtime.onfoot_sync_last_tick = now;` | `g_runtime.onfoot_sync_last_tick = now;`: port :2519 `last = t;` (function-static double, not a runtime field). DIFFERENT; also port inserts `g_respPend != 0` return at :2518 BEFORE this line (PORT-ONLY, duplicates the caller gate 46672) |
| 45675 | `memset(&sync, 0, sizeof(sync));` | NOT CHECKED |
| 45676 | `if (!gta_entity_read_position_compat(ped, &sync.position[0], &sync.position[1], &sync.posi...` | NOT CHECKED |
| 45677 | `InterlockedIncrement(&g_runtime.onfoot_sync_failures);` | NOT CHECKED |
| 45678 | `return;` | NOT CHECKED |
| 45679 | `}` | NOT CHECKED |
| 45680 | `if (!isfinite(sync.position[0]) \|\| !isfinite(sync.position[1]) \|\| !isfinite(sync.posit...` | NOT CHECKED |
| 45681 | `sync.position[0] <= -20000.0f \|\| sync.position[0] >= 20000.0f \|\| sync.position[1] <= -...` | NOT CHECKED |
| 45682 | `sync.position[1] >= 20000.0f \|\| sync.position[2] <= -1000.0f \|\| sync.position[2] >= 20...` | NOT CHECKED |
| 45683 | `InterlockedIncrement(&g_runtime.onfoot_sync_failures);` | NOT CHECKED |
| 45684 | `return;` | NOT CHECKED |
| 45685 | `}` | NOT CHECKED |
| 45687 | `(void)gta_entity_read_move_speed_compat(ped, sync.move_speed);` | NOT CHECKED |
| 45688 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_ROTATION2), sizeof(angl...` | NOT CHECKED |
| 45689 | `memcpy(&angle_rad, (const void *)(ped + SAMP_PED_OFFSET_ROTATION2), sizeof(angle_rad));` | NOT CHECKED |
| 45690 | `}` | NOT CHECKED |
| 45691 | `if (!isfinite(angle_rad)) {` | NOT CHECKED |
| 45692 | `angle_rad = g_runtime.raknet_spawn_rotation * SAMP_DEG_TO_RAD;` | NOT CHECKED |
| 45693 | `}` | NOT CHECKED |
| 45701 | `quaternion_from_matrix = gta_entity_read_yaw_quaternion_compat(ped, sync.quaternion, angle...` | NOT CHECKED |
| 45703 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(health)...` | NOT CHECKED |
| 45704 | `memcpy(&health, (const void *)(ped + SAMP_PED_OFFSET_HEALTH), sizeof(health));` | NOT CHECKED |
| 45705 | `}` | NOT CHECKED |
| 45706 | `sync.health = byte_from_percent_float_compat(health, 100u);` | NOT CHECKED |
| 45707 | `sync.armour = 0u;` | NOT CHECKED |
| 45708 | `local_onfoot_analogs_from_input_compat(&sync.left_right_keys, &sync.up_down_keys);` | NOT CHECKED |
| 45709 | `sync.keys = local_onfoot_keys_from_input_compat();` | NOT CHECKED |
| 45710 | `sync.current_weapon = local_current_weapon_compat(ped);` | NOT CHECKED |
| 45717 | `sync.special_action = gta_ped_jetpack_task_compat(ped, NULL, NULL)` | NOT CHECKED |
| 45718 | `? SAMP_SPECIAL_ACTION_USEJETPACK` | NOT CHECKED |
| 45719 | `: SAMP_SPECIAL_ACTION_NONE;` | NOT CHECKED |
| 45726 | `sync.surfing_vehicle_id = 0xFFFFu;` | NOT CHECKED |
| 45727 | `(void)local_vehicle_surfing_sync_compat(ped, &sync);` | NOT CHECKED |
| 45728 | `if (gta_ped_read_sync_animation_compat(ped, &local_anim)) {` | NOT CHECKED |
| 45729 | `sync.current_animation_id = local_anim.samp_anim_index;` | NOT CHECKED |
| 45730 | `sync.animation_flags = local_anim.flags;` | NOT CHECKED |
| 45731 | `}` | NOT CHECKED |
| 45733 | `result = samp_raknet_client_send_onfoot_sync(g_runtime.net_mgr.raknet_client, &sync);` | NOT CHECKED |
| 45734 | `if (result == 0) {` | NOT CHECKED |
| 45735 | `send_count = InterlockedIncrement(&g_runtime.onfoot_sync_send_count);` | NOT CHECKED |
| 45736 | `if (InterlockedCompareExchange(&g_runtime.onfoot_sync_logged, 1, 0) == 0 \|\| (send_count ...` | NOT CHECKED |
| 45737 | `runtime_tracef("onfoot_sync: send #%ld interval_ms=%lu actual_interval_ms=%lu pos=(%.3f,%....` | NOT CHECKED |
| 45738 | `"speed=(%.3f,%.3f,%.3f) health=%u "` | NOT CHECKED |
| 45739 | `"keys=0x%04x lr=0x%04x ud=0x%04x weapon=%u yaw=%.3f q=(%.5f,%.5f,%.5f,%.5f) "` | NOT CHECKED |
| 45740 | `"q_matrix=%d surf=%u surf_offset=(%.3f,%.3f,%.3f) "` | NOT CHECKED |
| 45741 | `"anim=%d anim_flags=0x%04x",` | NOT CHECKED |
| 45742 | `(long)send_count, (unsigned long)interval_ms, (unsigned long)actual_interval_ms,` | NOT CHECKED |
| 45743 | `(double)sync.position[0],` | NOT CHECKED |
| 45744 | `(double)sync.position[1], (double)sync.position[2], (double)sync.move_speed[0],` | NOT CHECKED |
| 45745 | `(double)sync.move_speed[1], (double)sync.move_speed[2], (unsigned)sync.health,` | NOT CHECKED |
| 45746 | `(unsigned)sync.keys, (unsigned)sync.left_right_keys, (unsigned)sync.up_down_keys,` | NOT CHECKED |
| 45747 | `(unsigned)sync.current_weapon, (double)(angle_rad / SAMP_DEG_TO_RAD),` | NOT CHECKED |
| 45748 | `(double)sync.quaternion[0], (double)sync.quaternion[1],` | NOT CHECKED |
| 45749 | `(double)sync.quaternion[2], (double)sync.quaternion[3], quaternion_from_matrix,` | NOT CHECKED |
| 45750 | `(unsigned)sync.surfing_vehicle_id,` | NOT CHECKED |
| 45751 | `(double)sync.surfing_offsets[0],` | NOT CHECKED |
| 45752 | `(double)sync.surfing_offsets[1],` | NOT CHECKED |
| 45753 | `(double)sync.surfing_offsets[2],` | NOT CHECKED |
| 45754 | `(int)sync.current_animation_id,` | NOT CHECKED |
| 45755 | `(unsigned)((uint16_t)sync.animation_flags));` | NOT CHECKED |
| 45756 | `}` | NOT CHECKED |
| 45757 | `} else {` | NOT CHECKED |
| 45758 | `LONG failures = InterlockedIncrement(&g_runtime.onfoot_sync_failures);` | NOT CHECKED |
| 45759 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | NOT CHECKED |
| 45760 | `runtime_tracef("onfoot_sync: send failed result=%d failures=%ld", result, (long)failures);` | NOT CHECKED |
| 45761 | `}` | NOT CHECKED |
| 45762 | `}` | NOT CHECKED |
| 45763 | `}` | NOT CHECKED |

## Field block (45688-45731), worked in the ONFOOT_V1 session, libsamp ba17472, port head c2df3f472 (pre-patch lines). Nothing here is SAME.

| libsamp line | port / status |
|---|---|
| 45688-45689 | angle_rad = float at ped+SAMP_PED_OFFSET_ROTATION2 (1372 = Ped.h:356 m_fDesiredHeading). SampGame.inc:1498 read m_fCurrentHeading (1368); ONFOOT_V1 changes it to m_fDesiredHeading. Readable test has no port line |
| 45691-45693 | DIFFERENT: libsamp falls back to raknet_spawn_rotation * SAMP_DEG_TO_RAD; port SampGame.inc:1503 uses 0.0f. Source equivalence (persistent g_runtime copy vs snapshot) NOT SHOWN, left uncopied |
| 45701 (40054-40095) | SampGame.inc:1500-1503 matrix right-vector atan2 with the 0.000001f test; samp_net_ios.cpp:2570-2571 cos/sin(h * -0.5f) into q[0], q[3]; q[1], q[2] stay 0 by memset. Matrix pointer/readable tests have no port line. Return value (quaternion_from_matrix) has no port use (45749 trace) |
| 45703-45706 | health: SampPercentByte (SampGame.inc:2058-2065) has the same clamp/round logic as byte_from_percent_float_compat (42876-42885). Source offset (SAMP_PED_OFFSET_HEALTH vs me->m_nHealth) NOT CHECKED. Value reaches the send via g_lsHealth (samp_net_ios.cpp:1910, 2572) |
| 45707 | sync.armour = 0u: DIFFERENT, port sends real armour (g_lsArmour :2573); comment at :2548 says kept at user request. PORT-ONLY until the user says otherwise |
| 45708-45709 | DIFFERENT: port keys = g_lsKeys, set from `w->m_eState == WEAPONSTATE_FIRING ? 4 : 0` (SampGame.inc:2077); libsamp local_onfoot_keys_from_input_compat (40298) and local_onfoot_analogs_from_input_compat (40365) NOT READ yet |
| 45710 | DIFFERENT: libsamp local_current_weapon_compat (40254, opcode 0470 first, slot fallback, server-armed fallback); port wt = w->m_eWeaponType (SampGame.inc:2076). Equivalence NOT SHOWN |
| 45717-45719 | port samp_net_ios.cpp:2577 g_ofJet ? 2 : 0 from GetTaskJetPack (SampGame.inc:1482); gta_ped_jetpack_task_compat NOT READ |
| 45726-45727 | port SURF_V1 samp_net_ios.cpp:2563-2568; local_vehicle_surfing_sync_compat NOT READ |
| 45728-45731 | port ONFOOT_ANIM_V1 samp_net_ios.cpp:2578-2579; gta_ped_read_sync_animation_compat NOT READ |

## Keys and analogs (45708-45709), libsamp ba17472, port head e317c0f56. Nothing here is SAME.

libsamp 40298-40305 `local_onfoot_keys_from_input_compat`: keys |= SAMP_KEY_FIRE (4u, 1123) when game_window_key_down_compat(VK_LBUTTON). 40365-40393 `local_onfoot_analogs_from_input_compat`: A/Left and D/Right give lr = -128 / +128 (1117-1118), W/Up and S/Down give ud = -128 / +128 (1119-1120), both or neither gives 0 (INFERRED, TODO_VERIFY marks). game_window_key_down_compat (4252-4270): window foreground and chat/dialog gates, then GetAsyncKeyState(virtual_key).

| libsamp line | port / status |
|---|---|
| 45708 | SKIPPED: reads the Windows keyboard (GetAsyncKeyState via 4269) and has no iOS source. Port passes the touch pad stick values (SampGame.inc:1506, pad->NewState.LeftStickX/LeftStickY) into samp_ios_send_onfoot (samp_net_ios.cpp:2558-2559). PORT-ONLY until a libsamp source exists. Constants 128 and the sign convention: port conversion NOT CHECKED |
| 45709 | SKIPPED, same reason (VK_LBUTTON). Constant SAMP_KEY_FIRE 4u matches the port literal 4 (SampGame.inc:2077, samp_net_ios.cpp:2575); port sets it from `w->m_eState == WEAPONSTATE_FIRING`, not from a button. PORT-ONLY source |
| 40338-40340, 4252-4270 | helpers of the two functions above: SKIPPED with them (foreground and dialog gates are Windows window state) |

## Weapon (45710), libsamp ba17472, port head e317c0f56. Nothing here is SAME.

libsamp local_current_weapon_compat 40254-40296: script_weapon from opcode 0470; slot read from ped+1816 (SAMP_PED_OFFSET_CURRENT_WEAPON_SLOT, 530) via gta_ped_current_weapon_slot_compat 40218-40252 (slot < 13, type <= 46). Order: script_ok && script_weapon <= 46 (SAMP_REMOTE_PLAYER_MAX_WEAPON, 1098) -> script_weapon (if 0 and slot weapon != 0 -> slot weapon); else slot_ok -> slot weapon; else raknet_player_armed_weapon if <= 46; else 0.

Opcode 0470 = index 0x470 = COMMAND_GET_CURRENT_CHAR_WEAPON (commands.h), handler script6.cpp:824-829: pPed->GetWeapon()->m_eWeaponType. Offset 1816 = 0x718 = m_nCurrentWeapon (Ped.h:373); GetWeapon() = &m_WeaponSlots[m_nCurrentWeapon] (Ped.h:474).

| libsamp line | port / status |
|---|---|
| 40270-40271 (0470, slot read) | port wt = (int)w->m_eWeaponType with w = me->GetWeapon() (SampGame.inc:2075-2076): the same expression as the handler and the same slot, so script_weapon and slot_weapon both equal wt. Shown by reading both |
| 40272-40276 | script_weapon <= 46 branch: value equals wt for 0..46. The "0 and slot nonzero" substitution cannot change anything because slot weapon == wt |
| 40277-40283 | DIFFERENT: no cap at 46 and no server-armed fallback in the port. samp_ios_set_local_state clamps 0..255 only (samp_net_ios.cpp:1912). Not copied: raknet_player_armed_weapon (persistent g_runtime copy) vs the snapshot is NOT SHOWN equivalent; slot >= 13 guard has no port line |
| 40285-40291 | MISSING: local_weapon trace on change |

## Jetpack (45717-45719), JETPACK_V1, libsamp ba17472, port head ae5363e87 (pre-patch lines). Nothing here is SAME.

libsamp gta_ped_jetpack_task_compat 18295-18358: ped range, flags (ped+1132) and intelligence (ped+1148) readable; return 0 when flags & 0x100 (SAMP_PED_STATE_IN_VEHICLE, 546); task = pointer at intelligence+0x10; return 1 only when the task's vtable == SAMP_GTA_VTBL_CTASK_SIMPLE_JETPACK. 45717-45719 then sends USEJETPACK (2) or NONE (0).

| libsamp line | port / status |
|---|---|
| 18309-18315, 18330-18332 | no port line (range and readability tests) |
| 18325-18327 | port SampGame.inc:1482 now tests `!me->m_nPedFlags.bInVehicle` (0x100 at ped+1132: m_nPedFlags is at 0x46c, Ped.h:317, bInVehicle is bit 8, Ped.h:152-160). JETPACK_V1 |
| 18338-18348 | DIFFERENT, not copied: port CPedIntelligence::GetTaskJetPack (PedIntelligence.cpp:2989-2995) returns the task of GetSimplestActiveTask() when IsPlayer() and the type is TASK_SIMPLE_JETPACK; libsamp reads the task slot at intelligence+0x10 and compares the vtable. Slot and vtable equivalence NOT SHOWN |
| 45717-45719 | port samp_net_ios.cpp:2577 `g_ofJet ? 2 : 0`; value 2 = SAMP_SPECIAL_ACTION_USEJETPACK, none = 0 |

## Rows 45675-45687, ONFOOT_V3, libsamp ba17472, port 5e68a1e (pre-patch lines). Nothing here is SAME at function level.

Helpers opened: gta_entity_read_position_compat 39862-39887, gta_entity_read_move_speed_compat 40136-40150. Consumers of onfoot_sync_failures: 5655 (debug message), 45758 (trace), resets 37242 and 47195.

| libsamp line | port line | status |
|---|---|---|
| 45675 memset(&sync, 0, sizeof(sync)) | samp_net_ios.cpp:2557 memset(&o, 0, sizeof(o)) | same statement; port runs it after the range test, nothing is read in between |
| 45676 position read (matrix at ped+20, pos at matrix+48, else ped+4, 39869-39886) | SampGame.inc:3032 `me->GetPosition()` (Placeable.h:171-175) | DIFFERENT: offsets agree by header arithmetic (Placeable.h:59-60 m_transform 0x04, m_pMat 0x14; matrix.h:13-16 tx at 48) with no assert; Windows pointer range test 39873 SKIPPED |
| 45677, 45683 InterlockedIncrement(onfoot_sync_failures) | none | MISSING: counter has no port reader (readers 5655, 45758 are logs); asked, not copied |
| 45678, 45684 return | samp_net_ios.cpp:2553 return | same effect |
| 45680 isfinite x3 | samp_net_ios.cpp:2549 | same by reading |
| 45681-45682 bounds x +-20000, y +-20000, z -1000 and 200000 with <= and >= | samp_net_ios.cpp:2549-2550 | same constants and operators by reading |
| 39880, 39886 isfinite inside the read helper | samp_net_ios.cpp:2549 | port sends nothing when non-finite, as libsamp; counter MISSING as above |
| 45687 move speed (40136-40150: ped+68, three floats, non-finite -> all zero, result ignored) | SampGame.inc:1484 m_vecMoveSpeed (Physical.h:82, 0x44 = 68) via samp_ios_set_onfoot_motion, copied into o.move_speed at samp_net_ios.cpp:2576 | offset same by reading; zeroing on non-finite was MISSING, COPIED (ONFOOT_V3, 40143-40147); readability and range tests 40137-40138 SKIPPED |

## Rows 45711-45731, ONFOOT_V4, libsamp ba17472, port 326d285 (lines as of that head). No code change. Nothing here is SAME at function level.

Constants: SAMP_SPECIAL_ACTION_NONE 0u (1127), SAMP_SPECIAL_ACTION_USEJETPACK 2u (1128). Field types: special_action uint8_t, surfing_vehicle_id uint16_t, current_animation_id int16_t, animation_flags int16_t (raknet_client_adapter.h:49-54). Marks: STATIC_037 (45712), ALT_02X_CODE + OPENMP_REF (45721), copied as is.

| libsamp line | port line | status |
|---|---|---|
| 45711-45716, 45720-45725 comments | none | no code |
| 45717 special_action = jetpack task helper | SampGame.inc:1484 GetTaskJetPack into g_ofJet | DIFFERENT: slot and vtable test (see Jetpack section) |
| 45718-45719 USEJETPACK (2) else NONE (0) | samp_net_ios.cpp:2578 `g_ofJet ? 2 : 0` | same values by reading |
| 45726 surfing_vehicle_id = 0xFFFFu | samp_net_ios.cpp:2564 `o.surfing_vehicle_id = 0xFFFFu` | same value and type by reading |
| 45727 local_vehicle_surfing_sync_compat(ped, &sync) | SampGame.inc:1507 SampSurf, samp_net_ios.cpp:2565-2569 | DIFFERENT: plumbing through g_surfVid and g_surfOff; helper row 45592 TESTED |
| 45728 anim helper call | SampGame.inc:1485 SampOnfootAnim | DIFFERENT: plumbing through g_ofAnimIdx and g_ofAnimFlags; helper row 42005 TESTED |
| 45729 current_animation_id = samp_anim_index | samp_net_ios.cpp:2579 `(int16_t)g_ofAnimIdx` | same by reading |
| 45730 animation_flags = flags | samp_net_ios.cpp:2580 `(int16_t)g_ofAnimFlags` | same by reading |
| 45731 closing brace, not found leaves both at zero from the memset | samp_net_ios.cpp:2558 memset, SampGame.inc:1366 sets 0 and 0 when not found | same result by reading |

PORT-ONLY (not removed): samp_net_ios.cpp:2582-2583 key N weapon bits; armour from g_lsArmour (2574).

## Rows 45732-45763, ONFOOT_V5, libsamp ba17472, port e9151dc (lines as of that head). No code change. Nothing here is SAME at function level.

Opened: samp_raknet_client_send_onfoot_sync (net/raknet_client_adapter.cpp:8513-), libsamp counters at 3105-3107, readers 5654-5655, resets 37241-37243 and 47194-47196, port SampOutFail (samp_net_ios.cpp:2270-2279), ios-bundle.yml:159-200.

| libsamp line | port line | status |
|---|---|---|
| 45733 send call with g_runtime.net_mgr.raknet_client | samp_net_ios.cpp:2584 samp_raknet_client_send_onfoot_sync(g_c, &o) | DIFFERENT: handle is g_c. Callee is libsamp's own adapter, built from the pinned ref ba17472 (ios-bundle.yml:159-173); build-time edits at 173-200 read, none inside the send function; edits at 293-342 NOT READ |
| 45734 result == 0 | samp_net_ios.cpp:2584 `r_ == 0` | same by reading |
| 45735 send_count = ++onfoot_sync_send_count | samp_net_ios.cpp:2584 `g_outOnfoot++` | DIFFERENT: plain unsigned, never reset (libsamp resets at 37241, 47194, other rows) |
| 45736-45755 first-send and every-20th trace line | none | MISSING, not copied: needs interval_ms, actual_interval_ms, angle_rad and quaternion_from_matrix, none exist at the port's sender; asked |
| 45757-45761 failure counter and trace (<= 3 or every 20) | SampOutFail 2270-2279 | DIFFERENT: g_outFail is shared by every sender, threshold 20 and every 100, and libsamp's counter is the same one as 45677 and 45683 (MISSING). Not touched: SampOutFail serves the other senders |
| 45762-45763 closing braces | none | no code |

## Diagnostics copy, ONFOOT_DIAG_V1, libsamp ba17472, port 38a1835 (pre-patch). Replaces the MISSING rows of ONFOOT_V3 and ONFOOT_V5. Nothing here is SAME.

Files: samp_net_ios.cpp (counters, increments, send handling, trace) and SampGame.inc (quaternion_from_matrix flag). Every added line ends in // LS:<line>.

| libsamp line | port | status |
|---|---|---|
| 614 SAMP_DEG_TO_RAD | samp_net_ios.cpp define | COPIED |
| 3105-3107 counters | static long g_onfootSyncSendCount, g_onfootSyncFailures, g_onfootSyncLogged | COPIED; InterlockedIncrement becomes __atomic_add_fetch, InterlockedCompareExchange becomes __sync_val_compare_and_swap (forced by the platform) |
| 45658, 45701 quaternion_from_matrix | SampGame.inc `qm`, set to 1 in the matrix branch (40072-40074), passed by samp_ios_set_onfoot_qmatrix | COPIED; flag taken from the port's own quaternion branch, whose helper row 40054 stays DIFFERENT |
| 45672 actual_interval_ms | samp_net_ios.cpp before `last = t` | COPIED |
| 45677, 45683 failure increment | samp_net_ios.cpp position-check block | COPIED once for the merged check (port has one combined isfinite and bounds test), DIFFERENT |
| 45733-45734 send and `result == 0` | samp_net_ios.cpp `result` | COPIED; port-only g_outOnfoot and SampOutFail kept on the same line |
| 45735-45736 send_count, logged | samp_net_ios.cpp | COPIED |
| 45737-45755 trace | samp_net_ios.cpp snprintf and samp_ios_crumb | COPIED; interval_ms is the port's `ms`; yaw is `h / SAMP_DEG_TO_RAD` (port heading, libsamp angle_rad from ped+1372), DIFFERENT; output goes to samp_crumb.log through samp_ios_crumb instead of runtime_tracef |
| 45756-45762 braces, failure branch | samp_net_ios.cpp | COPIED |

NOTED, NOT TOUCHED: counter resets 37241-37243 and 47194-47196 (session reset rows) and the debug reader 5654-5655.
