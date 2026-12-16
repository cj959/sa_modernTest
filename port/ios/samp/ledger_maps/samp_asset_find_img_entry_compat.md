# MAP samp_asset_find_img_entry_compat (libsamp runtime_bridge.c:29892-29909), SAMPIMG_V1 part 4
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 51ec4aaa0 (port line numbers are in the file after this patch). Status: COPIED (awaiting test).

ADAPTED (approved by you, items 1 and 2): storage statics and LONG -> int32_t; helper samp_asset_name_equal_compat copied 1:1 (own MAP). Callers in libsamp: 29937, 29967, 29973, 30071-30073, 30535, 30689, 31187-31188; none exist in the port yet. No INFERRED / TODO_VERIFY marks.
Test: the real functions from the patched file on a 3-entry table: case-insensitive hit, present==0 entry skipped, empty/NULL name and count 0 return NULL, count above the index max is clamped. SampGame.inc itself was NOT compiled; not run on device.

| libsamp line | libsamp statement (verbatim) | port line | result |
|---|---|---|---|
| 29892 | `static const samp_asset_img_entry_compat *samp_asset_find_img_entry_compat(const char *name) {` | SampGame.inc:3724 | SAME |
| 29893 | `LONG count = g_runtime.samp_asset_img_entry_count;` | SampGame.inc:3725 | DIFFERENT (ADAPTED): LONG -> int32_t, g_runtime.samp_asset_img_entry_count -> static g_sampAssetImgEntryCount (no engine file) |
| 29894 | `LONG i = 0;` | SampGame.inc:3726 | DIFFERENT (ADAPTED): LONG -> int32_t |
| 29896 | `if (name == NULL \|\| *name == '\0' \|\| count <= 0) {` | SampGame.inc:3727 | SAME |
| 29897 | `return NULL;` | SampGame.inc:3728 | SAME |
| 29898 | `}` | SampGame.inc:3729 | SAME |
| 29899 | `if (count > (LONG)SAMP_ASSET_IMG_INDEX_MAX) {` | SampGame.inc:3730 | DIFFERENT (ADAPTED): (LONG) cast -> (int32_t); covered by the LONG -> int32_t swap of item 1, flagged in the reply |
| 29900 | `count = (LONG)SAMP_ASSET_IMG_INDEX_MAX;` | SampGame.inc:3731 | DIFFERENT (ADAPTED): (LONG) cast -> (int32_t); same as 29899 |
| 29901 | `}` | SampGame.inc:3732 | SAME |
| 29902 | `for (i = 0; i < count; ++i) {` | SampGame.inc:3733 | SAME |
| 29903 | `const samp_asset_img_entry_compat *entry = &g_runtime.samp_asset_img_entries[i];` | SampGame.inc:3734 | DIFFERENT (ADAPTED): g_runtime.samp_asset_img_entries -> static g_sampAssetImgEntries (no engine file) |
| 29904 | `if (entry->present != 0u && samp_asset_name_equal_compat(entry->name, name)) {` | SampGame.inc:3735 | SAME |
| 29905 | `return entry;` | SampGame.inc:3736 | SAME |
| 29906 | `}` | SampGame.inc:3737 | SAME |
| 29907 | `}` | SampGame.inc:3738 | SAME |
| 29908 | `return NULL;` | SampGame.inc:3739 | SAME |
| 29909 | `}` | SampGame.inc:3740 | SAME |
