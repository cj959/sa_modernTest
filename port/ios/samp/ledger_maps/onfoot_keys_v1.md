# MAP: ONFOOT_FIRE_V1 (COPY) and ONFOOT_DUCK_V1 (PORT-ONLY)

sa_modernTest 93030c4db, libsamp ba17472. Status: awaiting test.

| source | port | status |
|---|---|---|
| runtime_bridge.c:40300 `if (game_window_key_down_compat(VK_LBUTTON)) {` / `keys \|= SAMP_KEY_FIRE;` | SampGame.inc footkeys: pad->GetWeapon(FindPlayerPed()) ? 4 : 0 | DIFFERENT (ADAPTED, Pad.cpp:876) |
| libsamp special_action is jetpack or none (45690) | 1 while m_nPedFlags.bIsDucking (omp_player.inc:217) | PORT-ONLY |

Kept: the 4 bit from WEAPONSTATE_FIRING.
NOT CHECKED: iOS build; how a stock client draws the crouch; bit timing for taps shorter than the send interval.
