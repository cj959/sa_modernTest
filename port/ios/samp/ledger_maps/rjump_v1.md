# MAP: RJUMP_V1 (ADAPTED + PORT-ONLY), remote jumping

sa_modernTest 26963294, libsamp ba17472. Status: awaiting test.

libsamp 16660 `remote_player_compat_set_digital_key(controls, 14u, (keys & (1u << 5u)) != 0u);` writes the jump button into the remote player's control set; GTA's player task then jumps.

ADAPTABLE: 16660 -> CTaskComplexJump (script8.cpp:690-692) | needs: press edge in the receive loop, a per-ped counter | differs: no control set, jumps once per press | risk: NOT CHECKED below.

| port | purpose | basis |
|---|---|---|
| g_rpJump counts key 32 going from off to on | keep a short press | JumpJustDown, TaskPlayer.cpp:1338 |
| skip in vehicle, in air, already jumping | same guards as the player | TaskPlayer.cpp:1336, 1348 |
| player launch force on | remote ped is a player | script8.cpp:691 |

Not copied from TaskPlayer.cpp: heavy weapon, targeting, attach and camera tests.
NOT CHECKED: iOS build; in game; move anim and ONFOOT_SNAP during the jump; climbing; a jump key press while swimming.
