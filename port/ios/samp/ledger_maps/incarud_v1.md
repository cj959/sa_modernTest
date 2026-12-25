# MAP: PORT-ONLY INCARUD_V1

sa_modernTest 6245519a, libsamp ba17472. Status: PORT-ONLY (awaiting test).

libsamp 40360-40361 writes up_down = 0 in vehicles. Its comment (40350-40352) records W/S leaving ud=0 on the original client; arrow up/down is not mentioned.

| port source | implementation | purpose | verification |
|---|---|---|---|
| Pad.cpp:523 GetSteeringUpDown | int ud | stick up/down, 0 when controls are disabled | code read |
| SampGame.inc driver send | ud passed instead of 0 | fills up_down_keys | code read |
| SampGame.inc incar_ud crumb | logs on direction change | test evidence | code read |

NOT CHECKED: iOS build; in game; whether touch controls set LeftStickY in a vehicle; passenger send still passes 0.
