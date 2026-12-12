# gta_ped_read_sync_animation_compat (runtime_bridge.c:42005-42071), patch ANIM_V3

libsamp ba17472211ee60b211d5b564f8150a0e80367177, port d2ced3e1d4c2246baf3e6e9553828d74a28fae0a (pre-patch lines). Nothing here is SAME.
Caller: 45728. Helpers opened: gta_anim_assoc_read_sync_candidate_compat 41969-42003 (own row), samp_animation_index_from_gta_anim_compat 41860-41967 (own row), gta_entity_rw_object_compat 40751-40757, constants 356-365, 586.
No INFERRED or TODO_VERIFY marks inside 42005-42071.

| libsamp line | port line | status |
|---|---|---|
| 42006-42013 locals, best_score = -1.0f, found = 0 | SampGame.inc:1344-1345 bestIdx, bestFlags, scanned, found, bestScore = -1.0f | same init values by reading |
| 42015-42018 out null, runtime ready, clump offset ready | none | SKIPPED: Windows runtime readiness and clump offset |
| 42020 rw_object = *(u32*)(ped+24) (586) | SampGame.inc:1346 `me->m_pRwObject` (Entity.h:68, 0x18) | same offset by reading, pointer width NOT CHECKED |
| 42021-42024, 42026-42029 plausible and readable | none | SKIPPED |
| 42025 clump_data = *(rw_object + clump_offset), 42032 link = *clump_data | SampGame.inc:1347 RpAnimBlendClumpGetFirstAssociation(clump) (AnimBlendUpdate.cpp:1086-1095: m_list.pNext, NULL if not initialized) | DIFFERENT: accessor, not the raw read |
| 42033 loop: link plausible, scanned < 24 (365) | SampGame.inc:1348 `a && scanned < 24` | same bound by reading |
| 42039 ++scanned | SampGame.inc:1350 | same |
| 42040-42043 assoc = link - 4 (356) | ANIMBLENDASSOC_FROM_LINK (Animation macro, minus sizeof(void*)) | DIFFERENT: link at +4 holds on 4-byte pointers, no assert |
| 42044 candidate reader | SampGame.inc:1351-1357 inline | own row 41969, NOT TOUCHED; field offsets 14, 24, 44, 46 match AnimBlendAssociation.h:106-120 by arithmetic with 4-byte pointers |
| 42045-42048 score = blend, + 0.125f if flags & 0x10 | SampGame.inc:1360 | same by reading |
| 42049-42053 `!found \|\| score > best_score`, best = candidate | SampGame.inc:1361 | same by reading; port stores index and (int)(short)fl, libsamp stores the struct with (int16_t)flags (42000) |
| 42056-42058 readable next link | none | SKIPPED |
| 42059 next_link = *link | SampGame.inc nx = RpAnimBlendGetNextAssociation(a) (RpAnimBlendClump.cpp:448-456) | COPIED (ANIM_V3) |
| 42060-42062 next_link == link break | SampGame.inc `if (nx == a) break;` | COPIED (ANIM_V3); a == link - 4 so the test is the same |
| 42063 link = next_link | SampGame.inc `a = nx;` | COPIED (ANIM_V3) |
| 42066-42070 not found return 0, else *out = best | SampGame.inc:1366 samp_ios_set_onfoot_anim(found ? bestIdx : 0, found ? bestFlags : 0) | DIFFERENT: plumbing; zero when not found is a caller default (45728-45731) NOT CHECKED |

PORT-ONLY: none added here.
NOTED, NOT TOUCHED: 41986 isfinite(blend_amount) has no port line; port accepts +inf (blend > 0.001f is true for +inf).
NOTED, NOT TOUCHED: SampAnimIndex table (SampGame.inc:1325-1340) compared with 41860-41967 by reading, no mismatch found; row 41860 has no MAP, stays TODO.
