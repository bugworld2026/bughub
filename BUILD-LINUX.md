# Building on Linux

The wrapper is a Tauri v2 application: a small Rust program wrapping a web front end, embedding the installer scripts.

## Prerequisites

- Rust toolchain (stable) and Cargo
- Tauri CLI: `cargo install tauri-cli --version "^2"`
- System libraries for WebKitGTK and related Tauri dependencies for your distribution; see the Tauri v2 prerequisites for Linux and install the packages for your distro
- Node is not required for the front end as shipped (plain HTML/CSS/JS)

## Build

```sh
cd wrapper
cargo tauri build
```

The binary is produced under `src-tauri/target/release/`. Bundles depend on your distribution tooling.

## Notes

- `tauri.conf.json` must keep `"withGlobalTauri": true`; without it the front end cannot reach the Rust commands and every button is dead. This was a real fault, found on a clean test machine, fixed with that one setting.
- Embedded scripts are in `src-tauri/scripts/`; their hashes are checked by the wrapper before running.
- Run initialization only on a clean test machine or a fresh location. Never against a live pair.
- Please report: distribution and version, Rust version, build result, first health-check log lines. Bugs are free !!!

## Update 2026-12-18

Scenario two on Linux is proven: the self-contained initialize
script creates six running servers (Orchestrator 5026/5126,
unelevated UBI 5005/5105, unelevated UCI 5004/5104), creates then
checks `services_manifest.json` (six running servers recorded with timestamp/activated-running status; only the six autostart, no Theia), and delete stops all six.
Windows scenario one and PS1 mirroring follow on 2026-12-20.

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
