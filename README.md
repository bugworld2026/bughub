# BUGHUB

**Bugs are free !!!**

DBUG is spelled without an e. This repository holds the installation files for BUGWORLD, open source: the initialization and deletion scripts, the technical explainer, build notes, and the full Rust/Tauri wrapper source created on Linux and built on Windows.

If you are testing the Linux side, start with [BUILD-LINUX.md](BUILD-LINUX.md). Everything you need should be in this repository.

## Contents

- `scripts/` — initialize and delete scripts (PowerShell and bash)
- `wrapper/` — Rust/Tauri wrapper source: `src-tauri/src/main.rs`, Cargo files, `tauri.conf.json`, build script, web front end, icons, embedded scripts
- `docs/` — IPO regime technical explainer and build notes
- `LICENSE` — Apache-2.0

Built installers (`.msi`, `.exe`), `target/`, `node_modules/`, environment files and signing keys are not committed. Build from source.

## Warning — deletion

The delete script removes the `dbug` and `.bughub` folders permanently, with no backup. A confirmation phrase must be typed first. Never run it against a live instance you intend to keep, and never run installer or delete scripts on a machine holding a live pair except to check hashes.

## Ports

Scenario one (root): `.bughub` orchestrator 2026, unelevated UBI 2005 canonical, unelevated UCI 2004 canonical; tiangan-core 2001. Scenario two (2026-12-18): six running servers for two instances — Orchestrator 5026/5126, unelevated UBI 5005/5105, unelevated UCI materialised and activated 5004/5104 (ending 04; elevated UCI ending 24, 5024/5124, not started). The initialize script creates then checks `services_manifest.json` (Bug World branch of sessions, inside `config`; canonical services empty, supervisor starts none by default; all six running servers recorded in `running_servers` with timestamp and activated/running status — only the six run by default, no Theia/canonical autostart on restart) and records UBI/UCI status plus the 5000-series safety lock in the client bugbase.db. It also creates `dbug/workspace/dashboard.html` in every project (embedded, per-project: own three servers only), builds a runtime `index.html` in the top folder listing every active dashboard (scenario one: one naked sibling pair at root, index links only its single dashboard, no other projects; scenario two: 2 up to 10), and opens only the index page in the default browser (dashboards reached via its links) (`--no-open`/`-NoOpen` skips; headless-safe).

## Licence

Apache-2.0. No warranty: installation and deletion scripts change folders and services on your machine; read them before running.

Bugs are free !!!
