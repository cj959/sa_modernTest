# MAP: bullet_impact_read_weapon_compat (libsamp runtime_bridge.c:43637-43649, ba17472211ee60b211d5b564f8150a0e80367177)

Port lines are in the PATCHED SampGame.inc. ADAPTED: 1 (approved in chat). Caller 43770 in the impact callback; 43756 declares the output.
INFERRED / TODO_VERIFY: none in 43637-43649.

| libsamp line | statement | port | status |
|---|---|---|---|
| 43637 | `static int bullet_impact_read_weapon_compat(uintptr_t weapon_ptr, uint8_t *out_weapon) {` | SampGame.inc:2103 | DIFFERENT (ADAPTED): int weapon_value for uintptr_t weapon_ptr |
| 43638 | `uint32_t weapon = 0u;` | SampGame.inc:2104 | same by reading |
| 43639 | `if (out_weapon == NULL \|\| weapon_ptr < 0x10000u \|\| weapon_ptr >= 0x80000000u \|\|` | SampGame.inc:2105 | DIFFERENT (ADAPTED): NULL test only; range tests dropped |
| 43640 | `!memory_is_readable_compat((const void *)weapon_ptr, sizeof(weapon))) {` | - | SKIPPED: readability check |
| 43641 | `return 0;` | SampGame.inc:2106 | same by reading |
| 43642 | `}` | SampGame.inc:2107 | same by reading |
| 43643 | `memcpy(&weapon, (const void *)weapon_ptr, sizeof(weapon));` | SampGame.inc:2108 | DIFFERENT (ADAPTED): value assigned instead of memcpy through the pointer |
| 43644 | `if (weapon > 0xFFu \|\| !local_weapon_is_firearm_compat((uint8_t)weapon)) {` | SampGame.inc:2109 | DIFFERENT (ADAPTED): SampFirearm for local_weapon_is_firearm_compat (43115-43117, same by reading SampGame.inc:1629) |
| 43645 | `return 0;` | SampGame.inc:2110 | same by reading |
| 43646 | `}` | SampGame.inc:2111 | same by reading |
| 43647 | `*out_weapon = (uint8_t)weapon;` | SampGame.inc:2112 | same by reading |
| 43648 | `return 1;` | SampGame.inc:2113 | same by reading |
| 43649 | `}` | SampGame.inc:2114 | same by reading |
| 43756 | `uint8_t weapon = 0u;` | SampGame.inc:2118 | same by reading |
| 43770 | `!bullet_impact_read_weapon_compat(weapon_ptr, &weapon) \|\| start == NULL \|\|` | SampGame.inc:2119 | DIFFERENT (ADAPTED): passes the value; other callback conditions not part of this row |
