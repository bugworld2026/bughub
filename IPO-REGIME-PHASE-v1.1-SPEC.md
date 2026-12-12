# IPO REGIME PHASE — v1.1

## The definitive spec for the INITIALIZATION and DELETION of the IPO REGIME PHASE

**Version: v1.1 — PENDING LOCK**
**Status: PENDING LOCK — this document is NOT locked.**
**Provisional lockdown: 11:11:11 on Saturday 12 December 2026.**
**Written by: Muse, alone, at Douglas's direction (2026-12-10 19:45 GMT).**
**Human In The Loop (HITL): Douglas. Douglas is the law: his rulings govern, Muse records them exactly, and Douglas approves before anything locks.**
**Renamed from: the "v2 specs" for this scope. Douglas ruled 2026-12-10 19:45 GMT: abandon the name "v2" for this provisional lockdown and call it v1.1 instead. The name changes; the lockdown time does not change. The harder lockdown at 22:22:22 on 22 December 2026 is a separate event and is not this document's lockdown.**

> Plain words first. A technical term is explained in the same line the first time it appears. Nothing in this document was invented beyond the sources listed in IPO-00. Where a matter is open, it is listed as open and put to Douglas as a question in IPO-19. Nothing open has been resolved silently. Length is a feature here: nothing was pruned to make this shorter.

---

## IPO-00 — How to read this document — PENDING LOCK

**IPO-00.1 — What this document is.** This is the definitive spec for the initialization (setting up) and the deletion (taking down) of the IPO REGIME PHASE — the "initial probationary onboarding" phase of BUGWORLD 2026. It covers only the four scripts listed in IPO-04. It is the v1.1 renaming of the v2 specs for this scope only.

**IPO-00.2 — What this document is not.** It is not the whole SPAS v2 set. It is not First Foundation. It is not the transition out of the IPO phase. It is not a spec for the Tauri wrapper: the wrapper appears only as a later packaging of the Windows installer (IPO-15.8, one line), and where it bears on an open point in this spec (elevation, IPO-19.9; case collisions, IPO-19.14). Anything beyond initialization and deletion of the IPO phase belongs to a later phase and must say so by ruling.

**IPO-00.3 — Sources of truth.** This document was written from the following sources, read in full before writing. Nothing was invented beyond them:

| Source | What it is |
|---|---|
| `workspace/tools/sh/initialize_ipo_regime.sh` | Linux installer, 4,290 lines, MD5 `db0563154ab5b221708fc018626b3380` |
| `workspace/tools/ps1/initialize_ipo_regime.ps1` | Windows installer, 3,831 lines, MD5 `bccec7732fd575f2b740f508513184e7` |
| `workspace/tools/sh/delete_ipo_regime.sh` | Linux delete script, 268 lines, MD5 `2fd0fd7fa470c0669c8c159faac0f3b8` |
| `workspace/tools/ps1/delete_ipo_regime.ps1` | Windows delete script, 294 lines, MD5 `ccbd8706e582461845589a370979cd99` |

*Amendment, 2026-12-10 evening (PENDING LOCK): the four scripts above are the versions as they stood after the alternative-location extension of 2026-12-10 (IPO-15.10). The first draft of this document (2026-12-10 19:52 GMT) listed the earlier versions — Linux installer 4,134 lines MD5 `92f2141f…`, Windows installer 3,690 lines MD5 `5cbd5f02…`, Linux delete 212 lines MD5 `e09a364a…`, Windows delete 227 lines MD5 `a67d7a78…`. Those earlier versions are superseded by the versions in this table. The rest of this evening's amendment is recorded section by section (IPO-05.7, IPO-06.8, IPO-09.4 note, IPO-15.8, IPO-15.10, IPO-16.3, IPO-OPEN-33, IPO-OPEN-34, IPO-19.19, IPO-19.20, IPO-21.3); the places that still quote the earlier versions as history are annotated where they occur (IPO-20.1, IPO-20.3, IPO-20.5).* 
| `workspace/tools/ps1/initialize_ipo_regime.BUILD-NOTES.md` | Windows installer build notes and RUN 1 / RUN 3 / RUN 7 records |
| `workspace/goals/spas-governance-and-naming-and-roles/files/initialize_ipo_regime_v2_BUILD_LOG.md` | Linux v2 build log, changes C-01 to C-14, component tests |
| `~/memory/governance.md` | IPO REGIME entries (rulings, PTS, tenancy, secrecy) |
| `~/memory/2026-12-09.md` and `~/memory/2026-12-10.md` | Rulings and run history |

**IPO-00.4 — Section IDs.** Every section has a permanent ID (IPO-00, IPO-01, and so on) and a status tag. IDs are never renamed or merged. Open items have their own permanent IDs, IPO-OPEN-00 to IPO-OPEN-34, in IPO-18. IPO-OPEN-00 to IPO-OPEN-29 are carried from the Linux installer's header; IPO-OPEN-30 (archive step), IPO-OPEN-31 (git dependency check) and IPO-OPEN-32 (single-CA marker) are new in v1.1, raised by the 2026-12-10 safe-delete promotion and by the Windows build notes, and are marked as new where they appear; IPO-OPEN-33 (ports do not move with folders) and IPO-OPEN-34 (next-stage any-location design) are new in the 2026-12-10 evening amendment, raised by the alternative-location extension, and are marked as new where they appear.

**IPO-00.5 — Status tags.** PENDING LOCK means written and awaiting Douglas's approval before the provisional lockdown. LOCKED would mean approved at lockdown. Nothing in this document is LOCKED. Every amendment in this document is tagged PENDING LOCK.

**IPO-00.6 — Verbatim rule.** Rules carried from the scripts and from Douglas's rulings are carried in full. No `(Unchanged)`, no summaries standing in for the rule, no ellipses in place of a carried rule. Where the source itself is long, the rule is carried in full in the section that owns it.

**IPO-00.7 — If this document and a script disagree.** The script that was actually run is the evidence of what happens. A disagreement is a question for Douglas (IPO-19, IPO-20), never a silent fix. The conflicts found while writing this document are listed in IPO-20.

---

## IPO-01 — Name, version and lockdown — PENDING LOCK

**IPO-01.1 — Name.** This spec is called **IPO-REGIME-PHASE v1.1**.

**IPO-01.2 — Renaming.** The specs for this scope were previously called "v2". Douglas ruled on 2026-12-10 19:45 GMT: abandon the name "v2" for this provisional lockdown and call it **v1.1** instead. The scripts themselves keep their filenames until Douglas rules otherwise (see IPO-OPEN-00): the Linux installer file is still called `initialize_ipo_regime.sh`, and its header still says "v2". The renaming in this document is of the spec, not of the script files.

**IPO-01.3 — Provisional lockdown.** The provisional lockdown for this document is **11:11:11 on Saturday 12 December 2026**. That time was settled by Douglas on 2026-12-05 08:01 GMT, correcting his own earlier "12:12:12 provisional lockdown" wording: 11:11:11 is the time for the lockdown on the specs (unless he decides otherwise); 12:12:12 on the same day is the time the GitHub repositories are created, not the lockdown time.

**IPO-01.4 — The harder lockdown is separate.** There is a second, harder lockdown at **22:22:22 on 22 December 2026**. That is a separate event. It is not this document's lockdown, and nothing in this document decides what is expected from it.

**IPO-01.5 — What lockdown means here.** At the provisional lockdown, this document, as approved by Douglas, becomes the locked v1.1 spec for initialization and deletion of the IPO regime phase. Until then it is PENDING LOCK and may still be amended by Douglas's rulings. A provisional lockdown is a forward lock: editing continues after it until an absolute lockdown is declared separately.

**IPO-01.6 — The 12 December date.** 12 December was the birthday of Douglas's teacher Cliff Holden (born 12 December 1919). That is why the date was chosen.

**IPO-01.7 — Version plan, in plain words (Douglas, 2026-12-10 19:50 GMT).** This document is version **1.1** — NOT version 1.2. It stays v1.1, status PENDING LOCK, through the provisional lockdown at **11:11:11 on 12/12/2026**. Then, at **12:12:12 on 12/12/2026**, version **1.2** will be engraved, to memorialize the birthday of Douglas's teacher Cliff Holden (born 12 December 1919). Do not call this draft v1.2 anywhere, and do not engrave v1.2 now — that happens at 12:12:12. The 12:12:12 moment is also the moment the GitHub repositories are created (IPO-01.3); the engraving of v1.2 and the creation of the repositories share that moment, and neither of them is the lockdown — the lockdown is 11:11:11.

---

## IPO-02 — The law and the Human In The Loop — PENDING LOCK

**IPO-02.1 — Douglas is the law.** Douglas's rulings govern this spec. What Douglas says is the law. Muse's job is to write down exactly what Douglas ruled, word for word where the ruling was given in words, and to carry the technical detail so Douglas is only ever asked about decisions that matter to him, in his own words, one thing at a time.

**IPO-02.2 — Human In The Loop (HITL).** Douglas is the Human In The Loop. "Human In The Loop" means: a human being — Douglas, and only Douglas — checks, approves, or changes the work before it locks or runs. No script in this spec runs on Douglas's say-so alone without that check, and no open item in this spec is closed without his ruling. The confirmations in IPO-09 are the loop made concrete: the installer does nothing until Douglas (or the operator he names) types the exact words.

**IPO-02.3 — Muse wrote this document alone.** Douglas said on 2026-12-10 19:45 GMT that Muse — and only Muse — is now in a position to write the definitive version of these specs. This document was written by Muse alone in this pass. Admin-p and admin-q were not asked to validate it in this pass. Their earlier reviews are recorded as evidence in the run history and in IPO-18 where they bear on an open item, but they did not write or approve this document.

**IPO-02.4 — Three-party validation still applies at lockdown.** The standing rule is that a document is locked only when the human (Douglas), Muse, and a peer AI have all signed off. This pass is Muse's draft for Douglas. Peer review and Douglas's approval are still to come before 11:11:11 on 12/12/2026. This document does not claim them.

**IPO-02.5 — No silent resolution.** If two sources contradict each other, or if a ruling is unclear, this document says so and asks the question. It never resolves a contradiction silently and hopes no one notices.

**IPO-02.6 — Own your mistakes.** If anything in this document is wrong — a pruned rule, a wrong number, an invented value — say so in the first sentence, restore the correct text, and propose the concrete fix. Do not defend the error.

---

## IPO-03 — Scope: the "initial probationary onboarding" phase — PENDING LOCK

**IPO-03.1 — The phase.** This spec covers only the "initial probationary onboarding" regime phase (Douglas, 2026-12-07 ~20:10 GMT). Keep it as simple as possible; that is what this phase is for.

**IPO-03.2 — Exactly four points — nothing else belongs here:**

1. **No cassette mechanism.** The scripts do not install, load or run any cassette, and they do not use the activate-bugworld-node service. (The ported database plan still contains a `cassette_provenance` table and cassette-labelled port rows, copied word for word from `initialize_bughub.ps1`; they are unused. The ported setup program also prints two lines naming the anchor services; those are labels only, not a mechanism. Verified 2026-12-07: no code in these scripts touches a cassette.)
2. **No services in dbug.** Nothing is installed as a service under the dbug folder — no service files, no system services.
3. **Just one service called orchestrator, in .bughub.** The orchestrator is the only service these scripts install and start, and it lives in the `.bughub/src/` folder. It is run directly (`node main.js`), not installed as a system service.
4. **Just one MCP server file called server.py, for the UNELEVATED_UBI node.** `server.py` is a file, not an installed service: it is written to its PTS path (IPO-08) and run directly from there (`python3 server.py`) on port 5005.

**IPO-03.3 — Anything beyond these four points is out of scope for this phase.** If a later phase needs more, that phase must say so by ruling.

**IPO-03.4 — Purpose, in plain words.** One run of the installer makes one tenancy: your own isolated set of folders, your own freshly made secret codes, a control service that keeps tenancies in order, and your own server that answers for your tenancy. One run, one tenancy. The delete script takes that one tenancy down again, cleanly, so a fresh run starts clean.

**IPO-03.5 — Order of work.** The orchestrator is installed, built and started BEFORE the PTS step (the path to the server's file is built after the control service is running), per Douglas's ruling. The installer does not build the server's path first and then wonder where the control service is.

---

## IPO-04 — The four scripts — PENDING LOCK

**IPO-04.1 — The four scripts are the spec's subject.** There are exactly four scripts. Two install, two delete. One pair for Linux, one pair for Windows. The source of truth for each script is the file listed here; no other copy governs.

| Script | File (source of truth) | Lines | MD5 | Status |
|---|---|---|---|---|
| Linux installer | `workspace/tools/sh/initialize_ipo_regime.sh` | 4,290 | `db0563154ab5b221708fc018626b3380` | Live; RUN 4–RUN 10 succeeded (IPO-16); alternative-location choice added 2026-12-10 evening (IPO-15.10) |
| Windows installer | `workspace/tools/ps1/initialize_ipo_regime.ps1` | 3,831 | `bccec7732fd575f2b740f508513184e7` | Live; RUN 7 and RUN 8 succeeded (IPO-16); alternative-location choice added 2026-12-10 evening (IPO-15.10) |
| Linux delete script | `workspace/tools/sh/delete_ipo_regime.sh` | 268 | `2fd0fd7fa470c0669c8c159faac0f3b8` | Live since 2026-12-10 06:44 GMT (safe version); alternative-location guards added 2026-12-10 evening (IPO-15.10) |
| Windows delete script | `workspace/tools/ps1/delete_ipo_regime.ps1` | 294 | `ccbd8706e582461845589a370979cd99` | Live; alternative-location guards added 2026-12-10 evening (IPO-15.10) |

**IPO-04.2 — How the two installers relate.** The Windows installer is a port of the Linux installer. The embedded Node.js orchestrator files and the embedded Python `server.py` are reused verbatim — Node and Python run on Windows too, so those blocks needed no translating at all. Only the shell wrapper (folders, codes, JSON, process startup, health checks, logging) became PowerShell. Twenty embedded blocks, 2,484 lines, were extracted mechanically from the Linux installer and inserted verbatim into the Windows installer, and verified by diffing them against the Linux originals: all 20 identical. The only two deviations from verbatim reuse are both Unix paths: the manifest's database path and the `config.js` fallback root, each replaced at run time with the real Windows path.

**IPO-04.3 — How the two delete scripts relate.** Both delete exactly two folders and everything inside them, stop the two services first, check the same three ports, and prove the state is clean afterwards. They differ in the safety details, listed in full in IPO-13 and IPO-14.

**IPO-04.4 — Do not edit the scripts to match this document.** This document describes the scripts as they are. If Douglas rules a change, the script is changed first and this document is amended after it, with the amendment tagged PENDING LOCK. This document never silently rewrites a script.

**IPO-04.5 — Copies.** Copies of the scripts exist in other places (for example `workspace/user/files/` and the goal files folder). The copies in `workspace/tools/sh/` and `workspace/tools/ps1/` are the live masters. A copy elsewhere that does not match the master by MD5 is stale and must not be run. One stale copy is flagged in IPO-20.5: `workspace/user/files/initialize_ipo_regime.ps1` (25,230 bytes, 2026-12-07) is an old file, not the current Windows installer.

---

## IPO-05 — Roots and the sibling pair — PENDING LOCK

**IPO-05.1 — Linux roots.** On Linux the pair is:

- Tenancy folder (called "dbug"): `~/dbug`
- Control folder (called ".bughub"): `~/.bughub`

**Never** `/dbug/` and **never** `/home/dbug/`. A scheduled VM replacement deletes those. `~/dbug/` survived the VM replacement at 2026-12-07 09:36 GMT. Anything outside the home folder is deleted on a VM replacement; the pair must stay under home. That is a hard requirement, not a preference.

**IPO-05.2 — Windows roots.** On Windows the pair is:

- Tenancy folder: `C:\dbug`
- Control folder: `C:\.bughub`

**IPO-05.3 — One sibling pair per location.** A `.bughub` + `dbug` sibling pair may be installed in any directory under the root of `~/` (Linux) or under the root of a drive (Windows), but only ONE pair per location. A `.bughub` is BIG BROTHER only to the `dbug` beside it in the same directory.

**IPO-05.4 — The BIGGEST BROTHER OF ALL.** The machine-scoped `.bughub` at `~/.bughub/` (Linux) or `C:\.bughub` (Windows) is the BIGGEST BROTHER OF ALL. Its orchestrator service is NUMBER ONE PRIMARY TOP SENIORITY — all other `.bughub` orchestrators defer to it. If it does not exist, the user must be offered the option to re-instate it and its sibling `dbug`, so order is preserved; otherwise many uncontrolled instances risk port-allocation collisions and other hazards.

**IPO-05.5 — Pair placement depth.** Whether a pair may sit at any depth under `~/`, or only as direct subdirectories of it, is OPEN (IPO-OPEN-19). The installers in this spec install the primary pair at the `~/` root by default (Linux) and at the `C:\` root by default (Windows) — but since the evening of 2026-12-10 they also offer the user a choice of another location (IPO-05.7). The default has not changed; the choice is new.

**IPO-05.7 — Choosing another location (added 2026-12-10 evening, PENDING LOCK).** Douglas ruled on 2026-12-10 20:05 GMT that the initialization scripts must give a new user the option to choose an alternative location to install `.bughub` and `dbug`, while leaving the existing pair at the root untouched. The scripts were extended the same evening (IPO-15.10). The rules, in plain words:

1. The root locations stay the safe defaults: `~/dbug` with `~/.bughub` on Linux, `C:\dbug` with `C:\.bughub` on Windows.
2. If the user gives no location, the installer asks in plain words. Pressing Enter takes the root pair; typing another folder takes that folder instead.
3. The pair is always named `dbug` and `.bughub`; only the folder holding them moves. The two folders must sit side by side in one folder, and that folder must already exist.
4. If only one of the two folders is given, the other is taken as its sibling beside it.
5. If the chosen place is not the usual root pair, the installer warns in plain words that the root pair will be left completely untouched, and asks for YES before going on.
6. The delete script takes the same chosen folders. When an alternative location is given, it is physically incapable of deleting the root pair, because it never names it. The delete script must always be given the SAME folders the installer was given, or it deletes the wrong pair.
7. Validation refuses: drive roots; Windows, Program Files, the user's profile and Desktop (Windows); anything inside the root pair unless it IS the root pair; on Linux, anything outside `~/` and anything inside `~/workspace/`.
8. The ports do NOT move with the folders (IPO-OPEN-33). An alternative-location install on a machine where the root pair's services are running would collide on ports 2026 and 5005. The installers now stop before making anything if something already answers on port 2026 (IPO-06.8). The server's own fallback (2020, then 2010, then 2000) still applies if 5005 is busy.
9. The six steps, the ports, the GUID rules, the secrecy rules and the exact confirmations (YES, INITIALIZE IPO REGIME, DELETE IPO REGIME) are unchanged by this extension. The embedded Node orchestrator and Python `server.py` were not rewritten; only the shell wrappers' path handling changed.
10. The alternative-location flow on Windows has not been run anywhere yet — only the Linux equivalent was dry-tested on the VM (bad folders refused; the prompt flow stops cleanly at the confirmation with nothing created and the live tenancy untouched). A Windows run of it is still untested.

**IPO-05.6 — The workspace is not the tenancy.** `~/workspace` is the workspace outside `dbug`. The delete scripts do NOT delete it. The installer does not put tenancy files in it, except that the delete script's optional archive step, if ever switched on, would put copies there (IPO-13.7, IPO-OPEN-30 — see IPO-19.1). The tenancy's own working files live under `dbug/workspace/` (sessions, profile, identity), and the delete script DOES delete those.

---

## IPO-06 — Ports — PENDING LOCK

**IPO-06.1 — The three ports that matter in this phase.** Do not conflate them.

| Port | What listens there | When |
|---|---|---|
| **2026** | The orchestrator (the control service — the program that keeps tenancies in order) | From Step 4 of the install, for as long as the tenancy runs |
| **5005** | Your server, `server.py`, for the UNELEVATED_UBI node | From Step 6 of the install, in the IPO phase only; it is the bootstrap port |
| **2005** | The final anchor for the PRIMARY instance | LATER, not in this phase, and never bound by these scripts |

**IPO-06.2 — Port 2026.** The `.bughub` orchestrator binds port 2026 (Douglas's scaffold ruling, 2026-12-07 ~19:34 GMT). This settles the 2026-versus-19001 flag: the `.ps1` build output said 19001; the installers adapt it to 2026. Health check: `http://127.0.0.1:2026/bughub/v1/health`, which must answer `{"status":"ok"}`. The `bughub.json` file still records `legacy_fallback_port` 19001 as a label; it is not a listening port in this phase.

**IPO-06.3 — Port 5005 first, then fallbacks.** The UNELEVATED_UBI server (`server.py`) binds port 5005 first. If 5005 is already in use, it falls back in order **2020, then 2010, then 2000**, and takes the first port it can bind. The installer reads the port the server actually bound from its log line ("listening on 127.0.0.1:<port>") and probes that port. It never assumes 5005. If the server is on a fallback port, the installer says so in plain words in its log.

**IPO-06.4 — Port 2005 is the final anchor, and it is kept separate.** Port 2005 is the final anchor for the PRIMARY instance of the BUGWORLD project, canonical thereafter — but ONLY later, after the connection has been made and confirmed (Douglas's ruling, 2026-12-09 07:02 GMT). The move from 5005 to 2005 happens LATER, not in these scripts. These scripts never bind 2005. The finalisation sequence (bind 2005, receipt, ping-back, release 5005) is a later step, not yet specified in this spec (IPO-OPEN-17). Other instances do NOT get 2005: they lease ports from the PRIMARY `.bughub` orchestrator as and when the need arises.

**IPO-06.5 — Why the delete scripts check 2005 too.** Both delete scripts check ports 2026, 5005 **and** 2005. The 2005 check is there so that a server which has already moved to its final anchor is also stopped. A port check that only looked at 5005 would miss a transitioned server. Keep the check. (This was confirmed by admin-p's review and by Douglas's 07:02 GMT ruling; the Slack post that announced RUN 8 did not mention 2005 because it reported the IPO-phase install on 5005.)

**IPO-06.6 — Settled anchors.** The 2002/2004 swap is settled (Douglas, 2026-12-05 09:33 GMT, PENDING LOCK at the time, implemented in the installers since): agent-dashboard = 2002, UCI anchor = 2004. The machine registry records UCI at 2004, and the reservation reason says 2004. The Windows installer originally wrote the pre-swap 2002; the change to 2004 is recorded, not silent. The UBI anchor is 2005 (IPO-06.4). The docker-compose port map that still uses the 2001–2012 scheme (orchestrator 2002, agent-dashboard 2003, bugswitch-control 2005, and others) conflicts with these settled rulings; the settled rulings govern for these ports (IPO-OPEN-25).

**IPO-06.7 — Secondary lease range.** The control service's settings record the secondary lease range as 5000 to 5999 (`secondary_lease_range_start` 5000, `secondary_lease_range_end` 5999). The seeded bootstrap lease for 5005 sits in cell 5000–5009 (IPO-12.3). Whether the lease pool should begin at 5030 instead is OPEN (IPO-OPEN-27).

**IPO-06.8 — Port-2026 guard (added 2026-12-10 evening, PENDING LOCK).** Both installers now stop before making anything if something already answers on port 2026. This guard was added with the alternative-location extension (IPO-05.7, IPO-15.10): an install at another location on a machine where the root pair's services are running would otherwise collide on 2026. The guard was verified only by reading the code on the VM — it could not be live-tested there, because RUN 10's services were not answering after the VM rebooted. Port 5005 needs no guard: the server falls back to 2020, then 2010, then 2000 (IPO-06.3).

---

## IPO-07 — Secret codes, environment, user name, protocol version — PENDING LOCK

**IPO-07.1 — Fresh codes every run.** GUID_A, GUID_B and GUID_C are GENERATED FRESH on every run (Douglas's ruling, 2026-12-07 ~19:53 GMT). There are NO default GUID values and NO `--guid-ba` / `--guid-ca` options in either installer. The values `eDE47BT-H6v` and `ayDxEiEh0dN` were WORKED EXAMPLES ONLY, to show how the PTS is built; they must never be used as install values.

**IPO-07.2 — How a code is made.** Each full code is made from 128-bit entropy (16 crypto-random bytes), read as an unsigned little-endian integer, converted to base 63 by repeated division, giving exactly 22 digits, each digit indexing the FSC62+ alphabet. The FSC62+ alphabet is `[a-z, 0-9, A-Z, -]` — small letters a to z, then digits 0 to 9, then capital letters A to Z, then a dash — in exactly that order. The Linux installer does this with embedded Python (`secrets.token_bytes(16)`); the Windows installer does it natively in PowerShell (`RandomNumberGenerator` + `BigInteger` base-63, with a zero byte appended to force unsigned). Both methods produce the same shape of code. This method replaces the char-picking method of the original `initialize_ipo_regime.ps1` (`New-Fsc62Identity`), per Douglas's ruling of 2026-12-07 ~19:53 GMT.

**IPO-07.3 — Public and secret, and the line between them.** This is Douglas's secrecy ruling (2026-12-07 ~19:56 GMT), confirmed by the Windows installer in its own words:

- **SECRET — GUID_A, GUID_B, GUID_C (the full 22-character values).** They appear ONLY in the restricted master vault (`workspace/.secrets/bugworld_session_vault.json`, permission 0600 — readable only by the owner). NEVER print them, NEVER put them in the public record, NEVER log them. The scripts' output refers to them only by role name, never by value. GUID_A is the API key (strictly private); GUID_B and GUID_C are identification codes and also secret.
- **PUBLIC — GUID_BA and GUID_CA (the 11-character base names).** GUID_BA is the first 11 characters of GUID_B; GUID_CA is the first 11 characters of GUID_C. The scripts print them on screen labelled "Public BUGWORLD identity (GUID_BA)" and "Public CLIENT identity (GUID_CA)". GUID_BA goes in the dated public record (with environment, protocol version, peer mode — no full GUIDs, no GUID_CA). Both base names appear in `identity.json`, `guid_ca.json`, the recovery journal, and as directory names (sessions under GUID_BA and under GUID_CA, and GUID_BA in the PTS path).

**IPO-07.4 — Real full-length GUIDs must never be shown in chat or recorded in memory notes.** Only the public 11-character base names may be quoted. Worked examples in this document use made-up values only (for example `Xk7-Qm2PzaB`).

**IPO-07.5 — The base name must be a valid node name, or it is made again.** The SPAS-30 DERIVED rule (SPAS v2 patch, 2026-12-07): for an FSC62+ name, an uppercase letter present means the node type is **superid**; no uppercase letter and at least one numeral means the node type is **openid**; neither means the name is invalid for both types and must be REGENERATED. The generation code enforces this: a GUID_BA with neither an uppercase letter nor a numeral is regenerated, not merely warned about. The same validity check is applied to GUID_C/GUID_CA as an ASSUMPTION — the client node's type is not stated in the patch. The chance of a base name with no uppercase letter is about 1 in 120,000; it is handled by regeneration, not by warning.

**IPO-07.6 — ENV (environment).** ENV is an optional parameter, default `"0"`. Any FSC62++ characters are permissible: `[a-z, 0-9, A-Z, -, _]` — small letters, digits, capitals, dash, underscore (Douglas's ruling, 2026-12-07 ~19:36 GMT). The scripts' old digits-only validation is superseded. ENV is the environment name for the tenancy; 0 is the usual one.

**IPO-07.7 — User name.** The user name is prompted if not supplied, or given with `--user-name <name>` (Linux) or `-UserName <name>` (Windows). It must be 2 to 20 small letters, numbers, a dash or an underscore, lowercased by the script. It makes two display names: `dbug_<name>` for everyday use and `admin_<name>` for admin use. On Windows the prompt defaults from `$env:USERNAME`, lowercased; passing `-UserName` avoids the prompt entirely.

**IPO-07.8 — Protocol version.** The protocol version defaults to `2026`. It is given with `--protocol-version <version>` (Linux) or `-ProtocolVersion <version>` (Windows). It is the rules version the tenancy was built under, and it is recorded in the vault, the public record, the identity file and the journal.

**IPO-07.9 — INSTANCE_ID.** A fresh UUID (a plain universally-unique identifier, made with `randomUUID()`) is generated on every run. It is used for the PRIMARY instance row in the machine database and for the `node_pts` row. It is a plain UUID, not a GUID, and it is not secret.

**IPO-07.10 — GUID_CB and the trusted friend.** GUID_CB is known only to your "trusted friend". If you are the trusted friend of another BUGWORLD instance (another `.bughub` + `dbug` sibling pair in another location, possibly on another machine), you must store their GUID_CB safely and secretly for them only, somewhere you alone can have access to it. It could be needed during the "arbitration" process, managed by the secret-moon service, with the second-foundation service having the duty of oversight. The current understanding, TO CONFIRM, is that GUID_CB is the second 11 characters of GUID_C. OPEN: how a trusted friend is designated; where their GUID_CB is stored; what arbitration is and when it happens; what the two services are. The installers in this spec do NOT cover trusted-friend storage.


---

## IPO-08 — The PTS (Path To Server) — PENDING LOCK

**IPO-08.1 — What the PTS is.** PTS means Path To Server: the file path to a node's server file. For this phase the only PTS that is built is the PTS for the bugworld node UNELEVATED_UBI, whose server file is `server.py`. UNELEVATED_UBI has a PTS. The ELEVATED_UBI node, when it exists, has an APTS (Admin Path To Server), not a PTS (Douglas, 2026-12-09 07:22 GMT). The node in this phase is UNELEVATED because it has not joined any kind of node collective, for example a team (Douglas, 2026-12-09 07:23 GMT). ELEVATED means joined a node collective.

**IPO-08.2 — The memory wall ends at {ENV}.** The path behind the wall is built from the characters of the node's `code_name` — NOT from GUID_BA. GUID_BA is the directory immediately above {ENV}.

**IPO-08.3 — OCCR (Odd Character Count Rule).** OCCR is USER-RULED (Douglas, 2026-12-07; NAMING_AND_ROLES v0.4 patch Rule 7; SPAS-30 doctrine in the SPAS v2 patch 2026-12-07). `code_name` = `base_name` when the base_name length is even; `code_name` = `base_name` + `"-"` when the base_name length is odd. GUID_BA is 11 characters, so its code_name is always GUID_BA + `"-"` (12 characters).

**IPO-08.4 — Char-by-char expansion.** One directory per character of the `code_name`. The derived pair is the last two characters of the `code_name` combined into one directory. Then `mcp/server.py`.

**IPO-08.5 — Worked examples ONLY (made-up values, never install values).** For GUID_BA `eDE47BT-H6v` (11 characters), code_name `eDE47BT-H6v-` (12 characters):

```
~/dbug/superid/eDE47BT-H6v/0/e/D/E/4/7/B/T/-/H/6/v/-/v-/mcp/server.py
```

For GUID_BA `Xk7-Qm2PzaB` (SPAS v2 patch worked example):

```
~/dbug/superid/Xk7-Qm2PzaB/0/X/k/7/-/Q/m/2/P/z/a/B/-/B-/mcp/server.py
```

Agent examples in the same bugworld: `-p` gives `~/dbug/agent/Xk7-Qm2PzaB/0/-/p/-p/mcp/server.py`; `x` gives `~/dbug/agent/Xk7-Qm2PzaB/0/x/-/x-/mcp/server.py`. A dash in the code_name is a character with its own directory (no inserted dash directory).

**IPO-08.6 — Node-type derivation.** The node type is derived from the base name by the SPAS-30 DERIVED rule (IPO-07.5): an uppercase letter present means **superid**; no uppercase letter and at least one numeral means **openid**; neither means the name is invalid and must be regenerated. Precedence, resolved by example: `eDE47BT-H6v` has both uppercase letters and numerals and is typed superid — uppercase decides.

**IPO-08.7 — Case collisions.** One directory per character in a mixed-case alphabet works on Linux (case-sensitive: `A` and `a` are different directories) but `A` and `a` are the same directory on default Windows and macOS filesystems, so PTS paths would merge there. The VM test proceeds with literal characters; the Electron/Tauri build will need a case-folding or hashing strategy (IPO-OPEN-16).

**IPO-08.8 — The PTS is recorded.** The materialized PTS is recorded in the machine database table `node_pts` (all values known, no invention). The activation is NOT recorded in `mcp_activations`: the raw-TCP server has no health endpoint to record, and inventing one would be fabrication (IPO-OPEN-28, IPO-OPEN-15).

---

## IPO-09 — Confirmations and the --okdrr loop — PENDING LOCK

**IPO-09.1 — Installer confirmation 1: YES, only when the control folder is missing.** If `~/.bughub/` (Linux) or `C:\.bughub` (Windows) does not exist, the installer stops and offers to re-instate the primary pair: type `YES` to go ahead, or anything else to stop with nothing changed. If the control folder already exists, there is no YES prompt; the installer says the existing control folder will not be modified and carries on. On Windows the YES answer is trimmed of stray spaces before comparing.

**IPO-09.2 — Installer confirmation 2: INITIALIZE IPO REGIME.** Before anything is made, the installer prints the whole plan (folders, secret-code location, session folders, environment, protocol version, user name, both public codes, display names, control-service address, server port) and asks the operator to type exactly:

```
INITIALIZE IPO REGIME
```

Anything else stops the script safely and changes nothing. On Windows the answer is trimmed of stray spaces before comparing (RUN 3 refused `" INITIALIZE IPO REGIME"` for one leading space; the Linux installer's `read` strips surrounding spaces the same way).

**IPO-09.3 — Delete confirmation: DELETE IPO REGIME.** Before anything is deleted, the delete script prints exactly which two folders will go, and that it will stop the control service and the server, and that it will NOT delete the workspace outside `dbug`, the notes, the installer, or the run logs. The operator must type exactly:

```
DELETE IPO REGIME
```

Anything else stops the script safely and deletes nothing. On Windows the answer is trimmed of stray spaces before comparing.

**IPO-09.4 — --okdrr.** `--okdrr` is the command meaning "Ok delete everything and rerun the script" — the full IPO delete-and-rerun loop (Douglas, 2026-12-09 06:38 GMT). The loop, in order, is:

1. Log the build first (an inventory of the two tenancy folders, kept in `workspace/tools/sh/`).
2. Delete only what the installer built (IPO-13), and verify the state is clean (both folders gone, ports 2026 / 5005 / 2005 free).
3. Rerun the installer from the clean state.
4. No backups, except the script itself and the logs.

`--okdrr` was first used on 2026-12-09 06:38 GMT, for RUN 5. It supersedes any earlier hold/show-first state for that run. Each `--okdrr` is one run: log, delete, verify, rerun.

**Note, 2026-12-10 evening (PENDING LOCK).** Since the alternative-location extension (IPO-05.7), a future `--okdrr` run on the VM must pass `--dbug-root ~/dbug --bughub-root ~/.bughub` explicitly, or the new location prompt will eat the first fed answer. The defaults are unchanged, but the prompt is new. The same applies on Windows: `-DbugRoot C:\dbug -BugHubRoot C:\.bughub` must be passed explicitly when the answers are fed in rather than typed.

**IPO-09.5 — Run it only when Douglas says so.** The installers and the delete scripts run only when Douglas says so. A run without his say-so is not a run in this spec, whatever its log says.

---

## IPO-10 — Dependencies and design — PENDING LOCK

**IPO-10.1 — Dependencies are CHECKED, never installed.** The dependency check runs FIRST, before anything else is done. If something is missing the script stops and says, in plain words, which thing it is, what it is in one simple sentence, and exactly how to get it. No sudo, no package-manager installs — that needs Douglas's say-so. Nothing is installed for the user.

**IPO-10.2 — Linux requirements.** bash (the shell the script runs in); python3 (the language the installer uses to make the secret codes and build the server's path); node version 22.5 or newer, with `node:sqlite` built in (the program that runs the control service); npm (installs the control service's extra pieces; it comes with Node.js); git (the tool for getting code from the internet — the Linux installer checks for it but never calls it; whether to keep the check is OPEN, IPO-OPEN-31, see IPO-19.7); curl (a small tool for checking that a web address answers, used for the health checks). Verified on the VM on 2026-12-07: Python 3.12.3, Node v24.22.1, npm 10.9.4, git; `node:sqlite` works.

**IPO-10.3 — Windows requirements.** PowerShell 7 (recommended, run as a file with `pwsh -File <path>`); Node 22.5 or newer with `node:sqlite`; npm; Python 3 (checked as `python`, then `python3`, then `py` — `python` is what worked on a test machine); git (checked, same question as IPO-10.2). `curl` is NOT required on Windows: health checks use `Invoke-RestMethod`. The installer itself needs Node, Python 3 and PowerShell 7 in place before it runs — the same as running the `.ps1` by hand.

**IPO-10.4 — Design: "make this easy for new users like me" (Douglas, 2026-12-07 ~20:07 GMT).** New users may not know very much about how to run a script or install dependencies. So:

1. Plain words on screen. No unexplained jargon in anything the user reads. Where a technical term must appear (GUID_BA, PTS, orchestrator), its plain meaning is given in the same line the first time it appears.
2. Safe defaults everywhere. ENV 0, paths under `~/` (Linux) or `C:\` (Windows), ports 2026 and 5005. A new user can accept every default and still get a working tenancy.
3. One run, one tenancy. The script takes the user through the six steps in order and says what it just did and what happens next.
4. No bare errors. Every failure or halt says, in plain words, what went wrong and what the user should do next.
5. Dependencies are CHECKED, never installed (IPO-10.1).

**IPO-10.5 — How to run it (Linux, one command, nothing to work out first).** Open a terminal, go to the folder holding the file, then run `./initialize_ipo_regime.sh`. Press Enter to accept every default: environment 0, folders under `~/`, the control service on port 2026, the server on port 5005 (or the first free fallback port: 2020, 2010, 2000). The operator is asked for a user name and to type the words `INITIALIZE IPO REGIME` to confirm. That is all. One run makes one tenancy.

**IPO-10.6 — How to run it (Windows).** With PowerShell 7, as a file: `pwsh -File C:\dbug\workspace\tools\ps1\initialize_ipo_regime.ps1`, or with options, for example `pwsh -File <path> -UserName douglas`. The same confirmations apply (IPO-09). The script must be run as administrator on the clean test machine: it writes to `C:\` and runs `icacls`, which need admin rights, and the wrapper has no elevation check (IPO-15.8, IPO-19.9).

---

## IPO-11 — Never overwrite; permissions — PENDING LOCK

**IPO-11.1 — Existing files are never overwritten.** This is kept from the `.ps1` build script's `New-TextFile` behaviour and is a rule in both installers: if a file already exists, the installer warns "File already exists and was not overwritten" and leaves it alone. An existing `.bughub` control plane is never modified — only missing files and directories are created. An existing `dbug` root does NOT cause a refusal (the `.ps1` refusal on an existing `dbug` root is superseded by the scaffold, which materializes into the existing `~/dbug/`).

**IPO-11.2 — The one deliberate exception.** A small number of files are written fresh on every run by design, because an old copy must never be reused: on Windows, `initialize-bugbase.json` is written with `Write-TextFile` (always writes) instead of `Write-NewFile`. Its own comment says so. The seed config and record-PTS config are likewise written fresh each run because they hold this run's GUIDs.

**IPO-11.3 — Linux permissions.** Restricted directories are chmod 700 (readable, writable and enterable only by the owner); restricted files are chmod 600 (readable and writable only by the owner). The master vault, the journal and the session config files are restricted. This mapping from Windows `icacls` to Linux chmod 700/600 is the obvious one but was NOT ruled (IPO-OPEN-07).

**IPO-11.4 — Windows permissions.** Restricted files and folders are locked to the current user with `icacls` where possible: folders `$($env:USERNAME):(OI)(CI)F`, files `$($env:USERNAME):F`. If `icacls` fails, the script warns and carries on with default permissions. The `$()` form matters: in `"$env:USERNAME:(OI)(CI)F"` PowerShell reads the colon as part of the variable reference, so the name comes out empty and `icacls` receives only `"(OI)(CI)F"` (or `""` for files) — that was the RUN 7 finding, fixed the same day. Whether `icacls` lockdown is the right Windows equivalent of chmod 600/700, or whether restricted files should simply be written with default permissions, is OPEN (IPO-OPEN-07, IPO-19.6).

**IPO-11.5 — What the installer never deletes.** Nothing is deleted by the installer. Deletion is the delete script's job alone (IPO-13).

---

## IPO-12 — Initialization: the six steps — PENDING LOCK

The two installers run the same six steps, in the same order. The section headings are the same in both. What follows is the Linux installer as the authority, with the Windows differences noted where they occur.

### IPO-12.0 — Before Step 1: dependency check, GUIDs, user name, plan — PENDING LOCK

**IPO-12.0.1 — Dependency check first.** Before anything else, the installer checks for the dependencies in IPO-10 and for Node 22.5 or newer with `node:sqlite`. If Node is older, or `node:sqlite` is missing, it stops in plain words and changes nothing.

**IPO-12.0.2 — Fresh codes.** GUID_A, GUID_B and GUID_C are generated fresh (IPO-07.1–IPO-07.2). GUID_BA and GUID_CA are taken as their first 11 characters. The base names are checked against the SPAS-30 DERIVED rule (IPO-07.5) and regenerated until valid. A fresh INSTANCE_ID (plain UUID) is generated for the database rows.

**IPO-12.0.3 — ENV, user name, timestamps.** ENV is resolved (default 0, FSC62++ only, spaces stripped; anything else stops the script). The user name is resolved (prompted if not supplied, 2–20 lowercase `[a-z0-9_-]`). Timestamps are taken in UTC (ISO-8601 and a file-stamp form). The machine name is taken from the hostname.

### IPO-12.1 — Step 1 of 6: Checking the main control folder — PENDING LOCK

**IPO-12.1.1 — If the control folder is missing.** The installer says, in plain words, that there is no main control folder yet, that without it there is no main control service ("the biggest brother") to keep tenancies in order, and that their port numbers could clash. It offers reinstatement: "Shall I make it now, together with your tenancy folders? Type YES to go ahead, or anything else to stop (nothing will be changed)." If the answer is not exactly `YES`, it prints "Understood — nothing has been changed. If you change your mind, run the installer again and answer YES." and exits 1 with no changes made. What the installer does if the user declines re-instatement is otherwise UNRULED (IPO-OPEN-18): the current behaviour is to print a warning and exit 1 with no changes made, and that behaviour is recorded here, not decided.

**IPO-12.1.2 — If the control folder already exists.** The installer says a main control folder already exists, checks for its markers (`config/bughub.json`, `db/bugbase.db`, a `services` folder) and says whether it looks like a control folder it recognises, and says in plain words: "This script will not overwrite any file that is already there. Only missing folders and files will be created. Your tenancy can still be set up safely."

**IPO-12.1.3 — If the tenancy folder already exists.** The installer says the tenancy folder already exists and the tenancy will be set up inside it, and files already there will not be overwritten.

**IPO-12.1.4 — The plan, printed before the confirmation.** The installer prints, in order: the tenancy folders' location; the control service folders' location; the working files; the secret codes' locked location; the session folders; the environment; the rules version (protocol version); the user name; the tenancy's public code (GUID_BA); the public client code (GUID_CA); the display names `dbug_<name>` and `admin_<name>`; the control service address `http://127.0.0.1:2026/bughub/v1/health`; the server port (5005 first, falling back to 2020, then 2010, then 2000); and whether the main control folder already exists (its files will not be changed) or will be created. It then lists, in order, what it will do: (1) make the tenancy's folders and secret codes; (2) install and start the control service on port 2026; (3) build the server's path (the PTS) and start the server on port 5005 (or the first free fallback). It says it will not switch on peer mode, and it will not overwrite any file that already exists.

**IPO-12.1.5 — The confirmation.** Then the words `INITIALIZE IPO REGIME` (IPO-09.2). Only an exact match proceeds.

### IPO-12.2 — Step 2 of 6: Making the tenancy's folders — PENDING LOCK

**IPO-12.2.1 — Folders made.** Under `dbug/workspace/`: `sessions/`, `sessions/{GUID_BA}/{ENV}/config`, `sessions/{GUID_BA}/{ENV}/db`, `sessions/{GUID_BA}/{ENV}/logs`, `sessions/{GUID_CA}/{ENV}/config`, `sessions/{GUID_CA}/{ENV}/db`, `sessions/{GUID_CA}/{ENV}/logs`, `.secrets/` (restricted, 0700) and `.secrets/.archive/` (restricted). No `channel/` tree is created (IPO-OPEN-05).

**IPO-12.2.2 — Safety journal.** A recovery journal is written BEFORE any mutation, with status `in_progress`, at `workspace/.secrets/.archive/ipo-regime-journal-<timestamp>.json` (restricted, 0600). It records the operation, status, started time, machine name, both roots, environment, protocol version, user name, both public codes, whether a `.bughub` already existed, that services are to be installed, that peer mode is off, and four flags (`bughub_created`, `orchestrator_started`, `ubi_pts_materialized`, `ubi_server_started`) that start false. It is rewritten at the end with status `completed` and a completion time. The journal is a note of what the run did, so it can be undone if needed.

**IPO-12.2.3 — Master vault and public record.** The master vault is written at `workspace/.secrets/bugworld_session_vault.json` (schema v2, restricted 0600). It holds the full GUID_A, GUID_B and GUID_C, both public codes, environment, protocol version, client user name, client profile schema version 1, and `peer_mode_enabled: false`. The dated public record is written at `workspace/.secrets/bugworld_session_<timestamp>.json` (schema v1, not restricted). It holds only the public tenancy code GUID_BA, with environment, protocol version and peer mode — no full GUIDs, no GUID_CA.

**IPO-12.2.4 — Session files.** The GUID_CA pointer is written at `sessions/{GUID_BA}/{ENV}/config/guid_ca.json` (schema v1: GUID_CA and created time). The peer-channel identity is written at `sessions/{GUID_BA}/{ENV}/config/identity.json` (schema v2: machine name, both public codes, environment, protocol version, dbug root, listen host `127.0.0.1`, listen port **0**, peer mode off, created and updated times). Listen port 0 and peer mode off mean peer mode is disabled in this phase. The identity file is placed in the BA session config per the scaffold; the `.ps1` channel tree is not created (IPO-OPEN-05).

**IPO-12.2.5 — Profile and the empty checklist.** The client profile is written at `sessions/{GUID_CA}/{ENV}/config/client_profile.json` (schema v1: created time, user name, `dbug_<name>` and `admin_<name>` display names, theme `dark`, notifications on). The empty IPO marker files are written at `sessions/{GUID_BA}/{ENV}/config/ata_state.json` and `sessions/{GUID_CA}/{ENV}/config/ata_state.json` — both empty, on Linux. The marker's mere existence says the tenancy is in the IPO regime phase; later, at the transition, it is deleted. On Windows only the CA copy is written (IPO-14.1). A session database file is also created at `sessions/{GUID_BA}/{ENV}/db/bugbase.db` with the `initialize_bughub.ps1` schema; what that session database is for, and whether there is one database or two, awaits Douglas's ruling (IPO-OPEN-02).

**IPO-12.2.6 — Step 2 ends.** "Done: your tenancy's folders, secret codes and profile are made. Next: the control service's folders and files."

### IPO-12.3 — Step 3 of 6: Making the control service's folders — PENDING LOCK

**IPO-12.3.1 — Folders made.** Under `.bughub/`: `config/`, `db/`, `logs/`, `runtime/`, `.archive/`, `.archive/downloads/` (immutable provenance), `src/`, `src/config/`, `src/routes/`, `src/.archive/`. The `db/`, `logs/` and `runtime/` folders are created although the scaffold omits them: the scaffold's omission is recorded, and the folders are needed because the ported orchestrator's `config.js` throws unless `<bughub>/db/bugbase.db` exists, and because `initialize_bughub.ps1` and `conform_bughub_layout.ps1` expect `logs/` and `runtime/` (IPO-OPEN-02).

**IPO-12.3.2 — Settings: config/bughub.json.** Written at `.bughub/config/bughub.json`, schema version 1, following the live v1 layout (IPO-OPEN-04, resolved for this phase): an `orchestrator` block with `year_port` 2026 and a rollover (new year port 2027, real instant `2027-02-06T00:00:00Z`, prior year port 2026, source `local_config`, grace 7 days), `legacy_fallback_port` 19001, `port_class` `machine_control_plane`; a `database` block (driver `node:sqlite`); a `control` block (listen host `127.0.0.1`, listen port 2026, API prefix `/bughub/v1`); a `port_doctrine` block (secondary lease range 5000–5999, unpromoted UCI port 2004, unpromoted UBI port 2005); and a `primary_bugworld` block (uniqueness check on, root the dbug folder, authenticity check on). The v2-candidate shape (schema version 2, UCI 2002, UBI 2008, peer_api 2007, placeholder rollover instant) was NOT adopted: it contradicts settled rulings.

**IPO-12.3.3 — Database plan and the machine database.** The database plan is written at `.bughub/runtime/bugbase-schema.sql`, a port of `New-BughubSchemaFile` from `initialize_bughub.ps1`, with the v2 corrections: `bugworld_instances` follows the live database shape (IPO-OPEN-12, resolved in v2), `port_allocations` carries `block_id`, and the UCI anchor in the machine registry insert is 2004, the settled post-swap value. The machine database is created at `.bughub/db/bugbase.db` with the `initialize_bughub.ps1` schema and initializer (`runtime/initialize-bugbase.js`, run through Node with `initialize-bugbase.json`). The initializer's SQL uses single-quoted string literals throughout (`datetime('now')`, `type = 'table'`): the double-quoted forms failed on this VM's SQLite, which reads double-quoted strings as column names (IPO-15.2).

**IPO-12.3.4 — The thirteen tables.** The machine database has exactly 13 tables:

| Table | What it holds |
|---|---|
| `machine_registry` | This machine, its roots, its foundation and control ranges, UCI 2004, UBI 2005, orchestrator 2026 |
| `bugworld_instances` | Tenancy instances: id, name, root path, is_primary, GUID_BA, GUID_CA, status (default `registered`, no restrictive CHECK), workspace root, protocol version, health, registered/heartbeat/deregistered times |
| `port_allocations` | One row per leased port, with `block_id`, mode, lease state |
| `port_allocation_blocks` | One row per 10-port cell (block), with mode and lease state |
| `orchestration_links` | Links between this orchestrator and others, with connection state |
| `lifecycle_events` | Events in an instance's life (for example the bootstrap lease being seeded) |
| `port_reservations` | Reserved port ranges, with scope, owner, authority and reason |
| `node_pts` | Materialized PTS rows (the server's path, its node, its type) |
| `mcp_activations` | MCP activations — NOT written in this phase (IPO-OPEN-28) |
| `cassette_provenance` | Cassette provenance — copied from the `.ps1`, unused in this phase (IPO-03.2.1) |
| `acquisition_artifacts` | Acquisition artifacts — copied from the `.ps1` |
| `acquisition_provenance_archive` | Acquisition provenance archive — copied from the `.ps1` |
| `early_ipo_gates` | Early IPO gates — not recorded in this phase (gate semantics unspecified) |

**IPO-12.3.5 — The bootstrap lease is seeded.** After the machine database is created, a seeder (`runtime/seed-ipo-bootstrap-lease.js`, run with `seed-ipo-bootstrap-lease.json`) records the 5005 bootstrap lease from the beginning, per Douglas's ruling of 2026-12-07 ~21:22 GMT ("hard-code the prior lease agreement into a table in bugbase.db using the initialization script from the beginning") and the v2 working draft's "UBI on the leased 5005": one PRIMARY instance row (matched by root path), one block row for cell 5000–5009 (mode `ipo_bootstrap`), one allocation row for port 5005 (service `ubi-bootstrap`), one `lifecycle_events` row. Idempotent: a second run leaves an existing active 5005 lease alone. The block mode name `ipo_bootstrap` is admin-p's suggestion (2026-12-07 ~21:30 GMT), NOT a ruling (IPO-OPEN-23). The seeded lease makes the cellular allocator skip cell 5000–5009 in practice, so 5005 is protected.

**IPO-12.3.6 — The orchestrator files.** The installer writes, under `.bughub/src/`: `service.manifest.json` (its literal `"<BUGHUB_ROOT>"` placeholder is replaced with the real database path — on Linux `~/.bughub/db/bugbase.db`; on Windows the real `C:\.bughub\db\bugbase.db` with backslashes doubled for JSON), `package.json` (`"type": "commonjs"` — the real package says `"type": "module"`, under which the CommonJS orchestrator cannot load at all, because `require` is not defined in ES module scope; the change is documented here, not silent), `config/defaults.json`, `config.js` (service root resolved as `<bughub>/src`, not `<bughub>/services/orchestrator`; the manifest "entry" is `main.js`, not `src/main.js`; the package scripts are `node main.js` and `node main.js --dry-run`), `database.js` (with the real migration), `logger.js` (writes JSON lines to stdout; the manifest declares logging `winston-daily-rotate` but no winston dependency is installed — IPO-OPEN-13), `portAllocator.js` (the REAL cellular port allocator: 10-port cells, live bind checks, any count 1–1000, contiguous rejected), the five route files under `src/routes/` (`healthRoutes.js`, `machineRoutes.js`, `reservationRoutes.js`, `instanceRoutes.js` — the REAL file, register with reconcile, heartbeat, deregister, list, get — and `leaseRoutes.js` — the REAL file, taking `(router, config, portAllocator)`, all five lease routes restored), `serviceFactory.js` (implementation B, CommonJS, no extra pieces; the factory passes `config` and awaits async handlers, as the real factory does), and `main.js`. Implementation A (the standalone Express `main.js`) is NOT built: it needs the `express` package, hardcodes Windows paths, and its `/bootstrap/authorize` gate needs tiangan-core, which does not exist in this phase (IPO-OPEN-29).

**IPO-12.3.7 — Session database.** A session database is created at `sessions/{GUID_BA}/{ENV}/db/bugbase.db` with the same schema. Its intended contents are PENDING LOCK (IPO-OPEN-02).

**IPO-12.3.8 — Step 3 ends.** "Done: the control service's folders and files are written. Next: installing its extra pieces and starting it."

### IPO-12.4 — Step 4 of 6: Installing the control service's extra pieces — PENDING LOCK

**IPO-12.4.1 — npm install.** In `.bughub/src/`, `npm install` runs. There are no dependencies to install (`package.json` dependencies are `{}`), so this is normally quick. On a test machine in Windows RUN 3 it took 4 minutes for zero dependencies ("up to date, audited 1 package in 4m") on a 6.9 GB machine: slow, not stuck. In Windows RUN 7 it took 2 seconds. If `npm install` fails, the installer stops in plain words and says to check the internet connection and run it again.

**IPO-12.4.2 — Dry run.** Still in `.bughub/src/`, `node main.js --dry-run` runs. It must pass. If it does not, the installer stops in plain words and says not to try to start the service by hand. The dry run is the test that the control service starts cleanly without starting it.

**IPO-12.4.3 — Start.** The orchestrator is started in the background (`nohup node main.js` on Linux; `Start-Process -WindowStyle Hidden` on Windows, with stdout and stderr sent to SEPARATE files — `orchestrator.log` and `orchestrator-error.log` — because PowerShell's `Start-Process` refuses to send both to the same file). Its process number (PID) is written to `.bughub/runtime/orchestrator.pid`, with no trailing newline. Its log is at `.bughub/logs/orchestrator.log`.

**IPO-12.4.4 — Health check.** The installer tries the health address `http://127.0.0.1:2026/bughub/v1/health` up to 30 times, 1 second apart (Linux: `curl`; Windows: `Invoke-RestMethod`). It must answer. If it does not answer within 30 seconds, the installer stops in plain words and points at the orchestrator log. On success it says: "The control service answers: http://127.0.0.1:2026/bughub/v1/health".

**IPO-12.4.5 — Step 4 ends.** "Next: building your server's path."

### IPO-12.5 — Step 5 of 6: Building the server's path (the PTS) — PENDING LOCK

**IPO-12.5.1 — Build the PTS.** The PTS is built by embedded Python on Linux (delimited `PTS-PYTHON-BEGIN` / `PTS-PYTHON-END`, so it can be extracted and tested on its own) and natively in PowerShell on Windows, by the same rules (IPO-08): memory wall ends at {ENV}; code_name from the base name by OCCR; one directory per code_name character; derived pair from the last two characters; then `mcp/server.py`. The directories are created as needed. The installer says: "Your server's path is built: <PTS path>".

**IPO-12.5.2 — Record the PTS.** The materialized PTS is recorded in the machine database table `node_pts` (via `runtime/record-pts.js` with `record-pts.json`; the node type is derived from GUID_BA by the same SPAS-30 rule the PTS builder uses). The installer says: "Your server's path is recorded." If recording fails, the installer stops in plain words. The activation is NOT recorded in `mcp_activations` (IPO-08.8).

**IPO-12.5.3 — Step 5 ends.** "Next: writing and starting your server."

### IPO-12.6 — Step 6 of 6: Writing the server's file — PENDING LOCK

**IPO-12.6.1 — server.py, the file.** `server.py` is written to the PTS path (IPO-08), made executable on Linux (`chmod +x`; skipped on Windows, where it has no equivalent), and checked with `python3 -m py_compile`. If it does not check out, the installer stops in plain words and says this is a fault in the installer itself, not in anything the operator did, and not to edit the file by hand. The installer says: "Your server's file is written and checks out: <PTS path>".

**IPO-12.6.2 — server.py, the protocol.** This is NOT standard MCP JSON-RPC. It is a plain TCP server. Each message is a JSON object with a 4-byte big-endian length in front of it, and each reply is sent back the same way (a 4-byte length, then JSON). One connection carries one message; the server answers and closes the connection. It listens on 127.0.0.1 only. Any message gets `{"status": "ok", "port": <bound port>}`. A message with action `"FORCE_ATA_CLI"` gets `{"status": "ata_complete", "port": <bound port>}` instead. That action is copied verbatim from the real `dsa_1` server file; what it means for this node is UNVERIFIED. Which actions this node needs beyond `FORCE_ATA_CLI` is UNVERIFIED, and whether the server should listen on 127.0.0.1 only or on `BUGWORLD_HOST=0.0.0.0` is UNVERIFIED (IPO-OPEN-01).

**IPO-12.6.3 — server.py, the one fix.** The file is adapted from the real `dsa_1` server file (`C:\dbug\team\8nrFLQ2s1Yp\0\000000\dsa_1\mcp\server.py`, uploaded by Douglas 2026-12-07). One fix was made and is flagged here: the original file stopped the whole server when a connection arrived empty (`"if not d: break"`). Here an empty connection is simply closed and the server keeps serving. Nothing else about the protocol was changed.

**IPO-12.6.4 — Start.** The server is started in the background (`nohup python3 -u <PTS path>` on Linux; `Start-Process -WindowStyle Hidden` on Windows, stdout to `ubi-server.log`, stderr to the separate `ubi-server-error.log`). Its process number is written to `.bughub/runtime/ubi-server.pid`. Its log is at `sessions/{GUID_BA}/{ENV}/logs/ubi-server.log` on Linux (the Windows log paths are named in the same words by the Windows script). The installer says: "Your server is running".

**IPO-12.6.5 — Which port did it bind?** The installer reads the bound port from the server log line "listening on 127.0.0.1:<port>", waiting up to 30 seconds, 1 second at a time. If the log line never appears, it stops in plain words and points at the server log. If the bound port is not 5005, it warns in plain words that 5005 was already in use and the server is on the fallback port instead.

**IPO-12.6.6 — Probe.** The installer probes the server with a small temporary program: it opens a TCP connection to 127.0.0.1 on the bound port, sends an empty JSON object `{}` framed with its 4-byte length, reads the 4-byte reply length and the reply body, and checks the reply is `{"status": "ok", "port": <bound port>}`. It tries up to 30 times, 1 second apart. If the server does not answer within 30 seconds, the installer stops in plain words and points at the server log. On success it says: "Your server answers on port <bound port>". It then checks the control service answers at 2026 again; if it cannot be reached, the installer stops in plain words. On success it says: "The control service answers at 2026".

**IPO-12.6.7 — Completion.** The safety journal is rewritten with status `completed` and a completion time. The installer prints:

```
DONE - YOUR TENANCY IS READY
```

and then, in plain words, what the operator now has: their own tenancy, with its own secret codes (locked away), its own folders, a control service on port 2026, and their server on the bound port. It lists: tenancy folders, control service folders, public code GUID_BA, public client code GUID_CA, user name, environment, rules version, control service address (with its PID file), server address (with its PTS path and PID file), master vault path, profile path, checklist paths (the two `ata_state.json` files), control service database path, tenancy database path, and "Peer mode: off". It then says how to stop the two programs when done: `kill $(cat <bughub>/runtime/ubi-server.pid)` (stops the server) and `kill $(cat <bughub>/runtime/orchestrator.pid)` (stops the control service) — on Windows, `Stop-Process` with the same PID files, not `kill`.


---

## IPO-13 — Deletion: taking a tenancy down — PENDING LOCK

Deletion is deterministic: it deletes exactly what the installer created, in a fixed order, and then proves the state is clean. It deletes only the two folders in IPO-13.1 (Linux) or IPO-13.8 (Windows) and everything inside them. It does not delete anything else.

### IPO-13.1 — Linux: what is deleted — PENDING LOCK

Exactly two folders and everything inside them:

- `~/dbug` — the tenancy (folders, secret codes, sessions, profile, identity, including `~/dbug/workspace`)
- `~/.bughub` — the control folder (settings, database, service files, logs, runtime)

### IPO-13.2 — Linux: what is NOT deleted — PENDING LOCK

The Linux delete script does NOT delete `~/workspace` (the workspace outside `dbug`), the operator's notes, the installer itself, or any run logs in `workspace/tools/sh/`. It makes no backups (IPO-13.7 is the one optional exception, and it is OFF).

### IPO-13.3 — Linux: safety guards before anything is deleted — PENDING LOCK

1. **Exact-path guards.** The two paths must be exactly `~/dbug` and `~/.bughub`, and not empty. Any other value stops the script with "STOPPED: unexpected tenancy folder" or "STOPPED: unexpected control folder". This guards against a typo ever deleting the wrong folder.
2. **Tool check.** The script stops if neither `ss` nor `netstat` exists, so the port checks can never report a port as free merely for lack of a tool.
3. **Confirmation.** The words `DELETE IPO REGIME` (IPO-09.3). Anything else stops the script safely and deletes nothing.

### IPO-13.4 — Linux: stopping the services — PENDING LOCK

The script stops the two services first, using the process numbers (PIDs) the installer itself recorded:

- `.bughub/runtime/orchestrator.pid` — the control service, port 2026
- `.bughub/runtime/ubi-server.pid` — the server, port 5005

Before killing a recorded PID, it checks the PID really belongs to this tenancy (`pid_is_ours`): the process's command line (`/proc/<pid>/cmdline`) must name `~/dbug/` or `~/.bughub/`, OR its working directory (`/proc/<pid>/cwd`) must be `~/dbug`, `~/.bughub`, or inside one of them. A stale PID file after a reboot must NEVER kill an unrelated process: a reused PID (for example PID 1, or systemd, with working directory `/`) fails this check and is skipped, with a printed note saying the PID is not ours. The command line alone is NOT enough proof for the orchestrator — in live RUN 5 the orchestrator's command line was `node main.js` (with no `~` in it) and its working directory was `~/.bughub/src`, so its working directory is the proof. The server's command line in RUN 5 was `python3 -u ~/dbug/superid/.../server.py`, which does name the tenancy.

Each service is asked to stop politely (`kill <pid>`), waited for up to 10 seconds, and only then stopped firmly (`kill -9 <pid>`). If it still will not stop, the script stops with "STOPPED: <label> would not stop. Please look before deleting anything." and deletes nothing.

### IPO-13.5 — Linux: the ports — PENDING LOCK

After the PID files are handled, the script checks ports 2026, 5005 and 2005 in turn. If a port is still busy, it finds who holds it. If the holder passes the `pid_is_ours` check, it is stopped. If the holder is anything else, the script stops with "STOPPED: port <port> is held by something that is not ours. Please look before deleting anything." and deletes nothing. If a port is still busy after that, it stops the same way. There is NO blanket `fuser -k` in this script: a busy port is listed and the script stops and tells the operator to look, unless the holder is proven to be ours. The one mention of `fuser -k` in the script is a header comment saying there is no blanket `fuser -k`.

### IPO-13.6 — Linux: delete, then prove clean — PENDING LOCK

The two folders are deleted with `rm -rf -- <path>` (or reported "Already gone" if a folder is already absent). Then the script proves the state is clean: if either folder is still there, it stops; if any of ports 2026, 5005 or 2005 is still busy, it stops. Only then it prints: "Done. Both folders are gone and no services are running. A fresh installer run will start clean."

### IPO-13.7 — Linux: the optional archive step — OFF — PENDING LOCK

The Linux delete script contains an optional archive step, OFF by default, switched on only with `ARCHIVE=1`. When on, it copies `.bughub/logs` and each session's `config` into its OWN subfolder under `workspace/tools/sh/archive-<timestamp>/` — logs and config only, NEVER the `.secrets` vault. If any copy fails, it stops before deleting. This step conflicts with the standing rule "do not make backups except the script itself and the logs" — Douglas must rule on it before this step is ever switched on (IPO-OPEN-30, IPO-19.1). The draft header once claimed `--dry-run` and a `/proc` executable check that were NOT in the script body; those claims were removed at promotion rather than shipped false, and they are not claimed here.

### IPO-13.8 — Windows: what is deleted — PENDING LOCK

Exactly two folders and everything inside them:

- `C:\dbug` — the tenancy (folders, secret codes, sessions)
- `C:\.bughub` — the control folder (settings, database, service files)

It does NOT delete the workspace, the notes, the installer itself, or any run logs. Those are kept on purpose. It makes no backups.

### IPO-13.9 — Windows: safety guards — PENDING LOCK

1. **Exact-path guards.** The two paths must be exactly `C:\dbug` and `C:\.bughub`, and not empty. Any other value stops the script.
2. **Confirmation.** The words `DELETE IPO REGIME` (IPO-09.3), trimmed of stray spaces before comparing. Anything else stops the script safely and deletes nothing.
3. **Where to keep the file.** Keep the delete script OUTSIDE the two folders it deletes, for example on the Desktop next to the installer. If it lived inside `C:\dbug`, deleting `C:\dbug` would delete the script itself mid-run.

### IPO-13.10 — Windows: stopping the services — PENDING LOCK

The script stops the two services using the process numbers the installer itself records (`C:\.bughub\runtime\orchestrator.pid` and `C:\.bughub\runtime\ubi-server.pid`). A recorded process number is only stopped after checking it really is the service: its command line (from `Win32_Process`) must name the service's own files — the orchestrator's command line must name the orchestrator, the server's must name the server. A reused number belonging to another program is never stopped. Each service is asked to stop politely (`Stop-Process`), waited for up to 10 seconds, and only then stopped firmly (`Stop-Process -Force`). If it still will not stop, the script stops with a fatal message and deletes nothing. `return` / `throw` are used instead of `exit`, so pasting the script into the console line by line cannot close the terminal.

### IPO-13.11 — Windows: the ports — PENDING LOCK

After the PID files are handled, the script checks ports 2026, 5005 and 2005 in turn. If a port is still busy, it does NOT stop whatever is holding it. It stops and tells the operator which process holds the port, so the operator can look before deleting anything. This is the one deliberate difference from the Linux delete script: the Linux script force-stops a holder that passes its ownership check; the Windows script never does (IPO-14.4).

### IPO-13.12 — Windows: delete, then prove clean — PENDING LOCK

The two folders are deleted with `Remove-Item -LiteralPath <path> -Recurse -Force` (or reported already gone). Then the script proves the state is clean: if either folder is still there, it stops; if any of ports 2026, 5005 or 2005 is still busy, it stops with the holder's process number. Only then is the state clean and a fresh installer run safe to start.

---

## IPO-14 — Windows and Linux: the honest differences — PENDING LOCK

These differences are real, recorded, and not defects to be fixed silently. Where a difference comes from a Douglas ruling, the ruling is named. Where it is an open question, the open item is named.

| # | Matter | Linux | Windows | Status |
|---|---|---|---|---|
| 14.1 | IPO marker (`ata_state.json`) | TWO empty copies: BA session config AND CA session config | ONE empty copy only: CA session config | Ruled difference (Douglas, 2026-12-09 07:32 GMT): in reality ONLY ONE version should exist, in one location or the other. The file's mere existence says the tenancy is in the IPO regime phase; later, at the transition, it is deleted. The Linux installer still makes both copies; the Windows installer follows the ruling. Whether the Linux installer should change to match is IPO-OPEN-32 — see IPO-19.2. (Note: the `.ps1` launcher script builds two versions just for convenience, as a simulation of what should happen in a real use case. That is a simulation extra, not the rule.) |
| 14.2 | Permissions | chmod 700 (restricted directories) / 600 (restricted files) | Best-effort `icacls`, current user only; warns and carries on with default permissions if it fails | Mapping NOT ruled (IPO-OPEN-07) |
| 14.3 | icacls form | Not applicable | Folders `"$($env:USERNAME):(OI)(CI)F"`, files `"$($env:USERNAME):F"` — the `$()` ends the variable before the colon (IPO-11.4) | Fixed in Windows RUN 7 pass |
| 14.4 | Busy port held by an unrelated process | Kills the holder ONLY if it passes `pid_is_ours` (IPO-13.5); otherwise stops | Never stops the holder; stops and names it (IPO-13.11) | Deliberate difference, recorded, not a defect |
| 14.5 | Stale PID after a reboot | `pid_is_ours` checks cmdline OR cwd; a reused PID fails and is skipped | Command-line check (`Win32_Process`); a reused number is never stopped | Same rule, different mechanism |
| 14.6 | PTS construction | Embedded Python (delimited so it can be extracted and tested alone) | Native PowerShell, same OCCR / SPAS-30 / derived-pair rules | Same rules, different language |
| 14.7 | Health checks | `curl` (required dependency) | `Invoke-RestMethod` loops (30 attempts, 1 second apart); `curl` not required | Same checks, different tool |
| 14.8 | Starting services | `nohup … &`, stdout and stderr to the same log (`>> log 2>&1`) | `Start-Process -WindowStyle Hidden`, stdout and stderr to SEPARATE files (`orchestrator.log` / `orchestrator-error.log`, `ubi-server.log` / `ubi-server-error.log`) — PowerShell refuses same-file redirection | Same services, different launcher rules |
| 14.9 | Fatal stops | `exit 1` (with `set -euo pipefail`) | `throw` (never bare `exit`; a pasted `exit` would close the terminal) | Same effect, different shell safety |
| 14.10 | JSON paths | Forward slashes; no escaping problem | Every Windows path interpolated into a generated JSON file is backslash-doubled first (RUN 1 fix); raw backslashes are invalid JSON | Fixed in Windows RUN 1 pass |
| 14.11 | GUID generation | Embedded Python, `secrets.token_bytes(16)`, base-63 | Native .NET, `RandomNumberGenerator` + `BigInteger` base-63, zero byte appended to force unsigned | Same shape of code |
| 14.12 | User-name default | Defaults from `$USER` (lowercased) | Defaults from `$env:USERNAME` (lowercased); `-UserName` avoids the prompt entirely | Same rule, different default source |
| 14.13 | `chmod +x server.py` | Done | No Windows equivalent; skipped | Not a difference in behaviour |
| 14.14 | Server log location | `sessions/{GUID_BA}/{ENV}/logs/ubi-server.log` | Named in the same words by the Windows script (stdout to `ubi-server.log`, errors to `ubi-server-error.log`) | Same pattern |
| 14.15 | Archive step in delete script | Optional, OFF by default (`ARCHIVE=1` only) | None — the Windows delete script makes no backups and has no archive step | Linux-only open item (IPO-OPEN-30) |

---

## IPO-15 — What changed to make this version — PENDING LOCK

**IPO-15.1 — Changes C-01 to C-12 (Linux v2, built 2026-12-08).** The full change list, carried from the Linux installer's header and the v2 build log:

- **C-01 — Q1 FIXED (the startup crash).** `leaseRoutes.js` is now the REAL file: it takes `(router, config, portAllocator)`, and the factory passes `config`. All five lease routes are restored. The v1 draft's copy referenced `config` without ever receiving it, so the orchestrator crashed at startup with `ReferenceError: config is not defined`.
- **C-02 — Q3 (the REAL cellular port allocator).** 10-port cells, live bind checks, any count 1–1000, contiguous rejected. The draft's contiguous allocator is gone, and the factory now awaits async handlers, as the real factory does.
- **C-03 — Q2 / IPO-OPEN-12 FIXED (schema matches the live database).** `bugworld_instances` has `is_primary`, `workspace_root`, `protocol_version`, `health`, `registered_at`, `last_heartbeat_at`, `deregistered_at`, and status DEFAULT `registered` with no restrictive CHECK. The REAL `instanceRoutes.js` is ported (register with reconcile, heartbeat, deregister, list, get). `database.js` now carries the real migration, and `port_allocations` carries `block_id`.
- **C-04 — Q7 (bughub.json follows the live v1 layout).** Orchestrator block with `year_port` and rollover, `primary_bugworld` block, plus the fields implementation B needs. The rollover instant is the real one from the live file (`2027-02-06T00:00:00Z`), not the candidate's placeholder.
- **C-05 — Q13 FIXED.** The manifest's literal `"<BUGHUB_ROOT>"` placeholder is now the real path `~/.bughub/db/bugbase.db`.
- **C-06 — Q6 (package.json "type": "commonjs" now documented).** The real package says `"type": "module"`, under which the CommonJS orchestrator cannot load at all. The v1 draft changed the type without recording it; v2 records the change.
- **C-07 — IPO-OPEN-14 (the 5005 bootstrap lease is now recorded).** PRIMARY instance row, one block row for cell 5000–5009 (mode `ipo_bootstrap`), one allocation row for port 5005, one `lifecycle_events` row. Idempotent.
- **C-08 — IPO-OPEN-01 (server.py fallback order).** Server.py now tries 5005 first, then falls back in order 2020, 2010, 2000. The installer reads the port the server actually binds from its log and probes that port. The standalone `server.py` copy was updated to match, so the two stay identical.
- **C-09 — IPO-OPEN-15 (partial).** The materialized PTS is now recorded in `node_pts`. `mcp_activations` is NOT recorded (IPO-OPEN-28): the raw-TCP server has no health endpoint to record.
- **C-10 — Settled rulings now implemented, not just noted.** The machine registry records UCI at 2004 (the settled post-swap value; the `.ps1` wrote 2002), and the reservation reason says 2004.
- **C-11 — Implementation choice (Q6).** Implementation B (serviceFactory, CommonJS, no extra pieces) is the one this installer builds. Implementation A (the standalone Express `main.js`) is NOT built: it needs the `express` package, hardcodes Windows paths, and its `/bootstrap/authorize` gate needs tiangan-core, which does not exist in this phase (IPO-OPEN-29).
- **C-12 — LIVE-RUN FIX (2026-12-08 22:14 GMT).** The database error that stopped the v1 draft at Step 3: the generated `initialize-bugbase.js` used `datetime("now")` with double quotes; this VM's SQLite reads double-quoted strings as column names, so it failed with `no such column: "now"`. Fixed to `datetime('now')`. The same check found a second instance in the same file (`type = "table"` → `type = 'table'`) and proved the whole generated output clean: every other SQL string literal in the installer already uses single quotes. Proven by re-running the exact failing step against a scratch database.

**IPO-15.2 — What v2 does NOT do (still open).** The SPAS-07 ping-back handshake to 5005 (IPO-OPEN-26); the SPAS-06 "lease pool begins 5030" reconciliation (IPO-OPEN-27); the channel tree (IPO-OPEN-05); the cassette mechanism (out of scope, IPO-03.2.1).

**IPO-15.3 — C-13 (post-build fix, 2026-12-08 22:38 GMT).** The clean re-run (RUN 2) got through Steps 1–3 — database built with all 13 tables, bootstrap lease for port 5005 recorded — then stopped at the first line of Step 4 with `initialize_ipo_regime.sh: line 3810: BUGHUB_ROOT: readonly variable`. Cause: line 3810 read `export BUGHUB_ROOT="$BUGHUB_ROOT"`. BUGHUB_ROOT is declared `readonly`, so the `="$BUGHUB_ROOT"` part counts as an assignment and bash refuses it; with `set -e` the installer exits at once. This was the only `export VAR="$VAR"` line in the script. Fix: line 3810 now reads `export BUGHUB_ROOT` — no value, so it only marks the variable for export without reassigning it, which bash allows on a readonly variable. Applied to both copies; compared byte-identical; both pass `bash -n`.

**IPO-15.4 — C-14 (post-build fix, 2026-12-08 22:40 GMT).** The clean re-run (RUN 3) got through Steps 1–5 and into Step 6: the orchestrator started and answered its health page (Q1 proven live, not just at component level), the server started on port 5005, and a probe run by hand afterwards answered OK. But the installer itself exited 1 at the last check ("Checking your server answers...") with no error message, and the "DONE" summary never printed. Cause: the line that read the server's port from its log used `grep` in a command substitution without `|| true`; the server had only just started, so on the first try its log line was not there yet and grep found nothing (exit 1), and with `set -euo pipefail` that failure killed the script at once, silently, before the retry loop could ever retry. The services themselves were fine — both were left running and answering. Fix: the line now ends with `|| true`, so a first try that finds nothing simply leaves the port blank and the loop waits and tries again, as intended. Applied to both copies; compared byte-identical; both pass `bash -n`.

**IPO-15.5 — Windows RUN 1 fix (2026-12-09).** Every path interpolated into a generated JSON file now uses its backslash-doubled form. The manifest and `config.js` already doubled theirs; the six generated JSON files did not, and Node refused `initialize-bugbase.json` with "Bad escaped character in JSON at position 24". `initialize-bugbase.json` is now written with `Write-TextFile` (always writes) instead of `Write-NewFile`, as its own comment already required. `Set-RestrictedAcl` now keeps `icacls`'s own error text in the warning instead of throwing it away.

**IPO-15.6 — Windows RUN 3 fixes (2026-12-09).** (1) `icacls` grants changed to `:(OI)(CI)F` / `:F`: the permission itself must not sit inside parentheses; `icacls` wants `user:(OI)(CI)F` for a folder and `user:F` for a file. (2) Service logs split so errors go to their own files (`orchestrator-error.log` and `ubi-server-error.log`), because `Start-Process` refuses to send output and errors to the SAME file. (3) Stray surrounding spaces trimmed from the installer's `YES` and `INITIALIZE IPO REGIME` answers and the delete script's `DELETE IPO REGIME` answer.

**IPO-15.7 — Windows RUN 7 fix (2026-12-09).** `Set-RestrictedAcl` now uses `"$($env:USERNAME):(OI)(CI)F"` and `"$($env:USERNAME):F"`: the `$()` ends the variable before the colon, so PowerShell no longer reads the colon as part of the variable reference and `icacls` no longer receives an empty name (IPO-11.4).

**IPO-15.8 — Tauri wrapper built on a test machine, 2026-12-10 (amended evening, PENDING LOCK).** The wrapper (`workspace/tools/tauri/dbug-ipo-wrapper/`) was rebuilt on Linux earlier on 2026-12-10 with the then-current Windows installer, and `cargo check` passed clean on the Linux VM. It was then built for real on a test machine in Windows the same evening, in three builds: (1) the first build failed because `src-tauri/icons/icon.ico` was missing — the wrapper never had a Windows icon file, and the Linux check had passed because Windows resource generation only happens on Windows; the icon was made from the project's own `icon.png` (512×512, six sizes) and added. (2) The second build compiled the app itself (finished release in 3m 56s, `dbug-ipo-wrapper.exe` built) but MSI/NSIS bundling failed with "Couldn't find a .ico icon", because `tauri.conf.json` listed only PNG icons; `icons/icon.ico` was added to the bundle icon list. (3) The third build succeeded on 2026-12-10 21:25 GMT: finished release in 1m 58s, and both bundles were made — `DBUG IPO Installer_0.1.0_x64_en-US.msi` (2.73 MiB) and `DBUG IPO Installer_0.1.0_x64-setup.exe` (1.84 MiB), in `src-tauri/target/release/bundle/`. The NSIS `.exe` is the bughub-installer file for the the clean test machine test on Friday 11 December 2026; it was copied to `D:\INSTALLATION TEST` on the live machine the same evening. Tooling proven on the live machine that evening: Rust cargo 1.100.1 and rustc 1.100.1 (rustup updated an existing 1.93.1 install), Node v24.18.0, Python 3.14.6, tauri-cli v2.13.0, PowerShell 7.6.10, Windows 11 Home. The wrapper passes `-DbugRoot C:\dbug -BugHubRoot C:\.bughub` explicitly when running either script — required, not cosmetic, because without it the new location question would swallow the fed YES answer; the wrapper therefore still installs at the root pair only, and a location choice inside the app's own window is still open. The wrapper has no elevation check — it must run as administrator on the clean test machine (open point, IPO-19.9). A live install run of the wrapper on the clean test machine is still untested; the the clean test machine test is the morning of Friday 11 December 2026: delete first, then run the built `.exe` from a clean base.

**IPO-15.9 — Header fixes, 2026-12-10 06:44 GMT (approved by Douglas: "Yes, apply the fixes").** (1) The safe Linux delete script went live (IPO-13.3–IPO-13.7), promoted from the draft, with the exact-path guards restored, the `ss`/`netstat` tool check added, the working-directory match fixed to include the bare folders, and `|| true` added to the port-holder read; the old live script is preserved as `delete_ipo_regime-OLD-2026-12-10.sh`. (2) The Windows installer header was updated to RUN 8 (new MD5 `5cbd5f024bcaa3f39c1a6192f764ad51`). (3) The Linux installer header was corrected to record RUN 4 succeeded 2026-12-08 22:38 GMT and RUN 5–9 succeeded 2026-12-09 (new MD5 `92f2141fb59f40e421708ee6a3cbb94a`).

**IPO-15.10 — Alternative-location extension, 2026-12-10 evening (PENDING LOCK).** Douglas ruled on 2026-12-10 20:05 GMT that the scripts must give a new user the option to choose an alternative install location, leaving the existing `C:\.bughub` and `C:\dbug` pair at the root untouched, so the bughub-installer could be built on a test machine in Windows. The extension was built the same evening and the scripts were re-verified by MD5: Windows installer 3,831 lines, MD5 `bccec7732fd575f2b740f508513184e7` (was 3,690 lines, `5cbd5f02…`); Windows delete 294 lines, MD5 `ccbd8706e582461845589a370979cd99` (was 227 lines, `a67d7a78…`); Linux installer 4,290 lines, MD5 `db0563154ab5b221708fc018626b3380` (was 4,134 lines, `92f2141f…`); Linux delete 268 lines, MD5 `2fd0fd7fa470c0669c8c159faac0f3b8` (was 212 lines, `e09a364a…`). What changed: (1) Audit first — the Windows installer was already parameterised (`$DbugRoot` / `$BugHubRoot`, 33 uses); the Windows delete script's exact-path guards hardcoded the root pair, so it could only ever delete the root pair; the Linux installer had two real hardcoded paths (the manifest database path and the `config.js` fallback), now replaced with the chosen folder when the file is newly written, never by rewriting an existing file. (2) Both installers now offer the choice (IPO-05.7), with the root pair as the safe default, a plain-words warning and a YES confirmation whenever the chosen pair is not the usual one. (3) Both delete scripts now validate the named folders, and a delete of another pair is physically incapable of deleting the root pair. (4) The port-2026 guard was added (IPO-06.8). (5) The wrapper was updated: bundled `.ps1` copies byte-identical to the masters, `INSTALLER_MD5` / `DELETE_MD5` in `main.rs` updated, and `main.rs` now passes the roots explicitly (IPO-15.8). (6) A build package was made for the live machine: `workspace/user/files/dbug-ipo-wrapper-for-the live machine.zip` (33 files; the final rebuild, after the icon fixes in IPO-15.8, MD5 `5da873d51cfcc10653fa17c788f3daad`) and `workspace/tools/tauri/dbug-ipo-wrapper/BUILD-the live machine.md` with the step-by-step for the live machine. (7) The `workspace/user/files/` copies of the two Linux scripts were re-synced to match `workspace/tools/` (they had gone stale); the stale `workspace/user/files/initialize_ipo_regime.ps1` (old 25 KB copy) was left alone — it is already flagged in IPO-20.5. Verified on the VM: `bash -n` passes on both `.sh` files; `--help` shows the new options; bad folders refused; the full prompt flow stops cleanly at the INITIALIZE confirmation with nothing created and the live tenancy untouched. PowerShell syntax was checked on a test machine itself: parser errors 0 for both new `.ps1` files (2026-12-10 20:39 GMT). The scripts were NOT run end to end on the VM in this pass. DO NOT RUN the scripts on a test machine (Douglas, 2026-12-10 20:26 GMT): the live machine is the machine in use, with the live BUGWORLD pair at `C:\dbug` + `C:\.bughub` — save the files and check their hashes only. a test machine is powered down, unplugged and put away in a metal box; the test is the morning of Friday 11 December 2026.

**IPO-15.11 — What was NOT changed in this version.** The v1 draft was not edited. File 1 and the v2 spec parts were not edited. No cron jobs or podcasts were touched. The inherited header wording "This draft ..." was left as it is in the sections carried over from v1. The unquoted heredocs were left unquoted (they need shell expansion). The real `instanceRoutes.js` reconcile behaviour was kept verbatim, including its loose response body and its id-rename path: re-registering with a different id for the same root path renames the instance in the response while the stored row keeps its original id — the installer's own flow never triggers this, so it was recorded, not silently "fixed". No real full-length GUID_A/B/C values appear anywhere in this spec. Worked examples only.


---

## IPO-16 — Run history: what actually happened — PENDING LOCK

Run history is evidence, not a claim. A run counts as succeeded only if its log ends `DONE - YOUR TENANCY IS READY` and its health checks passed. Public codes (GUID_BA / GUID_CA) are public and may be quoted; full GUIDs are never quoted.

### IPO-16.1 — Linux runs (VM, admin-m) — PENDING LOCK

| Run | When | Result | Public codes (GUID_BA / GUID_CA) |
|---|---|---|---|
| v1 draft | 2026-12-08 22:14 GMT | FAILED at Step 3 of 6 (exit 1). Steps 1–2 worked (folders, fresh public codes, sessions, vault, journal). Step 3 created `~/.bughub/` and `bugbase.db`, then stopped on the database error fixed in C-12 (`datetime("now")` read as a column name). Nothing was started; nothing listened on 2026 or 5005. Steps 4–6 were never reached. Log: `initialize_ipo_regime_RUN_2026-12-08.log`. | `i8D7VD-k9f0` / `YTT9JP2y8VZ` |
| RUN 2 | 2026-12-08 22:37 GMT | FAILED at Step 4 of 6 (exit 1). Steps 1–3 had worked fully (database with all 13 tables, bootstrap lease for 5005 recorded). Stopped at the first line of Step 4: `BUGHUB_ROOT: readonly variable` (C-13). | See log `initialize_ipo_regime_v2_RUN2_2026-12-08.log` |
| RUN 3 | 2026-12-08 ~22:40 GMT | FAILED at the last check of Step 6 (exit 1, no error message). Steps 1–5 had worked and Step 6 had started both services: the orchestrator answered its health page (Q1 proven live) and the server started on 5005 and answered a hand-run probe. The installer died silently reading the bound port from a log line that was not there yet (C-14). Both services were left running and answering. | See log `initialize_ipo_regime_v2_RUN3_2026-12-08.log` |
| RUN 4 | 2026-12-08 22:38 GMT | SUCCEEDED — first full run. All six steps, log ends `DONE - YOUR TENANCY IS READY`. | `lxCKT-jz84u` / `-kSFWD9q07G` |
| RUN 5 | 2026-12-09 06:39 GMT | SUCCEEDED. First `--okdrr` (IPO-09.4): RUN 4 build logged first, only the two tenancy folders deleted, verified clean, installer rerun fresh. Orchestrator PID 5889 on 2026 (health ok), server PID 5923 on 5005, both left running. Client profile glitch fixed in this run (valid JSON, user name exactly `douglas`). | `eTXGBETOADd` / `rtiVXn-JqMK` |
| RUN 6 | 2026-12-09 | SUCCEEDED. Log ends `DONE - YOUR TENANCY IS READY`. | `T0vehptshfc` / `xAMfKmvlBRV` |
| RUN 7 | 2026-12-09 | SUCCEEDED. Log ends `DONE - YOUR TENANCY IS READY`. Admin-p reviewed the RUN 7 validation: 21 OK lines, uptime 177s fitting the listening line, server MD5, 13 tables, file counts unchanged. | `myS98bD41S5` / `C8335AALtUR` |
| RUN 8 | 2026-12-09 | SUCCEEDED. Log ends `DONE - YOUR TENANCY IS READY`. | `wxeLt3byTCA` / `fMg4vETN9TA` |
| RUN 9 | 2026-12-09 (after `--okdrr` 14:25 GMT) | SUCCEEDED. RUN 8 build logged first, only the two tenancy folders deleted, installer rerun fresh as RUN 9, both services left running — control service on 2026 and server on 5005, nothing on 2005. | `OAWetVWstmZ` / `WGkHB8igx1S` |
| RUN 10 | 2026-12-10 18:07 GMT | SUCCEEDED (`--okdrr`). RUN 9 build logged first (`ipo-build-inventory-2026-12-10-RUN9.log`), deleted only the two tenancy folders (`ipo-deletion-2026-12-10-RUN9.log`, exit 0), verified clean, rerun fresh as RUN 10 (`initialize_ipo_regime_v2_RUN10_2026-12-10.log`, exit 0, all six steps, log ends `DONE - YOUR TENANCY IS READY`). Orchestrator PID 12207 on 2026 (health `{"status":"ok"}`), server PID 12236 on 5005, nothing on 2005, both services left running. Note: the VM had rebooted since the day before, so RUN 9's services were already dead before the run began (stale PIDs, no listeners); the folders were still on disk and were deleted cleanly as usual. | `kSQuVFP6JeU` / `cANrzrP9hbO` |

### IPO-16.2 — Windows runs (a test machine, Douglas ran them) — PENDING LOCK

| Run | When | Result | Public codes (GUID_BA / GUID_CA) |
|---|---|---|---|
| RUN 1 | 2026-12-09 09:02 GMT | FAILED at Step 3. Step 1 reinstatement prompt accepted (`YES`), existing `C:\dbug` handled without overwriting, plan printed, `INITIALIZE IPO REGIME` accepted, Step 2 completed, Step 3 folders + settings + schema written. Then Node refused `initialize-bugbase.json`: "Bad escaped character in JSON at position 24" — Windows backslashes written raw into JSON (IPO-15.5). A second finding: `icacls` exited 87 on every restricted file and folder, so nothing was locked down (files still written, default permissions); the cause was invisible because the script discarded `icacls`'s error text. Machine: PowerShell 7.6.6, Node v22.23.2, npm 10.9.8, Python 3.11.9, 6.9 GB RAM. | `Wl3iGvdxHNG` / `g5zKzwpb8XF` |
| RUN 2 | 2026-12-09 | FAILED at Step 3 the same way as RUN 1. The OLD pre-fix file was run by mistake (hash `8b65fccd...` on screen). | `Oo7Yy-R0x9J` / `1S1jEj9M8Dk` |
| RUN 3 | 2026-12-09 09:38 GMT | FAILED at Step 4 (starting the control service). Got past Step 3 — database created, 13 tables, bootstrap lease seeded. Three findings, all fixed the same day (IPO-15.6): the `icacls` reason (`Invalid parameter "(OI)(CI)(F)"` — the permission must not sit inside parentheses); `Start-Process` refusing same-file stdout/stderr redirection; a leading-space confirmation (`" INITIALIZE IPO REGIME"`) refused. Step 4's `npm install` took 4 minutes for zero dependencies (slow, not stuck). Dry run passed (reservation_count 12, instance_count 1, allocation_count 1). One attempt in this run stopped because Douglas typed the words at the PowerShell prompt itself, where they mean nothing. | `VP0oMOE-gE4` / `2U-yzaULLgO` |
| RUN 5 | 2026-12-09 11:05 GMT | FAILED. Ran the OLD files by mistake (installer `E3B03B20...`, delete `84F0F053...`), same two failures as RUN 3. | See build notes |
| RUN 6 | 2026-12-09 13:05 GMT | FAILED. Ran the OLD files by mistake, same as RUN 5. | See build notes |
| RUN 7 | 2026-12-09 13:22 GMT | SUCCEEDED — first full Windows run. Hashes correct on screen (installer `7AF61703...`, delete `A67D7A78...`). Delete confirmed both folders already gone, no services on 2026/5005/2005. All six steps, `DONE - YOUR TENANCY IS READY`. Machine DB 13 tables, bootstrap lease seeded for 5005. npm up to date in 2s; dry run passed (12/1/1). Control service answered on 2026, server on 5005, both left running. PTS built for the real GUID_BA. One snag remained: `icacls` STILL failed, with new words — folders `Invalid parameter "(OI)(CI)F"`, files `Invalid parameter ""` — because PowerShell read the colon in `"$env:USERNAME:(OI)(CI)F"` as part of the variable reference (IPO-11.4, IPO-15.7). | `bcv-QW9QFnp` / `lUQ4ttNv-7J` |
| RUN 8 | 2026-12-09 (announced Slack 21:26 GMT) | SUCCEEDED. Delete first: both folders gone, no services on 2026/5005/2005. Hashes correct (installer `CC29A481...`, delete `A67D7A78...`). All six steps, `DONE - YOUR TENANCY IS READY`. Control service answering on 2026, server on 5005. Bootstrap lease for 5005, a bootstrap lease block; dry run passed (12/1/1). No `icacls` exit-87 warnings appear in the pasted log — the `icacls` fix appears to have held. Peer mode off. | `dZQ3RZsSQ7t` / `6BOSlIEcUP7` |

### IPO-16.3 — What the run history proves, and what it does not — PENDING LOCK

**Proven live.** The six-step install works end to end on Linux (RUN 4–RUN 10, seven consecutive successes) and on Windows (RUN 7, RUN 8). The `--okdrr` loop works (RUN 5, RUN 9, RUN 10 on Linux). The delete scripts work on both systems (used before RUN 3, RUN 7 and RUN 8 on Windows, and before every Linux rerun). The Q1 orchestrator crash is proven fixed live, not just at component level (RUN 3 onward). The `datetime('now')` fix is proven live (RUN 4 onward). The JSON backslash fix is proven live (Windows RUN 3 onward). The `Start-Process` split-log fix is proven live (Windows RUN 7 onward). The `icacls` `$()` fix appears to have held in Windows RUN 8 (no exit-87 warnings in the pasted log).

**Not proven.** A live install run of the Tauri wrapper on Windows: the wrapper itself is now proven to BUILD on the live machine (IPO-15.8, third build 2026-12-10 21:25 GMT, both bundles made), but no live install from it has been run anywhere yet — the the clean test machine test is the morning of Friday 11 December 2026. The alternative-location flow on Windows has not been run anywhere (only the Linux equivalent was dry-tested). A Windows-side validator (there is none yet; the marker verifier `verify_ipo_marker.ps1` covers the marker only; the validation script `validate_ipo_run5_2026-12-09_v1.1.sh` is bash and validates the VM tenancy). Journal and database contents after a full run, independently checked on Windows. The `icacls` lockdown actually succeeding (as opposed to merely not warning) on the clean test machine.

---

## IPO-17 — Verification: what was checked, and how — PENDING LOCK

**IPO-17.1 — Component tests (Linux v2 build, scratch files only, `/tmp/v2test/`).** The installer itself was never run during the build. `bash -n` passed. `node --check` passed on every extracted JavaScript file. `python3 -m py_compile` passed on the extracted `server.py`, GUID generator, PTS builder and probe. `JSON.parse` passed on every static JSON heredoc. The journal template expanded to valid JSON with sample values. The v1 draft was untouched (`cmp` against the pre-build backup, byte-identical). Embedded `server.py` matched the standalone copy byte-identically. SQLite double-quote behaviour was confirmed in memory: `datetime("now")`, `type = "table"` and `"registered" = "registered"` all fail with `no such column`; the single-quoted forms all pass.

**IPO-17.2 — Component tests against a scratch database.** (1) The exact failing Step 3, re-run: schema + extracted initializer against a fresh scratch DB — PASS, exit 0, all 13 tables created, machine registry UCI 2004 / UBI 2005 / orchestrator 2026, `created_at` populated. (2) Seed script, first run — PASS: one instance row, one block row (cell 5000–5009, mode `ipo_bootstrap`, active), one allocation row (port 5005, service `ubi-bootstrap`, active), one lifecycle row. (3) Seed script, second run — PASS: prints the warning that 5005 already has an active lease and leaves it alone; row counts stay at exactly 1 each (idempotent). (4) `record-pts` — PASS: one `node_pts` row. (5) Dry run — PASS: "Dry-run complete. Service was not started." Counts 12 reservations, 1 instance, 1 allocation; no listening socket. (6) `createService()` without `start()` — PASS: all five route modules register with no crash (where the old Q1 crash happened). (7) Route handlers called directly: instance re-register (same id + root path) 200, `reconciled: true`; lease request (`service_count: 1`) 201, cell 5000–5009 skipped (seeded lease) and the lease landed in 5010; lease list 200, 2 leases; lease verify (5010 block) 200, `verification_state: verified`. (8) Journal template expands to valid JSON. (9) `server.py` fallback: 5005 free — binds 5005, `{}` → `ok`/5005, `FORCE_ATA_CLI` → `ata_complete`/5005, empty connection survives and the server keeps serving; 5005 occupied — binds 2020, all probes pass with port 2020.

**IPO-17.3 — Windows structural verification (no `pwsh` on the VM).** Here-string-aware bracket balance on the finished `.ps1` (114/114 braces, 194/194 parentheses, 58/58 brackets; 30 here-strings opened and closed; no unterminated strings). All 20 embedded bodies extracted from the finished `.ps1` and diffed against the bash originals — byte-identical. No bare PowerShell `exit` in the wrapper (only inside embedded JS/Python and comments). No bash-isms in the wrapper. No GUID_BA `ata_state.json` path anywhere in the wrapper (only the CA one). Six steps present, in order, with the same section headings as the Linux installer. The two runtime path fixes (manifest, `config.js`) present as `.Replace()` calls. After the RUN 1 fix, the exact old JSON string was fed to a JSON parser and failed on the same `\.` escape; all six fixed JSON texts, rendered with the real RUN 1 the clean test machine paths, parse cleanly and round-trip to the correct Windows paths; no raw path interpolation remains in any JSON here-string.

**IPO-17.4 — What was NOT verified at build time.** A live run of the installer (the Q1 fix was proven only by the component tests at build time; it has since been proven live — IPO-16.1, RUN 3 onward). The full six-step flow in sequence at build time (the components were tested individually, not by running the installer). The Step 6 orchestrator start and UBI probe in the installer's own flow at build time (the pieces were tested; the wiring was checked by reading the script, not by execution). All three of these have since been proven live by RUN 4–RUN 10 on Linux and RUN 7–RUN 8 on Windows, except for the Windows-side items listed in IPO-16.3.

**IPO-17.5 — Admin-p's reviews, as evidence.** Admin-p validated RUN 5 (16 OK lines in his count at the time; the header fix later recorded the RUN 4–9 history) and reviewed RUN 7's validation (21 OK lines counted by himself, matching the summary; uptime 177s fitting the listening line; server MD5, 13 tables, file counts unchanged). Admin-p's review of the scripts (2026-12-10 06:29 GMT, checked against the files the same morning) confirmed: the Linux delete script killed PIDs with no ownership check and used `fuser -k` on busy ports (fixed by the safe delete script now live); the Windows installer header still said RUN 7 while Slack said RUN 8 (fixed by the 2026-12-10 header update); the Linux header still said NOT YET RUN (fixed the same day); both delete scripts check port 2005 (kept, IPO-06.5). Admin-p withdrew his earlier "Linux installer never tested end to end" claim: it was FALSE — RUN 4 succeeded 2026-12-08 22:38 GMT and runs continued through RUN 9 on 2026-12-09; the header was stale, not the testing. Admin-p reviewed both delete scripts in full but only the opening headers of both installers; he explicitly had not checked the installers' six steps or secret-code handling. That scope limit is recorded here and is not filled in by this document.

---

## IPO-18 — Open items, carried in full — PENDING LOCK

These are the OPEN items from the Linux installer's header (OPEN-00 to OPEN-29), renumbered IPO-OPEN-00 to IPO-OPEN-29, carried here in substance in full — no summaries standing in for the rule, no ellipses in place of a carried rule. Each item carries its status in this version. IPO-OPEN-30, IPO-OPEN-31 and IPO-OPEN-32 are new in v1.1 and are marked as new. Do NOT treat any of these as decided. Where an item says a matter awaits Douglas's ruling, it awaits Douglas's ruling.

### IPO-OPEN-00 — Filename — STILL OPEN — PENDING LOCK

Filename: this file is `initialize_ipo_regime_v2.sh`. The v1 draft keeps its name, untouched. Whether v2 becomes the installer filename is for Douglas to confirm. In v1.1 terms: the spec is renamed to v1.1 (IPO-01.2), but the script files keep their names until Douglas rules otherwise. The v1.1 spec does not rename any script file.

### IPO-OPEN-01 — server.py protocol — PARTLY SETTLED, SUB-ITEMS OPEN — PENDING LOCK

server.py protocol: SETTLED 2026-12-07 from the real file (`C:\dbug\team\8nrFLQ2s1Yp\0\000000\dsa_1\mcp\server.py`, uploaded by Douglas). The project's "MCP server" is NOT standard MCP JSON-RPC: it is a raw TCP server, one message per connection, each message a JSON object with a 4-byte big-endian length prefix, replies framed the same way. server.py implements that protocol on 127.0.0.1, trying 5005 first and falling back in order 2020, 2010, 2000 (v2 working draft, PENDING LOCK, 2026-12-08); 2005 is the final anchor, kept separate. Remaining OPEN sub-items: which actions UBI needs beyond `FORCE_ATA_CLI` (UNVERIFIED), and host 127.0.0.1 vs `BUGWORLD_HOST=0.0.0.0` (UNVERIFIED).

### IPO-OPEN-02 — .bughub layout gaps — STILL OPEN — PENDING LOCK

.bughub layout gaps: the scaffold has no `db/`, `logs/`, `runtime/` or `services/` under `.bughub`, while `conform_bughub_layout.ps1` expects `config/bughub.json`, `db/bugbase.db`, `logs/`, `runtime/`, `.archive/`, `services/`. The scaffold also places a `bugbase.db` in the dbug BA session `db/` (not in `.bughub`), while `initialize_bughub.ps1` puts `bugbase.db` at the `.bughub` ROOT and the orchestrator's `config.js` requires `<bughub>/db/bugbase.db`. This spec follows the scaffold for what it specifies and creates `db/`, `logs/` and `runtime/` as well (IPO-12.3.1) so the orchestrator can start. Which layout is canonical, whether there is one database or two, and what the session `bugbase.db` is for, all await Douglas's ruling. The session `bugbase.db` is created with the `initialize_bughub.ps1` schema (the only schema in evidence); its intended contents are PENDING LOCK.

### IPO-OPEN-03 — main.ts vs main.js — STILL OPEN — PENDING LOCK

main.ts vs main.js: the scaffold says `.bughub/src/main.ts`; the `.ps1` build writes JavaScript `main.js`. These installers port the `.ps1` JavaScript orchestrator into `src/` as `main.js` + routes + supporting files. No TypeScript rewrite has been invented. (`conform_bughub_layout.ps1` line 400 also calls the orchestrator "the TypeScript reference implementation".)

### IPO-OPEN-04 — config/bughub.json contents — RESOLVED FOR THIS PHASE — PENDING LOCK

config/bughub.json contents: RESOLVED FOR THIS PHASE in v2. These installers write the live v1 layout (orchestrator block with `year_port` and rollover, `primary_bugworld` block) plus the fields the ported orchestrator's `config.js` requires (`machine_name`, `database.driver`, `control.listen_host/listen_port/api_prefix`, `port_doctrine.secondary_lease_range_start/end`), and the settled anchors (UCI 2004, UBI 2005) in `port_doctrine`. The v2-candidate shape (schema_version 2, UCI 2002, UBI 2008, peer_api 2007, placeholder rollover instant) was NOT adopted: it contradicts settled rulings.

### IPO-OPEN-05 — The channel tree — STILL OPEN — PENDING LOCK

The `.ps1` creates a `channel/{GUID_BA}/{ENV}/{ProtocolVersion}/config/` tree (`identity.json`, `config-reference.json`, `peers.json`). The scaffold omits `channel/` and places `identity.json` in the BA session config. These installers follow the scaffold and do not create `channel/`, `config-reference.json` or `peers.json`. Whether the channel tree is still wanted is OPEN.

### IPO-OPEN-06 — Secrets filenames — PENDING LOCK — PENDING LOCK

Secrets filenames: `bugworld_session_vault.json` and `bugworld_session_<timestamp>.json` are this spec's reading of the scaffold's `bugworld_session_*.json` pattern. PENDING LOCK.

### IPO-OPEN-07 — Linux permission mapping — NOT RULED — PENDING LOCK

Linux permission mapping: chmod 700/600 in place of Windows `icacls`. Not ruled. The same question on the Windows side — whether `icacls` lockdown is the right equivalent, or whether restricted files should simply be written with default permissions — is also not ruled (IPO-11.4, IPO-19.6).

### IPO-OPEN-08 — Foundation differences — STILL OPEN — PENDING LOCK

Foundation differences: `initialize_ipo_regime.ps1` and `install_new_bugworld.ps1` build different foundations (GUID generation method, identity/vault contents, hard-coded `dbug` client profile in the latter). These installers port `initialize_ipo_regime.ps1` only. Whether `install_new_bugworld` is the additional-instance procedure and NOT part of the combined script is still to be confirmed by Douglas.

### IPO-OPEN-09 — reset_bugworld.ps1 placeholder — UNRESOLVED — PENDING LOCK

`reset_bugworld.ps1` as uploaded is a placeholder (prints "not been implemented yet", exits 1), yet NAMING_AND_ROLES rests ownership rights over GUID_BA/GUID_CA on having run it (even in simulation mode). Unresolved.

### IPO-OPEN-10 — Three-port separation — RECORDED — PENDING LOCK

Three-port separation: PRIMARY orchestrator 2005 (v2; v1 was 2003), `.bughub` orchestrator 2026, MCP server 5005. Recorded here so the three are not conflated. The 2002/2004 swap (agent-dashboard 2002, UCI anchor 2004, PENDING LOCK) is settled: v2 writes UCI 2004 in the machine registry and in the reservation reason (the `.ps1` wrote the pre-swap 2002; the change is recorded, not silent). UBI anchor 2005.

### IPO-OPEN-11 — Missing scripts — STILL OPEN — PENDING LOCK

`list_services.ps1` and `validate_ipo_foundation.ps1` are referenced by scripts in the set but were not uploaded. The set may be incomplete.

### IPO-OPEN-12 — Schema follows the live database — RESOLVED IN V2 — PENDING LOCK

(was OPEN-14) RESOLVED IN V2. The schema now follows the live database shape (`is_primary`, `workspace_root`, `protocol_version`, `health`, `registered_at`, `last_heartbeat_at`, `deregistered_at`; status DEFAULT `registered`, no restrictive CHECK), and the REAL `instanceRoutes.js` is ported, so its INSERT succeeds. Proven by test in the build log (schema + real INSERT against a scratch DB), and proven live from RUN 4 onward.

### IPO-OPEN-13 — winston logging — STILL OPEN — PENDING LOCK

(was OPEN-15) The manifest declares logging `winston-daily-rotate` but no winston dependency is installed (`package.json` dependencies are `{}`) and `logger.js` writes JSON lines to stdout. Pre-existing inconsistency, ported verbatim.

### IPO-OPEN-14 — The 5005 bootstrap lease is seeded — RESOLVED IN V2 — PENDING LOCK

(was OPEN-16) RESOLVED IN V2. The 5005 bootstrap lease is seeded in the machine database from the beginning (Douglas's ruling 2026-12-07 ~21:22 GMT; v2 working draft "UBI on the leased 5005"): PRIMARY instance row, one block row for cell 5000–5009 (mode `ipo_bootstrap`), one allocation row for port 5005, one `lifecycle_events` row. Idempotent. See also IPO-OPEN-23 (5005 wording) and IPO-OPEN-26 (the ping-back handshake is NOT implemented).

### IPO-OPEN-15 — PTS recorded, activation not recorded — PARTLY RESOLVED IN V2 — PENDING LOCK

(was OPEN-17) PARTLY RESOLVED IN V2. The materialized PTS is now recorded in `node_pts` (all values known, no invention). The activation is still NOT recorded in `mcp_activations`: the raw-TCP server has no health endpoint to record, and inventing one would be fabrication (IPO-OPEN-28).

### IPO-OPEN-16 — Case collisions — STILL OPEN — PENDING LOCK

(was OPEN-18) Case collisions: one directory per character in a mixed-case alphabet works on Linux (case-sensitive) but `A` and `a` are the same directory on default Windows/macOS filesystems, so PTS paths would merge there. The VM test proceeds with literal characters; the Electron/Tauri build will need a case-folding or hashing strategy. (SPAS-30 patch open question; SPAS-27 register.)

### IPO-OPEN-17 — Finalisation sequence — BOOTSTRAP ONLY RULED; FINALISATION IS A LATER STEP — PENDING LOCK

Finalisation sequence (SPAS-07 patch, 2026-12-07): whether the combined script also performs the finalisation sequence (bind 2005, receipt, ping-back, release 5005). Patch proposal: no, bootstrap only. These installers are bootstrap only. RULED 2026-12-07 ~21:05 GMT (Douglas): the move happens LATER, not in this script — later on the binding moves from 5005 to 2005. The script stays bootstrap only; the finalisation sequence itself is a later step, not yet specified in this spec. What counts as the connection being "made and confirmed", who confirms it, and the rebuild procedure itself are all still OPEN (IPO-19.12).

### IPO-OPEN-18 — Declined re-instatement — BEHAVIOUR UNRULED — PENDING LOCK

Declined re-instatement (SPAS-44 open question 1, patch 2026-12-07): what the script does if the user declines the re-instatement of the primary `.bughub`. Current behaviour: prints a warning and exits 1 with no changes made. That behaviour is UNRULED — recorded here, not decided.

### IPO-OPEN-19 — Pair placement depth — STILL OPEN — PENDING LOCK

Pair placement depth (SPAS-44 open question 2): direct subdirectories only, or any depth under `~/`? These installers install the primary pair at the `~/` root only.

### IPO-OPEN-20 — Subordinate orchestrator port/registration contract — STILL OPEN — PENDING LOCK

Subordinate orchestrator port/registration contract (SPAS-44 open question 3): the port and registration contract for a subordinate orchestrator, since 2026 is machine-scoped (SPAS-03).

### IPO-OPEN-21 — Deference endpoint contract — STILL OPEN — PENDING LOCK

Deference endpoint contract (SPAS-44 open question 4): the endpoint contract by which a subordinate orchestrator defers to the biggest brother.

### IPO-OPEN-22 — Content source before the repositories are recreated — STILL OPEN — PENDING LOCK

Content source before the repositories are recreated (SPAS-44 open question 5): the source of the `.bughub` and `dbug` contents before the repositories are recreated. These installers generate them from the `.ps1` heredocs (the only source in evidence).

### IPO-OPEN-23 — 5005 wording — WORDING STILL OPEN — PENDING LOCK

5005 wording (SPAS-27 register; SPAS-06, SPAS-07): leased, stolen, or the reserved cell-00 bootstrap port? v2 treats 5005 as LEASED for the bootstrap (a seeded lease, mode `ipo_bootstrap`; see IPO-OPEN-14), following Douglas's ruling and the v2 working draft. The ping-back/promotion wording is still open (IPO-OPEN-26). The block mode name `ipo_bootstrap` is admin-p's suggestion, not a ruling.

### IPO-OPEN-24 — SPAS-30 placement — STILL OPEN — PENDING LOCK

SPAS-30 placement (SPAS-30 patch open question; SPAS-27 register): does SPAS-30 belong in SPAS or in the Identity and PTS file (File 2)?

### IPO-OPEN-25 — docker-compose.yml port map — RULED FOR THE SETTLED PORTS; THE REST OPEN — PENDING LOCK

docker-compose.yml port map (uploaded 2026-12-07) uses the 2001–2012 scheme: orchestrator 2002, agent-dashboard 2003, bugswitch-control 2005, calculator-electron 2007, maths-reader 2008. This conflicts with the settled rulings (orchestrator 2026, agent-dashboard 2002, UCI anchor 2004, UBI anchor 2005). RULED 2026-12-07 ~21:05 GMT (Douglas): the settled rulings govern for these ports — the `.bughub` orchestrator is on 2026, the MCP server binds 5005, and LATER the binding moves to 2005, which is canonical thereafter for the PRIMARY instance of the BUGWORLD project. Other instances do NOT get 2005: they lease ports from the PRIMARY `.bughub` orchestrator as and when the need arises. Still OPEN: the status of the other 2001–2012 service ports in the compose file (tiangan-core 2001 was confirmed by Douglas 2026-12-07; the rest unruled). Note the compose file is also the source of the v2-candidate's 2007/2008 values.

### IPO-OPEN-26 — SPAS-07 ping-back handshake — NOT IMPLEMENTED — PENDING LOCK

SPAS-07 ping-back handshake (NEW in v2): Douglas ruled 2026-12-07 ~21:22 GMT that the `.bughub` orchestrator should message back to 5005 confirming its legality, but the lease cannot be confirmed before connecting. The seeded lease (IPO-OPEN-14) is the "hard-code the prior lease agreement into a table" half of that ruling. The message-back half (nonce, ping, healthy, then `promotion_confirmed`) is NOT implemented: the protocol is a proposal, not a ruling, and `"promotion_confirmed"` is UNVERIFIED admin-q wording. For this phase the Step 6 probe (server answers + orchestrator answers) is the verification.

### IPO-OPEN-27 — SPAS-06 "lease pool begins 5030" — NOT RECONCILED — PENDING LOCK

SPAS-06 "lease pool begins 5030" (NEW in v2): SPAS-06 reserves cells 00–02 (5000–5029) for temporary IPO ports and says the lease pool begins at 5030, but the real allocator and the live reservation both start the pool at 5000. v2 does NOT change the pool start: the seeded 5005 lease makes the cellular allocator skip cell 5000–5009 anyway, so 5005 is protected in practice. The 5030 reconciliation is still open.

### IPO-OPEN-28 — mcp_activations not recorded — DELIBERATE, NOT AN OVERSIGHT — PENDING LOCK

mcp_activations not recorded (NEW in v2): the table requires a `health_endpoint`, and the raw-TCP server has no HTTP health endpoint. Recording one would invent it. The PTS itself IS recorded (IPO-OPEN-15).

### IPO-OPEN-29 — /bootstrap/authorize gate — OUT OF SCOPE FOR THIS PHASE — PENDING LOCK

/bootstrap/authorize gate (NEW in v2; Q5): the gate in the real `main.js` (implementation A) checks that the PRIMARY bugworld exists, that tiangan-core's manifest exists, and that the root is exactly `C:\dbug`. It is NOT in this phase: tiangan-core does not exist yet in IPO, and the gate's paths are Windows-hardcoded. The orchestrator listens on 127.0.0.1 only, which is this phase's access control.

### IPO-OPEN-30 — Archive step in the Linux delete script — NEW IN v1.1 — STILL OPEN — PENDING LOCK

NEW in v1.1 (raised by the safe-delete promotion, 2026-12-10). The Linux delete script contains an optional archive step, OFF by default, switched on only with `ARCHIVE=1` (IPO-13.7). It copies `.bughub/logs` and each session's `config` into their own subfolders under `workspace/tools/sh/archive-<timestamp>/` — logs and config only, NEVER the `.secrets` vault. It conflicts with the standing rule "do not make backups except the script itself and the logs". Douglas must rule on it before this step is ever switched on. The Windows delete script has no archive step.

### IPO-OPEN-31 — git dependency check — NEW IN v1.1 — STILL OPEN — PENDING LOCK

NEW in v1.1 (raised by the Windows build notes). The installers check for `git` but never call it. Keep the check (fidelity to the installer family), or drop it so a missing `git` cannot block an install? Douglas to decide.

### IPO-OPEN-32 — Single-CA marker: should the Linux installer match Windows? — NEW IN v1.1 — STILL OPEN — PENDING LOCK

NEW in v1.1 (raised by the Windows build notes, open question 1, and by IPO-14.1). The Windows installer follows Douglas's ruling of 2026-12-09 07:32 GMT (only ONE empty `ata_state.json`, the CA copy), unlike the Linux installer, which still writes both copies. Is that the right call for the Windows installer, or should it match the Linux installer (both copies) until the Linux installer is changed too? Or should the Linux installer change to match Windows? Douglas to decide. Until he does, both behaviours stand as recorded in IPO-14.1.

### IPO-OPEN-33 — Ports do not move with the folders — NEW IN v1.1 (2026-12-10 evening amendment) — STILL OPEN — PENDING LOCK

NEW in the 2026-12-10 evening amendment (raised by the alternative-location extension, IPO-05.7). An install at another location still binds ports 2026 and 5005: the ports do not move with the folders. On a machine where the root pair's services are running, an alternative-location install would collide on those ports. The installers now stop before making anything if something already answers on port 2026 (IPO-06.8), and the server falls back from 5005 to 2020, then 2010, then 2000. Whether that is enough — or whether an alternative-location install should be offered different ports, or should refuse outright while the root pair's services are running — is OPEN. Douglas to decide.

### IPO-OPEN-34 — Next-stage any-location design: stop-and-ask, and the inspection script — NEW IN v1.1 (2026-12-10 evening amendment) — NEXT STAGE, NOT IN v1.1 — PENDING LOCK

NEW in the 2026-12-10 evening amendment (Douglas, 2026-12-10 22:12 GMT). The next stage of development, after the the clean test machine test, is: let a new user install the sibling pair at any location; check first whether a `.bughub` or `dbug` folder already exists at that location; if one is there, ask the user what they would like to do about it — probably stop there. The current version's idempotent behaviour (leave what it finds, start the services) is recorded as known, not a bug for v1.1. Also planned for the next stage: a new inspection script that looks inside both folders, logs what it finds, and reports to the user whether they look like genuine BUGWORLD artefacts or something unrelated that happens to share the names. The design note is `workspace/goals/spas-governance-and-naming-and-roles/files/next-stage-any-location-install-design-note.md`. Nothing in this item is part of v1.1, and nothing is built from it until Douglas says so. Open questions in the design note: what the installer should offer when a folder already exists; whether the inspection runs on its own or inside the installer; whether the inspection script needs both a Windows and a Linux version.

---

## IPO-19 — Questions for the HITL — PENDING LOCK

Douglas, these are the questions this spec puts to you. They are questions, not decisions. Nothing here is closed until you rule on it. Answer them in any order, one at a time, in plain words — the spec will be amended after each ruling, with the amendment tagged PENDING LOCK.

**IPO-19.1 — Archive step: on or off?** The Linux delete script's optional archive step (IPO-OPEN-30) is OFF by default and conflicts with the no-backups rule. Should it stay OFF forever, stay OFF for now, or be switched on? If it is ever switched on, which files may it copy?

**IPO-19.2 — Single-CA marker: should Linux match Windows?** (IPO-OPEN-32.) The Windows installer writes one empty `ata_state.json` (CA only); the Linux installer writes two (BA and CA). Should the Linux installer change to one copy, should Windows change to two, or should both stand as they are?

**IPO-19.3 — The 122-byte marker on a test machine.** The old launcher content sits in the CA `ata_state.json` file on a test machine (122 bytes, not empty). Should option A empty it? This is a separate open question from the launcher work and is still awaiting your word.

**IPO-19.4 — The channel tree.** (IPO-OPEN-05.) The `.ps1` creates `channel/{GUID_BA}/{ENV}/{ProtocolVersion}/config/` with `identity.json`, `config-reference.json` and `peers.json`. The installers do not create it. Is the channel tree still wanted?

**IPO-19.5 — One database or two?** (IPO-OPEN-02.) Which `.bughub` layout is canonical, is there one database or two, and what is the session `bugbase.db` for?

**IPO-19.6 — icacls or chmod, or neither?** (IPO-OPEN-07.) Is locking restricted files and folders to the current user the right Windows equivalent of chmod 600/700, or should restricted files simply be written with default permissions? And is the Linux chmod 700/600 mapping the right one?

**IPO-19.7 — Keep the git check?** (IPO-OPEN-31.) The installers check for `git` but never use it. Keep the check, or drop it so a missing `git` cannot block an install?

**IPO-19.8 — Subordinate orchestrators.** (IPO-OPEN-20, IPO-OPEN-21.) What is the port and registration contract for a subordinate orchestrator, and by what endpoint contract does a subordinate orchestrator defer to the biggest brother?

**IPO-19.9 — Elevation.** The Tauri wrapper has no admin-rights check and no elevation request, and the installers have none either. Should the wrapper (or the installer) check for admin rights and ask for elevation, or is "run as administrator on the clean test machine" the standing instruction?

**IPO-19.10 — Lease pool: 5000 or 5030?** (IPO-OPEN-27.) SPAS-06 says the lease pool begins at 5030; the real allocator and the live reservation start it at 5000. Should the pool start move to 5030 (which would change the allocator and the live reservation), or stay at 5000?

**IPO-19.11 — Ping-back handshake.** (IPO-OPEN-26.) Should the `.bughub` orchestrator message back to 5005 confirming its legality (nonce, ping, healthy, then `promotion_confirmed`)? What should that protocol be, and what should `promotion_confirmed` mean? Until you rule, the Step 6 probe is the verification for this phase.

**IPO-19.12 — Finalisation to 2005.** (IPO-OPEN-17.) What counts as the connection being "made and confirmed", who confirms it, and what is the rebuild procedure for moving the server's binding from 5005 to 2005? This is a later step, not in these scripts — but the spec needs your ruling before that step can be written.

**IPO-19.13 — Declined re-instatement.** (IPO-OPEN-18.) If the user declines the re-instatement of the primary `.bughub`, the installer currently prints a warning and exits 1 with no changes made. Is that the behaviour you want, or should it do something else?

**IPO-19.14 — Case collisions in the wrapper.** (IPO-OPEN-16.) One directory per character works on Linux but `A` and `a` merge on Windows and macOS. What strategy should the packaged app use — case-folding, hashing, or something else?

**IPO-19.15 — Logging: winston or plain JSON?** (IPO-OPEN-13.) The manifest declares `winston-daily-rotate` but no winston is installed and the logger writes JSON lines to stdout. Should winston be installed, or should the manifest stop declaring it?

**IPO-19.16 — reset_bugworld and ownership rights.** (IPO-OPEN-09.) `reset_bugworld.ps1` as uploaded is a placeholder that exits 1, yet ownership rights over GUID_BA/GUID_CA are said to rest on having run it. What should happen here?

**IPO-19.17 — The smaller open items.** (a) SPAS-30 placement: does SPAS-30 belong in SPAS or in the Identity and PTS file (File 2)? (IPO-OPEN-24.) (b) `main.ts` vs `main.js`: is a TypeScript rewrite wanted, or does JavaScript stand? (IPO-OPEN-03.) (c) Secrets filenames: are `bugworld_session_vault.json` and `bugworld_session_<timestamp>.json` the right names? (IPO-OPEN-06.) (d) Foundation differences: is `install_new_bugworld` the additional-instance procedure and NOT part of the combined script? (IPO-OPEN-08.) (e) Missing scripts: `list_services.ps1` and `validate_ipo_foundation.ps1` were referenced but never uploaded — are they still wanted? (IPO-OPEN-11.) (f) The 5005 wording: leased, stolen, or the reserved cell-00 bootstrap port? (IPO-OPEN-23.) (g) The block mode name `ipo_bootstrap`: is that the name you want, or another? (IPO-OPEN-23.)

**IPO-19.18 — The filename.** (IPO-OPEN-00.) The spec is now v1.1, but the Linux installer file is still called `initialize_ipo_regime.sh` and its header still says "v2". Should the file be renamed, and if so to what — or does the v1.1 spec simply describe the file as it stands?

**IPO-19.19 — Ports at another location.** (IPO-OPEN-33.) An install at another location still uses ports 2026 and 5005, and the installer stops if something already answers on 2026. Is that enough — or should an alternative-location install be offered different ports, or refuse outright while the root pair's services are running?

**IPO-19.20 — The next stage.** (IPO-OPEN-34.) The next-stage design (any location; stop and ask if a folder is already there; an inspection script that reports whether folders look like genuine BUGWORLD artefacts) is written up in its own design note. When a folder already exists at the chosen spot, what should the installer offer — stop only, or also delete, use-as-is, or pick another spot? Should the inspection script run on its own or inside the installer? And should it exist for both Windows and Linux? Nothing is built until you say so.

---

## IPO-20 — Conflicts found while writing this document — PENDING LOCK

These conflicts were found while writing v1.1. They are flagged here as questions, not resolved. Do not act on any of them until Douglas rules.

**IPO-20.1 — The Windows build notes are stale about RUN 8.** `workspace/tools/ps1/initialize_ipo_regime.BUILD-NOTES.md` still says "RUN 8 (with the RUN 7 icacls fix) not yet run" and lists the installer as 3,685 lines, MD5 `cc29a481496dc1f04c15b91510e4b859`. The Windows installer header, the memory record and the RUN 8 log record say RUN 8 SUCCEEDED on 2026-12-09 (GUIDs `dZQ3RZsSQ7t` / `6BOSlIEcUP7`, announced Slack 21:26 GMT), and the header update of 2026-12-10 gives the current file as 3,690 lines, MD5 `5cbd5f024bcaa3f39c1a6192f764ad51`. The header and the run record govern; the build notes are stale and need a dated correction. Flagged, not fixed in this pass, because the build notes are a record of the build and should be corrected as a record, not silently overwritten. *Addendum, 2026-12-10 evening: the installer has since changed again — the alternative-location extension (IPO-15.10) makes the current Windows installer 3,831 lines, MD5 `bccec7732fd575f2b740f508513184e7`. The statement above about "the current file" was true at the first draft and is now itself out of date; IPO-04.1 governs.*

**IPO-20.2 — The v2 build log's "NOT RUN" status is stale.** `initialize_ipo_regime_v2_BUILD_LOG.md` says at its head "v2 built and verified statically and by component tests… NOT RUN. Do not run it until Douglas approves it." That was true on 2026-12-08 at build time. It has since been run seven times successfully on Linux (RUN 4–RUN 10) and its Windows port twice (RUN 7, RUN 8). The log's status line is a snapshot of build time, not of today. Flagged, not rewritten: the log should gain a dated addendum, not a silent edit.

**IPO-20.3 — The v2 build log's §3 note about the run copy.** The build log §3 says "the run copy at `workspace/tools/sh/initialize_ipo_regime.sh` still contains the datetime defect. It was not touched by this build… Do not re-run it as-is." That referred to the copy as it stood on 2026-12-08. The current live file (MD5 `92f2141f…`) contains the C-12 fix and has run successfully seven times. The note is stale as a warning about the current file. Flagged, not deleted: the note is true about the 2026-12-08 copy and should be annotated, not removed. *Addendum, 2026-12-10 evening: the live Linux installer has since changed again — the alternative-location extension (IPO-15.10) makes it 4,290 lines, MD5 `db0563154ab5b221708fc018626b3380`. IPO-04.1 governs.*

**IPO-20.4 — Two ata_state copies vs one.** The Linux installer writes two empty `ata_state.json` files (BA and CA); the Windows installer writes one (CA only), per Douglas's ruling of 2026-12-09 07:32 GMT that only one should exist. This is a ruled difference, not a mistake — but the two installers disagree with each other, and the question of which one should change is open (IPO-OPEN-32, IPO-19.2). Flagged, not harmonised.

**IPO-20.5 — A stale Windows installer copy in user files.** `workspace/user/files/initialize_ipo_regime.ps1` (25,230 bytes, 2026-12-07, MD5 `91e62fd80148413b36531235a45ab54f`) is an old file, not the current Windows installer (3,690 lines, MD5 `5cbd5f02…`). The current installer also exists in that folder under the name `initialize_ipo_regime-8dfb75e9.ps1` (143,401 bytes). The plain-named copy must not be run. Flagged: the stale copy should be renamed or removed by Douglas's say-so, not silently deleted by Muse, because files can be renamed and remade freely but a deletion should be a decision. *Addendum, 2026-12-10 evening: the current Windows installer has since changed again — 3,831 lines, MD5 `bccec7732fd575f2b740f508513184e7` (IPO-15.10). The 25 KB copy is still stale and still must not be run. Also on 2026-12-10 evening, the `D:\INSTALLATION TEST` drive on the live machine was found to hold older copies of both scripts from 9 December (delete 9,076 bytes, installer 143,143 bytes) — those are the pre-extension versions and must not be used for the the clean test machine test; the test uses the new NSIS `.exe` (IPO-15.8).*

**IPO-20.6 — The `.ps1` launcher's two ata_state files.** The `.ps1` launcher script builds TWO versions of `ata_state.json` just for convenience, as a simulation of what should happen in a real use case. In reality ONLY ONE version should exist (Douglas, 2026-12-09 07:32 GMT). The launcher's second copy is a simulation extra. This is recorded in the rulings and is not a conflict in the installers, but it is listed here so nobody copies the launcher's behaviour into an installer by mistake.

**IPO-20.7 — Admin-p's first review: authorship unclear, correction stands.** The relay received 2026-12-10 ~06:39 GMT says the first review was "mine, not admin-p's", although the relay is labelled admin-p. The authorship of the first review is therefore unclear. The correction in that relay stands either way: the "Linux installer never tested end to end" claim was withdrawn, and the header was stale, not the testing. Flagged, not attributed: this document does not assign the first review to admin-p.

**IPO-20.8 — "v2" still appears in script headers and filenames.** The spec is v1.1, but the Linux installer header still says "v2" and the file is still `initialize_ipo_regime.sh` (its header title is `initialize_ipo_regime_v2.sh`), and the Windows installer header still says "(v2, PowerShell)". That is not an error in this document: the spec rename (IPO-01.2) does not rename the scripts. Whether the scripts should be renamed is IPO-OPEN-00 / IPO-19.18. Flagged so nobody "fixes" the headers by hand to match the spec without a ruling.

---

## IPO-21 — Closing: what happens next — PENDING LOCK

**IPO-21.1 — This document awaits Douglas.** This document is PENDING LOCK. It becomes the locked v1.1 spec only when Douglas approves it — in whole, or with amendments he dictates. No peer review in this pass changes that: Douglas is the Human In The Loop and the law.

**IPO-21.2 — The version plan.** This document is v1.1. At 12:12:12 on 12/12/2026, version 1.2 will be engraved, to memorialize the birthday of Douglas's teacher Cliff Holden (born 12 December 1919). Do not engrave v1.2 now. The provisional lockdown is 11:11:11 on 12/12/2026 (IPO-01.3, IPO-01.7).

**IPO-21.3 — After lockdown.** After the provisional lockdown, amendments continue by Douglas's rulings, each tagged PENDING LOCK, until an absolute lockdown is declared separately. The next work after this spec, in Douglas's own order, is: the Tauri wrapper's built installer tested on the clean test machine on the morning of Friday 11 December 2026 (delete first, then run the NSIS `.exe` as administrator from a clean base — IPO-15.8), the Windows-side validator, the finalisation sequence to 2005, and the next-stage any-location design (IPO-OPEN-34) — each only when Douglas says so.

**IPO-21.4 — The one-line rule that governs all of it.** BUGS ARE FREE. No paid model, no card, no charge, ever — not even 20p. The tagline is always "Bugs are free !!!". DBUG is spelled without an "e" between D and B. The bug ball mark is how the work is left on the walls of the world.

---

*End of IPO-REGIME-PHASE v1.1 — PENDING LOCK — written by Muse alone, 2026-12-10, for Douglas's approval before the provisional lockdown at 11:11:11 on Saturday 12 December 2026. Version 1.2 is engraved at 12:12:12 on 12/12/2026, in memory of Cliff Holden's birthday — not now.*
