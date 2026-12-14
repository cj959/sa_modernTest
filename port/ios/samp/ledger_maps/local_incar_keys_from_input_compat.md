# MAP (PARTIAL): local_incar_keys_from_input_compat (libsamp runtime_bridge.c:40307, ba17472211ee60b211d5b564f8150a0e80367177)

| libsamp line | statement | port / status |
|---|---|---|
| 40318-40320 | `if (game_window_key_down_compat(VK_LBUTTON)) {` `keys \|= SAMP_KEY_ACTION;` `}` | SampGame.inc after the handbrake line, FIREKEY_V1: DIFFERENT (ADAPTED) `pad->GetWeapon` instead of VK_LBUTTON |
| W / VK_UP, S / VK_DOWN, VK_SPACE | accelerate 8, brake 32, handbrake 128 | existing port lines, NOT CHECKED line by line |
| `if (game_window_key_down_compat('H')) {` | `keys \|= SAMP_KEY_CROUCH;` | MISSING |

INFERRED / OBSERVED_037 marks in libsamp apply to these bit values.
