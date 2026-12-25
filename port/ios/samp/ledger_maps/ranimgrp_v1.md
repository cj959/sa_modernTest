# MAP: RANIMGRP_V1 (PORT-ONLY), remote ped motion animation group

Base 06f0f1fe, libsamp ba17472. Status: awaiting test. libsamp parses use_cj_walk (raknet_client_adapter.cpp:2987) but no reader was found in reimpl.

| port source | implementation (SampGame.inc) | purpose | verification |
|---|---|---|---|
| Ped.cpp:543 SetModelIndex takes the model's group | kept when use_cj_walk is off | skin walk styles | read |
| PlayerPed.cpp:1348 CJWALK covers only the local player | SampRemoteAnimGroup: ANIM_PLAYER_PED when on | match the server setting (open.mp UsePlayerPedAnims) | read |
| AnimManagerData.cpp "player" group: block ped, 6 anims (walk..walk_start) | no streaming or block ref added | group is always loaded | read |
| Ped.cpp SetMoveAnim returns early when move state is unchanged | m_eMoveStateAnim = PEDMOVE_NONE on a change, on foot only | re-blend | read |

NOT CHECKED: iOS build; in game; wrong walk styles with use_cj_walk off (the engine path is unchanged there); two-handed weapon pose.
