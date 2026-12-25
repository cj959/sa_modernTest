# VEHGUNDMG_V1 (PORT-ONLY)
libsamp ba17472: no vehicle gun damage code found in runtime_bridge.c.

| port source | implementation | purpose | verification |
|---|---|---|---|
| Vehicle.cpp:6580 FireInstantHit(this, ...) | SampMyVehGun | the shooter entity is the vehicle | read |
| SampGame.inc SampBulletImpactHook | accept own gun vehicle | send bullet sync | NOT CHECKED in game |
| SampGame.inc SampDamageResponseHook | accept own gun vehicle | send give damage | NOT CHECKED in game |

NOT CHECKED: iOS build, server anticheat (bullets from a weapon the player does not hold), damage on PC clients, double vehicle damage on port victims (VEHGUN_V1 replay plus VEHSHOT), rockets not covered, Hydra not covered.
