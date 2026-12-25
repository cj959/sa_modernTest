# controller gyro aim (GYRO_V1), PORT-ONLY

Base: sa_modernTest b2bec9b5f, libsamp ba17472 (no gyro source).

| port source | implementation | purpose | verification |
|---|---|---|---|
| touch_ios.mm padPoll / PadMask (GCController polling) | GyroPoll, called from PadPanel tick | touchpad click toggle, on-screen notice | NOT CHECKED |
| SDL 2.32.10 SDL_mfijoystick.m:1346-1353 | samp_ios_gyro_take: rotationRate.z yaw, .x pitch, times dt | read gyro | axis mapping read in SDL; signs not run |
| Camera.cpp Process_AimWeapon, Process_M16_1stPerson, Process_Rocket, before ClipBeta | Beta += yaw, Alpha += pitch | move aim; existing clamps apply | anchors checked |
| Camera.cpp ACQUIRED_FREEAIM_INCAR_IDLE_COUNTER | set 0 while gyro moves | stop driver recentre | NOT CHECKED |
