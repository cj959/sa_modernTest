# DRVAIM_V2: remote driver drive-by shot origin, and shot result crumb

PORT-ONLY. libsamp ba17472. Base fb6e6d7f.

| port source | implementation | purpose | verification |
|---|---|---|---|
| Vehicle.cpp:5970-5979, Ped.cpp:3614, Renderer.cpp:1142-1158 | SampRemoteDriverShoot: UpdateRwMatrix, UpdateRwFrame, UpdateRpHAnim before FireFromCar | a seated driver's bones are only rebuilt when the car is pre-rendered; FireInstantHitFromCar takes the shot origin from the hand bone | code read; not built, not run |
| SampBulletImpactHook | crumb `drvshot:` for bullets fired by a remote driver | tells a missed shot from a hit that does no damage | code read; not built, not run |

Not established: that stale bones cause the reported no-damage. An on-screen driver is not affected by this change.
Engine auto-aim window, unchanged: miss + 0.15 * distance < 2.5 (Weapon.cpp DoDriveByAutoAiming).
Passenger drive-by path not changed.
