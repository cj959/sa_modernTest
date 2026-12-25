# MAP: RDIRMOVE_V1 (PORT-ONLY), remote directional movement

Base d43db51f, libsamp ba17472. Status: awaiting test. Extends ONFOOT_DIR_V1; SampOnfootTarget is unchanged.

| port source | implementation (SampGame.inc) | purpose | verification |
|---|---|---|---|
| samp_anim_names.inc PED list: no walk_back / walk_left clips; aPlayerBack/Left/RightAnimations unused | use ANIM_STD_WEAPON_FWD/LEFT/BACK/RIGHT (GunMove) | clips that exist in ped.ifp | read |
| TaskAttack.cpp ControlGunMove, SetMoveAnim | aiming: fed every frame, x right +, y back + | native weapon movement | read, stub model |
| CPed::SetMoveAnim early return | state and anim state STILL while driven | do not overwrite the directional anim | read |
| AnimBlendSequence root translation | SampClipSpeed, rate = speed / clip speed, limited 0.5..2.5 | speed-dependent playback | read |
| - | 60 deg sector exit, 0.5/0.4 m/s enter/leave | no flicker | stub model |

Forward movement keeps the engine walk/run/sprint path. Skipped while ducking, airborne, under a primary task or a non-gun attack task.
Without a weapon aimed, back/left/right use the GunMove clips, arm pose included.
NOT CHECKED: iOS build; in game; arm pose; how GunMove looks sped up; limits 0.5..2.5.
