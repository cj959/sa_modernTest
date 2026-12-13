# MAP: vehicle_compat_local_passenger_seat (libsamp runtime_bridge.c:44823-44849, ba17472211ee60b211d5b564f8150a0e80367177)

Port repo head when written: c8975265a36f07adac1d9d309442b45ee1ec3724.
Port has no standalone function. The logic is inline in SampLocalSend, SampGame.inc:1546-1549 (driver branch test :1520, else branch :1544).
Callers in libsamp: 45021 (local_passenger_transition_compat, row TODO), 45071 (send_passenger_sync_compat, MAP stored).
Helpers opened: vehicle_compat_read_u32 9624-9631, vehicle_compat_is_local_driver 11100-11108, memory_is_readable_compat (not opened, SKIPPED below).
Constants: SAMP_VEHICLE_OFFSET_DRIVER 1120u (558), SAMP_VEHICLE_OFFSET_PASSENGERS 1124u (559), SAMP_VEHICLE_PASSENGER_COUNT 8u (560).
Patch: NONE. Every difference below needs a restructure (rule 10) or an unshown gate (rule 4); nothing copied.
PORT-ONLY: none found in these lines.
INFERRED / TODO_VERIFY marks: none in 44823-44849.

| libsamp line | statement | port / status |
|---|---|---|
| 44823 | `static int vehicle_compat_local_passenger_seat(uintptr_t vehicle, uintptr_t ped,` | DIFFERENT: no standalone function; inline in SampLocalSend SampGame.inc:1546-1549 with `cv` and `me` |
| 44824 | `uint8_t *seat_id) {` | syntax (continuation), no code row |
| 44825 | `uint32_t occupant32 = 0u;` | MISSING: port compares `cv->pPassengers[k]` directly (:1548), no 32-bit copy |
| 44826 | `uint32_t i = 0u;` | -> :1547 `int k = 0` DIFFERENT: int, name `k` |
| 44828 | `if (seat_id != NULL) {` | MISSING: port has no out-pointer, result is local `seat` (:1546) |
| 44829 | `*seat_id = 0u;` | -> :1546 `int seat = 0;` init value same, DIFFERENT type (int vs uint8_t) |
| 44830 | `}` | syntax, no code row |
| 44831 | `if (vehicle < 0x10000u \|\| ped < 0x10000u \|\|` | MISSING: no pointer range test; `cv` and `me` come from the caller, validity equivalence NOT SHOWN, left uncopied |
| 44832 | `vehicle_compat_is_local_driver(vehicle, ped)) {` | DIFFERENT: libsamp 11100-11108 reads vehicle+1120 via read_u32 (readable check 9626) and returns driver == ped. Port: else branch of `cv->pDriver == me` (:1520 / :1544). pDriver is at 0x460 = 1120 (Vehicle.h:353), same offset by reading. Read-failure arm: is_local_driver returns 0 (11105), so libsamp treats the ped as not driver and goes on to the scan; port has no read check, no port line |
| 44833 | `return 0;` | DIFFERENT: port path when `cv->pDriver == me` takes the driver branch (:1520-1543) and never reaches the scan; no explicit return |
| 44834 | `}` | syntax, no code row |
| 44835 | `for (i = 0u; i < SAMP_VEHICLE_PASSENGER_COUNT; ++i) {` | -> :1547 `for (int k = 0; k < MAX_PASSENGERS; k++)`: bound 8 = 8 (Vehicle.h:139), same by reading; index type DIFFERENT |
| 44836 | `if (!vehicle_compat_read_u32(` | SKIPPED: readability check of vehicle+offset (memory_is_readable_compat 9626, not opened); port reads the struct field directly |
| 44837 | `vehicle, SAMP_VEHICLE_OFFSET_PASSENGERS + (i * 4u),` | DIFFERENT: libsamp offset 1124 + i*4. Port `pPassengers[k]` at 0x464 = 1124 (Vehicle.h:354). Stride NOT CHECKED: libsamp 4-byte slots, port `CPed *` size is the build's pointer size (not verified for the iOS target) |
| 44838 | `&occupant32)) {` | see 44836 |
| 44839 | `return 0;` | SKIPPED with 44836 (read-failure arm) |
| 44840 | `}` | syntax, no code row |
| 44841 | `if ((uintptr_t)occupant32 == ped) {` | -> :1548 `if (cv->pPassengers[k] == me)` same compare |
| 44842 | `if (seat_id != NULL) {` | MISSING: see 44828 |
| 44843 | `*seat_id = (uint8_t)(i + 1u);` | -> :1548 `seat = k + 1;` value same (1..8), type DIFFERENT |
| 44844 | `}` | syntax, no code row |
| 44845 | `return 1;` | DIFFERENT: port `break;` (:1548), then `if (seat > 0)` (:1549) is the result test |
| 44846 | `}` | syntax, no code row |
| 44847 | `}` | syntax, no code row |
| 44848 | `return 0;` | DIFFERENT: port leaves `seat` at 0, `if (seat > 0)` false (:1549) |
| 44849 | `}` | syntax, no code row |

Result: no row is SAME. Open: 44831 range test, 44832-44833 driver test and read failure, 44836-44839 readability SKIPPED, 44837 slot stride NOT CHECKED.
