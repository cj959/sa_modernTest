# STICKGATE_V1 (PORT-ONLY)

| port source | implementation | purpose | verification |
|---|---|---|---|
| SampGame.inc SampSurfAllowed | SampSurf gates as one predicate (id > 0, occupied, < 5 m; libsamp runtime_bridge.c:45612-45633) | pin and packet share one test | host harness |
| SampGame.inc SampStick | gate at capture and while pinned; record g_sampPinVeh | no pinned movement without a surf packet | host harness |
| SampGame.inc SampSurf | while pinned use g_sampPinVeh, not m_pGroundPhysical | ground loss no longer sends 65535 while pinned | host harness |

Difference: a player 5 m or more from the vehicle centre is no longer pinned.

Harness after patch (10 frames, vehicle moving 1 unit per frame):

```
control: normal        moved= 10.0 pinned=1 surf=5  frames_pinned_without_surf=0
driver left            moved=  0.0 pinned=0 surf=-1  frames_pinned_without_surf=0
vehicle id 0           moved=  0.0 pinned=0 surf=-1  frames_pinned_without_surf=0
offset over 5 m        moved=  8.0 pinned=1 surf=5  frames_pinned_without_surf=0
ground pointer lost    moved= 10.0 pinned=1 surf=5  frames_pinned_without_surf=0
total bad frames=0
```
