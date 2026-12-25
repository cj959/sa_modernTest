# MAP: PORT-ONLY ANIMFLAGS_V1

sa_modernTest cbc7136e, libsamp ba17472. Status: PORT-ONLY (awaiting test).

libsamp 45728-45731 sends the GTA association flags (41995-42000, 45730).

Real client values: Mobinbaratian13/SA-MP-Server-Shadow-Edit, npcmodes/recordings/shotrun.rec, 951 on-foot records, all with non-zero anim id:
0x8002 661, 0x8004 154, 0x8008 136. Records with id 0 (animtest1.rec, animtest2.rec) have flags 0.

| port source | implementation | purpose | verification |
|---|---|---|---|
| samp_net_ios.cpp special packet block, o.animation_flags | id ? 0x8004 : 0 | wire value in the range a real client sends | recording bytes read |
| samp_net_ios.cpp onfoot_anim crumb | prints the sent value | log shows the wire value | code read |

The low byte changes over a session (8, then 4, then 2 after sprint). 0x8004 is one fixed choice; the rule behind the changes is NOT CHECKED.
NOT CHECKED: iOS build; in game; how a stock client draws it; server scripts; how the recording was made.
