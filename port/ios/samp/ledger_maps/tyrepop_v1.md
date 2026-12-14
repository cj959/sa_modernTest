# TYREPOP_V1 (PORT-ONLY, user request 2026-12-13)

Libsamp ba17472. Ledger row: 43873 (note only, status stays TODO). No libsamp source: libsamp copies set_invulnerable (11112-11133) which marks every vehicle but the driven one as tire-proof; this patch overrides only the tire flag.

| source | port line | status |
|---|---|---|
| libsamp runtime_bridge.c:11129-11130 tire_vulnerable = (invulnerable == 0 && init_tire_popping != 0) -> opcode 053F | SampGame.inc:879 `bTyresDontBurst = tireVulnerable == 0` (kept as is) | SAME intent, unchanged |
| ENGINE Weapon.cpp:1249-1251 bullet on wheel piece -> BurstTyre(piece, true); Automobile.cpp:6597 BurstTyre returns false only if bTyresDontBurst (or Rhino/scorched) | new line right after it: `bTyresDontBurst = false` | PORT-ONLY |

Effect: your shots that hit a wheel burst it on your screen. The shooter-side pop is local only. A vehicle's real tire state is reported by its driver (open.mp vehicles_impl.hpp, RPC 106), so other players' view and the server's depend on their clients.
Also affects: your own vehicle's tires can burst even when the server disabled tire popping (reported by VEHDMG_V1).
Not checked: runtime, bikes (CBike::BurstTyre has its own checks, Bike.cpp:2930-2998), whether a later RPC 98 tyre status resets the pop, remote players' bullets on your vehicle.
