# MAP samp asset index + object_compat_model_available (libsamp runtime_bridge.c), SAMPIDX_V1
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 29add705287c70a216d1583dc0fc7b28a601d498. Status: COPIED (awaiting test). ADAPTED (user approved 2026-12-15: IDE only, native file API, static state, trace logs NOT COPIED, key check items 1 and 2 with the index). Block inserted in port/ios/samp/SampGame.inc after `} // LS:7565`; the skin gate in the remote ped create loop now calls object_compat_model_available(m) (0..311 clause kept first).

Data on device (user screenshots and pasted file, not in either repo): Files > GTA SA (Documents root) > Grand Theft Auto San Andreas (game data folder) > SAMP. SAMP.ide (89 KB): objs 18631-19999 and 11682-11753, anim 19901 and 19902, tobj empty, peds 300-311. CUSTOM.ide: zero bytes. Result: no id 0-311 is registered, so object_compat_is_samp_custom_model is 0 for every skin and the key check (7753-7754) is unreachable for skins. Peds 300-311 sit in the peds section, which the register function ignores (29747-29750), same as libsamp.

| libsamp lines | function / item | result |
|---|---|---|
| 963, 1198, 1200, 1211-1212, custom_asset_bulk_compat.h:7-10, 1968-1979 | constants, section ids, entry struct | SAME text |
| 3221-3222, 3071-3074 | samp_asset_models[20000], samp_asset_model_order[20000], counters, built flag | DIFFERENT (ADAPTED): static storage instead of g_runtime members, LONG -> int32_t. 112 bytes x 20000 = 2.24 MB plus 80 KB, never measured on device (NOT CHECKED) |
| 29406-29443 | trim, copy_name | SAME text |
| 29286-29302 | build_module_relative_path | DIFFERENT (ADAPTED): base is CFileMgr::GetRootDirectory() (FileMgr.h:51, getcwd + trailing backslash, FileMgr.cpp:26-30) with the backslash dropped, then "/" + path. Fails if the root is empty. Whether getcwd at Initialise is the game data folder on iOS NOT CHECKED (linux glue says main changes to it, rwmbr_os.cpp:377) |
| 29464-29481 | read_exact | DIFFERENT (ADAPTED): read_file -> read(2) |
| 29482-29512 | open_read | DIFFERENT (ADAPTED): create_file_a -> open(2); trace 29501-29503 NOT COPIED |
| 29513-29564 | read_text_file | DIFFERENT (ADAPTED): GetFileSize -> fstat, HeapAlloc/HeapFree -> calloc/free; order open, size, limit, alloc, read, close and the 1 MB limit kept; traces 29537-29539, 29545, 29551-29554 NOT COPIED |
| 29565-29608 | strip_comment, next_csv_token | SAME text |
| 29610-29696 | register_ide_line | SAME text except array name; traces 29682-29686, 29692-29694 NOT COPIED |
| 29698-29759 | parse_ide | SAME text except HeapFree -> free; summary trace 29753-29757 and its counters NOT COPIED |
| 29850-29858, 29882-29890 | model_lookup, model_is_indexed | SAME text; Interlocked -> plain variable (thread use of the gate NOT CHECKED, no lock added) |
| 32078-32111 | samp_asset_index_build_compat | DIFFERENT (ADAPTED): IDE parse only, paths SAMP/SAMP.ide and SAMP/CUSTOM.ide (on-disk spelling; backslash and case changed); IMG parse 32098-32100 (samp, custom, sampcol), summary trace and samp_asset_log_* NOT COPIED; clearing of IMG arrays NOT COPIED |
| 7528-7530, 7536-7549 | custom_range_model, is_samp_custom_model | SAME text; comment 7543-7547 reported (PROBE_TRACE + OBSERVED_037 + TODO_VERIFY), not copied |
| 7740-7755 | object_compat_model_available | DIFFERENT (ADAPTED): 7750-7752 memory_is_readable_compat (VirtualQuery) SKIPPED, 7753-7754 memcpy at offset 4 -> GetHashKey() (BaseModelInfo.h:76). m_hashKey at offset 4 and non-zero keys on skins NOT CHECKED |

Test: block compiled with g++ -Wall -Wextra against stub CFileMgr/CModelInfo/CBaseModelInfo (only unused-function warnings) and run on a 3-model test IDE: skins 5 and 300 return 1, a missing model info returns 0, a custom-range model with key 0 returns 0, an indexed model with key 7 returns 1, counts 3/3/3. Not checked: the iOS build, runtime, the real SAMP.ide on device.
