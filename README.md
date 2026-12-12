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

`.bughub` orchestrator 2026; MCP server 5005 at bootstrap, later 2005 canonical for the PRIMARY instance; tiangan-core 2001.

## Licence

Apache-2.0. No warranty: installation and deletion scripts change folders and services on your machine; read them before running.

Bugs are free !!!
