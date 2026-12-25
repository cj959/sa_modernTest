# DRVAIM_V1: lone remote driver's drive-by cannot target the local player

Cause (read in source, not yet run): Weapon.cpp:2161 passes FindPlayerPed() to DoDriveByAutoAiming, which skips that ped as a target.
For a remote driver that is the local player. SA-MP sends no bullet sync for driver drive-by (open.mp OnPlayerWeaponShot docs), so only the victim's own simulation can hit.

| libsamp line | statement | port line | status |
|---|---|---|---|
| 16911 | `write_game_u8(SAMP_ADDR_CURRENT_PLAYER, gta_player_index);` | samp_main_hooks.py DRVAIM_V1 -> Weapon.cpp FireInstantHitFromCar; SampGame.inc SampDriveByAimer | DIFFERENT (ADAPT: only the auto-aim call changes) |
| 16933 | `write_game_u8(SAMP_ADDR_CURRENT_PLAYER, saved_current_player);` | none: nothing global is swapped | SKIPPED |

PORT-ONLY: crumbs `drvaim: shooter=` and `taken: from=`.
Not covered: remote passenger shooting from a car whose driver is someone else.
Not built, not run.
