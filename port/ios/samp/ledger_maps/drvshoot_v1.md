# DRVSHOOT_V1 (PORT-ONLY)
libsamp ba17472: no remote driver drive-by replay found. open.mp OnPlayerWeaponShot docs: no shot data for driver drive-by.

| port source | implementation | purpose | verification |
|---|---|---|---|
| samp_net_ios.cpp driver branch | store weapon and keys | know who is firing | NOT CHECKED in game |
| Weapon.cpp:2694 DoDriveByShootings | anim ids, FireFromCar, DRIVEBY_FIRE_TIME | show shots and hit me | NOT CHECKED in game |

NOT CHECKED: iOS build, PC key bits (accepts 1 or 4, look 64/256), DoDriveByAutoAiming(FindPlayerPed()) effect on remote shots, hit position differs from the shooter's screen.
