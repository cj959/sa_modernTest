# MAP samp_asset_name_equal_compat (libsamp runtime_bridge.c:29445-29462), SAMPIMG_V1 part 4
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 51ec4aaa0 (port line numbers are in the file after this patch). Status: COPIED (awaiting test).

ADAPTED: none, all lines SAME. Callers in libsamp: 29904 (find_img_entry), 30162, 30165. Helpers: tolower from ctype.h (included in the port at SampGame.inc 3263). No INFERRED / TODO_VERIFY marks.

| libsamp line | libsamp statement (verbatim) | port line | result |
|---|---|---|---|
| 29445 | `static int samp_asset_name_equal_compat(const char *a, const char *b) {` | SampGame.inc:3329 | SAME |
| 29446 | `unsigned char ca = 0u;` | SampGame.inc:3330 | SAME |
| 29447 | `unsigned char cb = 0u;` | SampGame.inc:3331 | SAME |
| 29449 | `if (a == NULL \|\| b == NULL) {` | SampGame.inc:3332 | SAME |
| 29450 | `return 0;` | SampGame.inc:3333 | SAME |
| 29451 | `}` | SampGame.inc:3334 | SAME |
| 29452 | `while (*a != '\0' && *b != '\0') {` | SampGame.inc:3335 | SAME |
| 29453 | `ca = (unsigned char)tolower((unsigned char)*a);` | SampGame.inc:3336 | SAME |
| 29454 | `cb = (unsigned char)tolower((unsigned char)*b);` | SampGame.inc:3337 | SAME |
| 29455 | `if (ca != cb) {` | SampGame.inc:3338 | SAME |
| 29456 | `return 0;` | SampGame.inc:3339 | SAME |
| 29457 | `}` | SampGame.inc:3340 | SAME |
| 29458 | `++a;` | SampGame.inc:3341 | SAME |
| 29459 | `++b;` | SampGame.inc:3342 | SAME |
| 29460 | `}` | SampGame.inc:3343 | SAME |
| 29461 | `return *a == '\0' && *b == '\0';` | SampGame.inc:3344 | SAME |
| 29462 | `}` | SampGame.inc:3345 | SAME |
