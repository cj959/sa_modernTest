# MAP: local_sync_interval_ms_compat (libsamp runtime_bridge.c:43400-43419, ba17472)

Port head when written: 860a65a. Nothing here is SAME. Port line numbers are pre-patch. No code change in this reply.
Port has no standalone function. The body is inlined at five sites, all samp_net_ios.cpp:
S1 samp_ios_send_incar :2326-2327 (index 2, fallback 250) | S2 passenger :2387-2388 (index 2, 250) | S3 unoccupied :2435-2436 (index 2, 250) | S4 samp_ios_aim_due :2461-2462 (index 4, 100) | S5 samp_ios_send_onfoot :2561-2562 (index 0, 250).
libsamp callers: 43439 (AIM 4u, 100u), 45082-45083 (INCAR 2u, 250u), 45237-45238 (INCAR 2u, 250u), 45450 (INCAR 2u, 250u), 45668 (ONFOOT 0u, 250u). Constants 474-476, 477-478, 479-481 read this session.
Array writers in libsamp: 35870 memcpy in apply_raknet_init_game_settings_compat (35828), 47425 memset in network_prepare. Port writer: g_snap calloc :80, whole-struct refresh :2842.
PORT-ONLY (not touched): `if (g_snap)` at S1-S5; crumb logs :2328 and :2563 (incar_interval / onfoot_interval).
Callers' compare (`(DWORD)(now - last) < interval_ms`, GetTickCount) belongs to the caller rows, not this row.

| libsamp line | statement (verbatim) | port / status |
|---|---|---|
| 43400 | `static DWORD local_sync_interval_ms_compat(unsigned int send_rate_index, DWORD fallback_ms) {` | DIFFERENT: no function; inlined at S1-S5. Return type DWORD vs port `double ms` (:2326, :2387, :2435, :2461, :2561). Not restructured (rule 10) |
| 43401 | `int32_t rate_ms = 0;` | DIFFERENT: port local `int rr` declared inside the `if` (:2327, :2388, :2436, :2462, :2562) |
| 43403-43405 | `if (send_rate_index >= (sizeof(g_runtime.raknet_init_send_rates) / sizeof(g_runtime.raknet_init_send_rates[0]))) { return fallback_ms; }` | MISSING: no bound test at S1-S5. Port indices are literals 2, 2, 2, 4, 0, all < 6 by reading (libsamp array size 6 at :2907, port field `init_send_rates[6]` raknet_client_adapter.h:859) |
| 43407 | `rate_ms = g_runtime.raknet_init_send_rates[send_rate_index];` | DIFFERENT source: `g_snap->init_send_rates[N]` (:2327, :2388, :2436, :2462, :2562). Writer equivalence (35870 / 47425 vs :80 / :2842, gates of 35828 and of :2842) NOT CHECKED |
| 43408-43410 | `if (rate_ms < (int32_t)SAMP_SYNC_RATE_MIN_MS \|\| rate_ms > (int32_t)SAMP_SYNC_RATE_MAX_MS) { return fallback_ms; }` | DIFFERENT form: `if (rr >= 10 && rr <= 1000) ms = (double)rr;` with the fallback pre-set. Bounds 10 and 1000 equal 477-478 by reading; negation equivalent by reading. Literals instead of macros |
| 43412-43417 | comment OPENMP_REF + PROBE_TRACE + TODO_VERIFY | reported, not resolved (rule 9). Not code |
| 43418 | `return (DWORD)rate_ms;` | DIFFERENT: `(double)rr` assigned to `ms`; value same for 10..1000 |
| 43404 / 43409 | `return fallback_ms;` | DIFFERENT: fallback is the initializer of `ms`: 250.0 (:2326, :2387, :2435, :2561), 100.0 (:2461). Values equal 479-481 by reading |
| 43419 | `}` | n/a |

Index and fallback per caller (libsamp -> port): 43439 AIM 4u/100u -> S4 index 4, 100.0 | 45082-45083 INCAR 2u/250u -> S2 index 2, 250.0 | 45237-45238 INCAR 2u/250u -> S3 index 2, 250.0 | 45450 INCAR 2u/250u -> S1 index 2, 250.0 | 45668 ONFOOT 0u/250u -> S5 index 0, 250.0. All equal by reading.
NOT CHECKED: whether g_snap holds zeros between connect and the first refresh the same way g_runtime.raknet_init_send_rates does after 47425 (port calloc :80 gives zeros at start; no reset found at reconnect).
