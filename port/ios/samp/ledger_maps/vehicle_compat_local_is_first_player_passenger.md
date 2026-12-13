# MAP: vehicle_compat_local_is_first_player_passenger (libsamp runtime_bridge.c:44880-44910, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: c71a876d37573b1d49d4ff326c130a5703b9f553.
Port counterpart: SampUnoccupied, SampGame.inc:1415-1431 (separate function, also builds and sends the unoccupied packet; the seat scan is :1419-1431). Caller SampGame.inc:1554, reached from the not-driver branch (:1544-1555).
Callers in libsamp: 45186 (send_unoccupied_sync_compat, row 45167, MAP stored).
Helpers opened: vehicle_compat_read_u32 9624-9631, vehicle_compat_is_local_driver 11100-11108, ped_is_network_player_compat 44851-44878 (own MAP, none SAME).
Constants: SAMP_VEHICLE_OFFSET_DRIVER 1120u (558), SAMP_VEHICLE_OFFSET_PASSENGERS 1124u (559), SAMP_VEHICLE_PASSENGER_COUNT 8u (560).
Patch: NONE. Every difference is a gate, a SKIPPED readability check, or needs a restructure (rules 4, 10).
PORT-ONLY: `if (!o) continue;` (:1423), same effect as libsamp 44898 returning 0 for occupant < 0x10000 (ped_is_network_player_compat 44856).
INFERRED / TODO_VERIFY marks: none in 44880-44910.

| libsamp line | statement | port / status |
|---|---|---|
| 44880 | `static int vehicle_compat_local_is_first_player_passenger(` | DIFFERENT: port SampUnoccupied(CPed *me, CVehicle *v, int vid) :1415, void, also does the send; no standalone seat function |
| 44881 | `uintptr_t vehicle, uintptr_t ped, uint8_t *seat_id) {` | -> :1415 `me`, `v`; no out-pointer, result is local `seat` (:1419) |
| 44882 | `uint32_t occupant32 = 0u;` | MISSING: port holds `CPed *o` (:1422), no 32-bit copy |
| 44883 | `uint32_t i = 0u;` | -> :1420 `int i = 0` DIFFERENT: int |
| 44885 | `if (seat_id != NULL) {` | MISSING: no out-pointer |
| 44886 | `*seat_id = 0u;` | -> :1419 `int seat = 0;` init same, type DIFFERENT |
| 44887 | `}` | syntax, no code row |
| 44888 | `if (vehicle < 0x10000u \|\| vehicle >= 0x80000000u \|\|` | MISSING: no pointer range test; `v` comes from the caller, equivalence NOT SHOWN, left uncopied |
| 44889 | `ped < 0x10000u \|\| vehicle_compat_is_local_driver(vehicle, ped)) {` | DIFFERENT: ped range test MISSING. Driver test: libsamp 11100-11108 is true only when vehicle+1120 == ped. Port :1417 `v->pDriver != NULL` returns for ANY driver (that arm is libsamp 45190-45192 `driver32 != 0u` in the caller, own MAP). Local-driver case never reaches the port function (driver branch :1520). pDriver 0x460 = 1120 (Vehicle.h:353) |
| 44890 | `return 0;` | -> :1417 `return;` (void, only for the pDriver arm) |
| 44891 | `}` | syntax, no code row |
| 44892 | `for (i = 0u; i < SAMP_VEHICLE_PASSENGER_COUNT; ++i) {` | -> :1420 `for (int i = 0; i < 8; i++)` bound 8 = SAMP_VEHICLE_PASSENGER_COUNT (560), same by reading; literal 8 |
| 44893 | `if (!vehicle_compat_read_u32(` | SKIPPED: readability check (memory_is_readable_compat 11878-11895); port reads `v->pPassengers[i]` (:1422) directly |
| 44894 | `vehicle, SAMP_VEHICLE_OFFSET_PASSENGERS + (i * 4u),` | -> :1422 `v->pPassengers[i]`: offset 0x464 = 1124 (Vehicle.h:354) same; stride 4 vs port pointer size NOT CHECKED |
| 44895 | `&occupant32)) {` | see 44893 |
| 44896 | `return 0;` | SKIPPED with 44893 (read-failure arm) |
| 44897 | `}` | syntax, no code row |
| 44898 | `if (!ped_is_network_player_compat((uintptr_t)occupant32, ped)) {` | -> :1423-1427 DIFFERENT: null skip :1423 (PORT-ONLY), net test :1424-1426, `if (!net) continue;` :1427; test internals per ped_is_network_player_compat MAP (gates DIFFERENT, range test MISSING) |
| 44899 | `continue;` | -> :1427 `continue;` |
| 44900 | `}` | syntax, no code row |
| 44901 | `if ((uintptr_t)occupant32 == ped) {` | -> :1428 `if (o == me)` same compare |
| 44902 | `if (seat_id != NULL) {` | MISSING: no out-pointer |
| 44903 | `*seat_id = (uint8_t)(i + 1u);` | -> :1428 `seat = i + 1;` value same (1..8), type DIFFERENT |
| 44904 | `}` | syntax, no code row |
| 44905 | `return 1;` | -> :1429 `break;`, then :1431 `if (!seat) return;` DIFFERENT shape, same outcome by reading |
| 44906 | `}` | syntax, no code row |
| 44907 | `return 0;` | -> :1429 `break;` with `seat` still 0, then :1431 `return;`, same outcome by reading |
| 44908 | `}` | syntax, no code row |
| 44909 | `return 0;` | -> loop ends with `seat` 0, :1431 `return;`, same outcome by reading |
| 44910 | `}` | syntax, no code row |

Result: no row is SAME. Open: 44888-44889 range tests MISSING, driver test DIFFERENT (any driver in port vs local driver here), 44893-44896 readability SKIPPED, 44894 stride NOT CHECKED, 44898 net test DIFFERENT (see its MAP).
