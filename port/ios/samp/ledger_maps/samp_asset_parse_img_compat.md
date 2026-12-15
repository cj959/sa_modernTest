# MAP samp_asset_parse_img_compat (libsamp runtime_bridge.c:29785-29848) + samp_asset_read_le32_compat (29361-29367), SAMPIMG_V1 part 2
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 73fbd0212 (port line numbers are in the file after this patch is applied). Status: COPIED (awaiting test). ADAPTED (user approved 2026-12-15, "go parse"): HANDLE -> int fd, close_handle shim -> close(2), MAX_PATH -> 1024, g_runtime members -> the statics from SAMPIMG_V1 part 1. No engine file is involved. All runtime_tracef calls and the shim-pointer gate are NOT COPIED / SKIPPED, listed below.

Helpers opened: samp_asset_read_le32_compat 29361-29367 (copied here, was not in the port), constants 1201-1202, samp_asset_open_read_compat and samp_asset_read_exact_compat (already in the port from SAMPIDX_V1), samp_asset_register_img_entry_compat (SAMPIMG_V1 part 1). Callers in libsamp: none in this function's file range except the index build at 32098-32100 (NOT COPIED yet), so the port function is still unused.

INFERRED / TODO_VERIFY marks reported (not copied as comments): PROBE_TRACE + TODO_VERIFY at 29801 (trace text), 29830-29831 ("SA-MP IMG VER2 directory entries observed as uint32 offset_sectors, uint32 size_sectors, char name[24]"), OBSERVED_037 + PROBE_TRACE + TODO_VERIFY at 29844. The VER2 layout is therefore NOT CHECKED against your SAMP.img.

Test: the real port functions (trim, copy_name, build_path, read_exact, open_read, register_img_entry, read_le32, parse_img) extracted from the patched file, compiled with g++ -Wall -Wextra and run on three synthetic files: a VER2 file with 3 entries registers 3 names lower-cased with offset 7 / size 9; a VER1 file and a missing file register nothing; a short file (count 5, 1 entry present) registers 1 and stops. Only warning: variable `truncated` set but not used (the trace that read it is not copied; no line added to hide it). SampGame.inc itself was NOT compiled. Not run on device, never read your real SAMP.img.

| libsamp line | libsamp statement (verbatim) | port line | result |
|---|---|---|---|
| 1201 | `#define SAMP_ASSET_IMG_DIR_ENTRY_BYTES 32u` | SampGame.inc:3617 | SAME |
| 1202 | `#define SAMP_ASSET_IMG_NAME_BYTES 24u` | SampGame.inc:3618 | SAME |
| 29361 | `static uint32_t samp_asset_read_le32_compat(const uint8_t *data) {` | SampGame.inc:3619 | SAME |
| 29362 | `if (data == NULL) {` | SampGame.inc:3620 | SAME |
| 29363 | `return 0u;` | SampGame.inc:3621 | SAME |
| 29364 | `}` | SampGame.inc:3622 | SAME |
| 29365 | `return (uint32_t)data[0] \| ((uint32_t)data[1] << 8) \| ((uint32_t)data[2] << 16) \|` | SampGame.inc:3623 | SAME |
| 29366 | `((uint32_t)data[3] << 24);` | SampGame.inc:3624 | SAME |
| 29367 | `}` | SampGame.inc:3625 | SAME |
| 29785 | `static void samp_asset_parse_img_compat(const char *label, const char *relative_path, uint8_t archive) {` | SampGame.inc:3626 | SAME |
| 29786 | `char path[MAX_PATH];` | SampGame.inc:3627 | DIFFERENT (ADAPTED): MAX_PATH -> 1024 (as samp_asset_open_read_compat) |
| 29787 | `HANDLE handle = INVALID_HANDLE_VALUE;` | SampGame.inc:3628 | DIFFERENT (ADAPTED): HANDLE / INVALID_HANDLE_VALUE -> int / -1 |
| 29788 | `uint8_t header[8];` | SampGame.inc:3629 | SAME |
| 29789 | `uint32_t entry_count = 0u;` | SampGame.inc:3630 | SAME |
| 29790 | `uint32_t i = 0u;` | SampGame.inc:3631 | SAME |
| 29791 | `uint32_t added = 0u;` | SampGame.inc:3632 | SAME |
| 29792 | `int truncated = 0;` | SampGame.inc:3633 | SAME |
| 29794 | `if (!samp_asset_open_read_compat(label, relative_path, &handle, path, sizeof(path))) {` | SampGame.inc:3634 | SAME |
| 29795 | `return;` | SampGame.inc:3635 | SAME |
| 29796 | `}` | SampGame.inc:3636 | SAME |
| 29797 | `if (g_runtime.bootstrap_shims.close_handle == NULL) {` | — | SKIPPED: Windows shim-pointer gate, the port calls close(2) directly (nothing to test) |
| 29798 | `return;` | — | SKIPPED: body of the gate on 29797 |
| 29799 | `}` | — | SKIPPED: end of the gate on 29797 |
| 29800 | `if (!samp_asset_read_exact_compat(handle, header, sizeof(header)) \|\| memcmp(header, "VER2", 4u) != 0) {` | SampGame.inc:3637 | SAME |
| 29801 | `runtime_tracef("samp_asset_index: img unsupported label=%s path='%s' evidence=PROBE_TRACE,TODO_VERIFY", label,` | — | NOT COPIED (runtime_tracef) |
| 29802 | `path);` | — | NOT COPIED (runtime_tracef) |
| 29803 | `g_runtime.bootstrap_shims.close_handle(handle);` | SampGame.inc:3638 | DIFFERENT (ADAPTED): g_runtime.bootstrap_shims.close_handle(handle) -> close(handle) |
| 29804 | `return;` | SampGame.inc:3639 | SAME |
| 29805 | `}` | SampGame.inc:3640 | SAME |
| 29807 | `entry_count = samp_asset_read_le32_compat(header + 4u);` | SampGame.inc:3641 | SAME |
| 29808 | `if (entry_count > 65536u) {` | SampGame.inc:3642 | SAME |
| 29809 | `runtime_tracef("samp_asset_index: img invalid label=%s entries=%lu path='%s'", label,` | — | NOT COPIED (runtime_tracef) |
| 29810 | `(unsigned long)entry_count, path);` | — | NOT COPIED (runtime_tracef) |
| 29811 | `g_runtime.bootstrap_shims.close_handle(handle);` | SampGame.inc:3643 | DIFFERENT (ADAPTED): close_handle -> close |
| 29812 | `return;` | SampGame.inc:3644 | SAME |
| 29813 | `}` | SampGame.inc:3645 | SAME |
| 29815 | `for (i = 0u; i < entry_count; ++i) {` | SampGame.inc:3646 | SAME |
| 29816 | `uint8_t raw[SAMP_ASSET_IMG_DIR_ENTRY_BYTES];` | SampGame.inc:3647 | SAME |
| 29817 | `char raw_name[SAMP_ASSET_IMG_NAME_BYTES + 1u];` | SampGame.inc:3648 | SAME |
| 29818 | `uint32_t before = (uint32_t)g_runtime.samp_asset_img_entry_count;` | SampGame.inc:3649 | DIFFERENT (ADAPTED): g_runtime member -> static g_sampAssetImgEntryCount |
| 29819 | `uint32_t offset_sectors = 0u;` | SampGame.inc:3650 | SAME |
| 29820 | `uint32_t size_sectors = 0u;` | SampGame.inc:3651 | SAME |
| 29822 | `if (!samp_asset_read_exact_compat(handle, raw, sizeof(raw))) {` | SampGame.inc:3652 | SAME |
| 29823 | `runtime_tracef("samp_asset_index: img short read label=%s entry=%lu/%lu path='%s'", label,` | — | NOT COPIED (runtime_tracef) |
| 29824 | `(unsigned long)i, (unsigned long)entry_count, path);` | — | NOT COPIED (runtime_tracef) |
| 29825 | `break;` | SampGame.inc:3653 | SAME |
| 29826 | `}` | SampGame.inc:3654 | SAME |
| 29827 | `memcpy(raw_name, raw + 8u, SAMP_ASSET_IMG_NAME_BYTES);` | SampGame.inc:3655 | SAME |
| 29828 | `raw_name[SAMP_ASSET_IMG_NAME_BYTES] = '\0';` | SampGame.inc:3656 | SAME |
| 29829 | `offset_sectors = samp_asset_read_le32_compat(raw);` | SampGame.inc:3657 | SAME |
| 29830 | `// PROBE_TRACE + TODO_VERIFY: SA-MP IMG VER2 directory entries observed as` | — | NOT COPIED: comment, not copied; mark PROBE_TRACE + TODO_VERIFY reported |
| 29831 | `// uint32 offset_sectors, uint32 size_sectors, char name[24].` | — | NOT COPIED: comment, not copied; mark PROBE_TRACE + TODO_VERIFY reported |
| 29832 | `size_sectors = samp_asset_read_le32_compat(raw + 4u);` | SampGame.inc:3658 | SAME |
| 29833 | `if (g_runtime.samp_asset_img_entry_count < (LONG)SAMP_ASSET_IMG_INDEX_MAX) {` | SampGame.inc:3659 | DIFFERENT (ADAPTED): g_runtime member -> static, (LONG) -> (int32_t) |
| 29834 | `samp_asset_register_img_entry_compat(archive, offset_sectors, size_sectors, raw_name);` | SampGame.inc:3660 | SAME |
| 29835 | `if ((uint32_t)g_runtime.samp_asset_img_entry_count != before) {` | SampGame.inc:3661 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 29836 | `++added;` | SampGame.inc:3662 | SAME |
| 29837 | `}` | SampGame.inc:3663 | SAME |
| 29838 | `} else {` | SampGame.inc:3664 | SAME |
| 29839 | `truncated = 1;` | SampGame.inc:3665 | SAME |
| 29840 | `}` | SampGame.inc:3666 | SAME |
| 29841 | `}` | SampGame.inc:3667 | SAME |
| 29843 | `runtime_tracef("samp_asset_index: img label=%s entries=%lu added=%lu total_img=%ld col=%ld truncated=%d path='%s' "` | — | NOT COPIED (runtime_tracef; effect: no log, no behaviour change; leaves `truncated` / `added` set but not used) |
| 29844 | `"evidence=OBSERVED_037,PROBE_TRACE,TODO_VERIFY",` | — | NOT COPIED (runtime_tracef; effect: no log, no behaviour change; leaves `truncated` / `added` set but not used) |
| 29845 | `label, (unsigned long)entry_count, (unsigned long)added, (long)g_runtime.samp_asset_img_entry_count,` | — | NOT COPIED (runtime_tracef; effect: no log, no behaviour change; leaves `truncated` / `added` set but not used) |
| 29846 | `(long)g_runtime.samp_asset_col_entry_count, truncated, path);` | — | NOT COPIED (runtime_tracef; effect: no log, no behaviour change; leaves `truncated` / `added` set but not used) |
| 29847 | `g_runtime.bootstrap_shims.close_handle(handle);` | SampGame.inc:3668 | DIFFERENT (ADAPTED): close_handle -> close |
| 29848 | `}` | SampGame.inc:3669 | SAME |
