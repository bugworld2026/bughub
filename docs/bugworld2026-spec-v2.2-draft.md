# Bugworld 2026 — Specification v2.2 (DRAFT)

**Status: DRAFT — pre-foundation — NOT LOCKED — NOT PUBLISHED.**
Scope: Bugworld 2026 only (Bugworld 2027 need not keep this numbering).
Release / hard-lock: **22 December 2026**. Drafted 2026-12-16 from
Dbug Pro's design decisions of 2026-12-16, recording the whole design
discussion for the v2.2 documentation. Unresolved points are flagged
OPEN and are not invented here.

Companion local drafts (untracked, nothing pushed):
`scripts/initialize_ipo_regime.v2.2-draft2.sh`,
`scripts/delete_ipo_regime.v2.2-draft2.sh`, portAllocator v2.2 drafts.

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

All transition instants until 2031 (plus the 2032 boundary) are cached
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

## 3. Scenario one: root canonical ports

Sibling pair at the root: **Bughub Orchestrator on the year port**
(2026 in Bugworld 2026, 2027 in Bugworld 2027), **unelevated UBI
(Unique Bugworld Identity) straight to canonical 2005**. 5005 is no
longer used for the default standard root installation. The user may
also install `bugworld_project_0` at the root if they wish.

## 4. Scenario two: nested bugworld_project_0..9

- First folder default name **`bugworld_project_0`** — underscores
  exact, final character a digit/numeral, singular `project`
  throughout (`bugworld_project_1` … `bugworld_project_9`). The user
  **may rename the first folder anyway they wish**.
- Inside the first folder, three directories: **`.bughub`**, **`dbug`**,
  **`bugworld_project_1`**.
- Nested chain: `bugworld_project_0` holds its sibling pair and
  `bugworld_project_1`; that holds its pair and `bugworld_project_2`;
  and so on to `bugworld_project_9`.
- The user determines **how many instances, 1–10**: one = just
  `bugworld_project_0` (or renamed), no further; two =
  `bugworld_project_1` nested inside; ten = `bugworld_project_0`
  (unless renamed) through `bugworld_project_9`.
- A sibling pair is two directories side by side in one location —
  `.bughub` (Orchestrator service) and `dbug` (unelevated UBI). Only
  one sibling pair per location without conflict. Each pair is a
  **separate tenancy** with its own GUIDs and services.

## 5. Ports: SPAS, the 5000 series, year endings

**SPAS** = Standard Port Allocation Schema. The 5000 series
(5000–5999) has always been kept reserved in SPAS; it is now used to
get Bugworld instances started in scenario two. Emergency ports 2000,
2010, 2020 are allocated in SPAS for emergency use.

Pair *n* (1–10) binds:

- unelevated UBI: `5005 + (n-1)*100` — ending **05, unchanged** every
  year (5005, 5105, …, 5905);
- Bughub Orchestrator: `5000 + (n-1)*100 + YY`, where **YY is the
  Bugworld year ending** — 26 now (5026, 5126, …, 5926); Bugworld
  2027 → 5027/5127; 2028 → 5028/5128; and so on, tied to the yearly
  Lunar New Year transitions (§1.1).

Maximum ten sibling pairs in the 5000 series.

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
immediate neighbour, or deferring to a more senior Orchestrator (root
pair has top seniority; deferral protocol OPEN). Whoever is in charge
**leases** a port: no absolute guarantee, but a better chance of no
collision; on collision, apply the DBPA strategy. Everything goes
through the Bughub database, **bugbase.db**.

- A **cell** is 10 ports, tens-aligned, 0 through 9; the **0-ending
  port is not used**, held in reserve for emergencies (who may
  allocate it: OPEN).
- Cells are leased **working down** from the top of the instance's
  hundred-block (working up would collide with next year's ending).
- **Six cells maximum per instance**, endings **40–99** (tens digit
  4–9), partly because year endings through 2031 are reserved.
  Worked example, pair 2 (5105/5126), in order: 5190–5199,
  5180–5189, 5170–5179, 5160–5169, 5150–5159, 5140–5149. "That's it.
  Don't give any more." Six cells = 60 ports, 54 usable.
- The old whole-range (5000–5999) allocator behaviour is deprecated:
  sibling-pair ports are reserved. The portAllocator v2.2 draft
  implements downward cells, zero-reserve, six-cell cap, DBPA
  recording, all through bugbase.db.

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
6. How many instances, 1–10 [Enter = 1]
7. Confirmation phrase `INITIALIZE IPO REGIME` (no default)

Scenario one, in order (**4**): fork [Enter], username, ENV,
confirmation phrase. (Location/name/count do not arise.)

Delete asks exactly **1** typed phrase per run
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
nailed down in this documentation (OPEN). `superid` contains uppercase
letters (e.g. GUID_BA sits under `dbug/superid/`). ID names use digits
0–9 with dash, any length (exact alphabet counting OPEN: ten digits,
dash would make eleven symbols).

Node naming: `base_name=000` (underscore, lower casing) in preference
to "node 000". `dbug000` is the node unelevated, `admin000` the same
node elevated. `base_name` vs `code_name` distinction OPEN.
Group 22's nodes are `base_name=000` to `base_name=004`, ID nodes.

**PTS** = path to server (not APTS, admin path to server). PTS and
node are bijective; one unelevated PTS per node. Construction:
`dbug` → node type → GUID_BA directory (memory wall) → ENV directory
(default 0) → the 11 GUID_BA characters expanded one directory per
character → dash appended (12, even) → derived-pair folder (last two
characters) → `mcp/server.py`, very simply just that file
(`__pycache__` is Python's, not design). This standard always applies
when nodes are created. Connector principle: once a server at the end
of a PTS is bound to a port, muse.ai can connect to it. Fuller PTS
documentation to be clarified by Dbug after 2026-12-20 (OPEN).

Elevation: joining a node collective gives elevated status, GRADE 1,
2 or 3; every node joining gets GRADE 3 unless part of an Admin Triad
in an agent team. A node can have many admin paths to server (full
explanation with the correct documentation, OPEN).

## 11. Open questions (flagged, not settled)

1. GUID_AB public or secret?
2. UCI expansion; ID alphabet exact counting; `base_name` vs
   `code_name`; full definitions of the five node types.
3. Seniority/deferral protocol between Orchestrators (discovery,
   forwarding, authority, senior-down behaviour); root pair cell
   leasing (draft: `pair_index` null in root mode, allocator refuses
   leases without a pair index).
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

## 12. Implementation state at draft date (2026-12-16)

Local drafts only; originals untouched; nothing pushed or committed.
Tested on Muse's VM (throwaway, isolated): simulated root 2026/2005
and Bugworld-2027 2027/2005, root already-exists, non-root 1, renamed
2 (cell lease 5190–5199 verified in bugbase.db), DBPA bump
5005→15005, non-root 10 (all health ok), project delete cycles.
Live VM test left in place per Dbug: scenario two at
`/home/hatch/bugworld_project_0`, two instances (5005/5026,
5105/5126), running. The earlier `/home/hatch/dbug` + `/home/hatch/.bughub`
tenancy was not disturbed (its services were not listening; 2026/5005
free before the live install, so no DBPA bump was needed).
