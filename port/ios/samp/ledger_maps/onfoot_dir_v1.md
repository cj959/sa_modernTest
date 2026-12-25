# MAP: PORT-ONLY ONFOOT_DIR_V1

sa_modernTest 364fced67, libsamp ba17472. Status: PORT-ONLY (awaiting test).

| port source | implementation | purpose | verification |
|---|---|---|---|
| SampGame.inc remote on-foot: PINGLEAD_V1 up to 15 ticks plus ONFOOT_SMOOTH_V1 age up to 10 ticks | remove the on-foot lead line | at most 10 ticks of extrapolation instead of 25; libsamp 18505 has no lead | code read |
| Ped.cpp:1363-1364 move anim velocity follows the ped's facing | along = dot(move_speed, facing); below 0.5 use PEDMOVE_STILL | no forward walk while backing up or strafing | code read |
| same | onfoot_face crumb, 2 s throttle | shows when the case happens | - |

DIFFERENT: backing up or strafing players slide with idle legs (no strafe anim). Players are shown further behind by about their ping.
NOT CHECKED: iOS build; heading errors (quaternion encode and decode agree by reading); aim and weapon tasks turning the ped.
