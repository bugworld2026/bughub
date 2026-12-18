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

Machines (all uppercase): BUGBASE PC1, BUGBASE PC2, BUGBASE PC3; the main machine is Windows 11 on BUGBASE PC2 (2026-12-18). Scenario one (root install, dominant `.bughub` Orchestrator at the root, unambiguous) is the Windows path; scenario two is proven on Linux. The PS1 scripts still need mirroring of the 2026-12-18 Linux changes before validation: unelevated UCI materialised and activated (5004/5104), six running servers, `services_manifest.json` create-then-check in the Bug World branch of sessions/config, supervisor starting no canonical services by default, client bugbase.db UBI/UCI status and 5000-series safety lock, delete stopping UCI.

Windows cross-compile from the Linux VM was not feasible on
2026-12-16 (only the `x86_64-unknown-linux-gnu` Rust target is
installed; no MSVC/mingw, no WebView2), and there is no `pwsh` on
the VM, so the PS1 pair and the Windows wrapper are **untested**.
On BUGBASE PC1/PC2/PC3, in order, on a clean test location only —
never against a live pair:

1. Parse-check both PS1 drafts:
   `pwsh -NoProfile -Command "[void][System.Management.Automation.Language.Parser]::ParseFile('scripts\initialize_ipo_regime.v2.2-draft2.ps1',[ref]$null,[ref]$null)"`
   and the same for `delete_ipo_regime.v2.2-draft2.ps1`; fix any
   parse errors before running anything.
2. Machine scan, report only:
   `pwsh -File scripts\initialize_ipo_regime.v2.2-draft2.ps1 -MachineScan`
   — expect the bounded whole-machine scan (drive roots; Windows /
   Program Files etc. excluded) ending `SCAN_TOP_KIND=...`.
3. Single-instance refusal:
   `pwsh -File scripts\initialize_ipo_regime.v2.2-draft2.ps1 -NonRoot -Location <throwaway> -ProjectName single -Instances 1 -UserName Test -Environment 0`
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
   `pwsh -File scripts\delete_ipo_regime.v2.2-draft2.ps1 -Project <throwaway>\Renamed Skin -MachineScan`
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
9. Report back with logs before any merge to main: merge only after
   this validation, after 2026-12-20 (Dbug).
