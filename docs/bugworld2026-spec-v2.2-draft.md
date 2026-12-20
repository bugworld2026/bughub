# Bugworld 2026 — Specification v2.2 (DRAFT)

**Status: DRAFT — pre-foundation — NOT LOCKED — NOT PUBLISHED.**
Scope: Bugworld 2026 only (Bugworld 2027 need not keep this numbering).
Release / hard-lock: **22 December 2026**. Drafted 2026-12-16 from
Dbug Pro's design decisions of 2026-12-16, recording the whole design
discussion for the v2.2 documentation. Unresolved points are flagged
OPEN and are not invented here.

Redraft sequence 2026-12-16 evening (Dbug): scenario two minimum
**two embedded instances (2–10)**, outer renameable, inner exactly
`bugworld_project_1`; **whole-machine scan before install and before
delete** for the top of the hierarchy / port-leasing authority
(§2.1, §4, §7.1). Merge to main only after validation after
2026-12-20; work stays on branch `initialize-ipo-regime-v2-2-draft`,
with the 2026-12-18 six-server work on sandbox branch
`muse-productions-sandbox-2026-12-18` (see §13).

Companion local drafts:
`scripts/initialize_ipo_regime.v2.2-draft2.sh`,
`scripts/delete_ipo_regime.v2.2-draft2.sh`,
`scripts/initialize_ipo_regime.v2.2-draft2.ps1`,
`scripts/delete_ipo_regime.v2.2-draft2.ps1` (PowerShell pair:
**UNTESTED on Windows**, no pwsh parse check, until 2026-12-20,
BUGBASE PC1/PC2/PC3, PC2 Windows 11 main), portAllocator v2.2 drafts.

## 1. Stages and the two transitions

Two distinct transitions must not be confused:

1. **Inter-year transition** — at the Chinese New Year (Lunar New Year)
   new moon, not 1 January. Workflow transfers out of the GitHub
   organisation Bugworld 2026 into Bugworld 2027; the Bughub Orchestrator
   port ending increments with the year (26 → 27 → …). Organisations
   Bugworld 2026–2031 already exist; years through 2031 are reserved
   (the 2031 horizon is a birthday present from Dbug's wife on her 60th
   birthday in 2031).
2. **Regime transition** — IPO regime → pre-foundation → First
   Foundation → Second Foundation. The current work is a stage of the
   IPO regime / pre-foundation, not foundation. At First Foundation
   stabilisation: Orchestrator 2026, unelevated UBI 2005, unelevated
   UCI 2004 (UCI expansion OPEN).

"Ground zero" is associated with 9/11; each year on that date the
documentation may be reset to ground zero.

### 1.1 Transition table (cached, microseconds)

All transition instants in the adopted cache run through Bugworld **2049** (not 2050; 2050–2099 preserved as the five lease cells — M Pro relay correction, 2026-12-19). The instants until 2031 (plus the 2032 boundary) printed below are cached
**inline in the installer script**, down to six-digit microseconds, so
the script stays the same across years; `.bughub/config.json` is
generated from the table (bugworld year, orchestrator ending,
transition instant, next transition). The same table is printed here
so it can be double-checked and corrected if wrong.

**Method:** Skyfield (1.55) `almanac.moon_phases`, phase 0 (new moon =
ecliptic conjunction of Moon and Sun), over the JPL DE440s ephemeris
(`de440s.bsp`). **Time scale: UTC** (converted from TT with Skyfield's
ΔT model). The transition instant is the new moon instant itself.
The Lunar New Year calendar date is determined by the Beijing date of
the new moon (note 2030: 16:07 UTC on 2 Feb is 00:07 Beijing on 3 Feb).

| Into Bugworld | Transition instant (UTC) | Beijing |
|---|---|---|
| 2027 | `2027-02-06T15:56:07.253204Z` | 2027-02-06 23:56 |
| 2028 | `2028-01-26T15:12:31.044744Z` | 2028-01-26 23:12 |
| 2029 | `2029-02-13T10:31:31.675719Z` | 2029-02-13 18:31 |
| 2030 | `2030-02-02T16:07:31.715394Z` | 2030-02-03 00:07 |
| 2031 | `2031-01-23T04:31:01.021972Z` | 2031-01-23 12:31 |
| 2032 | `2032-02-11T06:24:16.960850Z` | 2032-02-11 14:24 |

**Verification note — please double-check and correct if wrong.**
Recomputing the 2027 instant on 2026-12-16 by the method above gave
`2027-02-06T15:56:07.253406Z`, 202 microseconds after the canonical
value in the table (`...07.253204Z`, Dbug's figure, kept as canonical).
That gap is a ΔT-model / timescale-version difference. Caveats:
microsecond digits are model precision, not physical accuracy; future
UTC labelling depends on predicted ΔT (Earth rotation) and any future
leap seconds. The TT instants are the stable part. Script cache and
this table were checked against each other on 2026-12-16: **no
mismatch** (2027 entry is the canonical value in both).

## 2. The fork: two install scenarios

1. **Scenario one — root.** The user can install the sibling pair at
   the root of the machine. Preferred default, as originally
   visualised. On Windows: `C:\.bughub` and `C:\dbug`.
2. **Scenario two — chosen location.** The user cannot, or does not
   wish to, install at the root; they choose a location.

On Muse's VM `/home/hatch` is **not** the root: a directory beside
`hatch` does not persist across VM replacement; only inside
`/home/hatch` persists. That machine is scenario two in practice
(location `/home/hatch/`, first folder `bugworld_project_0`).

### 2.1 Existence tests the script itself performs

- Which Bugworld iteration it is in, from the cached table (§1.1) —
  the Orchestrator ending is derived, never hard-coded.
- Scenario one: whether `dbug`/`.bughub` already exist at the root.
  Both present = already installed: report, health-check, change
  nothing. One present = rebuild the missing half.
- Scenario two: whether `bugworld_project_0` (or the renamed first
  folder) already exists at the chosen location: if so, stop and
  change nothing (no merging into an existing project).
- **Whole-machine scan (Dbug, 2026-12-16) — before install AND
  before delete.** The scripts scan the entire machine for the top
  of the hierarchy / port-leasing authority, to establish who leases
  ports and to detect multiple installs:
  1. a **verified root pair** (`.bughub` + `dbug` at the filesystem
     root; `C:\.bughub` + `C:\dbug` on Windows) outranks everything;
  2. otherwise a **verified scenario-two outer** anywhere: any outer
     name (renameable skin), proved by **contents, not name** —
     `.bughub` + `dbug` pair markers (`.bughub/config/bughub.json`,
     `config.json`, `db/bugbase.db` or `src/main.js`, and
     `dbug/workspace` or a node-type directory) **and** a child named
     exactly **`bugworld_project_1`** holding its own verified pair.
  A pair without the `bugworld_project_1` marker is a legacy
  single-pair install (pre-minimum-two), never a scenario-two top.
  **Deterministic dominance (Douglas, 2026-12-20).** Candidates are
  sorted canonically; scan order never decides. Precedence:
  (1) authentic naked pair at the **system root** (`C:\.bughub` +
  `C:\dbug`; Linux `/.bughub` + `/dbug`) is dominant by position,
  running or not — elsewhere defers, explicit root overwrite inherits;
  other-drive roots are ordinary outers. Incomplete root pair is not
  authentic, warns, and gains no dominance. (2) No root pair and a new
  naked root install becomes dominant. (3) Canonical home-root
  (`~/bugworld_project_0` outer or naked pair directly under home) is
  dominant by position. (4) Installing inside an authentic ancestor
  outer defers to that ancestor. (5) Otherwise exactly one healthy
  outer (health `bughub_root` matches candidate) is dominant;
  multiple healthy outers fail closed until the user confirms one via
  `BUGWORLD_CONFIRM_EXISTING_TOP`; explicit confirmation is recorded.
  (6) Stale non-position folders are warnings only — the new install
  is its own dominant. Deleting a dominant never auto-promotes a
  stale folder. Decision, reason code (`root-position`,
  `home-root-position`, `ancestor`, `healthy`, `user-confirmed`,
  `new-install`) and rejected candidates are recorded in the hierarchy
  manifest/log. Dominance is a fixed rule, not a general
  choice; user choices are explicit root overwrite, confirming one of
  multiple healthy outers, and optionally deleting stale folders.
  Stale authentic folders are offered for reversible Trash/Recycle Bin
  deletion, default keep, typed phrase per folder interactively;
  non-interactive deletion only for exact paths in
  `BUGWORLD_DELETE_STALE_TOPS`. Root/home-root, healthy, authority,
  ancestor and current-target folders are never offered.
  Delete reports the scanned top and the delete extent (target is
  the top / under it / separate) before the typed phrase.
  **Bounded scan, documented exclusions:** 30 seconds / 200,000
  entries / depth 12 by default (overridable for tests:
  `BUGWORLD_SCAN_ROOTS`, `BUGWORLD_SCAN_MAX_SECONDS/ENTRIES/DEPTH`;
  `--scan-root` / `-ScanRoot` test hook, `--machine-scan` /
  `-MachineScan` report-only). Excluded: system directories
  (`/proc`, `/sys`, `/dev`, `/run`, `/usr`, `/bin`, `/sbin`, `/lib`,
  `/lib64`, `/etc`, `/snap`, `/boot`; on Windows `Windows`,
  `Program Files`, `Program Files (x86)`, `ProgramData`,
  `$Recycle.Bin`, `System Volume Information`, `Recovery`), any
  `node_modules`/`.git`/`target`/`.cache`/`__pycache__`/`.secrets`,
  symlinks/junctions not followed, verified pair interiors not
  scanned (secret vault contents never read), permission errors
  counted and tolerated. Truncation at a bound is reported plainly:
  "none found" then means none within the bound, not proof of
  absence. Child tenancy/delete runs skip the scan (parent scanned).
  The Orchestrator mirrors the scan as `scanMachineHierarchy`
  (portAllocator draft) but does not rescan on startup.

## 3. Scenario one: root canonical ports

Sibling pair at the root: **Bughub Orchestrator on the year port**
(2026 in Bugworld 2026, 2027 in Bugworld 2027), **unelevated UBI
(Unique Bugworld Identity) straight to canonical 2005** and
**unelevated UCI straight to canonical 2004** (ending 04; elevated
UCI ending 24, canonical 2024, is not started in pre-foundation —
2026-12-18). 5005/5004 are no longer used for the default standard
root installation. The dominant `.bughub` Orchestrator at the root
is unambiguous — the dominant-identification problem is scenario
two only. The user may also install `bugworld_project_0` at the
root if they wish. Scenario one is the Windows path (root install);
scenario two is proven on Linux (2026-12-18).

## 4. Scenario two: flat bugworld_project_0..9 (corrected 2026-12-17)

- First folder default name **`bugworld_project_0`** — underscores
  exact, final character a digit/numeral, singular `project`
  throughout (`bugworld_project_1` … `bugworld_project_9`). The user
  **may rename the first folder anyway they wish**.
- This layout is **what the installer creates on the user's own
  machine** when they run the installation executable and choose
  these options; it is not directories in this repo.
- **Flat layout, NOT nested inside each other** (Dbug correction
  2026-12-17; nesting would make paths very long). Inside the first
  folder, all at that one level: **`.bughub`**, **`dbug`**,
  **`bugworld_project_1`**, and optionally
  **`bugworld_project_2`** through **`bugworld_project_9`** as
  siblings of `bugworld_project_1`, never inside it. Each
  `bugworld_project_N` folder holds its own sibling pair.
- The user determines **how many instances, 2–10 — minimum TWO
  embedded instances** (Dbug, 2026-12-16 evening, superseding the
  earlier 1–10): two = outer folder (renameable skin) plus exactly
  `bugworld_project_1` flat inside it, the findable marker the
  whole-machine scan verifies by contents (§2.1); ten =
  `bugworld_project_0` (unless renamed) with
  `bugworld_project_1` … `bugworld_project_9` side by side inside
  it. **One instance is refused** in shell, PS1 (untested) and
  wrapper alike; the default count is 2. The inner
  `bugworld_project_1` name is never renamed.
- Naming: the **bughub repo on GitHub** (`bugworld2026/bughub`) is
  not to be confused with **`.bughub`**, the directory inside this
  install structure.
- A sibling pair is two directories side by side in one location —
  `.bughub` (Orchestrator service) and `dbug` (unelevated UBI and
  unelevated UCI nodes). Only
  one sibling pair per location without conflict. Each pair is a
  **separate tenancy** with its own GUIDs and services.

## 5. Ports: SPAS, the 5000 series, year endings

**SPAS** = Standard Port Allocation Schema. The 5000 series
(5000–5999) has always been kept reserved in SPAS; it is now used to
get Bugworld instances started in scenario two. Emergency ports 2000,
2010, 2020 are allocated in SPAS for emergency use.

Pair *n* (1–10) binds:

- unelevated UCI: `5004 + (n-1)*100` — ending **04, unchanged** every
  year (5004, 5104, …, 5904), materialised and activated at install
  (2026-12-18; elevated UCI ending 24, 5024/5124, not started);
- unelevated UBI: `5005 + (n-1)*100` — ending **05, unchanged** every
  year (5005, 5105, …, 5905);
- Bughub Orchestrator: `5000 + (n-1)*100 + YY`, where **YY is the
  Bugworld year ending** — 26 now (5026, 5126, …, 5926); Bugworld
  2027 → 5027/5127; 2028 → 5028/5128; and so on, tied to the yearly
  Lunar New Year transitions (§1.1).

Maximum ten sibling pairs in the 5000 series. Two instances
therefore run **six servers** (per instance Orchestrator,
unelevated UBI, unelevated UCI), and the installer records the
**safety lock reserving all 5000-series allocations for Bug World
processes** in the client `sessions/.../db/bugbase.db`, with UCI
registration and UBI/UCI status (2026-12-18).

## 6. DBPA strategy

**DBPA** = Deterministic Bump Port Allocation ("strategy" is not part
of the acronym: "DBPA strategy"). Allocations are worked within the
first 10,000 ports; if an allocated port is occupied, **bump by
10,000** (5005 → 15005 → 25005), within the real TCP range (cap
65535). Requested vs bound ports are recorded per pair
(`.bughub/config/port-binding.json`; bumps also recorded in
bugbase.db by the Orchestrator). DBPA is already well defined in
previous documentation; the full SPAS documentation is to be provided
by Dbug on 2026-12-20 (OPEN: exact bump arithmetic beyond the worked
examples; bump read-back at restart).

## 7. Cells and leasing through bugbase.db

Further port allocations for a pair are given only through its Bughub
Orchestrator — the Orchestrator next to the `dbug` folder, its
immediate neighbour, or deferring up the hierarchy to the dominant
Orchestrator (§7.1; deferral protocol OPEN). Whoever is in charge
**leases** a port: no absolute guarantee, but a better chance of no
collision; on collision, apply the DBPA strategy. Everything goes
through the Bughub database, **bugbase.db**.

- A **cell** is 10 ports, tens-aligned, 0 through 9; the **0-ending
  port is not used**, held in reserve for emergencies (who may
  allocate it: OPEN).
- Cells are leased **working down** from the top of the instance's
  hundred-block (working up would collide with next year's ending).
- **Five cells maximum per instance** (Douglas ruling 2026-12-18), endings **50–99** (tens digit
  4–9), partly because year endings through 2031 are reserved.
  Worked example, pair 2 (5105/5126), in order: 5190–5199,
  5180–5189, 5170–5179, 5160–5169, 5150–5159, 5140–5149. "That's it.
  Don't give any more." Five cells = 50 ports, 45 usable; zero-ending emergency only; ending 49 reserved for Orchestrator year-port (5049 in 2049); safety lock reserves 5000-5999, 10 canonical projects x 100.
- The old whole-range (5000–5999) allocator behaviour is deprecated:
  sibling-pair ports are reserved. The portAllocator v2.2 draft
  implements downward cells, zero-reserve, six-cell cap, DBPA
  recording, all through bugbase.db.

### 7.1 Hierarchy: central hub, dominant, subsidiaries

A **central hub manages port bindings**. The hierarchy of
Orchestrators (Dbug, 2026-12-16):

- **`.bughub` at the root** (`C:\.bughub` on Windows) is the **top /
  most senior dominant** Orchestrator — the **"number one boss"**.
  Where a root pair exists, every other Orchestrator is subordinate
  to it.
- **Otherwise**, the Orchestrator in **`bugworld_project_0`**, or in
  the **renamed top folder**, is the most senior / dominant
  Orchestrator for that project.
- **Sibling project pairs are subsidiaries**: each of
  `bugworld_project_1` … `bugworld_project_9` defers **directly** to
  the top folder's Orchestrator — flat, not up a nested chain. A
  subsidiary does not lease on its own authority; it **defers up**.
- The **dominant leases and releases** ports for the hierarchy,
  through **bugbase.db** (§7). A lease is not an absolute guarantee;
  on collision, DBPA (§6) applies.
- A **renamed top folder** is recognised by **looking up and down**,
  never by its name alone: look **up** for a root `.bughub` or an
  ancestor pair above it (if found, it is a subsidiary of that more
  senior Orchestrator); look **down** for `bugworld_project_1`
  inside it (its flat sibling subsidiaries). The whole-machine scan
  (§2.1) extends look-up to the whole machine before install/delete,
  so an existing top that is not an ancestor is still found and
  remains the port-leasing authority.

**DESIGN DECISION — NOT CONFIRMED.** Declaring seniority at install
time — recording role (dominant/subsidiary), seniority rank, who a
pair defers to, and who the dominant is, in the pair's config
(`.bughub/config/bughub.json`, `.bughub/config.json`,
`.bughub/src/config/defaults.json`, `port-binding.json`; leases
themselves in `bugbase.db`) — is a **Muse proposal**, implemented
in the v2.2 drafts and flagged
`seniority_declaration_status: claude_proposal_unconfirmed`. The
hierarchy above is Dbug's design; this declaration mechanism still
needs Dbug's confirmation before the 2026-12-22 hard-lock. The
deferral protocol itself (discovery, forwarding a lease request up
to the dominant, release on delete, behaviour when the dominant is down)
remains OPEN (§12).

Delete follows the hierarchy: a whole project is deleted
**subsidiaries first, dominant last** (subsidiaries before the dominant that leases/releases
their ports), with one typed phrase; deleting the dominant — root
pair, or top folder while subsidiaries remain — is warned about in
plain words. The delete drafts do **not** yet notify a surviving
dominant or release leases in its bugbase.db (OPEN).

### 7.2 Canonical services map

Four dedicated cells / 40 a priori allocations, **2000–2039** in
principle, only up to 2026 in Bugworld 2026. Scenario-two instances
**mirror** the same offsets: **5000–5040, 5100–5140, … 5900–5940**,
so the same services can run in up to ten Bugworld projects on
different ports (e.g. project_0: tiangan-core 5001, agent-dashboard
5002 — never the 0-ending reserved port). Service names are
lowercase with dashes between words.

| Canonical | Service | Notes |
|---|---|---|
| 2000 | — | emergency-reserved |
| 2001 | tiangan-core | outside `dbug/workspace/services` |
| 2002 | agent-dashboard | |
| 2003 | alias-monitor | |
| 2004 | UCI | unelevated UCI; materialised + activated at pre-foundation install in scenario two (5004/5104) |
| 2005 | UBI | unelevated UBI, canonical (§3) |
| 2006 | script-writer | |
| 2007 | peer-api | |
| 2008 | bug-switch-control | |
| 2009 | first-foundation | |
| 2010 | — | emergency-reserved |
| 2011 | theia-blueprint | outside `dbug/workspace/services`; working |
| 2012 | gaia-machine | taking shape |
| 2013 | operations-report | |
| 2014 | encoder-model | |
| 2015 | secret-moon | |
| 2016 | bbc-book-editor | three words, like bank-account-manager |
| 2017 | multiplayer-api | |
| 2018 | bank-account-manager | **settled** (Dbug, 2026-12-16) |
| 2019 | second-foundation | |
| 2020 | — | emergency-reserved |
| 2021 | DSA1 | to be explained later (OPEN) |
| 2026 | Bughub Orchestrator | year port; 2027 after the transition (§1.1) |

Allocations exist for the other ports 2000–2026; details to come
(OPEN). There will be **two sets of nine services**; the first set
already includes UCI and UBI, which are wrappers reached through
each node's PTS (§10), so the **substantive count is 16**. Most
services will live in `dbug/workspace/services`; theia-blueprint
and tiangan-core live outside that directory. tiangan-core manages
the Cassette Mechanism (to be explained later, OPEN) and needs more
work. At the transition to First Foundation, content from the
current Bugworld year's dbug repo (including `workspace/sessions`
and `workspace/services`) will be downloaded to the user's machine.
**Update 2026-12-18:** `dbug/workspace/services` now holds the
pure-JavaScript wrappers `activate-uci-node` and
`activate-ubi-node` (shared logic in `_shared`; modes
`materialise` / `activate` / `activate-elevated`) — the
foundation-stage home of the UCI/UBI logic. At pre-foundation
install the user only runs the executable and does not yet have the
dbug folder, so the installer is self-contained and embeds the
logic. The installer **creates then checks
`services_manifest.json`** in the Bug World branch of sessions,
inside `config`: `canonical_services` empty, amendable as services
become ready at first/second foundation, and the supervisor check
**starts no canonical services by default** (default: no),
recording the outcome in the client bugbase.db. Douglas ruling
2026-12-18: the check also records **all six running servers** in
`running_servers` (name, instance/project, role, node, elevation
unelevated, port, `activated/running` status, ISO timestamp,
health URL); each child records its own three, the parent then
health-probes and finalises every instance manifest with the full
set (six for two instances). Only the six run by default, pinging
their bosses; no other service autostarts on VM restart —
explicitly not the Theia blueprint. Later scripts check the
manifest for available services and whether the user wants them
running before starting anything more (see §9). The
v2.2 installers declare this map in each pair's config (canonical
port + mirrored port + emergency ports); they do not start these
canonical services.

**Connector step:** developing the Bugworld services — **if they are
not present, develop them** — is an explicit step toward a bona fide
muse.ai connector, alongside the PTS binding principle (§10).
A connector claim must not run ahead of services that actually
exist and answer.

## 8. Questions the installer asks

Five named questions plus the fork choice and the confirmation phrase.
Enter accepts the default wherever a default exists, so a default run
asks as little as possible. Anything supplied by option is not asked.

Scenario two, in order (**7**):

1. Fork — install at the root? [Enter = yes/root; type NO for chosen
   location]
2. Username [Enter = `$USER`]
3. Environment variable (ENV) [Enter = 0]
4. Location [Enter = `$HOME`]
5. Name of the project [Enter = `bugworld_project_0`]
6. How many instances, 2–10, minimum two embedded [Enter = 2]
7. Confirmation phrase `INITIALIZE IPO REGIME` (no default)

Scenario one, in order (**4**): fork [Enter], username, ENV,
confirmation phrase. (Location/name/count do not arise.)

Delete runs the whole-machine scan first (§2.1) and reports the
top / delete extent, then asks exactly **1** typed phrase per run
(`DELETE BUGWORLD PROJECT` for a whole project tree,
`DELETE IPO REGIME` for one pair/root pair), plus a conditional root
acknowledgement only when a pointer exists. Root deletion is possible
but not recommended/non-standard where it would orphan knowledge of a
chosen location.

## 9. Identity: GUIDs, username, ENV

Each tenancy creates GUID_A, GUID_B, GUID_C, each in two parts:

- **GUID_AA completely secret — must not be revealed.**
- GUID_BA public (the Bugworld node), GUID_BB secret.
- GUID_CA public (the client node), GUID_CB secret.
- GUID_AB status unstated — treated as secret (OPEN).

The **dominant Orchestrator holds the GUID_A value**
(GUID_AA + GUID_AB) to identify the user's intention; all other
GUID values are subject to change (2026-12-18). Renamed
`bugworld_project_0` projects may sit side by side flat in the same
location, which is why the dominant must be known in scenario two.
Future scripts, each checking `services_manifest.json` for which
services are or are not online, will amend this initialization:
remove the client node settings completely to allow alternative
GUID_CA/GUID_CB; add GUID_DA/GUID_FA; add GUID_DB; and remove the
BugWorld GUID while keeping GUID_A, all other GUID values deleted
and replaced with new values.

Secret parts are never printed, logged or recorded outside the master
vault. GUIDs are 128-bit entropy expressed in base 63 over **FSC62+**
(Five Star Code: a–z 26 + 0–9 10 + A–Z 26 + dash = 63 characters);
22 characters cover 128 bits; public halves are 11 characters.

**Username** is display-only — the friendly name the system uses to
address the user (as Muse calls Dbug "Dbug Pro"). Characters as open
as possible: upper/lower case, spaces (e.g. "Douglas Dixon Westbury",
Dbug's legal passport name). It is not part of the encoding systems
and not the name of a node; never used in a path. Structured name
parts (title, first, middle names, last) may come later (OPEN).

**ENV** (environment) defaults to **0**, is user-settable at install,
and — unlike the username — is part of paths/encoding, so its
character set stays restricted.

Install targets: Windows and Linux now; macOS and Android later.

## 10. Node types, naming, PTS

Five canonical node types: `agent`, `alias`, `id`, `openid`,
`superid` (matching directories in the dbug repo root). "Agent" and
"alias" have special reserved meanings in Bugworld — "agent" is that
node type, not the general current usage. All five are
deterministically defined with no collision; full definitions to be
nailed down in this documentation (OPEN).

**Correction (Dbug, 2026-12-16 voice): not every GUID_BA generates a
superid-type node.** Node type depends on the GUID_BA characters:

- an uppercase letter present ⇒ `superid` (GUID_BA sits under
  `dbug/superid/`);
- an all-digits GUID_BA (very unlikely, about (10/63)^11 ≈ 1.6×10⁻⁹)
  ⇒ `id` node (`dbug/id/`);
- **every other character mix — no uppercase and not all digits, e.g.
  lowercase/dash/digit combinations — is UNDEFINED so far (OPEN).**
  Definitions for those mixes remain to be nailed down in the
  pre-foundation documentation; no type is invented for them here.
  (An earlier draft rule, "no uppercase + numeral ⇒ openid", was
  invented and is withdrawn; `openid`'s definition is among those
  still to be nailed down.)

A no-uppercase GUID_BA occurs about (37/63)^11 ≈ 0.29% of the time —
roughly **3 installs in 1,000** — and almost all of those are the
undefined mixes. **Draft handling, flagged for Dbug's ruling before
the 2026-12-22 hard-lock (OPEN-V22-5):** the installers classify
GUID_BA at generation time, before creating the tenancy, and **stop
with a clear message** on an undefined mix rather than inventing a
type. Trade-off: stopping hits ~3 in 1,000 installs (and can stop a
later child tenancy in a multi-instance run after earlier pairs
exist), while silently regenerating GUID_B until a defined type
appears would never stop but conditions the GUID entropy distribution
on its first 11 characters. A provisional placeholder type was
rejected because it invents a definition. Dbug to rule: stop,
regenerate, or define the missing mixes. Whether the same derivation
applies to GUID_CA (the client node) is also OPEN; the draft
installers do not classify GUID_CA.

**Framing (Dbug, 2026-12-16):** muse.ai users install Bugworld in
their own Muse VM (via the connector). The UBI MCP server sits
behind its own memory wall; the Bugworld services do **not** sit
behind that wall.

ID names use digits 0–9 with dash, any length (exact alphabet
counting OPEN: ten digits, dash would make eleven symbols).

Node naming: `base_name=000` (underscore, lower casing) in preference
to "node 000". `dbug000` is the node unelevated, `admin000` the same
node elevated. `base_name` vs `code_name` distinction OPEN.
Group 22's nodes are `base_name=000` to `base_name=004`, ID nodes.

**PTS** = path to server (not APTS, admin path to server). PTS and
node are bijective; one unelevated PTS per node. Construction:
`dbug` → node type (per the correction above: `superid` only when
GUID_BA contains an uppercase letter, `id` when all digits, undefined
otherwise) → GUID_BA directory (memory wall) → ENV directory
(default 0) → the 11 GUID_BA characters expanded one directory per
character → dash appended (12, even) → derived-pair folder (last two
characters) → `mcp/server.py`, very simply just that file
(`__pycache__` is Python's, not design). This standard always applies
when nodes are created. Connector principle: once a server at the end
of a PTS is bound to a port, muse.ai can connect to it. UCI and UBI
are wrappers reached through each node's PTS (§7.2). Connector step:
develop the Bugworld services if they are not present — no real
services are yet at a publishable point, and developing them is an
explicit step toward a bona fide muse.ai connector. Fuller PTS
documentation to be clarified by Dbug after 2026-12-20 (OPEN).

Elevation: joining a node collective gives elevated status, GRADE 1,
2 or 3; every node joining gets GRADE 3 unless part of an Admin Triad
in an agent team. A node can have many admin paths to server (full
explanation with the correct documentation, OPEN).

### 10.1 Admin-role grading (Dbug, 2026-12-19; final scheme confirmed by Douglas 2026-12-19)

The grading system applies **only to nodes with admin-role status**,
acquired by joining a node collective. It has **no bearing on the IPO
regime itself**: install scenario, ports, leasing and the six
pre-foundation servers are unchanged by a node's grade. A node of any
of the five types (`agent`, `alias`, `id`, `openid`, `superid`) may
hold a grade. Node collectives are `team`, `group`, `forum` and
`space`, and any further collective type developed in the future; the
team, with its three senior members, is the present focus.

This section is aligned to §13 of Muse Pro's complete v2.2 draft,
the final grading scheme ruled with Douglas on 2026-12-19 and
confirmed by Douglas for this branch the same day. **There is no
Grade 3.3.** Naming is consistent: the whole number gives the
**membership** (Grade 3 = guest, Grade 2 = activated guest,
Grade 1 = senior member), and the decimal elaboration gives the
**server state** recorded in the BUGWORLD bugbase. APTS is the admin
path to server; PTS is the path to server (§10). "Recorded" always
means recorded in the BUGWORLD bugbase; "materialised" means present
in the filesystem; "running" means the MCP server is up and
answerable.

**Grade 3 — guest member.** Acquired when a node joins as a guest,
taking a guest seat in a node collective, with a parallel elevated
`admin_role`. The node must be registered in the BUGWORLD bugbase,
and nothing more is required.

- **Grade 3.1 — guest, APTS materialised.** The guest also has an
  APTS materialised in the filesystem, recorded in the bugbase.
  Running is not stated: the record is not self-verifying, whether
  the APTS truly exists is known only by scanning for it
  periodically, and the server cannot yet be pinged or subjected to
  heartbeat health checks.
- **Grade 3.2 — guest, APTS and PTS materialised.** Both the APTS
  and the PTS are materialised and recorded. Running is not stated
  for either; verification is by periodic scan, as Grade 3.1.

**Grade 2 — activated guest, PTS running only.** The PTS is
materialised and running; the APTS is not running. Plain Grade 2 is
the PTS-only running label, closing the demotion gap truthfully.

- **Grade 2.1 — activated guest, APTS running.** The APTS is
  materialised and its MCP server is running. (PTS state is not
  stated by this designation.)
- **Grade 2.2 — activated guest, both running (gold standard for
  guest nodes).** Both APTS and PTS are materialised and running, or
  assumed running since last validation. Recheck demotes truthfully:
  APTS down → Grade 2, PTS down → Grade 2.1, both down → Grade 3,
  3.1 or 3.2 according to what remains materialised.

**Grade 1 — senior member.** Unelaborated, this designation tells us
that a node is a senior member of a node collective. A team has three
senior members, called the **Admin Triad**: **PRIMARY**,
**SECONDARY** and **TERTIARY**.

- **Grade 1.1 — senior, APTS materialised and activated.** The
  senior member has an APTS MCP server recorded, materialised and
  activated.
- **Grade 1.2 — senior, APTS and PTS registered.** Both the APTS
  MCP server and the PTS MCP server are registered, assumed running
  subject to testing.
- **Grade 1.3 — senior, simulation only.** A simulation of Grade
  1.2, used to record senior member nodes in the BUGWORLD bugbase
  with hypothetical paths. This is not a further step of activation
  beyond Grade 1.2; it is a recording mode, and a simulated senior
  member must not be treated as a live Admin Triad member.

| Grade | Membership | APTS | PTS | Verification | Bugbase record |
|---|---|---|---|---|---|
| 3 | Guest seat in a collective, parallel elevated `admin_role` | — | — | Registration only | Node registered; nothing more |
| 3.1 | Guest | Materialised in filesystem, running not stated | — | Periodic scan; no ping / heartbeat | APTS existence recorded |
| 3.2 | Guest | Materialised, running not stated | Materialised, running not stated | Periodic scan | APTS and PTS materialised, recorded |
| 2 | Guest, activated | Not running | Materialised and running | Ping (PTS) | PTS running, APTS not |
| 2.1 | Guest, activated | Materialised, MCP server running | Not stated | Ping (APTS) | APTS running |
| 2.2 | Guest, activated — gold standard | Materialised, running (or assumed since last validation) | Materialised, running (or assumed since last validation) | Ping; recheck demotes (APTS down → 2, PTS down → 2.1, both down → 3/3.1/3.2) | Both running |
| 1 | Senior member (Admin Triad: PRIMARY / SECONDARY / TERTIARY) | — | — | Membership | Senior membership recorded |
| 1.1 | Senior | Recorded, materialised, activated | — | Ping | APTS materialised and activated |
| 1.2 | Senior | Registered, assumed running subject to testing | Registered, assumed running subject to testing | Testing | Both registered |
| 1.3 | Senior, simulation only | Hypothetical | Hypothetical | None — not live | Simulation of 1.2, recorded as simulation only |

## 11. Restart resilience: VM/machine restart (requirement)

Added 2026-12-16 after a VM restart silently stopped the live
install's services: folders intact, ports silent, until restarted by
hand. For a muse.ai connector that silent gap is unacceptable —
Bugworld must not simply appear gone. This section is a requirement,
not a description of current behaviour everywhere; gaps are OPEN
(§12 item 10).

**What survives a restart:** all disk state — the sibling pairs, the
secret vault, `bugbase.db` including its lease rows, config, PTS and
`mcp/server.py`. Identity is not lost and nothing is reinstalled.

**What dies:** the running processes. A connected user gets a dropped
connection; any request in flight is lost, and a half-completed
state-changing request (for example a lease granted whose reply never
arrived) is indistinguishable from one that never happened. Ports sit
silent until services are restarted.

Requirements:

1. **Supervision.** Orchestrator, unelevated UBI and unelevated UCI
   services run under a supervisor (systemd on Linux; the Windows
   equivalent is OPEN), never as bare background processes. They
   restart automatically after process death and after machine/VM
   restart, in hierarchy order: dominant Orchestrator first, then
   subsidiary Orchestrators, then each pair's UBI and UCI servers.
   The supervisor starts **no canonical services by default**
   (2026-12-18; in pre-foundation the machine does not yet know the
   canonical services — `services_manifest.json`, §7.2, is created
   then checked). Teaching `supervise_ipo_regime` the UCI units is
   a follow-up (OPEN). Canonical unit definitions live with
   the install on persistent storage; where the supervisor's own
   registration does not persist (VM replacement), a bounded,
   idempotent recovery step re-registers and starts whatever is down,
   reading durable desired state first and never starting a second
   copy of a running service. An unmanaged copy holding a canonical
   port must yield it, so the supervised copy does not DBPA-bump.
2. **Reconnect with proof.** After a restart, the health answer must
   identify the same tenancy (public identity, e.g. GUID_BA) and
   disclose that a restart occurred (start time / uptime at minimum),
   so a reconnecting connector can tell "same tenancy, restarted"
   from "fresh install". Exact health fields are OPEN.
3. **Safe retries.** State-changing requests (port lease/release
   above all) must be idempotent or reconcilable: a client retrying
   after a lost reply must not double-apply the change. Lease state
   is checked against the rows in the dominant's `bugbase.db`, which
   survive the restart; the retry protocol (request identifiers,
   deduplication window) is OPEN.
4. **No silent gap.** If services cannot be restored, that failure
   must be visible (supervisor state, logs, health absent for a
   bounded time triggering recovery), not silent indefinitely.

### 11.1 Unelevated UBI (and UCI) activation and heartbeat recording

Added 2026-12-16 (Dbug: the unelevated UBI node's `mcp/server.py`
materialisation and activation must be recorded in `bugbase.db`, and
a stop must be detectable by heartbeat). **Update 2026-12-18:** the
unelevated UCI node is likewise materialised and activated at
install (5004/5104), registered with UBI/UCI status in the client
`sessions/.../db/bugbase.db`; the delete script stops UCI. The
state machine:

- **Materialised** — `mcp/server.py` written at the node's PTS;
  recorded by the installer in `node_pts` (already the case).
- **Activated** — server started and bound to its port; recorded by
  **the server itself** in `mcp_activations`, because only the server
  knows it bound, its process id, and whether it later stopped
  gracefully. The row carries port, process id, `started_at`,
  readiness/health, and `health_endpoint` recorded truthfully as
  `http://127.0.0.1:<port>/health` — since 2026-12-18 both MCP
  templates (UBI and UCI, applied four times across two Bug Worlds)
  speak HTTP (`GET /health`, `POST /mcp` initialize/ping, CORS) as
  well as UBI's legacy framed TCP, and each pings its boss
  Orchestrator at startup and heartbeats regularly
  (`POST /bughub/v1/mcp-servers/heartbeat`, every 15s; one row
  per service overwritten each beat, stale after 45s, offline
  after 60s, only status transitions logged as events), recorded
  in that Bug World's `.bughub` bugbase.db
  (`mcp_server_heartbeats` last-seen/status).
- **Running** — proved only by a fresh heartbeat: the server updates
  `last_heartbeat_at` every 2 seconds (and the instance row's
  `last_heartbeat_at`/`health`). Fresh heartbeat is the only positive
  proof of running.
- **Stopped, gracefully** — on SIGTERM/SIGINT the server records its
  own stop (`state='stopped'`, `stop_kind='graceful'`, `stopped_at`)
  before exiting. Certain knowledge.
- **Presumed stopped** — kill, crash or VM restart records nothing,
  because the server cannot. After three missed beats (heartbeat
  older than 7 seconds) the open activation is marked
  `state='presumed_stopped'`, `health_state='unknown'`, last-seen
  preserved. Certainty is never claimed. Marking is done by a sweep:
  the Orchestrator every 2 seconds where the v2.2 Orchestrator drafts
  are deployed, and `supervise_ipo_regime.v2.2-draft.sh --mark-stale`
  (also run by its `--ensure` recovery) otherwise. The state is in
  any case derivable at read time from heartbeat age.
- **Reconciled on restart** — when a new activation for the same PTS
  opens, any still-open previous row is closed first as
  `stop_kind='ended_without_graceful_stop'` with `stopped_at` set to
  its last heartbeat. A reconnecting connector can therefore read a
  truthful history: same tenancy, restarted at T, gap from last
  heartbeat to the new activation — requirement 2's proof, in the
  database rather than only in a health answer.

- **Delete consistency** — before stopping a pair, the delete
  scripts report its latest activation/heartbeat state from
  `bugbase.db` (never the secret vault); after stopping, they record
  the server's own graceful stop if it recorded one, otherwise mark
  any still-open activation `presumed_stopped` (last heartbeat
  preserved, certainty never claimed) in `bugbase.db` and in the
  delete log, before the folders are removed.

**Where activations live:** the pair's **local**
`.bughub/db/bugbase.db`, not the dominant's. Activation is local
process state tied to the local `node_pts` row; port leases are
machine jurisdiction and remain dominant-only (§7). Whether the
dominant should also mirror subsidiary activations for a single
machine-wide view is OPEN (§12 item 10). Schema: `mcp_activations`
gains `last_heartbeat_at`, `stopped_at`, `stop_kind`, `state`,
migrated idempotently (installer schema, `database.v2.2-draft.js`,
schema draft, and server.py itself all ensure them), backward
compatible with existing rows. Recording is best-effort: a database
failure is logged and never stops the server serving.

Working proof (2026-12-16, Muse's VM): the live two-pair install
runs under systemd (`bughub-pair1/2-orchestrator`, `bughub-pair1/2-ubi`,
`Restart=on-failure`, `WantedBy=default.target`, canonical units in
`.bughub/systemd/`), installed by
`scripts/supervise_ipo_regime.v2.2-draft.sh`, whose `--ensure` mode is
the idempotent recovery step. Verified: killing all four processes
(`kill -9`) auto-restarted them with health OK on 5026/5126 and UBI
listening on 5005/5105; simulating VM replacement (units unlinked,
services down) and running `--ensure` restored all four. A saved
15-minute recovery check runs `--ensure` so replacement is healed
without human action. Activation/heartbeat (§11.1) verified live
2026-12-16: both pairs opened `mcp_activations` rows on bind
(5005/5105, `state='running'`) with heartbeats advancing every
2 seconds; a supervised restart of pair 1 closed its row
`stop_kind='graceful'` and opened a new one; `kill -9` on pair 2's
UBI was auto-restarted by systemd and the new activation closed the
previous row `ended_without_graceful_stop` at its last heartbeat.
Throwaway test `scripts/test_ubi_heartbeat.v2.2-draft.py` proves the
full machine including stale-heartbeat `presumed_stopped` marking.
**Unverified:** true VM replacement end-to-end (cannot be forced
from inside the VM), Windows supervision and Windows graceful-stop
signal behaviour, requirement 3 (idempotent retries), and the
Orchestrator-draft heartbeat sweep deployed live (the live
Orchestrators still run the installer-embedded code; the
`--mark-stale` sweep covers the live install).

## 12. Open questions (flagged, not settled)

1. GUID_AB public or secret?
2. UCI expansion; ID alphabet exact counting; `base_name` vs
   `code_name`; full definitions of the five node types — including
   which node type (if any) a GUID_BA with no uppercase letter and
   not all digits generates (§10 correction), whether the GUID_BA
   derivation also applies to GUID_CA, and the OPEN-V22-5 ruling:
   stop (~3 in 1,000 installs), regenerate (conditions the GUID
   distribution), or define the missing mixes, before hard-lock.
3. Seniority declaration at install in config/bugbase.db — Muse
   proposal, **NOT confirmed** by Dbug (§7.1); deferral protocol
   between Orchestrators (discovery, forwarding lease/release up
   the chain, authority, dominant-down behaviour, release on
   delete); root pair cell leasing (draft: `pair_index` null in
   root mode, allocator refuses leases without a pair index);
   remaining canonical allocations 2000–2026 and DSA1 (§7.2).
4. Pair-index discovery (request / instance row / installer config /
   registration); `is_primary` leasing refusal under the sibling-pair
   design; instance registration recording pair index.
5. DBPA bump read-back at restart; two pairs bumping to the same port;
   exact bump arithmetic (SPAS documentation due 2026-12-20).
6. Emergency use of 0-ending ports: who, under what authority, how
   recorded/released. Partial-cell policy when one usable port is
   externally occupied.
7. Schema migration home (database.js only before lock?); embedded
   allocator copies in the installer regenerated from the locked file
   with hashes after approval. Standalone installer without the
   companion drafts currently falls back to the embedded older
   allocator — flagged STUB.
8. Transition table verification (§1.1) — correct the microseconds if
   wrong; ΔT/leap-second caveats.
9. Structured username parts; connector surface and first-test pass
   criteria; authentication/revocation.
10. Restart resilience (§11): Windows supervision mechanism and
    Windows graceful-stop signal behaviour for server.py; health
    restart-disclosure fields beyond the activation history;
    idempotent-retry protocol for lease/release; whether supervision
    is installed by the installer itself or as a separate step; true
    VM-replacement recovery test; whether the dominant mirrors
    subsidiary activations (§11.1); heartbeat/stale intervals
    (draft: 2s/7s) before hard-lock.
11. Elevated ports ruled canonical by Douglas 2026-12-18: elevated
    UCI ending 24 (2024, 5024/5124), elevated UBI ending 25 (2025,
    5025/5125). Elevated = admin role; no admin roles in
    pre-foundation, needed for first foundation. Supervise script
    UCI units (restart supervision of UCI) follow-up. PS1 mirroring
    of the 2026-12-18 six-server/manifest changes, for Windows
    validation 2026-12-20.
12. Whole-machine scan (§2.1): bound values (30s/200k/depth 12) and
    exclusion list before hard-lock; multiple-outer ambiguity
    resolution; demotion/succession when a root pair is installed
    over, or the top is deleted leaving, other installs; legacy
    single-pair migration to minimum-two; Windows scan behaviour
    (drive roots, junctions) untested until 2026-12-20.

## 13. Implementation state at draft date (2026-12-16)

Branch `initialize-ipo-regime-v2-2-draft` only; **no merge to main
until after validation after 2026-12-20** (Dbug). Tested on Muse's
VM (throwaway, isolated): simulated root 2026/2005 and
Bugworld-2027 2027/2005, root already-exists, renamed 2 (cell lease
5190–5199 verified in bugbase.db), DBPA bump 5005→15005, non-root
10 (all health ok), project delete cycles. Redraft 2026-12-16
evening additionally: `scripts/test_machine_scan.v2.2-draft.py`
(renamed outer found by contents + marker, root pair outranks,
single-instance refused creating nothing, delete scan extent,
graceful + presumed-stopped heartbeat records on delete),
portAllocator tests including scan/minimum-two, heartbeat test
`scripts/test_ubi_heartbeat.v2.2-draft.py`, and a full throwaway
renamed-outer 2-instance install/delete cycle on offset ports.
Live install untouched by these tests.
Live VM test left in place per Dbug: scenario two at
`/home/hatch/bugworld_project_0`, two instances (5005/5026,
5105/5126), running. The earlier `/home/hatch/dbug` + `/home/hatch/.bughub`
tenancy was not disturbed (its services were not listening; 2026/5005
free before the live install, so no DBPA bump was needed).

PowerShell pair (`initialize_ipo_regime.v2.2-draft2.ps1`,
`delete_ipo_regime.v2.2-draft2.ps1`): hierarchy (§7.1) and canonical
services map (§7.2) mirrored into the drafts — seniority declared in
generated config, flagged `claude_proposal_unconfirmed`; fork, root
2005/2026, flat sibling projects, questions, GUID secrecy and transition
microseconds preserved. **UNTESTED on Windows until 2026-12-20
(BUGBASE-PC1/PC2); no pwsh on the build VM, so not even a parse
check this round** (embedded scan/heartbeat Python syntax-checked
only). Neither PS1 was executed in this strand. Exact Sunday steps:
`BUILD-WINDOWS.md`.

**Update 2026-12-18 (sandbox branches
`muse-productions-sandbox-2026-12-18` in both repos; main and the
v2.2 draft branch untouched).** Wrappers
`dbug/workspace/services/activate-uci-node` +
`activate-ubi-node` + `_shared` (pure JavaScript, modes
materialise/activate/activate-elevated) pushed; each project's `dbug/workspace/dashboard.html` shows only its own three servers, 3 of 3 The bughub initialize script is
self-contained and creates six running servers (5026/5126,
5005/5105, UCI materialised+activated 5004/5104), creates then
checks `services_manifest.json` (canonical services empty,
supervisor default starts none; all six running servers recorded
with timestamp/activated-running status, six-only autostart),
records client bugbase.db
UBI/UCI status and the 5000-series safety lock; delete stops UCI.
Sandbox install/delete tested exit 0, six ports up then free.
Update 2026-12-18 evening: five-cell allocation is implemented
(portAllocator [9,8,7,6,5], zero-ending emergency only, 45 usable,
tests 23 pass), per-project dashboards show only their own three
servers (3 of 3), the installer builds a runtime dbug/workspace/index.html beside
dashboard.html (index-location correction 2026-12-19) and
opens only that page in the default browser (scenario one: single
naked sibling pair at root; scenario two: 2-10 dashboards,
project_0-9), and the PS1 scripts mirror the shell final state.
Next: Sunday 2026-12-20 Windows testing on BUGBASE PC1 (Windows 10,
modest RAM; PC2 Windows 11 main, PC3 very little RAM), then review
of pull requests #2 (DO NOT MERGE until then), ahead of the
2026-12-22 hard-lock.

### Correction, 2026-12-19 (M Pro relay)

Unelevated UCI materialise **and activate** was directed explicitly on
2026-12-17 and is **not** the forgotten second initialize step.
Spec §12 item 13 remains open.


### Installer executables and languages (checked 2026-12-19, Douglas)

Douglas does not mind which language the installer executables are
written in, provided the files are shared in this repository and
documented correctly here. The accurate position is:

- **Earlier Rust/Tauri wrapper:** `wrapper/` in this repository holds
  the full Rust/Tauri wrapper source (`src-tauri/src/main.rs`, Cargo
  files, `tauri.conf.json`, web front end, icons, embedded scripts),
  created on Linux and built on Windows, producing MSI and NSIS
  installers. Deletion through that app was proven on a clean test
  machine; initialization through it was not yet proven (see
  `docs/IPO-REGIME.md`). It remains in the repository as the earlier
  wrapper; it is **not** the current v2.2 pre-foundation
  `BUGWORLD-Setup` executable.
- **Current Windows executable:** `BUGWORLD-Setup.exe` is written in
  **Go**. Source shared at `installer/windows/main.go` (with
  `installer/windows/README.md` build instructions). It embeds the
  current PowerShell pair `scripts/initialize_ipo_regime.ps1` and
  `scripts/delete_ipo_regime.ps1`, offers Install/Delete/Quit plus
  `--install`/`--delete`, extracts to a private per-run temporary
  directory, and forwards arguments. Untested on Windows until
  Sunday 2026-12-20 on BUGBASE PC1.
- **Current Linux executable:** `BUGWORLD-Setup-Linux` is written in
  **C**. Source shared at `installer/linux/main.c` (with
  `installer/linux/README.md`). It embeds the current shell pair
  `scripts/initialize_ipo_regime.v2.2-draft2.sh` and
  `scripts/delete_ipo_regime.v2.2-draft2.sh`, extracts to a private
  per-run mkdtemp directory (0700), and offers the same
  menu/`--install`/`--delete` interface. Tested here: install and
  delete exit 0, six servers healthy.
- **Alignment rule:** shell script change → PS1 alignment → both
  executables rebuilt, every time.
- **Sharing:** installer sources and all current scripts are shared
  on branch `initialize-ipo-regime-v2-2-draft` of
  `bugworld2026/bughub`. Built binaries are **not** committed to the
  repository; they are shared via the Google Drive folder
  "BUGWORLD installer 2026-12-19" (dbugproductions@gmail.com) for
  colleague pickup, with current SHA-256 hashes recorded in
  report_0 / the Sunday checklist (hashes change on every rebuild,
  so they are not frozen in this specification).
