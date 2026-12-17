# MAP: remote_player_compat_apply_health_state (libsamp 18158-18182, ba17472)

Whole function. Port head when written: 111dd06 + HEALTHPIN_V1. Port lines are in the patched files: SampGame.inc:16 (declaration), SampGame.inc:4315 (the write), samp_net_ios.cpp:2182 (getter). Nothing here is SAME.
HEALTHPIN_V1 ADAPTED (user approved "go BOTH"): raw memcpy at ped+1344/+1352 becomes the typed CPed fields (Ped.h:350 comment 0x540, Ped.h:352 comment 0x548; offsets equal libsamp 519-520). Callers 18027, 19683, 19904, 20693 are DIFFERENT: libsamp calls on creation and on each sync arm, the port writes every game tick for every active remote ped, directly after SampRemoteDriveBy.

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| 18158 | `static void remote_player_compat_apply_health_state(samp_remote_player_slot_compat *slot) {` | no port function: the block sits in the per-tick remote ped loop (DIFFERENT) |
| 18159-18161 | `uintptr_t ped = 0u; float health = 0.0f; float armour = 0.0f;` | NOT COPIED: locals; the port uses literals/inline reads (no variable, rule 17) |
| 18163-18165 | `if (slot == NULL \|\| slot->gta_id == 0u) { return; }` | SampGame.inc:4315 gate `on && g_sampPed[i]` DIFFERENT: slot/gta_id test replaced by the existing ped test, equivalence NOT CHECKED |
| 18167-18172 | `ped = remote_player_compat_resolve_ped(slot); if (ped == 0u \|\| !memory_is_readable_compat((const void *)(ped + SAMP_PED_OFFSET_ARMOUR), sizeof(float))) { return; } ` | NOT COPIED: resolve_ped and readable check; the port holds the CPed pointer in g_sampPed[i] |
| 18174-18177 | comment: STATIC_037 + TODO_VERIFY, remote health is UI/network state, ped kept alive locally | reported, not copied (TODO_VERIFY mark) |
| 18178 | `health = SAMP_REMOTE_PLAYER_PED_HEALTH_GUARD;` | SampGame.inc:4315 `g_sampPed[i]->m_nHealth = 100.0f;` DIFFERENT (ADAPTED): literal = SAMP_REMOTE_PLAYER_PED_HEALTH_GUARD (1096: `#define SAMP_REMOTE_PLAYER_PED_HEALTH_GUARD 100.0f`) |
| 18179 | `armour = (float)slot->armour;` | SampGame.inc:4315 `(float)samp_ios_remote_armour(i)`; getter samp_net_ios.cpp:2182 returns g_rp[id].armour (:775, set from the sync, libsamp slot->armour = sync->armour 16012, 19470, 19881). Equivalence NOT CHECKED |
| 18180 | `memcpy((void *)(ped + SAMP_PED_OFFSET_HEALTH), &health, sizeof(health));` | SampGame.inc:4315 `g_sampPed[i]->m_nHealth = ...` DIFFERENT (ADAPTED): typed field instead of memcpy |
| 18181 | `memcpy((void *)(ped + SAMP_PED_OFFSET_ARMOUR), &armour, sizeof(armour));` | SampGame.inc:4315 `g_sampPed[i]->m_nArmour = ...` DIFFERENT (ADAPTED): typed field instead of memcpy |
| 18182 | `}` | closes the block on the same tagged line |

Not checked: SampGame.inc:1738 skips peds with m_nHealth <= 0; with health pinned it now never triggers, so it depends only on samp_ios_remote_health(i). Server death event path (libsamp apply_event 18114) not read. A single fall or hit above 100 can still kill a ped (libsamp has the same limit).
