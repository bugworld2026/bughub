# Linux scripts (.sh)

Tested on a Linux virtual machine (RUN13, 2026-12-12: clean delete, clean install, health check ok). This copy replaces the test machine's home path with `$HOME` so it runs in your own home folder; nothing else was changed.

## Run

```sh
chmod +x scripts/initialize_ipo_regime.sh scripts/delete_ipo_regime.sh
./scripts/initialize_ipo_regime.sh
```

Press Enter to install the pair in the usual place (`$HOME/dbug` + `$HOME/.bughub`), or type another folder under your home to hold the pair. Run only on a clean test machine or a fresh location, never against a live pair.

## Delete everything it made

```sh
./scripts/delete_ipo_regime.sh
```

Deletes exactly the pair the installer made, nothing else, so you can start clean and rerun.

Bugs are free !!!

## Update 2026-12-18 — v2.2 draft2 scenario two

`initialize_ipo_regime.v2.2-draft2.sh` is self-contained (the new
user runs the executable and does not yet have the dbug folder) and
creates six running servers for two instances: Orchestrator
5026/5126, unelevated UBI 5005/5105, unelevated UCI materialised
and activated 5004/5104. It creates then checks
`services_manifest.json` in the Bug World branch of sessions,
inside `config` (canonical services empty; supervisor starts none
by default; six running servers recorded with timestamp/status), records UBI/UCI status and the 5000-series safety lock
in the client bugbase.db, and the delete script stops UCI too.
Tested install/delete exit 0 on 2026-12-18. PS1 mirroring is
pending Windows testing on Sunday 2026-12-20.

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
