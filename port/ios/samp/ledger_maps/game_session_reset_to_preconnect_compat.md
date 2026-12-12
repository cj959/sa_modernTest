# MAP: game_session_reset_to_preconnect_compat (libsamp runtime_bridge.c:36998-37345, ba17472211ee60b211d5b564f8150a0e80367177)

One row per statement. Port repo head when written: 35e8ea404c807571b0800f735dfb14b09084b538. Nothing here is SAME.
Called from libsamp 37362 (gamemode_restart) and 47542 (connection_lost). The port reset runs on the disconnect edge only (cpp:790); gamemode_restart is NOT mapped.

| libsamp line | statement | port / status |
|---|---|---|
| 36998 | `static void game_session_reset_to_preconnect_compat(const char *reason, int transport_conn` | DIFFERENT: port keys the reset off the disconnect edge (cpp:790), no generation counter; not copied |
| 36999 | `uintptr_t reset_ped = 0u;` | DIFFERENT: port keys the reset off the disconnect edge (cpp:790), no generation counter; not copied |
| 37000 | `const float default_gravity = SAMP_GTA_DEFAULT_GRAVITY;` | DIFFERENT: port keys the reset off the disconnect edge (cpp:790), no generation counter; not copied |
| 37001 | `LONG reset_generation = InterlockedIncrement(&g_runtime.session_reset_generation);` | DIFFERENT: port keys the reset off the disconnect edge (cpp:790), no generation counter; not copied |
| 37014 | `chat_input_close_compat();` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37015 | `InterlockedExchange(&g_runtime.scoreboard_visible, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37016 | `scoreboard_compat_restore_hud(reason);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37017 | `InterlockedExchange(&g_runtime.class_selection_mouse_mode, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37018 | `InterlockedExchange(&g_runtime.class_selection_mouse_down, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37019 | `textdraw_compat_clear_select_mode(reason);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37020 | `dialog_compat_close();` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37021 | `menu_compat_native_hide(reason);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37022 | `InterlockedExchange(&g_runtime.menu_overlay_active, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37023 | `InterlockedExchange(&g_runtime.menu_event_seq, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37024 | `InterlockedExchange(&g_runtime.menu_overlay_selected, -1);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37025 | `InterlockedExchange(&g_runtime.menu_overlay_logged, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37026 | `memset(&g_runtime.menu_overlay, 0, sizeof(g_runtime.menu_overlay));` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37028 | `textdraw_sprite_release_all_compat(reason);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37029 | `textdraw_preview_release_all_compat(reason);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37030 | `InterlockedExchange(&g_runtime.textdraw_event_seq, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37031 | `InterlockedExchange(&g_runtime.textdraw_active_count, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37032 | `InterlockedExchange(&g_runtime.textdraw_logged, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37033 | `g_runtime.textdraw_select_color = 0u;` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37034 | `memset(g_runtime.textdraw_slots, 0, sizeof(g_runtime.textdraw_slots));` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37035 | `InterlockedExchange(&g_runtime.game_text_event_seq, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37036 | `InterlockedExchange(&g_runtime.game_text_seq, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37037 | `InterlockedExchange(&g_runtime.game_text_active, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37038 | `InterlockedExchange(&g_runtime.game_text_active_count, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37039 | `InterlockedExchange(&g_runtime.game_text_logged, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37040 | `InterlockedExchange(&g_runtime.game_text_style, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37041 | `g_runtime.game_text_expire_tick = 0u;` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37042 | `g_runtime.game_text[0] = '\0';` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37043 | `memset(g_runtime.game_text_slots, 0, sizeof(g_runtime.game_text_slots));` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37045 | `InterlockedExchange(&g_runtime.dialog_overlay_active, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37046 | `InterlockedExchange(&g_runtime.dialog_overlay_id, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37047 | `InterlockedExchange(&g_runtime.dialog_overlay_style, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37048 | `InterlockedExchange(&g_runtime.dialog_overlay_selected, -1);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37049 | `InterlockedExchange(&g_runtime.dialog_overlay_scroll, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37050 | `InterlockedExchange(&g_runtime.dialog_overlay_input_len, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37051 | `InterlockedExchange(&g_runtime.dialog_overlay_logged, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37052 | `InterlockedExchange(&g_runtime.dialog_overlay_local_kind,` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37053 | `SAMP_DIALOG_COMPAT_LOCAL_NONE);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37054 | `g_runtime.dialog_overlay_title[0] = '\0';` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37055 | `g_runtime.dialog_overlay_info[0] = '\0';` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37056 | `g_runtime.dialog_overlay_button1[0] = '\0';` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37057 | `g_runtime.dialog_overlay_button2[0] = '\0';` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37058 | `g_runtime.dialog_overlay_input[0] = '\0';` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37060 | `InterlockedExchange(&g_runtime.scoreboard_offset, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37061 | `InterlockedExchange(&g_runtime.scoreboard_visible, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37062 | `InterlockedExchange(&g_runtime.scoreboard_logged, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37063 | `InterlockedExchange(&g_runtime.scoreboard_exclusive_overlay_logged, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37064 | `InterlockedExchange(&g_runtime.scoreboard_player_pool_event_seq, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37065 | `InterlockedExchange(&g_runtime.scoreboard_score_ping_seq, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37066 | `InterlockedExchange(&g_runtime.scoreboard_player_count, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37067 | `InterlockedExchange(&g_runtime.scoreboard_local_player_id_valid, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37068 | `InterlockedExchange(&g_runtime.scoreboard_local_player_id, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37069 | `InterlockedExchange(&g_runtime.scoreboard_game_input_owner, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37070 | `InterlockedExchange(&g_runtime.scoreboard_mouse_mode, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37071 | `InterlockedExchange(&g_runtime.scoreboard_mouse_down, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37072 | `InterlockedExchange(&g_runtime.scoreboard_hover_valid, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37073 | `InterlockedExchange(&g_runtime.scoreboard_hover_player_id, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37074 | `InterlockedExchange(&g_runtime.scoreboard_click_count, 0);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37075 | `memset(g_runtime.scoreboard_players, 0, sizeof(g_runtime.scoreboard_players));` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37076 | `death_window_compat_reset(reason);` | NOT CHECKED: UI/textdraw/dialog/scoreboard state, no port counterpart read |
| 37078 | `map_icon_compat_reset(reason);` | NOT CHECKED: port calls SampMapIconReset/SampGangZoneReset at cpp:2797-2798, equivalence known only from their comments |
| 37079 | `gang_zone_compat_reset(reason);` | NOT CHECKED: port calls SampMapIconReset/SampGangZoneReset at cpp:2797-2798, equivalence known only from their comments |
| 37080 | `remote_player_compat_reset_pool(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37081 | `actor_compat_reset_pool(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37082 | `text_label_compat_reset_pool(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37083 | `chat_bubble_compat_reset(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37084 | `object_compat_reset_pool(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37085 | `attached_object_compat_reset_pool(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37086 | `remove_building_compat_reset(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37087 | `InterlockedExchange(&g_runtime.local_virtual_world, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37088 | `InterlockedExchange(&g_runtime.local_virtual_world_seq, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37089 | `InterlockedExchange(&g_runtime.remote_vehicle_collisions_disabled, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37090 | `InterlockedExchange(&g_runtime.remote_vehicle_collisions_disabled_seq, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37091 | `InterlockedExchange(&g_runtime.object_material_persist_count, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37092 | `InterlockedExchange(&g_runtime.object_material_resolved_count, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37093 | `InterlockedExchange(&g_runtime.object_material_render_count, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37094 | `InterlockedExchange(&g_runtime.object_material_render_overflow_count, 0);` | NOT CHECKED: pool resets, port counterpart not read |
| 37095 | `vehicle_compat_reset_pool(reason);` | NOT CHECKED: pool resets, port counterpart not read |
| 37097 | `gta_destroy_all_pickups_compat();` | DIFFERENT: port keeps a mirror table g_pick; cleared at cpp SESSRESET_V1, GTA pickups removed next frame by inc SampWorldPickups. COPIED now |
| 37098 | `InterlockedExchange(&g_runtime.checkpoint_enabled, 0);` | NOT CHECKED: checkpoint state, port counterpart not read |
| 37099 | `gta_disable_checkpoint_marker_compat(&g_runtime.checkpoint_marker_id);` | NOT CHECKED: checkpoint state, port counterpart not read |
| 37100 | `gta_disable_race_checkpoint_compat();` | NOT CHECKED: checkpoint state, port counterpart not read |
| 37101 | `(void)audio_stream_compat_stop(reason);` | NOT CHECKED: audio stream, shop name, opcode 03B8, port counterparts not read |
| 37102 | `(void)gta_apply_shop_name_compat("");` | NOT CHECKED: audio stream, shop name, opcode 03B8, port counterparts not read |
| 37103 | `(void)gta_script_command_compat(0x03B8u, "i", SAMP_GTA_PLAYER_LOCAL_ID);` | NOT CHECKED: audio stream, shop name, opcode 03B8, port counterparts not read |
| 37104 | `(void)apply_wanted_level_patch_compat(0u, reason);` | NOT FOUND IN INSPECTED FILES: port ignores wanted level (cpp:930) |
| 37112 | `reset_ped = gta_find_player_ped_compat();` | DIFFERENT: libsamp 18360-18384 destroys the jetpack task and clears the manager slot; port uses MakeAbortable (inc:2448). Equivalence not shown, not copied |
| 37113 | `if (reset_ped != 0u) {` | DIFFERENT: libsamp 18360-18384 destroys the jetpack task and clears the manager slot; port uses MakeAbortable (inc:2448). Equivalence not shown, not copied |
| 37114 | `(void)gta_ped_stop_jetpack_compat(reset_ped);` | DIFFERENT: libsamp 18360-18384 destroys the jetpack task and clears the manager slot; port uses MakeAbortable (inc:2448). Equivalence not shown, not copied |
| 37116 | `(void)gta_script_command_compat(0x0925u, "");` | inc kind 9: InitialiseScriptableComponents (0925 = COMMAND_CAMERA_RESET_NEW_SCRIPTABLES, script12.cpp:1404-1405). COPIED now |
| 37117 | `(void)gta_script_command_compat(0x02EBu, "");` | inc kind 9: RestoreWithJumpCut (script3.cpp:1090). COPIED now |
| 37118 | `(void)gta_script_command_compat(0x0373u, "");` | inc kind 9: SetCameraDirectlyBehind... (script4.cpp:960). COPIED now |
| 37119 | `(void)gta_script_command_compat(0x01B4u, "ii", SAMP_GTA_PLAYER_LOCAL_ID, 1);` | inc kind 9: MakePlayerSafe(false, 10) (01B4, script2.cpp:590-597). COPIED now; PlayerInFocus == player 0 NOT CHECKED |
| 37120 | `(void)gta_script_command_compat(0x04D7u, "ii", SAMP_GTA_ACTOR_LOCAL_ID, 0);` | inc kind 9: bCoorsFrozenByScript = false (04D7, script7.cpp:405-412). COPIED now |
| 37121 | `(void)gta_apply_widescreen_compat(0u);` | NOT FOUND IN INSPECTED FILES: port ignores widescreen (cpp:929) |
| 37122 | `(void)gta_script_command_compat(0x04BBu, "i", 0);` | inc kind 9: currArea = 0, RemoveBuildingsNotInArea(0) (script7.cpp:233-237). COPIED now |
| 37123 | `if (reset_ped != 0u) {` | inc kind 9: SetAreaCode(0) plus main-map clears (script11.cpp:976-990). COPIED now |
| 37124 | `(void)gta_script_command_compat(0x0860u, "ii", SAMP_GTA_ACTOR_LOCAL_ID, 0);` | inc kind 9: SetAreaCode(0) plus main-map clears (script11.cpp:976-990). COPIED now |
| 37126 | `(void)patch_copy(SAMP_ADDR_GRAVITY, &default_gravity, sizeof(default_gravity));` | NOT FOUND IN INSPECTED FILES: port ignores gravity (cpp:924) |
| 37127 | `g_runtime.raknet_interior = 0u;` | DIFFERENT: port reads the interior from the snapshot (cpp:2836-2839), no copy to zero. Not copied |
| 37129 | `InterlockedExchange(&g_runtime.online_session_drift_seen, 0);` | NOT CHECKED: bridge counters, port counterpart not read |
| 37130 | `InterlockedExchange(&g_runtime.online_session_last_entry, 0);` | NOT CHECKED: bridge counters, port counterpart not read |
| 37131 | `InterlockedExchange(&g_runtime.online_session_last_game_started, 0);` | NOT CHECKED: bridge counters, port counterpart not read |
| 37132 | `InterlockedExchange(&g_runtime.mp_session_apply_count, 0);` | NOT CHECKED: bridge counters, port counterpart not read |
| 37133 | `InterlockedExchange(&g_runtime.mp_session_teleport_count, 0);` | NOT CHECKED: bridge counters, port counterpart not read |
| 37134 | `InterlockedExchange(&g_runtime.mp_session_applied_player_pos_seq, 0);` | NOT CHECKED: applied pos/facing/health seq, port counterpart not read |
| 37135 | `InterlockedExchange(&g_runtime.mp_session_applied_player_facing_seq, 0);` | NOT CHECKED: applied pos/facing/health seq, port counterpart not read |
| 37136 | `InterlockedExchange(&g_runtime.mp_session_applied_player_health_seq, 0);` | NOT CHECKED: applied pos/facing/health seq, port counterpart not read |
| 37137 | `InterlockedExchange(&g_runtime.mp_session_applied_player_controllable_seq, 0);` | cpp: g_ctl_seq = 0 covers 37137 and 37195 together (port has one seq). COPIED now |
| 37138 | `InterlockedExchange(&g_runtime.mp_session_applied_camera_event_seq, 0);` | NOT CHECKED: applied camera event seq |
| 37139 | `InterlockedExchange(&g_runtime.mp_session_applied_camera_behind_seq, 0);` | cpp: g_cam_seq = 0 covers 37139 and 37198. COPIED now |
| 37140 | `InterlockedExchange(&g_runtime.mp_session_applied_player_armour_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37141 | `InterlockedExchange(&g_runtime.mp_session_applied_player_armed_weapon_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37142 | `InterlockedExchange(&g_runtime.mp_session_applied_player_given_weapon_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37143 | `InterlockedExchange(&g_runtime.mp_session_applied_reset_player_weapons_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37144 | `InterlockedExchange(&g_runtime.mp_session_applied_reset_player_money_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37145 | `InterlockedExchange(&g_runtime.mp_session_applied_give_player_money_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37146 | `InterlockedExchange(&g_runtime.mp_session_applied_player_ammo_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37147 | `InterlockedExchange(&g_runtime.mp_session_applied_player_skin_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37148 | `InterlockedExchange(&g_runtime.mp_session_applied_player_skill_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37149 | `InterlockedExchange(&g_runtime.mp_session_default_weapon_skills_applied, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37150 | `InterlockedExchange(&g_runtime.mp_session_applied_shop_name_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37151 | `InterlockedExchange(&g_runtime.mp_session_applied_player_drunk_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37152 | `InterlockedExchange(&g_runtime.mp_session_applied_widescreen_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37153 | `InterlockedExchange(&g_runtime.mp_session_applied_legacy_drunk_handling_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37154 | `InterlockedExchange(&g_runtime.mp_session_applied_player_fighting_style_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37155 | `InterlockedExchange(&g_runtime.mp_session_applied_player_pos_find_z_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37156 | `InterlockedExchange(&g_runtime.mp_session_applied_player_velocity_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37157 | `InterlockedExchange(&g_runtime.mp_session_applied_remove_player_from_vehicle_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37158 | `InterlockedExchange(&g_runtime.mp_session_applied_clear_animations_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37159 | `InterlockedExchange(&g_runtime.mp_session_applied_vehicle_velocity_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37160 | `InterlockedExchange(&g_runtime.mp_session_applied_stunt_bonus_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37161 | `InterlockedExchange(&g_runtime.mp_session_applied_checkpoint_event_seq, 0);` | NOT CHECKED: applied seq counters, port counterparts not read |
| 37162 | `InterlockedExchange(&g_runtime.mp_session_applied_pickup_event_seq, 0);` | cpp: g_pickSeq = 0. COPIED now |
| 37163 | `InterlockedExchange(&g_runtime.mp_session_applied_explosion_event_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37164 | `InterlockedExchange(&g_runtime.mp_session_applied_play_sound_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37165 | `InterlockedExchange(&g_runtime.mp_session_applied_play_audio_stream_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37166 | `InterlockedExchange(&g_runtime.mp_session_applied_stop_audio_stream_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37167 | `InterlockedExchange(&g_runtime.mp_session_applied_player_color_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37168 | `InterlockedExchange(&g_runtime.mp_session_applied_player_team_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37169 | `InterlockedExchange(&g_runtime.mp_session_applied_apply_animation_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37170 | `InterlockedExchange(&g_runtime.mp_session_applied_wanted_level_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37171 | `InterlockedExchange(&g_runtime.mp_session_applied_gravity_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37172 | `InterlockedExchange(&g_runtime.mp_session_observed_world_visual_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37173 | `InterlockedExchange(&g_runtime.mp_session_spawn_finalized, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37174 | `InterlockedExchange(&g_runtime.mp_session_finalized_spawn_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37175 | `InterlockedExchange(&g_runtime.mp_session_class_selection_initial_state_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37176 | `InterlockedExchange(&g_runtime.mp_session_class_selection_skin_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37177 | `InterlockedExchange(&g_runtime.mp_session_class_selection_skin_request_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37178 | `InterlockedExchange(&g_runtime.mp_session_class_selection_skin_request_model, -1);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37179 | `InterlockedExchange(&g_runtime.mp_session_class_selection_skin_request_tick, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37180 | `InterlockedExchange(&g_runtime.mp_session_class_scene_player_pos_seq, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37181 | `InterlockedExchange(&g_runtime.mp_session_scene_loaded, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37182 | `InterlockedExchange(&g_runtime.mp_session_post_spawn_camera_restored, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37183 | `InterlockedExchange(&g_runtime.mp_session_frontend_hold_logged, 0);` | NOT CHECKED: applied seq counters and class/scene state, port counterparts not read |
| 37184 | `InterlockedExchange(&g_runtime.client_camera_attach_active, 0);` | inc kind 9: g_camAttachOn = 0, g_camInterpOn = 0 (existing). Attach/interp seq: NOT CHECKED |
| 37185 | `InterlockedExchange(&g_runtime.client_camera_interp_active, 0);` | inc kind 9: g_camAttachOn = 0, g_camInterpOn = 0 (existing). Attach/interp seq: NOT CHECKED |
| 37186 | `InterlockedExchange(&g_runtime.client_camera_attach_seq, 0);` | inc kind 9: g_camAttachOn = 0, g_camInterpOn = 0 (existing). Attach/interp seq: NOT CHECKED |
| 37187 | `InterlockedExchange(&g_runtime.client_camera_interp_seq, 0);` | inc kind 9: g_camAttachOn = 0, g_camInterpOn = 0 (existing). Attach/interp seq: NOT CHECKED |
| 37188 | `g_camera_rpc_pending.valid = 0;` | NOT CHECKED: camera rpc pending state (port queue is cleared at cpp:792 g_camQn = g_camQh = 0) |
| 37189 | `g_camera_rpc_pending.event_count = 0u;` | NOT CHECKED: camera rpc pending state (port queue is cleared at cpp:792 g_camQn = g_camQh = 0) |
| 37190 | `g_runtime.mp_session_spawn_finalize_tick = 0u;` | NOT CHECKED: camera rpc pending state (port queue is cleared at cpp:792 g_camQn = g_camQh = 0) |
| 37192 | `InterlockedExchange(&g_runtime.raknet_player_pos_seq, 0);` | NOT CHECKED: raknet seq counters (pos/facing/health) |
| 37193 | `InterlockedExchange(&g_runtime.raknet_player_facing_seq, 0);` | NOT CHECKED: raknet seq counters (pos/facing/health) |
| 37194 | `InterlockedExchange(&g_runtime.raknet_player_health_seq, 0);` | NOT CHECKED: raknet seq counters (pos/facing/health) |
| 37195 | `InterlockedExchange(&g_runtime.raknet_player_controllable_seq, 0);` | cpp: g_ctl_seq = 0. COPIED now |
| 37196 | `InterlockedExchange(&g_runtime.raknet_camera_pos_seq, 0);` | NOT CHECKED: camera pos/look_at seq |
| 37197 | `InterlockedExchange(&g_runtime.raknet_camera_look_at_seq, 0);` | NOT CHECKED: camera pos/look_at seq |
| 37198 | `InterlockedExchange(&g_runtime.raknet_camera_behind_seq, 0);` | cpp: g_cam_seq = 0. COPIED now |
| 37199 | `InterlockedExchange(&g_runtime.raknet_player_armour_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37200 | `InterlockedExchange(&g_runtime.raknet_player_armed_weapon_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37201 | `InterlockedExchange(&g_runtime.raknet_player_given_weapon_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37202 | `InterlockedExchange(&g_runtime.raknet_reset_player_weapons_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37203 | `InterlockedExchange(&g_runtime.raknet_reset_player_money_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37204 | `InterlockedExchange(&g_runtime.raknet_play_sound_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37205 | `InterlockedExchange(&g_runtime.raknet_play_audio_stream_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37206 | `InterlockedExchange(&g_runtime.raknet_stop_audio_stream_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37207 | `InterlockedExchange(&g_runtime.raknet_player_color_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37208 | `InterlockedExchange(&g_runtime.raknet_player_team_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37209 | `InterlockedExchange(&g_runtime.raknet_apply_animation_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37210 | `InterlockedExchange(&g_runtime.raknet_world_visual_event_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37211 | `InterlockedExchange(&g_runtime.raknet_spawn_info_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37212 | `InterlockedExchange(&g_runtime.crime_report_event_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37213 | `InterlockedExchange(&g_runtime.chat_client_message_seq, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37215 | `InterlockedExchange(&g_runtime.raknet_rpc_flags, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37216 | `InterlockedExchange(&g_runtime.raknet_game_rpc_flags, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37217 | `InterlockedExchange(&g_runtime.raknet_request_class_outcome, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37218 | `InterlockedExchange(&g_runtime.raknet_request_spawn_outcome, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37219 | `InterlockedExchange(&g_runtime.raknet_last_dialog_id, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37220 | `InterlockedExchange(&g_runtime.raknet_init_game_applied, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37221 | `InterlockedExchange(&g_runtime.raknet_time_apply_logged, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37222 | `InterlockedExchange(&g_runtime.local_stream_refresh_logged, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37223 | `InterlockedExchange(&g_runtime.class_selection_overlay_logged, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37224 | `InterlockedExchange(&g_runtime.class_selection_after_death_requested, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37225 | `InterlockedExchange(&g_runtime.class_selection_after_death_consumed, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37226 | `InterlockedExchange(&g_runtime.class_selection_after_death_seen_dead, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37227 | `InterlockedExchange(&g_runtime.class_selection_forced_local, 0);` | NOT CHECKED: raknet seq counters, rpc flags, class selection state |
| 37228 | `InterlockedExchange(&g_runtime.client_spectate_active, 0);` | inc kind 9: g_spec = 0, g_specType = 0 (existing). COPIED |
| 37229 | `InterlockedExchange(&g_runtime.client_spectate_type, 0);` | inc kind 9: g_spec = 0, g_specType = 0 (existing). COPIED |
| 37230 | `InterlockedExchange(&g_runtime.client_spectate_id, 0);` | inc kind 9: g_specId = 0, g_specMode = 0. COPIED now |
| 37231 | `InterlockedExchange(&g_runtime.client_spectate_mode, 0);` | inc kind 9: g_specId = 0, g_specMode = 0. COPIED now |
| 37232 | `InterlockedExchange(&g_runtime.local_death_reported, 0);` | NOT CHECKED: local_death_reported, local_respawn_pending |
| 37233 | `InterlockedExchange(&g_runtime.local_respawn_pending, 0);` | NOT CHECKED: local_death_reported, local_respawn_pending |
| 37241 | `InterlockedExchange(&g_runtime.onfoot_sync_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37242 | `InterlockedExchange(&g_runtime.onfoot_sync_failures, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37243 | `InterlockedExchange(&g_runtime.onfoot_sync_logged, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37244 | `g_runtime.onfoot_sync_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37245 | `g_runtime.local_damage_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37246 | `InterlockedExchange(&g_runtime.incar_sync_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37247 | `InterlockedExchange(&g_runtime.incar_sync_failures, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37248 | `InterlockedExchange(&g_runtime.incar_sync_logged, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37249 | `g_runtime.incar_sync_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37250 | `InterlockedExchange(&g_runtime.unoccupied_sync_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37251 | `InterlockedExchange(&g_runtime.unoccupied_sync_failures, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37252 | `InterlockedExchange(&g_runtime.unoccupied_sync_logged, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37253 | `g_runtime.unoccupied_sync_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37254 | `InterlockedExchange(&g_runtime.trailer_sync_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37255 | `InterlockedExchange(&g_runtime.trailer_sync_failures, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37256 | `InterlockedExchange(&g_runtime.trailer_sync_logged, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37257 | `g_runtime.trailer_sync_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37258 | `g_runtime.trailer_sync_last_valid = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37259 | `memset(&g_runtime.trailer_sync_last, 0,` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37260 | `sizeof(g_runtime.trailer_sync_last));` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37261 | `InterlockedExchange(&g_runtime.passenger_sync_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37262 | `InterlockedExchange(&g_runtime.passenger_sync_failures, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37263 | `InterlockedExchange(&g_runtime.passenger_sync_logged, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37264 | `InterlockedExchange(&g_runtime.passenger_entry_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37265 | `InterlockedExchange(&g_runtime.passenger_exit_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37266 | `g_runtime.passenger_sync_poll_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37267 | `g_runtime.passenger_sync_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37268 | `g_runtime.passenger_entry_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37269 | `g_runtime.passenger_sync_last_valid = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37270 | `g_runtime.passenger_entry_pending = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37271 | `g_runtime.passenger_entry_seen_seated = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37272 | `g_runtime.passenger_entry_vehicle_id = 0xFFFFu;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37273 | `memset(&g_runtime.passenger_sync_last, 0,` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37274 | `sizeof(g_runtime.passenger_sync_last));` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37275 | `InterlockedExchange(&g_runtime.aim_sync_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37276 | `InterlockedExchange(&g_runtime.aim_sync_failures, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37277 | `InterlockedExchange(&g_runtime.aim_sync_logged, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37278 | `g_runtime.aim_sync_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37279 | `InterlockedExchange(&g_runtime.bullet_sync_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37280 | `InterlockedExchange(&g_runtime.bullet_sync_failures, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37281 | `InterlockedExchange(&g_runtime.bullet_sync_logged, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37282 | `InterlockedExchange(&g_runtime.remote_bullet_effect_calls, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37283 | `InterlockedExchange(&g_runtime.remote_bullet_effect_applied, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37284 | `InterlockedExchange(&g_runtime.remote_bullet_effect_skipped, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37285 | `InterlockedExchange(&g_runtime.actor_damage_send_count, 0);` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37286 | `g_runtime.bullet_sync_last_tick = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37287 | `g_runtime.bullet_sync_last_clip_ammo = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37288 | `g_runtime.bullet_sync_last_total_ammo = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37289 | `g_runtime.bullet_sync_ammo_initialized = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37290 | `g_runtime.bullet_sync_last_weapon = 0u;` | NOT CHECKED: sender cadence and payload caches, port counterparts not read |
| 37291 | `g_runtime.spectator_sync_last_tick = 0u;` | cpp: g_specLast = 0 (SPECCTL_V1 variable). COPIED now |
| 37292 | `InterlockedExchange(&g_runtime.mp_session_script_failures, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37297 | `g_runtime.raknet_player_armed_weapon = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37298 | `g_runtime.local_stream_refresh_last_tick = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37300 | `InterlockedExchange(&g_runtime.preconnect_apply_count, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37301 | `InterlockedExchange(&g_runtime.preconnect_ready, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37302 | `InterlockedExchange(&g_runtime.preconnect_wait_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37303 | `InterlockedExchange(&g_runtime.preconnect_fallback_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37304 | `InterlockedExchange(&g_runtime.preconnect_no_ped_fallback_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37305 | `InterlockedExchange(&g_runtime.preconnect_ped_seen_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37306 | `InterlockedExchange(&g_runtime.preconnect_pause_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37307 | `InterlockedExchange(&g_runtime.preconnect_anim_wait_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37308 | `InterlockedExchange(&g_runtime.preconnect_clump_wait_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37309 | `InterlockedExchange(&g_runtime.preconnect_clothes_wait_state, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37310 | `InterlockedExchange(&g_runtime.preconnect_ped_stationary_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37311 | `InterlockedExchange(&g_runtime.preconnect_monitor_handoff_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37312 | `InterlockedExchange(&g_runtime.preconnect_loaded_settle_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37313 | `InterlockedExchange(&g_runtime.preconnect_loaded_state_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37314 | `InterlockedExchange(&g_runtime.preconnect_scene_loaded, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37315 | `InterlockedExchange(&g_runtime.preconnect_scene_state,` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37316 | `SAMP_PRECONNECT_SCENE_WAITING);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37317 | `InterlockedExchange(&g_runtime.preconnect_scene_stable_frames, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37318 | `InterlockedExchange(&g_runtime.preconnect_scene_last_reason_mask, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37319 | `InterlockedExchange(&g_runtime.preconnect_scene_thread_wait_logged, 0);` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37320 | `g_runtime.preconnect_start_tick = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37321 | `g_runtime.preconnect_ped_seen_tick = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37322 | `g_runtime.preconnect_loaded_tick = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37323 | `g_runtime.preconnect_scene_last_frame = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37324 | `g_runtime.preconnect_scene_last_signature = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37325 | `g_runtime.preconnect_delay_active_ms = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37326 | `g_runtime.preconnect_delay_last_tick = 0u;` | NOT CHECKED: script failure counter, armed weapon, stream refresh tick, preconnect state |
| 37328 | `InterlockedExchange(&g_runtime.chat_connecting_logged, 0);` | NOT CHECKED: network state, port counterpart not read |
| 37329 | `InterlockedExchange(&g_runtime.chat_joining_logged, 0);` | NOT CHECKED: network state, port counterpart not read |
| 37330 | `InterlockedExchange(&g_runtime.network_terminal_packet_id, 0);` | NOT CHECKED: network state, port counterpart not read |
| 37331 | `InterlockedExchange(&g_runtime.net_mgr_connected, transport_connected ? 1 : 0);` | NOT CHECKED: network state, port counterpart not read |
| 37332 | `if (!transport_connected) {` | NOT CHECKED: network state, port counterpart not read |
| 37333 | `InterlockedExchange(&g_runtime.raknet_join_sent, 0);` | NOT CHECKED: network state, port counterpart not read |
| 37334 | `InterlockedExchange(&g_runtime.raknet_logon_marked, 0);` | NOT CHECKED: network state, port counterpart not read |
| 37335 | `g_runtime.net_mgr_last_connect_attempt_tick = 0u;` | NOT CHECKED: network state, port counterpart not read |
| 37337 | `InterlockedExchange(&g_runtime.netgame_state, SAMP_NETGAME_WAIT_CONNECT);` | NOT CHECKED: network state, port counterpart not read |
| 37339 | `apply_session_frontend_hold_flags_compat(reason);` | NOT CHECKED: frontend hold and preconnect apply, port counterpart not read |
| 37340 | `apply_preconnect_frontend_compat();` | NOT CHECKED: frontend hold and preconnect apply, port counterpart not read |
| 37341 | `runtime_tracef("client_control: session_reset reason=%s generation=%ld logical_state=WAIT_` | SKIPPED: log only |
| 37342 | `"session_reset=complete preconnect_ready=%ld evidence=STATIC_037:samp.dll+0xA540,TODO_VERI` | SKIPPED: log only |
| 37343 | `reason != NULL ? reason : "unknown", (long)reset_generation, transport_connected,` | SKIPPED: log only |
| 37344 | `(long)InterlockedCompareExchange(&g_runtime.preconnect_ready, 0, 0));` | SKIPPED: log only |
