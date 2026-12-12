# MAP: client_spectator_sync_compat (libsamp runtime_bridge.c:45549-45590, ba17472)

Port head when written: 14850e521 (pre-patch line numbers). Nothing here is SAME. Port: SampGame.inc:1441-1447, samp_ios_send_spectator samp_net_ios.cpp:2188-2214.

| libsamp line | port / status |
|---|---|
| 45551 | :2192 Now(). DIFFERENT type |
| 45552-45553 | only used by the trace; MISSING there |
| 45555-45559 | :2191, :2193 (200 ms), SampGame.inc:1441 g_spec. PORT-ONLY: g_step < 3, connected |
| 45560 | :2195 |
| 45567-45576 | SampGame.inc:1444 TheCamera.GetPosition(). DIFFERENT source (libsamp reads 0xB6F99C matrix pos) |
| 45577-45580 | :2201-2203 |
| 45581 | SPECSYNC_V2: -128 / 0 / 128 (40380-40385, 1117-1120). DIFFERENT source: touch stick, libsamp keyboard. Mark INFERRED / TODO_VERIFY at 40373-40379 |
| 45582 | SPECSYNC_V2: 4 while fire is held. DIFFERENT source: CPad::GetWeapon returns 0 when controls or fire are disabled; libsamp reads the raw button |
| 45583-45584 | :2204-2206 |
| 45585-45588 | :2207-2212 logs every 25th, no type/id. DIFFERENT |
