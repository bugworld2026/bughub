# Steps to a bona fide Bugworld connector for muse.ai users

Draft outline, 2026-12-16. Pre-foundation. Specification v2.2 hard-lock 2026-12-22.

## Where we are
- Two-instance Bugworld running on Muse's Linux VM: /home/hatch/bugworld_project_0 (5005/5026) and bugworld_project_1 inside it (5105/5126), health ok.
- Draft2 initialize/delete shell scripts, v2.2 spec, transition table pushed to branch initialize-ipo-regime-v2-2-draft on bugworld2026/bughub (commit 0cd10cd).
- Rust wrapper adaptation + Linux executable, and PowerShell ports, in progress; Windows test from 2026-12-20.

## Steps
1. **Lock the specification (22 Dec 2026).** v2.2 correct and hard-locked: fork, ports/SPAS/DBPA/cells, transition table to microseconds, GUID secrecy, node types, PTS, questions, open questions resolved or explicitly deferred.
2. **Prove install/delete everywhere.** Shell scripts proven on Linux; PowerShell + Windows executable proven on BUGBASE-PC1/PC2 from 20 Dec; root scenario and chosen-location scenario; 1, 2 and 10 instances; renamed folder; already-exists; DBPA bump.
3. **Develop the Bugworld services.** No real services are publishable yet. Two sets of nine (16 plus UBI/UCI wrappers) in dbug/workspace/services, Theia Blueprint and tiangan-core outside it; Gaia Machine taking shape, Theia Blueprint working, tiangan-core and its Cassette Mechanism to develop. Services download from the dbug repo at First Foundation transition.
4. **Define the connector surface.** Exactly what Muse can do through the connector: read (health, identity GUID_BA/CA, PTS, port leases), act with approval (lease cell, start/stop node server), never (secret GUID halves, delete without typed phrase). Tool list with inputs/outputs, errors.
5. **Make the server reachable safely.** PTS server (mcp/server.py) bound to leased port; authentication (API key or OAuth 2.0 — Muse custom connectors support those; plain http/IP not accepted, needs HTTPS host name, e.g. Tailscale MagicDNS or public domain with trusted certificate); least-privilege scopes.
6. **Build the connector package.** CONNECTOR.md + helper/MCP client following Muse custom-connector template; credential via secure vault flow, never in files/chat; harmless read first, then exact operations verified.
7. **Group 22 testing.** Five members dbug000–dbug004, each own Meta account/Muse (from 20 Dec, BUGBASE-PC2), each installs, connects, runs pass criteria: install, health, lease, connect from muse.ai, delete cleanly.
8. **Safety and review pack.** Plain-words reviewer section, SECURITY.md, checksums, licence clarity, deletion warnings, secret-handling proof, reproducible builds.
9. **Publish and propose.** Merge branch after review, tag release, publish docs/CONNECTOR.md, submit/propose to Muse team as bona fide connector; respond to review.
10. **Transition readiness.** Bugworld 2027 organisation move at 2027-02-06T15:56:07.253204Z; port endings roll 26 to 27 from cached table; connector survives transition.

## Services (Dbug, 2026-12-16 — detail to lay out later)
No real Bugworld services are yet at the point where they can be published. There will be two sets of nine Bugworld services, except the first set already includes UCI and UBI. Inside dbug/workspace/services, three folders one after the other will hold services; UBI and UCI are wrappers wrapping the node MCP servers reached through their PTS for each. Canonical root sketch (Dbug, off top of head, to verify): three dedicated cells 2000-2009, 2010-2019, 2020-2029, zero port reserved emergency in each. 2000 emergency, 2001 tiangan-core (all lowercase), 2002 Agent Dashboard, 2003 Alias Monitor, 2004 UCI = Unique Client Identity Node, 2005 unelevated UBI, 2006 Script Writer, 2007 Peer API, 2008 Bug Switch Control, 2009 First Foundation; 2010 emergency, 2011 Theia Blueprint, 2012 Gaia Machine, 2013 Operations Report, 2014 not remembered yet; 2020 emergency, 2021 DSA1 (more later), 2026 Bughub Orchestrator. Two sets of nine repeated = 18 services, 16 excluding UCI/UBI wrappers for empty server.py at PTS. In bugworld_project_0: tiangan-core 5001, agent dashboard 5002, UBI 5005. Nothing in services folder yet; at First Foundation transition content downloads from dbug repo in Bugworld 2026/2027 organisation, with dbug/workspace/sessions and dbug/workspace/services; services not shared/developed yet. Scenario one (sibling pair at root): two sets of nine services, and 40 port allocations in total to be defined a priori (four dedicated cells). Allocations exist for every port 2000-2026 (full details from Dbug later); Bugworld 2026 goes only as high as 2026. In instances the forty mirror as 5000-5040, 5100-5140, 5200-5240 ... 5900-5940, emergency zero-endings included. All of this detail to be laid out correctly as the canonical unique source of truth in the specification for 22 December 2026.

Same services can run in up to ten Bugworld projects, same service on different ports, or scenario one root ports. Service progress (Dbug): Gaia Machine taking shape, Theia Blueprint working, tiangan-core needs more work; tiangan-core manages the Cassette Mechanism, an important part Dbug will explain later.

## Open decisions
GUID_AB status; UCI expansion; ID alphabet counting; base_name/code_name; seniority/deferral; pair-index discovery; auth scheme/hosting for HTTPS; first-test scope/pass criteria.

> **Update 2026-12-18:** the services folder is no longer empty.
> `dbug/workspace/services` now holds `activate-uci-node` and
> `activate-ubi-node` (pure JavaScript, modes materialise /
> activate / activate-elevated), the foundation-stage home of the
> UCI/UBI logic; the pre-foundation installer remains
> self-contained. Unelevated UCI is materialised and activated at
> install (5004/5104); the dashboard shows all six scenario-two
> servers. The 2026-12-16 text above is kept as the dated record.
