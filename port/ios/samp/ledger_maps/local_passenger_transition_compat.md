# MAP: local_passenger_transition_compat (libsamp runtime_bridge.c:45009-45053, ba17472211ee60b211d5b564f8150a0e80367177)

Port base 492a464517bd3ebcb9d891a6dd42a77730cd0a72. Port line numbers are in the PATCHED files. ADAPTED: A1-A5 (approved in chat).
Call site 46673 -> SampGame.inc:1537. PORT-ONLY removed: exit send `if (lastPass && !g_sampSrvEject) samp_ios_send_exit(lastVid);`.
Gates 46670-46671 (death, respawn): not copied here; equivalence with SampLocalSend callers NOT CHECKED. 44836 helper memory_is_readable_compat not opened.
INFERRED / TODO_VERIFY in libsamp: 36704, 45040, 45048.

| libsamp line | statement | port | status |
|---|---|---|---|
| 45009 | `static void local_passenger_transition_compat(uintptr_t ped) {` | SampGame.inc:2555 | same by reading |
| 45010 | `uintptr_t vehicle = 0u;` | SampGame.inc:2556 | DIFFERENT (ADAPTED): CVehicle* for uintptr_t |
| 45011 | `uint16_t vehicle_id = 0xFFFFu;` | SampGame.inc:2557 | DIFFERENT (ADAPTED): unsigned short |
| 45012 | `uint8_t seat_id = 0u;` | SampGame.inc:2558 | DIFFERENT (ADAPTED): unsigned char |
| 45013 | `DWORD now = GetTickCount();` | SampGame.inc:2559 | DIFFERENT (ADAPTED): A4 SampMono clock |
| 45015 | `if (g_runtime.passenger_entry_pending == 0u) {` | SampGame.inc:2561 | same by reading |
| 45016 | `return;` | SampGame.inc:2562 | same by reading |
| 45017 | `}` | SampGame.inc:2563 | same by reading |
| 45018 | `if (gta_ped_read_vehicle_compat(ped, &vehicle)) {` | SampGame.inc:2564, SampGame.inc:2565 | DIFFERENT (ADAPTED): A1 engine flag and pointer, no readability or range tests |
| 45019 | `if (vehicle_compat_find_id_from_gta_ptr(vehicle, &vehicle_id) &&` | SampGame.inc:2566, SampGame.inc:2567 | DIFFERENT (ADAPTED): A2 SampVehIdOf, g_sampVeh, no slot->active/gta_id test |
| 45020 | `vehicle_id == g_runtime.passenger_entry_vehicle_id &&` | SampGame.inc:2568 | same by reading |
| 45021 | `vehicle_compat_local_passenger_seat(vehicle, ped, &seat_id)) {` | SampGame.inc:2569 | DIFFERENT (ADAPTED): A3 engine pointers passed |
| 45022 | `g_runtime.passenger_entry_seen_seated = 1u;` | SampGame.inc:2570 | same by reading |
| 45023 | `} else if (vehicle_id != 0xFFFFu &&` | SampGame.inc:2571 | same by reading |
| 45024 | `vehicle_id != g_runtime.passenger_entry_vehicle_id) {` | SampGame.inc:2572 | same by reading |
| 45025 | `g_runtime.passenger_entry_pending = 0u;` | SampGame.inc:2573 | same by reading |
| 45026 | `g_runtime.passenger_entry_seen_seated = 0u;` | SampGame.inc:2574 | same by reading |
| 45027 | `}` | SampGame.inc:2575 | same by reading |
| 45028 | `return;` | SampGame.inc:2576 | same by reading |
| 45029 | `}` | SampGame.inc:2577 | same by reading |
| 45031 | `if (g_runtime.passenger_entry_seen_seated != 0u) {` | SampGame.inc:2579 | same by reading |
| 45032 | `int result = samp_raknet_client_send_exit_vehicle(` | SampGame.inc:76, SampGame.inc:2580, samp_net_ios.cpp:2263, samp_net_ios.cpp:2265, samp_net_ios.cpp:2266, samp_net_ios.cpp:2269 | DIFFERENT (ADAPTED): A5 wrapper, send gates kept |
| 45033 | `g_runtime.net_mgr.raknet_client,` | - | DIFFERENT (ADAPTED): raknet client is inside the wrapper |
| 45034 | `g_runtime.passenger_entry_vehicle_id);` | SampGame.inc:2581 | DIFFERENT (ADAPTED): A5 port variable |
| 45035 | `if (result == 0) {` | SampGame.inc:2582 | same by reading |
| 45036 | `InterlockedIncrement(&g_runtime.passenger_exit_send_count);` | SampGame.inc:2583 | same by reading |
| 45037 | `}` | SampGame.inc:2584 | same by reading |
| 45038 | `runtime_tracef(` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45039 | `"passenger_exit: vehicle=%u rpc154=%d detection=seat_transition "` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45040 | `"evidence=STATIC_037:samp.dll+0x5BF0,TODO_VERIFY:notification_timing",` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45041 | `(unsigned)g_runtime.passenger_entry_vehicle_id, result);` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45042 | `g_runtime.passenger_entry_pending = 0u;` | SampGame.inc:2590 | same by reading |
| 45043 | `g_runtime.passenger_entry_seen_seated = 0u;` | SampGame.inc:2591 | same by reading |
| 45044 | `} else if ((DWORD)(now - g_runtime.passenger_entry_tick) >` | SampGame.inc:2592 | DIFFERENT (ADAPTED): unsigned int for DWORD |
| 45045 | `SAMP_PASSENGER_ENTRY_PENDING_MS) {` | SampGame.inc:2593 | same by reading |
| 45046 | `runtime_tracef(` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45047 | `"passenger_entry: pending_expired vehicle=%u elapsed_ms=%lu "` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45048 | `"evidence=INFERRED,TODO_VERIFY",` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45049 | `(unsigned)g_runtime.passenger_entry_vehicle_id,` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45050 | `(unsigned long)(now - g_runtime.passenger_entry_tick));` | SampGame.inc crumb log | DIFFERENT: crumb log |
| 45051 | `g_runtime.passenger_entry_pending = 0u;` | SampGame.inc:2599 | same by reading |
| 45052 | `}` | SampGame.inc:2600 | same by reading |
| 45053 | `}` | SampGame.inc:2601 | same by reading |
| 44823 | `static int vehicle_compat_local_passenger_seat(uintptr_t vehicle, uintptr_t ped,` | SampGame.inc:2535 | DIFFERENT (ADAPTED): A3 engine types |
| 44824 | `uint8_t *seat_id) {` | SampGame.inc:2536 | same by reading |
| 44825 | `uint32_t occupant32 = 0u;` | - | SKIPPED: 32-bit read buffer not needed |
| 44826 | `uint32_t i = 0u;` | SampGame.inc:2537 | same by reading |
| 44828 | `if (seat_id != NULL) {` | SampGame.inc:2538 | same by reading |
| 44829 | `*seat_id = 0u;` | SampGame.inc:2539 | same by reading |
| 44830 | `}` | SampGame.inc:2540 | same by reading |
| 44831 | `if (vehicle < 0x10000u \|\| ped < 0x10000u \|\|` | SampGame.inc:2541 | DIFFERENT (ADAPTED): A3 NULL tests replace range tests |
| 44832 | `vehicle_compat_is_local_driver(vehicle, ped)) {` | SampGame.inc:2542 | DIFFERENT (ADAPTED): engine pointers |
| 44833 | `return 0;` | SampGame.inc:2543 | same by reading |
| 44834 | `}` | SampGame.inc:2544 | same by reading |
| 44835 | `for (i = 0u; i < SAMP_VEHICLE_PASSENGER_COUNT; ++i) {` | SampGame.inc:2545, samp_net_ios.cpp:2385 | same by reading |
| 44836 | `if (!vehicle_compat_read_u32(` | - | SKIPPED: readability check |
| 44837 | `vehicle, SAMP_VEHICLE_OFFSET_PASSENGERS + (i * 4u),` | - | SKIPPED: offset read, pPassengers[i] used |
| 44838 | `&occupant32)) {` | - | SKIPPED: see 44836 |
| 44839 | `return 0;` | - | SKIPPED: read failure arm |
| 44840 | `}` | - | SKIPPED: see 44836 |
| 44841 | `if ((uintptr_t)occupant32 == ped) {` | SampGame.inc:2546 | DIFFERENT (ADAPTED): A3 pPassengers[i]; stride NOT CHECKED |
| 44842 | `if (seat_id != NULL) {` | SampGame.inc:2547 | same by reading |
| 44843 | `*seat_id = (uint8_t)(i + 1u);` | SampGame.inc:2548 | same by reading |
| 44844 | `}` | SampGame.inc:2549 | same by reading |
| 44845 | `return 1;` | SampGame.inc:2550 | same by reading |
| 44846 | `}` | SampGame.inc:2551 | same by reading |
| 44847 | `}` | SampGame.inc:2552 | same by reading |
| 44848 | `return 0;` | SampGame.inc:2553 | same by reading |
| 44849 | `}` | SampGame.inc:2554 | same by reading |
| 11100 | `static int vehicle_compat_is_local_driver(uintptr_t vehicle, uintptr_t ped) {` | SampGame.inc:2529 | same by reading |
| 11101 | `uint32_t driver32 = 0u;` | - | SKIPPED: read buffer |
| 11103 | `if (vehicle < 0x10000u \|\| ped == 0u \|\|` | SampGame.inc:2530 | DIFFERENT (ADAPTED): A3 NULL tests |
| 11104 | `!vehicle_compat_read_u32(vehicle, SAMP_VEHICLE_OFFSET_DRIVER, &driver32)) {` | - | SKIPPED: readability read |
| 11105 | `return 0;` | SampGame.inc:2531 | same by reading |
| 11106 | `}` | SampGame.inc:2532 | same by reading |
| 11107 | `return (uintptr_t)driver32 == ped ? 1 : 0;` | SampGame.inc:2533 | DIFFERENT (ADAPTED): A3 pDriver |
| 11108 | `}` | SampGame.inc:2534 | same by reading |
| 36701 | `if (g_runtime.passenger_entry_pending != 0u &&` | SampGame.inc:2750 | DIFFERENT (ADAPTED): port flag |
| 36702 | `i == (uint32_t)g_runtime.passenger_entry_vehicle_id) {` | SampGame.inc:2751 | DIFFERENT (ADAPTED): vid (from SampVehIdOf) for slot index i |
| 36708 | `g_runtime.passenger_entry_pending = 0u;` | SampGame.inc:2752 | same by reading |
| 36709 | `g_runtime.passenger_entry_seen_seated = 0u;` | SampGame.inc:2753 | same by reading |
| 36710 | `runtime_tracef(` | - | SKIPPED: trace not copied |
| 36711 | `"passenger_exit: vehicle=%u rpc154_suppressed=server_remove "` | - | SKIPPED: trace |
| 36712 | `"evidence=STATIC_037,INFERRED,TODO_VERIFY",` | - | SKIPPED: trace |
| 36713 | `(unsigned)i);` | - | SKIPPED: trace |
| 36714 | `}` | SampGame.inc:2754 | same by reading |
