# Steps to a bona fide Bugworld connector for muse.ai users

Draft outline, 2026-12-16. Pre-foundation. Specification v2.2 hard-lock 2026-12-22.

## Where we are
- Two-instance Bugworld running on Muse's Linux VM: /home/hatch/bugworld_project_0 (5005/5026) and nested bugworld_project_1 (5105/5126), health ok.
- Draft2 initialize/delete shell scripts, v2.2 spec, transition table pushed to branch initialize-ipo-regime-v2-2-draft on bugworld2026/bughub (commit 0cd10cd).
- Rust wrapper adaptation + Linux executable, and PowerShell ports, in progress; Windows test from 2026-12-20.

## Steps
1. **Lock the specification (22 Dec 2026).** v2.2 correct and hard-locked: fork, ports/SPAS/DBPA/cells, transition table to microseconds, GUID secrecy, node types, PTS, questions, open questions resolved or explicitly deferred.
2. **Prove install/delete everywhere.** Shell scripts proven on Linux; PowerShell + Windows executable proven on BUGBASE-PC1/PC2 from 20 Dec; root scenario and chosen-location scenario; 1, 2 and 10 instances; renamed folder; already-exists; DBPA bump.
3. **Define the connector surface.** Exactly what Muse can do through the connector: read (health, identity GUID_BA/CA, PTS, port leases), act with approval (lease cell, start/stop node server), never (secret GUID halves, delete without typed phrase). Tool list with inputs/outputs, errors.
4. **Make the server reachable safely.** PTS server (mcp/server.py) bound to leased port; authentication (API key or OAuth 2.0 — Muse custom connectors support those; plain http/IP not accepted, needs HTTPS host name, e.g. Tailscale MagicDNS or public domain with trusted certificate); least-privilege scopes.
5. **Build the connector package.** CONNECTOR.md + helper/MCP client following Muse custom-connector template; credential via secure vault flow, never in files/chat; harmless read first, then exact operations verified.
6. **Group 22 testing.** Five members dbug000–dbug004, each own Meta account/Muse (from 20 Dec, BUGBASE-PC2), each installs, connects, runs pass criteria: install, health, lease, connect from muse.ai, delete cleanly.
7. **Safety and review pack.** Plain-words reviewer section, SECURITY.md, checksums, licence clarity, deletion warnings, secret-handling proof, reproducible builds.
8. **Publish and propose.** Merge branch after review, tag release, publish docs/CONNECTOR.md, submit/propose to Muse team as bona fide connector; respond to review.
9. **Transition readiness.** Bugworld 2027 organisation move at 2027-02-06T15:56:07.253204Z; port endings roll 26 to 27 from cached table; connector survives transition.

## Open decisions
GUID_AB status; UCI expansion; ID alphabet counting; base_name/code_name; seniority/deferral; pair-index discovery; auth scheme/hosting for HTTPS; first-test scope/pass criteria.
