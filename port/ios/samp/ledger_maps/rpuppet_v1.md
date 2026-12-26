# MAP: RPUPPET_V1 (COPY + PORT-ONLY), remote ped is moved by the network only

Base 1cffb286, libsamp ba17472. Status: awaiting test. Target: port/ios/samp/SampGame.inc.

## COPY
| libsamp line | statement (verbatim) | port | status |
|---|---|---|---|
| 1097 | `#define SAMP_REMOTE_PLAYER_NEUTRAL_DECISION_MAKER 65542u` | DECISION_MAKER_PED_EMPTY, slot 6 = m_empty.ped (Init_overlay.cpp load order; 65542 = 0x10006) | DIFFERENT (ADAPTED) |
| 16053-16056 | `failed += gta_script_command_compat(0x060Bu, "ii", (int)actor_id,` / `(int)SAMP_REMOTE_PLAYER_NEUTRAL_DECISION_MAKER)` / `? 0u` / `: 1u;` | after SetCharCreatedBy(MISSION_CHAR), handler script8.cpp:1396-1404 (index 0x060B checked against commands.h) | DIFFERENT (ADAPTED) |

## PORT-ONLY
| port source | implementation | purpose | verification |
|---|---|---|---|
| PedIntelligence::Process calls LookAtInterestingEntities (random 3-5 s head look) | bDontAcceptIKLookAts at creation | head turning while running | read |
| FlushImmediately(true) adds CTaskSimpleStandStill default to mission peds; StandStill::ProcessPed sets PEDMOVE_STILL every frame | SampRemotePuppet removes it | idle anim then snap | read |
| user request | SampRemoteAnimGroup: ANIM_PLAYER_PED always | CJ anims on remote players | read |
| - | remote_task crumb on change of active task | find any other ped AI task | - |

DIFFERENT: libsamp creates with 009A, which keeps a stand still default task; the port removes it because it drives anims with SetMoveAnim.
DIFFERENT: with the server's UsePlayerPedAnims off, PC shows skin walk styles; this build shows CJ on remote players.
NOT CHECKED: iOS build; in game; whether these causes are what the user saw (no log); collision sidestep responses, which skip the decision maker.
