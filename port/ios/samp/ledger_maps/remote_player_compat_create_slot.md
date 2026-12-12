# MAP: remote_player_compat_create_slot, interior block only (libsamp 18016-18019, ba17472), REMOTEINT_V1, port head 3584d9580

Partial: the rest of the function (17953 on) is not mapped here. Nothing here is SAME.
Opcode 0860 = index 2144 in src/Game/Control/commands.h = COMMAND_SET_CHAR_AREA_VISIBLE; handler script11.cpp:976-990.

| libsamp line | port / status |
|---|---|
| 18016 (0173) | DIFFERENT, not touched: port sets heading every frame (SampGame.inc:2978-2984); belongs to the facing item |
| 18017 | SampGame.inc (new): `int ri = samp_ios_interior(); if (ri > 0)`. DIFFERENT: libsamp reads persistent uint8 g_runtime.raknet_interior (2766; written 38503 only with FLAG_INTERIOR; reset 37127, 47334); port reads the snapshot refreshed per tick (samp_net_ios.cpp:2773, 2861-2865), -1 when unset, hence > 0. Equivalence NOT SHOWN |
| 18018 | SampGame.inc (new): g_sampPed[i]->SetAreaCode(ri) (script11.cpp:976-979). Branch 980-989 only runs for area 0, unreachable under the gate. libsamp ignores the return value, no failure record |
| 18019 | closing brace |

Placement: in the creation block at SampGame.inc:2930-2936, right after AddPed and SetCharCreatedBy. Rebuilds (replace, skin upgrade) re-run it, like libsamp's re-create.
NOT CHECKED: gates 17960-17989; other creation or rebuild paths (SampPedVehicle :902-920). No re-link when the interior changes after creation, same as libsamp.
