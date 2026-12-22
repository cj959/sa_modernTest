# MAP: gta_remove_building_pool_compat / _event_compat (libsamp ba17472, runtime_bridge.c:39708-39774)
| libsamp | port |
|---|---|
| 39717-39729 pool address and readability checks | SKIPPED: Windows memory; the engine pool is passed by reference |
| 39731-39739 slot loop, free slot skip | GetSize/GetSlot (ADAPTED) |
| 39740-39741 skip if +0x2F set | DIFFERENT: skips only area code 1, so map entries with another area code are still removed |
| 39742-39746 model and radius test | same order, engine accessors |
| 39749-39758 lower Z by 2000, set +0x2F | SetPosition, SetAreaCode(1) (ADAPTED); patch_copy guards SKIPPED |
| 39767-39773 three pools | building, dummy, object pools |
| 39770-39772 hard caps and strides | SKIPPED: Windows layout |
