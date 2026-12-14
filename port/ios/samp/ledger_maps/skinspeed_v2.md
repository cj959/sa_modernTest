# SKINSPEED_V2 (PORT-ONLY, replaces the animation-speed part of SKINSPEED_V1)

Libsamp ba17472. Ledger row: 36147 (note only, status stays TODO). No libsamp source: no animation or movement speed code found.

| source | port line | status |
|---|---|---|
| ENGINE Ped.cpp:1362-1363 (m_vecCurrentVelocity built from m_extractedVelocity) | Ped.cpp: new line after it, `m_vecCurrentVelocity *= SkinMoveRatio(this)`, plus a prototype before CalculateNewVelocity | PORT-ONLY |
| ENGINE AnimBlendUpdate.cpp:408-409 (velocity from root translation) | PlayerPed.cpp SkinMoveRatio: ratio from the V1 helpers (SkinAnimRatio), local player only, non-CJ motion group, PED_IDLE or PED_ATTACK, by move state WALK/RUN/SPRINT | PORT-ONLY |
| SKINSPEED_V1 block in SetRealMoveAnim (walk/run/sprint/start-walk SetSpeed) | removed (removal patch for a PORT-ONLY item) | REMOVED |

Kept from V1: SkinAnimRootSpeed, SkinAnimRatio, the per-group cache (moved into SkinMoveRatio).
Not checked: compile, runtime, foot slide size, shooting/aiming while moving (PED_ATTACK is included on a guess), start-walk and idle turns (not scaled), remote players.
