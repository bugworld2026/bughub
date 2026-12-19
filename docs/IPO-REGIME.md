# IPO regime — technical explainer

Version 1.1 at provisional lockdown, 11:11:11 on Saturday 12 December 2026. Version 1.2 engraved at 12:12:12 the same day, in memory of a teacher born on 12 December 1919.

This is the pre-foundation IPO regime: initial probationary onboarding. Keep it simple.

## Principles

- One orchestrator service in `.bughub`.
- No services in `dbug` at initialization.
- One server each for the UNELEVATED_UBI and UNELEVATED_UCI nodes (UCI materialised and activated at install, 2026-12-18 — not an identity anchor only).
- Never overwrite an existing tenancy silently.
- Deletion is deterministic: stop services, delete the pair, prove clean.
- Nothing behind the memory wall is published: no secrets, vault, database, sessions, generated codes or identity material.
- Bugs are free !!! No paid plan, no card, no charge.

## The sibling pair

An instance is a pair of sibling folders: `dbug` (the common shape in this repository) and `.bughub` (the control side, including the orchestrator and its database). Installation files are in the companion bughub repository.

## Ports

| Port | Use |
|---|---|
| 2001 | tiangan-core |
| 2004 | unelevated UCI, canonical |
| 2005 | unelevated UBI MCP server, canonical after bootstrap, PRIMARY instance |
| 2020 | Emergency reserve |
| 2021–2023 | ELEVATED_dsa_1/2/3, Dashboard Secret Agents, Team 000000 |
| 2024 | ELEVATED_UCI |
| 2025 | ELEVATED_UBI |
| 2026 | `.bughub` orchestrator |
| 5004 / 5104 | unelevated UCI, scenario two (`bugworld_project_0` / `_1`), ending 04 |
| 5005 / 5105 | unelevated UBI MCP server at bootstrap, scenario two, ending 05; later moves to 2005 |
| 5026 / 5126 | Bughub Orchestrator, scenario two (dominant / subsidiary) |
| 5024 / 5124 | elevated UCI, ending 24 — not started in pre-foundation |
| 5025 / 5125 | elevated UBI, ending 25 — not started in pre-foundation |

Other instances lease ports from the PRIMARY `.bughub` orchestrator as needed.

## Initialization, in outline

1. Check dependencies and plan; confirm explicitly before writing.
2. Check the main control folder; refuse to overwrite.
3. Make the tenancy folders — the shape in this repository.
4. Make the control service folders in `.bughub`.
5. Install the control service pieces.
6. Build the server path and write the server file.
7. Check health: orchestrator health endpoint, MCP listening port, public identifiers present.

Exact confirmation phrases are required in the installer before initialization or deletion runs.

## Deletion, in outline

Deletion removes the `dbug` and `.bughub` pair permanently, with no backup. The confirmation phrase must be typed first. Services are stopped (including unelevated UCI), the six scenario-two ports 5004, 5005, 5026, 5104, 5105 and 5126 are checked, folders are removed, and the result is proved clean so a fresh installer run starts from a clean base.

**Warning:** never run deletion against a live instance you intend to keep.

## Status, honestly stated

Written for v1.2, 12 December 2026.

- **PowerShell scripts, run directly:** initialization has run to completion on a clean test machine, and deletion likewise.
- **Wrapper buttons (earlier Rust/Tauri wrapper):** the Rust/Tauri wrapper in `wrapper/` builds on Windows and produces MSI and NSIS installers. It is not the current v2.2 `BUGWORLD-Setup` executable: that is written in **Go** for Windows (`installer/windows/main.go`, embeds the PS1 pair, untested on Windows until 2026-12-20 BUGBASE PC1) and **C** for Linux (`installer/linux/main.c`, embeds the shell pair, install/delete tested exit 0, six servers healthy). Sources and scripts are shared on branch `initialize-ipo-regime-v2-2-draft`; binaries are shared via Google Drive, not committed. See spec v2.2 draft, "Installer executables and languages". A dead-buttons fault was traced to one missing setting (`withGlobalTauri`) and fixed.
- **Deletion through the app:** proven on a clean test machine.
- **Initialization through the app:** not yet proven. A PowerShell execution-policy block was found and fixed. After that, the six installer steps hung with no output; that attempt is accepted as a failure. We will try again, and this section will be updated with the result.
- **Linux (bash):** included for testing and less proven than the PowerShell path, until a Linux tester reports back.
- **Safety:** run the installer and delete scripts only on a clean test machine or a fresh location, never on a machine holding a live pair.
- Open items are carried openly rather than resolved silently.

## Foundations

FIRST FOUNDATION is ATA with one team, Team 000000. SECOND FOUNDATION is DOUBLE_ATA: Team 000000 plus any other second team. The simulated Admin Triad for Team 272878 may continue in simulated ELEVATED admin_roles throughout, until all three are formally ELEVATED to GRADE 1, recorded in the client bugbase.db; see GOVERNANCE.md.

## Update 2026-12-18 — six servers (each project's dashboard shows only its own three, 3 of 3, with sibling link), services manifest

Scenario two (Linux; scenario one is the Windows root install, where
the dominant `.bughub` Orchestrator sits at the root, unambiguous)
now creates **six running servers** for two instances: per instance
the Orchestrator (5026/5126), unelevated UBI (5005/5105) and
unelevated UCI materialised and activated (5004/5104, ending 04;
elevated UCI ending 24, 5024/5124, is not started). The installer is
self-contained: the new user runs the executable and does not yet
have the dbug folder. It creates then checks
`services_manifest.json` in the Bug World branch of sessions, inside
`config` — canonical services empty, supervisor starting no
canonical services by default. Per Douglas 2026-12-18 the
supervisor check then records **all six running servers** in the
manifest (`running_servers`: name, instance/project, role, node,
elevation unelevated, port, `activated/running` status, ISO
timestamp, health URL; every instance manifest lists all six).
Only the six run by default (pinging their bosses); later scripts
check the manifest for available services and whether the user
wants them running. Nothing else autostarts on VM restart —
explicitly not the Theia blueprint. It also records UCI
registration, UBI/UCI status and the safety lock reserving the
5000 series in the client `sessions/.../db/bugbase.db`. The
each project's dashboard shows only its own three servers, 3 of 3, with a sibling link. Tested install/delete, exit 0,
2026-12-18. Elevated ports ruled canonical by Douglas 2026-12-18:
elevated UCI ending 24 (2024 scenario one, 5024/5124 scenario two),
elevated UBI ending 25 (2025, 5025/5125). Elevated means admin role;
no admin roles are created in pre-foundation — they are needed for
first foundation. The supervise script now has UCI units (six servers (each project's dashboard shows only its own three, 3 of 3, with sibling link) only, no
Theia/canonical autostart), closing that open item. PS1
mirroring is drafted; Windows testing follows on Sunday 2026-12-20
on BUGBASE PC1 (Windows 10, modest RAM; BUGBASE PC2 is the Windows 11 main machine, BUGBASE PC3 has very little RAM),
ahead of the 2026-12-22 hard-lock.

Dashboard (Douglas, 2026-12-18): the installer embeds
`dbug/workspace/dashboard.html` and materialises it into **every**
instance (`bugworld_project_0/dbug/workspace/dashboard.html` and
`bugworld_project_1/dbug/workspace/dashboard.html`; root pair likewise),
so a new user needs no dbug folder first. After install only the runtime-built
`index.html` opens in the user's default browser
(`xdg-open`/`open` on Linux/macOS, `Start-Process` in the PS1 mirror);
dashboards are reached via its links.
`--no-open` / `-NoOpen` (or `BUGWORLD_NO_OPEN=1`) skips opening;
headless/no-display and browser failures never fail the install.


Runtime index page (Douglas, 2026-12-18): the installer builds `index.html` at runtime inside the top pair's `dbug/workspace/` beside `dashboard.html` (scenario one: the root pair's `dbug/workspace/index.html`; scenario two: `bugworld_project_0/dbug/workspace/index.html`; no index at the project root; ruling 2026-12-19) listing every active dashboard page with role, ports, live 3-server status and relative links to each dashboard (`dashboard.html`, subsidiaries `../../bugworld_project_N/dbug/workspace/dashboard.html`) — one dashboard in scenario one (a single naked sibling pair at root — no links to other projects, the index presents/links only its single dashboard), 2 up to 10 in scenario two. Only the index page opens in the default browser after install; dashboards are reached via its links (`--no-open`/`-NoOpen` skips; headless-safe).

## Final pre-foundation state, 2026-12-18 (Muse Productions sandbox)

- **Six running servers** (scenario two, two instances): per instance
  Orchestrator (5026 dominant / 5126 subsidiary), unelevated UBI
  (5005/5105, ending 05, canonical 2005) and unelevated UCI
  materialised **and activated** (5004/5104, ending 04, canonical 2004).
  Elevated UCI ending **24** (2024; 5024/5124) and elevated UBI ending
  **25** (2025; 5025/5125) are canonical but **not started**: elevated
  means admin role, none are created in pre-foundation.
- **`services_manifest.json`** (Bug World branch of sessions, inside
  `config`) is created, then checked, then records all six running
  servers (`activated/running`, timestamp, health URL) in every
  instance manifest. Canonical services are empty; the supervisor
  starts no canonical services by default and autostarts **only the
  six** — explicitly not the Theia blueprint. Later scripts check the
  manifest for available services and user intent.
- **Five-cell port ruling:** the dominant Orchestrator allocates in
  batches of ten, cells 90-99, 80-89, 70-79, 60-69, 50-59; the
  zero-ending port is preferred unused, emergency only; 9 usable per
  cell, **45 total**. Ending 49 is unavailable (Orchestrator ending
  matches the year: 5026 in 2026 to 5049 in 2049).
- **Safety lock:** the entire 5000-5999 series (1000 ports) is reserved
  for Bug World use while the lock is on — 10 canonical scenario-two
  projects x 100 ports. The user may take the lock off and use the
  5000 series differently; other project sets lack this security.
- **Wrappers:** `dbug/workspace/services/activate-uci-node` and
  `activate-ubi-node` (pure JavaScript, `_shared`, modes
  `materialise` / `activate` / `activate-elevated`) are the
  foundation-stage home of the logic; the pre-foundation installer is
  self-contained and embeds/materialises UCI/UBI itself, because the
  new user only downloads and runs the executable and does not yet
  have the dbug folder.
- **Dashboards:** the installer embeds `dashboard.html` and
  materialises `dbug/workspace/dashboard.html` into **every** instance
  with per-project config injection — each page shows **only its own
  project's three servers, 3 of 3**, with a sibling link.
- **Runtime index page:** the installer builds `dbug/workspace/index.html` at runtime
  beside `dashboard.html` in the top pair listing every active dashboard with role, ports
  and live 3-server status. Scenario one: one naked sibling pair at
  root, the index presents/links only its single dashboard, no links
  to other projects. Scenario two: 2 up to 10 dashboards,
  `bugworld_project_0` through `bugworld_project_9`, each linking to
  its own `dbug/workspace/dashboard.html`. **Only the index page opens
  in the user's default browser** after install; `--no-open` /
  `-NoOpen` (or `BUGWORLD_NO_OPEN=1`) skips, headless-safe, and a
  browser failure never fails the install.
- **PS1 mirror:** `scripts/initialize_ipo_regime.ps1` and
  `scripts/delete_ipo_regime.ps1` mirror the shell final state
  (dashboard embedding and per-project injection, `Write-IndexPage`,
  `Start-Process` opening **only the index**, `-NoOpen`). **Untested
  on Windows** until Sunday 2026-12-20 on **BUGBASE PC1** (Windows 10,
  modest RAM — deliberately an old machine, because new users may not
  have up-to-date computers; BUGBASE PC2 is the Windows 11 main
  machine with the original structure, BUGBASE PC3 has very little
  RAM).
- **Review state:** sandbox branch `muse-productions-sandbox-2026-12-18`,
  pull requests **#2 in both repositories, DO NOT MERGE** until
  Douglas / M Pro / M4 review and the Sunday Windows test, ahead of
  the **2026-12-22 hard-lock**.

Bugs are free !!!

## Corrections from M Pro relay, 2026-12-19

- Sunday PS1 testing is on **BUGBASE PC1**; PS1 headers corrected from PC2.
- Transition-timestamp cache runs through Bugworld **2049**, not 2050 (2050–2099 preserved as the five lease cells); Skyfield/DE440s recomputed values, Bugworld 2026 → 2027 at the new moon on 2027-02-06 15:56:07.253486 UTC.
- Unelevated UCI materialise **and activate** was directed explicitly on 2026-12-17 and is **not** the forgotten second initialize step; spec §12 item 13 remains open.
- Installer executables extract scripts to a private per-run temporary directory (mkdtemp-style, 0700 on Linux; per-run temp directory on Windows), closing the fixed-path symlink/pre-planting risk.
