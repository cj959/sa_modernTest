# MAP: ped_is_network_player_compat (libsamp runtime_bridge.c:44851-44878, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: d3994f902108bd62e9f9855757bea4a6f99617ef.
Port has no standalone function. The logic is inline in SampUnoccupied, SampGame.inc:1424-1427 (`net`, local compare, g_sampPed scan, ped type).
Callers in libsamp: 44898 only (vehicle_compat_local_is_first_player_passenger, row 44880, TODO).
Helpers opened: remote_player_compat_resolve_ped 18141-18156 (uses slot->gta_id, slot->gta_ped, memory_is_readable_compat 11878-11895, remote_player_compat_game_pool_get_at not opened), memory_is_readable_compat 11878-11895.
Constants: SAMP_RAKNET_MAX_PLAYERS 1000u (raknet_client_adapter.h:214), SAMP_PED_OFFSET_TYPE 1432u (runtime_bridge.c:528).
Port writers of g_sampPed (SampGame.inc): 2934, 2942, 2952, 3013 (NULL), 2990 (CPopulation::AddPed). libsamp writers of slot->spawned: 17903 (0), 18031 (1); slot->active writers NOT CHECKED. Equivalence of `g_sampPed[k] == o` with `active && spawned && resolve_ped(slot) == occupant` is NOT SHOWN, left as DIFFERENT.
Patch: NONE. Every difference is a gate or needs a restructure (rules 4, 10).
PORT-ONLY: `if (!o) continue;` (:1423) null skip, no libsamp line (libsamp 44856 rejects < 0x10000 and >= 0x80000000 as return 0).
INFERRED / TODO_VERIFY marks: none in 44851-44878.

| libsamp line | statement | port / status |
|---|---|---|
| 44851 | `static int ped_is_network_player_compat(uintptr_t occupant,` | DIFFERENT: no standalone function; inline SampGame.inc:1424-1427 inside SampUnoccupied, `o` = occupant, `me` = local_ped |
| 44852 | `uintptr_t local_ped) {` | syntax (continuation), no code row |
| 44853 | `uint32_t ped_type = 0xFFFFFFFFu;` | MISSING: port reads m_nPedType directly (:1426), no default value |
| 44854 | `uint16_t player_id = 0u;` | -> :1425 `int k = 0` DIFFERENT: int, name `k` |
| 44856 | `if (occupant < 0x10000u \|\| occupant >= 0x80000000u) {` | MISSING: port has only `if (!o) continue;` (:1423), PORT-ONLY null test; the 0x80000000 upper bound cannot be copied for a 64-bit pointer (target pointer width NOT CHECKED) |
| 44857 | `return 0;` | DIFFERENT: port `continue` on null (:1423) only |
| 44858 | `}` | syntax, no code row |
| 44859 | `if (occupant == local_ped) {` | -> :1424 `bool net = o == me;` same compare, DIFFERENT shape (bool init, not an early return) |
| 44860 | `return 1;` | -> :1424 `net` true, skips :1425 loop (`&& !net`), :1426 `if (!net)` false, :1427 passes |
| 44861 | `}` | syntax, no code row |
| 44862 | `for (player_id = 0u; player_id < SAMP_RAKNET_MAX_PLAYERS; ++player_id) {` | -> :1425 `for (int k = 0; k < 1000 && !net; k++)` bound 1000 = SAMP_RAKNET_MAX_PLAYERS (214), same by reading; DIFFERENT: `&& !net` in the condition, literal 1000, int index |
| 44863 | `samp_remote_player_slot_compat *slot =` | MISSING: port has no slot struct, scans g_sampPed (SampGame.inc:66) |
| 44864 | `&g_runtime.remote_player_slots[player_id];` | MISSING: see 44863 |
| 44865 | `if (InterlockedCompareExchange(&slot->active, 0, 0) != 0 &&` | DIFFERENT, gate: port has no `active` test; g_sampPed[k] != NULL is implied by the compare only. Equivalence NOT SHOWN, left uncopied |
| 44866 | `InterlockedCompareExchange(&slot->spawned, 0, 0) != 0 &&` | DIFFERENT, gate: port has no `spawned` test. libsamp writers 17903, 18031; port g_sampPed writers 2934, 2942, 2952, 2990, 3013 listed, not shown equivalent. Left uncopied |
| 44867 | `remote_player_compat_resolve_ped(slot) == occupant) {` | -> :1425 `net = g_sampPed[k] == o` DIFFERENT: libsamp resolves via slot->gta_ped, validity 18148-18149 (range, readable ped+SAMP_PED_OFFSET_MATRIX), else game pool get_at(slot->gta_id) 18153; port holds the CPed pointer directly |
| 44868 | `return 1;` | -> :1425 `net` true, loop ends by `&& !net`; then same as 44860 |
| 44869 | `}` | syntax, no code row |
| 44870 | `}` | syntax, no code row |
| 44871 | `if (memory_is_readable_compat(` | SKIPPED: readability check of occupant+1432 (VirtualQuery based, 11878-11895); port reads the member directly |
| 44872 | `(const void *)(occupant + SAMP_PED_OFFSET_TYPE),` | -> :1426 `o->m_nPedType`: m_nPedType at 0x598 = 1432 (Ped.h:367) = SAMP_PED_OFFSET_TYPE 1432, same offset by reading |
| 44873 | `sizeof(ped_type))) {` | see 44871 |
| 44874 | `memcpy(&ped_type, (const void *)(occupant + SAMP_PED_OFFSET_TYPE),` | -> :1426 read of `o->m_nPedType`; port type int32 (Ped.h:367) vs uint32_t, DIFFERENT |
| 44875 | `sizeof(ped_type));` | see 44874 |
| 44876 | `}` | syntax, no code row |
| 44877 | `return ped_type == 0u;` | -> :1426 `if (!net) net = o->m_nPedType == 0;` compare with 0 same (the port comment cites 44877); DIFFERENT: only evaluated when not matched, unreadable case (0xFFFFFFFF != 0 -> false) has no port line |
| 44878 | `}` | syntax, no code row |

Result: no row is SAME. Open: 44856-44857 range test (port null test PORT-ONLY), 44865-44867 slot gates and ped resolution DIFFERENT, 44871-44875 readability SKIPPED / read-failure default MISSING.
