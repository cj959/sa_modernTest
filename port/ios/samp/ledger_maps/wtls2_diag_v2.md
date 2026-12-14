# WTLS2_DIAG_V2 (crumb only, user request 2026-12-13)

Libsamp ba17472. Copies nothing, no ledger row, no status change.

Evidence (samp_crumb.log run 303-5eaa50a08, samp_net_trace_1.log): `net pre-connect last_packet_id=12` at 583 ms = ID_AUTH_KEY received (runtime_bridge.c:32227); no `auth-key challenge=... sent=` line in the trace, so send_auth_key_response (raknet_client_adapter.cpp:7895) returned 0 before its trace; `last_packet_id=29` at 10352 ms = ID_CONNECTION_ATTEMPT_FAILED (runtime_bridge.c:32224-32240 names). Transport stats stay at connect_mode=4 (REQUESTED_CONNECTION) with connected=0 throughout.

Added: the CI step in ios-bundle.yml and ios-spike.yml that already patches raknet_client_adapter.cpp gets one more replace: a crumb at the top of send_auth_key_response writing `auth-key rx pkt_len=<n> hex=<first 48 bytes>`. Nothing else in the function changes.
Not checked: which of the four early returns fires (:7895-7925), compile of the adapter, runtime, whether the challenge is in the table.
