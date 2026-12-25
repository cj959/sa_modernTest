# HANDOFF
- Base: sa_modernTest b2bec9b5f; libsamp ba17472.
- Feature: GYRO_V1 (PORT-ONLY, user ordered). Patch: gyro_v1.patch.
- Done: code, ledger entry, ledger_maps/gyro_v1.md.
- Verified: patch applies to base; hook script's Camera.cpp edits apply.
- Not done: iOS build, device test.
- Run 7 (02d35668c) failed: VEHICLE_TYPE_AUTOMOBILE undeclared. Fix: gyro_v2.patch (not yet built).
- Next: build, test on device; then resume ORDER OF WORK.
