# Building on Windows

## Prerequisites

- Rust toolchain (stable, MSVC) and Cargo
- Tauri CLI v2
- Microsoft C++ build tools and WebView2 runtime

## Build

```powershell
cd wrapper
cargo tauri build
```

Outputs under `src-tauri\target\release\bundle\`: an MSI and an NSIS setup executable.

## Notes

- Unsigned installers will trigger SmartScreen warnings on other PCs until code-signed.
- On a development machine, Smart App Control can block unsigned Cargo build-script binaries with no per-file bypass. Turning it off may be one-way without reinstalling Windows; decide with that consequence plain. Defender antivirus remains on.
- `tauri.conf.json` must keep `"withGlobalTauri": true`, or all buttons are dead.
- Build on the build machine; test installers only on a clean test machine. Never run installer/delete on a machine holding the live pair.

## Sunday 2026-12-20 steps (BUGBASE PC1 / PC2 / PC3) — redraft validation

Machines (all uppercase): BUGBASE PC1, BUGBASE PC2, BUGBASE PC3; the main machine is Windows 11 on BUGBASE PC2 (2026-12-18). Scenario one (root install, dominant `.bughub` Orchestrator at the root, unambiguous) is the Windows path; scenario two is proven on Linux. The PS1 scripts now mirror the 2026-12-18 Linux final state (`scripts/initialize_ipo_regime.ps1`, `scripts/delete_ipo_regime.ps1`): unelevated UCI materialised and activated (5004/5104), six running servers, `services_manifest.json` create-then-check recording all six, supervisor six-only (no Theia/canonical autostart), five-cell allocation, 5000-5999 safety lock, embedded per-project dashboards (own three servers, 3 of 3), runtime `dbug\workspace\index.html` beside `dashboard.html` via `Write-IndexPage` opened as the **only** browser page via `Start-Process` (`-NoOpen` skips), delete stopping UCI. All of it is **untested on Windows** until this Sunday run.

Windows cross-compile from the Linux VM was not feasible on
2026-12-16 (only the `x86_64-unknown-linux-gnu` Rust target is
installed; no MSVC/mingw, no WebView2), and there is no `pwsh` on
the VM, so the PS1 pair and the Windows wrapper are **untested**.
Sunday testing is on **BUGBASE PC1** (Windows 10, modest RAM — deliberately an old machine; BUGBASE PC2 is the Windows 11 main machine with the original structure and is not the test target, BUGBASE PC3 has very little RAM). On BUGBASE PC1, in order, on a clean test location only —
never against a live pair:

1. Parse-check both PS1 drafts:
   `pwsh -NoProfile -Command "[void][System.Management.Automation.Language.Parser]::ParseFile('scripts\initialize_ipo_regime.ps1',[ref]$null,[ref]$null)"`
   and the same for `delete_ipo_regime.ps1`; fix any
   parse errors before running anything.
2. Machine scan, report only:
   `pwsh -File scripts\initialize_ipo_regime.ps1 -MachineScan`
   — expect the bounded whole-machine scan (drive roots; Windows /
   Program Files etc. excluded) ending `SCAN_TOP_KIND=...`.
3. Single-instance refusal:
   `pwsh -File scripts\initialize_ipo_regime.ps1 -NonRoot -Location <throwaway> -ProjectName single -Instances 1 -UserName Test -Environment 0`
   — expect refusal (minimum TWO embedded instances), nothing created.
4. Renamed-outer install, 2 instances, throwaway location:
   `-NonRoot -Location <throwaway> -ProjectName "Renamed Skin" -Instances 2`
   — expect scan first, outer + exactly `bugworld_project_1`,
   six servers up — pairs on 5004/5005/5026 and 5104/5105/5126
   (unelevated UCI/UBI/Orchestrator; or DBPA-bumped, recorded),
   `services_manifest.json` created then checked (canonical
   services empty, none started by default; six running servers recorded in manifest with timestamp/status), health answers,
   heartbeat rows advancing in each pair's
   `.bughub\db\bugbase.db` (`mcp_activations`).
5. Scan again (`-MachineScan`): expect
   `SCAN_TOP_KIND=scenario_two_outer` naming the renamed outer
   (contents + `bugworld_project_1` marker), unless a verified root
   pair exists, which must outrank it (`SCAN_TOP_KIND=root_pair`).
6. Delete scan extent, report only:
   `pwsh -File scripts\delete_ipo_regime.ps1 -Project <throwaway>\Renamed Skin -MachineScan`
   — expect extent note, nothing deleted.
7. Real delete of the throwaway project
   (`-Project ...`, type `DELETE BUGWORLD PROJECT`): expect scan,
   deepest-first, heartbeat before/after records per pair
   (graceful stop recorded, or `presumed_stopped`), folders gone,
   ports free.
8. Build the wrapper: `cd wrapper; cargo tauri build` (Rust MSVC +
   Tauri CLI v2 + WebView2). Run it: hash check OK (PS1 hashes in
   `wrapper/src-tauri/src/main.rs`), instances field refuses below
   2 (clamped 2-10), "Whole-machine scan" button reports the scan,
   hierarchy/health checks behave. Record SmartScreen behaviour.
9. Report back with logs before any merge to main: pull requests #2 in both repositories are **DO NOT MERGE** until Douglas / M Pro / M4 review plus this validation, ahead of the 2026-12-22 hard-lock.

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
