# controller touchpad aim (TPAD_V1), PORT-ONLY

Replaces GYRO_V1. libsamp ba17472: no touchpad source.

| port source | implementation | purpose | verification |
|---|---|---|---|
| touch_ios.mm PadMask (GCController polling) | samp_ios_tpad_take: touchpadPrimary delta between calls | read swipe | NOT CHECKED |
| Camera.cpp Process_AimWeapon, Process_M16_1stPerson, Process_Rocket, before ClipBeta | Beta += yaw, Alpha += pitch | move aim | hook anchors checked |
| Camera.cpp ACQUIRED_FREEAIM_INCAR_IDLE_COUNTER | set 0 while swiping | stop driver recentre | NOT CHECKED |
