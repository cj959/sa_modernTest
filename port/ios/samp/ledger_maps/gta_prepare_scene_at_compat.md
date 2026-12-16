# MAP: gta_prepare_scene_at_compat (libsamp 38917-38956, ba17472)

Port head aeccdcc4e. No code change. Not SAME. No standalone port function; 04E4 is inline at SampGame.inc:2830.

Callers: 42805 preconnect, 46397 spawn, 46620 server_player_pos, 46702 class_select_player_pos. All four pass skin_model -1.

| libsamp line | port / status |
|---|---|
| 38917 | MISSING: no port function (inline) |
| 38918-38919 | MISSING: skin model request (0x06); no libsamp caller reaches it (skin -1) |
| 38920-38924 | MISSING: skip_skin_request trace; unreachable (skin -1) |
| 38925-38934 | comment (no direct LoadScene calls) |
| 38935-38939 | MISSING: DirectSceneLoads trace |
| 38940-38948 | MISSING: LoadAllRequested(0) and its traces; unreachable (skin -1) |
| 38949-38951 | MISSING: 04E4 begin trace |
| 38952 | SampGame.inc:2830 CColStore::RequestCollision(x, y, 0, currArea); engine handler script7.cpp:471-476, COMMAND_REQUEST_COLLISION index 0x4E4 (commands.h:1261) |
| 38953-38955 | MISSING: 04E4 end trace |
| 38956 | MISSING: scene_prepare summary trace |

| caller | port |
|---|---|
| 42805 preconnect | NOT FOUND IN INSPECTED FILES: no "preconnect" scene path in port/ios/samp |
| 46397 spawn | samp_net_ios.cpp:950-957 queues spawn_pos, reaches SampGame.inc:2830. DIFFERENT: gate and plumbing (rows belong to 45765) |
| 46620 server_player_pos | samp_net_ios.cpp:917-922, reaches SampGame.inc:2830 |
| 46702 class_select | same port path as 46620 (917-922). DIFFERENT: gate is connected only, libsamp 46683 and 46698-46701 |

## SCENEPREP_V1 (supersedes the rows above for the listed lines)

Port function gta_prepare_scene_at_compat, placed before SampNetTick in SampGame.inc; each line carries its LS tag. Not SAME.

| libsamp line | status |
|---|---|
| 38917 `static void gta_prepare_scene_at_compat(...)` | copied |
| 38918-38924 skin request and skip trace | MISSING (ADAPTABLE, unreachable: skin -1) |
| 38935-38939 DirectSceneLoads trace | copied as crumb (DIFFERENT) |
| 38940-38948 LoadAllRequested(0) and traces | MISSING (ADAPTABLE, unreachable) |
| 38949-38951, 38953-38955 04E4 traces | copied as crumbs (DIFFERENT) |
| 38952 `(void)gta_script_command_compat(0x04E4u, "ff", x, y);` | DIFFERENT: CColStore::RequestCollision (script7.cpp:471-476) |
| 38956-38959 summary trace | crumb without entry and game_started (SKIPPED) |
| 46620 caller | copied; the port path is shared with spawn: DIFFERENT |
