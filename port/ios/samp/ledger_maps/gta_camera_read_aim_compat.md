# MAP: gta_camera_read_aim_compat (libsamp runtime_bridge.c:43342-43398, ba17472211ee60b211d5b564f8150a0e80367177)

Port lines are in the PATCHED SampGame.inc. ADAPTED: 1-4 (approved in chat). Helpers opened: valid_world_position_compat 40213-40216, gta_entity_read_forward_compat 43187-43207, gta_entity_read_position_compat 39862-39887 (replaced by GetPosition), gta_ped_read_aim_z_compat (row 43209). Caller 43452-43459; 43564 (bullet poller) not copied.
INFERRED / TODO_VERIFY in libsamp: 43352.
PORT-ONLY removed: inline camera read, GetForward() fallback and aim-Z lines.

| libsamp line | statement | port | status |
|---|---|---|---|
| 614 | `#define SAMP_DEG_TO_RAD 0.01745329251994329577f` | SampGame.inc:1981 | same by reading |
| 40213 | `static int valid_world_position_compat(float x, float y, float z) {` | SampGame.inc:1982 | same by reading |
| 40214 | `return isfinite(x) && isfinite(y) && isfinite(z) && x > -20000.0f && x < 20000.0f && y > -20000.0f &&` | SampGame.inc:1983 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 40215 | `y < 20000.0f && z > -1000.0f && z < 200000.0f;` | SampGame.inc:1984 | same by reading |
| 40216 | `}` | SampGame.inc:1985 | same by reading |
| 43187 | `static int gta_entity_read_forward_compat(uintptr_t entity, float out_forward[3]) {` | SampGame.inc:1986 | DIFFERENT (ADAPTED): CPed* |
| 43188 | `uintptr_t matrix = 0u;` | - | SKIPPED: matrix pointer not read directly |
| 43190 | `if (out_forward == NULL \|\| entity < 0x10000u \|\| entity >= 0x80000000u \|\|` | SampGame.inc:1987 | DIFFERENT (ADAPTED): NULL test replaces range and readability tests |
| 43191 | `!memory_is_readable_compat((const void *)(entity + SAMP_PED_OFFSET_MATRIX), sizeof(matrix))) {` | - | SKIPPED: readability check |
| 43192 | `return 0;` | SampGame.inc:1988 | same by reading |
| 43193 | `}` | SampGame.inc:1989 | same by reading |
| 43194 | `memcpy(&matrix, (const void *)(entity + SAMP_PED_OFFSET_MATRIX), sizeof(matrix));` | - | SKIPPED: matrix pointer read |
| 43195 | `if (matrix < 0x10000u \|\| matrix >= 0x80000000u \|\|` | - | SKIPPED: matrix range test |
| 43196 | `!memory_is_readable_compat((const void *)(matrix + SAMP_MATRIX_OFFSET_FORWARD), sizeof(float) * 3u)) {` | - | SKIPPED: readability check |
| 43197 | `return 0;` | - | SKIPPED: see 43196 |
| 43198 | `}` | - | SKIPPED: see 43196 |
| 43200 | `memcpy(out_forward, (const void *)(matrix + SAMP_MATRIX_OFFSET_FORWARD), sizeof(float) * 3u);` | SampGame.inc:1990, SampGame.inc:1991 | DIFFERENT (ADAPTED): entity->GetUp() (matrix offset 32) |
| 43201 | `if (!isfinite(out_forward[0]) \|\| !isfinite(out_forward[1]) \|\| !isfinite(out_forward[2]) \|\|` | SampGame.inc:1992 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 43202 | `(out_forward[0] * out_forward[0] + out_forward[1] * out_forward[1] + out_forward[2] * out_forward[2]) <` | SampGame.inc:1993 | same by reading |
| 43203 | `0.000001f) {` | SampGame.inc:1994 | same by reading |
| 43204 | `return 0;` | SampGame.inc:1995 | same by reading |
| 43205 | `}` | SampGame.inc:1996 | same by reading |
| 43206 | `return 1;` | SampGame.inc:1997 | same by reading |
| 43207 | `}` | SampGame.inc:1998 | same by reading |
| 43342 | `static int gta_camera_read_aim_compat(uintptr_t ped, float out_front[3], float out_position[3], float *out_aim_z) {` | SampGame.inc:1999 | DIFFERENT (ADAPTED): CPed* |
| 43343 | `float aim_raw[12];` | SampGame.inc:2000 | same by reading |
| 43344 | `int from_internal = 0;` | SampGame.inc:2001 | same by reading |
| 43346 | `if (out_front == NULL \|\| out_position == NULL \|\| out_aim_z == NULL) {` | SampGame.inc:2003 | same by reading |
| 43347 | `return 0;` | SampGame.inc:2004 | same by reading |
| 43348 | `}` | SampGame.inc:2005 | same by reading |
| 43349 | `memset(aim_raw, 0, sizeof(aim_raw));` | SampGame.inc:2006 | same by reading |
| 43356 | `if (memory_is_readable_compat((const void *)(uintptr_t)SAMP_ADDR_CAMERA_INTERNAL_AIM, sizeof(aim_raw))) {` | SampGame.inc:2008 | same by reading |
| 43357 | `memcpy(aim_raw, (const void *)(uintptr_t)SAMP_ADDR_CAMERA_INTERNAL_AIM, sizeof(aim_raw));` | SampGame.inc:2009, SampGame.inc:2010, SampGame.inc:2011 | DIFFERENT (ADAPTED): Cams[0].Front and .Source |
| 43358 | `if (isfinite(aim_raw[0]) && isfinite(aim_raw[1]) && isfinite(aim_raw[2]) &&` | SampGame.inc:2012 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 43359 | `isfinite(aim_raw[3]) && isfinite(aim_raw[4]) && isfinite(aim_raw[5]) &&` | SampGame.inc:2013 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 43360 | `valid_world_position_compat(aim_raw[3], aim_raw[4], aim_raw[5]) &&` | SampGame.inc:2014 | same by reading |
| 43361 | `(aim_raw[0] * aim_raw[0] + aim_raw[1] * aim_raw[1] + aim_raw[2] * aim_raw[2]) > 0.000001f) {` | SampGame.inc:2015 | same by reading |
| 43362 | `out_front[0] = aim_raw[0];` | SampGame.inc:2016 | same by reading |
| 43363 | `out_front[1] = aim_raw[1];` | SampGame.inc:2017 | same by reading |
| 43364 | `out_front[2] = aim_raw[2];` | SampGame.inc:2018 | same by reading |
| 43365 | `out_position[0] = aim_raw[3];` | SampGame.inc:2019 | same by reading |
| 43366 | `out_position[1] = aim_raw[4];` | SampGame.inc:2020 | same by reading |
| 43367 | `out_position[2] = aim_raw[5];` | SampGame.inc:2021 | same by reading |
| 43368 | `from_internal = 1;` | SampGame.inc:2022 | same by reading |
| 43369 | `}` | SampGame.inc:2023 | same by reading |
| 43370 | `}` | SampGame.inc:2024 | same by reading |
| 43372 | `if (!from_internal) {` | SampGame.inc:2026 | same by reading |
| 43373 | `float ped_pos[3];` | SampGame.inc:2027 | same by reading |
| 43374 | `if (!gta_entity_read_forward_compat(ped, out_front)) {` | SampGame.inc:2028 | same by reading |
| 43375 | `float angle_rad = 0.0f;` | SampGame.inc:2029 | same by reading |
| 43376 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_ROTATION2), sizeof(angle_rad))) {` | SampGame.inc:2030 | DIFFERENT (ADAPTED): NULL test replaces readability check |
| 43377 | `memcpy(&angle_rad, (const void *)(ped + SAMP_PED_OFFSET_ROTATION2), sizeof(angle_rad));` | SampGame.inc:2031 | DIFFERENT (ADAPTED): m_fDesiredHeading |
| 43378 | `}` | SampGame.inc:2032 | same by reading |
| 43379 | `if (!isfinite(angle_rad)) {` | SampGame.inc:2033 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 43380 | `angle_rad = g_runtime.raknet_spawn_rotation * SAMP_DEG_TO_RAD;` | SampGame.inc:2034, SampGame.inc:2035, SampGame.inc:2036 | DIFFERENT (ADAPTED): spawn rotation via samp_ios_spawn_point |
| 43381 | `}` | SampGame.inc:2037 | same by reading |
| 43382 | `out_front[0] = cosf(angle_rad);` | SampGame.inc:2038 | same by reading |
| 43383 | `out_front[1] = sinf(angle_rad);` | SampGame.inc:2039 | same by reading |
| 43384 | `out_front[2] = 0.0f;` | SampGame.inc:2040 | same by reading |
| 43385 | `}` | SampGame.inc:2041 | same by reading |
| 43386 | `if (!gta_entity_read_position_compat(ped, &ped_pos[0], &ped_pos[1], &ped_pos[2])) {` | SampGame.inc:2042, SampGame.inc:2043, SampGame.inc:2044, SampGame.inc:2045 | DIFFERENT (ADAPTED): GetPosition() with finite test |
| 43387 | `return 0;` | SampGame.inc:2046 | same by reading |
| 43388 | `}` | SampGame.inc:2047, SampGame.inc:2048 | same by reading |
| 43389 | `out_position[0] = ped_pos[0] - (out_front[0] * 2.0f);` | SampGame.inc:2049 | same by reading |
| 43390 | `out_position[1] = ped_pos[1] - (out_front[1] * 2.0f);` | SampGame.inc:2050 | same by reading |
| 43391 | `out_position[2] = ped_pos[2] + 0.7f;` | SampGame.inc:2051 | same by reading |
| 43392 | `}` | SampGame.inc:2052 | same by reading |
| 43394 | `if (!gta_ped_read_aim_z_compat(ped, out_aim_z)) {` | SampGame.inc:2054 | same by reading |
| 43395 | `*out_aim_z = 0.0f;` | SampGame.inc:2055 | same by reading |
| 43396 | `}` | SampGame.inc:2056 | same by reading |
| 43397 | `return from_internal ? 2 : 1;` | SampGame.inc:2057 | same by reading |
| 43398 | `}` | SampGame.inc:2058 | same by reading |
| 43452 | `aim_source = gta_camera_read_aim_compat(ped, sync.camera_front, sync.camera_position, &sync.aim_z);` | SampGame.inc:2063, SampGame.inc:2064, SampGame.inc:2065, SampGame.inc:2066 | DIFFERENT (ADAPTED): locals, not sync fields |
| 43453 | `if (aim_source == 0) {` | SampGame.inc:2067 | same by reading |
| 43454 | `LONG failures = InterlockedIncrement(&g_runtime.aim_sync_failures);` | - | DIFFERENT: crumb log with local rate-limit counter |
| 43455 | `if (failures <= 3 \|\| (failures % 20) == 0) {` | - | DIFFERENT: crumb log with local rate-limit counter |
| 43456 | `runtime_tracef("aim_sync: skip failures=%ld reason=aim_read", (long)failures);` | - | DIFFERENT: crumb log with local rate-limit counter |
| 43457 | `}` | - | syntax only |
| 43458 | `return;` | SampGame.inc:2069 | same by reading |
| 43459 | `}` | SampGame.inc:2070 | same by reading |
