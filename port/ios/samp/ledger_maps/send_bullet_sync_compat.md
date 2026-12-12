# MAP: send_bullet_sync_compat (libsamp 43486-43635, ba17472)

SKIPPED. Port head when written: 2c97586. Nothing here is SAME.

| libsamp line | port / status |
|---|---|
| 43514-43516 | returns when libsamp's impact hook is installed. Port injects a hook into CWeapon::DoBulletImpact (tools/ios/samp_main_hooks.py, run by ios-spike.yml:349 and ios-bundle.yml:351; the script aborts if the anchor is missing) |
| 43518-43634 | SKIPPED: only reached when the hook install fails. Real path: see bullet_impact_hook_callback_compat.md |
