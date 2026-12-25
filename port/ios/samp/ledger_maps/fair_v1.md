# fair damage (FAIR_V1), PORT-ONLY

| port source | implementation | purpose | verification |
|---|---|---|---|
| samp_net_ios.cpp samp_ios_same_team | exclude team 255 | incoming damage with no team | NOT CHECKED in game |
| samp_net_ios.cpp samp_ios_send_incar | weapon = g_lsWeapon | others see the driver's weapon | NOT CHECKED in game |
| SampGame.inc local in-car keys | GetCarGunFired + SMG slot: keys |= 1 | others see the driver fire | NOT CHECKED in game |
