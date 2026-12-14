# SKINSPEED_V1 (PORT-ONLY, no libsamp function to map)

Libsamp ba17472. Ledger row: 36147 (note only, status stays TODO).

| source | port line | status |
|---|---|---|
| none in libsamp (no animation speed code found) | PlayerPed.cpp SkinAnimRootSpeed, SkinAnimRatio (before SetRealMoveAnim) | PORT-ONLY |
| ENGINE AnimBlendNode.cpp:214-218 (uncompressed end keyframe translation), :456-458 (compressed, DecompressAnimTranslationVector), AnimBlendUpdate.cpp:408-409 (velocity from translation) | helper reads end keyframe Y of every sequence with ABS_FLAG_HASTRANSLATION, divided by GetTotalTime() | PORT-ONLY |
| ENGINE PlayerPed.cpp:990-1010 (adrenaline speed 2.0, sprint Max(1, GetButtonSprintResults)) | new block after the sprint block: absolute walk/run/start-walk speed = (adrenaline ? 2 : 1) * ratio, sprint = existing speed * ratio | PORT-ONLY |

Choices: start-walk follows the walk ratio (user approved). Ratio cached per m_motionAnimGroup only when all three are computable. Fallback 1.0 when a clip is missing or has no translation.
Not checked: compile, runtime, clips with X extraction, whether clips are loaded at first use, remote players, MODE_FIXED camera (sprint 0.7 is also multiplied).
