# local_vehicle_surfing_sync_compat (runtime_bridge.c:45592-45645), patch SURF_V3

libsamp ba17472211ee60b211d5b564f8150a0e80367177, port 26c754a0c (pre-patch lines). Nothing here is SAME.
Helpers opened: vehicle_compat_find_id_from_gta_ptr 11040-11064, vehicle_compat_game_pool_get_at 11003-, vehicle_compat_is_occupied 11066-11098, vehicle_compat_id_valid 9324-9326, gta_entity_read_position_compat 39862-39887.
Marks in libsamp: GTA_REVERSED_REF + ALT_02X_CODE + TODO_VERIFY (45636), STATIC_037 + TODO_VERIFY (11075). Copied as is; marks reported.

| libsamp line | port line | status |
|---|---|---|
| 45602-45607 (sync null, ped < 0x10000, readable) | none | SKIPPED: Windows pointer range and memory_is_readable_compat, port holds a CPed pointer |
| 45608-45611 (standing = *(u32*)(ped+0x568)) | SampGame.inc:1376 `me->m_pEntityStandingOn` -> `me->m_pGroundPhysical` | COPIED by offset: Ped.h:364 has m_pGroundPhysical at 0x568, Ped.h:366 has m_pEntityStandingOn at 0x584. Ped has no offset static_assert, so the Ped.h comments are the only offset evidence. Names conflict with libsamp's comment 45637 |
| 45612 find_id_from_gta_ptr (11051-11062: slots 0..1999, active and gta_id != 0, pool pointer == vehicle) | SampGame.inc:1377 SampVehIdOf (1320-1325: g_sampVeh[i] == v, i < 2000) | DIFFERENT: g_sampVeh writers (SampGame.inc:766, 774, 855) not compared with slot->active and gta_id. NOT CHECKED |
| 45612 `vehicle_id == 0u` | SampGame.inc:1378 `id > 0` | same condition by reading (id is -1 or 0..1999) |
| 45613 id_valid (9325: id < SAMP_RAKNET_MAX_VEHICLES, 2000u raknet_client_adapter.h:321) | SampGame.inc:1322 loop bound `i < 2000` | same bound by reading |
| 45614 is_occupied driver (11079-11083, +1120 at 558) | SampGame.inc:1382 `v->pDriver != NULL`, pDriver at 0x460 = 1120 (Vehicle.h:353) | same offset by reading |
| 45614 is_occupied passengers (11090 count 8u at 560, +1124 at 559) | SampGame.inc:1383 loop was `i < 7`, now `i < 8`; pPassengers at 0x464 = 1124, MAX_PASSENGERS 8 (Vehicle.h:139, 354) | COPIED (SURF_V3). libsamp comment says passengers[7], libsamp constant is 8: constant copied |
| 11070-11072, 11086-11089 range and readability | none | SKIPPED: Windows pointer range and readability |
| 45615-45616 ped position (matrix at ped+20, pos at matrix+48, else ped+4, 39869-39886) | SampGame.inc:1371 argument `pp` | NOT CHECKED: source of pp belongs to row 45647 |
| 45617-45619 vehicle position (same helper) | SampGame.inc:1386 `v->GetPosition()` (Placeable.h:171-175: m_pMat translate, else m_transform translate) | DIFFERENT: same shape, m_transform vs ped+4 not shown equal |
| 39880, 39886 isfinite per component | none | covered by the d2 test: a non-finite component makes dx non-finite, so d2 is non-finite (squares are not negative, no cancellation) |
| 45622-45626 deltas, offsets, distance_sq | SampGame.inc:1387-1389 dx, dy, dz, d2 | same order and operations by reading; offsets stored only on success (1393) |
| 45627-45633 isfinite and >= 5.0f*5.0f (487), zero offsets, return 0 | SampGame.inc:1391 `isfinite(d2) && d2 < 5.0f * 5.0f`, offsets and vid stay zero and -1 on failure | negation by reading |
| 45643 sync->surfing_vehicle_id = vehicle_id, return 1 | SampGame.inc:1402 samp_ios_set_surf(vid, off); samp_net_ios.cpp:2529-2533, 2563-2568 | DIFFERENT: port stores in globals read by the sender, forced by the port's split |

PORT-ONLY: SampCrumb "surf: vehicle=%d" (crumb log).
