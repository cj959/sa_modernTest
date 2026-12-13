# MAP: gta_camera_zoom_weapon_state_compat (libsamp runtime_bridge.c:43292-43340, ba17472211ee60b211d5b564f8150a0e80367177)

Port lines are in the PATCHED SampGame.inc. ADAPTED: 1-2 (approved in chat). Helper 43295 -> row 43288. Caller 43460 (value passed to samp_ios_send_aim).
INFERRED / TODO_VERIFY in libsamp: none; 43299 STATIC_037 + GTA_REVERSED_REF.
PORT-ONLY removed: inline ws / zb lines that had no weapon type test.

| libsamp line | statement | port | status |
|---|---|---|---|
| 43292 | `static uint8_t gta_camera_zoom_weapon_state_compat(uintptr_t ped, uint8_t weapon) {` | SampGame.inc:1942 | DIFFERENT (ADAPTED): CPed*, unsigned char |
| 43293 | `float zoom = 0.0f;` | SampGame.inc:1943 | same by reading |
| 43294 | `unsigned int zoom_byte = 0u;` | SampGame.inc:1944 | same by reading |
| 43295 | `unsigned int weapon_state = gta_weapon_uses_clip_state_compat(weapon) ? 2u : 0u;` | SampGame.inc:1945 | same by reading |
| 43296 | `uint8_t slot = 0u;` | SampGame.inc:1946 | DIFFERENT (ADAPTED): unsigned char |
| 43302 | `if (ped >= 0x10000u && ped < 0x80000000u &&` | SampGame.inc:1948 | DIFFERENT (ADAPTED): NULL test replaces range tests |
| 43303 | `memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_CURRENT_WEAPON_SLOT), sizeof(slot))) {` | - | SKIPPED: readability check |
| 43304 | `memcpy(&slot, (const void *)(ped + SAMP_PED_OFFSET_CURRENT_WEAPON_SLOT), sizeof(slot));` | SampGame.inc:1949 | DIFFERENT (ADAPTED): m_nCurrentWeapon |
| 43305 | `if (slot < 13u) {` | SampGame.inc:1950 | same by reading |
| 43306 | `uintptr_t slot_addr = ped + SAMP_PED_OFFSET_WEAPON_SLOTS + ((uintptr_t)slot * SAMP_WEAPON_SLOT_SIZE);` | SampGame.inc:1951 | DIFFERENT (ADAPTED): CWeapon* into m_WeaponSlots |
| 43307 | `uint32_t slot_weapon = 0u;` | SampGame.inc:1952 | same by reading |
| 43308 | `uint32_t slot_state = 0u;` | SampGame.inc:1953 | same by reading |
| 43309 | `uint32_t ammo_in_clip = 0u;` | SampGame.inc:1954 | same by reading |
| 43310 | `if (memory_is_readable_compat((const void *)slot_addr, SAMP_WEAPON_SLOT_SIZE)) {` | - | SKIPPED: readability check |
| 43311 | `memcpy(&slot_weapon, (const void *)(slot_addr + SAMP_WEAPON_SLOT_OFFSET_TYPE), sizeof(slot_weapon));` | SampGame.inc:1955 | DIFFERENT (ADAPTED): m_eWeaponType |
| 43312 | `memcpy(&slot_state, (const void *)(slot_addr + SAMP_WEAPON_SLOT_OFFSET_STATE), sizeof(slot_state));` | SampGame.inc:1956 | DIFFERENT (ADAPTED): m_eState |
| 43313 | `memcpy(&ammo_in_clip, (const void *)(slot_addr + SAMP_WEAPON_SLOT_OFFSET_AMMO_IN_CLIP),` | SampGame.inc:1957 | DIFFERENT (ADAPTED): m_nAmmoInClip |
| 43314 | `sizeof(ammo_in_clip));` | - | SKIPPED: rest of 43313 |
| 43315 | `if (slot_weapon == (uint32_t)weapon \|\| weapon == 0u) {` | SampGame.inc:1958 | same by reading |
| 43316 | `if (slot_state == 2u) {` | SampGame.inc:1959 | same by reading |
| 43317 | `weapon_state = 3u;` | SampGame.inc:1960 | same by reading |
| 43318 | `} else if (ammo_in_clip > 1u && ammo_in_clip < 1000000u) {` | SampGame.inc:1961 | same by reading |
| 43319 | `weapon_state = 2u;` | SampGame.inc:1962 | same by reading |
| 43320 | `} else if (ammo_in_clip == 1u) {` | SampGame.inc:1963 | same by reading |
| 43321 | `weapon_state = 1u;` | SampGame.inc:1964 | same by reading |
| 43322 | `} else {` | SampGame.inc:1965 | same by reading |
| 43323 | `weapon_state = 0u;` | SampGame.inc:1966 | same by reading |
| 43324 | `}` | SampGame.inc:1967 | same by reading |
| 43325 | `}` | SampGame.inc:1968 | same by reading |
| 43326 | `}` | - | syntax only |
| 43327 | `}` | SampGame.inc:1969 | same by reading |
| 43328 | `}` | SampGame.inc:1970 | same by reading |
| 43329 | `if (memory_is_readable_compat((const void *)(uintptr_t)SAMP_ADDR_CAMERA_EXT_ZOOM, sizeof(zoom))) {` | - | SKIPPED: readability check |
| 43330 | `memcpy(&zoom, (const void *)(uintptr_t)SAMP_ADDR_CAMERA_EXT_ZOOM, sizeof(zoom));` | SampGame.inc:1971 | DIFFERENT (ADAPTED): TheCamera.Cams[0].FOV |
| 43331 | `zoom = (zoom - 35.0f) / 35.0f;` | SampGame.inc:1972 | same by reading |
| 43332 | `if (isfinite(zoom) && zoom > 0.0f) {` | SampGame.inc:1973 | DIFFERENT (ADAPTED): __builtin_isfinite |
| 43333 | `if (zoom > 1.0f) {` | SampGame.inc:1974 | same by reading |
| 43334 | `zoom = 1.0f;` | SampGame.inc:1975 | same by reading |
| 43335 | `}` | SampGame.inc:1976 | same by reading |
| 43336 | `zoom_byte = (unsigned int)(zoom * 63.0f + 0.5f);` | SampGame.inc:1977 | same by reading |
| 43337 | `}` | SampGame.inc:1978 | same by reading |
| 43338 | `}` | - | syntax only |
| 43339 | `return (uint8_t)((zoom_byte & 0x3Fu) \| ((weapon_state & 0x03u) << 6));` | SampGame.inc:1979 | same by reading |
| 43340 | `}` | SampGame.inc:1980 | same by reading |
| 43460 | `sync.zoom_weapon_state = gta_camera_zoom_weapon_state_compat(ped, weapon);` | SampGame.inc:2006, SampGame.inc:2009 | DIFFERENT: passed as argument, not a sync field |
