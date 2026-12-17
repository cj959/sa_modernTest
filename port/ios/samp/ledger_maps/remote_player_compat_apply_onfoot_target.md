# MAP: remote_player_compat_apply_onfoot_target (libsamp 18505-18562, ba17472)

ONFOOT_TARGET ADAPTED (user approved). Port: SampGame.inc SampOnfootTarget, lines in the patched file (port head 47cb1a9 + patch). Nothing here is SAME.

| libsamp line | statement (verbatim) | port line / status |
|---|---|---|
| 18505 | `static int remote_player_compat_apply_onfoot_target(samp_remote_player_slot_compat *slot) {` | DIFFERENT (ADAPTED): SampGame.inc:3984 |
| 18506 | `uintptr_t ped = 0u;` | DIFFERENT (ADAPTED): the ped is the argument g_sampPed[i] |
| 18507 | `float current_pos[3] = {0.0f, 0.0f, 0.0f};` | DIFFERENT (ADAPTED): SampGame.inc:3985 |
| 18508 | `float current_speed[3] = {0.0f, 0.0f, 0.0f};` | DIFFERENT (ADAPTED): SampGame.inc:3986 |
| 18509 | `float next_speed[3] = {0.0f, 0.0f, 0.0f};` | DIFFERENT (ADAPTED): SampGame.inc:3987 |
| 18510 | `float delta[3] = {0.0f, 0.0f, 0.0f};` | DIFFERENT (ADAPTED): SampGame.inc:3988 |
| 18511 | `int read_speed = 0;` | DIFFERENT (ADAPTED): SampGame.inc:3989 |
| 18513 | `if (slot == NULL \|\| slot->gta_id == 0u) {` | DIFFERENT: caller gate `on && g_sampPed[i] && !bInVehicle` in SampNetTick |
| 18514 | `return 0;` | DIFFERENT: caller gate `on && g_sampPed[i] && !bInVehicle` in SampNetTick |
| 18515 | `}` | DIFFERENT: caller gate `on && g_sampPed[i] && !bInVehicle` in SampNetTick |
| 18517 | `ped = remote_player_compat_resolve_ped(slot);` | DIFFERENT (ADAPTED): the ped is the argument g_sampPed[i] |
| 18518 | `if (ped == 0u \|\| !gta_entity_read_position_compat(ped, &current_pos[0], &current_pos[1], &current_pos[2])) {` | DIFFERENT (ADAPTED): SampGame.inc:3990, 3992 |
| 18519 | `return gta_script_command_compat(0x0362u, "ifff", (int)slot->gta_id, slot->pos[0], slot->pos[1],` | DIFFERENT (ADAPTED): SampGame.inc:3993 |
| 18520 | `slot->pos[2]);` | DIFFERENT (ADAPTED): SampGame.inc:3993 |
| 18521 | `}` | DIFFERENT (ADAPTED): SampGame.inc:3993, 3994 |
| 18523 | `delta[0] = slot->pos[0] - current_pos[0];` | DIFFERENT (ADAPTED): SampGame.inc:3995 |
| 18524 | `delta[1] = slot->pos[1] - current_pos[1];` | DIFFERENT (ADAPTED): SampGame.inc:3996 |
| 18525 | `delta[2] = slot->pos[2] - current_pos[2];` | DIFFERENT (ADAPTED): SampGame.inc:3997 |
| 18527 | `if (fabsf(delta[0]) <= SAMP_REMOTE_PLAYER_TARGET_EPSILON &&` | DIFFERENT (ADAPTED): SampGame.inc:3998 |
| 18528 | `fabsf(delta[1]) <= SAMP_REMOTE_PLAYER_TARGET_EPSILON &&` | DIFFERENT (ADAPTED): SampGame.inc:3999 |
| 18529 | `fabsf(delta[2]) <= SAMP_REMOTE_PLAYER_TARGET_EPSILON) {` | DIFFERENT (ADAPTED): SampGame.inc:4000 |
| 18530 | `return 1;` | DIFFERENT (ADAPTED): SampGame.inc:4001 |
| 18531 | `}` | DIFFERENT (ADAPTED): SampGame.inc:4002 |
| 18533 | `if (fabsf(delta[0]) > SAMP_REMOTE_PLAYER_TARGET_SNAP_DELTA \|\|` | DIFFERENT (ADAPTED): SampGame.inc:4003 |
| 18534 | `fabsf(delta[1]) > SAMP_REMOTE_PLAYER_TARGET_SNAP_DELTA \|\|` | DIFFERENT (ADAPTED): SampGame.inc:4004 |
| 18535 | `fabsf(delta[2]) > SAMP_REMOTE_PLAYER_TARGET_SNAP_DELTA) {` | DIFFERENT (ADAPTED): SampGame.inc:4005 |
| 18536 | `if (gta_entity_direct_position_compat(ped, slot->pos[0], slot->pos[1], slot->pos[2])) {` | DIFFERENT (ADAPTED): SampGame.inc:4006 |
| 18537 | `(void)gta_entity_write_move_speed_compat(ped, slot->move_speed);` | DIFFERENT (ADAPTED): SampGame.inc:4009 |
| 18538 | `return 1;` | DIFFERENT (ADAPTED): SampGame.inc:4011 |
| 18539 | `}` | DIFFERENT (ADAPTED): SampGame.inc:4012 |
| 18540 | `return gta_script_command_compat(0x0362u, "ifff", (int)slot->gta_id, slot->pos[0], slot->pos[1],` | DIFFERENT (ADAPTED): SampGame.inc:4013 |
| 18541 | `slot->pos[2]);` | DIFFERENT (ADAPTED): SampGame.inc:4013 |
| 18542 | `}` | DIFFERENT (ADAPTED): SampGame.inc:4014 |
| 18544 | `read_speed = gta_entity_read_move_speed_compat(ped, current_speed);` | DIFFERENT (ADAPTED): SampGame.inc:4015, 4016 |
| 18545 | `if (!read_speed) {` | DIFFERENT (ADAPTED): SampGame.inc:4021 |
| 18546 | `memcpy(current_speed, slot->move_speed, sizeof(current_speed));` | DIFFERENT (ADAPTED): SampGame.inc:4022 |
| 18547 | `}` | DIFFERENT (ADAPTED): SampGame.inc:4023 |
| 18549 | `next_speed[0] = current_speed[0] + (delta[0] * SAMP_REMOTE_PLAYER_TARGET_CORRECT_GROUND);` | DIFFERENT (ADAPTED): SampGame.inc:4024 |
| 18550 | `next_speed[1] = current_speed[1] + (delta[1] * SAMP_REMOTE_PLAYER_TARGET_CORRECT_GROUND);` | DIFFERENT (ADAPTED): SampGame.inc:4025 |
| 18551 | `next_speed[2] = current_speed[2] + (delta[2] * SAMP_REMOTE_PLAYER_TARGET_CORRECT_AIR);` | DIFFERENT (ADAPTED): SampGame.inc:4026 |
| 18552 | `next_speed[0] = remote_player_compat_clamp_speed_component(next_speed[0]);` | DIFFERENT (ADAPTED): SampGame.inc:4027 |
| 18553 | `next_speed[1] = remote_player_compat_clamp_speed_component(next_speed[1]);` | DIFFERENT (ADAPTED): SampGame.inc:4028 |
| 18554 | `next_speed[2] = remote_player_compat_clamp_speed_component(next_speed[2]);` | DIFFERENT (ADAPTED): SampGame.inc:4029 |
| 18556 | `if (!gta_entity_write_move_speed_compat(ped, next_speed)) {` | DIFFERENT (ADAPTED): SampGame.inc:4030 |
| 18557 | `return gta_script_command_compat(0x0362u, "ifff", (int)slot->gta_id, slot->pos[0], slot->pos[1],` | DIFFERENT (ADAPTED): SampGame.inc:4031 |
| 18558 | `slot->pos[2]);` | DIFFERENT (ADAPTED): SampGame.inc:4031 |
| 18559 | `}` | DIFFERENT (ADAPTED): SampGame.inc:4032 |
| 18560 | `(void)gta_entity_apply_move_speed_compat(ped);` | DIFFERENT (ADAPTED): SampGame.inc:4034 |
| 18561 | `return 1;` | DIFFERENT (ADAPTED): no own port line |
| 18562 | `}` | DIFFERENT (ADAPTED): SampGame.inc:4035 |

Constants 1091-1095 are written as literals. Helpers 18128-18139, 39651-39672, 39889-39897, 40030-40046 (TODO_VERIFY mark at 40037), 40142-40149 are copied in the same function or SampClampSpeedComponent.
Opcode 0362: enum value of commands.h gives COMMAND_WARP_CHAR_FROM_CAR_TO_COORD, handler script4.cpp:851-863, copied as SampWarpCharToCoord.
Caller 20700: called from SampNetTick behind PORT-ONLY ONFOOT_LATCH (once per new f.seq; libsamp calls once per packet, port applies only the newest packet per tick).
NOT CHECKED: engine ped animation overwriting m_vecMoveSpeed; in-vehicle gate equivalence; session reset of g_rpSyncSeq; compile; runtime.
