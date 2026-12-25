# MAP: PORT-ONLY VEHSTATUS_V2 (bikes, BMX)

sa_modernTest 0d4565ec0, libsamp ba17472. Status: PORT-ONLY (awaiting test).

| port source | implementation | purpose | verification |
|---|---|---|---|
| Bike.cpp, Bmx.cpp ProcessAI: no STATUS_PLAYER_REMOTE case | samp_main_hooks.py adds one before STATUS_PHYSICS | pedals are not overwritten by the car AI | code read, hook run on a copy |
| Bike.cpp:1000,1757,1956: balance needs BIKE_PROCCONT_HELD_UPRIGHT | case adds the flag | rider bike stays upright | code read |
| Bike.cpp / Bmx.cpp STATUS_PHYSICS case | case clears bWheelieForCamera and bGettingPickedUp; BMX zeroes m_fControlPedaling as STATUS_SIMPLE does | same flag state as before | code read |
| SampGame.inc VEHSTATUS condition | add VEHICLE_TYPE_BIKE | reclaim status after the ped warp | code read |

DIFFERENT from STATUS_PHYSICS: PreRender (Bike.cpp, Bmx.cpp) skid effects and the bump pad test do not list STATUS_PLAYER_REMOTE; BMX pedalling is stopped.
NOT CHECKED: iOS build; balance in game; BMX pedal animation; boats, heli, plane.
