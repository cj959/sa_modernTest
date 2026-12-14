# MAP apply_network_time_weather_compat (libsamp runtime_bridge.c:35645-35668), WEATHER_V1
libsamp ba17472211ee60b211d5b564f8150a0e80367177, sa_modernTest 9ff4fa38dae349b1bd15bc3d6a69f7415472157b. Status: COPIED (awaiting test). Patched lines are in SampApplyTimeWeather (SampGame.inc, line numbers are those of the file after patch, see grep WEATHER_V1).
Callers (read): 38604 (after INIT_GAME flag check 38601), 45895 (mp_session_bridge). Helpers read: valid_world_time_compat 35617-35619, apply_network_clock_compat 35621-35643.

| libsamp line | statement (verbatim) | port | result |
|---|---|---|---|
| 35645 | `static void apply_network_time_weather_compat(const char *reason) {` | SampApplyTimeWeather SampGame.inc:2518 | DIFFERENT: no reason arg; port gate samp_ios_timeweather() (g_twInit) replaces the 38601 INIT_GAME check, equivalence NOT CHECKED |
| 35646 | `DWORD weather_value = (DWORD)g_runtime.raknet_weather;` | `unsigned weather_value = (unsigned)weather;` | DIFFERENT (ADAPTED): g_twWeather set at samp_net_ios.cpp:1522 |
| 35647-35648 | `int time_valid = valid_world_time_compat(g_runtime.raknet_world_hour, g_runtime.raknet_world_minute) && g_runtime.raknet_world_time_valid != 0u;` | `int time_valid = (hour < 24u && minute < 60u);` | DIFFERENT (ADAPTED): world_time_valid term NOT copied; port timeOk (samp_net_ios.cpp:1528,1534) keeps gating, equivalence NOT shown. libsamp hour/minute are uint8, port unsigned: widths DIFFERENT |
| 35618 | `return hour < 24u && minute < 60u;` | inside the 35647 port line | SAME condition text |
| 35650-35655 | comment | none | SKIPPED (comment) |
| 35656 | `if (time_valid) {` | `if (time_valid) { ... }` | DIFFERENT (ADAPTED): one line |
| 35657 | `write_game_u8(SAMP_ADDR_WORLD_HOUR, g_runtime.raknet_world_hour);` | `CClock::SetGameClock((uint8)hour, (uint8)minute, 0);` | DIFFERENT (ADAPTED): Clock.cpp:44-56, sets hours, minutes, also seconds=0, last tick time, Normalise. 35657 and 35658 share this one call |
| 35658 | `write_game_u8(SAMP_ADDR_WORLD_MINUTE, g_runtime.raknet_world_minute);` | same call as 35657 | DIFFERENT (ADAPTED) |
| 35660 | `*(volatile DWORD *)(uintptr_t)SAMP_ADDR_WEATHER_A = weather_value;` | `CWeather::OldWeatherType = (Int16)weather_value;` | DIFFERENT (ADAPTED): weather.h:87, width 32 -> 16; A=Old mapping NOT CHECKED |
| 35661 | `*(volatile DWORD *)(uintptr_t)SAMP_ADDR_WEATHER_B = weather_value;` | `CWeather::NewWeatherType = (Int16)weather_value;` | DIFFERENT (ADAPTED): weather.h:88; same value as A so order cannot matter |
| 35662 | `apply_network_clock_compat();` | none | SKIPPED (user chose A, 2026-12-14): patch_copy of x86 code (35621-35643). HUD clock state is covered by the port's PORT-ONLY clock block. The time-passing switch (35625, 35632) is NOT covered. |
| 35664-35669 | log once | none | SKIPPED: port has its own weather_apply/time_apply crumbs |

Order: libsamp writes time, then weather. Port code puts weather first (writes sit inside the existing else of the id>=WEATHER_LAST reject), then time. DIFFERENT (rule 10).
Placement: both blocks sit beside the existing port latches, which still run (ForceWeatherNow sets ForcedWeatherType, which libsamp does not).

PORT-ONLY, untouched: id>=WEATHER_LAST reject, change latch g_twE*, ForceWeatherNow/ForcedWeatherType, crumbs, clock HUD block. Removal is its own patch.
NOT CHECKED: 0xC81320/0xC8131C = Old/New; weather.cpp:482-494 override with Forced; SetGameClock ms reset every tick (libsamp calls every bridge tick, so the clock holds at the server minute even when the clock is on); compile; runtime.
