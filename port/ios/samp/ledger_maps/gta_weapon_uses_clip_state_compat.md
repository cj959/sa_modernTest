# MAP: gta_weapon_uses_clip_state_compat (libsamp runtime_bridge.c:43288-43290, ba17472211ee60b211d5b564f8150a0e80367177)

Port base a4375f330b752e6696c6e494e95aaf5040c38df7. Port lines are in the PATCHED file. No helpers, gates or constants. INFERRED / TODO_VERIFY: none.
Only caller 43295 -> SampGame.inc:1967 (`ws`; the rest of 43292 belongs to its own row).

| libsamp line | statement | port | status |
|---|---|---|---|
| 43288 | `static int gta_weapon_uses_clip_state_compat(uint8_t weapon) {` | SampGame.inc:1939 | DIFFERENT: `unsigned char` spelling of uint8_t |
| 43289 | `return (weapon >= 22u && weapon <= 38u) \|\| weapon == 41u \|\| weapon == 42u \|\| weapon == 43u;` | SampGame.inc:1940 | same by reading |
| 43290 | `}` | SampGame.inc:1941 | syntax only |
