# WTLS2_DIAG_V1 (crumb only, user request 2026-12-13)

Libsamp ba17472. Nothing is copied from libsamp and no ledger row exists for it, so no ledger patch ships and no status changes.

Added: one crumb line in samp_net_ios.cpp right after the samp_raknet_client_drain_packets_autojoin call. While not connected, it logs `net pre-connect last_packet_id=<n>` whenever the drain returned a packet. The port discarded `last` before (samp_net_ios.cpp:2855).

Read from the trace samp_net_trace.log (s2.gta-mp.cz -> 178.32.234.16:7777, 34 s): connect_mode=4 (REQUESTED_CONNECTION, RakPeer.h:516 at Knogle/RakNet ff0c97a), packets_sent=2, packets_recv=2, acks_sent=1, acks_recv=0, messages_sent=1/0/0/0, connected=0, unchanged for 33 s. No auth-key, ClientJoin or packet-state line.

Reading the new crumb: 12 = ID_AUTH_KEY (runtime_bridge.c:32227), 24/25/26 = open connection request/reply/cookie, 28 = RSA key mismatch, 29 = attempt failed (runtime_bridge.c:32224-32240 names).
Not checked: runtime, what the 2 received datagrams were, whether the stock auth table answers the server's challenge.
