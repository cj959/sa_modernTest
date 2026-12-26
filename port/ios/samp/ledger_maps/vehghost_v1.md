# VEHGHOST_V1 MAP (base 4451c1c7, libsamp ba17472)

## A. Ghost vehicle (PORT-ONLY)
| port source | change | purpose | verification |
|---|---|---|---|
| TaskCarAccessories.cpp CTaskSimpleCarSetPedOut::ProcessPed clears bInVehicle, not m_pMyVehicle | SampVehicles remove guard adds bInVehicle | server remove/replace applies to the last used vehicle when on foot | source read; not built |
| Entity.cpp ~CEntity calls ResolveReferences; m_pMyVehicle is REGREF'd | none | delete nulls the player's pointer | source read |

libsamp 10832-10834 calls vehicle_compat_destroy_slot on DESTROY with no last-vehicle exception.

## B. SET_HEALTH (COPY, adapted)
| libsamp | statement | port | status |
|---|---|---|---|
| 10190 | `vehicle_compat_write_float(vehicle, SAMP_VEHICLE_OFFSET_HEALTH, health)` | SampGame.inc hdirty line | DIFFERENT (health also checked against `on && v`, applied from the event latch) |
| 10837-10838 | `vehicle_compat_set_health(event->vehicle_id, event->seq, event->health);` | samp_net_ios.cpp SET_HEALTH branch | DIFFERENT (latch, not direct write) |

Removed: `v.dirty = 1` in SET_HEALTH. It ran SetPosition(last pos), SetHeading(spawn/old rot) and zeroed speed.
