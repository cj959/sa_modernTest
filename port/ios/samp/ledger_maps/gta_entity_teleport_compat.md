# MAP: gta_entity_teleport_compat (libsamp 40633-40679, ba17472)

TELEPORT_V1. Awaiting test. Line numbers are after the patch.

| libsamp line | port SampGame.inc / status |
|---|---|
| 40633-40638 | 2641-2648: function head and locals |
| 40639, 40659 | DIFFERENT: x86 gate; port is ARM and calls the method |
| 40640-40641, 40649, 40651-40654, 40657 | SKIPPED: vtable read and pointer checks; virtual call used |
| 40642, 40648 | 2648-2649: model index (0x22 = offset 34) |
| 40644-40646 | SKIPPED: Windows address range check |
| 40650 | 2650: train model exclusion (vtable pointer test SKIPPED) |
| 40655-40656 | 2652-2653: SAME by reading: Teleport(pos, false) is vtable 14 (Entity.h:228), CPed::Teleport Ped.cpp:4329 |
| 40666 (39667-39672) | 2655-2657: matrix position and zero speed; readability checks SKIPPED |
| 40667-40677 (39862-39887) | 2658-2674: mismatch test and trace (trace goes to SampCrumb) |
| 40678-40679 | 2675-2676: return |

| caller | port |
|---|---|
| 45977 | :2795 |
| 46483 spawn, 46621 server pos, 46712 class select | :2865 (shared path; caller gates belong to row 45765; 46483 uses target_z, port z from queued spawn position: NOT CHECKED here) |
| 36663, 36740, 40690 | NOT CHECKED (own rows) |
