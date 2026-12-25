# HANDOFF
- Feature: TPAD_V1 (PORT-ONLY, user ordered), replaces GYRO_V1. Patch: tpad_v1.patch.
- libsamp ba17472.
- Not done: iOS build, device test.
- FAIR_V1 (fair_v1.patch): NO_TEAM damage, driver drive-by weapon and fire key. Not built.
- Next: build, test on device; then resume ORDER OF WORK.

## DRVAIM_V1 (drvaim_v1.patch), base fb27d8a7, libsamp ba17472
- Feature: lone remote driver's drive-by can auto-aim at the local player. Replaces the unapplied HITME_V1; do not apply that one.
- Files: SampGame.inc, tools/ios/samp_main_hooks.py, LIBSAMP_LEDGER.md (row 16712), ledger_maps/drvaim_v1.md, HANDOFF.md.
- Checked: hook script runs on a copy of the base; patch applies to the base. Not built, not run on device.
- Next: build; test side shots from car and bike, forward shots from bike; look for `remote driver shoot`, `drvaim:`, `taken:`.
