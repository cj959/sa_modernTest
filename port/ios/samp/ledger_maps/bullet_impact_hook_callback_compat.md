# MAP: bullet_impact_hook_callback_compat (libsamp 43747-43864, ba17472)

Port head when written: 2c97586 (line numbers pre-patch). Nothing here is SAME. Marks STATIC_037 / PROBE_TRACE / OBSERVED_037 / TODO_VERIFY reported.
Port: SampBulletImpactHook (SampGame.inc:1902-1961) + samp_ios_send_impact (samp_net_ios.cpp:1934-1950). 0x73B550 = DoBulletImpact is not re-verified from the repo.

| libsamp line | port / status |
|---|---|
| 43751-43760 | locals; no one-to-one lines |
| 43762-43765 | MISSING: dialog_compat_active, mouse patch, weapon_hooks_shutdown gates |
| 43766-43768 | DIFFERENT: samp_ios_spawned (g_step >= 3, samp_net_ios.cpp:2844), SampSyncBlocked, connected. spawn_finalized equivalence not shown |
| 43769 | SampGame.inc:1905 firedBy != me |
| 43770 | :1905 SampFirearm(weapon) (:1550, same set as 43116) and !start; weapon comes as an argument |
| 43774-43777 | :1908-1915 (BULLET_V1) |
| 43779-43785 | samp_net_ios.cpp:1938-1944 |
| 43787-43797 | SampGame.inc:1906-1907 |
| 43798-43803 | :1911-1915 |
| 43805-43810 | actor branch has no port lines; an actor matches none of the port tables and falls to :1951 (type 0, offset = hit). DIFFERENT: order |
| 43811-43814 | :1920-1921. DIFFERENT: g_sampPed pointer match, no active/spawned flags (43675-43676) |
| 43815-43818 | :1922 SampVehIdOf (:1319-1324). DIFFERENT: g_sampVeh pointer vs slot active + pool lookup (11051-11061) |
| 43819-43822 | :1923-1925 g_sampObj |
| 43823-43827 | :1949-1952 |
| 43829-43839 | :1936-1947. DIFFERENT: port uses GetMatrix(); libsamp fails on a null matrix pointer (43715) |
| 43842 | samp_net_ios.cpp:1946 |
| 43843-43847 | BULLET_V2: count successes, log first 3 and every 20th |
| 43845 | SKIPPED: bullet_sync_last_tick is only read by the skipped poller |
| 43848-43855 | :1948 shorter text (w, type, id, r). DIFFERENT |
| 43857-43862 | BULLET_V2: SampOutFail("bullet"). DIFFERENT: shared throttle (first 20, then every 100th) vs 3 / every 20th; actor fields MISSING |
