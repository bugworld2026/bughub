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
