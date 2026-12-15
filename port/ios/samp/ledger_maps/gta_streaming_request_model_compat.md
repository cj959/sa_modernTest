# MAP gta_streaming_request_model_compat (libsamp runtime_bridge.c:38873-38890), STREAMREQ_V1
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 666678f0eac23042d0ef387a4712bcd03fe2e21e. Status: COPIED (awaiting test). ADAPTED (user approved 2026-12-14, items A and B). Port line numbers are those of port/ios/samp/SampGame.inc after the patch is applied on top of 666678f0e (inserted before the WORLDDIAG CdStream.h include).
Callers (read, not copied): 8796, 10031, 17991, 23025, 25894, 36362, 36452, 38919, 39190, 41341, 46303. Helpers read: object_compat_model_plausible 7524-7526, object_compat_model_info_ptr 7551-7565, SAMP_GTA_MODEL_INFO_COUNT 1183, runtime_tracef 3654 (not copied).
Engine read: CStreaming::RequestModel(int32 index, int32 flags) streaming.cpp:778 (decl Streaming.h:177, single overload); CModelInfo::GetModelInfo(int32) ModelInfo.h:100-103 returns ms_modelInfoPtrs[nModelIndex] with no bounds check; ms_modelInfoPtrs is private (ModelInfo.h:51) so the accessor is used; NUM_MODEL_INFOS 20000 ModelInfo.h:32. libsamp flags 0x06 equals STRFLAG_DONTDELETE (0x2) | STRFLAG_MISSION_REQUIRED (0x4), Streaming.h:19-20.

| libsamp line | statement (verbatim) | port line (SampGame.inc) | result |
|---|---|---|---|
| 1183 | `#define SAMP_GTA_MODEL_INFO_COUNT 20000u` | `#define SAMP_GTA_MODEL_INFO_COUNT 20000u` :3251 | SAME text; value equals NUM_MODEL_INFOS (ModelInfo.h:32) |
| 7524 | `static int object_compat_model_plausible(int32_t model) {` | same :3252 | SAME text |
| 7525 | `return model >= 0 && model < (int32_t)SAMP_GTA_MODEL_INFO_COUNT;` | same :3253 | SAME text |
| 7526 | `}` | `}` :3254 | SAME |
| 7551 | `static uintptr_t object_compat_model_info_ptr(int32_t model) {` | same :3255 | SAME text |
| 7552 | `const uintptr_t *model_info = NULL;` | none | DIFFERENT (ADAPTED): the array pointer is replaced by the accessor call at 7563-7564 |
| 7554 | `if (!object_compat_model_plausible(model)) {` | same :3256 | SAME text |
| 7555 | `return 0u;` | same :3257 | SAME text |
| 7556 | `}` | `}` :3258 | SAME |
| 7558-7562 | comment | none | SKIPPED (comment) |
| 7563 | `model_info = (const uintptr_t *)(uintptr_t)SAMP_ADDR_MODEL_INFO_PTRS;` | `return (uintptr_t)CModelInfo::GetModelInfo(model);` :3259 | DIFFERENT (ADAPTED): 0xA9B0C8 -> accessor, ModelInfo.h:102. Equal to the array entry by the accessor body. 0xA9B0C8 == ms_modelInfoPtrs NOT CHECKED |
| 7564 | `return model_info[model];` | same port line :3259 | DIFFERENT (ADAPTED): merged with 7563 |
| 7565 | `}` | `}` :3260 | SAME |
| 38873 | `static void gta_streaming_request_model_compat(int32_t model_id, int32_t flags) {` | same :3261 | SAME text |
| 38874 | `typedef void(__cdecl *gta_streaming_request_model_fn)(int32_t, int32_t);` | `typedef void(*gta_streaming_request_model_fn)(int32_t, int32_t);` :3262 | DIFFERENT (ADAPTED): __cdecl dropped (x86 calling convention) |
| 38875 | `gta_streaming_request_model_fn request_model =` | same :3263 | SAME text |
| 38876 | `(gta_streaming_request_model_fn)(uintptr_t)SAMP_ADDR_STREAMING_REQUEST_MODEL;` | `(gta_streaming_request_model_fn)CStreaming::RequestModel;` :3264 | DIFFERENT (ADAPTED): 0x4087E0 -> streaming.cpp:778. 0x4087E0 == CStreaming::RequestModel NOT CHECKED |
| 38877 | `uintptr_t model_info = 0u;` | same :3265 | SAME text |
| 38879 | `if (model_id < 0) {` | same :3266 | SAME text |
| 38880 | `return;` | same :3267 | SAME text |
| 38881 | `}` | `}` :3268 | SAME |
| 38882 | `model_info = object_compat_model_info_ptr(model_id);` | same :3269 | SAME text |
| 38883 | `if (model_info == 0u) {` | same :3270 | SAME text |
| 38884-38886 | `runtime_tracef("streaming_request_model: skip model=%ld flags=0x%lx model_info=0x00000000 " "evidence=PROBE_TRACE,GTA_REVERSED_REF,TODO_VERIFY", (long)model_id, (unsigned long)flags);` | none | MISSING: logger, no port logger approved for it. Marked INFERRED/TODO_VERIFY in libsamp (rule 9) |
| 38887 | `return;` | same :3271 | SAME text |
| 38888 | `}` | `}` :3272 | SAME |
| 38889 | `request_model(model_id, flags);` | same :3273 | SAME text |
| 38890 | `}` | `}` :3274 | SAME |

Wrapper has no callers in the port. Clang -fsyntax-only on the pasted block against stub declarations gives only -Wunused-function. Not checked: the iOS build, runtime.
