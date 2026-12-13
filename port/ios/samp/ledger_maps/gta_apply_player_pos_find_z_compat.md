# MAP: gta_apply_player_pos_find_z_compat (libsamp 36647-36664, ba17472)

FINDZ_V1. Awaiting test. Inline in SampForcedMove (SampGame.inc:2478 on); line numbers are after the patch.

| libsamp line | port SampGame.inc / status |
|---|---|
| 36647 | DIFFERENT: inline, no standalone function |
| 36648 | DIFFERENT: ped passed in as `me` from SampNetTick |
| 36649 | :2480 |
| 36651-36654 | :2481 finite test; requested==NULL SKIPPED (array); ped==0 test is `if (!me) return;` before the SampForcedMove(me) call in SampNetTick |
| 36656 | :2485 (02CE = script3.cpp:882-890, index 0x2CE). Script execution failure arm unreachable: direct engine call |
| 36657-36659 | :2486 |
| 36660-36662 | :2485 writes gz directly |
| 36663 | :2492 gta_entity_teleport_compat(x, y, ground + 1.5); forward declaration :2473 (LS:3487) |

PORT-ONLY: CColStore::RequestCollision(p) at :2491. Removal is its own patch.

Caller 38168-38175: once per new seq (samp_net_ios.cpp:885-888); seq stored net side, DIFFERENT: stored before the apply.
