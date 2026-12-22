# MAP: vehicle_compat_apply_unoccupied_sync (libsamp ba17472, runtime_bridge.c:20021-20262)
| libsamp | port |
|---|---|
| 20043-20063 event, local player, owner, vehicle id checks | samp_net_ios.cpp drain (ADAPTED: g_rp active) |
| 20071 unoccupied_owner_id | SKIPPED: port has no authority array |
| 20072-20091 axes, position, speed ranges | samp_net_ios.cpp drain, same order and constants |
| 20092-20100 slot and GTA pool lookup, defer | pending flag until g_sampVeh exists (ADAPTED) |
| 20105-20145 driver enter/exit transition block | SKIPPED: ped +0x598 field not identified; port does not apply while the local player drives |
| 20146-20161 tractor check | m_pTowingVehicle (ADAPTED) |
| 20162-20193 position delta, 0.1 noop | same |
| 20196 write axes | matrix right and forward (ADAPTED) |
| 20199-20214 snap 8/8/3 else 0.06 correction | same |
| 20221 remote_unoccupied flag | SKIPPED: nothing in the port reads it |
| 20223-20226 turn speed, RW frame | same (ADAPTED) |
| 20227-20233 slot pos and rotation | samp_net_ios.cpp drain |
