# MAP: remote_player_compat_configure_actor, 0x02AB statement only (libsamp 16037-16066, ba17472)

Partial: only 16051 is mapped. Port head when written: 185f53d + PROOFS_V1. Port lines SampGame.inc:4316-4321 (patched file). Nothing here is SAME.
PROOFS_V1 ADAPTED (user approved "go proofs"): script command 0x02AB SET_CHAR_PROOFS (handler script3.cpp:665-688; the command table index is NOT shown by reading, only the name COMMAND_SET_CHAR_PROOFS at commands.h:692) becomes its handler body, copied statement by statement with the five parameters 1.

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| 16037-16041 | `static void remote_player_compat_configure_actor(uint32_t actor_id, const samp_remote_player_slot_compat *slot) {` and the guard `if (actor_id == 0u) {` | NOT COPIED: gate replaced by `on && g_sampPed[i]` (SampGame.inc:4316), equivalence NOT CHECKED |
| 16044-16049 | comment: STATIC_037 + GTA_REVERSED_REF + TODO_VERIFY, actor kept fully immune so local SP melee cannot start GTA's death task | reported, not copied (TODO_VERIFY mark) |
| 16050 | `failed += gta_script_command_compat(0x087Eu, "ii", (int)actor_id, 1) ? 0u : 1u;` | NOT MAPPED: 0x087E handler not read |
| 16051 | `failed += gta_script_command_compat(0x02ABu, "iiiiii", (int)actor_id, 1, 1, 1, 1, 1) ? 0u : 1u;` | SampGame.inc:4316-4321: five typed flag writes (script3.cpp:669 bullets, 673 flames, 677 explosions, 681 collisions, 685 melee). DIFFERENT (ADAPTED): the handler's if (ScriptParams[n]) / else is reduced to its true branch because all params are the literal 1; CollectParameters(6) and the pool lookup (666-667) become `g_sampPed[i]`; the failed counter has no port line |
| 16052 | `failed += gta_script_command_compat(0x0446u, "ii", (int)actor_id, 0) ? 0u : 1u;` | NOT MAPPED: 0x0446 handler not read |
| 16053-16056 | 0x060B with SAMP_REMOTE_PLAYER_NEUTRAL_DECISION_MAKER | NOT MAPPED |
| 16057 | `failed += gta_script_command_compat(0x03FEu, "ii", (int)actor_id, 0) ? 0u : 1u;` | NOT MAPPED: 0x03FE handler not read |
| 16058-16060 | 07FE fighting style | NOT MAPPED here (the port has SampApplyFightStyle, not compared) |
| 16062-16065 | failed != 0 trace | NOT COPIED: log only |

Timing: libsamp runs configure_actor once at creation (18020) and applies 02AB again at 22792 (other function, not read). The port writes the five flags every tick, directly after the health pin (SampGame.inc:4315).
Why: the engine ignores fall damage when bNotDamagedByCollisions is set (Events.cpp:1466 CEventDamage::AffectsPed, WEAPONTYPE_FALL branch).
