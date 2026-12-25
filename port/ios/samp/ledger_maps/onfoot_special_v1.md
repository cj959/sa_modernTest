# MAP: PORT-ONLY ONFOOT_SPECIAL_V1

sa_modernTest fdb81e6fb, libsamp ba17472. Status: PORT-ONLY (awaiting test).

libsamp 45717-45719 sends jetpack or none only. libsamp 18474-18481 reads 11 and 10 for remote players.

| port source | implementation | purpose | verification |
|---|---|---|---|
| TaskAnims.h:445 TASK_SIMPLE_HANDS_UP | FindTaskByType -> 10 | others see hands up | code read |
| TaskBasic.h:1293 TASK_COMPLEX_USE_MOBILE_PHONE | FindTaskByType -> 11 | others see the phone | code read |
| samp_net_ios.cpp special_action | jetpack, then 10/11, then duck | one field | code read |
| open.mp fd3baca player_pool.hpp:733 | server stores the byte as the player's action | GetPlayerSpecialAction | code read |

NOT CHECKED: iOS build; in game; how a stock client draws it.
