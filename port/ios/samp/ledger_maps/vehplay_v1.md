# VEHPLAY_V1: remote driven vehicle playback

PORT-ONLY, user ordered. libsamp ba17472 applies each packet position with no prediction. Base 396bec20.

## Causes, isolated by removing one ingredient at a time from a kinematic model of the old code (30 fps)
| cause | old code | effect in model |
|---|---|---|
| target rebuilt at each packet arrival | pos + speed * lead, packet age unused | straight, 250 ms + 120 ms jitter: velocity noise 3.01 to 1.32 m/s, largest step 0.44 to 0.08 m without jitter |
| vertical speed noise times lead crosses the 0.5 m SNAP_Z gate | VEHSMOOTH_V1 moves 25% of the error at once | hills, 250 ms stable: 19 blends, largest step 0.21 m; 0.07 m and 0 blends without the noise |
| straight-line extrapolation of a turning car, heading not extrapolated | error grows with lead | turns position error 0.58 m at 30 ms, 2.08 m at 250 ms |

Ping estimate changes (every 2 s) had a small effect.

## Map
| port source | implementation | purpose |
|---|---|---|
| samp_net_ios.cpp v.at | samp_ios_veh_age | arrival time of the packet |
| SampGame.inc apply step | samp_vp_packet | send interval from distance / speed, filtered offset, lead slew 0.1 s/s, turn rate, filtered vz |
| SampGame.inc per frame | samp_vp_target, samp_vp_reconcile | bounded arc extrapolation (0.75 s), heading, correction 0.05/tick velocity + 0.05/tick x,y |
| VEHSMOOTH_V1 bounds | samp_vp_reconcile | snap only past 8 m + 10 * speed, or 3 m vertical |

## Verified
Host test only. Not built for iOS, not run on device. Model has no tyres, suspension or collision; motorcycles and trailers not modelled.
