# MAP: gta_ped_read_aim_z_compat (libsamp runtime_bridge.c:43209-43241, ba17472211ee60b211d5b564f8150a0e80367177)

Port base f85eb00c169e074b27c7f20abc94ea3591eb6032. Port lines are in the PATCHED files. ADAPTED: 1-2 and the engine accessor (approved in chat). Caller 43394-43396.
INFERRED / TODO_VERIFY in libsamp: 43218 (STATIC_037 + GTA_REVERSED_REF + TODO_VERIFY).

| libsamp line | statement | port | status |
|---|---|---|---|
| 43209 | `static int gta_ped_read_aim_z_compat(uintptr_t ped, float *out_aim_z) {` | SampGame.inc:1916 | DIFFERENT (ADAPTED): CPed* for uintptr_t |
| 43210 | `uintptr_t player_info = 0u;` | SampGame.inc:1917 | DIFFERENT (ADAPTED): CPlayerPedData* |
| 43211 | `float aim_z = 0.0f;` | SampGame.inc:1918 | same by reading |
| 43213 | `if (out_aim_z == NULL \|\| ped < 0x10000u \|\| ped >= 0x80000000u) {` | SampGame.inc:1920 | DIFFERENT (ADAPTED): NULL test replaces range tests |
| 43214 | `return 0;` | SampGame.inc:1921 | same by reading |
| 43215 | `}` | SampGame.inc:1922 | same by reading |
| 43222 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_AIM_Z), sizeof(aim_z))) {` | - | SKIPPED: readability check |
| 43223 | `memcpy(&aim_z, (const void *)(ped + SAMP_PED_OFFSET_AIM_Z), sizeof(aim_z));` | SampGame.inc:1924, PedIK.h:73 | DIFFERENT (ADAPTED): accessor on m_ik.m_torsoOrien.pitch replaces memcpy from ped+1300 |
| 43224 | `if (isfinite(aim_z) && aim_z > -10.0f && aim_z < 10.0f) {` | SampGame.inc:1925 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 43225 | `*out_aim_z = aim_z;` | SampGame.inc:1926 | same by reading |
| 43226 | `return 1;` | SampGame.inc:1927 | same by reading |
| 43227 | `}` | SampGame.inc:1928 | same by reading |
| 43228 | `}` | - | syntax only |
| 43229 | `if (memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_PLAYER_INFO), sizeof(player_info))) {` | - | SKIPPED: readability check |
| 43230 | `memcpy(&player_info, (const void *)(ped + SAMP_PED_OFFSET_PLAYER_INFO), sizeof(player_info));` | SampGame.inc:1929 | DIFFERENT (ADAPTED): GetPlayerData() replaces memcpy from ped+1152 |
| 43231 | `if (player_info >= 0x10000u && player_info < 0x80000000u &&` | SampGame.inc:1930 | DIFFERENT (ADAPTED): NULL test replaces range tests |
| 43232 | `memory_is_readable_compat((const void *)(player_info + 84u), sizeof(aim_z))) {` | - | SKIPPED: readability check |
| 43233 | `memcpy(&aim_z, (const void *)(player_info + 84u), sizeof(aim_z));` | SampGame.inc:1931 | DIFFERENT (ADAPTED): m_fLookPitch replaces memcpy from +84 |
| 43234 | `if (isfinite(aim_z) && aim_z > -10.0f && aim_z < 10.0f) {` | SampGame.inc:1932 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 43235 | `*out_aim_z = aim_z;` | SampGame.inc:1933 | same by reading |
| 43236 | `return 1;` | SampGame.inc:1934 | same by reading |
| 43237 | `}` | SampGame.inc:1935 | same by reading |
| 43238 | `}` | SampGame.inc:1936 | same by reading |
| 43239 | `}` | - | syntax only |
| 43240 | `return 0;` | SampGame.inc:1937 | same by reading |
| 43241 | `}` | SampGame.inc:1938 | same by reading |
| 43394 | `if (!gta_ped_read_aim_z_compat(ped, out_aim_z)) {` | SampGame.inc:1961 | same by reading |
| 43395 | `*out_aim_z = 0.0f;` | SampGame.inc:1962 | same by reading |
| 43396 | `}` | SampGame.inc:1963 | same by reading |
