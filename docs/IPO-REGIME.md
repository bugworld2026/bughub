# IPO regime — technical explainer

Version 1.1 at provisional lockdown, 11:11:11 on Saturday 12 December 2026. Version 1.2 engraved at 12:12:12 the same day, in memory of a teacher born on 12 December 1919.

This is the pre-foundation IPO regime: initial probationary onboarding. Keep it simple.

## Principles

- One orchestrator service in `.bughub`.
- No services in `dbug` at initialization.
- One server for the UNELEVATED_UBI node.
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
| 2005 | MCP server, canonical after bootstrap, PRIMARY instance |
| 2020 | Emergency reserve |
| 2021–2023 | ELEVATED_dsa_1/2/3, Dashboard Secret Agents, Team 000000 |
| 2024 | ELEVATED_UCI |
| 2025 | ELEVATED_UBI |
| 2026 | `.bughub` orchestrator |
| 5005 | MCP server at bootstrap, later moves to 2005 |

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

Deletion removes the `dbug` and `.bughub` pair permanently, with no backup. The confirmation phrase must be typed first. Services are stopped, ports 2026, 5005 and 2005 are checked, folders are removed, and the result is proved clean so a fresh installer run starts from a clean base.

**Warning:** never run deletion against a live instance you intend to keep.

## Status, honestly stated

Written for v1.2, 12 December 2026.

- **PowerShell scripts, run directly:** initialization has run to completion on a clean test machine, and deletion likewise.
- **Wrapper buttons:** the Rust/Tauri wrapper builds on Windows and produces MSI and NSIS installers. A dead-buttons fault was traced to one missing setting (`withGlobalTauri`) and fixed.
- **Deletion through the app:** proven on a clean test machine.
- **Initialization through the app:** not yet proven. A PowerShell execution-policy block was found and fixed. After that, the six installer steps hung with no output; that attempt is accepted as a failure. We will try again, and this section will be updated with the result.
- **Linux (bash):** included for testing and less proven than the PowerShell path, until a Linux tester reports back.
- **Safety:** run the installer and delete scripts only on a clean test machine or a fresh location, never on a machine holding a live pair.
- Open items are carried openly rather than resolved silently.

## Foundations

FIRST FOUNDATION is ATA with one team, Team 000000. SECOND FOUNDATION is DOUBLE_ATA: Team 000000 plus any other second team. The simulated Admin Triad for Team 272878 may continue in simulated ELEVATED admin_roles throughout, until all three are formally ELEVATED to GRADE 1, recorded in the client bugbase.db; see GOVERNANCE.md.
