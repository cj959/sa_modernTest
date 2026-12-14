# VEHDMG_V1 (PORT-ONLY, open.mp wire format, user chose B on 2026-12-13)

Libsamp ba17472, open.mp 2b4a69dd606dc2f93e98b0f1ffe8801cc01633f5. Ledger row: 43873 (note only, status stays TODO).

| source | port line | status |
|---|---|---|
| libsamp: no sender for RPC 106 (grep of raknet_client_adapter.h/.cpp: none) | samp_net_ios.cpp samp_ios_report_veh_damage | PORT-ONLY |
| open.mp Shared/NetCode/vehicle.hpp:278-303 SetVehicleDamageStatus: UINT16 vehicle, UINT32 panels, UINT32 doors, UINT8 lights, UINT8 tyres (read order :289-292) | five bs.Write lines, tagged // OMP:vehicle.hpp:287-292 | OMP |
| open.mp vehicles_impl.hpp PlayerUpdateVehicleDamageStatus::onReceive: accepted only from the vehicle's driver, applied to the sender's current vehicle | SampGame.inc: report only while v->pDriver == me | PORT-ONLY |
| engine mapping inverse of SampVehTyres/SampVehDamage (SampGame.inc:702-723) | SampGame.inc: panels = m_Panels, doors = four bytes of m_Door, lights = m_Lights, tyre bit k = wheel[3-k] burst (bike wheel[1-k]) | PORT-ONLY |
| send timing | on first frame as driver and on every change of the four values | PORT-ONLY |

Not checked: RakNet priority/reliability (copied from INTRPT_V1: HIGH_PRIORITY, RELIABLE_ORDERED, channel 0), echo loops with server-set damage, bikes' panel/door (sent as 0), tyre bit for MISSING wheels (only BURST counted), runtime.
This does not make tires on OTHER players' vehicles pop on your screen: in stock design the driver's own client reports them.
