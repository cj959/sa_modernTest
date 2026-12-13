# MAP: gta_reset_ped_audio_attributes_compat (libsamp runtime_bridge.c:39583, ba17472211ee60b211d5b564f8150a0e80367177)

| libsamp line | statement | port / status |
|---|---|---|
| 36328-36329 | `if (applied) {` `(void)gta_reset_ped_audio_attributes_compat(ped, reason);` | SampGame.inc after `me->SetModelIndex(skin);` DIFFERENT (ADAPTED): no `applied` test in the port |
| pointer checks before the call | `memory_is_readable_compat` tests, `audio_entity = ped + SAMP_PED_OFFSET_AUDIO_ENTITY;` | SKIPPED: Windows memory checks; member m_PedSpeechAudioEntity (Ped.h:313, 0x294 = 660) |
| asm call | `ECX = ped + 660, push ped, call 0x4E68D0` | DIFFERENT (ADAPTED): `m_PedSpeechAudioEntity.Initialise(me)` AEPedSpeechAudioEntity.cpp:792; address equivalence NOT CHECKED |
| trace | `runtime_tracef("ped_audio: reset ...` | SKIPPED: trace |
| 46488 | `(void)gta_reset_ped_audio_attributes_compat(ped, "spawn_finalize");` | MISSING |

PORT-ONLY SKINANIM_V1 (approved, not part of this function): PlayerPed.cpp ProcessAnimGroups also takes the model's motion group when the model is not 0.
