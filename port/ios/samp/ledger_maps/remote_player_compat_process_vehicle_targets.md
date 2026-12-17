# MAP: remote_player_compat_process_vehicle_targets (libsamp runtime_bridge.c:20721) - QUAT_SLERP part

libsamp ba17472, sa_modernTest 30f74a1d6 + this patch, open.mp 2b4a69dd (not used).
Item: QUAT_SLERP (ADAPTED, user approved). Port lines refer to SampGame.inc as patched.
Status: COPIED (awaiting test). Not SAME: gate 20739-20760, control keys and horn 20819-20837, trace 20789-20809.

Port-side removal tied to this item: `SampVehSetQuat(v, q);` (the old per-frame snap, SampGame.inc:1188 before the patch) is replaced by the block below.
SampVehSetQuat itself is left in place (now unused).

Equivalence read this session: m_vecTurnSpeed src/Game/Core/Physical.h:85 (offset 0x50, libsamp SAMP_ENTITY_OFFSET_TURN_SPEED); matrix accessors src/Game/Core/Placeable.h:116 (GetMatrix) with GetRight/GetForward/GetUp as used at SampGame.inc:429-431 (SampVehSetQuat). NOT CHECKED: that SAMP_PED_OFFSET_MATRIX basis layout equals CMatrix right/forward/up for every vehicle type.

NOT CHECKED: engine ProcessControl overwriting turn speed or orientation for STATUS_PLAYER_REMOTE; trains no longer get a quaternion write here (libsamp 20771 skips them); boat, plane, heli; compile in the engine.

| libsamp | statement | port | status |
|---|---|---|---|
| runtime_bridge.c:20721 | `static void remote_player_compat_process_vehicle_targets(void) {` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20722 | `unsigned int i = 0u;` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20724 | `for (i = 0u; i < SAMP_RAKNET_MAX_PLAYERS; ++i) {` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20725 | `samp_remote_player_slot_compat *slot =` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20726 | `&g_runtime.remote_player_slots[i];` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20727 | `samp_vehicle_slot_compat *vehicle_slot = NULL;` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20728 | `uintptr_t vehicle = 0u;` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20729 | `uintptr_t ped = 0u;` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20730 | `uintptr_t ped_vehicle = 0u;` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20731 | `uint32_t driver32 = 0u;` | - | DIFFERENT (port loops vehicles at SampGame.inc SampVehicles; no remote_player_slots loop, structure not copied) |
| runtime_bridge.c:20732 | `float turn_speed[3] = {0.0f, 0.0f, 0.0f};` | SampGame.inc:1343 | SAME |
| runtime_bridge.c:20733 | `float current_quaternion[4] = {1.0f, 0.0f, 0.0f, 0.0f};` | SampGame.inc:1344 | SAME |
| runtime_bridge.c:20734 | `float next_quaternion[4] = {1.0f, 0.0f, 0.0f, 0.0f};` | SampGame.inc:1345 | SAME |
| runtime_bridge.c:20735 | `float target_dot = 0.0f;` | - | SKIPPED (trace variable, trace 20789-20809 not ported) |
| runtime_bridge.c:20736 | `unsigned int component = 0u;` | SampGame.inc:1346 | SAME |
| runtime_bridge.c:20737 | `uint32_t frame = 0u;` | - | SKIPPED (trace variable, trace 20789-20809 not ported) |
| runtime_bridge.c:20739 | `if (InterlockedCompareExchange(&slot->active, 0, 0) == 0 \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20740 | `InterlockedCompareExchange(&slot->spawned, 0, 0) == 0 \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20741 | `slot->vehicle_target_valid == 0u \|\| slot->in_vehicle == 0u \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20742 | `slot->vehicle_seat != 0u \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20743 | `!vehicle_compat_id_valid(slot->vehicle_id)) {` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20744 | `continue;` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20745 | `}` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20746 | `vehicle_slot = &g_runtime.vehicle_slots[slot->vehicle_id];` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20747 | `if (InterlockedCompareExchange(&vehicle_slot->active, 0, 0) == 0 \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20748 | `vehicle_slot->gta_id == 0u) {` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20749 | `continue;` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20750 | `}` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20751 | `vehicle = vehicle_compat_game_pool_get_at(vehicle_slot->gta_id);` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20752 | `ped = remote_player_compat_resolve_ped(slot);` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20753 | `if (vehicle == 0u \|\| ped == 0u \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20754 | `!vehicle_compat_read_u32(` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20755 | `vehicle, SAMP_VEHICLE_OFFSET_DRIVER, &driver32) \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20756 | `(uintptr_t)driver32 != ped \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20757 | `!gta_ped_read_vehicle_compat(ped, &ped_vehicle) \|\|` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20758 | `ped_vehicle != vehicle) {` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20759 | `continue;` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20760 | `}` | - | DIFFERENT (gate not copied: port gates on driven flag and pDriver != me, equivalence NOT SHOWN) |
| runtime_bridge.c:20771 | `if (!remote_vehicle_is_train_compat(vehicle, vehicle_slot) &&` | SampGame.inc:1347 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:20772 | `gta_entity_read_turn_speed_compat(vehicle, turn_speed)) {` | SampGame.inc:1348 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:20773 | `for (component = 0u; component < 3u; ++component) {` | SampGame.inc:1349 | SAME |
| runtime_bridge.c:20774 | `if (turn_speed[component] >` | SampGame.inc:1350 | SAME |
| runtime_bridge.c:20775 | `SAMP_REMOTE_VEHICLE_TURN_SPEED_LIMIT) {` | SampGame.inc:1351 | SAME |
| runtime_bridge.c:20776 | `turn_speed[component] = SAMP_REMOTE_VEHICLE_TURN_SPEED_LIMIT;` | SampGame.inc:1352 | SAME |
| runtime_bridge.c:20777 | `} else if (turn_speed[component] <` | SampGame.inc:1353 | SAME |
| runtime_bridge.c:20778 | `-SAMP_REMOTE_VEHICLE_TURN_SPEED_LIMIT) {` | SampGame.inc:1354 | SAME |
| runtime_bridge.c:20779 | `turn_speed[component] = -SAMP_REMOTE_VEHICLE_TURN_SPEED_LIMIT;` | SampGame.inc:1355 | SAME |
| runtime_bridge.c:20780 | `}` | SampGame.inc:1356 | SAME |
| runtime_bridge.c:20781 | `}` | SampGame.inc:1357 | SAME |
| runtime_bridge.c:20782 | `if (gta_entity_write_turn_speed_compat(vehicle, turn_speed) &&` | SampGame.inc:1358 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:20783 | `gta_entity_read_full_quaternion_compat(` | SampGame.inc:1359 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:20784 | `vehicle, current_quaternion, 0.0f) &&` | SampGame.inc:1359 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:20785 | `remote_vehicle_slerp_quaternion_compat(` | SampGame.inc:1360 | SAME |
| runtime_bridge.c:20786 | `current_quaternion, slot->vehicle_target_quaternion,` | SampGame.inc:1361 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:20787 | `SAMP_REMOTE_VEHICLE_QUATERNION_SLERP, next_quaternion) &&` | SampGame.inc:1362 | SAME |
| runtime_bridge.c:20788 | `gta_entity_write_quaternion_compat(vehicle, next_quaternion)) {` | SampGame.inc:1363 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:20789 | `frame = ++slot->vehicle_target_frames;` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20790 | `if (frame <= 3u \|\| (frame % 512u) == 0u) {` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20791 | `for (component = 0u; component < 4u; ++component) {` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20792 | `target_dot +=` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20793 | `next_quaternion[component] *` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20794 | `slot->vehicle_target_quaternion[component];` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20795 | `}` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20796 | `if (target_dot < 0.0f) {` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20797 | `target_dot = -target_dot;` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20798 | `}` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20799 | `if (target_dot > 1.0f) {` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20800 | `target_dot = 1.0f;` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20801 | `}` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20802 | `runtime_tracef(` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20803 | `"remote_vehicle: attitude_frame player=%u vehicle=%u frame=%lu "` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20804 | `"turn=(%.4f,%.4f,%.4f) target_dot=%.6f "` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20805 | `"evidence=STATIC_037:samp.dll+0x15460,+0x16E8E",` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20806 | `i, (unsigned)slot->vehicle_id, (unsigned long)frame,` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20807 | `(double)turn_speed[0], (double)turn_speed[1],` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20808 | `(double)turn_speed[2], (double)target_dot);` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20809 | `}` | - | SKIPPED (trace 20789-20809, runtime_tracef) |
| runtime_bridge.c:20810 | `}` | SampGame.inc:1364 | SAME |
| runtime_bridge.c:20811 | `}` | SampGame.inc:1365 | SAME |
| runtime_bridge.c:20819 | `remote_player_compat_update_control_set(slot);` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20820 | `if (InterlockedCompareExchange(&g_runtime.gta_version, 0, 0) ==` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20821 | `SAMP_GTA_VERSION_USA10 &&` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20822 | `slot->gta_player_backed != 0u &&` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20823 | `slot->gta_player_index >= SAMP_REMOTE_PLAYER_GTA_SLOT_FIRST &&` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20824 | `slot->gta_player_index < SAMP_REMOTE_PLAYER_GTA_SLOT_COUNT) {` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20830 | `(void)vehicle_compat_write_u8(` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20831 | `vehicle, SAMP_VEHICLE_OFFSET_HORN_STATE,` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20832 | `g_runtime` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20833 | `.remote_player_control_sets[slot->gta_player_index]` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20834 | `.keys1[18] != 0u` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20835 | `? 1u` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20836 | `: 0u);` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20837 | `}` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20838 | `}` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:20839 | `}` | - | MISSING (control keys and horn 20819-20837, separate read needed) |
| runtime_bridge.c:19299 | `static int remote_vehicle_slerp_quaternion_compat(` | SampGame.inc:1070 | SAME |
| runtime_bridge.c:19300 | `const float current[4], const float target[4], float amount,` | SampGame.inc:1071 | SAME |
| runtime_bridge.c:19301 | `float output[4]) {` | SampGame.inc:1072 | SAME |
| runtime_bridge.c:19302 | `return samp_gta_quaternion_slerp_wxyz(` | SampGame.inc:1073 | SAME |
| runtime_bridge.c:19303 | `current, target, amount, output);` | SampGame.inc:1074 | SAME |
| runtime_bridge.c:19304 | `}` | SampGame.inc:1075 | SAME |
| runtime_bridge.c:39901 | `static int gta_entity_write_turn_speed_compat(uintptr_t entity,` | SampGame.inc:1076 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39902 | `const float speed[3]) {` | SampGame.inc:1076 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39903 | `if (speed == NULL \|\| entity < 0x10000u \|\| entity >= 0x80000000u \|\|` | SampGame.inc:1077 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39904 | `!isfinite(speed[0]) \|\| !isfinite(speed[1]) \|\| !isfinite(speed[2]) \|\|` | SampGame.inc:1078 | SAME |
| runtime_bridge.c:39905 | `!memory_is_writable_compat(` | - | SKIPPED (Windows writability check 39905-39907, replaced by ADAPT null test on 39903) |
| runtime_bridge.c:39906 | `(void *)(entity + SAMP_ENTITY_OFFSET_TURN_SPEED),` | - | SKIPPED (Windows writability check 39905-39907, replaced by ADAPT null test on 39903) |
| runtime_bridge.c:39907 | `sizeof(float) * 3u)) {` | - | SKIPPED (Windows writability check 39905-39907, replaced by ADAPT null test on 39903) |
| runtime_bridge.c:39908 | `return 0;` | SampGame.inc:1079 | SAME |
| runtime_bridge.c:39909 | `}` | SampGame.inc:1080 | SAME |
| runtime_bridge.c:39910 | `memcpy((void *)(entity + SAMP_ENTITY_OFFSET_TURN_SPEED), speed,` | SampGame.inc:1081 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39911 | `sizeof(float) * 3u);` | SampGame.inc:1081 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39912 | `return 1;` | SampGame.inc:1082 | SAME |
| runtime_bridge.c:39913 | `}` | SampGame.inc:1083 | SAME |
| runtime_bridge.c:39956 | `static int gta_entity_write_quaternion_compat(` | SampGame.inc:1100 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39957 | `uintptr_t entity, const float quaternion[4]) {` | SampGame.inc:1100 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39958 | `uintptr_t matrix = 0u;` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:39959 | `float q[4];` | SampGame.inc:1101 | SAME |
| runtime_bridge.c:39960 | `float right[3];` | SampGame.inc:1102 | SAME |
| runtime_bridge.c:39961 | `float forward[3];` | SampGame.inc:1103 | SAME |
| runtime_bridge.c:39962 | `float up[3];` | SampGame.inc:1104 | SAME |
| runtime_bridge.c:39963 | `float length_sq = 0.0f;` | SampGame.inc:1105 | SAME |
| runtime_bridge.c:39964 | `float inverse_length = 0.0f;` | SampGame.inc:1106 | SAME |
| runtime_bridge.c:39965 | `float w = 0.0f;` | SampGame.inc:1107 | SAME |
| runtime_bridge.c:39966 | `float x = 0.0f;` | SampGame.inc:1108 | SAME |
| runtime_bridge.c:39967 | `float y = 0.0f;` | SampGame.inc:1109 | SAME |
| runtime_bridge.c:39968 | `float z = 0.0f;` | SampGame.inc:1110 | SAME |
| runtime_bridge.c:39969 | `unsigned int i = 0u;` | SampGame.inc:1111 | SAME |
| runtime_bridge.c:39971 | `if (quaternion == NULL \|\| entity < 0x10000u \|\| entity >= 0x80000000u \|\|` | SampGame.inc:1112 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:39972 | `!memory_is_readable_compat(` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:39973 | `(const void *)(entity + SAMP_PED_OFFSET_MATRIX), sizeof(matrix))) {` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:39974 | `return 0;` | SampGame.inc:1113 | SAME |
| runtime_bridge.c:39975 | `}` | SampGame.inc:1114 | SAME |
| runtime_bridge.c:39976 | `for (i = 0u; i < 4u; ++i) {` | SampGame.inc:1115 | SAME |
| runtime_bridge.c:39977 | `if (!isfinite(quaternion[i])) {` | SampGame.inc:1116 | SAME |
| runtime_bridge.c:39978 | `return 0;` | SampGame.inc:1117 | SAME |
| runtime_bridge.c:39979 | `}` | SampGame.inc:1118 | SAME |
| runtime_bridge.c:39980 | `length_sq += quaternion[i] * quaternion[i];` | SampGame.inc:1119 | SAME |
| runtime_bridge.c:39981 | `}` | SampGame.inc:1120 | SAME |
| runtime_bridge.c:39982 | `if (length_sq < 0.000001f) {` | SampGame.inc:1121 | SAME |
| runtime_bridge.c:39983 | `return 0;` | SampGame.inc:1122 | SAME |
| runtime_bridge.c:39984 | `}` | SampGame.inc:1123 | SAME |
| runtime_bridge.c:39985 | `inverse_length = 1.0f / sqrtf(length_sq);` | SampGame.inc:1124 | SAME |
| runtime_bridge.c:39986 | `for (i = 0u; i < 4u; ++i) {` | SampGame.inc:1125 | SAME |
| runtime_bridge.c:39987 | `q[i] = quaternion[i] * inverse_length;` | SampGame.inc:1126 | SAME |
| runtime_bridge.c:39988 | `}` | SampGame.inc:1127 | SAME |
| runtime_bridge.c:39989 | `w = q[0];` | SampGame.inc:1128 | SAME |
| runtime_bridge.c:39990 | `x = q[1];` | SampGame.inc:1129 | SAME |
| runtime_bridge.c:39991 | `y = q[2];` | SampGame.inc:1130 | SAME |
| runtime_bridge.c:39992 | `z = q[3];` | SampGame.inc:1131 | SAME |
| runtime_bridge.c:40001 | `right[0] = 1.0f - 2.0f * (z * z + y * y);` | SampGame.inc:1132 | SAME |
| runtime_bridge.c:40002 | `right[1] = 2.0f * (x * y - z * w);` | SampGame.inc:1133 | SAME |
| runtime_bridge.c:40003 | `right[2] = 2.0f * (x * z + y * w);` | SampGame.inc:1134 | SAME |
| runtime_bridge.c:40004 | `forward[0] = 2.0f * (x * y + z * w);` | SampGame.inc:1135 | SAME |
| runtime_bridge.c:40005 | `forward[1] = 1.0f - 2.0f * (z * z + x * x);` | SampGame.inc:1136 | SAME |
| runtime_bridge.c:40006 | `forward[2] = 2.0f * (y * z - x * w);` | SampGame.inc:1137 | SAME |
| runtime_bridge.c:40007 | `up[0] = 2.0f * (x * z - y * w);` | SampGame.inc:1138 | SAME |
| runtime_bridge.c:40008 | `up[1] = 2.0f * (y * z + x * w);` | SampGame.inc:1139 | SAME |
| runtime_bridge.c:40009 | `up[2] = 1.0f - 2.0f * (y * y + x * x);` | SampGame.inc:1140 | SAME |
| runtime_bridge.c:40011 | `memcpy(&matrix, (const void *)(entity + SAMP_PED_OFFSET_MATRIX),` | SampGame.inc:1141 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40012 | `sizeof(matrix));` | SampGame.inc:1141 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40013 | `if (matrix < 0x10000u \|\| matrix >= 0x80000000u \|\|` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40014 | `!memory_is_writable_compat(` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40015 | `(void *)(matrix + SAMP_MATRIX_OFFSET_RIGHT), sizeof(right)) \|\|` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40016 | `!memory_is_writable_compat(` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40017 | `(void *)(matrix + SAMP_MATRIX_OFFSET_FORWARD_AXIS),` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40018 | `sizeof(forward)) \|\|` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40019 | `!memory_is_writable_compat(` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40020 | `(void *)(matrix + SAMP_MATRIX_OFFSET_UP_AXIS), sizeof(up))) {` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40021 | `return 0;` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40022 | `}` | - | SKIPPED (Windows memory check 39972-39973, 40013-40021 and uintptr_t matrix; replaced by ADAPT line) |
| runtime_bridge.c:40023 | `memcpy((void *)(matrix + SAMP_MATRIX_OFFSET_RIGHT), right, sizeof(right));` | SampGame.inc:1142, SampGame.inc:1145 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40024 | `memcpy((void *)(matrix + SAMP_MATRIX_OFFSET_FORWARD_AXIS), forward,` | SampGame.inc:1143, SampGame.inc:1146 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40025 | `sizeof(forward));` | SampGame.inc:1146 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40026 | `memcpy((void *)(matrix + SAMP_MATRIX_OFFSET_UP_AXIS), up, sizeof(up));` | SampGame.inc:1144, SampGame.inc:1147 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40027 | `return 1;` | SampGame.inc:1148 | SAME |
| runtime_bridge.c:40028 | `}` | SampGame.inc:1149 | SAME |
| runtime_bridge.c:40152 | `static int gta_entity_read_turn_speed_compat(uintptr_t entity,` | SampGame.inc:1084 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40153 | `float out_speed[3]) {` | SampGame.inc:1084 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40154 | `if (out_speed == NULL \|\| entity < 0x10000u \|\| entity >= 0x80000000u \|\|` | SampGame.inc:1085 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40155 | `!memory_is_readable_compat(` | - | SKIPPED (Windows memory check 40154-40157 replaced by ADAPT line) |
| runtime_bridge.c:40156 | `(const void *)(entity + SAMP_ENTITY_OFFSET_TURN_SPEED),` | - | SKIPPED (Windows memory check 40154-40157 replaced by ADAPT line) |
| runtime_bridge.c:40157 | `sizeof(float) * 3u)) {` | - | SKIPPED (Windows memory check 40154-40157 replaced by ADAPT line) |
| runtime_bridge.c:40158 | `return 0;` | SampGame.inc:1086 | SAME |
| runtime_bridge.c:40159 | `}` | SampGame.inc:1087 | SAME |
| runtime_bridge.c:40161 | `memcpy(out_speed, (const void *)(entity + SAMP_ENTITY_OFFSET_TURN_SPEED),` | SampGame.inc:1088, SampGame.inc:1089, SampGame.inc:1090 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40162 | `sizeof(float) * 3u);` | SampGame.inc:1088, SampGame.inc:1089, SampGame.inc:1090 | DIFFERENT (ADAPTED) |
| runtime_bridge.c:40163 | `if (!isfinite(out_speed[0]) \|\| !isfinite(out_speed[1]) \|\|` | SampGame.inc:1091 | SAME |
| runtime_bridge.c:40164 | `!isfinite(out_speed[2])) {` | SampGame.inc:1092 | SAME |
| runtime_bridge.c:40165 | `out_speed[0] = 0.0f;` | SampGame.inc:1093 | SAME |
| runtime_bridge.c:40166 | `out_speed[1] = 0.0f;` | SampGame.inc:1094 | SAME |
| runtime_bridge.c:40167 | `out_speed[2] = 0.0f;` | SampGame.inc:1095 | SAME |
| runtime_bridge.c:40168 | `return 0;` | SampGame.inc:1096 | SAME |
| runtime_bridge.c:40169 | `}` | SampGame.inc:1097 | SAME |
| runtime_bridge.c:40170 | `return 1;` | SampGame.inc:1098 | SAME |
| runtime_bridge.c:40171 | `}` | SampGame.inc:1099 | SAME |
| remote_vehicle_playback_compat.h:14 | `#define SAMP_REMOTE_VEHICLE_TURN_SPEED_LIMIT 0.02f` | SampGame.inc:1014 | SAME |
| remote_vehicle_playback_compat.h:15 | `#define SAMP_REMOTE_VEHICLE_QUATERNION_SLERP 0.75f` | SampGame.inc:1015 | SAME |
| gta_quaternion_compat.h:70 | `static inline int samp_gta_quaternion_slerp_wxyz(` | SampGame.inc:1016 | SAME |
| gta_quaternion_compat.h:71 | `const float current[4], const float target[4], float amount,` | SampGame.inc:1017 | SAME |
| gta_quaternion_compat.h:72 | `float output[4]) {` | SampGame.inc:1018 | SAME |
| gta_quaternion_compat.h:73 | `float normalized_current[4];` | SampGame.inc:1019 | SAME |
| gta_quaternion_compat.h:74 | `float normalized_target[4];` | SampGame.inc:1020 | SAME |
| gta_quaternion_compat.h:75 | `float adjusted_target[4];` | SampGame.inc:1021 | SAME |
| gta_quaternion_compat.h:76 | `float dot = 0.0f;` | SampGame.inc:1022 | SAME |
| gta_quaternion_compat.h:77 | `float theta = 0.0f;` | SampGame.inc:1023 | SAME |
| gta_quaternion_compat.h:78 | `float sin_theta = 0.0f;` | SampGame.inc:1024 | SAME |
| gta_quaternion_compat.h:79 | `float current_weight = 0.0f;` | SampGame.inc:1025 | SAME |
| gta_quaternion_compat.h:80 | `float target_weight = 0.0f;` | SampGame.inc:1026 | SAME |
| gta_quaternion_compat.h:81 | `unsigned int i = 0u;` | SampGame.inc:1027 | SAME |
| gta_quaternion_compat.h:83 | `if (!isfinite(amount) \|\| amount < 0.0f \|\| amount > 1.0f \|\|` | SampGame.inc:1028 | SAME |
| gta_quaternion_compat.h:84 | `!samp_gta_quaternion_normalize_wxyz(` | SampGame.inc:1029 | SAME |
| gta_quaternion_compat.h:85 | `current, normalized_current) \|\|` | SampGame.inc:1030 | SAME |
| gta_quaternion_compat.h:86 | `!samp_gta_quaternion_normalize_wxyz(` | SampGame.inc:1031 | SAME |
| gta_quaternion_compat.h:87 | `target, normalized_target)) {` | SampGame.inc:1032 | SAME |
| gta_quaternion_compat.h:88 | `return 0;` | SampGame.inc:1033 | SAME |
| gta_quaternion_compat.h:89 | `}` | SampGame.inc:1034 | SAME |
| gta_quaternion_compat.h:90 | `for (i = 0u; i < 4u; ++i) {` | SampGame.inc:1035 | SAME |
| gta_quaternion_compat.h:91 | `dot += normalized_current[i] * normalized_target[i];` | SampGame.inc:1036 | SAME |
| gta_quaternion_compat.h:92 | `}` | SampGame.inc:1037 | SAME |
| gta_quaternion_compat.h:93 | `if (dot < 0.0f) {` | SampGame.inc:1038 | SAME |
| gta_quaternion_compat.h:94 | `dot = -dot;` | SampGame.inc:1039 | SAME |
| gta_quaternion_compat.h:95 | `for (i = 0u; i < 4u; ++i) {` | SampGame.inc:1040 | SAME |
| gta_quaternion_compat.h:96 | `adjusted_target[i] = -normalized_target[i];` | SampGame.inc:1041 | SAME |
| gta_quaternion_compat.h:97 | `}` | SampGame.inc:1042 | SAME |
| gta_quaternion_compat.h:98 | `} else {` | SampGame.inc:1043 | SAME |
| gta_quaternion_compat.h:99 | `memcpy(adjusted_target, normalized_target, sizeof(adjusted_target));` | SampGame.inc:1044 | SAME |
| gta_quaternion_compat.h:100 | `}` | SampGame.inc:1045 | SAME |
| gta_quaternion_compat.h:101 | `if (dot > 1.0f) {` | SampGame.inc:1046 | SAME |
| gta_quaternion_compat.h:102 | `dot = 1.0f;` | SampGame.inc:1047 | SAME |
| gta_quaternion_compat.h:103 | `}` | SampGame.inc:1048 | SAME |
| gta_quaternion_compat.h:105 | `if (dot > 0.9995f) {` | SampGame.inc:1049 | SAME |
| gta_quaternion_compat.h:106 | `for (i = 0u; i < 4u; ++i) {` | SampGame.inc:1050 | SAME |
| gta_quaternion_compat.h:107 | `output[i] = normalized_current[i] +` | SampGame.inc:1051 | SAME |
| gta_quaternion_compat.h:108 | `amount * (adjusted_target[i] - normalized_current[i]);` | SampGame.inc:1052 | SAME |
| gta_quaternion_compat.h:109 | `}` | SampGame.inc:1053 | SAME |
| gta_quaternion_compat.h:110 | `return samp_gta_quaternion_normalize_wxyz(output, output);` | SampGame.inc:1054 | SAME |
| gta_quaternion_compat.h:111 | `}` | SampGame.inc:1055 | SAME |
| gta_quaternion_compat.h:113 | `theta = acosf(dot);` | SampGame.inc:1056 | SAME |
| gta_quaternion_compat.h:114 | `sin_theta = sinf(theta);` | SampGame.inc:1057 | SAME |
| gta_quaternion_compat.h:115 | `if (!isfinite(theta) \|\| !isfinite(sin_theta) \|\|` | SampGame.inc:1058 | SAME |
| gta_quaternion_compat.h:116 | `fabsf(sin_theta) <= 0.000001f) {` | SampGame.inc:1059 | SAME |
| gta_quaternion_compat.h:117 | `return 0;` | SampGame.inc:1060 | SAME |
| gta_quaternion_compat.h:118 | `}` | SampGame.inc:1061 | SAME |
| gta_quaternion_compat.h:119 | `current_weight = sinf((1.0f - amount) * theta) / sin_theta;` | SampGame.inc:1062 | SAME |
| gta_quaternion_compat.h:120 | `target_weight = sinf(amount * theta) / sin_theta;` | SampGame.inc:1063 | SAME |
| gta_quaternion_compat.h:121 | `for (i = 0u; i < 4u; ++i) {` | SampGame.inc:1064 | SAME |
| gta_quaternion_compat.h:122 | `output[i] = current_weight * normalized_current[i] +` | SampGame.inc:1065 | SAME |
| gta_quaternion_compat.h:123 | `target_weight * adjusted_target[i];` | SampGame.inc:1066 | SAME |
| gta_quaternion_compat.h:124 | `}` | SampGame.inc:1067 | SAME |
| gta_quaternion_compat.h:125 | `return samp_gta_quaternion_normalize_wxyz(output, output);` | SampGame.inc:1068 | SAME |
| gta_quaternion_compat.h:126 | `}` | SampGame.inc:1069 | SAME |
