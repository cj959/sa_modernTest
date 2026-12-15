# MAP samp_asset_register_img_entry_compat (libsamp runtime_bridge.c:29761-29783), SAMPIMG_V1
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest e1cce0ff3d8b2d41721171ca8307ac121b1b63b2 (port line numbers are in the file after the patch is applied to that commit). Status: COPIED (awaiting test). ADAPTED (user approved 2026-12-15, "Go register"): static storage instead of g_runtime members, LONG -> int32_t. No engine file is involved.

Helpers opened: constants 1199, 1206-1209; struct 1981-1988; runtime fields 3075, 3076, 3223; samp_asset_copy_name_compat 29423-29443 (already in the port). Only caller in libsamp: samp_asset_parse_img_compat 29834. No gates. No INFERRED/TODO_VERIFY marks in this function.

Open: no caller in the port yet (parse_img 29785 is the next row), so the function is unused for now. Counter reset in samp_asset_index_build_compat (32078+) NOT COPIED. Memory (352 KB) NOT MEASURED.
Test: block extracted with the port's trim/copy_name, compiled with g++ -Wall -Wextra against stubs and run: name trimmed and lower-cased, archive 3 increments the col counter, empty and NULL names ignored, table stops at 8192 entries. SampGame.inc itself was NOT compiled.

| libsamp line | libsamp statement (verbatim) | port line | result |
|---|---|---|---|
| 1199 | `#define SAMP_ASSET_IMG_INDEX_MAX 8192u` | SampGame.inc:3329 | SAME |
| 1206 | `#define SAMP_ASSET_ARCHIVE_UNKNOWN 0u` | SampGame.inc:3330 | SAME |
| 1207 | `#define SAMP_ASSET_ARCHIVE_SAMP_IMG 1u` | SampGame.inc:3331 | SAME |
| 1208 | `#define SAMP_ASSET_ARCHIVE_CUSTOM_IMG 2u` | SampGame.inc:3332 | SAME |
| 1209 | `#define SAMP_ASSET_ARCHIVE_SAMPCOL_IMG 3u` | SampGame.inc:3333 | SAME |
| 1981 | `typedef struct samp_asset_img_entry_compat {` | SampGame.inc:3334 | SAME |
| 1982 | `uint8_t present;` | SampGame.inc:3335 | SAME |
| 1983 | `uint8_t archive;` | SampGame.inc:3336 | SAME |
| 1984 | `uint16_t reserved;` | SampGame.inc:3337 | SAME |
| 1985 | `uint32_t offset_sectors;` | SampGame.inc:3338 | SAME |
| 1986 | `uint32_t size_sectors;` | SampGame.inc:3339 | SAME |
| 1987 | `char name[SAMP_ASSET_NAME_BYTES];` | SampGame.inc:3340 | SAME |
| 1988 | `} samp_asset_img_entry_compat;` | SampGame.inc:3341 | SAME |
| 3075 | `LONG samp_asset_img_entry_count;` | SampGame.inc:3342 | DIFFERENT (ADAPTED): g_runtime.samp_asset_img_entry_count -> static g_sampAssetImgEntryCount, LONG -> int32_t |
| 3076 | `LONG samp_asset_col_entry_count;` | SampGame.inc:3343 | DIFFERENT (ADAPTED): g_runtime.samp_asset_col_entry_count -> static g_sampAssetColEntryCount, LONG -> int32_t |
| 3223 | `samp_asset_img_entry_compat samp_asset_img_entries[SAMP_ASSET_IMG_INDEX_MAX];` | SampGame.inc:3344 | DIFFERENT (ADAPTED): g_runtime member array -> static g_sampAssetImgEntries (44 B x 8192 = 352 KB, not measured) |
| 29761 | `static void samp_asset_register_img_entry_compat(uint8_t archive, uint32_t offset_sectors, uint32_t size_sectors,` | SampGame.inc:3345 | SAME |
| 29762 | `const char *name) {` | SampGame.inc:3346 | SAME |
| 29763 | `LONG index = g_runtime.samp_asset_img_entry_count;` | SampGame.inc:3347 | DIFFERENT (ADAPTED): LONG -> int32_t, g_runtime member -> static |
| 29764 | `samp_asset_img_entry_compat *entry = NULL;` | SampGame.inc:3348 | SAME |
| 29766 | `if (name == NULL \|\| *name == '\0') {` | SampGame.inc:3349 | SAME |
| 29767 | `return;` | SampGame.inc:3350 | SAME |
| 29768 | `}` | SampGame.inc:3351 | SAME |
| 29769 | `if (index < 0 \|\| index >= (LONG)SAMP_ASSET_IMG_INDEX_MAX) {` | SampGame.inc:3352 | DIFFERENT (ADAPTED): (LONG) cast -> (int32_t) |
| 29770 | `return;` | SampGame.inc:3353 | SAME |
| 29771 | `}` | SampGame.inc:3354 | SAME |
| 29772 | `entry = &g_runtime.samp_asset_img_entries[index];` | SampGame.inc:3355 | DIFFERENT (ADAPTED): g_runtime.samp_asset_img_entries -> g_sampAssetImgEntries |
| 29773 | `memset(entry, 0, sizeof(*entry));` | SampGame.inc:3356 | SAME |
| 29774 | `entry->present = 1u;` | SampGame.inc:3357 | SAME |
| 29775 | `entry->archive = archive;` | SampGame.inc:3358 | SAME |
| 29776 | `entry->offset_sectors = offset_sectors;` | SampGame.inc:3359 | SAME |
| 29777 | `entry->size_sectors = size_sectors;` | SampGame.inc:3360 | SAME |
| 29778 | `samp_asset_copy_name_compat(entry->name, sizeof(entry->name), name);` | SampGame.inc:3361 | SAME |
| 29779 | `++g_runtime.samp_asset_img_entry_count;` | SampGame.inc:3362 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 29780 | `if (archive == SAMP_ASSET_ARCHIVE_SAMPCOL_IMG) {` | SampGame.inc:3363 | SAME |
| 29781 | `++g_runtime.samp_asset_col_entry_count;` | SampGame.inc:3364 | DIFFERENT (ADAPTED): g_runtime member -> static |
| 29782 | `}` | SampGame.inc:3365 | SAME |
| 29783 | `}` | SampGame.inc:3366 | SAME |
