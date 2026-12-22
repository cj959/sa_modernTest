# MAP: game_mode_restart_compat_update_from_snapshot (libsamp runtime_bridge.c:37347-37368, ba17472)

Port base 91c3da91. COPY + PORT-ONLY. Nothing here is SAME. ADAPT rows replace Windows pool/sequence resets with port tables.

| libsamp line | libsamp statement | port line | port statement | status |
|---|---|---|---|---|
| none | none | SampGame.inc:4722 | `if (!samp_ios_spawned()) spawnDone = 0;` | PORT-ONLY |
| 37138 | `InterlockedExchange(&g_runtime.mp_session_applied_camera_event_seq, 0);` | samp_net_ios.cpp:902 | `evApplied = 0u;` | DIFFERENT (ADAPT) |
| 37347 | `static void game_mode_restart_compat_update_from_snapshot(const samp_raknet_rpc_probe_snapshot *snapshot) {` | samp_net_ios.cpp:2954 | `static void SampGameModeRestart()` | DIFFERENT (ADAPT) |
| 37347 | `static void game_mode_restart_compat_update_from_snapshot(const samp_raknet_rpc_probe_snapshot *snapshot) {` | samp_net_ios.cpp:2955 | `{` | DIFFERENT (ADAPT) |
| 37348 | `static uint32_t handled_seq = 0u;` | samp_net_ios.cpp:2956 | `static uint32_t handled_seq = 0u;` | copied |
| 37347 | `static void game_mode_restart_compat_update_from_snapshot(const samp_raknet_rpc_probe_snapshot *snapshot) {` | samp_net_ios.cpp:2957 | `const samp_raknet_rpc_probe_snapshot *snapshot = g_snap;` | DIFFERENT (ADAPT) |
| 37351 | `if (snapshot == NULL \|\| snapshot->game_mode_restart_seq == 0u \|\|` | samp_net_ios.cpp:2958 | `if (snapshot == NULL \|\| snapshot->game_mode_restart_seq == 0u \|\|` | copied |
| 37352 | `snapshot->game_mode_restart_seq == handled_seq) {` | samp_net_ios.cpp:2959 | `snapshot->game_mode_restart_seq == handled_seq) {` | copied |
| 37353 | `return;` | samp_net_ios.cpp:2960 | `return;` | copied |
| 37354 | `}` | samp_net_ios.cpp:2961 | `}` | copied |
| 37355 | `handled_seq = snapshot->game_mode_restart_seq;` | samp_net_ios.cpp:2962 | `handled_seq = snapshot->game_mode_restart_seq;` | copied |
| 11342 | `vehicle_compat_destroy_slot((uint16_t)i, reason);` | samp_net_ios.cpp:2963 | `for (int i = 0; i < 2000; i++) if (g_veh[i].active) { g_veh[i].active = 0; g_vehGen[i]++; }` | DIFFERENT (ADAPT) |
| 11345 | `InterlockedExchange(&g_runtime.vehicle_event_seq, 0);` | samp_net_ios.cpp:2964 | `g_vehSeq = 0; g_putVeh = -1;` | DIFFERENT (ADAPT) |
| 11357 | `memset(g_runtime.vehicle_number_plates, 0, sizeof(g_runtime.vehicle_number_plates));` | samp_net_ios.cpp:2965 | `memset(g_vehPlate, 0, sizeof(g_vehPlate));` | DIFFERENT (ADAPT) |
| 22290 | `InterlockedExchange(&g_runtime.remote_unoccupied_sync_seq, 0);` | samp_net_ios.cpp:2966 | `memset(g_unoccPend, 0, sizeof(g_unoccPend));` | DIFFERENT (ADAPT) |
| 22282 | `remote_player_compat_destroy_slot((uint16_t)i, reason);` | samp_net_ios.cpp:2967 | `for (int i = 0; i < 1000; i++) if (g_rp[i].active) { g_rp[i].active = 0; g_rpGen[i]++; g_rpWhy[i] = "gamemode restart"; }` | DIFFERENT (ADAPT) |
| 22285 | `InterlockedExchange(&g_runtime.remote_player_event_seq, 0);` | samp_net_ios.cpp:2968 | `g_ev_seq = 0;` | DIFFERENT (ADAPT) |
| 22293 | `InterlockedExchange(&g_runtime.remote_movement_sync_seq, 0);` | samp_net_ios.cpp:2969 | `g_mv_seq = 0;` | DIFFERENT (ADAPT) |
| 22315 | `memset(g_runtime.remote_player_slots, 0, sizeof(g_runtime.remote_player_slots));` | samp_net_ios.cpp:2970 | `memset(g_rpVeh, 0, sizeof(g_rpVeh));` | DIFFERENT (ADAPT) |
| 37084 | `object_compat_reset_pool(reason);` | samp_net_ios.cpp:2971 | `for (int i = 0; i < (int)SAMP_RAKNET_MAX_OBJECTS; i++) g_obj[i].active = 0;` | DIFFERENT (ADAPT) |
| 37084 | `object_compat_reset_pool(reason);` | samp_net_ios.cpp:2972 | `g_objSeq = 0;` | DIFFERENT (ADAPT) |
| 37082 | `text_label_compat_reset_pool(reason);` | samp_net_ios.cpp:2973 | `for (int i = 0; i < (int)SAMP_RAKNET_MAX_3D_TEXT_LABELS; i++) g_lbl[i].active = 0;` | DIFFERENT (ADAPT) |
| 37082 | `text_label_compat_reset_pool(reason);` | samp_net_ios.cpp:2974 | `g_lblSeq = 0;` | DIFFERENT (ADAPT) |
| 37097 | `gta_destroy_all_pickups_compat();` | samp_net_ios.cpp:2975 | `for (int i = 0; i < 4096; i++) g_pick[i].active = 0;` | DIFFERENT (ADAPT) |
| 37162 | `InterlockedExchange(&g_runtime.mp_session_applied_pickup_event_seq, 0);` | samp_net_ios.cpp:2976 | `g_pickSeq = 0;` | DIFFERENT (ADAPT) |
| 37078 | `map_icon_compat_reset(reason);` | samp_net_ios.cpp:2977 | `SampMapIconReset("gamemode_restart"); g_miSeq = 0;` | DIFFERENT (ADAPT) |
| 37079 | `gang_zone_compat_reset(reason);` | samp_net_ios.cpp:2978 | `SampGzResync("gamemode_restart");` | DIFFERENT (ADAPT) |
| 37098 | `InterlockedExchange(&g_runtime.checkpoint_enabled, 0);` | samp_net_ios.cpp:2979 | `g_cpOn = 0; g_rcpOn = 0;` | DIFFERENT (ADAPT) |
| 37161 | `InterlockedExchange(&g_runtime.mp_session_applied_checkpoint_event_seq, 0);` | samp_net_ios.cpp:2980 | `g_cpEvSeq = 0;` | DIFFERENT (ADAPT) |
| 37034 | `memset(g_runtime.textdraw_slots, 0, sizeof(g_runtime.textdraw_slots));` | samp_net_ios.cpp:2981 | `memset(g_td, 0, sizeof(g_td));` | DIFFERENT (ADAPT) |
| 37030 | `InterlockedExchange(&g_runtime.textdraw_event_seq, 0);` | samp_net_ios.cpp:2982 | `g_tdSeq = 0;` | DIFFERENT (ADAPT) |
| 37134 | `InterlockedExchange(&g_runtime.mp_session_applied_player_pos_seq, 0);` | samp_net_ios.cpp:2983 | `g_pos_seq = 0;` | DIFFERENT (ADAPT) |
| 37135 | `InterlockedExchange(&g_runtime.mp_session_applied_player_facing_seq, 0);` | samp_net_ios.cpp:2984 | `g_face_seq = 0; g_face_dirty = 0;` | DIFFERENT (ADAPT) |
| 37137 | `InterlockedExchange(&g_runtime.mp_session_applied_player_controllable_seq, 0);` | samp_net_ios.cpp:2985 | `g_ctl_seq = 0;` | DIFFERENT (ADAPT) |
| 37139 | `InterlockedExchange(&g_runtime.mp_session_applied_camera_behind_seq, 0);` | samp_net_ios.cpp:2986 | `g_cam_seq = 0;` | DIFFERENT (ADAPT) |
| 37142 | `InterlockedExchange(&g_runtime.mp_session_applied_player_given_weapon_seq, 0);` | samp_net_ios.cpp:2987 | `g_wGivenSeq = 0;` | DIFFERENT (ADAPT) |
| 37144 | `InterlockedExchange(&g_runtime.mp_session_applied_reset_player_money_seq, 0);` | samp_net_ios.cpp:2988 | `g_w3ResetMoney = 0;` | DIFFERENT (ADAPT) |
| 37145 | `InterlockedExchange(&g_runtime.mp_session_applied_give_player_money_seq, 0);` | samp_net_ios.cpp:2989 | `g_w3Give = 0;` | DIFFERENT (ADAPT) |
| 37146 | `InterlockedExchange(&g_runtime.mp_session_applied_player_ammo_seq, 0);` | samp_net_ios.cpp:2990 | `g_w3Ammo = 0;` | DIFFERENT (ADAPT) |
| 37147 | `InterlockedExchange(&g_runtime.mp_session_applied_player_skin_seq, 0);` | samp_net_ios.cpp:2991 | `g_lkSkin = 0;` | DIFFERENT (ADAPT) |
| 37154 | `InterlockedExchange(&g_runtime.mp_session_applied_player_fighting_style_seq, 0);` | samp_net_ios.cpp:2992 | `g_lkFight = 0;` | DIFFERENT (ADAPT) |
| 37169 | `InterlockedExchange(&g_runtime.mp_session_applied_apply_animation_seq, 0);` | samp_net_ios.cpp:2993 | `g_a4Apply = 0;` | DIFFERENT (ADAPT) |
| 37158 | `InterlockedExchange(&g_runtime.mp_session_applied_clear_animations_seq, 0);` | samp_net_ios.cpp:2994 | `g_a4Clear = 0; g_aqh = g_aqt = 0;` | DIFFERENT (ADAPT) |
| none | none | samp_net_ios.cpp:2995 | `g_poolSeq = 0; g_killSeq = 0; g_lkPool = 0;` | PORT-ONLY |
| 37213 | `InterlockedExchange(&g_runtime.chat_client_message_seq, 0);` | samp_net_ios.cpp:2996 | `g_msgSeq = 0;` | DIFFERENT (ADAPT) |
| 37173 | `InterlockedExchange(&g_runtime.mp_session_spawn_finalized, 0);` | samp_net_ios.cpp:2997 | `g_spawned = 0; g_spawnfin = 0; g_lp_dirty = 0;` | DIFFERENT (ADAPT) |
| 37337 | `InterlockedExchange(&g_runtime.netgame_state, SAMP_NETGAME_WAIT_CONNECT);` | samp_net_ios.cpp:2998 | `g_step = 1;` | DIFFERENT (ADAPT) |
| 37363 | `chat_compat_add_message("The server is restarting..");` | samp_net_ios.cpp:2999 | `SampChatAdd(0xFFFFFFu, "The server is restarting..");` | DIFFERENT (ADAPT) |
| 37364 | `runtime_tracef("client_control: gamemode_restart seq=%lu logical_state=WAIT_CONNECT transport_connected=%d "` | samp_net_ios.cpp:3000 | `samp_ios_crumb("client_control: gamemode_restart logical_state=WAIT_CONNECT");` | DIFFERENT (ADAPT) |
| 37368 | `(blank)` | samp_net_ios.cpp:3001 | `}` | DIFFERENT (ADAPT) |
| 37859 | `game_mode_restart_compat_update_from_snapshot(&snapshot);` | samp_net_ios.cpp:3035 | `SampGameModeRestart();` | DIFFERENT (ADAPT) |

libsamp 37356-37361 (read transport_connected): SKIPPED, the port does not disconnect in this path.
libsamp 37365-37367 (trace arguments): folded into the crumb line.
Helpers read: vehicle_compat_reset_pool 11335-11357, remote_player_compat_reset_pool 22276-22316; adapter reset_rpc_probe_for_game_mode_restart (raknet_client_adapter.cpp:1542) zeroes the snapshot sequences; adapter requests a class again on InitGame (rpc 139) because sent_request_class is reset.
NOT CHECKED: whether the server's round end sends RPC 40; iOS build; runtime; local player still in an old car at restart (SampGame.inc keeps me->m_pMyVehicle); actors, dialog, menu, local weapons and money.
