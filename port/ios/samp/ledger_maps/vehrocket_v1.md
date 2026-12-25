# VEHROCKET_V1 (PORT-ONLY)
libsamp ba17472: no remote vehicle weapon replay found. 40298-40330 notes driver primary fire as 0x0001.

| port source | implementation | purpose | verification |
|---|---|---|---|
| Vehicle.cpp GetPlaneWeaponFiringStatus, Pad.cpp:757 | key 1 from Hydra state 2, Hunter state 1 | tell others a rocket is fired | NOT CHECKED in game |
| samp_main_hooks.py, SampVehicleFireHook | return 2 = ORDNANCE_TYPE_PRIMARY | remote vehicle fires the missile | NOT CHECKED in game |

NOT CHECKED: iOS build, key meaning on PC SA-MP clients, heat-seeking (replayed unguided), remote vehicle status gate Vehicle.cpp:5998.
