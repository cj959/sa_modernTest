# MAP (PARTIAL): remote_player_compat_apply_vehicle_sync (libsamp runtime_bridge.c, ledger row 19429, ba17472211ee60b211d5b564f8150a0e80367177)

Only the local-vehicle condition is mapped. All other statements are NOT MAPPED.

| libsamp line | statement | port / status |
|---|---|---|
| 19445 | `remote_player_compat_is_local(sync->player_id) \|\|` | NOT CHECKED (port receive side not read) |
| 19550 | `vehicle = vehicle_compat_game_pool_get_at(vehicle_slot->gta_id);` | SampGame.inc:947 DIFFERENT |
| 19582-19583 | `position_mode = remote_vehicle_apply_position_r5_compat(` `vehicle, sync->position, sync->move_speed, position_delta);` | SampGame.inc:947-964 DIFFERENT: cached state applied each frame |

libsamp applies the sync whether or not the local player occupies the vehicle.

PORT-ONLY PASSENGER_V3 (approved): SampGame.inc:947 `v->pDriver != me` (was `v != me->m_pMyVehicle`). Reason for keeping a driver skip: the port re-applies cached state and SampGame.inc:965-969 can set STATUS_ABANDONED.
