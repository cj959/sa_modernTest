# gta_player_ped_set_loaded_model_direct_compat, libsamp 36147-36354 (SKINMAP_V1)

libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 001c1de92aad8aacd4a66d0e78487e84f71f6367. Docs only, no code changed.
Callers in libsamp: 17849, 36368, 36456, 46286 (class selection), 46432 (spawn). The port has one path for all of them.
Helper 31874-31889 local_spawn_skin_apply_enabled_compat: static enabled = 1, env SAMP_LOCAL_SPAWN_SKIN_APPLY_ENV may turn it off (31883-31886). Port has no env gate, so it behaves as the default (DIFFERENT, MISSING getenv).
PORT-ONLY in the port skin path: m_motionAnimGroup save and restore (SampGame.inc:2722, 2727), -1 write (2724), model streaming request and release (2706-2718, 2732), SampSpecialSkin 290-299 (2628-2652), skinscan crumbs (2676-2694).

| libsamp line | statement (verbatim) | status | port line / reason |
|---|---|---|---|
| 36147 | `static int gta_player_ped_set_loaded_model_direct_compat(uintptr_t ped, int32_t model,` | DIFFERENT | port SampApplyLocalLook(CPed *me) SampGame.inc:2671; skin and seq come from samp_ios_local_skin (samp_net_ios.cpp:1676); no model/reason args |
| 36148 | `const char *reason) {` | DIFFERENT | port SampApplyLocalLook(CPed *me) SampGame.inc:2671; skin and seq come from samp_ios_local_skin (samp_net_ios.cpp:1676); no model/reason args |
| 36149 | `#if defined(__i386__) \|\| defined(_M_IX86)` | SKIPPED | x86 build guard |
| 36150 | `typedef void(SAMP_THISCALL *gta_entity_destroy_rw_fn)(void *entity);` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36151 | `typedef void(SAMP_THISCALL *gta_entity_set_model_fn)(void *entity, uint32_t model);` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36152 | `samp_model_streaming_snapshot_compat stream;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36153 | `gta_entity_destroy_rw_fn destroy_rw = NULL;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36154 | `gta_entity_set_model_fn set_model = NULL;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36155 | `gta_scalar_deleting_dtor_fn destroy_follow_task =` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36156 | `(gta_scalar_deleting_dtor_fn)(uintptr_t)SAMP_GTA_FUNC_CTASK_COMPLEX_FOLLOW_NODE_SCALAR_DTOR;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36157 | `uintptr_t vtable = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36158 | `uintptr_t destroy_rw_addr = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36159 | `uintptr_t set_model_addr = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36160 | `uintptr_t intelligence = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36161 | `uintptr_t follow_task = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36162 | `uintptr_t before_rw = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36163 | `uintptr_t after_rw = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36164 | `uint16_t before_model = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36165 | `uint16_t after_model = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36166 | `uint16_t requested_model = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36167 | `uint32_t before_visibility_flags = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36168 | `uint32_t after_visibility_flags = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36169 | `uint8_t clothes_rebuild_opcode = 0u;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36170 | `int follow_task_destroyed = 0;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36171 | `int clothes_rebuild_guarded = 0;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36172 | `int applied = 0;` | SKIPPED | Windows function pointers and raw addresses; engine virtuals are called directly |
| 36174 | `memset(&stream, 0, sizeof(stream));` | SKIPPED | memset of the Windows snapshot struct |
| 36175 | `if (ped < 0x10000u \|\| ped >= 0x80000000u \|\| model < 0 \|\|` | DIFFERENT | model limits: SAME values at samp_net_ios.cpp:1651 (cs < 0 || cs > 311 || cs == 74; 311 = runtime_bridge.c:1085); ped address range test SKIPPED (Windows memory) |
| 36176 | `model > SAMP_REMOTE_PLAYER_COMPAT_SKIN_MAX \|\| model == 74 \|\|` | DIFFERENT | model limits: SAME values at samp_net_ios.cpp:1651 (cs < 0 || cs > 311 || cs == 74; 311 = runtime_bridge.c:1085); ped address range test SKIPPED (Windows memory) |
| 36177 | `!object_compat_capture_model_streaming_snapshot(model, &stream) \|\|` | DIFFERENT | port: mi->GetModelType() == MI_TYPE_PED && IsObjectInCdImage (SampGame.inc:2700), !HasModelLoaded request and wait (SampGame.inc:2706-2718); streaming snapshot struct has no equivalent |
| 36178 | `!object_compat_model_stream_ready(&stream)) {` | DIFFERENT | port: mi->GetModelType() == MI_TYPE_PED && IsObjectInCdImage (SampGame.inc:2700), !HasModelLoaded request and wait (SampGame.inc:2706-2718); streaming snapshot struct has no equivalent |
| 36179 | `runtime_tracef(` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36180 | `"player_ped_model: defer reason=%s ped=0x%08lx model=%ld "` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36181 | `"model_info=0x%08lx state=%u rw=0x%08lx "` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36182 | `"evidence=STATIC_037:samp.dll+0x9EF50,+0xAFF50,PROBE_TRACE,TODO_VERIFY",` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36183 | `reason != NULL ? reason : "unknown", (unsigned long)ped, (long)model,` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36184 | `(unsigned long)stream.model_info, (unsigned)stream.dff_stream.load_state,` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36185 | `(unsigned long)stream.rw_object);` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36186 | `return 0;` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36187 | `}` | DIFFERENT | port requests the model (SampGame.inc:2712) and logs skin_apply: requested (2715) instead of the defer trace and return 0 |
| 36188 | `if (!memory_is_readable_compat((const void *)ped,` | SKIPPED | Windows readable/writable memory checks |
| 36189 | `SAMP_ENTITY_OFFSET_MODEL_INDEX + sizeof(requested_model)) \|\|` | SKIPPED | Windows readable/writable memory checks |
| 36190 | `!memory_is_writable_compat((void *)(ped + SAMP_ENTITY_OFFSET_MODEL_INDEX),` | SKIPPED | Windows readable/writable memory checks |
| 36191 | `sizeof(requested_model))) {` | SKIPPED | Windows readable/writable memory checks |
| 36192 | `return 0;` | SKIPPED | Windows readable/writable memory checks |
| 36193 | `}` | SKIPPED | Windows readable/writable memory checks |
| 36195 | `memcpy(&vtable, (const void *)ped, sizeof(vtable));` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36196 | `if (vtable != SAMP_GTA_VTBL_CPLAYERPED \|\|` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36197 | `!memory_is_readable_compat(` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36198 | `(const void *)(vtable + SAMP_CENTITY_DESTROY_RW_VTABLE_OFFSET),` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36199 | `sizeof(destroy_rw_addr)) \|\|` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36200 | `!memory_is_readable_compat(` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36201 | `(const void *)(vtable + SAMP_CENTITY_SET_MODEL_VTABLE_OFFSET),` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36202 | `sizeof(set_model_addr))) {` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36203 | `runtime_tracef(` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36204 | `"player_ped_model: reject reason=%s ped=0x%08lx model=%ld "` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36205 | `"vtable=0x%08lx evidence=STATIC_037,TODO_VERIFY",` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36206 | `reason != NULL ? reason : "unknown", (unsigned long)ped, (long)model,` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36207 | `(unsigned long)vtable);` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36208 | `return 0;` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36209 | `}` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36210 | `memcpy(&destroy_rw_addr,` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36211 | `(const void *)(vtable + SAMP_CENTITY_DESTROY_RW_VTABLE_OFFSET),` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36212 | `sizeof(destroy_rw_addr));` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36213 | `memcpy(&set_model_addr,` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36214 | `(const void *)(vtable + SAMP_CENTITY_SET_MODEL_VTABLE_OFFSET),` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36215 | `sizeof(set_model_addr));` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36216 | `if (!gta_code_ptr_compat(destroy_rw_addr) \|\|` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36217 | `!gta_code_ptr_compat(set_model_addr)) {` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36218 | `runtime_tracef(` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36219 | `"player_ped_model: reject reason=%s ped=0x%08lx model=%ld "` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36220 | `"destroy_rw=0x%08lx set_model=0x%08lx "` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36221 | `"evidence=STATIC_037,TODO_VERIFY",` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36222 | `reason != NULL ? reason : "unknown", (unsigned long)ped, (long)model,` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36223 | `(unsigned long)destroy_rw_addr, (unsigned long)set_model_addr);` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36224 | `return 0;` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36225 | `}` | SKIPPED | vtable read and validation; engine calls CPed::DeleteRwObject (vtable 8) and SetModelIndex (vtable 5), Ped.h:419-420 = libsamp offsets 0x20 and 0x14 (36198, 36201) |
| 36240 | `clothes_rebuild_opcode = read_game_u8(SAMP_ADDR_CLOTHES_REBUILD_PLAYER);` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36241 | `if (clothes_rebuild_opcode == 0x56u) {` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36242 | `const uint8_t ret_opcode = 0xC3u;` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36243 | `clothes_rebuild_guarded = patch_copy_expected_first_byte(` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36244 | `SAMP_ADDR_CLOTHES_REBUILD_PLAYER, &ret_opcode, sizeof(ret_opcode),` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36245 | `0x56u, "clothes_rebuild_player_lazy");` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36246 | `} else if (clothes_rebuild_opcode == 0xC3u) {` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36247 | `clothes_rebuild_guarded = 1;` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36248 | `}` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36249 | `if (!clothes_rebuild_guarded) {` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36250 | `runtime_tracef(` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36251 | `"player_ped_model: defer reason=%s ped=0x%08lx model=%ld "` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36252 | `"clothes_rebuild_opcode=0x%02x "` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36253 | `"evidence=STATIC_037:samp.dll+0xAFF82,TODO_VERIFY",` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36254 | `reason != NULL ? reason : "unknown", (unsigned long)ped, (long)model,` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36255 | `(unsigned)clothes_rebuild_opcode);` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36256 | `return 0;` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36257 | `}` | MISSING | S2 clothes rebuild guard, x86 byte patch of 0x5A82C0. Engine CPed::SetModelIndex (Ped.cpp:518-545 read) does not call CClothes::RebuildPlayer in the lines read; rest of the body and equivalence NOT CHECKED |
| 36259 | `if (memory_is_readable_compat(` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36260 | `(const void *)(ped + SAMP_PED_OFFSET_INTELLIGENCE),` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36261 | `sizeof(intelligence))) {` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36262 | `memcpy(&intelligence,` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36263 | `(const void *)(ped + SAMP_PED_OFFSET_INTELLIGENCE),` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36264 | `sizeof(intelligence));` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36265 | `if (intelligence >= 0x10000u && intelligence < 0x80000000u &&` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36266 | `memory_is_readable_compat(` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36267 | `(const void *)(intelligence +` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36268 | `SAMP_PED_INTELLIGENCE_FOLLOW_TASK_OFFSET),` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36269 | `sizeof(follow_task)) &&` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36270 | `memory_is_writable_compat(` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36271 | `(void *)(intelligence +` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36272 | `SAMP_PED_INTELLIGENCE_FOLLOW_TASK_OFFSET),` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36273 | `sizeof(follow_task))) {` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36274 | `memcpy(&follow_task,` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36275 | `(const void *)(intelligence +` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36276 | `SAMP_PED_INTELLIGENCE_FOLLOW_TASK_OFFSET),` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36277 | `sizeof(follow_task));` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36278 | `if (follow_task >= 0x10000u && follow_task < 0x80000000u &&` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36279 | `memory_is_readable_compat((const void *)follow_task,` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36280 | `sizeof(uintptr_t)) &&` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36281 | `gta_code_ptr_compat(` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36282 | `SAMP_GTA_FUNC_CTASK_COMPLEX_FOLLOW_NODE_SCALAR_DTOR)) {` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36283 | `(void)destroy_follow_task((void *)follow_task, 1u);` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36284 | `follow_task = 0u;` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36285 | `memcpy((void *)(intelligence +` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36286 | `SAMP_PED_INTELLIGENCE_FOLLOW_TASK_OFFSET),` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36287 | `&follow_task, sizeof(follow_task));` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36288 | `follow_task_destroyed = 1;` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36289 | `}` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36290 | `}` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36291 | `}` | MISSING | S1 follow-node task at CPedIntelligence+0x2C; engine field NOT FOUND in the lines read (PedIntelligence.h, Ped.h:318 gives only the 0x47C pointer); NOT CHECKED |
| 36293 | `memcpy(&before_rw, (const void *)(ped + SAMP_ENTITY_OFFSET_RW_OBJECT),` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36294 | `sizeof(before_rw));` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36295 | `memcpy(&before_model,` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36296 | `(const void *)(ped + SAMP_ENTITY_OFFSET_MODEL_INDEX),` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36297 | `sizeof(before_model));` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36298 | `if (memory_is_readable_compat(` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36299 | `(const void *)(ped + SAMP_PED_OFFSET_VISIBILITY_FLAGS),` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36300 | `sizeof(before_visibility_flags))) {` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36301 | `memcpy(&before_visibility_flags,` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36302 | `(const void *)(ped + SAMP_PED_OFFSET_VISIBILITY_FLAGS),` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36303 | `sizeof(before_visibility_flags));` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36304 | `}` | DIFFERENT | port reads before = (int)me->m_nModelIndex at SampGame.inc:2721 only; rw object and visibility flags reads MISSING |
| 36305 | `destroy_rw = (gta_entity_destroy_rw_fn)destroy_rw_addr;` | DIFFERENT (ADAPTED) | destroy_rw = vtable 8 = me->DeleteRwObject() at SampGame.inc:2723 |
| 36306 | `set_model = (gta_entity_set_model_fn)set_model_addr;` | DIFFERENT (ADAPTED) | destroy_rw = vtable 8 = me->DeleteRwObject() at SampGame.inc:2723 |
| 36307 | `destroy_rw((void *)ped);` | DIFFERENT (ADAPTED) | destroy_rw = vtable 8 = me->DeleteRwObject() at SampGame.inc:2723 |
| 36308 | `requested_model = (uint16_t)model;` | DIFFERENT | port writes -1 (SampGame.inc:2724, engine COMMAND_SET_PLAYER_MODEL, PORT-ONLY); libsamp writes the model. Engine SetModelIndexNoCreate sets m_nModelIndex = index itself (Core/Entity.cpp:149) and does not read the old value, so the pre-write is redundant in the lines read; effect untested |
| 36309 | `memcpy((void *)(ped + SAMP_ENTITY_OFFSET_MODEL_INDEX), &requested_model,` | DIFFERENT | port writes -1 (SampGame.inc:2724, engine COMMAND_SET_PLAYER_MODEL, PORT-ONLY); libsamp writes the model. Engine SetModelIndexNoCreate sets m_nModelIndex = index itself (Core/Entity.cpp:149) and does not read the old value, so the pre-write is redundant in the lines read; effect untested |
| 36310 | `sizeof(requested_model));` | DIFFERENT | port writes -1 (SampGame.inc:2724, engine COMMAND_SET_PLAYER_MODEL, PORT-ONLY); libsamp writes the model. Engine SetModelIndexNoCreate sets m_nModelIndex = index itself (Core/Entity.cpp:149) and does not read the old value, so the pre-write is redundant in the lines read; effect untested |
| 36311 | `set_model((void *)ped, (uint32_t)requested_model);` | DIFFERENT (ADAPTED) | set_model = vtable 5 = me->SetModelIndex(skin) at SampGame.inc:2725 (Ped.cpp:518) |
| 36312 | `memcpy(&after_rw, (const void *)(ped + SAMP_ENTITY_OFFSET_RW_OBJECT),` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36313 | `sizeof(after_rw));` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36314 | `memcpy(&after_model,` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36315 | `(const void *)(ped + SAMP_ENTITY_OFFSET_MODEL_INDEX),` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36316 | `sizeof(after_model));` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36317 | `if (memory_is_readable_compat(` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36318 | `(const void *)(ped + SAMP_PED_OFFSET_VISIBILITY_FLAGS),` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36319 | `sizeof(after_visibility_flags))) {` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36320 | `memcpy(&after_visibility_flags,` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36321 | `(const void *)(ped + SAMP_PED_OFFSET_VISIBILITY_FLAGS),` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36322 | `sizeof(after_visibility_flags));` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36323 | `}` | DIFFERENT | port reads after = (int)me->m_nModelIndex for the crumb (SampGame.inc:2728); rw object and visibility flag reads MISSING |
| 36324 | `applied = after_model == requested_model && after_rw >= 0x10000u &&` | MISSING | applied test, no port equivalent |
| 36325 | `after_rw < 0x80000000u &&` | MISSING | applied test, no port equivalent |
| 36326 | `memory_is_readable_compat((const void *)after_rw,` | MISSING | applied test, no port equivalent |
| 36327 | `sizeof(uint32_t));` | MISSING | applied test, no port equivalent |
| 36328 | `if (applied) {` | DIFFERENT (ADAPTED) | audio reset at SampGame.inc:2726 // LS:36329 ADAPT:AEPedSpeechAudioEntity.cpp:792; port is not gated on applied; 0x4E68D0 equivalence NOT CHECKED |
| 36329 | `(void)gta_reset_ped_audio_attributes_compat(ped, reason);` | DIFFERENT (ADAPTED) | audio reset at SampGame.inc:2726 // LS:36329 ADAPT:AEPedSpeechAudioEntity.cpp:792; port is not gated on applied; 0x4E68D0 equivalence NOT CHECKED |
| 36330 | `gta_player_ped_trace_render_clump_compat(ped, reason);` | SKIPPED | trace render clump |
| 36331 | `}` | DIFFERENT | closing brace of the applied block |
| 36332 | `runtime_tracef(` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36333 | `"player_ped_model: direct reason=%s ped=0x%08lx model=%ld "` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36334 | `"before_model=%u after_model=%u before_rw=0x%08lx after_rw=0x%08lx "` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36335 | `"legacy_visible_bit3=%u->%u "` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36336 | `"destroy_rw=0x%08lx set_model=0x%08lx follow_task_destroyed=%d "` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36337 | `"clothes_rebuild_guarded=%d "` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36338 | `"applied=%d evidence=STATIC_037:samp.dll+0x9EF50,+0xAFF50,PROBE_TRACE",` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36339 | `reason != NULL ? reason : "unknown", (unsigned long)ped, (long)model,` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36340 | `(unsigned)before_model, (unsigned)after_model, (unsigned long)before_rw,` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36341 | `(unsigned long)after_rw,` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36342 | `(unsigned)((before_visibility_flags >> 3u) & 1u),` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36343 | `(unsigned)((after_visibility_flags >> 3u) & 1u),` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36344 | `(unsigned long)destroy_rw_addr,` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36345 | `(unsigned long)set_model_addr, follow_task_destroyed,` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36346 | `clothes_rebuild_guarded, applied);` | SKIPPED | trace log; port crumb skin_apply: local skin=... at SampGame.inc:2728 |
| 36347 | `return applied;` | MISSING | return applied; the port has no return value |
| 36348 | `#else` | SKIPPED | non-x86 branch and function end |
| 36349 | `(void)ped;` | SKIPPED | non-x86 branch and function end |
| 36350 | `(void)model;` | SKIPPED | non-x86 branch and function end |
| 36351 | `(void)reason;` | SKIPPED | non-x86 branch and function end |
| 36352 | `return 0;` | SKIPPED | non-x86 branch and function end |
| 36353 | `#endif` | SKIPPED | non-x86 branch and function end |
| 36354 | `}` | SKIPPED | non-x86 branch and function end |

## S1-S3 (user approved all on 2026-12-14, not patched)

- S1 not patched: engine field at CPedIntelligence+0x2C NOT FOUND, no equivalence shown.
- S2 not patched: x86 byte patch (rule 6); engine SetModelIndex body only partly read, NOT CHECKED.
- S3 not patched: engine writes m_nModelIndex itself at Core/Entity.cpp:149, so the libsamp pre-write would be redundant; changing working code for no shown effect.

## NOT CHECKED

- Which skins fail to render and why: needs the crumb lines skinscan: not_ped_in_img, skin%d: slot_ped, skin_apply: rejected, skin: ignored id.
- Remote-player skins use a different path (samp_net_ios.cpp:1634 area), not 36147.
