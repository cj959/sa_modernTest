# MAP: apply_multiplayer_session_bridge_compat, player-pos block only (libsamp 46608-46660, ba17472)

Partial: the rest of the function (45765 on) is not mapped here. Port head when written: 6039af24f (pre-patch line numbers). Nothing here is SAME.
PORT-ONLY: ENEXSYNC_V1 interior apply (SampGame.inc:2796-2807), RequestCollision uses CGame::currArea after it. Gate 46610 runs under spawn_finalized in libsamp; the port tests only connected.

| libsamp line | port / status |
|---|---|
| 46608-46609 | port g_pos_seq (samp_net_ios.cpp:93) vs s->player_pos_seq; never reset on reconnect (libsamp resets 47249, 47374): DIFFERENT |
| 46610 | :916; SETPOS_V3 adds != 0 |
| 46611-46614 | :919 g_lp. DIFFERENT: also copies player_facing_angle (:920, PORT-ONLY here) |
| 46615-46620 | SampGame.inc:2811 (04E4 = script7.cpp:471-476); skin -1 so no model request (38918-38948) |
| 46621 | :2812-2814 Teleport + matrix + zero speed (39667-39672). DIFFERENT: 40667-40676 mismatch trace MISSING; applied on the next game tick through samp_ios_local_set, shared with spawn/respawn |
| 46622-46624 | :2819 (0373 = script4.cpp:960-962); failure record has no port line |
| 46625 | :918, set when queued, not after the apply: DIFFERENT |
| 46626 | :2823 g_sampN++ (equivalence NOT CHECKED) |
| 46627-46634 | :2821 hold 1.5 s (1500u), used at :839. DIFFERENT: unconditional (no teleported test) |
| 46635 | MISSING: vehicle_create_last_tick = 0 |
| 46636 | :2822 refAt = 0 |
| 46637-46640 | MISSING: hold_after_teleport trace |
| 46641-46644 | SETPOS_V3 crumb (seq only); :2825 logs position and area |
| 46646 | NOT CHECKED: vehicle_compat_apply_pending_local_player_put |
| 46648-46660 | DIFFERENT: no separate facing apply; player_facing_seq is not read by the port |

## Interior block (45912-45923), INTERIOR_V4, port head 584eeced9

| libsamp line | port / status |
|---|---|
| 45912 | SampGame.inc:2663-2666 samp_ios_interior() >= 0 |
| 45913 | :2668-2669 (04BB, script7.cpp:233-237) |
| 45914, 45917, 45921 | MISSING: script failure records (engine calls return nothing) |
| 45916 | :2670-2679 (0860, script11.cpp:976-989); ped tested by :2653 |
| 45919 | samp_ios_interior_target: PLAYER_POS flag |
| 45920 | RequestCollision at target (04E4, script7.cpp:471-475) |
| 45857-45859, 45885-45893 | target choice. DIFFERENT: read from the snapshot; libsamp's local clears of spawn flags/outcome (24676-24679, 37215-37218) are not shown equivalent |

PORT-ONLY: :2681-2688 one-time RequestCollision at the ped position on interior change.

## Controllable block (45960-45983), CTLPOS_V2, port head 79e284e65 (pre-patch line numbers)

| libsamp line | port / status |
|---|---|
| 45960-45963 | samp_net_ios.cpp:2797-2802 and SampGame.inc:2709. DIFFERENT: g_ctl_seq not reset on reconnect (47252, 47377) |
| 45964 | samp_net_ios.cpp:2801 |
| 45965 | SampGame.inc:2742 MakePlayerSafe(cv == 0) (01B4, script2.cpp:590-597) |
| 45966, 45969 | MISSING: script failure records |
| 45968 | :2743 bCoorsFrozenByScript (04D7, script7.cpp:405-411) |
| 45971 | :2744 |
| 45975-45976 | :2746-2749 |
| 45977 | :2750 Teleport; CTLPOS_V2 adds matrix position and zero speed (39667-39672) |
| 45980 | set when queued (samp_net_ios.cpp:2800), not after the apply: DIFFERENT |
| 45981-45982 | :2752-2754 |

PORT-ONLY: :2736-2739 DisableControlsScript / DisablePlayerControls = 0; :2728-2735 forces cv = 1 at first spawn (not mapped to 46450 here).
