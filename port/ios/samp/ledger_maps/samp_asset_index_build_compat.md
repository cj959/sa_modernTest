# MAP samp_asset_index_build_compat (libsamp runtime_bridge.c:32078-32111), SAMPIMG_V1 part 3
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 0639326f2 (port line numbers are in the file after this patch). Status: COPIED (awaiting test). ADAPTED: static storage, path spelling (backslash -> slash, on-disk case, same as the IDE lines approved in SAMPIDX_V1), Interlocked -> plain variable. No engine file is involved.

TAG CORRECTION (comment-only, the code of these lines is unchanged): the SAMPIDX_V1 patch tagged the existing lines one number too high (memsets 32089-32090 instead of 32088-32089, counters 32093-32095 instead of 32092-32094, parse_ide calls 32097-32098 instead of 32098-32099). This patch rewrites those comments to the numbers read in libsamp this session. Other SAMPIDX_V1 tags outside this function were NOT re-checked.
Also stale in earlier text: the ledger and MAP said the IMG parse was lines "32098-32100"; the true lines are 32100-32102.

Helpers opened: parse_ide / parse_img / read_exact / open_read in the port, register_img_entry, constants. Callers: samp_asset_model_is_indexed_compat (29887, port SampGame.inc:3697 area), nothing else in the port.
INFERRED / TODO_VERIFY marks reported (comment 32083-32087 not copied): "OBSERVED_037 + PROBE_TRACE + TODO_VERIFY ... This index is diagnostic only; it must not make custom IDs visible to GTA until CModelInfo/streaming registration is separately validated." That is, libsamp itself says this index does not register models with the game.

Test: the real index_build and parse_img from the patched file, with parse_ide stubbed (prints its arguments), run in a folder with SAMP.img (3 entries) and SAMPCOL.img (1 entry) and no custom.img: calls come in libsamp order, img=4 col=1, the missing custom.img adds nothing, and a second call returns at once. SampGame.inc itself was NOT compiled; not run on device.

| libsamp line | libsamp statement (verbatim) | port line | result |
|---|---|---|---|
| 32078 | `static void samp_asset_index_build_compat(void) {` | SampGame.inc:3679 | SAME |
| 32079 | `if (InterlockedCompareExchange(&g_runtime.samp_asset_index_built, 1, 0) != 0) {` | SampGame.inc:3680,SampGame.inc:3683 | DIFFERENT (ADAPTED): InterlockedCompareExchange(&built,1,0) -> `if (g_sampAssetIndexBuilt != 0)` here plus `g_sampAssetIndexBuilt = 1` (both tagged 32079); plain variable, no atomic, NOT CHECKED for thread use |
| 32080 | `return;` | SampGame.inc:3681 | SAME |
| 32081 | `}` | SampGame.inc:3682 | SAME |
| 32083 | `/* OBSERVED_037 + PROBE_TRACE + TODO_VERIFY:` | — | comment; marks OBSERVED_037 + PROBE_TRACE + TODO_VERIFY reported, not copied |
| 32084 | `* Original R5 loads these SA-MP asset sidecars before custom object use. This` | — | comment |
| 32085 | `* index is diagnostic only; it must not make custom IDs visible to GTA until` | — | comment |
| 32086 | `* CModelInfo/streaming registration is separately validated.` | — | comment |
| 32087 | `*/` | — | comment |
| 32088 | `memset(g_runtime.samp_asset_models, 0, sizeof(g_runtime.samp_asset_models));` | SampGame.inc:3684 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 32089 | `memset(g_runtime.samp_asset_model_order, 0, sizeof(g_runtime.samp_asset_model_order));` | SampGame.inc:3685 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 32090 | `memset(g_runtime.samp_asset_img_entries, 0, sizeof(g_runtime.samp_asset_img_entries));` | SampGame.inc:3686 | DIFFERENT (ADAPTED): g_runtime.samp_asset_img_entries -> g_sampAssetImgEntries |
| 32091 | `memset(g_runtime.samp_asset_register_blocked_models, 0, sizeof(g_runtime.samp_asset_register_blocked_models));` | — | NOT COPIED: g_runtime.samp_asset_register_blocked_models does not exist in the port (belongs to libsamp 29860 samp_asset_registration_model_blocked_compat, TODO) |
| 32092 | `g_runtime.samp_asset_model_count = 0;` | SampGame.inc:3687 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 32093 | `g_runtime.samp_asset_model_order_count = 0;` | SampGame.inc:3688 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 32094 | `g_runtime.samp_asset_custom_model_count = 0;` | SampGame.inc:3689 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 32095 | `g_runtime.samp_asset_img_entry_count = 0;` | SampGame.inc:3690 | DIFFERENT (ADAPTED): g_runtime member -> static g_sampAssetImgEntryCount |
| 32096 | `g_runtime.samp_asset_col_entry_count = 0;` | SampGame.inc:3691 | DIFFERENT (ADAPTED): g_runtime member -> static g_sampAssetColEntryCount |
| 32098 | `samp_asset_parse_ide_compat("samp_ide", "SAMP\\samp.IDE", SAMP_ASSET_IDE_SOURCE_SAMP);` | SampGame.inc:3692 | DIFFERENT (ADAPTED): path "SAMP\\samp.IDE" -> "SAMP/SAMP.ide" (on-disk name, slash) |
| 32099 | `samp_asset_parse_ide_compat("custom_ide", "SAMP\\custom.IDE", SAMP_ASSET_IDE_SOURCE_CUSTOM);` | SampGame.inc:3693 | DIFFERENT (ADAPTED): path "SAMP\\custom.IDE" -> "SAMP/CUSTOM.ide" |
| 32100 | `samp_asset_parse_img_compat("samp_img", "SAMP\\SAMP.IMG", SAMP_ASSET_ARCHIVE_SAMP_IMG);` | SampGame.inc:3694 | DIFFERENT (ADAPTED): path "SAMP\\SAMP.IMG" -> "SAMP/SAMP.img" (on-disk name from your screenshot) |
| 32101 | `samp_asset_parse_img_compat("custom_img", "SAMP\\CUSTOM.IMG", SAMP_ASSET_ARCHIVE_CUSTOM_IMG);` | SampGame.inc:3695 | DIFFERENT (ADAPTED): path "SAMP\\CUSTOM.IMG" -> "SAMP/custom.img" |
| 32102 | `samp_asset_parse_img_compat("sampcol_img", "SAMP\\SAMPCOL.IMG", SAMP_ASSET_ARCHIVE_SAMPCOL_IMG);` | SampGame.inc:3696 | DIFFERENT (ADAPTED): path "SAMP\\SAMPCOL.IMG" -> "SAMP/SAMPCOL.img" |
| 32104 | `runtime_tracef("samp_asset_index: summary models=%ld model_order=%ld custom_models=%ld img_entries=%ld col_entries=%ld "` | — | NOT COPIED (runtime_tracef summary) |
| 32105 | `"evidence=OBSERVED_037,PROBE_TRACE,TODO_VERIFY",` | — | NOT COPIED (runtime_tracef summary) |
| 32106 | `(long)g_runtime.samp_asset_model_count, (long)g_runtime.samp_asset_model_order_count,` | — | NOT COPIED (runtime_tracef summary) |
| 32107 | `(long)g_runtime.samp_asset_custom_model_count, (long)g_runtime.samp_asset_img_entry_count,` | — | NOT COPIED (runtime_tracef summary) |
| 32108 | `(long)g_runtime.samp_asset_col_entry_count);` | — | NOT COPIED (runtime_tracef summary) |
| 32109 | `samp_asset_log_interesting_models_compat();` | — | NOT COPIED: samp_asset_log_interesting_models_compat is not in the port |
| 32110 | `samp_asset_log_custom_model_gate_compat();` | — | NOT COPIED: samp_asset_log_custom_model_gate_compat is not in the port |
| 32111 | `}` | SampGame.inc:3697 | SAME |
