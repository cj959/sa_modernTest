# AUTH_TABLE_RESA_V1 (PORT-ONLY fallback, user go 2026-12-13, "no openmp")

libsamp ba17472, sa_modernTest ba8de3f2a, Knogle/RakNet ede35da, NarutoUA/resamp-raknet 8f53c6b. No ledger row (none exists for find_auth_response / send_auth_key_response). Effect unknown until tested.

## Why
libsamp raknet_client_adapter.cpp:7883-7893 find_auth_response returns only `samp_raknet_knogle_auth_response(challenge)` (built from Knogle SAMPRakNet.cpp, 256 entries). Challenge 375D2D865162471B is absent there (grep this session). send_auth_key_response :7918-7920 then returns 0 and no response is sent. Evidence: wtls2_diag_v1/v2 (packet id 12 received, no `auth-key challenge=` trace). open.mp re-check skipped by the user's decision.

## MAP
| libsamp | port |
|---|---|
| raknet_client_adapter.cpp:7892 `return samp_raknet_knogle_auth_response(challenge);` | UNCHANGED. CI adds one line before it: `if (samp_raknet_knogle_auth_response(challenge) == nullptr) return samp_resa_auth_response(challenge);` (PORT-ONLY, generated into the adapter by the CI step) |
| CMakeLists.txt:74-78 loop `for (const auto &entry : kSampKnogleAuthTable) { if (entry.send != nullptr && std::strcmp(entry.send, challenge) == 0) { return entry.recv; } }` | auth_table_resa.inc, last line, same shape over kSampResaAuthTable |
| (no libsamp equivalent) 256 table entries | auth_table_resa.inc, copied by script from resamp-raknet SAMP/authtable.h:5-260 |

## Files
- port/ios/samp/auth_table_resa.inc (new, 260 code lines, all tagged)
- .github/workflows/ios-bundle.yml and ios-spike.yml: 9 python lines each after `print("auth-key crumb patched")`, all tagged

## Checked
Patcher applied to copies of both workflows (YAML parses, second run reports already applied). The CI snippet was run on a copy of libsamp's adapter: 0 libsamp lines removed, challenge 375D2D865162471B returns D6AB445E4B04039877CB996A0B02256E6AAF5DE0, an unknown challenge returns null, the table block compiles with g++ -Wall -Wextra. Tag check: inc added 260 cited 260, workflow added 9 cited 9, untagged none.

## NOT CHECKED
- Which table matches the target server build. ReSA and Knogle tables share zero entries.
- Full adapter compile and runtime.
- The ghp.py calling convention (patcher takes the target path as argv[1]).
- Whether the response is accepted by the server (effect unknown until tested).
- Tag wording `ENGINE:n/a` is not an engine reference. It was listed in the notice.
