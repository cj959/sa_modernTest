# MAP: RDUCKWALK_V1 (PORT-ONLY), remote crouched movement

Base 82dedb35, libsamp ba17472. Status: awaiting test.

| port source | implementation (SampGame.inc) | purpose | verification |
|---|---|---|---|
| TaskSecondary.cpp:1388 SetMoveAnim only for task or script controlled; TaskBasic.cpp:221 | remote duck is DUCK_SCRIPT_CONTROLLED (give, give again, release match) | engine crouch movement; idle pose is now WEAPON_crouch, not DUCK_cower | stub model |
| ControlDuckMove, SetMoveAnim | SampRemoteDuckMove, x right +, y back + | forward and back crouch walk | stub model |
| LEFT/RIGHT ids are Crouch_Roll clips | one roll per sideways movement lasting 0.15 s | no strafe walk exists | stub model |
| MakeAbortable refuses URGENT during a roll | fix 01 release retries each frame | release after the roll | read |
| SetMoveAnim returns while ducking | m_eMoveStateAnim = PEDMOVE_NONE while ducked | standing anim restored afterwards | read |

NOT CHECKED: iOS build; in game; 0.15 s; sustained sideways crouch movement slides after the one roll; aiming while crouch walking.
