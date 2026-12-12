# MAP: send_aim_sync_compat (libsamp runtime_bridge.c:43421-43484, ba17472)

Port head when written: b358afd. Nothing here is SAME. Port line numbers are pre-patch.
Caller: libsamp 46668-46674 (not spectating, not dead, no respawn pending); port SampGame.inc:2116, spectate gate :1872-1876.
PORT-ONLY: `!connected`, `g_step < 3`. Marks STATIC_037 / GTA_REVERSED_REF / TODO_VERIFY in 43217-43221 and 43351-43355 are reported, not resolved.

| libsamp line | port / status |
|---|---|
| 43421 | DIFFERENT: split into SampSendAim (SampGame.inc:1837-1877), samp_ios_aim_due (samp_net_ios.cpp:2428-2438), samp_ios_send_aim (:2439-2461) |
| 43422-43430 | locals; no one-to-one lines |
| 43432-43434 | DIFFERENT gate: :2431 and :2441-2442 (`g_c`, `g_step < 3`, connected, `g_respPend`, SampSyncBlocked). spawn_finalized equivalence not shown; ped==0 not tested. Uncopied |
| 43437-43438 | DIFFERENT type: :2434 double Now(), static `last` :2430 |
| 43439 | :2432-2433, index 4, fallback 100, range 10..1000; DIFFERENT: double ms, no array-bound test (43403) |
| 43440-43442 | :2435; DIFFERENT: double instead of DWORD wrap |
| 43443 | MISSING: actual_interval_ms (log only) |
| 43444 | :2436, same position (before the aim read) |
| 43446 | :2444 |
| 43447 | DIFFERENT source: SampGame.inc:1855 reads TheCamera.Cams[0].Mode; address mapping rests on comment :1836, not re-verified |
| 43448-43450 | :1856 |
| 43451 | DIFFERENT: libsamp 40254-40296 uses opcode 0470, then slot, then server-armed; port SampGame.inc:2074 uses current slot weapon type only |
| 43452 | :1841-1854 (inline gta_camera_read_aim_compat) |
| 43356-43357 | DIFFERENT source: :1841-1842 cam.Front / cam.Source; readability test SKIPPED (Windows memory) |
| 43358-43361 | :1844-1846 (AIM_V1: isfinite) |
| 43362-43371 | :1841-1843 (src=2) |
| 43374 | DIFFERENT: :1850 GetForward, no finite/length test (43201-43203) |
| 43375-43384 | MISSING: rotation / spawn_rotation fallback |
| 43386-43388 | AIM_V1: skip when position not finite. DIFFERENT: :1851 me->GetPosition() replaces 39862-39886 |
| 43389-43391 | :1853 |
| 43394-43396 | :1857-1859 |
| 43222-43228 | MISSING: ped+1300 (SAMP_PED_OFFSET_AIM_Z) first path; port offset not verified |
| 43229-43238 | :1858-1859 pd->m_fLookPitch (player.h:63, offset 0x54); finite test copied in AIM_V1 |
| 43453-43459 | position case only (AIM_V1); counter is local, not shared with send failures (43479): DIFFERENT |
| 43295 | :1860 |
| 43302-43314 | DIFFERENT: :1861-1863 uses m_nCurrentWeapon and CWeapon fields |
| 43315 | :1861; weapon is the slot's own type (:2074) so the match test has no port line |
| 43316-43324 | :1864-1867 (WEAPONSTATE_RELOADING == 2, Weapon.h:18-25) |
| 43329-43338 | :1869-1871 (AIM_V1: isfinite); DIFFERENT source cam.FOV |
| 43339 | :1874 |
| 43461 | samp_net_ios.cpp:2450 |
| 43463 | :2451 |
| 43464-43465 | :2452 |
| 43466-43477 | :2453-2460; DIFFERENT: first-log test is g_outAim == 1; interval fields MISSING from text |
| 43478-43483 | :2452 SampOutFail("aim"); DIFFERENT: shared crumb gate |
