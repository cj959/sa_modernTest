# MAP: remote_player_compat_create_slot (libsamp ba17472), 18016-18019 REMOTEINT_V1 and 17976-17992 SKINCREATE_V1, port head 8947319a8

Partial: 17953-17975, 17983-17989 and 17994 on are not mapped. Nothing here is SAME.

## SKINCREATE_V1 (ADAPTED, user go this session)
| libsamp line | statement (verbatim) | port / status |
|---|---|---|
| 15898-15899 | `return skin >= 0 && skin <= SAMP_REMOTE_PLAYER_COMPAT_SKIN_MAX && object_compat_model_available(skin);` (SKIN_MAX = 311, line 1085) | DIFFERENT (ADAPTED): `m >= 0 && m <= 311 && CModelInfo::GetModelInfo(m)` (ModelInfo.h:100). object_compat_model_available (7740-7755) = model_info_ptr != 0 (7551-7565, table 20000 entries), then a key check only for custom models (7747-7754). Port does only the pointer check. Custom-model branch NOT CHECKED for ids 0..311 (samp_asset_model_is_indexed_compat) |
| 17976 | `if (!remote_player_compat_skin_valid(slot->skin)) {` | SampGame.inc:3698 (patched file) `if (!(...)) continue;` DIFFERENT (ADAPTED) |
| 17977-17980 | blocked_logged CAS and runtime_tracef | NOT COPIED (log only, no port equivalent) |
| 17981 | `return 0;` | DIFFERENT: `continue` in the per-player loop, so that player's later code is skipped this frame |
| 17991 | `gta_streaming_request_model_compat(slot->skin, SAMP_REMOTE_PLAYER_COMPAT_MODEL_LOAD_FLAGS);` (0x06, line 1087) | SampGame.inc:3699 `CStreaming::RequestModel(m, STRFLAG_DONTDELETE \| STRFLAG_MISSION_REQUIRED)` (streaming.cpp:778; 0x2 + 0x4, Streaming.h:19-20). libsamp wrapper (38873-38889) also skips when model_info is 0; the gate above already covers it |
| 17992 | `gta_streaming_load_all_requested_compat(0);` | SampGame.inc:3700 `CStreaming::LoadAllRequestedModels(false)` (streaming.cpp:1638; libsamp wrapper 38909-38914 calls the engine with 0). Blocking, frame stall risk NOT CHECKED |

Removed PORT-ONLY (user go): skin swap to model 7 incl. the 290-299 SampSpecialSkin clause, ped-type and IMG gate with m = 0 fallback, SKINASYNC and 3 s CJ fallback, SKINUPGRADE block and its statics (pedWant, skOk, upAt, reqAt, mWant).
NOT CHECKED: whether AddPed is safe if the load did not finish; whether LoadAllRequestedModels returns early (bInsideLoadAll guard, streaming.cpp:1640-1645).

## REMOTEINT_V1 (earlier, unchanged)
| libsamp line | port / status |
|---|---|
| 18016 (0173) | DIFFERENT, not touched: port sets heading every frame; belongs to the facing item |
| 18017 | SampGame.inc: `int ri = samp_ios_interior(); if (ri > 0)`. DIFFERENT: libsamp reads persistent g_runtime.raknet_interior, port reads the per-tick snapshot |
| 18018 | SampGame.inc: g_sampPed[i]->SetAreaCode(ri) (script11.cpp:976-979) |
| 18019 | closing brace |
