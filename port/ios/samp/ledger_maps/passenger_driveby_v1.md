# passenger drive-by (DRIVEBY_V1), PORT-ONLY, libsamp has no code for it

Repos: libsamp ba17472211ee60b211d5b564f8150a0e80367177 (45092-45098 comment states drive-by bit 6 is not implemented; NOT re-read this session), sa_modernTest 580ad0d530ee8c079e94eaee05f7df66822fd990, open.mp 2b4a69dd606dc2f93e98b0f1ffe8801cc01633f5, open.mp-sdk 08cc69a32d96c0eb8fe063d26c78259e54ca853f.
Approved by the user: H toggles drive-by on and off; coop camera gate replaced by H; off path MakeAbortable; wire bit from the running task (no flag variable).

## Wire (open.mp)
- Shared/NetCode/vehicle.hpp:496 `bs.readUINT16(DriveBySeatAdditionalKeyWeapon);` (packet 211)
- open.mp-sdk include/Server/Components/Vehicles/vehicles.hpp:179-181 `uint8_t SeatID : 6; uint8_t DriveBy : 1; uint8_t Cuffed : 1;`
- Server/Components/Vehicles/vehicle.cpp:412 `data->setInDriveByMode(passengerSync.DriveBy);`

## MAP (port lines are in the patched files)
| source | statement | port |
|---|---|---|
| script10.cpp:896 | `CTask *pCurrent = pPed->GetPedIntelligence()->GetTaskPrimary();` | SampGame.inc dbCur (PORT-ONLY) |
| script10.cpp:897 | `if (pCurrent && pCurrent->GetTaskType() == CTaskTypes::TASK_SIMPLE_GANG_DRIVEBY)` | SampGame.inc dbOn (PORT-ONLY) |
| TaskCar.cpp:3196 | `pPed->m_WeaponSlots[WEAPONSLOT_TYPE_SMG].m_eWeaponType != WEAPONTYPE_UNARMED &&` | same, pPed -> me |
| TaskCar.cpp:3197 | `...m_nAmmoTotal > 0 && m_pTargetVehicle->CanPedLeanOut(pPed) &&` | same, m_pTargetVehicle -> cv, pPed -> me |
| TaskCar.cpp:3195 | `pPed->IsPlayer() && CGameLogic::IsCoopGameGoingOn() &&` | DIFFERENT: not copied (local player only; coop not in port) |
| TaskCar.cpp:3198 | `TheCamera.Cams[TheCamera.ActiveCam].Mode == CCam::MODE_TWOPLAYER_IN_CAR_AND_SHOOTING` | DIFFERENT (ADAPTED): replaced by GroupControlBackJustDown() |
| TaskCar.cpp:3200-3202 | `bool bRhsSeat = true; if (m_pTargetVehicle->pPassengers[1] == pPed) bRhsSeat = false;` | same, renamed vehicle/ped |
| TaskCar.cpp:3203-3204 | `new CTaskSimpleGangDriveBy(NULL, NULL, CAR_DRIVE_GANG_DRIVEBY_ABORT_RANGE, CAR_DRIVE_GANG_DRIVEBY_FREQUENCY, DRIVEBY_AI_ALL_DIRN, bRhsSeat)` | same |
| TaskCar.cpp:3205-3206 | `CEventScriptCommand eventScriptCommand(TASK_PRIORITY_PRIMARY, pTask, false); ...AddEvent(eventScriptCommand, false);` | same |
| TaskAttack.cpp:5715 | `MakeAbortable(CPed*, iPriority, pEvent)` | called with ABORT_PRIORITY_URGENT, NULL on H when running (PORT-ONLY off path) |
| vehicle.cpp:412 | DriveBy bit | samp_net_ios.cpp seat_flags `\| (driveby << 6)` |

## NOT CHECKED
- compile and runtime; ghp.py calling convention for the patchers
- camera mode MODE_AIMWEAPON_FROMCAR set by PlayerTarget (TaskAttack.cpp:6120-6180) while a passenger; aim, fire, shot registration on the server
- whether the port keeps an SMG selected in the car (Ped.cpp:3305-3345 needs bCanDoDriveBy); ProcessPed returns at once for a non instant-hit weapon (TaskAttack.cpp:5751-5753)
- adapter packing of seat_flags and additional_key_weapon into the uint16
- bit 6 may stay set for one send after MakeAbortable (task leaves GetTaskPrimary next frame)
- H still also sends key H via samp_ios_ui_cmd(10) (HYKEY_V1, unchanged)
- remote drive-by display NOT FOUND (libsamp sets 0, 19479)

## Test 1 (samp_crumb.log, 726 lines, 14-29 s): H did nothing
- passenger sync started at 20607 ms, window at 25057 ms shows passenger=10: the passenger block ran.
- no "key H requested" (SampGame.inc:3149) and no "key H sending" (samp_net_ios.cpp:2610) line in the whole log. "pad control mask 0" from 10310 ms, so DisablePlayerControls was not the cause.

## Cause found by reading (option B, user approved): H is not mapped while seated
- TaskCarAccessories.cpp:1589 (CTaskSimpleCarSetPedInAsPassenger::ProcessPed) and :1679 (AsDriver) both SetPedState(PED_DRIVING).
- ControllerConfig.cpp AffectControllerStateOn_ButtonDown (~817-828): PED_DRIVING -> PlayerDriving -> ..._Driving (843-1012) instead of ..._FirstAndThirdPersonOnly (1013-1150).
- GROUP_CONTROL_BWD appears at ControllerConfig.cpp:1086 only (inside FirstAndThirdPersonOnly), 0 matches in 843-1012.
- Patch: copy of ControllerConfig.cpp:1086-1097 into the Driving function after the VEHICLE_RADIO_STATION_DOWN lines (920-921). 12 added lines, all tagged PORT-ONLY DRIVEBY_V1.

## NOT CHECKED (option B)
- DPadDown in a vehicle is also the radio's previous-station input (ControllerConfig.cpp:920-921 sets DPadDown; Pad.cpp:1078 LastStationJustUp uses DPadDownJustUp at :1083): expect H to also change the radio station for driver and passenger.
- H in a vehicle now also fires "key H requested" (SampGame.inc:3149); g_keyH is only read by the on-foot send (samp_net_ios.cpp:2611), so no new packet.
- all earlier NOT CHECKED items (SMG ammo, camera, weapon retention, ProcessPed, server receipt, adapter packing).
