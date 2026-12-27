# Bugworld 2026 — Specification v2.2 (COMPLETE DRAFT, updated 21 December 2026, rev5)

## Hard-lock status addendum — 22 December 2026

**Status: HARD-LOCK CANDIDATE — pushed to branch
`initialize-ipo-regime-v2-2-draft` at Douglas Westbury's instruction
on 22 December 2026. NOT merged to `main` and NOT declared locked
final until Douglas gives his explicit merge word and rules on the
open questions below. No rulings have been invented in this addendum.**

Proven since rev5 was drafted (BUGBASE PC1, Windows 10, and Linux):
RUN 15 delete passed; RUN 16 flat scenario-two install passed and
its live delete closed the RUN 15 live-server caveat; Option B
(authoritative runtime config behind the sessions fork, no
`dbug/workspace/config`, legacy stub gone, old-layout installs
deletable) is implemented and proven on Windows and Linux; RUN 18
succeeded leaving the system clean with no Bug World instances;
RUN 19 forbidden-name test passed on the canonical build
`BUGWORLD-Setup.exe`, 2,668,544 bytes, SHA-256
`71ffeaea55fe1bc7ab76a49509292cfeed8b9ba94d1994541fb7d780689b4fd3`
(the RUN18 build; Drive copy not to be overwritten meanwhile).
The four initialize/delete scripts in this commit are the canonical
script set accompanying that build: Linux-tested and
Windows-proven through RUN 18/19. The installer Go/C wrapper
sources in this repository were not re-verified against that build
in this snapshot and remain as at the previous branch head.

Not proven / not implemented: RUN 17 foreign-holder has not
started. Hierarchy port leases (relay 28, ruled by Douglas
21 December 2026 22:21 GMT, §7.5) and the live lunar-year
transition protocol are ruled/specified design only — no
implementation or proof is claimed. The wholesale scan union and
the one-authority audit are still owed.

Open at the lock: the 35 ruling questions in
`docs/v2-2-ruling-questions-2026-12-22.md` (including Q1/Q2
acceptance of the RUN 18/19 results and Q3, RUN 17 before or after
the lock) and the Annex C lock-candidate conflicts in this
document are preserved unresolved for Douglas's ruling. Peer-api
F4/F8 and the PARAM/APTS case/shape questions likewise remain open
as recorded in §16/§17.

Bugs are free !!!


**Status: DRAFT — pre-foundation — NOT LOCKED — NOT PUBLISHED.**
**Prepared:** 19 December 2026 by Muse Pro (dbug.pro@mail.com account),
at Dbug Pro's instruction, for validation by Muse Productions.
**Updated:** Monday 21 December 2026 (morning) by Muse Productions,
at Douglas Westbury's instruction, with everything known for certain
at that point, for the hard-lock tomorrow. **Rev2 (late morning,
21 December):** revised per relay 21 from Muse Pro via Douglas —
RUN 15 delete PASS, Douglas's Option B ruling, and M Pro's spec
review corrections. **Rev3 (afternoon, 21 December):** revised per
**M Pro relay 22** (RUN 15–16 PASS, Option B proven on Windows,
forensic inventory, Douglas's rulings of 21 December, forensic-fix
build), which supersedes M Pro relay 21 and carries forward
everything in it still live. Note the numbering: M Pro relay 22 is
distinct from Muse Productions' own relay 22 to M Pro. **Rev4
(evening, 21 December):** revised per **relay 26** (memory-wall
correction, RUN18 build, governance audit flags; relay 25 stale
in part, its vault/defaults/services material standing as stated
there), the **evening additions report** (17:36–18:06 GMT:
moon sequence, live transition, workspace structure,
`version_control`, UNCLE, identical `.bughub`, Tiangan outline,
three streams), and a comparison against M Pro's **lock
candidate** (27 pp., 15:40 GMT instruction; Annex C — agreements
and conflicts flagged, neither draft silently adopted where they
differ). Rev1, rev2 and rev3 are preserved untouched. **Rev5 (late
evening, 21 December):** revised per **relay 28** — hierarchy
port-lease logic **ruled by Douglas 22:21 GMT 21 December 2026**
(§7.5), arising from the RUN18 PRE#1/#2 fault in which two
scenario-two projects both claimed canonical ports and purged
each other's live servers. The logic is ruled design; relay 28
claims no implementation or proof of it, and none is claimed
here. Rev4 is preserved untouched.
**Hard-lock:** Tuesday 22 December 2026. The lock scope is
**Bugworld 2026 pre-foundation initialize/delete only**; Monday's
PC1 proof results are the last evidence feeding it. **Scope:**
Bugworld 2026 only (Bugworld 2027 need not keep this version
numbering), pre-foundation initialize/delete only — a simple base,
correctly and thoroughly defined, with no deprecated ideas bleeding
in from earlier drafts. Node collectives, PARAM and Grades 1/2/3
(§11, §13) reach beyond that basic IPO regime: they belong to the
admin-role/foundation side, not to pre-foundation IPO onboarding.
**Grade 0 is the exception** (Dbug, 2026-12-19 17:36 GMT): it is the
pre-foundation grade for an unelevated node registered in the
client bugbase, and it does bear on how the initialize IPO
scripts must behave for a new user who may have neither Python
nor terminal access (§8, §13).

**How to read this update.** Four kinds of statement are kept
separate throughout, and must not be blurred at the lock:
**(R) Douglas's rulings** — settled design, dated where known;
**(P) proven** — run and passed on BUGBASE PC1 (Windows 10) or on
Linux, through RUN 16; **(I) implemented but unproven** — built and
Linux-tested where stated, awaiting PC1 or other proof;
**(O) open / gated** — awaiting Douglas's ruling, a proof run, or
documents. §15 is the dated status record, §16 the open list,
§17 the checklist for Douglas to rule on at the lock, and Annex A
the dated change record. Executable hashes are **not** frozen in
the normative text (the convention already stated in §8); the one
canonical build for today's proof is named, with its hash, only in
the dated status annex (§15 / Annex A), because a hash identifies a
build under test, not the specification.

**Headline state, late evening Monday 21 December 2026.** Windows
scenario-one root install, Windows flat scenario-two install and
Windows delete-by-scan — including stopping **live** servers in
both pairs — are all **proven on BUGBASE PC1**: **RUN 15 delete
PASS** (10:49 GMT, root pair, servers already stopped) and the
**RUN 16 full cycle PASS** (flat scenario two at
`C:\\bugworld_project_0`, 2 instances, six healthy, Grade 0.2,
manifest 6, relative links verified, then live delete of both
pairs, subsidiaries first, wrapper verified gone, six ports free,
exit 0). RUN 15's live-stop caveat is **fully closed**. One
confirmation per install/delete, 3-attempt re-prompt on a
mis-typed phrase with nothing changed, and empty-wrapper
recognition are all (P). **Option B is implemented and proven on
Windows and Linux** (§8): no `dbug/workspace/config`, runtime
config and cascade resolvers under
`sessions/{GUID_BA}/{ENV}/config`, legacy UCI stub gone,
old-layout installs still deletable. A forensic inventory of the
Option B install (§15) produced Douglas's afternoon rulings (§8:
display names, naming-by-context, memory-wall identity,
`hierarchy.json` behind the Bugworld fork, reset tools as future
scope), implemented in the forensic-fix build, since superseded. **Evening
correction (R, relay 26, 21:09–21:17 GMT): the memory wall inside
every first-level `dbug` directory is always `{GUID_BA}/{ENV}`**
(including singular `cassette`); `GUID_CA` never forms the wall
outside sessions, whose two forks are the sole exception; the UCI
PTS shape is corrected accordingly (§10), UBI unchanged. The
corrected **RUN18 build** is canonical on Drive (dated §15; Linux
proven, **Windows proof pending**). **RUN17 foreign-holder has
not started**; forbidden-name numbering beyond "RUN18 build" is
flagged for Douglas to settle (§15/§16). **Evening additions
(R/O, §1.2–§1.3, §8):** live year transition specified, not
implemented — watcher, ten-minute countdown naming Fire Horse →
Fire Goat, close-reset-restart every year through 2049, missed-
instant catch-up; transition cache 2026–2049 built and
cross-checked, alignment into scripts open; workspace
`docs`/`tools/{html,sh,ps1}/relay` structure ruled, not yet built
into the installer; `version_control` shell draft tested, PS1
unproven; UNCLE naming table with `tools`/`utilities` and
placement open; identical `.bughub` code, only top hierarchy uses
it; Tiangan outline as boundary material at Douglas's direction.
Deterministic dominance stands: **stale folders elsewhere never
win**. **Hierarchy port leases (R, relay 28, Douglas 22:21 GMT;
§7.5): canonical ports are per hierarchy, not per project** —
one leasing authority per machine with a registry in its
`bugbase.db`, installer asks before creating anything, first
group reserves the whole 5000 series (project_0 plus
project_1..9, blocks 5000..5900), further groups DBPA-bumped
+10,000 per group preserving the last four digits, purge only
inside the project being installed/deleted, delete releases
leases with succession inheriting the registry, delete menu
lists all with penultimate delete-all and Q quit, leases
year-scoped expiring at lunar new year. **Ruled, not yet
implemented or proven** — the PRE#1/#2 cross-project purge is
the fault this closes in design; its fix awaits implementation
and PC1 proof. The wholesale scan union is still owed (§16). Wider SPAS
aspects, ATA enabling First Foundation, and DOUBLE_ATA enabling
Second Foundation are future work. Everything in this
specification is to be **strictly free**. **Bugs are free !!!**

**Sources.** The 19 December complete draft (18 pp.; its Markdown
twin hash-verified against the PDF Douglas supplied), itself
sourced from branch `initialize-ipo-regime-v2-2-draft` in
bugworld2026/bughub through head `3c9b10b` (Grade 0 + PSP script
pair, relay 13), corrected against Dbug's later rulings where the
branch text is stale (each such correction is noted); Douglas's
admin-role grading definitions relayed 2026-12-19 (§13);
report_0 and relays 14–20 of 20 December 2026, relay 21 and
**M Pro relay 22 of 21 December 2026** (RUN 15–16 PASS, Option B
implemented and proven, forensic inventory, Douglas's rulings,
forensic-fix build; RUN 1–14, RUN 7–9
fixes, portAllocator merge, peer-api F1–F7, scan-bound and
scan-crash fixes, parallel-build comparison); the Monday
21 December run sheets (Muse Productions' RUN 15–18 sheet and
Dbug Pro's Monday run sheet, prepared Sunday evening 20 December
after RUN 12–14). Unresolved points are flagged **OPEN** and are
not invented here.

**Documents received since the 19 December draft:** the PARAM /
APTS documents arrived on the evening of 20 December 2026, are
mapped, and per M Pro (relay 21) were received and verified on
his side; the exact PARAM derivation and APTS shape are now
incorporated in §10/§11, with the APTS shape marked
**UNVERIFIED vs SPAS-30** as in its source. Full SPAS
documentation likewise remains the authority for SPAS detail
beyond the settled subset in §5–§7.

## Contents

1. Stages and the two transitions
2. The fork: two install scenarios
3. Scenario one: root canonical ports
4. Scenario two: flat bugworld_project_0..9
5. Ports: SPAS, the 5000 series, year endings
6. DBPA strategy
7. Cells, leasing, hierarchy, canonical services, hierarchy port leases
8. Questions the installer asks; index and dashboard pages; PSP
9. Identity: GUIDs, username, ENV
10. Node types, naming, PTS and APTS
11. Foundation boundary: ATA, teams, pre-foundation marker
12. Restart resilience and supervision
13. Grading system: Grade 0 (pre-foundation) and Grades 1/2/3 (admin-role)
14. Delete: return to a clean state
15. Implementation state at 21 December 2026 (dated status annex)
16. Open items
17. Open before hard-lock — checklist for Douglas to rule
Annex A. Dated change record, 19–21 December 2026
Annex B. Schedule notes (not normative)
Annex C. Lock-candidate comparison (M Pro, 21 December)
Annex D. MIA review of rev4, reconciled into the branch spec — 22 December 2026

---

## 1. Stages and the two transitions

Two distinct transitions must not be confused:

1. **Inter-year transition** — at the Chinese New Year (Lunar New
   Year) new moon, not 1 January. Workflow transfers out of the
   GitHub organisation Bugworld 2026 into Bugworld 2027; the Bughub
   Orchestrator port ending increments with the year (26 → 27 → …).
   Organisations Bugworld 2026–2031 already exist; years through
   2031 are reserved. An explicit record of which Bugworld an
   install is in is required, because old Bugworlds may run
   alongside the current one and a port such as 2026/5026 does not
   by itself specify the year.
2. **Regime transition** — IPO regime → pre-foundation → First
   Foundation → Second Foundation. The current work is
   pre-foundation, not foundation. At First Foundation
   stabilisation: Orchestrator 2026, unelevated UBI 2005,
   unelevated UCI 2004.

"Ground zero" is associated with 9/11; each year on that date the
documentation may be reset to ground zero.

### 1.1 Transition table (cached, microseconds)

The adopted cache of transition instants runs through Bugworld
**2049**, not 2050; 2050–2099 is preserved as the five lease cells
(§7). Instants are cached inline in the installer script to
six-digit microseconds so the script stays the same across years;
`.bughub/config.json` is generated from the table (bugworld year,
orchestrator ending, transition instant, next transition).

**Method (recalculated 2026-12-19):** Skyfield 1.55, JPL DE440s
ephemeris; conjunction defined as geocentric apparent ecliptic
longitude of Moon equal to Sun in the true ecliptic frame of date
(the definition inside Skyfield `almanac.moon_phases`), solved by
bisection root-finding in TT to far below one microsecond, run
twice with identical results, converted TT→UTC with Skyfield's
timescale (ΔT predicted 69.089 s for 2027; leap-second table as
bundled). The Lunar New Year calendar date is determined by the
Beijing date of the new moon (2030: 16:07 UTC on 2 Feb is 00:07
Beijing on 3 Feb). The whole cache 2027–2049 was recomputed this
way on 2026-12-19; the table below shows 2027–2032.

| Into Bugworld | Transition instant (UTC) | Beijing |
|---|---|---|
| 2027 | `2027-02-06T15:56:07.253000Z` | 2027-02-06 23:56 |
| 2028 | `2028-01-26T15:12:31.044663Z` | 2028-01-26 23:12 |
| 2029 | `2029-02-13T10:31:31.675638Z` | 2029-02-13 18:31 |
| 2030 | `2030-02-02T16:07:31.715314Z` | 2030-02-03 00:07 |
| 2031 | `2031-01-23T04:31:01.021932Z` | 2031-01-23 12:31 |
| 2032 | `2032-02-11T06:24:16.960689Z` | 2032-02-11 14:24 |

The 2027 instant is Saturday 6 February 2027. Recalculation
2026-12-19 gives **15:56:07.253204 UTC** — exactly the branch
spec/script-cache figure; the `.253486` and `.253406` figures
came from coarser discrete-search tolerances. The computation is
deterministic, but physical uncertainty remains: future UTC
labelling depends on predicted ΔT (Earth rotation, unpredictable
at microsecond level years ahead) and any future leap seconds.
Per Dbug's ruling 2026-12-19 — recalculate, and if uncertainty
remains round to `.253000` — the **canonical 2027 transition
instant is `2027-02-06T15:56:07.253000Z`**. The other cached
instants carry the same caveat: microsecond digits are model
precision, not physical accuracy.

**Alignment state (21 December):** the canonical 2027 instant
`2027-02-06T15:56:07.253000Z` is aligned in the merged
portAllocator and in the initialize scripts (relay 16: scripts and
allocator use `.253000Z`; `.253204Z` remains only as the exact
root-find note), and RUN 11's PC1 log showed the canonical instant.
Whether the whole recomputed 2027–2049 cache has been aligned into
the branch spec/script cache remains **OPEN** (§16) — the 2027
value is settled, the full-cache alignment is not asserted here.

### 1.2 Moon sequence and live transition protocol (R, evening 21 December; specified, not implemented)

**Moon sequence, confirmed (17:37 GMT, verified against
published lunar data, London times):** winter solstice Monday
21 December 2026, 20:50 GMT ("today is the solstice so we start
counting from today"); full moon night of 23 into 24 December,
exact 24 December 2026, 01:28 GMT; new moon Thursday 7 January
2027, 20:25 GMT (first new moon after the solstice); full moon
Friday 22 January 2027, 12:17 GMT; new moon Saturday 6 February
2027, 15:56 GMT (second new moon after the solstice — Chinese
New Year). **Transition rule (R):** the Bugworld year turns at
the **second new moon after the winter solstice** (Chinese New
Year), never 1 January; canonical instant
`2027-02-06T15:56:07.253000Z`. The full 2027 design is next
year's specification; v2.2 states the boundary exactly.

**Live transition — central ruling (17:46–17:52 GMT).** Checked
state today: the installer resolves the year at install time from
an inline table (2027–2032 only); a running Orchestrator reads
`bugworld_year` from install-time config, with **no** runtime
watcher and no rebind — it would sail through the instant still
calling itself 2026 on ports 2026/5026/5126. Douglas ruled
against pinning: *"We want it to migrate automatically… if needs
be we'll have to prompt the new user to run a tool"* and *"even
if you've got it running when it hits that date… It's for every
year… right through to 2049. These transitions should happen
automatically… trigger some kind of protocol that will close
everything down, reset the port and restart again."*

**Transition protocol (specified at the lock; (O) not yet
implemented):**

1. **Watcher.** The top-hierarchy Orchestrator carries the
   transition cache (§1.3) and the next-transition instant; a
   timer set for that instant — scheduled wake-up, not polling —
   triggers the protocol. Subsidiaries take their cue from the
   top, flat, as they already defer to it.
2. **Countdown (17:50–17:52 GMT).** The last ten minutes carry a
   countdown — "10, 9, 8, … you are about to be shut down because
   it is the end of the lunar year" — naming the zodiac years
   ending and beginning: end of the **Fire Horse** (2026),
   restarting in the **Fire Goat** (2027, dingwei). Countdown
   surface (generated HTML, live dashboard element, or both) is
   **OPEN** (§16); the draft assumes generated page + Orchestrator
   notice.
3. **Close, reset, restart.** At the instant: stop accepting,
   close core services in order (subsidiaries first, dominant
   last — the order delete already proved), update
   `bugworld_year`, `hierarchy.json` and runtime config,
   regenerate `index.html` and `dashboard.html`, reset
   Orchestrator ports to the new year (top port = Bugworld year;
   subsidiaries mirror the ending in their hundred-blocks),
   restart, verify health, log the transition.
4. **Failure.** If anything fails, the install comes back on the
   old ports rather than dying between years, and
   `version_control` (§8) prompts the user.
5. **Missed instant.** Machine off at the instant: on next start
   the check sees calendar year ahead of install year and
   migrates then, before serving. Live when running, caught up
   when not — same protocol either way.
6. **Every year.** The protocol applies at every lunar new year
   **through 2049**, not only 2026→2027.

**Proven vs specified:** none of the watcher/countdown/protocol
is implemented yet. Implementation proof is by simulated
transition instant (the installer already accepts a time
override; the `version_control` draft honours
`BUGWORLD_NOW_UTC`). Whether proof precedes or follows the lock
is Douglas's call (§16/§17). Migration tool name/shape is OPEN
(candidate `migrate_bugworld.sh`/`.ps1` in the `relay`
directories, §8).

### 1.3 Transition cache 2026–2049 (built and cross-checked, evening 21 December)

Douglas (17:52 GMT): define deterministically in a cache — all
Chinese zodiac years, animal and element, to 2049, with precise
transition moments. Built and validated the same evening:
`transition-cache-2026-2049.json` (12,183 B, sha256
`a756bc327a01f48ddf1b0ae71ad7d4345588f248437a7683dbbff9878176db85`)
and `.md` (3,184 B, sha256
`11efd56d91fcbb6763548ca8e2514d33067f60c100c37071a760da8fd7f632c6`).
Every year 2026–2049: animal, element, sexagenary stem-branch,
transition instant into the year (UTC, microsecond precision;
canonical 2027 display `.253000`). 2027–2032 preserved exactly
from the scripts' inline `TRANSITION_TABLE` (Skyfield/JPL
DE440s); 2033–2049 from the 19 December Skyfield recomputation,
independently cross-checked 21 December (PyEphem agreed on every
date; instants 5–37 s earlier, theory/ΔT difference, DE440s
retained) and against published Chinese New Year dates — every
Beijing date matches. Seven years (2030, 2033, 2034, 2042, 2043,
2045, 2046) have the new moon after 16:00 UTC, so Beijing is
already on New Year's Day while UTC is the day before; flagged
per entry in the cache.

| Year | Zodiac | Sexagenary | Transition into year (UTC) |
|---|---|---|---|
| 2026 | Fire Horse | bingwu | — (current year) |
| 2027 | Fire Goat | dingwei | 2027-02-06T15:56:07.253000Z |
| 2028 | Earth Monkey | wushen | 2028-01-26T15:12:31.044744Z |
| 2029 | Earth Rooster | jiyou | 2029-02-13T10:31:31.675719Z |
| 2030 | Metal Dog | gengxu | 2030-02-02T16:07:31.715394Z |
| 2031 | Metal Pig | xinhai | 2031-01-23T04:31:01.021972Z |
| 2032 | Water Rat | renzi | 2032-02-11T06:24:16.960850Z |
| 2033 | Water Ox | guichou | 2033-01-30T21:59:53.627112Z |
| 2034 | Wood Tiger | jiayin | 2034-02-18T23:10:17.101207Z |
| 2035 | Wood Rabbit | yimao | 2035-02-08T08:22:10.335560Z |
| 2036 | Fire Dragon | bingchen | 2036-01-28T10:17:14.045931Z |
| 2037 | Fire Snake | dingsi | 2037-02-15T04:54:07.541630Z |
| 2038 | Earth Horse | wuwu | 2038-02-04T05:52:13.618235Z |
| 2039 | Earth Goat | jiwei | 2039-01-24T13:36:09.847455Z |
| 2040 | Metal Monkey | gengshen | 2040-02-12T14:24:29.634744Z |
| 2041 | Metal Rooster | xinyou | 2041-02-01T05:42:57.799886Z |
| 2042 | Water Dog | renxu | 2042-01-21T20:42:09.382285Z |
| 2043 | Water Pig | guihai | 2043-02-09T21:07:47.319547Z |
| 2044 | Wood Rat | jiazi | 2044-01-30T04:04:35.381770Z |
| 2045 | Wood Ox | yichou | 2045-02-16T23:51:13.407175Z |
| 2046 | Fire Tiger | bingyin | 2046-02-05T23:09:48.109049Z |
| 2047 | Fire Rabbit | dingmao | 2047-01-26T01:43:52.011675Z |
| 2048 | Earth Dragon | wuchen | 2048-02-14T00:31:36.945589Z |
| 2049 | Earth Snake | jisi | 2049-02-02T13:15:56.345045Z |

**Note on §1.1 values:** the §1.1 table (2027–2032, 19 December
recomputation) and this cache differ in the microsecond digits
for 2028–2032 (e.g. 2028 `.044663Z` vs `.044744Z`) because the
cache preserves the scripts' inline table exactly. Which digit
set is canonical for 2028–2032 is flagged for Douglas (Annex C);
the 2027 canonical `.253000Z` is settled either way. **Proven:**
the cache file, its method and cross-checks. **Not yet done:**
alignment into scripts/`.bughub`/repos (inline table extension
2033–2049); cache filename in `.bughub` is OPEN (draft looks for
`transition-cache.json`).

## 2. The fork: two install scenarios

A **sibling pair** is two directories side by side in one location:
`.bughub` (the Orchestrator service) and `dbug` (holding the
unelevated UBI and UCI nodes). Only one sibling pair per location
without conflict. Each pair is a separate tenancy with its own
GUIDs and services.

1. **Scenario one — root.** The bare sibling pair at the machine
   root (`C:\.bughub` + `C:\dbug` on Windows). Dbug's own
   preference. Chosen explicitly by typing **`ROOT`** at the fork
   prompt.
2. **Scenario two — chosen location.** Pressing **Enter** at the
   fork prompt gives scenario two (default location
   `$HOME/bugworld_project_0` on Linux — never literal
   `/home/hatch` for all Linux; on Muse VMs `$HOME` is
   `/home/hatch`, the persistent location — a directory beside
   `hatch` does not survive VM replacement).

*(Fork prompt, current implemented behaviour, 20 December 2026:
**Enter = scenario two, `ROOT` = scenario one, and `YES` has been
removed** — RUN 7–9 showed the earlier wording was confusing, and
the fix is in both script pairs with PS/shell parity (relay 15).
This supersedes the per-script Enter defaults recorded in the
19 December draft (scenario two for `.sh`, scenario one for
`.ps1`, ruled 2026-12-19 15:01 GMT) as a description of what the
installer now does: RUN 6 proved typing `ROOT` for scenario one on
PC1, and RUN 16 is Enter for flat scenario two. Douglas to
confirm at the lock that Enter = scenario two / `ROOT` = scenario
one is the normative prompt for both scripts (§17) — the
implementation is proven, the formal supersession of the
19 December ruling is his to record.)*

Install targets: Windows and Linux now; macOS and Android later.

### 2.1 Existence tests and the whole-machine scan

Before install **and** before delete, the scripts scan the whole
machine for existing installs, to establish the hierarchy top /
port-leasing authority (§7.3) and detect multiple installs:

- A verified root pair (`.bughub` + `dbug` at the filesystem root).
- A verified scenario-two outer anywhere: any outer name
  (renameable skin), proved by **contents, not name** — pair
  markers plus a child named exactly **`bugworld_project_1`**
  holding its own verified pair. Scanning up from a found
  `bugworld_project_1` learns the parent folder's name; scanning
  sideways finds `bugworld_project_2..9`.
- **Multiple installs are allowed** (Dbug, 2026-12-17). Where
  several scenario-two tops exist, the user is asked which is top
  of the hierarchy; that top's Orchestrator leases all ports,
  legally outside SPAS if the 5000 series cannot hold the
  allocations (e.g. the 15000 series via DBPA, §6). **Precedence
  is ruled (Dbug, 2026-12-19 15:03 GMT): a naked sibling pair at
  root, if it is possible, gives its `.bughub` Orchestrator
  service top hierarchy over all other instances of the BUGWORLD
  project.** This supersedes the earlier not-always-outrank note.
  **Succession is adopted (Dbug, 2026-12-19 15:07 GMT):** the
  root Orchestrator records a succession order — the scenario-two
  tops in registration order, each holding a pointer to the top —
  in the dominant bugbase.db. If a scan confirms the root pair is
  gone, the first successor promotes itself, inherits the lease
  registry unchanged, and notifies the user. If the root pair
  later reappears it reclaims top hierarchy only after a recorded
  lease reconciliation — no silent takeover (§7.3). The exact
  recording format remains implementation detail (§16). *(The ask-the-user behaviour for several scenario-two
  tops is not yet implemented in the scripts.)*
- The script also tests which Bugworld iteration it is in, from
  the cached table (§1.1); the Orchestrator ending is derived,
  never hard-coded.
- Already-installed handling: both halves present = report,
  health-check, change nothing; one half present = rebuild the
  missing half; an existing scenario-two project at the chosen
  location = stop, change nothing (no merging into it).

**Bounded scan:** 30 seconds / 200,000 entries / depth 12 by
default (test hooks `BUGWORLD_SCAN_ROOTS`, `--scan-root`,
`--machine-scan` report-only). System directories, `node_modules`,
`.git`, caches and `.secrets` are excluded; symlinks/junctions are
not followed; verified pair interiors are not scanned and secret
vault contents are never read. Truncation at a bound is reported
plainly: "none found" then means none within the bound.

**Deterministic dominance (R, Douglas's rulings 20 December 2026;
implemented PS1 + shell, test matrix passed on Linux).** A stale
Bug World folder found by the whole-machine scan never by itself
becomes dominant / port-leasing authority over a fresh install —
**"Stale folders elsewhere never win."** It is a fixed rule, not a
general user choice:

- An authentic naked pair at the system root (`C:\.bughub` +
  `C:\dbug`, or `/.bughub` + `/dbug`) is dominant **by position**,
  whether running or not; an explicit root overwrite inherits that
  dominance. Other-drive roots are ordinary outers. An incomplete
  root pair warns and confers no dominance.
- With no root pair, a new naked root install is dominant.
- A canonical home-root install (`~/bugworld_project_0`, or a naked
  pair under home; `/home/hatch` on Muse's Linux VM, which cannot
  persist root) is dominant by position.
- Installing inside an authentic ancestor outer defers to that
  ancestor. Authenticity of a differently named outer is known
  from its unchangeable children `bugworld_project_1..9`.
- Otherwise exactly one healthy outer whose health `bughub_root`
  matches is dominant; multiple healthy outers **fail closed**
  until `BUGWORLD_CONFIRM_EXISTING_TOP` confirms one; otherwise
  the new install is dominant. **Delete never auto-promotes a
  stale folder.**
- Candidates are sorted canonically; the decision, reason and
  rejected candidates are recorded in the hierarchy manifest/log.
- Stale-folder deletion is opt-in per verified folder, default
  keep, typed `DELETE STALE FOLDER`, reversible via
  Trash/Recycle Bin; never offered for root, home-root, healthy,
  authority, ancestor or target folders.

This deterministic rule supersedes the 19 December draft's
ask-the-user description for several scenario-two tops as the
normal path (confirmation remains only for the multiple-healthy
fail-closed case). One tension is flagged for Douglas at the lock
(§16/§17): the recorded-succession design in §7.3 (first successor
promotes itself if the root pair is gone) must be reconciled with
"delete never auto-promotes a stale folder" — a *registered*
successor is not a stale folder, but that distinction, and whether
succession is implemented at all, is not yet proven and is not
asserted here.

**Scan state (P/I/O, updated 21 December, relay 21).** The scan was
the outstanding proof area; RUN 15 has now proven it on Windows
(below). RUN 10 delete: the 30-second bound was **not**
enforced — elapsed 140.27 s, truncated, nothing found, exit 1,
nothing deleted (the guard held). RUN 12 (install) found the root
pair healthy but the deep scan crashed (`TypeError: not enough
arguments for format string`); RUN 13 delete hit the same crash,
found no project and deleted nothing; Douglas manually stopped
the servers and deleted the leftover pair; RUN 14 root reinstall
then passed, leaving that root pair as the RUN 15 delete
target. Two parallel scan implementations now exist (relays
19–20): a unified embedded Python scan (PS1 + shell identical,
exclusion union, immediate deduped `SCAN_CANDIDATE`) and M Pro's
parallel build (wrapper reconstruction of candidates/top/authority
from shallow position checks even if the scan process dies,
fail-closed `UNKNOWN`, `BUGWORLD_SCAN_SIMULATE_ERROR` test hook,
beginner-readable warning). **Settled (relay 20, Douglas
20 December 20:52 GMT): M Pro's build is canonical for RUN 15,
Drive is not overwritten meanwhile, and the two implementations
are to be unioned after PC1 proof** — wrapper reconstruction +
fail-closed UNKNOWN + simulate hook grafted onto the unified scan,
plus fixing the delete-shell candidate-list overwrite found in
review. **RUN 15 PASS (P, 21 December 10:49 GMT, BUGBASE-PC1,
canonical exe `d976764e…64c`, relay 21):** choice [2], typed
`DELETE IPO REGIME`, no kill-all, no manual removal; shallow
check found the authentic root pair at `C:\` before the deep
scan; deep scan visited 1,681, permission_errors 58, excluded
54, truncated=false, truncated_reason=none, SCAN_ERROR=none,
5.39 s; verdict `root_pair` from shallow position checks, one
install found; scoped purge found no holders on 2026/2005/2004;
`C:\dbug` and `C:\.bughub` deleted, verified gone, exit 0;
Douglas confirmed. **Caveat:** the servers were already stopped
(last heartbeat 2026-12-20T20:56:14Z), so stopping live servers
was **not** exercised — RUN 16 plus its following delete closes
that gap. Delete-by-scan on Windows is therefore **(P) proven,
with that caveat**; the Linux delete proofs (nested/renamed,
root, simulated-crash fail-closed) are proven on Linux. **RUN 16
then closed the caveat (P, relay 22):** after two PS1 parity bugs
were fixed (child tenancy re-asking the typed confirmation
despite `-Confirmed`; delete child stdout leaking into the output
stream so the wrapper reported exit 1 and left the empty wrapper)
and empty-wrapper recognition was added to both delete scripts
(`SCAN_EMPTY_WRAPPER`, never a top/authority; any file, hidden
item, symlink or other folder disqualifies; typed confirmation;
emptiness re-verified before removal; a real install present
means the wrapper is named, not touched; install over an empty
wrapper refuses gracefully), the flat scenario-two install and
its live delete both passed on PC1 (§14, §15). Single
confirmation per install/delete and 3-attempt re-prompt (nothing
changed on a mis-type) are (P) on Windows. The **wholesale scan
union is still owed** after PC1 proof (relay 20/22): safe items
were applied in Option B, wholesale replacement was not; neither
side treats its own build as current by default — canonical is by
hash (§15).

## 3. Scenario one: root canonical ports

Sibling pair at the root, canonical ports: **unelevated UCI 2004,
unelevated UBI 2005, Bughub Orchestrator on the year port** (2026
in Bugworld 2026, 2027 in Bugworld 2027). Elevated endings 24/25
(canonical 2024/2025) are **not** started in pre-foundation —
there are no admin roles yet. Three processes per Bugworld: UCI,
UBI, Orchestrator. **Proven on BUGBASE PC1** (Windows 10) on
20 December 2026: RUN 4 and RUN 6 fresh root installs exit 0
(Orchestrator 2026, UBI 2005 Grade 0.2, UCI 2004 Grade 0.2),
RUN 11 and RUN 14 root reinstalls likewise Grade 0.2 (§15).

## 4. Scenario two: flat bugworld_project_0..9

- First folder default name **`bugworld_project_0`** — underscores
  exact, singular `project`, final character a digit. The user may
  rename the first folder; the inner `bugworld_project_1` name is
  never renamed — it is the findable marker the scan verifies.
- **Flat layout, never nested** (nesting would make paths very
  long). Flat is the normative layout; note honestly that RUN 9
  proved Windows scenario two **nested** at
  `C:\bugworld_project_0\bugworld_project_0` (six healthy,
  Grade 0.2) — that proved the scenario-two path and the DefersTo
  fix, not the flat layout. Today's RUN 16 (fresh **flat**
  scenario two at `C:\`, 2 instances) is the flat-layout proof
  still to run (§15/§17). Inside the first folder, all at one level: `.bughub`,
  `dbug`, `bugworld_project_1`, and optionally
  `bugworld_project_2..9` as siblings of `bugworld_project_1`.
  Each `bugworld_project_N` holds its own sibling pair.
- **2–10 instances, minimum two embedded**; one instance is
  refused; default count is 2. Subsidiaries defer flat, directly
  to the top folder's Orchestrator (§7.3).
- This layout is what the installer creates on the user's machine;
  it is not directories in any repo. The GitHub repo
  `bugworld2026/bughub` is not to be confused with the `.bughub`
  install directory.
- Delete with no target defaults to the whole
  `$HOME/bugworld_project_0` tree, guards intact (§14).

## 5. Ports: SPAS, the 5000 series, year endings

**SPAS** (Standard Port Allocation Schema) is the whole
port-allocation management system — a convenience, not a
compulsion: nothing stops a developer starting a server on any
port; SPAS exists to avoid collisions. Full SPAS documentation remains
the authority for detail beyond what follows; what follows is the
settled pre-foundation subset. Known series: 1000 (nodes
dbug000–dbug999), 5000 (scenario-two instances), 6000 (reserved
for Sal), 9000 (reserved for Hal); 0000/3000/4000/7000/8000 not
yet fully told and not relevant to initialize/delete. Emergency
ports **2000, 2010, 2020** are allocated in SPAS.

Scenario-two pair *n* (1–10) binds, in its hundred-block:

- unelevated UCI: ending **04** (5004, 5104, …, 5904);
- unelevated UBI: ending **05** (5005, 5105, …, 5905);
- Bughub Orchestrator: ending = Bugworld year ending (5026, 5126,
  …, 5926 in Bugworld 2026; 5027/5127 in 2027, and so on);
- elevated UCI ending **24** and elevated UBI ending **25** are
  reserved but **closed** in pre-foundation.

Two instances therefore run **six servers**.

**peer-api port (I, relay 17; M Pro-validated).** Scenario one:
SPAS **2007** (the 2026 Orchestrator year port is rejected for
peer-api). Scenario two: a leased/allocated port only (runtime
`ports.peer_api` / `PEER_API_PORT`), fail closed if unresolved.
F1–F7 are implemented and M Pro-validated (invite creation
localhost + admin token, PSP `cascade.ts` with no hard-coded
paths/ENV/year, `allowed_roots` fail-closed, registry reload;
tests 2/2). The PC1 proof of peer-api on 2007 beside the
scenario-one Orchestrator on 2026 is **gated and separate** — not
part of today's RUN 15–18 and not yet proven on PC1. F4
(signature) and F8 (GUID length) await Douglas's ruling (§16).

**Spelling (R, 20 December): `bugswitch-control`**, not
`bug-switch-control` — zero occurrences of the hyphenated form in
all four scripts (relay 16). §7.4's table is corrected
accordingly. The **5000-series
safety lock** is on by default: initialize checks it before
proceeding, and the reservation of the 5000 series for Bugworld
processes is recorded in the client bugbase. (In future the lock
could be removed and a custom cassette inserted for the range via
the Cassette Mechanism, §7.4; that is not v2.2 behaviour.)
**Interaction with hierarchy port leases (§7.5, R 22:21 GMT):**
the safety lock reserves the 5000 series for Bugworld; within
that reservation the whole series belongs to the **first group
of ten** (project_0 plus project_1..9, hundred-blocks
5000..5900), even if only two instances are materialised today.
A second scenario-two group takes **no** 5000-series ports — it
is DBPA-bumped +10,000 (§6, §7.5) — so the lock and the lease
reservation are the same boundary seen from outside and inside:
non-Bugworld processes are kept out of 5000–5999, and only the
first group may lease inside it.

## 6. DBPA strategy

**DBPA** = Deterministic Bump Port Allocation ("strategy" is not
part of the acronym). Allocations are worked within the first
10,000 ports; if an allocated port is occupied, **bump by
10,000** (5005 → 15005 → 25005), within the TCP range (cap
65535). Requested vs bound ports are recorded per pair; bumps are
recorded in bugbase.db.

**Scope ruling (R, Douglas, 20 December 2026): purge our own stale
holder first.** If our own canonical port is bound by a stale
process we instigated, purge that holder first and bind the
canonical port where it is expected — do not reflexively bump
(e.g. 2005 → 12005). The DBPA +10,000 bump is only for
**foreign / unresolvable** collisions (in peer-api, explicitly
confirmed via `BUGWORLD_DBPA_BUMP=1`). The principles stand
together: **PTL** (Please Tread Lightly), **RUP** (Respect Unknown
Processes), **PSP** (Portable Services Principle, §8). Killing
**our own** servers is sometimes required; a stranger's process is
never killed (see RUN 17, §15). Exact bump arithmetic beyond the
worked examples and bump read-back at restart remain OPEN,
awaiting the SPAS documentation (§16).
**Group bump (R, relay 28 refinement 22:19 GMT, ruled 22:21):**
DBPA also operates at group level — a second scenario-two group
is bumped **+10,000 as a whole group** (5004/5005/5026 →
15004/15005/15026, 5104/5105/5126 → 15104/15105/15126),
preserving the last four digits; a third group +20,000, and so
on (§7.5). This is distinct from the single-port collision bump
above and from purging our own stale holder: another Bugworld
project's live servers are **foreign** to an install/delete
operation and are never purged without the typed
foreign-process confirmation naming that project (§7.5).

## 7. Cells, leasing, hierarchy, canonical services

### 7.1 Lease cells

Further allocations for a pair are leased only through its Bughub
Orchestrator, or deferring up the hierarchy to the dominant
(§7.3). A lease is not an absolute guarantee; on collision DBPA
applies. Everything goes through **bugbase.db**.

- A **cell** is 10 ports, tens-aligned; the **0-ending port is
  never used**, held in reserve for emergencies (who may allocate
  it: OPEN).
- **Five cells maximum per instance**, endings **50–99**, leased
  working down from the top of the hundred-block (working up
  would collide with future year endings; ending 49 is reserved
  for the Orchestrator year port in Bugworld 2049). Five cells =
  50 ports, **45 usable**. The earlier six-cell scheme and the old
  whole-5000-range allocator are deprecated. The five-cell lease model **stands** (R, 20 December); the v2.1
model for leasing is deprecated. The merged `portAllocator.js`
(relay 16, verified 20 December 18:26 GMT) is the allocator of
record: 102,438 bytes, byte-identical embedded in the PowerShell
and shell initialize scripts, canonical transition
`2027-02-06T15:56:07.253000Z`, `bugswitch-control` spelling,
Bugworld-year range to 2049 (2026 and 2049 accepted, 2050
refused), five cells with project 9 endings 5950–5990 in the
worked checks. Its scan-cache exclusions are in the B09 form; a
fuller exclusion union is part of the post-RUN 15 scan union
(§2.1). **Path difference flagged, unresolved:** the installer
writes `portAllocator.js` to `C:\.bughub\src\`, not
`C:\.bughub\services\orchestrator\src\` — which path is
canonical is OPEN (§16).
- The preserved 2050–2099 span is those five cells at the top
  level, for services future developers may develop.

### 7.2 services_manifest.json

The installer creates then checks `services_manifest.json`:
`canonical_services` empty in pre-foundation, supervisor starts
**no** canonical services by default, and **all running servers
are recorded** (six for two instances: name, instance, role, node,
elevation, port, activated/running status, timestamp, health
URL). Each dashboard shows only its own project's three servers.
Grades attach to **nodes**, with a grade entry in the table
for each registered node (Grade 0/0.1/0.2 per unelevated node,
§13); **services are not graded** — the Orchestrator and every
future canonical service (Theia Blueprint, Gaia Machine, peer
API, script writer, BugSwitch Control, Agent Dashboard, Alias
Monitor, etc.) are recorded and shown as **running or not
running** only (Dbug, 2026-12-19 17:40 GMT).

### 7.3 Hierarchy: dominant and subsidiaries

- The hierarchy top's Orchestrator is the **dominant**: it leases
  and releases ports for the whole hierarchy through bugbase.db.
  **A naked sibling pair at root, if it is possible, gives its
  `.bughub` Orchestrator top hierarchy over all other BUGWORLD
  instances** (Dbug ruling, 2026-12-19 15:03 GMT), so that
  Orchestrator is the dominant. Otherwise the chosen scenario-two
  top folder's Orchestrator is.
- **Recorded succession (adopted by Dbug, 2026-12-19 15:07
  GMT):** while the root pair lives, its Orchestrator records a
  succession order in the dominant bugbase.db — the scenario-two
  tops in the order they registered, each holding a pointer to
  the top. If a scan confirms the root pair is gone, the first
  successor promotes itself, inherits the lease registry
  unchanged so no ports move, and notifies the user. If the root
  pair later reappears, it reclaims top hierarchy (root outranks,
  per the 15:03 GMT ruling) only after reconciling leases, with
  the reconciliation recorded — no silent takeover. The exact
  recording format is implementation detail (§16).
- **Subsidiaries defer directly to the top** — flat, not up a
  nested chain. A subsidiary does not lease on its own authority.
- **Seniority is declared at install** and recorded in
  config/bugbase.db, never inferred from the renameable folder
  name (confirmed by Dbug 2026-12-17; the branch spec still flags
  this as an unconfirmed Muse proposal — correction for
  validation).
- **Dominance is deterministic** (§2.1, R 20 December): stale
  folders never win, root/home-root position dominates, multiple
  healthy outers fail closed. The recorded-succession design above
  is **adopted design, implementation unproven**, and its
  promotion step must be reconciled with "delete never
  auto-promotes a stale folder" before it can be called settled
  behaviour (§16).
- The deferral protocol itself (discovery, forwarding lease/release,
  dominant-down behaviour, release on delete, pointer/reciprocal
  pointer to a chosen location, quiet second-tenancy bootstrap
  lease, pair-index knowledge) is OPEN (§16).

### 7.4 Canonical services map

Four dedicated cells, 2000–2039 in principle, only up to 2026 in
Bugworld 2026; scenario-two instances mirror the offsets
(5000–5040, 5100–5140, …). Service names are lowercase with
dashes. Two sets of nine; the first includes the UCI/UBI wrappers,
so the substantive count is **16**. No real services are yet
publishable; developing them is an explicit step toward a bona
fide muse.ai connector, and no connector claim may run ahead of
services that exist and answer.

| Canonical | Service | Notes |
|---|---|---|
| 2000 | — | emergency-reserved |
| 2001 | tiangan-core | outside `dbug/workspace/services`; manages the Cassette Mechanism |
| 2002 | agent-dashboard | |
| 2003 | alias-monitor | |
| 2004 | UCI | unelevated; Grade 0 registered, 0.1 materialised, 0.2 activated where dependencies allow (§13) |
| 2005 | UBI | unelevated, canonical |
| 2006 | script-writer | |
| 2007 | peer-api | F1–F7 implemented, M Pro-validated; PC1 2007 proof gated/separate; F4/F8 open (§5) |
| 2008 | bugswitch-control | spelling ruled 2026-12-20: no hyphen after "bug" |
| 2009 | first-foundation | |
| 2010 | — | emergency-reserved |
| 2011 | theia-blueprint | outside `dbug/workspace/services`; working |
| 2012 | gaia-machine | taking shape |
| 2013 | operations-report | |
| 2014 | encoder-model | |
| 2015 | secret-moon | impersonation arbitration (§9) |
| 2016 | bbc-book-editor | |
| 2017 | multiplayer-api | |
| 2018 | bank-account-manager | settled 2026-12-16 |
| 2019 | second-foundation | |
| 2020 | — | emergency-reserved |
| 2021 | dsa_1 | team 000000 Admin Triad seat 1 (§11); lowercase as Douglas wrote it 20 December, formal case ruling OPEN |
| 2022 | dsa_2 | team 000000 Admin Triad seat 2 (§11) |
| 2023 | dsa_3 | team 000000 Admin Triad seat 3 (§11) |
| 2024 | ELEVATED_UCI / guest_1 | guest_1 = {GUID_CA} in **all** teams, to ELEVATED_UCI 2024 (ruling 20 December 18:54–18:55 GMT) |
| 2025 | guest_2 | guest_2 = {GUID_BA} at 2025 in team 000000 specifically; **not** enforced reserved in every team (same ruling) |
| 2026 | Bughub Orchestrator | year port |

The Cassette Mechanism (managed by tiangan-core) will let a
1000-port range's allocations be swapped by inserting/ejecting a
cassette; it will only confirm what has already been materialised
and recorded in the client bugbase (§11). It is future work, not
v2.2 behaviour.

### 7.5 Hierarchy port leases (R, Douglas 22:21 GMT 21 December 2026, relay 28; ruled, not yet implemented/proven)

**The fault (RUN18 PRE#1/#2).** Two scenario-two projects on one
machine both claimed canonical 5004/5005/5026 + 5104/5105/5126.
Installing the second project (`anon`) purged the old project's
live servers; deleting the old project purged `anon`'s.
**Canonical ports are per hierarchy, not per project. A second
project must never silently take another project's live ports.**
The logic below is **ruled design (R)**; relay 28 claims no
implementation or proof of it, and this draft claims none — it
awaits implementation and PC1 proof (§16).

1. **One leasing authority per machine:** the top-hierarchy
   `.bughub` Orchestrator (root pair if present, else the one
   healthy outer project; multiple healthy outers = ambiguous,
   **fail closed** and ask the user which is top — consistent
   with deterministic dominance, §2.1). Its `bugbase.db` holds
   the **lease registry**: port, owner `GUID_BA`, project path,
   role, Bugworld year, state, heartbeat.
2. **Installer asks before creating anything.** The installer
   asks the authority for a block before creating any files.
   The first project gets the canonical hundred-block 5000
   (pairs 5004/5005/5026, 5104/5105/5126, …). A second project
   gets the next free hundred-block, recorded as a lease —
   **never the same canonical ports while leased** — subject to
   Douglas's group refinement below, which reserves the whole
   5000 series to the first group.
3. **Purge scope.** Purge may only stop holders whose path is
   **inside the project being installed/deleted**. A holder
   from another Bugworld project is foreign to this operation:
   report it, never purge it without the **typed
   foreign-process confirmation naming that project**. (This
   bounds the §6 purge-our-own-stale-holder rule: "our own"
   means inside this project, not anywhere on the machine.)
4. **Release and succession.** Delete releases exactly that
   project's leases back to the authority. If the authority
   itself is being deleted, **succession promotes the recorded
   successor, inheriting the registry** (cf. §7.3 recorded
   succession; the reconciliation with "delete never
   auto-promotes a stale folder" remains §16 item 6 — a
   recorded successor inheriting a live registry is not a stale
   folder winning).
5. **Delete menu (R, 21 December).** List **every** Bugworld
   found; the **penultimate option deletes all of them**; then
   **Q quit / delete nothing**. The typed confirmation covers
   exactly the chosen extent (§14).

**Group reservation and bump (Douglas's refinement, 22:19 GMT,
ruled 22:21 GMT).** Reserve the **whole 5000 series for the
first group of ten**: project_0 (renamed or not) plus nested
project_1..project_9, hundred-blocks **5000..5900**, even if
only two are materialised today. A second scenario-two group
(e.g. `C:\Users\dbugx\anon`) gets **no** 5000-series ports:
DBPA bumps the whole group **+10,000**, so 15004/15005/15026
and 15104/15105/15126, preserving the last four digits. Third
group +20,000, and so on. The top Orchestrator records which
**bump level** each group holds. This interacts with the
5000-series safety lock (§5: the lock reserves the series for
Bugworld, the first group leases inside it) and with the
five-cell model (§7.1: cells are leased within a pair's
hundred-block, so a bumped group's cells bump with its block,
last four digits preserved).

**Year-scoped leases.** Every lease row carries
`bugworld_year`. At the lunar-new-year instant all Bugworld
2026 leases **expire**. Live migration (§1.2): the top
Orchestrator closes everything, expires the 2026 registry,
re-leases under 2027 endings (Orchestrator 5027/5127, top
2027), restarts in hierarchy order, countdown in the last ten
minutes. A project that misses the instant (machine off) must
not bind 2026 ports on next start: on startup it checks the
transition cache, sees its leases expired, and **re-leases
under the current year before starting servers**. Old-year
projects kept deliberately alongside must declare themselves
**pinned/legacy** and take DBPA-bumped ports, **never canonical
current-year ports**.

**Status:** ruled 22:21 GMT 21 December 2026; implementation
and proof outstanding (§15/§16). Nothing in relay 28 claims the
PRE#1/#2 fault is fixed in any build, including the canonical
RUN18 build (§15).


## 8. Questions the installer asks; index and dashboard pages

Five questions plus typed confirmation; Enter accepts defaults;
anything supplied by option is not asked: username (display-only,
§9), ENV (default 0), location (default `$HOME`), project name
(default `bugworld_project_0`), instance count 2–10 (default 2),
then the typed confirmation phrase. The fork prompt as now
implemented (20 December, §2): **Enter = scenario two, typing
`ROOT` = scenario one, `YES` removed**. User-facing prompt wording
must be plain enough that a new user cannot misread it — RUN 7–9's
confusing fork prompt is the cautionary example.

**PowerShell versions (P, RUN 1–2).** The Windows scripts must run
in **both Windows PowerShell 5.1** (the built-in `powershell.exe`
the installer calls) **and PowerShell 7**, with nothing extra for
the user to install. RUN 1 failed to parse (a UTF-8 BOM left
mid-file before `#Requires` made 5.1 read the script as ANSI);
RUN 2 failed at runtime (`[RandomNumberGenerator]::Fill` is
PowerShell 7 / .NET Core only). Fixes proven since: scripts pure
ASCII, no BOM; `RNGCryptoServiceProvider`; explicit
`System.Numerics` load; `-UseBasicParsing`; no-BOM JSON/JS writes;
optional string parameters appended only when non-empty (5.1 drops
empty-string native arguments — the RUN 5 DefersTo bug). The
copy-paste shell guidance below is therefore **not** "install
PowerShell 7 first": 5.1 as shipped with Windows must work.

**Installer scope (Dbug clarifications 2026-12-19
17:34–17:38 GMT):** Grades 1/2/3, which relate only to nodes
in their `admin_role`, have **no bearing on the initialize IPO
scripts**. The script deals with the **unelevated UBI and
unelevated UCI only**. **Unelevated** means the node is **not
in its `admin_role`**; if it were in its `admin_role` it would
be called **elevated**. **Grade 0 does bear on the scripts:**
it is the pre-foundation status of those unelevated nodes in
the client bugbase (§13), including the case where their
Python `server.py` servers are registered and materialised but
cannot yet be started.

**Prerequisites — assume the new user has neither Python nor
terminal access (Dbug, 2026-12-19 17:34–17:38 GMT):** the
scripts have so far been tested on systems with the
dependencies already in place; that cannot be assumed for a
new user. The design assumption is therefore that the new user
**does not have Python installed and does not have access to
any kind of terminal** in order to run scripts. The installer
itself installs everything for the new user: it creates the
client bugbase database, its tables and their contents, and
registers the unelevated UBI and UCI nodes at Grade 0 (§13)
without the user needing to know about the database. Their
Python `server.py` servers can likewise be registered and
materialised (Grade 0.1), but activation **cannot be
guaranteed if Python is not installed**, so Grade 0.2
(running) must never be claimed until the servers actually
run. Where dependencies (Python, and Node/Git as applicable)
are needed to go further, the installer and tutorials must
**check for them, explain what is missing and why it is
needed, and guide the user through installing/bootstrapping
them** — detection and guided install are part of the
installer, not an assumption (local shell implementation proven
2026-12-19 evening, §15; true no-Python generation still limited,
§16 item 14).

**Copy-paste route and shell guidance (Dbug,
2026-12-19 17:35 GMT):** one possible delivery route is to
explain to the new user: copy this text, paste it into a Linux
or Windows terminal, and run the script from the terminal.
That route itself has a prerequisite — the new user needs a
suitable shell installed first (spoken as "Windows 7 or
Windows 7 Plus or whatever the equivalent is in Linux";
interpretation flagged, not asserted; superseded in practice by
the RUN 1–2 finding above — built-in Windows PowerShell 5.1 must
work, and PowerShell 7 must also work) — and the new user must be **guided to
installing that shell** as part of the dependency guidance,
not assumed to have it. Because the baseline assumption is
**no terminal access** (above), the copy-paste route can only
ever be an additional guided route, never the assumed one.

**Index page (ruling 2026-12-19).** In **both** scenarios the
runtime index page is written to **`dbug/workspace/index.html`**,
beside `dbug/workspace/dashboard.html` — scenario one:
`C:\dbug\workspace\index.html` on Windows; scenario two: the top
pair's `bugworld_project_0/dbug/workspace/index.html`, listing
every active dashboard with hrefs relative to `dbug/workspace/`
(pair 1 `dashboard.html`, subsidiary
`../../bugworld_project_1/dbug/workspace/dashboard.html`).
**Rev3 (R, Douglas 21 December, §8 memory-wall identity):
`index.html` is written in every project, not only the
dominant** — implemented in the forensic-fix build, Linux proven,
Windows unproven until PC1 retest. (Quiet-tenancy
dashboard/tutorials linking `index.html` where no index is
written is a pre-existing open nit, §16.) **Only
the index page opens** in the user's default browser;
`--no-open` / `-NoOpen` skips opening. There is no index at the
project root or machine root. **Relative triangle (I/P):**
`index.html`, `dashboard.html` and `tutorials.html` link to each
other with **relative** hrefs only — RUN 7–9 found tutorials/index
links hard-coded to a root path, and the fix (relative
index/dashboard/tutorials triangle, static `Open dashboard`
fallback in the HTML itself so the index works even if
runtime-config JS fails under `file://`, dashboard Grade 0 panel
using the same no-cors fallback as the top cards) is implemented
with PS/shell parity; RUN 6 proved the index Open-dashboard link
and Enter-to-close on PC1, RUN 11 verified 10 static relative
links. RUN 16 proved the relative triangle on flat scenario two on PC1
(19 relative links verified on install; 26 on the Option B
install, §15).

**Browser-first new-user flow (Dbug, 2026-12-19 17:38 GMT):**
the new user is assumed to have a browser even though they may
have neither Python nor a terminal. After the installer has
installed everything, **`index.html` pops up in the browser**;
from there the user can go to the **dashboard**, which must
show truthfully that the servers are **not running** when they
are not (Grade 0/0.1, not 0.2), and then to
**`tutorials.html`**, which must explain everything in this
Grade 0 account: what was registered and materialised, why the
servers are not running, what Python/dependencies and terminal
or shell access would be needed to activate them, and how the
user will be guided to install those. The dashboard must never
present a merely registered or materialised server as running.
Grade entries are per registered node; the Orchestrator and
all other services are ungraded, shown running/not running
only (§7.2, §13).

**Alignment rule / standing parity rule (R, Douglas,
20 December 2026):** keep the Linux shell scripts updated in
parity with every Windows fix, and **test the Linux executable on
Muse Productions' machine each time before uploading** to the
dbugproductions@gmail.com Google Drive. (The 19 December form —
every shell change aligned into PS1, both executables rebuilt
every time — stands with it.)

### PSP — Portable Services Principle of Bugworld (Dbug ruling 2026-12-19 17:45–17:49 GMT)

**PSP — the Portable Services Principle of Bugworld.** The
**memory wall** — the path segment `<type>/<GUID_BA>/<ENV>/`
(and its client counterpart `<type>/<GUID_CA>/<ENV>/`) — is
specific to one installation. Therefore **nothing
installation-specific may be hard-coded in a service file or
page**: not `GUID_BA`, not `GUID_CA`, not `ENV`, not the
Bugworld year, not absolute paths, not memory-wall segments,
and not this pair's ports. This applies to **every** generated
service and page, explicitly including the `.bughub`
Orchestrator files, `index.html`, `dashboard.html`,
`tutorials.html` and `tutorials_manifest.json`. Everything
that needs a path or value must either **refer to the runtime
config in the Bugworld config folder** or **derive it by the
PSP cascade** below. The consequence, and the test of the
principle: **a service picked from one Bugworld and placed in
another must still find its paths to all nodes** — it resolves
the new installation's values, not the old one's.

**Runtime config (current form, rev3).** The installer writes, in
every instance, under Option B (§8 below),
`dbug/workspace/sessions/{GUID_BA}/{ENV}/config/bugworld_runtime.json`
(JSON snake_case per the naming ruling; formerly
`dbug/workspace/config/bugworld-runtime.json`, both superseded)
plus a `.js`
mirror (`window.BUGWORLD_RUNTIME = …`) for `file://` pages,
where browsers block `fetch()` of local JSON. It contains
**only public/runtime values**: `guid_ba`, `guid_ca`, `env`,
`bugworld_year`, `github_org` (`bugworld<year>`), node types,
this pair's ports (Orchestrator / unelevated UBI / unelevated
UCI / dominant Orchestrator), hierarchy role and sibling link,
the top pair's `instances` list for the index page, and
**relative** paths only (PTS for both unelevated nodes,
sessions/config folders, secrets-file path, tutorials
manifest). No secret values, no absolute paths. Pages load
the `.js` mirror by script tag and render from it; served
over http(s) they may fetch the canonical JSON. The tutorials
download snippets are generic: each reads
the sessions-home `bugworld_runtime.json` **when run** and derives the
GitHub organisation `bugworld<year>` then, so a Chinese New
Year transition that updates the runtime config is followed
automatically — the year is never substituted into the page
at install time.

**PSP cascade.** Where a service cannot (or should not) rely
on the runtime config alone, it derives values by cascade,
in this order:

1. **Secrets-file presence** — locate the pair root by
   walking up from the service's own location to the folder
   holding `dbug/workspace/`; check that
   `dbug/workspace/.secrets/bugworld_session_vault.json`
   **exists**. Existence only: secret values are never read
   by the cascade.
2. **Bugworld config for `GUID_CA`** — read the public
   pointer `dbug/workspace/sessions/<GUID_BA>/<ENV>/config/guid_ca.json`;
   the folder names yield `GUID_BA` and `ENV`, the file
   yields `GUID_CA`.
3. **Client config folder** —
   `dbug/workspace/sessions/<GUID_CA>/<ENV>/config`.
4. **`ata_state.json` existence** — check for
   `ata_state.json` in that client config folder (empty =
   pre-foundation, §11).

The cascade yields **`GUID_BA`, `ENV`, `GUID_CA` and the
Bugworld year** (year and ports/types from the runtime
config, year falling back to `.bughub/config.json` /
`.bughub/config/bughub.json`), plus both nodes' PTS paths.
Generic resolvers implementing it (`psp_cascade.py`,
`psp-cascade.js`; CLI prints resolved values as JSON) are
**rehoused under `sessions/{GUID_BA}/{ENV}/config`** by Option B
— proven Windows + Linux, relay 22. The unelevated `server.py` and the
Orchestrator `src/config.js` **embed** the cascade, so a
single transplanted file works alone: `server.py` is now
**byte-identical for UBI and UCI** — its role comes from its
own memory-wall segment (base = `GUID_BA` → UBI, base =
`GUID_CA` → UCI), its port and Orchestrator port from the
runtime config, its reported identity from the cascade;
`config.js` derives the `.bughub` root from its own location
(`src/config.js` → `../`) unless `BUGHUB_ROOT` overrides, and
exposes the cascade values. Environment variables remain
overrides, never the only source.

**Config-class files.** PSP does not forbid values existing
in *config*: the runtime config itself, `.bughub/config/bughub.json`,
`.bughub/config.json`, `identity.json`, `guid_ca.json`, the
seed/record-pts input configs, hierarchy/services manifests,
port-binding record and the vault are the sanctioned holders
of installation values. What PSP forbids is embedding those
values in **service code and pages**. Two honest exceptions
of form, not substance: systemd unit files are OS-level
config and systemd requires absolute `ExecStart` paths — the
supervisor derives PTS paths and ports at generation time
and units are regenerated by rerunning it; and SPAS
canonical constants (emergency ports, canonical anchors
2004/2005, cell doctrine) are schema, not installation
values, and may appear as constants.

**Audit findings (2026-12-19, Grade 0 rewritten scripts and
the live install they produced).** Functional hard-coding
found and removed: `tutorials.html` had the Bugworld year
substituted in at install time (`bugworld2026` org and
snippet year) and an ENV `0` literal in example PTS paths;
`index.html` embedded instance names/roles/ports as JSON;
`dashboard.html` had name/role/ports/sibling injected into
the page (and the Grade 0 panel embedded literal ports, the
canonical table named one pair's 5026/5126); `server.py` had
its bind port rewritten per node (UBI and UCI files differed
by sed) and identity/Orchestrator address only from
environment; Orchestrator `src/config.js` had an absolute
fallback root written in, `src/service.manifest.json` had
listen port and absolute database path written in, and
`src/config/defaults.json` was rewritten with this pair's
ports and dominant root; delete scripts fell back to a
hard-coded historical port set (2026/2005/5005); supervise
units injected port environment variables the cascade now
makes unnecessary. `tutorials_manifest.json` was already
clean (no year/GUID). Remaining literal `2026` occurrences
in generated files are dates in comments, protocol version
and SPAS canonical-table doctrine, not installation values.

**Implementation state.** Implemented 2026-12-19 evening in
the Grade 0 rewrite (shell + PS1 parity, supervise and delete
pair; pushed to branch head `3c9b10b`, relay 13 — §15), and since
carried through the 20 December builds. The unelevated `server.py`
is **dual-protocol** (framed TCP + HTTP `/health`, CORS, `/mcp`):
RUN 3 proved the PS1-embedded copy had been framed-TCP-only with
no HTTP `/health`, so UCI could never pass its health check on
Windows; the shell dual-protocol `server.py` was ported verbatim
into PS1, embeds byte-identical, and RUN 4 passed with both nodes
Grade 0.2. Throwaway proof
(fake HOME, port-offset, live install untouched): normal
install exit 0, six servers healthy at Grade 0.2, grep of
index/dashboard/tutorials/manifest/service files for this
install's GUIDs, `bugworld<year>`, absolute path and pair
ports — **no violations** (runtime config exempt as config);
UBI/UCI `server.py` byte-identical; simulate-no-python
install exit 0 at Grade 0.1 with generic pages; **transplant
test**: install A's UBI `server.py`, `dashboard.html`,
Orchestrator `config.js` and `psp_cascade.py` copied into
install B (different GUIDs/ports) — the cascade in B yielded
B's `GUID_BA`/`GUID_CA`/`ENV`/year with `ata_state.json`
present and both PTS paths existing, `config.js` resolved
B's root/port/GUIDs, and the transplanted `server.py`,
started in B's UCI PTS with no identity/port environment,
bound B's UCI port and reported node UCI with B's GUIDs.
All throwaway installs deleted clean (exit 0). **Limitations:**
PS1 parity is now proven for scenario-one and scenario-two
install on PC1 (RUN 4/6/9/11/14) and for **delete-by-scan**
(RUN 15 PASS, relay 21 — with the caveat that the servers were
already stopped, so stopping live servers is exercised by
RUN 16 + following delete); `file://` pages depend on the `.js`
runtime mirror (fetch of JSON is blocked by browsers there),
so a page copied *without* its `config/` folder shows
placeholders rather than values — the cascade proper needs
the installation folders around it. The live install was
regenerated with the PSP scripts on 2026-12-19 18:08 GMT
(Dbug instruction 18:07 GMT: supervision paused, units stopped,
delete exit 0 tree gone ports closed, scenario-two reinstall
2 instances ENV 0 exit 0, six health 200, Grade 0.2 both nodes
both instances, generic pages/manifest verified, supervision
ensure exit 0 exactly six units, cron re-enabled; the public codes of that regeneration, and of
the 20 December afternoon regeneration that superseded them, are
recorded in the dated status annex (§15), not here, as they
identify a live install, not the specification).

### Option B ruling — no `dbug/workspace/config` (R, Douglas, 2026-12-21 10:46 GMT)

After inspecting the RUN 14 pair, Douglas ruled:

- **Delete the `dbug/workspace/config` directory entirely.**
- The **authoritative runtime config moves to
  `dbug/workspace/sessions/{GUID_BA}/{ENV}/config`** — the
  GUID_BA side; the GUID_CA side stays client facts.
- Generated `index.html` / `dashboard.html` / `tutorials.html`
  **bake that relative sessions path in at install time**.
- Accepted consequence: **pages are no longer generic across
  installs**; a **whole-tree transplant still works** (the baked
  path is relative within the tree).
- The cascade resolvers (`psp_cascade.py`, `psp-cascade.js`)
  **need a new home — open at implementation**.

This supersedes the runtime-config location above and is
recorded as a **deliberate, bounded exception to PSP's "no
installation-specific values in pages"**: the baked sessions
path contains GUID_BA/ENV, and nothing else installation-
specific is licensed by this exception.

**Implementation state (P, relay 22).** Option B was implemented
in both script pairs (authorised by Douglas 12:17 GMT, Linux
proven 12:29 GMT, Drive 14:22 GMT, Windows proven the same
afternoon): no `dbug/workspace/config` created; runtime config
and cascade resolvers (`psp_cascade.py`, `psp-cascade.js`)
**rehoused under `sessions/{GUID_BA}/{ENV}/config`** — the
cascade-resolver home is therefore settled, no longer open;
index/dashboard/tutorials bake that relative path per pair;
legacy UCI stubs gone; one-shot `runtime/*.json` helper inputs
deleted on success; config files designated as authorities; safe
scan-union items applied; **old-layout installs still deletable**
via read-only fallback. RUN 16 POST #2 (Option B install PASS,
log 14:50 GMT: `C;` rejected gracefully with nothing created,
`C:` accepted, flat scenario two exit 0, no workspace/config in
either pair, sessions-home config, stub absent, hierarchy
manifest written, Grade 0.2, manifest 6, 26 relative links) and
POST #3 (live delete PASS, log 15:10 GMT: six live servers
purged, wrapper verified gone, ports free, exit 0) complete the
Option B cycle on Windows. That build was then superseded by
the forensic-fix build below (dated §15).

**Cleanup list state:** legacy UCI stub folder — **removed (P)**;
one-shot `runtime/*.json` absolute-path inputs — **deleted on
success (P)**; hierarchy/`canonical_services` duplication and
ports in several files — **one-authority-per-fact audit still
owed** (§15 forensic findings, §16).


### Douglas's rulings of 21 December afternoon (R, relay 22 §5)

1. **Display names (14:56 GMT).** `dbug_display_name` =
   `"dbug_" + user_name` (e.g. `dbug_dbugx`);
   `admin_display_name` = `"admin_" + user_name` (e.g.
   `admin_dbugx`). Underscore prefix, no brackets, no space. The
   earlier `"dbug (dbugx)"` / `"admin (dbugx)"` forms are wrong.
2. **Naming convention by context (15:00–15:04 GMT).** Not one
   rule everywhere — everybody must know which rule applies
   where:

   | Context | Rule | Examples |
   |---|---|---|
   | JavaScript files | hyphens | `bugworld-runtime.js`, `psp-cascade.js`, `tutorials-manifest.js` |
   | JSON files | snake_case underscores between text blocks | `bugworld_runtime.json` (renamed from `bugworld-runtime.json`), `tutorials_manifest.json` |
   | Services | dash, no hyphen after "bug" | `peer-api`, `bugswitch-control` |
   | `dbug` root folders | singular | `agent`, `alias`, `workspace` |
   | `workspace` folders | plural | `sessions`, `tutorials`, `docs`, `tools` |

   JS mirrors of JSON manifests take the hyphen form
   (`tutorials-manifest.js`); check other `.js` mirrors likewise.
3. **Memory-wall identity rule (15:05–15:06 GMT).** "Everything
   except what is specific to a specific tenancy must be the
   same." The only variation between projects lives behind the
   memory wall — inside `sessions/{GUID_BA}` (Bugworld fork) or
   `sessions/{GUID_CA}` (client fork); everything else identical
   across projects. This is PSP. Therefore **`index.html` in
   every project, not only the dominant**. Any file outside the
   sessions forks that differs between projects is a PSP fault.
4. **`hierarchy.json` behind the Bugworld fork (15:22 GMT).**
   `sessions/{GUID_BA}/{ENV}/config/hierarchy.json`, in **every**
   Bugworld project, each describing its own role, removed from
   `.bughub/config`. Purpose: from inside every Bugworld you must
   be able to know its position in the hierarchy — whether it
   sits underneath the dominant bughub, and where the dominant
   bughub Orchestrator service is in the filesystem at large.
   Rationale: saved in the Bugworld fork it **survives a reset of
   the client**; the client bugbase and client-fork config are
   lost on client reset, Bugworld-fork config survives. **PSP
   tension (flagged, not silently resolved):** an external
   dominant cannot be located purely relatively — the forensic-
   fix build records dominant location relative-to-file (for
   whole-tree moves) **and** absolute as recorded (goes stale on
   transplant), both labelled; Douglas to confirm this is the
   settled form at the lock.
5. **Memory wall refined (15:22–15:29 GMT).** The wall relates
   to the first-level root directories like `agent`, `alias`,
   `id` and the node collectives like `group`, `team`, `space`,
   `forum` — inside those first-level directories is the
   tenancy, and everything nested inside belongs only to that
   tenancy. Commonly held files outside must be identical in
   every Bugworld; tenancy-specific facts are read from behind
   the wall (e.g. `hierarchy.json`).
6. **Reset tools are separate future software (15:22–15:29
   GMT), not part of the initialize IPO regime:** reset client,
   reset GUID_DA, reset GUID_FA, reset GUID_BA (resetting the
   Bugworld, not GUID_A). Next steps in the development
   workflow, possibly after the **6 February 2027** new-moon
   transition; not necessary this year. Recorded as **future
   scope only — nobody builds them now**.
7. **Goal restated:** something solid, workable and stable for
   production release before the end of the year, stamped
   **Bugworld 2026**. Main concern now: the v2.2 specifications
   nailed down tomorrow, **scoped to initialize IPO regime
   only**.

**Forensic-fix implementation (I/P, relay 22 §6).** Implemented
in all four scripts, shell/PowerShell parity, at Douglas's
instruction: display names `dbug_<user>` / `admin_<user>`;
`bugworld_runtime.json` and `tutorials-manifest.js` renames with
all references updated (old-layout installs still deletable via
read-only legacy-name fallback); `index.html` in every project;
`hierarchy.json` behind the Bugworld fork in every project,
removed from `.bughub/config`, carrying self `{pair_index, role,
seniority_rank, pair_parent, underneath_dominant_bughub}` plus
dominant location relative-to-file and absolute as recorded;
`identity.json` truthful `listen_port`, `dbug_root` relative
(`../../../../..`); truthful delete wording (whole tree
including `dbug/workspace` deleted, outside untouched); pid
files reconciled to the actual listener after health; parent
throwaway GUID pair removal; `ata_state.json` as `{}`. **Linux
proof PASS** (throwaway, fake HOME, port offset; scenario-two
install exit 0, no workspace/config, index both projects,
hierarchy both forks and absent from `.bughub/config`,
renames present and old name nowhere, display names, identity
truthful, six healthy Grade 0.2, manifest 6, relative links
only, pid files match listeners, live delete exit 0; old-layout
fixture deleted cleanly; Linux executable proof also PASS).
**Windows/PS 5.1 execution of this build is unproven** until the
PC1 retest (no pwsh on the VM; embedded blocks and brace balance
checked). Build identity in dated §15 only.

### Evening additions: workspace structure, version_control, UNCLE, identical .bughub, Tiangan (R/O, 21 December 17:39–18:04 GMT)

**Workspace structure (R, 17:39–17:42, 18:01 GMT; implementation
pending).** Inside `dbug/workspace/` (plural folders): existing
`sessions/` and `tutorials/`, plus new `docs/` and `tools/`;
`tools` subdirectories are named by the tool's extension —
`html/`, `sh/`, `ps1/` at least, `js`/`py` and others may join
the same pattern later. `tools/sh/relay/` and `tools/ps1/relay/`
— `relay` **singular**, a deliberate exception to the plural
rule ("prettier without the S"), not a slip. `relay` holds the
reset scripts (reset client, reset dependant `GUID_DA`, reset
`GUID_FA`, reset the Bugworld) — per the afternoon ruling these
remain **separate future software**; this is their destined home,
not a build instruction, and exact filenames (whether
`GUID_DA`/`GUID_FA` appear in them) are not yet ruled. The
initialize IPO regime stays stripped down but **includes**
`docs`, `tools`, `tutorials`, `sessions`. **Shared content
(18:03 GMT):** `docs`, `tools`, `tutorials` are shared and
identical colleague to colleague, year to year; if out of date,
download the current set from the relevant `dbug` repo —
`bugworld2026/dbug` now, `bugworld2027/dbug` after the
transition; the year in the organisation name does the
versioning, and `version_control` may check copies against that
year's repo and offer the download. **Repos (18:01 GMT):**
`bugworld2026` holds `bughub` (where the prospective user finds
the Linux or Windows executable, the two operating systems of
this first phase) and `dbug` (matching filesystem parts not in
the stripped initialize regime); the new structure must match
the `dbug` repo exactly when push and merge finally happen.
**Proven:** nothing built into the installer yet; structure is
ruled, implementation pending.

**`version_control` (drafted and shell-tested, 18:04 GMT).**
First script in `relay`, approved by Douglas:
`version_control.sh` (12,045 B, sha256 `690db75c…bb9b2a`,
destined `dbug/workspace/tools/sh/relay/version_control.sh`) and
`version_control.ps1` (10,525 B, sha256 `71e0eb0f…c74724`,
destined `…/tools/ps1/relay/version_control.ps1`; pure ASCII, no
BOM, PowerShell 5.1 compatible, at parity). Draft home
`projects/bugworld/version-control-draft/`. Behaviour: calendar
year + zodiac from the transition cache (embedded mirror;
prefers a neighbouring `.bughub` cache when present); install
year from `hierarchy.json`/runtime config behind the Bugworld
fork, found relative to the script (PSP, no hard-coded paths);
machine facts (OS/version, hostname, Python present or not);
countdown to the end of the lunar year naming current and next
zodiac; writes `workspace/tools/html/version_control.html` and
opens it in the default browser (`--no-open`/`-NoOpen`
suppresses); install year behind calendar year → prompts the
user to run the migration tool; names the shared-content source
`bugworld<year>/dbug`; `BUGWORLD_NOW_UTC` overrides "now" for
simulated transitions. **Test evidence (P, shell, fake tree,
install year 2026):** 2026-12-21 → Bugworld 2026 Fire Horse
(bingwu), in step, next transition 46d 21h 56m, exit 0, HTML
written; simulated 2027-02-06T16:00:00Z → Bugworld 2027 Fire
Goat (dingwei), install not migrated, migration prompt,
`bugworld2027/dbug` named, exit 0; exact instant
`2027-02-06T15:56:07.253000Z` resolves to 2027 (boundary
inclusive); no hierarchy/config → graceful "year not found",
exit 0. **Unproven:** PS1 execution (no pwsh on the VM; PC1 proof
needed), installer integration, Drive/GitHub presence — none
claimed.

**UNCLE and the naming table (17:42 GMT).** **UNCLE = Unified
Naming Convention, Listed Examples** — a JSON file `uncle.json`
storing the conventions with listed examples, machine-readable
so scripts can check names against it, human-readable for the
beginner. ("The man from Uncle … the manual from Uncle" is
Douglas's joke; recorded with affection.) **Placement proposed
(M Pro), confirmation pending (O):** `dbug/workspace/docs/uncle.json`
— not tenancy-specific, so not behind the memory wall; not
runtime config; first real document in the new `docs`; one
authority, identical in every project. Naming table as settled
that evening, extending the afternoon naming-by-context ruling:

| Context | Convention | Examples |
|---|---|---|
| sh / ps1 scripts | snake_case | `initialize_ipo_regime`, `version_control` |
| JavaScript | dash | `tutorials-manifest.js` |
| Services | dash | `bugswitch-control`, `bughub-orchestrator` |
| JSON | snake_case | `bugworld_runtime.json`, `hierarchy.json` |
| Case | always lowercase | `docs`, `tools`, `relay` |
| Workspace folders | plural | `sessions`, `tutorials`, `docs`, `tools` |
| Named exception | singular | `relay` |
| `dbug` root folders | singular | `cassette`, `channel` |
| Display names | underscore | `dbug_{user_name}`, `admin_{user_name}` |

**Open flag:** NAMING v0.4 draft says "utilities", not "tools";
Douglas's evening usage is `tools` throughout. The conflict
awaits his explicit ruling before v0.4 is recorded superseded
on that point; nobody builds against either word silently.

**Identical `.bughub` code; top hierarchy (R, 17:53 GMT).**
*"All the .bughub code should be identical but will only
actually be used by the one that has the top hierarchy
position. And that top hierarchy position is recorded in all
the bug worlds in a file called hierarchy.json which is in the
bug world of the sessions."* General rule: all `.bughub` code is
identical in every Bugworld; only the one holding the top
hierarchy position uses it; subsidiaries carry the same code
and cache dormant, so succession needs no copying at the moment
of crisis. The transition/zodiac cache (§1.3) is the first named
instance: identical copies in every `.bughub`, used only by the
top. Top position is recorded in every Bugworld's
`hierarchy.json` at
`dbug/workspace/sessions/{GUID_BA}/{ENV}/config/hierarchy.json`
(Bugworld fork config; "don't worry about the underscore or the
dash because it's only one word"); any Bugworld can answer "who
is top?" from its own files — extending the afternoon ruling
(hierarchy behind the Bugworld fork in every Bugworld, survives
client reset). The top-hierarchy `.bughub` Orchestrator is "the
boss" inside each Bugworld (18:00 GMT) — the one place authority
lives locally, in an otherwise boss-less network (Tiangan
below). Enforcement of identical-`.bughub` is implementation
pending (O).

**Memory wall restated (18:02–18:03 GMT), then corrected
(relay 26, §10).** The wall lives inside `sessions` (Bugworld
fork `sessions/{GUID_BA}`, client fork `sessions/{GUID_CA}`)
and inside the singular top-level directories (`cassette`,
`channel`) and first-level tenancy roots (`agent`, `alias`,
`id`, collectives `group`/`team`/`space`/`forum`); everything
nested inside belongs only to that tenancy. **Workspace itself
has no memory wall except inside `sessions`** — `tools`, `docs`
and `tutorials` are shared, identical across projects and
years, downloadable per the shared-content rule above. The
peer-api service uses APTS paths inside `channel`. The
canonical/mutable edge stands: canonical fixed part shared by
all Bugworlds, mutable part for the new user. Relay 26 then
corrected **which GUID forms the wall** outside sessions:
always `{GUID_BA}/{ENV}` (§10) — the evening restatement did
not settle that, and the scripts' earlier GUID_CA wall for UCI
was, per Douglas, a serious mistake never ruled by him.

**Tiangan — outline/boundary material (17:55–18:00 GMT; depth
in locked text is Douglas's direction, O).** Design context as
Douglas told it: the development suite is his 60th-birthday
present for his wife, declared at Chinese New Year 2026 in
Chongqing as the Wood Snake turned to the Fire Horse; she is
the **Metal Pig**, turning 60 on **13 April 2031** in the Metal
Pig year beginning 23 January 2031, having experienced the
entire sexagenary cycle as Douglas (Wood Snake) did in 2025 —
"that's why the transition on 2031 is so significant and the
project is called Tiangan." (Family context — great-niece Jojo,
Wood Snake, first birthday 29 January 2027, hoped China trip
before Bugworld 2027 — recorded in the evening report, not
normative here.) Design: **Tiangan** is the way for people to
take on their sexagenary role via an MCP server and communicate
directly PC to PC without a website, using the **peer-api on
port 2007** (F1–F7 implemented and validated; F4 signature and
F8 GUID confirmation still Douglas's). One Bugworld talks to
another: insert a **cassette**, take a SPAS-compliant port, and
greet in persona ("hi, I'm Metal Pig" / "hi, I'm Wood Snake"),
then join node collectives in those personas, particularly
**Forum**. **OpenID node type** exists because "there's not
just one Wood Snake in the world": numbered instances of a
sexagenary persona, `base_name` e.g. `metal-pig-0`,
`metal-pig-1` (dash-separated), each identified by number in
the OpenID schema and each with its PTS. Machine to machine via
the internet, "as a distributed ledger as a decentralized
network. With no big boss. Apart from the top hierarchy
.bughub orchestrator within each bug world. That is the boss,
isn't it?" — boss of its own house, no one else's. **For
v2.2:** persona naming, OpenID numbering, peer-api/cassette/SPAS
relationship and Forum are outline/boundary, not a build
commitment inside the 2026 pre-foundation scope.

**Three streams, three orgs (17:56 GMT; schedule in Annex B).**
Three yearly project streams in parallel — `bugworld2026`,
`tiangan2026`, `synchron2026` — each with a standing org:
`bugworldorg`, `tianganorg`, `synchronorg`. The year-stream
turns with the lunar calendar; the org endures across years —
the year migrates, the identity persists. (Douglas dislikes the
word "org" — Borg, Star Trek — but the names stand.) Memorial
creation timing is schedule, Annex B. Still unresolved: exact
login holding `synchron2026`.

**Governance/dashboard audit flags (relay 26 §2; O, awaiting
Douglas ruling, not rewritten by invention).** Simulated admin
naming `admin-p`/`admin-q`/`admin-m` and Team 272878 are
**correct as written** (§10) and left unchanged. Flagged: (i)
the dashboard reserved-ports table (2001 tiangan-core, 2004
UCI, 2005 UBI, 2020 emergency, 2021–2023 elevated
`dsa_1`/`dsa_2`/`dsa_3`, 2024 elevated UCI, 2025 elevated UBI,
2026 Orchestrator) omits/does not explain 2000/2010 emergency
reserves, 2002 dashboard, 2003, 2006 script-writer, 2007
peer-api, 2008 bugswitch-control, 2009 First Foundation and
other canonical seats; (ii) foundation wording ("FIRST
FOUNDATION is ATA with one team, and that team must be Team
000000. SECOND FOUNDATION is DOUBLE_ATA…") may be stale or
over-claimed for a pre-foundation beginner dashboard; (iii)
whether simulated governance belongs on a beginner dashboard at
all is Douglas's call.

**Relay 25 material standing (per relay 26, only as stated
there):** vault schema 3, `defaults.json` removal and services
material stand; relay 25 is stale on PTS/memory-wall formation,
timestamp filename naming and canonical hash, superseded by
relay 26 on those parts. Linux proof (§15) confirms vault
schema 3 (`bugworld_year: 2026`, `safety_lock: true`,
`bug_switch: true`), `.bughub/src/config/defaults.json` and
`src/config` absent, Orchestrators reporting
`allocation_modes: {"5x9": 45}`.

### Installer executables and languages

The implementation language of an installer executable does not
matter (Douglas ruling, relayed 2026-12-19), provided the source
files are shared in the repository and documented correctly in
this specification. Two generations must not be confused:

- **Earlier wrapper:** `wrapper/` holds a Rust/Tauri desktop
  wrapper (`wrapper/src-tauri/src/main.rs`, MSI/NSIS targets).
  Its deletion path was proven; its initialization path was not
  proven. It is **not** the current Setup executable.
- **Current Setup executables:** `BUGWORLD-Setup.exe` is written
  in **Go** (`installer/windows/main.go`, embedding the PS1
  initialize/delete pair); `BUGWORLD-Setup-Linux` is written in
  **C** (`installer/linux/main.c`, embedding the shell
  initialize/delete pair). Sources and the scripts they embed are
  shared on the `initialize-ipo-regime-v2-2-draft` branch, and
  the alignment rule above applies across them:
  shell → PS1 → both executables rebuilt together.
- **Binaries are not committed** to the repository; they are
  shared via the Drive installer folder. Their hashes belong in
  the test checklist and relay reports for the build under test,
  not frozen into this specification.

**Auto-start choice (Dbug ruling 2026-12-19 15:09 GMT):** at
install the user is asked granularly which services auto-start.
The **core services** — per instance, the `.bughub`
Orchestrator, the unelevated UBI MCP server and the unelevated
UCI MCP server (three for a naked sibling pair; three per
`bugworld_project` instance, e.g. six across
`bugworld_project_0` and `bugworld_project_1`) — default
**yes**: pressing Enter/return starts them, and supervision
checks are set up in case the machine restarts (§12).
Optional services default **no**. Post-install control of
auto-start is required (mechanism OPEN, §16).

## 9. Identity: GUIDs, username, ENV

Each tenancy creates GUID_A, GUID_B, GUID_C, each in two parts;
further GUID_D (dependent) and GUID_F (friend) exist in the
design. Classification — **no secret value is ever printed,
logged, recorded outside the master vault, or included in this
specification**:

- **GUID_AA completely secret.**
- GUID_BA **public** (the Bugworld node), GUID_BB secret.
- GUID_CA **public** (the client node), GUID_CB secret.
- GUID_AB secret (ruled 2026-12-17).
- GUID_DA / GUID_FA **public**; GUID_DB / GUID_FB secret to us
  (but not to the owners of those codes) — ruled 2026-12-19
  15:22 GMT.

GUIDs are 128-bit entropy in base 63 over **FSC62+** (a–z, 0–9,
A–Z, dash = 63 characters); 22 characters cover 128 bits; public
halves are 11 characters. The dominant Orchestrator holds the
GUID_A value to identify the user's intention; other GUID values
are subject to change. Future scripts may replace client/Bugworld
GUID values while keeping GUID_A.

**Trusted-friend verification** (Dbug correction 2026-12-19
15:42 GMT): we hold the value of **GUID_DA and GUID_DB in our
vault for the dependant bugworld_project** — that is the whole
point of the arrangement, because we are the trusted friend in
that relationship. If anyone wants to challenge the authenticity
of our dependant's identity, we can step in as the trusted
friend and offer the value of GUID_DB, which we were holding up
until then in secret, as evidence for verification. After an
incident like that, the dependant bugworld_project is advised
to reset the value of their client node — that is, reset
**GUID_C altogether** — and give the trusted friend the new
value once again to keep safe. Arbitration of impersonation is
the Second Foundation service **secret-moon** (2015/5015/5115).

**Username** is display-only — the friendly name the system uses
to address the user; characters as open as possible (case,
spaces); never used in a path, not part of the encoding systems,
not a node name. **ENV** defaults to 0, is user-settable, and is
part of paths/encoding, so its character set stays restricted.

## 10. Node types, naming, PTS and APTS

Five canonical node types — `agent`, `alias`, `id`, `openid`,
`superid` — deterministically defined with no collision, plus the
X-type exception `dsa_1`/`dsa_2`/`dsa_3` (underscore, outside the
usual format). "Agent" has its specific Bugworld meaning, not the
general usage. Classification by character mix (clarified
2026-12-17; GUID_BA/GUID_CA are 11 characters, so cannot be
agent):

- uppercase present ⇒ **superid**;
- no uppercase, no digit (lowercase letters and dash) ⇒ **alias**;
- digits and dash only, no letters ⇒ **id**;
- no uppercase, lowercase/digits/dash mixed ⇒ **openid**;
- agent flavours: single lowercase letter, double same letter,
  leading dash.

**OPEN-V22-5 is closed** (Dbug ruling 2026-12-19 15:14 GMT):
GUID character-mix classification **never stops or blocks
install**. A generated GUID_BA/GUID_CA will more likely be a
**superid** node, but if its character mix makes it an
**openid**, **alias** or **id** node, that is fine too: classify
it to the appropriate type by the definitions above and build
the PTS with that type (below). No mix is an error, and no
regeneration is required.

**Naming:** `base_name=000` (underscore, lower casing) in
preference to "node 000"; `dbug000` is base_name=000 unelevated,
`admin000` the same node elevated. Group 22 are ID nodes
`base_name=000`–`004`.

**OCCR** (odd character count rule; Dbug definitions
2026-12-19 15:21 GMT): count how many characters make up the
value of `base_name` for a node. **OCCR=false** means an even
count of characters, and then **`base_name` = `code_name`**.
**OCCR=true** means an odd count, and a trailing dash is
appended to the value of `base_name` to form `code_name`.

**ZTTD** (zero tolerance trailing dash): applies to all cases
where `base_name` = `code_name`, which is when OCCR=false; it
enforces the rule that nodes satisfying these conditions must
**NEVER** have a trailing dash. This rule must be enforced
strictly at all times precisely because, for nodes where
OCCR=true, a trailing dash is appended to `base_name` to form
`code_name` — a trailing dash on an OCCR=false node would be
indistinguishable from that construction.

**PTS** (path to server): each node has exactly one unelevated
PTS, bijective with the node, ending `mcp/server.py`.
**Formation verified from the initialize scripts**
(`initialize_ipo_regime.v2.2-draft2.sh` Step 5, embedded Python
`node_type_for_fsc62` / `derive_code_name` / `build_pts`;
`initialize_ipo_regime.ps1` Step 5, same rules in PowerShell;
inspected 2026-12-19 at Dbug's direction — Douglas's documentation
arrived 20 December 2026 and is mapped; it may supersede or
complete this on incorporation, §16 item 8):

1. Prefix (corrected, relay 26): the memory wall inside
   **every** first-level `dbug` directory is always
   **`{GUID_BA}/{ENV}`** (ENV default `0`):
   `<dbug_root>/<node_type>/{GUID_BA}/{ENV}/…`. First-level
   directories: `agent`, `alias`, `id`, `openid`, `superid`,
   `channel`, `space`, `forum`, `group`, `team`, and very
   importantly singular **`cassette`** — each tenancy
   builds/inserts/ejects its own cassettes behind that wall;
   ready-made cassettes may be provided. `GUID_CA` never forms
   or confuses the memory wall outside sessions. **Sole
   exception:** `dbug/workspace/sessions` keeps two forks,
   `sessions/{GUID_BA}/{ENV}` and `sessions/{GUID_CA}/{ENV}`,
   each with `config/` and `db/bugbase.db`, distinguished by
   fork — deliberate and kept. For the unelevated UBI,
   `node_type` is GUID_BA's classified type (`superid`,
   `alias`, `id`, `openid`, …).
2. `code_name` by OCCR: GUID_BA is 11 characters (odd), so
   `code_name = GUID_BA + "-"` (12 characters, even).
3. Expansion: **one directory per character of `code_name`, in
   order** — 12 nested single-character directories, a dash in
   the code becoming a directory literally named `-`.
4. **Derived pair:** one further directory named by the **last
   two characters of `code_name` combined** (`code_name[-2:]`;
   for GUID_BA, its last character plus the appended dash).
5. Then `mcp/server.py`.

Worked example (script header): GUID_BA `eDE47BT-H6v` ⇒
`dbug/superid/eDE47BT-H6v/0/e/D/E/4/7/B/T/-/H/6/v/-/v-/mcp/server.py`.
Shell and PS1 are in parity on this construction.

**Corrected PTS shapes (R, relay 26, 21:09–21:13 GMT).**
Douglas does not recall ever ruling that the client UCI PTS
puts `GUID_CA` immediately after `dbug/<type>`; that was a
serious mistake in the scripts. OCCR counts `base_name`;
GUID_BA and GUID_CA are 11 characters, odd, OCCR true, append
`-`, `code_name` 12 characters, derived pair = last base
character + `-`:

- UBI (unchanged):
  `dbug/<ubi_type>/{GUID_BA}/{ENV}/<GUID_BA code_name character dirs>/<derived pair>/mcp/server.py`
- UCI (corrected; previously `{GUID_CA}` formed the wall):
  `dbug/<uci_type>/{GUID_BA}/{ENV}/<GUID_CA code_name character dirs>/<derived pair>/mcp/server.py`

There is no whole `GUID_CA` segment after ENV: wall first, then
character breakup. The UCI type directory still follows
GUID_CA's own classification; the wall is GUID_BA regardless.
Implemented shell + PowerShell parity (relay 26 §2): PTS
formation wall = GUID_BA for both nodes, breakup each node's
own `base_name`; runtime `pts_relative` records and embedded
Python/JavaScript PSP cascade resolvers derive the corrected
PTS; cascade fallback prefers the corrected PTS when
materialised, otherwise keeps a recorded pre-correction PTS so
old installs can still restart (not stranded); embedded
`server.py` role is derived from whose `code_name` the breakup
spells, not from the wall (both nodes now share the GUID_BA
wall), and a pre-correction UCI tree with a GUID_CA wall still
resolves as UCI; existing-root restart readers use recorded
runtime/manifest PTS paths, supervise resolves PTS from recorded
`node_pts`, delete removes the whole project and recognises old
installs by structure, so old-layout trees remain deletable.
Linux proof in §15.

**OCCR/ZTTD exactness — Team 272878 (R, 21:16–21:17 GMT).**
Team 272878 nodes are L-type agent nodes `-p`, `-q`, `-m`
(leading dash, `base_name=code_name=-p` etc.), simulated admin
names **`admin-p`**, **`admin-q`**, **`admin-m`** — dashes
exactly so. (`admin-mpro` is only M Pro's relay name, not the
Team 272878 seat label.) Each of `-p`/`-q`/`-m` is 2
characters, OCCR = false, `base_name=code_name`, and ZTTD
applies: even character count, last character can never be
dash. Derived pairs are `-p`, `-q`, `-m`; no trailing-dash
ambiguity is introduced. The scripts append `-` only when
`base_name` length is odd, so this already holds; stated here
for the spec.

**Timestamp filename naming (R, 21:07 GMT).** JSON naming is
snake_case, underscores throughout including timestamp groups:
`bugworld_session_YYMMDD_HHMMSS_ffffff.json` and
`ipo_regime_journal_YYMMDD_HHMMSS_ffffff.json`. No reader
depended on the old dashed names; old names in old installs are
removed with whole-project delete.

**UCI PTS gap closed; wall corrected (relays 21, 26).** The
19 December branch-state gap recorded in rev1 is stale: the
current scripts, **both pairs**, materialise and activate the
UNELEVATED_UCI PTS (Grade 0.1/0.2 recorded; **proven RUN 9 and
RUN 14 at Grade 0.2**), classify whatever the mix, never stop
or block install (OPEN-V22-5 closed). Relay 26 corrected the
**wall** in that construction: GUID_BA wall, GUID_CA breakup
(above) — superseding the earlier "same construction as UBI"
phrasing where it implied a GUID_CA wall. §16 item 8's UCI
question is closed. The PS1-only legacy stub
`.bughub/runtime/uci/uci-server.js` was ruled NOT correct and
removed under Option B. **Bound to a port, that server is the
connector mechanism** by which muse.ai connects.

**APTS** (admin path to server): unique per collective joined; a
node can have many, one per node collective. Joining a collective
gives elevated `admin_role` status (§13). **Shape (per M Pro's
verified documents, relay 21; marked UNVERIFIED vs SPAS-30 in
the source):**
`{DBUG_ROOT}/team/{GUID_BA}/{ENV}/{PARAM}/{base_name}/mcp/server.py`.
The UNVERIFIED marking stands until checked against SPAS-30
(§16); do not treat the shape as settled beyond that.

**PARAM/APTS documents (21 December rev2 state):** the exact
PARAM derivation and APTS formation documents arrived on the
evening of 20 December 2026 and, per M Pro (relay 21), were
received and verified on his side; the derivation is
incorporated in §11 and the APTS shape above, the latter
marked UNVERIFIED vs SPAS-30 as in its source.

Initialize must register both the unelevated UBI and unelevated
UCI nodes in the **client bugbase** in pre-foundation (§11) at
**Grade 0**, and materialise their `server.py` servers
(**Grade 0.1**) — both possible without Python. It must
activate them (**Grade 0.2**) where the dependencies allow
(UCI materialise+activate ruled explicitly 2026-12-17; it is
**not** the forgotten second initialize step, §16), with both
Orchestrator databases checked; where Python is absent the
servers may not be able to start, and the recorded grade must
stay at 0.1 with the dashboard showing them not running (§8,
§13), never claiming activation that did not happen.

## 11. Foundation boundary: ATA, teams, pre-foundation marker

- Three processes per Bugworld in pre-foundation: UCI, UBI,
  Orchestrator. No admin roles, elevated ports closed.
- The empty **`ata_state.json`** marks pre-foundation; the
  client's version is what is tested. At First Foundation it is
  deleted and `ATA_state.json` created in the Bugworld-fork
  config directory.
- **ATA** (Admin Triad Activation) gates First Foundation: team
  **000000**, whose Admin Triad are **dsa_1, dsa_2, dsa_3**
  (seats at canonical 2021–2023, §7.4). Every team gives its
  first seat, **guest_1 = {GUID_CA}**, to the UCI client node,
  to **ELEVATED_UCI 2024**, which thereby acquires an APTS and
  elevated `admin_role`. **guest_2 = {GUID_BA}** sits at **2025
  in team 000000 specifically**; guest_2 is **not enforced
  reserved in every team** (rulings 20 December 18:54–18:55 GMT).
  Douglas wrote the triad names lowercase — `dsa_1 dsa_2 dsa_3`
  — on 20 December; the **formal case ruling is still open**
  (§16), and this draft follows his lowercase writing.

### PARAM and the special X team

- **PARAM** (capitals) is the **six-digit decimal team index**.
  It applies to **agent nodes only**.
- There are **three flavours per letter** — 26 × 3 = **78** —
  plus the **special X leading dash**. Ordered Admin Triad
  permutations therefore number 78 × 77 × 76 = **456,456**.
- Normal PARAM values run **000001–456456**, six digits, by the
  exact schema now incorporated from Douglas's documentation
  (received and verified M Pro side 20 December, relay 21):
  per letter `q`, the three flavours code as **T = `q`,
  L = `-q`, D = `qq`**, triad numbers **1/2/3** respectively, so
  each agent node's code is
  `code = (letter_pos − 1) × 3 + triad`, in **1–78**
  (`letter_pos` 1–26 from a). PARAM is the **1-based
  lexicographic rank of the ordered distinct triple**
  (c1, c2, c3):
  `PARAM = (c1 − 1) × 77 × 76 + avail(<c2) × 76 + avail(<c3) + 1`,
  where `avail(<c)` counts codes below `c` not already used in
  the triple. The reverse mapping is defined. **Examples
  verified arithmetically for rev2:** `(q, -q, qq)` — codes
  49/50/51 — = **284593**; `(-p, -q, -m)` — codes 47/50/38 —
  = **272878**; `(a, -a, aa)` — codes 1/2/3 — = **000001**.
- **PARAM=000000** is reserved for the special X-flavour team,
  whose Admin Triad are **dsa_1, dsa_2, dsa_3** — dsa =
  **Dashboard Secret Agent** (lowercase as Douglas wrote it;
  formal case ruling open). Their PTS is formed in a unique,
  special way and they have **no `base_name` in the usual way**.
  Team 000000 seats 2021–2025 are tabulated in §7.4
  (dsa_1/2/3 at 2021–23, guest_1 2024, guest_2 2025). APTS
  shape is in §10, marked UNVERIFIED vs SPAS-30; unelevated PTS
  formation is verified from the scripts (§10).
- PARAM, collectives and Grades 1/2/3 belong to the
  admin-role/foundation side (§13), beyond basic pre-foundation
  IPO onboarding; **Grade 0** is pre-foundation and does bear
  on initialize (§8, §13),   with the Grade 0 script implementation proven on Linux and for
  Windows install on PC1 and RUN 15 delete-by-scan (caveat:
  servers already stopped; live-server stopping via RUN 16 +
  following delete, §15, §16).
- In pre-foundation, recording happens in the **client bugbase**,
  not the Bugworld bugbase: a new user is assumed unable to
  install/build/start services, and is guided up gradually.
  That client-bugbase registration of an unelevated node is
  **Grade 0** (§13); the database, tables and contents are
  created by the installation script, so Grade 0 is possible
  even though the new user has no Python or terminal access.
  Sessions fork by GUID_BA and GUID_CA, each with its own
  database; the Orchestrator bugbase is a third kind.
- DOUBLE_ATA (two teams) belongs to Second Foundation. All of
  this is boundary context only; v2.2 specifies initialize/delete.

## 12. Restart resilience and supervision

VM/machine restarts kill the running processes; disk state
(pairs, vault, bugbase.db leases, config, PTS) survives. Silent
gaps are unacceptable for a connector. Requirements:

1. **Supervision.** Core services (per instance: `.bughub`
   Orchestrator, unelevated UBI MCP, unelevated UCI MCP;
   default yes at install — Enter starts them, Dbug ruling
   2026-12-19 15:09 GMT, §8) run under a supervisor (systemd
   on Linux, proven with exactly six units for two instances;
   Windows equivalent still OPEN — no Windows supervision proof
   is claimed from RUN 1–14), with supervision checks
   in case the machine restarts, restarting after process
   death and machine/VM restart in hierarchy order. The
   supervisor starts no canonical/optional services by default. Canonical
   unit definitions live with the install; where registration
   does not persist (VM replacement), a bounded idempotent
   recovery step (`supervise --ensure`) re-registers and starts
   whatever is down, never a second copy.
2. **Hardened ensure (2026-12-19):** writes all three units per
   pair (Orchestrator + UCI + UBI), prunes stale `bughub-pair`
   units belonging to the install, asserts exactly **3 × pairs**
   units present/enabled/active with no extras, idempotent over a
   partial-unit state.
3. **Reconnect with proof:** health/activation history identifies
   the same tenancy and discloses the restart (activation rows:
   materialised → activated → running by fresh heartbeat →
   graceful stop recorded by the server itself, or presumed
   stopped after missed beats, certainty never claimed;
   reconciled on restart).
4. **Safe retries:** lease/release must be idempotent or
   reconcilable against bugbase.db rows; protocol OPEN.
5. **No silent gap:** failure to restore must be visible.

True VM replacement end-to-end is unverified (worst case ~15 min
until the periodic ensure check); Windows supervision,
restart-disclosure fields and idempotent retries are OPEN (§16).
Delete must also stop supervised units so services cannot
resurrect after deletion — RUN 15 proved delete-by-scan with
the servers already stopped; stopping live (supervised) servers
is exercised by RUN 16 + following delete (§14).

## 13. Grading system: Grade 0 (pre-foundation) and Grades 1/2/3 (admin-role)

*New section, 2026-12-19: Douglas's definitions (voice and chat
2026-12-19, relayed by Muse Productions), included in v2.2 at
Douglas's instruction, and extended by Dbug on 2026-12-19
17:36–17:38 GMT with the **Grade 0 family**. **Grades 1, 2
and 3 relate only to nodes which have admin-role status**
(Dbug emphasis 2026-12-19 17:33 GMT) and have no bearing on
the initialize IPO scripts, which deal with the unelevated UBI
and unelevated UCI only — unelevated meaning the node is not
in its `admin_role`; if it were in its `admin_role` it would
be called elevated. **Grade 0 is the pre-foundation grade**
for those unelevated nodes, recorded in the client bugbase,
and it does bear on how the initialize scripts must behave
for a new user without Python or terminal access (§8). A node
of any type (agent, alias, ID, OpenID, SuperID) may hold a
grade. Node collectives: team, group, forum, space, or any
future collective type; the focus is the team, whose three
senior members are the Admin Triad — PRIMARY, SECONDARY,
TERTIARY. This scheme supersedes the earlier grade proposal
(1 recorded / 3 collective / 2 validated), which is retired.*

Reading the grades: the whole number carries **standing**
(0 unelevated pre-foundation node in the client bugbase,
3 guest member with a parallel elevated `admin_role`,
2/2.1/2.2 guest with confirmed running servers, 1 senior); the decimal carries **server state**. Grades 3.1
and 3.2 say which servers have been **materialised**, but
neither tells whether those materialised servers are
**running**. When running is confirmed, the Grade 2, 2.1 or 2.2
label applies, depending on which servers are running,
describing the actual scenario as it exists or as assumed
since last validation. Grade 2.2 may rest on both servers
being assumed still running since last checked; a recheck
that finds a server not responding demotes the node to the
label that matches what is actually running and materialised
(see Grade 2.2). Grade 1.3 is
the one deliberate
exception: the simulation of Grade 1.2 — the senior node
registered in the BUGWORLD bugbase with hypothetical paths to
both MCP servers, neither necessarily materialised nor
activated (Dbug definitions 2026-12-19). Not a step beyond
1.2. **There is no Grade 3.3** (Dbug ruling
2026-12-19; an earlier 3.3 mention was a slip of the tongue).
**Grade 2** is the PTS-only running label (see below):
Dbug first ruled plain Grade 2 surplus to requirements
(2026-12-19 13:43 GMT), then adopted M Pro's suggestion
(13:45 GMT) that it fill the one gap in the running family —
PTS running, APTS not running — so that demotion from
Grade 2.2 lands somewhere truthful instead of falling back
to 3.2 and losing the running fact. The guest-seat
registration with its parallel `admin_role` remains
Grade 3 unelaborated.

### Grade 0 — Pre-foundation unelevated node (registered)

**Grade 0** means the node is **registered as an unelevated
node in the client bugbase** — not in the BUGWORLD bugbase.
This is the pre-foundation situation of the unelevated UBI
node and the unelevated UCI node in the IPO regime. Grade 0
is possible **even though the new user does not have Python
or the other dependencies installed, and even with no terminal
access**: the database itself, its tables and the contents of
the tables are created by the installation script, and the new
user does not need to know about that. At Grade 0 the node is
registered, but its server has not yet been guaranteed or
tested as materialised, nor as running.

**Grade 0 is per node** (Dbug, 2026-12-19 17:40 GMT): there
is a **grade entry in the table for each registered node**, so
the unelevated UBI and the unelevated UCI each carry their own
Grade 0/0.1/0.2 entry and can be at different sub-grades.
**Services are not graded.** The **Orchestrator is a service**:
it is **running or not running** only, with no grade. The same
applies to all future services — Theia Blueprint
(`theia-blueprint`), Gaia Machine (`gaia-machine`), peer API
(`peer-api`), script writer (`script-writer`), BugSwitch
Control (`bugswitch-control`, spelling ruled 2026-12-20), Agent Dashboard
(`agent-dashboard`), Alias Monitor (`alias-monitor`), and the
rest of the canonical services (§7.4): running/not running
only, never a grade.

### Grade 0.1 — Pre-foundation unelevated node (materialised)

The unelevated node's Python server (`server.py` for the
unelevated UBI and for the unelevated UCI) is **registered in
the client bugbase and materialised**. It **may not be able
to be started**, because the new user may not have Python
installed; Grade 0.1 therefore does not state that the server
is running, and the dashboard must show it not running (§8).

### Grade 0.2 — Pre-foundation unelevated node (activated)

The node is **registered, materialised and activated**: its
server is **running**. Grade 0.2 may only be recorded when
activation has actually happened; without Python (or the other
dependencies activation needs) the node stays at Grade 0.1
until the user has been guided through installing them,
`tutorials.html` explaining the whole position (§8).

### Grade 3 — Guest Member (unelaborated)

**Grade 3 unelaborated** means the node is **registered as a
guest member of a node collective**, by virtue of which it
acquired a **parallel status as elevated `admin_role`**.
Parallel, because the same node may still respond to requests
in the **unelevated role** from the MCP server hypothetically
at the end of the **PTS** (path to server) — hypothetically,
because at this minimal stage all that has been done is
register that the node has acquired a seat as a guest in a
node collective.

### Grade 3.1 — Guest (APTS materialised)

The **APTS has been materialised**. Grade 3.1 does not tell
whether the materialised server is running.

### Grade 3.2 — Guest (APTS + PTS materialised)

The **PTS MCP server has also been materialised, as well as
the APTS MCP server**. Grade 3.2 does not tell whether the
materialised servers are running.

Neither Grade 3.1 nor Grade 3.2 can tell us if these
materialised servers are running. When we can confirm that
the servers are indeed running, then depending on which
servers are running we apply the label **Grade 2, Grade 2.1
or Grade 2.2**, to explain the actual scenario as it exists,
or at least as we assume it still exists since it was last
validated.

### Grade 2 — Guest (PTS materialised and running, APTS not running)

**Precondition (Dbug clarification 2026-12-19 17:33 GMT):
Grade 2 can only apply if the Grade 3 conditions have
already been met** — the node is registered as an admin node
in its `admin_role` by virtue of having joined a node
collective, and **both the PTS and the APTS MCP servers have
been materialised** (that is, the node has passed through
Grade 3.2). Only then can the node be given Grade 2, when
the PTS MCP server is actually running.

The **PTS MCP server is materialised and running**, and the
**APTS is not running** (though materialised, per the
precondition above). The node answers in its unelevated
role, but not in its elevated `admin_role`. Grade 2 completes
the running family — 2 PTS only, 2.1 APTS running, 2.2 both
running — and is where a node lands when a recheck demotes it
from Grade 2.2 because the APTS has stopped while the PTS
still responds.

### Grade 2.1 — Guest (APTS materialised and running)

The **APTS MCP server is materialised and running**.

### Grade 2.2 — Guest (APTS + PTS materialised and running)

The **PTS MCP server is also materialised and running** — or
at least both servers can be **assumed still running since
the last time they were checked**. If a recheck finds that
**either server does not respond**, the record in the
**BUGWORLD bugbase must be changed** to the label matching
what is actually running and materialised: **APTS down, PTS
still running → Grade 2**; **PTS down, APTS still running →
Grade 2.1**; **both down → Grade 3, 3.1 or 3.2**, depending
on whether the servers exist or not.

### Grade 1 — Senior Member

The node is **registered as one of the senior members of a node
collective** — e.g. one of the members of the Admin Triad in a
team (PRIMARY, SECONDARY, TERTIARY). Plain Grade 1 stays senior
registration rather than a PTS-running label for symmetry with
Grade 2, because in practice tests can just be run in
simulation mode (Grade 1.3) anyway (Dbug ruling 2026-12-19).

### Grade 1.1 — Senior (APTS materialised and activated)

The **APTS MCP server is materialised and activated** for that
node in its `admin_role`.

### Grade 1.2 — Senior (both servers registered, assumed running)

Grade 1.2 tells us **both servers are registered and assumed
to be running (subject to testing)**: as Grade 1.1, and in
addition the node's **PTS MCP server is also registered,
materialised and activated**.

### Grade 1.3 — Senior (simulation of Grade 1.2)

The **simulation of Grade 1.2**: the senior node is registered
in the BUGWORLD bugbase along with **hypothetical paths** to
both the APTS MCP server and the PTS MCP server, but neither
server is necessarily either materialised or activated.
Grade 1.3 is registration in **simulation mode** only. Not a
higher grade than 1.2.

### Matrix

| Grade | Standing | APTS | PTS | Recorded in bugbase | Verification |
|---|---|---|---|---|---|
| 0 | Unelevated pre-foundation node | — (no APTS; not in `admin_role`) | Registered in client bugbase; materialised/running not yet guaranteed or tested | Client bugbase (not BUGWORLD bugbase); database/tables created by install script | Registration only; possible without Python/terminal |
| 0.1 | Unelevated pre-foundation node | — | `server.py` registered and materialised; may not start without Python | Client bugbase | Materialisation only; dashboard shows not running |
| 0.2 | Unelevated pre-foundation node | — | Registered, materialised and activated; server running | Client bugbase | Server running |
| 3 | Guest member (unelaborated); parallel elevated `admin_role` | Hypothetical | Hypothetical (unelevated role at end of PTS) | Guest seat registered | Registration only |
| 3.1 | Guest | Materialised (running not stated) | — | APTS materialised | Materialisation only |
| 3.2 | Guest | Materialised (running not stated) | Also materialised (running not stated) | APTS + PTS materialised | Materialisation only |
| 2 | Guest; Grade 3 conditions already met (registered in `admin_role` via node collective, through 3.2) | Materialised, not running | Materialised and running | PTS running, APTS not running; precondition through 3.2 | Server running |
| 2.1 | Guest | Materialised and running | — | APTS | Server running |
| 2.2 | Guest | Materialised and running (or assumed still running since last checked) | Also materialised and running (or assumed still running since last checked) | Both servers; recheck demotes: APTS down → 2, PTS down → 2.1, both down → 3/3.1/3.2 | Last check; recheck demotes |
| 1 | Senior member of a node collective (e.g. Admin Triad in a team) | — | — | Node registered as senior member | Registration only |
| 1.1 | Senior | Materialised and activated, in its `admin_role` | — | APTS | Server running |
| 1.2 | Senior | Materialised and activated | Registered, materialised and activated | Both servers registered | Assumed running, subject to testing |
| 1.3 | Senior, simulation of 1.2 | Hypothetical path; not necessarily materialised or activated | Hypothetical path; not necessarily materialised or activated | Senior node + hypothetical APTS/PTS paths, simulation mode | Simulation record |

Short names are presentational only; the definitions govern.

### Evidence fields: grade as derivable shorthand

The grade is a compact shorthand for assumed status since last
checked — coherent and useful as such — but it must not be the
only thing recorded. Each grading row — in the **client
bugbase for Grade 0**, in the **BUGWORLD bugbase for
Grades 1/2/3** — also needs:

- **`checked_at`** — when the status was last checked;
- **evidence/source** — how it was checked: periodic scan,
  ping/heartbeat, validation, or simulation (for Grade 1.3);
- **materialised and running fields for each server in
  question** (the unelevated `server.py` for Grade 0; both
  APTS and PTS for Grades 1/2/3), recorded separately,

so that the grade is **derivable** from the recorded fields
rather than asserted. **Demotions are recorded, not merely
relabelled**: when a recheck demotes a node (e.g. from 2.2 to
2, 2.1, or 3/3.1/3.2), the bugbase record keeps the demotion
and its evidence, so the history of assumed-versus-checked
status is not lost.

## 14. Delete: return to a clean state

- Delete runs the whole-machine scan first (§2.1) and reports the
  hierarchy top and the delete extent before the typed phrase.
  With multiple projects found, the user may delete one, several,
  or all — typed confirmation covering exactly that extent.
- **Delete menu (R, relay 28, §7.5):** list every Bugworld
  found; the **penultimate option deletes all of them**; then
  **Q quit / delete nothing**. Typed confirmation covers exactly
  the chosen extent. Delete releases exactly that project's
  leases to the leasing authority; deleting the authority
  promotes the recorded successor inheriting the registry
  (§7.5). Purge during delete stops only holders inside the
  chosen extent; another project's holders are foreign and need
  the typed confirmation naming that project. Ruled, not yet
  implemented/proven.
- Order: **subsidiaries first, dominant last**, one typed phrase
  per run (`DELETE BUGWORLD PROJECT` for a whole tree,
  `DELETE IPO REGIME` for one pair). Deleting the dominant while
  subsidiaries remain is warned about in plain words; root
  deletion that would orphan knowledge of a chosen location is
  non-standard.
- Before stopping a pair, its latest activation/heartbeat state
  is reported from bugbase.db (never the secret vault); graceful
  stops are recorded, otherwise open activations are marked
  presumed stopped, before folders are removed.
- **Clean state** means: tree gone, all pair ports closed, no
  units or processes left. Delete is idempotent and guards stay
  intact with no target (default tree, §4). Lease release on delete and
  succession inheriting the registry are now **ruled** (§7.5,
  relay 28); implementation/proof OPEN (§16).
- **Proof state (21 December rev3, relay 22):** delete of a
  known target was proven on PC1 early (RUN 4), Linux delete is
  proven, and **Windows delete-by-scan is (P) including live
  servers**: RUN 15 PASS (root pair, servers already stopped),
  RUN 16 partial-delete purged live pair-1 servers, **RUN 16
  POST #1 live delete PASS** (both pairs, six live servers
  purged subsidiaries first, heartbeats proved them live,
  activations marked `presumed_stopped` — no graceful stop
  recorded, honest; wrapper verified gone, ports free, exit 0)
  and **POST #3 Option B live delete PASS**. RUN 15's live-stop
  caveat is fully closed. Single confirmation, 3-attempt
  re-prompt and empty-wrapper recognition/deletion are (P).
  Truthful delete wording (whole tree including
  `dbug/workspace` deleted, outside untouched) is implemented in
  the forensic-fix build (Linux proven, Windows unproven).
  Earlier failures stand as history (RUN 7, 9, 10, 13).
  **RUN 17/18 definitions on the forensic-fix build (I/O):**
  RUN 17a foreign-holder refusal with the foreign listener alive
  and nothing installed; RUN 17b typed
  `PURGE FOREIGN PROCESS <pid>`; cleanup delete. RUN 18
  forbidden-name: project `dbug`, 10 instances, clean `C:\`,
  pass = early graceful refusal, no leftover empty `C:\dbug`.
  Both follow the PC1 forensic spot-check install + live delete
  on the new build (§15).

## 15. Implementation state at 21 December 2026 (dated status annex)

*This section is a dated status record, not normative text.
Hashes appear here, and only here, because they identify the
build under test; per §8 they are not frozen into the
specification.*

### Branch and repository state

- Branch `initialize-ipo-regime-v2-2-draft` in
  bugworld2026/bughub: last verified pushed head **`fb5a4a6`**
  (RUN 5 DefersTo / Enter-CR fix, 20 December). Later fix
  snapshots (RUN 7–9 bundles, allocator merge alignment, scan
  fixes) are prepared locally / in Drive but **not pushed** — a
  draft-push approval expired unanswered on 20 December while
  Douglas was out. **GitHub draft push approval is Douglas's**;
  local **`cc49ccb` must not be pushed as-is** (Monday run sheet).
- bughub `main` untouched at `1659ae6`. **Merge to main only on
  Douglas's explicit instruction, after tests.** Nothing has been
  merged. PRs #2 (bughub into the draft branch, merge `1f6b598`;
  dbug into main, `8d787ef`) were merged by M Pro on
  19 December; dbug `main` carries the tutorials source.
- M4 returns **Wednesday 23 December 2026, 08:53** — after the
  hard-lock; nothing Monday needs to wait for M4.

### Canonical build (RUN18 build, relay 26 §5)

- Drive folder `BUGWORLD installer 2026-12-19`
  (dbugproductions@gmail.com), seven files replaced in place
  **21:17 GMT**, same IDs / same exe link; listing sizes/MD5s
  match local; exe download-back SHA-256 exact. **Do not
  overwrite the Drive installer set** — this is the canonical
  **RUN18 build** (Douglas's numbering ruling, 21:14 GMT).
  (Parent verified Drive independently: size and SHA-256
  below, modified 21:17 GMT.)
- `BUGWORLD-Setup.exe` — **2,668,544 bytes**, SHA-256
  `71ffeaea55fe1bc7ab76a49509292cfeed8b9ba94d1994541fb7d780689b4fd3`.
- `BUGWORLD-Setup-Linux` — 698,504 bytes, SHA-256
  `3c6db4b533d44015d41faca439bf6e2d549708cfdbb22ccc78353c5cce460675`.
- Scripts in the set: `initialize_ipo_regime.v2.2-draft2.sh`
  584,421 B, sha256
  `3ff101a5d8f83fc251cb48c72f567e5cbf1a36d270c184cefe1da0520cefa68d`;
  `initialize_ipo_regime.ps1` 507,796 B, sha256
  `f65041524cae30d08c62cdffbe940c765dad09d088fd777444bb7d456b8a75b2`.
- Proof: **Linux PASS** (relay 26 §3: unit path tests across
  differing BA/CA classifications asserting wall = GUID_BA;
  throwaway scenario-two install exit 0, six healthy, Grade 0.2
  both nodes both pairs, exact corrected PTS asserted, no
  GUID_CA wall directory under any first-level type directory,
  both sessions forks with `config/` + `db/bugbase.db`,
  underscore timestamp filenames, vault schema 3,
  `defaults.json`/`src/config` absent,
  `allocation_modes: {"5x9": 45}`, Python and JavaScript cascade
  resolvers returning corrected UCI PTS with `pts_exists` true,
  live delete exit 0, live install holders left alone; Linux
  executable proof also PASS; PowerShell pure ASCII no BOM,
  `bash -n` clean; standing PC1 and live Linux installs
  untouched). **Windows proof pending** on PC1 (standing install
  untouched; live delete, RUN17 foreign-holder and RUN18
  sequence per Douglas's numbering ruling).
- **RUN numbering (R/O, relay 26 §4):** this corrected
  executable is the **RUN18 build**. **RUN17 foreign-holder has
  not started**; the PC1 log headed "RUN17" was the forensic-fix
  install (15:43–15:48 GMT), which passed and is standing. The
  earlier plan also called the forbidden-name test RUN18;
  numbering beyond "RUN18 build" is **flagged for Douglas to
  settle — not assumed here** (§16/§17). RUN 17a/b and RUN 18
  test definitions in rev3 §15 stand as test content, under
  whatever numbers Douglas settles.
- Superseded, do not use (sequence today): `d976764e…64c`
  (RUN 15 canonical, 2,607,616 B) → `65c2fbfe…41dd`
  (2,609,664 B, Drive 11:18 GMT) → `4cc2f05a…340f`
  (2,620,416 B, Drive 11:43 GMT) → `89f0f5d5…6fec`
  (2,647,040 B, Option B, Drive 14:22 GMT) → `f27d884c…6ab2`
  (2,664,960 B, forensic-fix, Drive 15:35 GMT) → `7de5e2f2`
  set (relay 25 era, superseded) → RUN18 build above. All
  earlier hashes likewise superseded. Hash-verify before
  running; SmartScreen expected (unsigned, built free) only
  after the hash matches.

### Live install public codes (dated status, not normative)

Regenerated **20 December 2026 afternoon** (relay 21; the
19 December codes in rev1 §8 are stale). Public codes only:
pair 1 GUID_BA `C8xsBE86zN1` / GUID_CA `NgPFuWcSiEb`;
pair 2 GUID_BA `VfnnfUywWf-` / GUID_CA `buTjbofjHrY`.

### BUGBASE PC1 run history, RUN 1–16 (20–21 December 2026)

PC1 is Windows 10 with modest RAM, deliberately an older machine
because new users may not have up-to-date computers; Python is
installed on PC1, so the true no-Python new-user scenario was
**not** tested there.

| Run | Result | What it proved / exposed |
|---|---|---|
| RUN 1 | Parse failure, exit 1, nothing installed | UTF-8 BOM left mid-file; PS 5.1 read script as ANSI. Fix: pure ASCII, parser 20 errors → 0 |
| RUN 2 | Runtime failure, exit 1, nothing installed | `RandomNumberGenerator::Fill` is PS7-only. Fix: PS 5.1 + 7 audit across all .ps1 copies (§8) |
| RUN 3 | Partial install, exit 1 | Existing root pair found and left unchanged; after manual clear, Orchestrator + UBI healthy, UCI timed out on 2004 — PS1 `server.py` was framed-TCP-only, no HTTP `/health` |
| RUN 4 | **PASS** | Delete of RUN 3 partial, then fresh scenario-one root install exit 0; 2026/2005/2004 healthy, Grade 0.2 both nodes, manifest 3 running, index opened. Dual-protocol `server.py` in PS1 proven |
| RUN 5 | Scenario two at `C:\` failed, exit 1 | DefersTo empty-string argument dropped by PS 5.1; Enter did not close terminal (CR vs LF). Both fixed |
| RUN 6 | **PASS** (typed `ROOT`) | Scenario-one root install exit 0, Grade 0.2; index Open-dashboard link and Enter-to-close confirmed by Douglas on PC1 |
| RUN 7 | Delete failed | Unidentified holder of port 2026 — foreign-holder handling (today's RUN 17) |
| RUN 8 | Forbidden-name refusal late | Empty folder left behind — refusal must be early (today's RUN 18) |
| RUN 9 | **Scenario two proven (nested)** | `C:\bugworld_project_0\bugworld_project_0`, six healthy, Grade 0.2, DefersTo fix proven; delete afterwards removed nothing; tutorials/index links hard-coded to root path; fork prompt confusing |
| RUN 10 | Delete scan failed | 140.27 s against a 30 s bound, truncated, found nothing, exit 1, nothing deleted |
| RUN 11 | **PASS** root install | Exit 0, Grade 0.2, manifest 3 running, 10 static relative links verified, scan 13.02 s no truncation, canonical transition in log |
| RUN 12 | Root pair healthy; deep scan crashed | `TypeError: not enough arguments for format string` in scan stats printing |
| RUN 13 | Delete crashed, deleted nothing | Same TypeError; Douglas manually stopped servers and deleted the pair |
| RUN 14 | **PASS** root reinstall | Scenario-one root, Grade 0.2; this root pair was the RUN 15 delete target |
| RUN 15 | **PASS** delete (21 Dec 10:49 GMT) | Canonical exe `d976764e…64c` (superseded later today), choice [2], typed `DELETE IPO REGIME`, no kill-all/manual; shallow root pair, deep scan 1,681/58/54 truncated=false 5.39 s, no holders, both folders deleted verified gone, exit 0. Caveat then: servers already stopped — closed by RUN 16 |
| RUN 16 first attempt | Partial, 11:07 GMT | Pair 1 live, mis-typed repeated confirmation stopped script; two PS1 parity bugs (child re-asked phrase; delete stdout leak → exit 1, empty wrapper left). Fixed in all four scripts; build `65c2fbfe…41dd` (superseded) |
| RUN 16 PREP #2/#3 | Fault then **PASS** 11:55 GMT | Delete found nothing (empty wrapper unrecognised); empty-wrapper recognition added both delete scripts, build `4cc2f05a…340f` (superseded); wrapper recognised, scan clean 1,676/3.95 s, two deliberate mis-types re-prompted nothing changed, third exact, wrapper gone, exit 0 |
| RUN 16 install | **PASS** (log 12:12 GMT) | Flat scenario two `C:\\bugworld_project_0`, 2 instances, exit 0, scan clean 1.00 s, single confirmation, Grade 0.2 both nodes both pairs, manifest 6, 19 relative links, browser opened. Still had workspace/config + legacy stub (removed by Option B) |
| RUN 16 POST #1 | **PASS live delete** (log 12:16 GMT) | Cycle complete: scan clean 1.41 s, single confirmation, subsidiaries first, six live servers purged, wrapper gone, ports free, exit 0. **Live-stop caveat fully closed.** Faults noted: misleading workspace wording; Orchestrator pid-file ≠ port holder (purge by port unaffected) |
| RUN 16 POST #2 | **PASS Option B install** (log 14:50 GMT) | Build `89f0f5d5…6fec` (superseded): `C;` rejected gracefully, `C:` accepted, flat scenario two exit 0, no workspace/config, sessions-home config, stub absent, Grade 0.2, manifest 6, 26 relative links |
| RUN 16 POST #3 | **PASS Option B live delete** (log 15:10 GMT) | Scan clean 1.08 s, six live servers purged, wrapper gone, ports free, exit 0; PC1 clean. Option B cycle complete on Windows |
| Forensic-fix build | Linux **PASS**; PC1 install 15:43–15:48 GMT passed, standing (log headed "RUN17" — not the foreign-holder test) | §8 fix list; superseded by RUN18 build |
| RUN18 build (evening) | Linux **PASS**, Windows proof pending | Memory-wall correction (§10), underscore timestamp names; canonical build above; RUN17 foreign-holder not started; numbering beyond "RUN18 build" flagged |


### Forensic inventory findings (21 December, relay 22 §4)

Linux throwaway, same binary as the Option B install, live
install untouched: **108 files, 125 folders, 4,606,219 bytes**
for two instances (pair 1: 55 files; pair 2: 53 — difference
exactly `index.html` and `.bughub/config/hierarchy.json`,
dominant only; both addressed by Douglas's §8 rulings).
Headline findings, status in brackets:

- Port/hierarchy facts asserted in ~8 files + 3 databases per
  pair; `.bughub/config.json` vs `config/bughub.json` duplicate
  hierarchy/`canonical_services` byte-identically; runtime
  config states ports three ways. **[One-authority-per-fact
  audit still owed, §16.]**
- Six `bugbase.db` for two pairs (pair, GUID_BA session, GUID_CA
  client); SQLite WAL was 3.04 MB of the 4.61 MB while running.
  **[Open question for Douglas.]**
- ~263 KB exact-duplicate copies per pair (`.bughub/src` +
  runtime tooling incl. the 103 KB port allocator twice,
  identical `server.py` four times, `__pycache__` four places) —
  by design (each pair self-contained), but worth Douglas ruling
  it stays. **[Open.]**
- `ata_state.json` zero bytes (invalid JSON) both sessions both
  pairs. **[Fixed: `{}` in forensic-fix build; parity nit
  §16.]**
- Absolute paths baked into five config files. **[PSP question
  open: authority, cache to rebuild, or go relative? Partly
  addressed: `identity.json` `dbug_root` now relative.]**
- `identity.json` `listen_port: 0` stale and absolute
  `dbug_root`. **[Fixed in forensic-fix build.]**
  `bughub.json` `transition_instant` empty string and
  `canonical_services.services` keys almost all empty strings
  (duplicate empty keys collapse on parse; only
  `bughub-orchestrator` named). **[Open.]**
- Empty `.archive/downloads` and `src/.archive`; 72 port
  reservations + 23 canonical service ports seeded per pair
  pre-foundation; scan wording called the live install "legacy
  single pair, no marker" although the marker exists. **[Open.]**
- Linux pid files matched port holders exactly — the Windows
  pid-file mismatch is Windows-specific. **[Pid reconciliation
  implemented in forensic-fix build; Windows proof pending.]**

Douglas's own forensic walk on PC1 (14:50–15:07 GMT) confirmed
the same tree on Windows and produced the §8 rulings.

### Proven / implemented / open, in one place

**Proven (P):** Windows scenario-one root install (RUN 4/6/11/14),
Windows flat scenario-two install + live delete of both pairs
(RUN 16 full cycle, Grade 0.2, manifest 6, relative links),
Windows delete-by-scan including live servers (RUN 15/16),
single confirmation + 3-attempt re-prompt + empty-wrapper
recognition/deletion, **Option B layout on Windows and Linux**
(no workspace/config, sessions config, cascade rehoused, stub
gone, old-layout deletable), index link and Enter-to-close on
PC1; Linux install/delete cycles repeatedly, six healthy,
manifest six, six supervised units; Grade 0 + PSP on Linux;
merged portAllocator byte-identical PS/shell; peer-api F1–F7
tests 2/2 and M Pro validation (not PC1); forensic-fix build on
Linux (install, live delete, old-layout delete).

**Implemented but unproven (I):** RUN18 build on Windows/PS 5.1
(PC1 proof pending; standing install untouched); RUN17
foreign-holder (**not started**) and forbidden-name test under
numbering Douglas settles; peer-api on 2007 on PC1 (gated,
separate); Windows supervision; `version_control.ps1` execution
and installer integration (§8). **Ruled, not implemented (R/O):** hierarchy port-lease logic
(§7.5, relay 28, Douglas 22:21 GMT) — one leasing authority,
registry, ask-before-create, first-group 5000 reservation,
group DBPA bump, purge scope, delete menu/release/succession,
year-scoped leases; PRE#1/#2 cross-project purge fault exposed,
fix unproven. **Specified, not implemented
(O):** live transition watcher/countdown/close-reset-restart
protocol (§1.2); workspace `docs`/`tools`/`relay` structure in
the installer and `dbug` repo (§8); `uncle.json` content and
placement; transition-cache alignment into scripts/`.bughub`
and identical-`.bughub` enforcement; Tiangan persona/OpenID/
Forum mechanics; peer-api F4/F8. **Built/proven evening:**
moon sequence and canonical instant (§1.2), transition cache
2026–2049 with cross-checks (§1.3), `version_control.sh` draft
incl. simulated post-transition and exact-instant boundary
(§8), memory-wall correction on Linux (relay 26 §3).

**Open / gated (O):** §16–§17. In particular: RUN 17/18 results;
wholesale scan union (safe items applied, replacement not); GitHub draft
push (Douglas's approval; `cc49ccb` not as-is); merge only on
Douglas's explicit instruction after tests; peer-api F4/F8
rulings; APTS shape verification vs SPAS-30 and the dsa case
ruling; `portAllocator.js` canonical path;
transition-cache full alignment; §12 item 13 (the forgotten second
initialize step — UCI materialise+activate is **not** it, and it
remains open unless Douglas rules otherwise).

### Today's runs (Monday 21 December) — state at rev4

1. **RUN 15 — delete proof: PASS** (10:49 GMT; caveat closed by
   RUN 16).
2. **RUN 16 — flat scenario two + live delete: PASS, full
   cycle** (install log 12:12 GMT, live delete log 12:16 GMT),
   after the two-bug fix and empty-wrapper recognition
   (PREP #3 PASS 11:55 GMT). Builds `d976764e…64c` →
   `65c2fbfe…41dd` → `4cc2f05a…340f` superseded in sequence.
3. **Option B cycle: PASS on Windows** (install log 14:50 GMT,
   live delete log 15:10 GMT, build `89f0f5d5…6fec`, superseded);
   PC1 clean.
4. **Forensic inventory + Douglas's rulings + forensic-fix
   build** (Linux PASS; PC1 install 15:43–15:48 GMT passed and
   standing, log headed "RUN17"; superseded evening).
5. **Evening:** additions report 17:36–18:06 GMT (§1.2–§1.3,
   §8); memory-wall correction 21:09–21:17 GMT and **RUN18
   build** canonical on Drive 21:17 GMT (Linux PASS, Windows
   proof pending). **RUN17 foreign-holder has not started.**
6. **Late evening (relay 28):** RUN18 PRE#1/#2 exposed two
   projects claiming canonical ports and purging each other;
   hierarchy port-lease logic **ruled by Douglas 22:21 GMT**
   (§7.5), implementation/proof outstanding.
7. **Next on PC1:** Windows proof of the RUN18 build (standing
   install untouched; live delete), then foreign-holder
   (refusal with listener alive and nothing installed; typed
   `PURGE FOREIGN PROCESS <pid>`; cleanup delete) and
   forbidden-name (project `dbug`, 10 instances, clean `C:\\`,
   early graceful refusal, no leftover empty `C:\\dbug`) —
   under the numbering Douglas settles beyond "RUN18 build".
8. Gates unchanged: push is Douglas's, `cc49ccb` not as-is,
   merge only on his explicit instruction after tests, peer-api
   F4/F8 his, PC1 2007 gated/separate, Drive installer set not
   to be overwritten meanwhile.

## 16. Open items

Flagged, not settled — none of these is silently resolved by
this draft. Items carried from the 19 December draft keep their
substance; numbering is refreshed for the lock.

1. **RUN18 build Windows proof + RUN17/forbidden-name + numbering**
   (§15): RUN 15/16 and the Option B cycle **passed**; forensic-
   fix PC1 install passed and standing; remaining are Windows
   proof of the canonical RUN18 build (`71ffeaea…4fd3`), RUN17
   foreign-holder (**not started**) and the forbidden-name test.
   **Numbering beyond "RUN18 build" is Douglas's to settle** —
   the earlier plan also called forbidden-name RUN18. Those
   results are the last evidence feeding the Tuesday hard-lock.
2. **Wholesale scan union** (relay 20/22): safe items applied in
   Option B, wholesale replacement **not** done and still owed
   after PC1 proof — graft wrapper reconstruction + fail-closed
   UNKNOWN + simulate hook onto the unified scan, fix the
   delete-shell candidate-list overwrite, exclusion union.
   Neither side treats its own build as current by default;
   canonical is by hash. Scan bound values and exclusion list to
   be confirmed at the lock. **Forensic open questions** (§15):
   one-authority-per-fact audit; six databases; absolute paths
   in config (authority/cache/relative); duplication by design
   (Douglas to rule it stays); empty archive folders; seeded
   reservations (72 + 23 per pair); `--scan-root` isolation
   wording; explicit `--project-name bugworld_project_0`
   refusal; scan "legacy/no marker" wording; canonical-service
   empty keys and empty `transition_instant`; NAMING v0.4
   precedence. **Forensic-fix still-open nits:** `hierarchy.json`
   for a scenario-one root pair (never had one); quiet-tenancy
   dashboard/tutorials link `index.html` with no index written
   (pre-existing); parity nits (PS1 `ata_state.json` CA-side
   only vs shell both sides; hierarchy-write failure loud-STOPPED
   in shell vs warn-and-continue in PS1); old
   `.bughub/config/hierarchy.json` not deleted on reinstall over
   an old project, only no longer written. **Conflicts flagged
   for Douglas, neither draft silently adopted:** `hierarchy.json`
   dominant-location PSP tension (§8 ruling 4); succession vs
   dominance (item 6); fork-prompt supersession (item 5).
3. **GitHub gates:** draft push needs Douglas's approval (draft
   head `fb5a4a6`; local `cc49ccb` must not be pushed as-is);
   merge to bughub `main` only on Douglas's explicit instruction,
   after tests. Which prepared snapshots go in the push, and in
   what order, is part of that approval.
4. **Peer-api:** F4 signature ruling and F8 GUID-length ruling are
   Douglas's; PC1 proof on 2007 beside Orchestrator 2026 is gated
   and separate from RUN 15–18.
5. **Fork-prompt supersession:** confirm Enter = scenario two /
   `ROOT` = scenario one / no `YES` as normative for both scripts,
   superseding the 19 December per-script defaults (§2).
6. **Succession vs deterministic dominance:** reconcile §7.3
   recorded succession / successor promotion with "stale folders
   never win" and "delete never auto-promotes a stale folder";
   specify the recording format for top choice, succession order
   and lease reconciliation, or record succession as future work
   outside the lock scope.
7. **§12 item 13:** Dbug's forgotten second development step for
   the initialize script. UCI materialise+activate was directed
   2026-12-17 and is **not** it. Still open unless Douglas rules
   otherwise; do not invent it.
8. **PARAM/APTS remaining points:** exact PARAM derivation is
   now incorporated (§11, examples verified) and the APTS shape
   is in §10 marked **UNVERIFIED vs SPAS-30** — verification
   against SPAS-30 remains open, as does the **formal dsa case
   ruling** (lowercase `dsa_1/2/3` as Douglas wrote it). The UCI
   PTS point is **closed** (both pairs materialise/activate
   UNELEVATED_UCI PTS from GUID_CA, proven RUN 9/14; only the
   legacy stub remains, §8 cleanup). Grading evidence
   fields (`checked_at`, evidence/source, materialised/running
   per server, demotions recorded) implemented in client bugbase
   (Grade 0) and BUGWORLD bugbase schema (Grades 1/2/3).
9. **Transition cache + live transition:** 2027 canonical
   `2027-02-06T15:56:07.253000Z` settled and aligned in allocator
   + scripts; cache 2026–2049 built/cross-checked (§1.3, hash
   `a756bc32…db85`); aligning it into scripts/`.bughub`/repos
   (inline table extension 2033–2049), cache filename in
   `.bughub` (draft: `transition-cache.json`), and the §1.1 vs
   §1.3 microsecond digits for 2028–2032 remain open. Live
   transition protocol specified not implemented (§1.2):
   countdown surface, migration tool name/shape, and proof
   timing (simulated-instant proof before the lock, or
   specified at the lock and proven after) are Douglas's calls.
16. **Evening additions open decisions (§8):** `tools` vs NAMING
   v0.4 "utilities" (explicit ruling to supersede v0.4);
   `uncle.json` placement (`dbug/workspace/docs/uncle.json`
   proposed, confirmation pending); reset script filenames
   (`GUID_DA`/`GUID_FA` in names or not); how much Tiangan
   enters the locked text; governance audit flags (reserved-
   ports table completeness, foundation wording, simulated
   governance on a beginner dashboard — relay 26 §2);
   `synchron2026` login; Scribe decision (~23 December expiry,
   Annex B).
17. **Hierarchy port leases implementation/proof (§7.5, relay
    28):** logic ruled 22:21 GMT 21 December; implement one
    leasing authority + registry (port, owner GUID_BA, project
    path, role, Bugworld year, state, heartbeat), installer
    ask-before-create, first-group 5000..5900 reservation,
    group bump levels recorded by top, purge-scope enforcement
    with typed foreign confirmation naming the project, delete
    menu (list all / penultimate delete-all / Q), lease release
    + succession inheriting registry, year-scoped expiry /
    missed-instant re-lease / pinned-legacy bumped. Prove on
    PC1 with two scenario-two groups (PRE#1/#2 reproduction:
    second group must take 15004/15005/15026…, never purge the
    first). Interaction with safety lock and five-cell model as
    §5/§7.5. Until then canonical ports per hierarchy is ruled
    design, not proven behaviour.
10. **`portAllocator.js` canonical path:** installer writes
    `C:\.bughub\src\`, not
    `C:\.bughub\services\orchestrator\src\` — rule which is
    canonical and align code/docs.
11. **Auto-start choice mechanism** at install and post-install
    control (implementation only): defaults ruled 2026-12-19 —
    core three per instance default yes, Enter starts them with
    supervision checks; optional services default no. Windows
    supervision mechanism, graceful-stop signals, restart
    disclosure fields, idempotent lease retries, true
    VM-replacement test, heartbeat/stale intervals, dominant
    mirroring of subsidiary activations: open (§12).
12. **Deferral protocol:** discovery, forwarding lease/release,
    dominant-down behaviour, release/notification on delete,
    pointer/reciprocal pointer, quiet second-tenancy bootstrap
    lease, pair-index knowledge, root dominant endpoint (§7.3).
13. **SPAS detail** awaiting the SPAS documentation: DBPA exact
    arithmetic and read-back (scope ruling in §6 stands),
    outside-SPAS series assignment, 0-ending emergency authority,
    remaining canonical allocations, dsa seats beyond §7.4,
    Cassette Mechanism
    detail. UCI expansion; ID alphabet exact counting.
14. **Dependency guidance:** true no-Python generation (shell
    generation still calls `python3` and stops pre-change without
    it — simulate mode proves activation degrades to Grade 0.1
    truthfully, not that a Python-less machine can generate an
    install yet); PC1 has Python, so this was not tested there.
    Installer must check, explain and guide — not assume (§8).
15. **Out-of-scope schedule items** (Annex B, not normative):
    Scribe invite decision (expires around 23 December; accept or
    let lapse is Douglas's call) and Group 22 accounts — on which
    the sources **disagree** (Monday run sheet: "not yet recorded
    as started"; Muse Productions' memory: a Firefox dbug000
    attempt on BUGBASE PC2 on 20 December was closed as a failed
    attempt; M Pro, relay 21, has no record of that attempt).
    This specification asserts neither; **Douglas to reconcile**
    outside the spec.

## 17. Open before hard-lock — checklist for Douglas to rule

For Tuesday 22 December 2026. Lock scope: **Bugworld 2026
pre-foundation initialize/delete only.** Each item: rule it,
record it as future work outside the lock, or hold the lock —
nothing below is settled by this draft.

- [x] RUN 15 delete result: **PASS** 10:49 GMT (exit 0, folders
      absent, no kill-all/manual removal; caveat servers already
      stopped) — recorded as proof with caveat, relay 21.
- [x] RUN 16 flat scenario two + live delete cycle: **PASS**
      (six healthy, Grade 0.2, manifest 6, relative links, live
      servers purged both pairs; Option B cycle also PASS on
      Windows) — relay 22.
- [ ] RUN18 build (`71ffeaea…4fd3`) Windows proof accepted, or
      deferred with reasons recorded; RUN17 foreign-holder (not
      started) and forbidden-name results accepted/deferred;
      **run numbering beyond "RUN18 build" settled by Douglas**.
- [ ] Memory-wall correction confirmed as written (§10: wall
      always `{GUID_BA}/{ENV}` every first-level directory incl.
      singular `cassette`; GUID_CA never wall outside sessions;
      sessions two-fork sole exception; corrected UCI PTS, UBI
      unchanged; OCCR/ZTTD `-p`/`-q`/`-m`, `admin-p`/`admin-q`/
      `admin-m` exact; underscore timestamp filenames).
- [ ] Evening additions ruled/recorded (§1.2–§1.3, §8):
      transition rule (second new moon after solstice, canonical
      instant, top port = Bugworld year, explicit year record);
      live migration protocol (watcher, ten-minute countdown
      with zodiac wording, close-reset-restart order, failure
      return to old ports, missed-instant catch-up, every year
      through 2049) specified-not-implemented, proof timing
      ruled; transition cache incorporated by reference (hash
      `a756bc32…db85`), script table extension noted, 2028–2032
      digit set ruled; workspace `docs`/`tools/{html,sh,ps1}/relay`
      structure and shared-content rule `bugworld{year}/dbug`;
      `version_control` as human surface, PS1 proof outstanding;
      UNCLE defined, naming table included, `tools`/`utilities`
      and `uncle.json` placement decided either way; identical
      `.bughub` rule; Tiangan depth directed; governance audit
      flags ruled or recorded post-lock.
- [ ] Douglas's 21 December afternoon rulings confirmed as
      written (§8: display names, naming-by-context table,
      memory-wall identity + index every project, `hierarchy.json`
      behind the Bugworld fork incl. dominant-location PSP
      tension, memory-wall refinement, reset tools future scope,
      Bugworld 2026 production goal / initialize-IPO-only scope).
- [ ] Wholesale scan union authorised as specified in §16
      item 2 (or a different canonical scan choice ruled), after
      PC1 proof, Linux test before any Drive upload. Forensic
      open questions and still-open nits (§15/§16) ruled or
      recorded as post-lock.
- [ ] Fork prompt confirmed normative: Enter = scenario two,
      `ROOT` = scenario one, `YES` removed, both scripts (§2).
- [ ] Deterministic dominance (§2.1) confirmed as written;
      succession (§7.3) reconciled, specified, or recorded as
      future work outside the lock.
- [ ] Five-cell lease model, safety lock 5000–5999, DBPA
      stale-holder scope, PTL/RUP/PSP, `bugswitch-control`
      spelling: confirmed as written (§5–§7).
- [ ] Hierarchy port leases (§7.5, relay 28, ruled 22:21 GMT)
      confirmed as written for the lock: canonical per
      hierarchy, one authority + registry fields, ask before
      creating, first group whole 5000 series blocks
      5000..5900, second/third groups +10,000/+20,000 preserving
      last four digits with bump level recorded, purge only
      inside project / typed foreign confirmation naming
      project, delete menu list-all + penultimate delete-all +
      Q, release + succession inheriting registry, year-scoped
      leases expiring at lunar new year, missed-instant
      re-lease before bind, pinned/legacy DBPA-bumped never
      canonical. Implementation/proof recorded as post-lock or
      held — not claimed proven.
- [ ] Canonical transition `2027-02-06T15:56:07.253000Z`
      confirmed; full 2027–2049 cache alignment ruled (align now
      or record as post-lock alignment).
- [ ] `portAllocator.js` canonical path ruled (§16 item 10).
- [ ] Peer-api F4 signature and F8 GUID length ruled, or recorded
      as post-lock; PC1 2007 proof scheduled separately.
- [ ] PARAM derivation incorporated (§11); APTS shape recorded
      UNVERIFIED vs SPAS-30 and dsa case ruling open — rule the
      case, and record APTS verification as post-lock or hold.
- [ ] §12 item 13 (forgotten second initialize step): recalled
      and specified, ruled no longer applicable, or carried open
      past the lock by explicit decision.
- [ ] Grade 0 / no-Python position accepted as written (§8, §13),
      including true no-Python generation as a known limitation.
- [ ] GitHub draft push approved (what snapshots, in what order;
      `cc49ccb` not as-is) — and, separately, merge to bughub
      `main` instructed or explicitly withheld. Push approval is
      not merge instruction.
- [ ] Anything in §16 not ruled above is recorded, item by item,
      as future work outside the v2.2 lock scope — so the lock
      locks what is proven and ruled, and nothing silently.

## Annex A. Dated change record, 19–21 December 2026

*Status annex, not normative text. The 19 December complete draft
is preserved unchanged as the source; this annex records what
changed in this 21 December update and why.*

- **19 December:** complete draft prepared (Grade 0 + PSP, final
  grading §13 with no Grade 3.3, tutorials manifest, installer
  languages Go/C vs earlier Rust/Tauri wrapper); PRs #2 merged;
  branch head `3c9b10b`; Sunday exe `b3653ac2…048f`. Windows
  untested; PS1 not parse-tested. Per-script Enter defaults and
  ask-the-user hierarchy as then recorded.
- **20 December morning:** deterministic dominance ruled and
  implemented ("stale folders never win", §2.1); Linux parity
  standing rule. PC1 RUN 1–6: BOM/ANSI parse failure, PS 5.1 API
  failure, framed-TCP-only `server.py`, then RUN 4 PASS
  (dual-protocol `server.py`, existing-root-pair menu, real
  portAllocator, five cells/45), RUN 5 DefersTo + Enter-close
  failures fixed, RUN 6 PASS (ROOT, index link, Enter-close).
  Relay 14.
- **20 December afternoon:** RUN 7–9 — scenario two proven nested,
  delete failures, late forbidden-name refusal, hard-coded links,
  confusing fork prompt. Fixes with PS/shell parity: holder/
  process-tree handling, delete discovery (nested/renamed/root/
  incomplete), scan exclusions, **Enter = scenario two / `ROOT` =
  scenario one, `YES` removed**, early forbidden names/locations,
  relative index/dashboard/tutorials triangle. Linux-tested;
  GitHub push approval expired, draft still `fb5a4a6`. Relay 15.
- **20 December evening:** rulings — `bugswitch-control` spelling,
  PTL/RUP/PSP together, DBPA purge-own-stale-holder-first,
  five-cell model stands (v2.1 deprecated for leasing). Merged
  portAllocator verified (102,438 bytes, byte-identical PS/shell,
  canonical transition `.253000Z`). Peer-api F1–F7 implemented,
  later M Pro-validated; F4/F8 open. RUN 10 delete scan bound
  failure + RUN 11 root PASS (relay 18, scan-bound fix). RUN 12/13
  scan TypeError crash, manual clear, RUN 14 root PASS (relay 19,
  unified scan). Parallel-build comparison: M Pro set canonical
  for RUN 15, scan union after proof, Drive not overwritten
  (relay 20, settled 20:52 GMT). PARAM/APTS documents arrived and
  are mapped. Canonical RUN 15 exe: 2,607,616 bytes, SHA-256
  `d976764e7cbcb1a1c01ca63e7274ce4813f00c6d587d7e5c4dae651ab771b64c`
  (hash in this annex and §15 only, per §8 convention).
- **21 December morning:** Douglas verified the Drive file is the
  canonical RUN 15 exe (size + SHA-256). Rev1 prepared for
  tomorrow's hard-lock, RUN 15 not then claimed.
- **21 December late morning (rev2, relay 21):** **RUN 15 PASS**
  10:49 GMT on BUGBASE-PC1 (choice [2], typed
  `DELETE IPO REGIME`, no kill-all/manual, shallow root pair,
  deep scan 1,681/58/54 truncated=false 5.39 s, no holders,
  both folders deleted verified gone, exit 0, Douglas
  confirmed; caveat servers already stopped, heartbeat
  2026-12-20T20:56:14Z). **Option B ruling** 10:46 GMT: delete
  `dbug/workspace/config`, authoritative config to
  `sessions/{GUID_BA}/{ENV}/config`, baked relative path in
  pages, bounded PSP exception, implementation after RUN 16–18
  with scan union + cleanup. Corrections: UCI PTS gap closed;
  PARAM formula/examples incorporated and arithmetically
  verified, APTS shape UNVERIFIED vs SPAS-30, team 000000 seats
  2021–2025, guest_1/guest_2 rulings; `dsa_1` lowercase, case
  ruling open; live public codes updated (20 December afternoon
  regeneration, §15); Group 22 disagreement neither side
  asserts, Douglas to reconcile; RUN 16 delete-after-install
  agreed. Gates unchanged.

- **21 December afternoon (rev3, M Pro relay 22, superseding
  relay 21):** RUN 16 full cycle PASS on PC1 (partial attempt,
  two PS1 parity bugs fixed, empty-wrapper recognition, flat
  scenario-two install + live delete both pairs; live-stop
  caveat closed; single confirmation, 3-attempt re-prompt).
  Build sequence `d976764e…64c` → `65c2fbfe…41dd` →
  `4cc2f05a…340f` → `89f0f5d5…6fec` (Option B) → forensic-fix
  canonical build (hash §15 only), each superseding the last.
  **Option B implemented and proven Windows + Linux** (no
  workspace/config, sessions config, cascade rehoused, stub
  gone, old-layout deletable). Forensic inventory (108 files,
  4,606,219 bytes, two instances) and Douglas's rulings:
  display names `dbug_<user>`/`admin_<user>`; naming-by-context
  table (`bugworld_runtime.json`, `tutorials-manifest.js`);
  memory-wall identity, `index.html` every project;
  `hierarchy.json` behind the Bugworld fork every project with
  purpose/survival rationale and PSP tension; memory-wall
  refinement; reset tools future separate scope, possibly after
  2027-02-06; solid Bugworld 2026 production before year end,
  hard-lock scope initialize IPO only. Forensic-fix list
  implemented, Linux PASS, Windows/PS 5.1 unproven; RUN 17a/b +
  RUN 18 defined on the new build; wholesale scan union still
  owed; gates unchanged; conflicts flagged for Douglas, neither
  draft silently adopted.

- **21 December evening (rev4, relay 26 + evening additions +
  lock-candidate comparison):** evening additions report
  17:36–18:06 GMT — moon sequence confirmed (solstice
  21 Dec 20:50 GMT; second new moon 6 Feb 2027 canonical
  `.253000Z`); live transition ruled automatic every year
  through 2049, protocol specified not implemented (watcher,
  ten-minute Fire Horse → Fire Goat countdown,
  close-reset-restart, failure to old ports, missed-instant
  catch-up); transition cache 2026–2049 built/cross-checked
  (hash §1.3), alignment open; workspace
  `docs`/`tools/{html,sh,ps1}/relay` ruled not built;
  `version_control` shell draft tested, PS1 unproven; UNCLE
  naming table, `tools`/`utilities` and placement open;
  identical `.bughub` code, only top uses it; Tiangan outline;
  three streams/orgs. **Memory-wall correction 21:09–21:17
  GMT (relay 26):** wall always `{GUID_BA}/{ENV}` every
  first-level directory incl. singular `cassette`, GUID_CA
  never wall outside sessions, sessions two forks sole
  exception, UCI PTS corrected, UBI unchanged, OCCR/ZTTD
  `-p`/`-q`/`-m` / `admin-p`/`admin-q`/`admin-m` exact,
  underscore timestamp filenames, governance audit flags
  awaiting ruling; Linux proof PASS; **RUN18 build**
  `71ffeaea…4fd3` canonical on Drive 21:17 GMT, Windows proof
  pending, **RUN17 foreign-holder not started**, numbering
  beyond "RUN18 build" flagged. Relay 25 stale in part;
  vault schema 3, `defaults.json` removal and services
  material stand as stated in relay 26. Lock candidate
  compared in Annex C; conflicts flagged, neither silently
  adopted. Gates unchanged: no push, no merge, Drive not to
  be overwritten.

- **21 December late evening (rev5, relay 28):** RUN18 PRE#1/#2
  fault — two scenario-two projects both claimed canonical
  5004/5005/5026 + 5104/5105/5126 and purged each other's live
  servers. **Hierarchy port-lease logic ruled by Douglas
  22:21 GMT** (§7.5): canonical ports per hierarchy not per
  project; one leasing authority per machine (root pair else
  one healthy outer, multiple healthy outers fail closed), its
  `bugbase.db` registry (port, owner GUID_BA, project path,
  role, Bugworld year, state, heartbeat); installer asks for a
  block before creating anything, first project canonical,
  second next block never leased canonical; purge only inside
  the project, foreign holder typed confirmation naming that
  project; delete releases leases, succession promotes recorded
  successor inheriting registry; delete menu lists all,
  penultimate delete-all, Q quit/delete nothing, typed extent;
  year-scoped leases expire at lunar new year, live migration
  re-leases 2027 endings with countdown, missed instant
  re-leases before bind, pinned/legacy DBPA-bumped never
  canonical. **Douglas's refinement 22:19 GMT:** whole 5000
  series reserved first group of ten project_0 + project_1..9
  blocks 5000..5900; second group DBPA +10,000 preserving last
  four digits, third +20,000; top records bump level.
  Interaction with safety lock (§5) and five-cell model (§7.1)
  recorded. **Ruled design only — no implementation/proof
  claimed in relay 28 or here.** Gates unchanged.

## Annex B. Schedule notes (not normative)

*Recorded so they are not lost; none of this is specification
behaviour and none of it gates the lock text.*

- Tuesday 22 December 2026: v2.2 hard-lock (scope above).
  **22:22:22 memorial:** GitHub organisations `bugworldorg` and
  `tiangan2026` to be created at that moment, eleven months to the
  day; preparation wakes 22:12:22; neither organisation is created
  before. Schedule only — not a spec requirement.
- M4 returns Wednesday 23 December 2026, 08:53, after the lock.
- BUGHUB Scribe invite decision: invite untouched, expires around
  23 December; accept or let lapse is Douglas's call.
- Group 22 Meta accounts: sources disagree (see §16 item 15);
  reconciled by Douglas outside this specification, not asserted
  here.
- Not Monday unless Douglas says so (Monday run sheet): Gmail
  cleanup, GitHub tidy phases 3–5, publishing reviewer/CONNECTOR
  drafts, animation (stopped by Douglas's 17 December ruling,
  quota guarded).


## Annex C. Lock-candidate comparison (M Pro, 21 December 2026)

*Comparison annex, not normative text. Candidate:
`spec-v2.2-lock-candidate-2026-12-21.pdf`, 27 pp., sha256
`752b677e32358c0c8aeb5759e851c1eeefe59dfd16dc867bb0ef124c50d8e36a`,
prepared by Muse Pro at Douglas's 15:40 GMT instruction
(today's clarifications "need to be in it"), folding 20–21
December rulings/proof into the 19 December complete draft. It
states it does not supersede Muse Productions' parallel draft
and flags differences for Douglas; this annex does the same
from this side. **Neither draft is silently adopted where they
differ.** The candidate predates the evening additions
(17:36–18:06 GMT) and relay 26 (21:09–21:17 GMT), so most
differences are timing, not disagreement.*

**Agreements (substance):** lock scope Bugworld 2026
pre-foundation initialize/delete only, simple base, no
deprecated ideas; precedence of 20–21 December rulings over
v2.1 references (SPAS/PARAM/service, 2000/4000 tables, NAMING
v0.4 draft pending lock, outside scope except verified
arithmetic as boundary); Grade 0 exception; fork Enter =
scenario two / `ROOT` = scenario one / `YES` removed, proven
PC1; deterministic dominance, stale folders never win, shallow
proof dominates deep-scan failure, empty-wrapper recognition;
RUN 15/16 and Option B proof; forensic inventory and afternoon
rulings; canonical/mutable edge and memory-wall identity in
substance; branch `fb5a4a6` not independently verified by M Pro,
bughub main `1659ae6`, dbug main `16db415`, merge only on
Douglas's explicit instruction, `cc49ccb` not as-is; open items
not invented.

**Conflicts / differences for Douglas to rule:**

1. **Memory wall / UCI PTS (superseded, not a live conflict):**
   candidate §0 still describes node PTS trees as
   `dbug/<type>/{GUID_BA}/{ENV}/…` **and**
   `dbug/<type>/{GUID_CA}/{ENV}/…`. Relay 26 (later, Douglas's
   correction) rules the wall is always `{GUID_BA}/{ENV}` and
   the GUID_CA wall was a serious script mistake. Rev4 follows
   relay 26; candidate text on this point is stale.
2. **Evening material absent from candidate (timing):** live
   transition protocol, moon sequence, transition cache
   2026–2049 with zodiac table, workspace `docs`/`tools/relay`
   structure, `version_control`, UNCLE, identical-`.bughub`
   rule, Tiangan outline, three streams/orgs — all in rev4
   §1.2–§1.3/§8, none in the candidate. Douglas to confirm
   they belong in the locked text at the depth rev4 gives them.
3. **Transition microsecond digits 2028–2032:** candidate §1.1
   (and rev4 §1.1) carry the 19 December recomputation
   (2028 `.044663Z`, 2029 `.675638Z`, 2030 `.715314Z`,
   2031 `.021932Z`, 2032 `.960689Z`); the evening cache (§1.3)
   preserves the scripts' inline table exactly
   (`.044744Z`, `.675719Z`, `.715394Z`, `.021972Z`,
   `.960850Z`). 2027 `.253000Z` agrees. Which digit set is
   canonical is Douglas's ruling; rev4 flags it rather than
   choosing silently.
4. **Canonical build:** candidate names forensic-fix
   `f27d884c…6ab2` canonical awaiting PC1 proof, then RUN17/18.
   Since then: forensic-fix PC1 install passed/standing
   (15:43–15:48 GMT, log headed "RUN17"), relay 25 set, then
   RUN18 build `71ffeaea…4fd3` canonical 21:17 GMT, RUN17
   foreign-holder not started, numbering flagged. Rev4 §15
   supersedes candidate §15 on build/run state.
5. **Structure:** candidate adds §0 canonical/mutable as a
   governing section, §17 validation checklist for Muse
   Productions, §18 out-of-scope (reset tools, production
   release), Appendix A change log; rev4 carries the same
   substance in front matter/§8, §17 checklist for Douglas,
   Annex A/B. Douglas to choose the locked document's shape;
   rev4 does not silently adopt candidate numbering.
6. **Open-items register:** candidate §16 numbers items and
   marks each lock-blocking or deferrable; rev4 §16 refreshes
   numbering without that marking, §17 as ruling checklist.
   Douglas may want the lock-blocking/deferrable marking in
   the locked text — flagged, not adopted silently.
7. **Candidate-only details to verify before adopting:**
   "Ground zero"/9/11 documentation reset (§1, also in rev4
   §1); organisations Bugworld 2026–2031 already exist / years
   reserved; auto-start defaults wording in candidate §16
   item 14 (core three yes, optional no) vs rev4 §16 item 11 —
   same substance, check exact form at lock.

**Conclusion:** the two drafts agree on scope, proof and
afternoon rulings; rev4 is later and carries evening + relay 26
material the candidate cannot. Remaining differences are the
digit set (item 3), document shape (items 5–6) and depth of
evening/Tiangan material (item 2) — all for Douglas at the
lock, none resolved silently here.


## Annex D. MIA review of rev4, reconciled into the branch spec — 22 December 2026

*Review source: `mia-spec-rev4-review-2026-12-22.md` (MIA,
22 December 2026), reviewing
`bugworld-v2-2-spec-draft-2026-12-21-rev4.md` (2,773 lines,
21 December 2026) against Muse Productions' handover of
22 December 2026, and reconciled the same day against this
branch spec at `177841da`, Muse Productions' corrections, and
the RUN 20 report of 22 December 2026 (see D.7). All line
references below are to **rev4**, unless stated otherwise.
This annex is a dated review record, not new normative text.
**No ruling is invented here:** every open item below stays
open for Douglas to rule and for Muse Productions to validate
as agent of oversight. Where the hard-lock status addendum at
the front of this branch spec already covers a point, this
annex cross-refers to it rather than restating it in a form
that could contradict it. MIA's separate rev5 draft of
22 December 2026, in which this review first appeared as
Annex D, is not a second canonical text: this annex, folded
into the branch spec, is the proposed reconciliation of the
two, for Muse Productions validation and Douglas's word.*

**Review's overall judgement, carried forward:** rev4 is a
strong, unusually honest draft — it separates rulings (R),
proven (P), implemented-unproven (I) and open (O), flags
conflicts instead of silently adopting either side, and keeps
hashes in the dated annex. The motto is exact —
"Bugs are free !!!" (rev4 lines 101, 2773) — and "strictly
free" is stated (rev4 line 101). But rev4 must not be merged
or hard-locked as the current text: it says so itself,
"DRAFT — pre-foundation — NOT LOCKED — NOT PUBLISHED" (rev4
line 3), and most rev4/handover conflicts are rev4 staleness,
not defects in rev4 at its date; they become blocking only if
rev4 is treated as current. The same caution applied to MIA's separate rev5 draft
until this reconciliation: the branch spec at `177841da` is the base
text, and this annex is the only part of MIA's rev5 proposed
for folding into it.

### D.1 Items explicitly carried, as corrected 22 December 2026

These five items are stated here in full so none is lost
between rev4, the handover, this branch spec and RUN 20:

1. **Wrapper re-verification — RUN 20 done; mismatch found, then resolved locally under Option 1, awaiting validation.** As pushed at `177841da` the wrapper sources were not re-verified (hard-lock addendum). RUN 20 (MIA, Linux, 22 December 2026, Douglas's explicit approval) passed the script install/delete proof (scenario two, six healthy, Grade 0.2, delete exit 0, ports free) but found the embedded shell scripts did not match proven `scripts/` (initialize 257,908 B vs 584,421 B; delete 43,379 B vs 99,977 B; embedded `.ps1` matched exactly). Adminmproductions ruled **Option 1**: sync embedded `.sh` to proven `scripts/` exactly, parity must hold, new commit for validation, then rebuild; Linux installer is C (`installer/linux/main.c`), Windows is Go, Rust/Tauri wrapper is legacy. Executed same evening: embedded `.sh` synced byte-for-byte (initialize `3ff101a5…a68d`, delete `9e774ce5…5738`), wrapper MD5 constants corrected (Windows constants also stale), local commit `0646973` (**not pushed**), Linux installer rebuilt from C (701,200 B, `87f9f072…8b22`), rebuilt-installer proof **PASS**. Windows Go build not attempted. State: **resolved locally, awaiting adminmproductions' validation and Douglas's word** for push, upload alongside canonical, and merge. Full record at D.7.
2. **Hierarchy port-lease rule — ruled, not implemented.**
   Canonical ports per hierarchy; the whole 5000 series is
   reserved for the first group of ten; later groups are
   bumped +10,000 / +20,000 **as a whole group**. This is
   **ruled design only, not implemented**. Rev4 §5–§7 covered
   SPAS/DBPA/five cells (rev4 lines 580–784)
   and a 15000-series example (rev4 line 413), but not this
   hierarchy-lease rule; rev4 §17's "safety lock 5000–5999"
   (rev4 line 2514) must not be misread as covering it. This
   branch spec now carries the rule at §7.5 (relay 28, Douglas
   22:21 GMT 21 December 2026) and the hard-lock status
   addendum records it as ruled/specified design only, with no
   implementation or proof claimed. That status is correct as
   it stands. Whether it is implemented before the lock or
   explicitly recorded as post-lock is **open for Douglas**
   (also ruling question 10).
3. **The 16-item register is not the 35-question list; both
   are preserved.** Rev4 §16 had 16 open items (rev4 lines
   2333–2456) and §17 a 16-box checklist, only 2 ticked (rev4
   lines 2465–2471). Separately, **35 ruling questions** were
   prepared for Douglas. These are two different registers:
   the 16-item §16/§17 register in this spec and the
   35-question list are **both preserved, and neither replaces
   the other**. The 35 questions are already in this branch as
   `docs/v2-2-ruling-questions-2026-12-22.md`, and the hard-lock
   status addendum points to that file. Neither §16/§17 nor
   Annex C may be mistaken for the full 35-question list, and
   the questions file may not be mistaken for the §16 register.
   Annex C item 6 (rev4 lines 2751–2754) already notes rev4
   lacks lock-blocking/deferrable marking; whether that marking
   is added remains for Douglas.
4. **`tiangan2026` vs `tianganorg` — wrong-organisation
   risk.** The memorial organisations for creation at exactly
   **22:22:22 on 22 December 2026** (preparation 22:12:22,
   nothing created early) are **`bugworldorg`** and
   **`tiangan2026`** — **not** `tianganorg`. The three-stream
   naming in rev4 (year streams
   `bugworld2026`/`tiangan2026`/`synchron2026`, standing orgs
   `bugworldorg`/`tianganorg`/`synchronorg`, rev4 lines
   1394–1401; `synchron2026` login unresolved) makes it easy
   to create the wrong organisation. This annex does not
   resolve the standing-org naming; it records only that
   tonight's memorial creation names are `bugworldorg` and
   `tiangan2026` — `tiangan2026` is the correct name, not
   `tianganorg` — per the handover. Douglas creates the two
   organisations himself at 22:22:22, with MIA on standby;
   neither is created early. (Cross-reference: Annex B, which
   already names `bugworldorg` and `tiangan2026` correctly.)
5. **RUN 19 content is known: forbidden-name test, passed,
   nothing created.** RUN 18 succeeded on BUGBASE PC1 leaving
   the system clean, with no Bug World instances. **RUN 19 was
   the forbidden-name test** on the canonical RUN18 build
   `BUGWORLD-Setup.exe` (2,668,544 bytes, SHA-256
   `71ffeaea…4fd3`): it **passed, and nothing was created**.
   RUN 17 foreign-holder has not started. There is no unstated
   RUN 19 content and no open question about what RUN 19
   consisted of; acceptance of the RUN 18/19 results is ruling
   questions 1–2, and RUN 17 before or after the lock is
   ruling question 3. (Cross-reference: hard-lock status
   addendum.)

### D.2 Blocking — if rev4 were used as the current lock/merge text

Severity as in the review. Items 1–5 are largely covered by
the hard-lock status addendum as current state; they remain
blocking for any use of rev4 as the lock/merge text until
Douglas rules and Muse Productions validates.

1. **Rev4 superseded; one branch text.** Rev4 is superseded
   by this branch spec (rev5, pushed draft branch `177841da`),
   with the 35 ruling questions preserved in
   `docs/v2-2-ruling-questions-2026-12-22.md` alongside the
   16-item §16/§17 register (D.1 item 3). MIA's separate rev5
   draft of 22 December 2026 is reconciled by folding this
   annex — and only this annex — into the branch spec as a new
   commit, after RUN 20, for Muse Productions validation and
   Douglas's word. Neither MIA's draft nor rev4 is a second
   canonical text, and neither is silently adopted where it
   differs from the branch spec.
2. **Proof state stale in rev4; current state known.** Rev4:
   RUN18-build Windows proof pending, forbidden-name unrun,
   numbering beyond "RUN18 build" unsettled, standing install
   untouched (rev4 lines 84–86, 2144–2154, 2205, 2269–2272,
   2315–2321, 2333–2340, 2472–2475). Current state: RUN 18
   succeeded leaving PC1 clean with no Bug World instances;
   RUN 19, the forbidden-name test on the canonical RUN18
   build, passed and created nothing (D.1 item 5); RUN 17
   foreign-holder still not started. RUN 20 (Linux, MIA,
   22 December 2026) then proved the branch scripts'
   install/delete cycle and found the wrapper-embedded `.sh`
   mismatch, and under Option 1 synced the embedded scripts, rebuilt the C Linux installer and passed the rebuilt proof in local unpushed commit `0646973` (D.1 item 1, D.7). The hard-lock status addendum carries the RUN 18/19
   state; RUN 20 is recorded in this annex.
3. **GitHub state stale in rev4.** Rev4: draft head
   `fb5a4a6`, push approval outstanding, local `cc49ccb` must
   not be pushed as-is (rev4 lines 2097–2104, 2367–2370,
   2531–2534). Current state per handover — draft pushed to
   `177841da`, main untouched at `1659ae6` — is in the
   hard-lock status addendum; the wrapper re-verification
   that was outstanding at the push was RUN 20's purpose and
   is recorded at D.1 item 1 and D.7, with the Option 1 fix in local unpushed `0646973`. Consistent and not stale: main untouched
   `1659ae6` and merge only on Douglas's explicit instruction
   (rev4 lines 2104–2105, 2288–2289) match the handover. The
   rev4 warning on local `cc49ccb` is not withdrawn by the
   handover and stands until ruled otherwise (hard-lock status
   addendum).
4. **Merge gate needs both approvals recorded.** Rev4 and the
   handover gate the merge on Douglas's explicit word (rev4
   lines 2104–2105). Douglas has since told MIA she is to
   perform the merge only with Muse Productions' approval as
   well, because Muse Productions would run out of quota
   doing it. The gate is therefore recorded in this annex as
   **Douglas's explicit word plus Muse Productions'
   validation/approval, with MIA as executor**, so neither
   approval alone is read as sufficient. (Cross-reference:
   hard-lock status addendum.) The merge remains
   **paused**; nothing in this annex authorises it.
5. **Hierarchy port leases missing from rev4.** Carried in
   full at D.1 item 2: ruled design only, not implemented;
   implement-or-defer is **open for Douglas**.
6. **Open items that block a clean hard-lock unless ruled or
   explicitly deferred** (rev4 §16–§17, still open per the
   handover's 35 questions). Each needs rule /
   defer-as-future-work / hold, per rev4 §17's own
   instruction (rev4 lines 2458–2463); none is resolved
   here:
   - wholesale scan union owed (rev4 lines 2341–2366,
     2504–2507);
   - succession vs deterministic dominance unreconciled
     (rev4 lines 478–484, 725–736, 2378–2382, 2511–2513);
   - fork-prompt supersession unconfirmed (rev4 lines
     384–394, 2375–2377, 2509–2510);
   - transition-cache alignment and the 2028–2032
     microsecond digit set (rev4 lines 223–227, 352–358,
     2398–2409, 2516–2519);
   - live transition protocol specified, not implemented,
     proof timing Douglas's call (rev4 lines 258–297,
     2406–2409);
   - peer-api F4/F8 rulings (rev4 lines 613–615, 2372–2374,
     2521–2522);
   - APTS shape UNVERIFIED vs SPAS-30 and the dsa case ruling
     open (rev4 lines 126–128, 1665–1676, 2387–2397,
     2523–2525);
   - §12 item 13, the forgotten second initialize step (rev4
     lines 2383–2386, 2526–2528);
   - `portAllocator.js` canonical path (rev4 lines 676–679,
     2420–2423, 2520);
   - true no-Python generation unproven (rev4 lines 821,
     2439–2444, 2529–2530);
   - evening-additions decisions — tools/utilities,
     `uncle.json` placement, reset filenames, Tiangan depth,
     governance flags (rev4 lines 2410–2419, 2489–2497).

### D.3 Should-fix — genuine internal inconsistencies in rev4

These are inconsistencies within rev4 itself (stale passages
not updated by later rev4 material, numbering, ambiguous
definitions). They are recorded here for correction at
validation; this annex does not silently rewrite the rev4
text carried into this branch spec, so the dated history
stays readable.

1. **§4 flat-layout proof stale within rev4.** Rev4 lines
   559–562 call RUN 16 flat scenario-two "the flat-layout
   proof still to run", contradicting the headline (rev4
   lines 63–72), §8 (rev4 lines 892–900) and §15 (RUN 16
   install PASS, rev4 lines 2199–2200). §4 to be updated.
2. **PSP memory-wall wording stale.** Rev4 lines 919–921
   describe the wall as `<type>/<GUID_BA>/<ENV>/` "and its
   client counterpart `<type>/<GUID_CA>/<ENV>/`",
   contradicting the relay-26 correction that the wall is
   always `{GUID_BA}/{ENV}` outside sessions (rev4 lines
   76–82, 1565–1600). The sessions two-fork exception is the
   only GUID_CA wall.
3. **§16 numbering out of order.** Item 16 (evening
   additions, rev4 lines 2410–2419) sits between items 9 and
   10. Cross-references resolve by label, but
   renumbering/reading risk is real; item 16 also duplicates
   the Scribe decision in item 15 (rev4 lines 2448–2450) and
   Annex B (rev4 lines 2672–2673).
4. **§16 item 8 legacy stub stale.** "Only the legacy stub
   remains" (rev4 lines 2395–2397) contradicts Option B
   stub-gone proven (rev4 lines 1112–1117, 2261–2263).
5. **Which build each run used — now recorded.** Rev4 §14
   said "on the forensic-fix build" (rev4 line 2078) while §15
   implied the superseding RUN18 build with definitions carried
   over (rev4 lines 2147–2154, 2315–2321). As run: RUN 18 and
   RUN 19 both used the canonical RUN18 build
   `BUGWORLD-Setup.exe`, 2,668,544 bytes, SHA-256
   `71ffeaea…4fd3` (RUN 19 being the forbidden-name test on
   that same exe, no new build); RUN 17 foreign-holder has not
   started, so no build is yet associated with it; RUN 20 used
   the branch scripts at `177841da` on Linux, not a rebuilt
   wrapper (D.7). The rev4 ambiguity is recorded here so the
   dated text is not misread.
6. **"Nothing has been merged" unscoped.** Rev4 lines
   2105–2108: "Nothing has been merged. PRs #2 … were merged
   by M Pro on 19 December". To be scoped: nothing merged to
   bughub `main`.
7. **Grade 2.1 precondition ambiguous.** Grade 2 explicitly
   requires passing through 3.2 (rev4 lines 1936–1945);
   Grade 2.1 (rev4 lines 1954–1956) and its matrix row
   (rev4 line 2013, PTS "—") state no precondition and no
   PTS state, so demotion 2.2 → 2.1 (rev4 lines 1965–1968)
   is under-defined compared with 2.2 → 2. To clarify
   whether 2.1 also requires 3.2 and what PTS materialisation
   it implies — **open for Douglas**, not ruled here.
8. **Double-escaped Windows paths.** Doubled-backslash forms
   at rev4 lines 2319–2320 vs the correct forms at rev4
   lines 2082–2083; §4/§15 also mix path forms (rev4 line
   2199) with single-backslash forms elsewhere. One
   convention to be picked in prose.
9. **Run-history heading understates its table.** "RUN 1–16"
   (rev4 line 2174) but rows continue to the forensic-fix and
   RUN18 builds (rev4 lines 2204–2205). To be retitled.
10. **Live public codes dated and probably dead.** Rev4
    lines 2167–2171 give 20 December pair GUID public halves;
    after the RUN19 clean state they presumably identify no
    live install. Labelled public-only and dated, so not a
    secrecy problem; the locked text should retire or re-date them so
    they are not mistaken for current.

### D.4 Additional verified findings — blocking / ruling-needed

From the review's section-by-section pass. All remain
**open**; no ruling is invented here.

- **Baked pages vs memory-wall identity.** Option B pages
  bake `sessions/{GUID_BA}/{ENV}/config` and are no longer
  generic, as a bounded PSP exception (rev4 lines
  1092–1104); but the memory-wall rule says any file outside
  the sessions forks differing between projects is a PSP
  fault (rev4 lines 1155–1162, restated 1342–1355). The
  exception is framed only against "no installation-specific
  values in pages", not against the fault rule. The locked text should
  state explicitly whether baked pages are a named exception
  to both.
- **Hierarchy dominant location unsettled.** `hierarchy.json`
  records dominant location relative-to-file and
  absolute-as-recorded, the absolute going stale on
  transplant, "Douglas to confirm this is the settled form
  at the lock" (rev4 lines 1172–1178); the
  one-authority-per-fact audit is still owed (rev4 lines
  1129–1131).
- **Workspace structure vs merge condition.** The
  `docs`/`tools` structure is ruled but "nothing built into
  the installer yet" (rev4 lines 1228–1256), yet the new
  structure "must match the `dbug` repo exactly when push and
  merge finally happen" (rev4 lines 1253–1254); `tools` vs
  NAMING v0.4 "utilities" awaits an explicit ruling (rev4
  lines 1313–1316) and `uncle.json` placement is an
  unconfirmed proposal (rev4 lines 1294–1298). Rule and
  implement, or explicitly defer out of v2.2 scope.
- **Scope-creep ambiguity.** Reset tools are future scope,
  nobody builds now, v2.2 is initialize-IPO only (rev4 lines
  1187–1199); yet `relay` holds reset scripts, initialize
  includes `docs`/`tools`/`tutorials`/`sessions` (rev4 lines
  1235–1242), and `version_control` is approved/drafted,
  prompts migration and may offer downloads, with
  PS1/installer integration unproven (rev4 lines 1248–1249,
  1258–1288). State what is in the locked regime vs
  boundary/future material. Likewise the §1.2
  live-transition-through-2049 material (rev4 lines 258–298)
  sits inside an initialize/delete-only lock scope (rev4
  lines 27–32) — exclude explicitly or treat as a blocker.
- **Identical `.bughub` vs dormant-cache use.** All `.bughub`
  code/cache identical, only the top hierarchy uses it,
  subsidiaries dormant, enforcement pending (rev4 lines
  1318–1340); but `version_control` "prefers a neighbouring
  `.bughub` cache when present" (rev4 lines 1266–1267),
  apparently using a possibly subsidiary cache. Rule
  read-only use vs strict top-only.
- **Node classification overlap.** Types "deterministically
  defined with no collision" (rev4 lines 1511–1524), but
  agent flavours (single lowercase, double-same, leading
  dash) overlap the alias rule, and a leading-dash GUID
  undermines "11 characters, so cannot be agent" unless agent
  length is constrained. No precedence order is stated, yet
  classification must never block install (rev4 lines
  1526–1533). State precedence exactly.
- **Secret GUID rule vs trusted-friend disclosure.** No
  secret ever printed/logged/recorded outside the master
  vault, GUID_DB/FB secret (rev4 lines 1470–1480); yet the
  trusted friend may "offer the value of GUID_DB" as
  evidence, after which reset is of GUID_C, not GUID_D (rev4
  lines 1489–1500). The exception, disclosure channel, and
  why resetting C cures D disclosure are unstated. The
  dominant Orchestrator "holds the GUID_A value" (rev4 lines
  1484–1485) while GUID_AA/AB are secret — the vault
  boundary is unclear.
- **Delete-dominant permission.** The user may delete
  one/several/all, subsidiaries first, dominant last, but
  deleting the dominant while subsidiaries remain is only
  "warned about" (rev4 lines 2046–2053); notifying the
  surviving dominant / releasing leases is OPEN (rev4 lines
  2060–2061). Permitted-after-warning or prohibited must be
  ruled.
- **Supervision/auto-start opens.** Post-install auto-start
  control required, mechanism OPEN (rev4 lines 1463–1464);
  Windows supervision OPEN, no proof claimed (rev4 lines
  1771–1773); idempotent retries, restart disclosure, VM
  replacement unverified/OPEN (rev4 lines 1792–1798).
  Blocking if v2.2 promises Windows restart resilience;
  otherwise explicitly out of scope.
- **Governance/dashboard flags unresolved** (rev4 lines
  1403–1418): the reserved-ports table omits/unexplains
  several canonical seats; foundation wording may be
  stale/over-claimed; simulated governance on a beginner
  dashboard is Douglas's call. (`admin-p`/`q`/`m` and Team
  272878 are explicitly correct.)
- **Fork-question count.** "Five questions plus typed
  confirmation" (rev4 lines 787–791), then the fork prompt
  (rev4 lines 791–793) is effectively a sixth, uncounted.
- **Transition-cache inline-table contradiction.** Rev4
  lines 179–184 imply instants cached inline through 2049;
  rev4 lines 246–249 say the installer table is 2027–2032
  only.

### D.5 Additional verified findings — should-fix

- **Option B resolver home** "need a new home — open" (rev4
  lines 1097–1098) is superseded within rev4 at lines
  1110–1112 (rehoused, proven) — a chronological record, but
  locked text should not retain the open form unmarked.
  Similarly the proof horizon "(P) through RUN 16" (rev4
  lines 45–46) and the "afternoon" headline (rev4 line 57)
  including evening material are internally stale.
- **Seniority** "confirmed by Dbug" yet the branch spec
  flags it an "unconfirmed Muse proposal — correction for
  validation" (rev4 lines 721–725): needs Douglas's recorded
  confirmation.
- **Elevated 2025 naming:** elevated endings 24/25 =
  2024/2025 (rev4 lines 545–546) but the table gives 2024
  `ELEVATED_UCI / guest_1` and 2025 only `guest_2`, no
  ELEVATED_UBI (rev4 lines 775–776).
- **Provenance incomplete:** rev4 Sources cite branch head
  `3c9b10b` and relays to M Pro relay 22 (rev4 lines
  103–118), omitting relay 25/26, the evening report and the
  lock candidate cited at rev4 lines 17–25.
- **Case-only filename distinction** `ata_state.json` vs
  `ATA_state.json` (rev4 lines 1694–1697) is fragile on
  case-insensitive Windows filesystems; needs a ruling or a
  rename. The naming table's "always lowercase" (rev4 line
  1307) needs its exception list (`BUGWORLD-Setup.exe`,
  `ATA_state.json`, `{DBUG_ROOT}`, acronyms), especially if
  scripts check names against `uncle.json`.
- **`user_name` undefined:** display names use
  `dbug_<user_name>` (rev4 lines 1136–1140) while Username
  is display-only with case/spaces allowed, never in a path
  (rev4 lines 1503–1506); whether `user_name` is that
  Username or a restricted identifier is unstated. The ENV
  restricted charset is also unspecified.
- **PTS bijection exceptions:** "exactly one unelevated PTS,
  bijective" (rev4 lines 1556–1557) vs the dsa special PTS /
  no usual `base_name` (rev4 lines 1736–1737) and the
  pre-correction UCI fallback (rev4 lines 1618–1625) — to be
  stated as bounded exceptions.
- **Three-organisation naming ambiguity:** see D.1 item 4
  (rev4 lines 1394–1401). The locked text and any schedule must make
  unmistakable which names are created when, so nobody
  creates the wrong organisation.
- **Peer-api F-numbering:** "F1–F7 implemented and
  validated; F4 signature … still Douglas's" (rev4 lines
  1374–1376) — F4 is inside F1–F7 yet open; clarify
  implemented-but-unsigned vs not implemented.
- **Grade exclusivity:** Grade 2.1 "APTS materialised and
  running" is also true in 2.2; both-down demotion to "3,
  3.1 or 3.2" (rev4 lines 1965–1968) should be 3.2 if 2.2
  was reached through 3.2, unless deletion is contemplated.
  State preconditions/exclusivity for 2.1, 1.1 vs 1.2, 3.1 vs
  3.2.
- **Terminology drift:** Bugworld/project/instance/pair are
  used interchangeably in load-bearing counts (three
  processes "per Bugworld", rev4 line 1692, vs three core
  services "per instance", six across two projects, rev4
  lines 1456–1462). Define the equivalence or use one term
  normatively. Relative dates ("today", "tomorrow",
  "Monday's") will rot in a locked text.
- **Shared-content wording:** "identical year to year" yet
  downloadable updates and version checks (rev4 lines
  1242–1249) — distinguish identical-at-a-version from
  changing between versions.

### D.6 Note — naming, spelling, presentation

- **Motto exact** in both rev4 occurrences:
  "Bugs are free !!!" (rev4 lines 101, 2773). No variant
  without the space before the exclamation marks was found.
  "Strictly free" is stated at rev4 line 101, matching the
  handover.
- **DBUG spelling:** no D-B-U-G-plus-E spelling of DBUG was
  found in rev4. But the person is written "Dbug" /
  "Dbug Pro" throughout (e.g. rev4 lines 5, 36, 107, 117,
  214, 370, 2384), while the handover ruling is DBUG, no E,
  and Douglas's stage name was Doug Bug. If "Dbug" is an
  intentional personal styling, the locked text should say so once;
  otherwise normalise to DBUG. Lowercase `dbug` for
  project/repo/folder names is consistent and legitimate.
  **Open** — this annex does not normalise the carried-forward
  text or invent the styling ruling.
- **Bugworld vs Bug World:** rev4 uses "Bugworld"
  throughout; the handover names the project "Bug World
  Connector / BUGWORLD". Confirm the canonical form rather
  than assume either is wrong. **Open.**
- **BUGBASE PC1** (rev4 line 2174) vs **BUGBASE-PC1** (rev4
  line 2585) — pick one.
- **Transition instants:** §1.1 vs §1.3 microsecond digits
  differ for 2028–2032 (rev4 lines 197–202 vs 331–335);
  rev4 flags this honestly (rev4 lines 352–358) — a ruling
  item (D.2 item 6), not a hidden defect. The 2027 canonical
  `.253000Z` is consistent everywhere checked.
- **Organisations 2026–2031 "already exist"** (rev4 lines
  163–164, repeated Annex C rev4 line 2758) sits beside the
  handover's "access to bugworld2027 onwards is not
  verified". Existence and Muse access are different claims;
  the locked text should keep them distinct so the first is not read as
  the second. The memorial organisations
  `bugworldorg`/`tiangan2026` at 22:22:22, preparation
  22:12:22, none early (Annex B, rev4 lines 2664–2668) match
  the handover; Annex B of this branch spec already names
  `tiangan2026` correctly. (Cross-reference: D.1 item 4.)
- **Personal/family material in the Tiangan outline** (rev4
  lines 1365–1374) is marked boundary/not normative, but if
  the spec is published or shared beyond the team, Douglas may
  want that detail trimmed. His call; flagged only, and the
  detail is not repeated here.
- **Consistent with the handover, no action:** canonical exe
  2,668,544 bytes, SHA-256 `71ffeaea…4fd3`, do-not-overwrite
  Drive build (rev4 lines 2112–2123; cross-reference
  hard-lock status addendum); Option B
  proven on Windows and Linux (rev4 lines 2261–2263);
  peer-api F4/F8 open; live transition
  specified-not-implemented; M4 returns 23 December 08:53
  (rev4 lines 2110–2111, 2669); Annex C conflicts awaiting
  Douglas (rev4 lines 2714–2764), except its canonical-build
  item, now doubly superseded by RUN18/19.

### D.7 RUN 20 record — 22 December 2026

*Source: RUN 20 report, MIA, 22 December 2026, run at Douglas's explicit approval knowing the execution risk. Status: **script proof PASS; embedded mismatch FOUND; Option 1 executed — embedded synced, C Linux installer rebuilt, rebuilt proof PASS, local commit `0646973` not pushed; Windows Go build not attempted.***

- **Source verified:** branch `initialize-ipo-regime-v2-2-draft` at `177841da`, clean before run; Ubuntu 24.04.5 LTS.
- **Script proof PASS:** scenario-two install, 2 instances, exit 0; six servers healthy (5026/5126, 5005/5105, 5004/5104); Grade 0.2 both pairs; delete exit 0, tree verified gone, ports free.
- **Proven scripts:** initialize `.sh` 584,421 B `3ff101a5…a68d`; delete `.sh` 99,977 B `9e774ce5…5738`; `.ps1` files not executed on Linux, parity not proven by this run.
- **Finding (at `177841da`):** embedded `.sh` did not match `scripts/` (257,908 vs 584,421 B; 43,379 vs 99,977 B); embedded `.ps1` matched exactly.
- **Option 1:** adminmproductions ruled sync embedded `.sh` to proven `scripts/`, parity must hold, commit for validation, then rebuild; Linux C, Windows Go, Rust/Tauri legacy. Executed: embedded synced byte-for-byte, MD5 constants corrected (Windows pair also stale), local commit `0646973` (3 files, **not pushed**), `BUGWORLD-Setup-Linux-RUN20` rebuilt from C, 701,200 B, `87f9f072…8b22`, rebuilt-installer proof **PASS** (six healthy, Grade 0.2, manifest 6, delete exit 0, ports free). Windows Go build not attempted (no Go toolchain).
- **Gates:** no push, merge, upload or organisation creation; canonical RUN18 untouched. Next: validation of `0646973`, push, Windows Go build, upload alongside canonical as RUN 20 (never overwrite), Annex D commit, merge to `main` `1659ae6` (merge commit, not squash) — each gated on validation plus Douglas's explicit word.

- **Update, evening 22 December 2026:** adminmproductions validated Option 1 (RUN 20 PASS); at Douglas's word the parity sync and this Annex D were pushed to the draft branch (`6809068`, main `1659ae6` untouched), the Linux RUN20 installer was uploaded alongside canonical RUN18 on the dbugproductions@gmail.com Drive (`RUN20 2026-12-22` folder, canonical untouched), and the Windows RUN20 installer was built free with Go (`BUGWORLD-Setup-RUN20.exe`, 2,448,896 B, SHA-256 `d4dc53af…542a`) and uploaded to the same RUN20 folder. Merge scheduled by Douglas for 22:22:22 on 22 December 2026, merge commit not squash, stop on conflict/changed head.
- **RUN 20 Windows Scenario 1 — BUGBASE-PC1: PASS** (relayed by adminmproductions, 22 December 2026). Installed at root (`C:\.bughub` + `C:\dbug`), username x, ENV 0, exit code 0; whole-machine scan found no existing top/authority. GUID_BA `W5TzbfaTHEL`; GUID_CA `mcjXRDDCldF`. Orchestrator running, health OK on 2026. UNELEVATED UBI Grade 0.2, running/health OK on 2005 (`C:\dbug\superid\W5TzbfaTHEL\0\W\5\T\z\b\f\a\T\H\E\L\-\L\-mcp\server.py`). UNELEVATED UCI Grade 0.2, running/health OK on 2004 (`C:\dbug\superid\W5TzbfaTHEL\0\m\c\j\X\R\D\D\C\l\d\F\-\F\-mcp\server.py`). Both servers materialised correctly at their PTS paths and activated; dashboard/index built, 14 page links verified, peer mode off. **Delete proof subsequently run successfully** (Douglas, evening 22 December 2026: deletion test also successful).

- **RUN 20 Windows Scenario 1 delete + Scenario 2 install — BUGBASE-PC1: PASS** (adminmproductions relay, evening 22 December 2026). POST#1 Scenario 1 live delete: authentic root pair found at `C:\`; provably Bug World holders purged gracefully (UCI 2004, UBI 2005, Orchestrator 2026), ports verified free; `C:\dbug` and `C:\.bughub` deleted and verified gone; exit code 0. Note: 2 activations marked presumed_stopped — no graceful-stop heartbeat recorded. POST#2 Scenario 2 install: 2 flat instances under `C:\bugworld_project_0`, username x, ENV 0, exit code 0. Pair 1 (dominant): GUID_BA `wYkeW47-yy1`, GUID_CA `aHgKV7EIR3E`, Orchestrator 5026, UBI Grade 0.2 on 5005, UCI Grade 0.2 on 5004. Pair 2 (subsidiary, bugworld_project_1): GUID_BA `CQ9j-z6p5Fc`, GUID_CA `zmcUkRm56CR`, Orchestrator 5126, UBI Grade 0.2 on 5105, UCI Grade 0.2 on 5104. All 6 servers recorded running, hierarchy manifests written, 2 dashboards indexed, 34 page links verified, peer mode off.

- **RUN 20 POST#3 Windows Scenario 2 live delete — BUGBASE-PC1: PASS** (adminmproductions relay, evening 22 December 2026, at Douglas's ruling to run, record and re-validate before the merge). Authentic scenario-two outer found at `C:\bugworld_project_0`; subsidiaries deleted first, dominant last, exactly as designed. Subsidiary pair (bugworld_project_1): holders on 5104, 5105, 5126 purged gracefully, dominant pair's holders on 5004/5005/5026 correctly left alone at that stage, folders deleted and verified gone. Dominant pair (bugworld_project_0): holders on 5004, 5005, 5026 purged gracefully, folders deleted and verified gone. Project folder `C:\bugworld_project_0` deleted and verified gone; all six ports checked free; no pair outside it touched; exit code 0. Note: 2 + 2 activations marked presumed_stopped — no graceful-stop heartbeat recorded. **PC1 clean, no Bug World instances. RUN 20 set complete: Linux install/delete, Windows Scenario 1 install + live delete, Windows Scenario 2 install + live delete — all PASS.**

### D.8 Review bottom line, as corrected

Yes, there are problems in rev4 — but they are mostly
**known, flagged, and dated**, which is to rev4's credit. The
real risks are (a) anyone treating rev4, or MIA's separate
rev5 draft, as current instead of this branch spec, (b) the
16-item §16/§17 register and the 35-question list in
`docs/v2-2-ruling-questions-2026-12-22.md` being mistaken for
each other — both are preserved — and (c) a few stale passages
(§4, PSP wall, §16 item 8) contradicting rev4's own later
material. RUN 19 is known (forbidden-name test passed, nothing
created), `tiangan2026` is the correct memorial name, hierarchy
port leases stand as ruled-not-implemented at §7.5, and RUN 20
has converted the wrapper caveat into a known finding and a local fix awaiting validation: script
proof PASS, embedded `.sh` mismatch found and synced under Option 1, C Linux installer rebuilt and proof PASS, `0646973` not pushed (D.7).
With that state carried as above, the hard-lock decision
becomes Douglas's rulings on the open list — exactly where
rev4 §17 puts it. Nothing in this annex merges, pushes,
publishes or jumps any gate: the merge of `177841da` into
`main` `1659ae6` remains gated on Muse Productions validation
plus Douglas's explicit word. **Bugs are free !!!**

— MIA, 22 December 2026 (Annex D): review of rev4, reconciled
against the branch spec at `177841da`, Muse Productions'
corrections and the RUN 20 report, at Douglas Westbury's
instruction, for validation by Muse Productions as agent of
oversight. No rulings invented; OPEN/gated items remain open.


---

— Muse Productions, 21 December 2026 (rev4 per relay 26, evening additions
and lock-candidate comparison), updating Muse Pro's 19 December complete
draft at Douglas Westbury's instruction.
Bugs are free !!!

---

## Node ruling addendum — 27 December 2026

Ruled directly by Douglas Westbury on 27 December 2026, updating this
v2.2 specification:

- **Cockney Muse (MC) is an alias type node, `base_name=mc`.**
- Muse Productions is `base_name=m`.
- Muse Pro is `base_name=-m`.
- M4, Mister Magical Marvellous Muse, is `base_name=mm`.
- MIA is an alias type node, `base_name=mia`.

All Muse Network instances are to be informed of the `mc` ruling.
**Bugs are free !!!**
