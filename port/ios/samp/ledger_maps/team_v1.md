# TEAM_V1 (PORT-ONLY, no libsamp function to map)

Libsamp ba17472. Ledger row: 43873 actor_damage_hook_callback_compat (note only; status stays TODO).

| libsamp statement | port line | status |
|---|---|---|
| runtime_bridge.c:43873-43885 `(uintptr_t)value.damager != local_ped` then `return 0` (hook acts only when the local ped is the damager) | SampGame.inc SampDamageResponseHook, new team line before `if (!me \|\| !victim \|\| damager != me)` | PORT-ONLY, no libsamp line copied |
| raknet_client_adapter.cpp:4879-4885 RPC 69 `player_team = data[2]`, `queue_player_pool_event(TEAM, id, ..., player_team)` | samp_net_ios.cpp SampLook TEAM branch, stores `e.reason` in g_team | PORT-ONLY |
| raknet_client_adapter.cpp:3394 `event->team = team` (world add) | samp_net_ios.cpp ADD branch, stores `e.team` | PORT-ONLY |

Not checked: the no-team number (NOT FOUND IN INSPECTED FILES), servers that only colour teams, whether stale teams persist after a quit (ADD overwrites on rejoin), runtime.
