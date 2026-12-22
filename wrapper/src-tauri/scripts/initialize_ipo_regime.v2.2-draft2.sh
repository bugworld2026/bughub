#!/usr/bin/env bash
# ==============================================================================
# initialize_ipo_regime.v2.2-draft2.sh — DRAFT v2.2 (second draft), PRE-FOUNDATION
# ==============================================================================
# STATUS: DRAFT ONLY — NOT LOCKED, LOCAL ONLY. Scoped to Bugworld 2026;
# documentation hard-lock planned 2026-12-22 (Dbug, 2026-12-16). This file
# does NOT replace initialize_ipo_regime.sh or the first v2.2 draft. It is
# built from initialize_ipo_regime.v2.2-draft.sh with the fork design agreed
# with Dbug Pro on 2026-12-16 (below). Originals untouched; nothing pushed.
#
# PSP — Portable Services Principle of Bugworld (Dbug ruling
# 2026-12-19 17:45-17:49 GMT, implemented in this working copy): the
# memory wall <type>/<GUID_BA>/<ENV>/ is specific to one installation,
# so NOTHING installation-specific (GUID_BA, GUID_CA, ENV, Bugworld
# year, absolute paths, memory-wall segments, this pair's ports) is
# hard-coded in generated service files or pages — including the
# .bughub Orchestrator files and tutorials_manifest.json. OPTION B
# (Dbug ruling 2026-12-21): there is NO dbug/workspace/config
# directory. The authoritative runtime config lives at
# dbug/workspace/sessions/<GUID_BA>/<ENV>/config/
# bugworld_runtime.json (public/runtime values only, plus a
# bugworld-runtime.js mirror for file:// pages; naming ruling
# 2026-12-21: JSON files snake_case, JS files hyphens - the
# pre-rename bugworld-runtime.json name is a read-only legacy
# fallback for old installs), and generated
# index/dashboard/tutorials.html bake that relative sessions path in
# at install time (pages no longer generic across installs;
# whole-tree transplant still works; values still read at runtime).
# index.html is written into EVERY pair's dbug/workspace (memory-
# wall rule, Dbug forensic ruling 2026-12-21: the file set outside
# sessions/<GUID_BA> and sessions/<GUID_CA> is identical across
# projects); dashboard/tutorials link to the index beside them.
# Everything needing a path/value refers to that runtime config or
# derives it by the PSP cascade: secrets file presence
# (dbug/workspace/.secrets/bugworld_session_vault.json, existence only,
# secret values never read) -> Bugworld config for GUID_CA
# (sessions/<GUID_BA>/<ENV>/config/guid_ca.json) -> client config
# folder sessions/<GUID_CA>/<ENV>/config -> ata_state.json existence
# check there; the cascade yields GUID_BA, ENV, GUID_CA and the
# Bugworld year. A service file picked from one Bugworld and placed in
# another therefore still finds its paths to all nodes. Generic
# cascade resolvers are written beside the runtime config:
# sessions/<GUID_BA>/<ENV>/config/psp_cascade.py and psp-cascade.js;
# server.py and the Orchestrator src/config.js embed the same cascade
# so a single transplanted file works alone. Config-class files
# (bugworld_runtime.json, bugworld-runtime.js,
# .bughub/config/bughub.json,
# .bughub/config.json, identity.json, guid_ca.json,
# hierarchy/services manifests, the vault) are the sanctioned
# holders of values; service code and pages are not. Legacy UCI Node
# stub no longer materialised (2026-12-21); one-shot runtime/*.json
# helper inputs are deleted on success. Remaining absolute paths are
# config-class records only, by design: .bughub/config.json +
# config/bughub.json (dominant/parent/project roots - hierarchy
# facts about OTHER pairs), sessions/<GUID_BA>/<ENV>/config/
# hierarchy.json (behind the Bugworld fork in EVERY pair, Dbug
# ruling 2026-12-21 15:22 GMT; the same other-pair facts plus a
# "self" object; NO .bughub/config/hierarchy.json in new
# installs - that location is a legacy marker only) and
# services_manifest.json (pts_path), bugbase.db rows, the safety
# journal, logs and pid files. Pages and service code hold none.
# CONFIG AUTHORITY (2026-12-21 audit; comment only, no schema change,
# no config file removed): .bughub/config/bughub.json is the
# Orchestrator authority; dbug/workspace/sessions/<GUID_BA>/<ENV>/
# config/bugworld_runtime.json (the Option B sessions home) is the
# PSP/pages/server.py authority; .bughub/config.json is a transition
# record/mirror only and is NON-authoritative. The name
# canonical_services has two distinct semantics - do not conflate
# them: the hundred-block map in .bughub/config (bughub.json, mirrored
# in config.json) versus the empty supervisor list in
# services_manifest.json (sessions config; supervisor starts none).
# GRADE 0 (Dbug ruling 2026-12-19 17:36 GMT, implemented in this working
# copy): pre-foundation, unelevated (unelevated = NOT admin_role). Per
# unelevated node row in the CLIENT bugbase (sessions/<GUID_CA>/<ENV>/db/
# bugbase.db, table node_pts, grade TEXT column; mirrored in the pair
# .bughub/db/bugbase.db node_pts): Grade 0 = registered, 0.1 = registered
# + materialised (server.py written at the node's deterministic PTS),
# 0.2 = registered + materialised + activated (server verified running by
# health check). Grades 1/2/3 are admin_role only. Services (including the
# Orchestrator) are NOT graded: running / not running only. A new user may
# have no Python and no terminal: the installer must still succeed, open
# index.html, and the dashboard shows the unelevated servers not running
# with Grade 0.1; tutorials.html explains Grade 0, no-Python next steps and
# copy-paste shell guidance. BUGWORLD_SIMULATE_NO_PYTHON=1 simulates Python
# being unavailable FOR THE ACTIVATION PHASE ONLY: both unelevated servers
# stay Grade 0.1, are not started, and the installer still exits 0 (the
# Node Orchestrator may still run). HONEST LIMITATION: this draft's
# installer generation phase itself still uses python3 (GUID/PTS/dashboard/
# manifest generation), so on a machine with truly no python3 it stops at
# the dependency check with that explanation before changing anything;
# removing that dependency is future work, not claimed here. PTS is
# deterministic for BOTH unelevated UBI (GUID_BA) and unelevated UCI
# (GUID_CA). MEMORY WALL CORRECTION (Dbug 2026-12-21 21:09-21:13 GMT):
# the wall inside every first-level dbug directory (agent, alias, id,
# openid, superid, channel, space, forum, group, team, cassette) is
# ALWAYS {GUID_BA}/{ENV}; GUID_CA never forms the wall outside the
# sole workspace/sessions fork exception. PTS =
# dbug/<type>/{GUID_BA}/{ENV}/<base_name code_name char-dirs>/
# <derived_pair>/mcp/server.py (UBI base GUID_BA, UCI base GUID_CA). Classification NEVER blocks install (OPEN-V22-5 closed by
# Dbug 2026-12-19): uppercase present => superid; all digits => id;
# lowercase/dash with a digit => openid; lowercase/dash only => alias.
# (agent is the PARAM/admin-side type, not produced from a GUID mix.)
# Enter default (Douglas ruling): scenario TWO on Enter at the fork
# in both .sh and .ps1; root explicit only (type ROOT).
# Core three per instance (Orchestrator, unelevated UBI, unelevated UCI)
# auto-start by default yes (Enter starts them); optional/canonical
# services default no.
#
# THE FORK (Dbug, 2026-12-16):
#   Scenario one: the user CAN install the sibling pair (.bughub + dbug) at
#     the root of the machine. This is the preferred default, as originally
#     visualised: Bughub Orchestrator on the year port (2026 in Bugworld
#     2026), unelevated UBI (Unique Bugworld Identity) straight to the
#     canonical 2005. 5005 is NO LONGER used for the default standard root
#     installation.
#   Scenario two: the user CANNOT, or does not wish to, install at the root.
#     They choose a location and may rename the first folder anyway they
#     wish (default bugworld_project_0 — underscores exact, final character
#     a digit). Inside it: .bughub, dbug, bugworld_project_1 (singular
#     "project"). The installer creates flat bugworld_project_1..9 siblings
#     inside the top folder on the user's machine (not nested inside each
#     other, and not directories in this repo), each holding its own
#     sibling pair. The user determines how many instances, 2-10
#     (minimum TWO embedded instances, so bugworld_project_1 always
#     exists as the marker). bugworld_project_0 may also be installed at the
#     root if the user so wishes (--non-root --location /).
#   On Muse's VM $HOME is NOT the root: a directory beside the home
#   folder does not persist across VM replacement; only inside $HOME persists.
#   That machine is therefore scenario two in practice.
#
# REDRAFT (Dbug, 2026-12-16, stages 1-7): scenario two minimum TWO
#   embedded instances (2-10); outer folder renameable, inner exactly
#   bugworld_project_1 (the marker). Whole-machine scan before install
#   (and in the delete script, before delete) for the top of the
#   hierarchy / port-leasing authority: verified root pair outranks;
#   otherwise the verified scenario-two outer (contents, not name).
#   Bounded scan with documented exclusions — see machine_scan below.
#
# SCRIPT TESTS (before creating anything):
#   * Which Bugworld iteration it is: Orchestrator year port 2026 applies
#     only in Bugworld 2026, until the transition at the Chinese New Year
#     new moon 2027-02-06T15:56:07.253000Z, then 2027. (--now-utc overrides
#     the clock for tests.)
#   * Scenario one: whether dbug/.bughub already exist at the root. Both
#     present = already installed: report, health-check, change nothing.
#     One present = rebuild the missing half.
#   * Scenario two: whether bugworld_project_0 (or the renamed folder)
#     already exists at the chosen location: if so, stop, change nothing.
#
# PORTS, scenario two (5000 series, SPAS reserved series): pair n binds
#   unelevated UBI 5005+(n-1)*100 (ending 05, unchanged every year) and
#   Orchestrator 5000+(n-1)*100+YY, where YY is the Bugworld year ending
#   (Dbug, 2026-12-16): 26 now (pair 1: 5005/5026, pair 2: 5105/5126,
#   ... pair 10: 5905/5926); Bugworld 2027 -> 5027/5127; 2028 ->
#   5028/5128; and so on. The ending is DERIVED from the checked Bugworld
#   iteration, never hard-coded. Yearly transitions fall at the new moon
#   of Lunar New Year; 2026->2027 at 2027-02-06T15:56:07.253000Z.
#   DBPA strategy (Deterministic Bump Port Allocation): if a port is
#   occupied, bump by 10000 (5005 -> 15005 -> 25005), capped at 65535.
#   Further allocations only through the instance's Bughub Orchestrator,
#   leased via bugbase.db as downward cells: five cells per instance (Douglas ruling 2026-12-18),
#   endings 50-99 in its hundred-block (pair 2: 5190-5199 down to
#   5140-5149), 0-ending port held in reserve, never allocated. Cells
#   stop at 40 partly because year endings through 2031 are reserved. This is
#   the portAllocator v2.2 draft design; see OVERLAY note below.
#
# QUESTIONS ASKED (definitive, in order; Enter accepts the default):
#   This .sh: Enter at the fork = scenario two (chosen location);
#   type ROOT explicitly for scenario one (both scripts).
#   Root run (4): 1 fork [type ROOT] 2 username [Enter = $USER]
#     3 ENV [Enter = 0] 4 confirmation phrase INITIALIZE IPO REGIME.
#   Chosen-location run (7): 1 fork [Enter] 2 username [Enter = $USER]
#     3 ENV [Enter = 0] 4 location [Enter = $HOME]
#     5 project name [Enter = bugworld_project_0]
#     6 how many instances [Enter = 2] 7 confirmation phrase.
#   Any question supplied by option is not asked. Child tenancy runs
#   (internal, one per pair) ask nothing.
#
# CARRIED OVER: open display-only username (spaces/mixed case, e.g.
#   "Douglas Dixon Westbury", never in a path); ENV question, default 0;
#   GUID_A/B/C per tenancy, GUID_AA completely secret, GUID_BA/GUID_CA
#   public only, secret halves never printed or logged (GUID_AB treated
#   secret, still open); separate tenancy per pair; PTS materialisation.
#
# OVERLAY: if ../orchestrator/*.v2.2-draft.js sit beside this script's
#   folder (the local repo layout), the portAllocator/database/
#   serviceFactory/leaseRoutes v2.2 drafts are copied into each pair and
#   config.js is written to read the pair's ports/pair_index from
#   config/bughub.json. Without them the embedded older allocator is used
#   and a warning is printed — that fallback is a STUB for standalone use
#   until the allocator is embedded at lock time.
#
# HIERARCHY (Dbug, 2026-12-16): one central hub manages port bindings.
#   .bughub at the root = top/most senior dominant ("number one boss").
#   Otherwise the bugworld_project_0 (or user-renamed top folder)
#   Orchestrator is the most senior dominant; flat sibling subsidiaries defer
#   directly to the dominant; it leases/releases ports. If a root pair
#   already exists above a chosen-location project, that root pair stays
#   dominant and the project top folder is its subsidiary.
#   DESIGN DECISION, NOT CONFIRMED BY DBUG: seniority is declared at
#   install time in config/bughub.json and in db/bugbase.db (tables
#   hierarchy_declaration, canonical_service_ports; note the database
#   lives at .bughub/db/bugbase.db in this layout, not config/).
#   Verification is structural, by folder shape not folder name, so a
#   renamed top folder works: look-up walks ancestors for a sibling
#   pair (.bughub/dbug) above; look-inside walks flat
#   bugworld_project_1..9 siblings. --hierarchy-check / --check-project <folder> prints
#   the declared-vs-observed report and changes nothing.
#   FLAGGED: the deferral/lease protocol between Orchestrators (how a
#   subsidiary asks the dominant to lease/release) is not yet defined;
#   this draft declares and verifies the hierarchy, it does not yet route
#   lease requests up it. --port-offset <n> (default 0) is an internal
#   test hook shifting scenario-two requested ports so throwaway tests
#   never bind the live 5005/5026/5105/5126 ports.
#
# CANONICAL SERVICES MAP (Dbug, 2026-12-16; root base 2000, scenario-two
#   mirrors 5000-5040, 5100-5140, ... 5900-5940; Orchestrator offset is
#   the Bugworld year ending, 26 in 2026): 2000/2010/2020 emergency-
#   reserved; 2001 tiangan-core, 2002 agent-dashboard, 2003 alias-
#   monitor, 2004 UCI, 2005 UBI, 2006 script-writer, 2007 peer-api,
#   2008 bugswitch-control, 2009 first-foundation, 2011 theia-
#   blueprint, 2012 gaia-machine, 2013 operations-report, 2014 encoder-
#   model, 2015 secret-moon, 2016 bbc-book-editor, 2017 multiplayer-
#   api, 2018 bank-account-manager, 2019 second-foundation, 2021 DSA1,
#   2026 Bughub Orchestrator. Written into every pair's bughub.json as
#   canonical_services (mirrored to its hundred-block) and into
#   bugbase.db canonical_service_ports. Offsets 22-25, 27-40 unallocated
#   in this map (27-31 reserved by year endings through 2031).
#
# OPEN (flagged, not settled): deferral/lease protocol between
#   Orchestrators (above); root pair cell leasing (pair_index null in
#   root mode, allocator refuses leases without a pair_index);
#   GUID_AB status; DBPA bump read-back at restart; emergency use of
#   0-ending ports; whether seniority declaration belongs in
#   bugbase.db, bughub.json, or both (draft writes both).
# ==============================================================================
# ==============================================================================
# initialize_ipo_regime.v2.2-draft.sh — DRAFT v2.2, PRE-FOUNDATION
# ==============================================================================
# STATUS: DRAFT ONLY — NOT LOCKED. Version 2.2 is scoped to Bugworld 2026;
# documentation hard-lock is planned for 2026-12-22 (Dbug, 2026-12-16).
# This draft does NOT replace initialize_ipo_regime.sh. It is a copy of the
# tested script with targeted changes, so the embedded control-service and
# server payloads are preserved byte-for-byte except where noted below.
#
# DESIGN IMPLEMENTED (Dbug, 2026-12-16):
#   * The ROOT sibling pair (dbug + .bughub at the standard root location,
#     $HOME on Linux) is always created/rebuilt if missing and health-checked
#     (control service on port 2026, server on 5005 with the existing
#     fallbacks 2020, 2010, 2000).
#   * An OPTIONAL second sibling pair may be created at a user-chosen
#     location. The installer asks: username; ENV (environment); and whether
#     the user wants the second pair and where. The user does not have to
#     have the second pair.
#   * The two pairs are TWO SEPARATE TENANCIES, each with its own
#     GUID_A / GUID_B / GUID_C, its own vault and its own folders.
#   * Deleting the root pair is possible but NOT RECOMMENDED / non-standard:
#     the pointer to the user-chosen location lives in the root pair (draft
#     default below), so deleting the root pair can lose knowledge of where
#     the second pair is. The delete draft warns about exactly this.
#   * Username is DISPLAY-ONLY: characters as open as possible (upper/lower
#     case, spaces, e.g. "Douglas Dixon Westbury"). It is not part of the
#     encoding systems and not the name of a node, so the old 2-20 lowercase
#     restriction is removed. The username is never used in a path.
#     TODO (future work, not this draft): structured name parts — title,
#     first name, any number of middle names, last name.
#   * GUID structure: GUID_A, GUID_B and GUID_C each have two parts.
#     GUID_AA is completely secret and must never be revealed.
#     GUID_BA is public, GUID_BB is secret.
#     GUID_CA is public, GUID_CB is secret.
#     GUID_AB: status not yet stated by Dbug — this draft treats GUID_AB as
#     SECRET and flags it here for the v2.2 documentation.
#     Secret parts are never printed. Only GUID_BA and GUID_CA are printed.
#     The client node is GUID_CA; the Bugworld node itself is GUID_BA.
#
# OPEN DECISIONS — DRAFT DEFAULTS CHOSEN, NOT SETTLED (for Dbug):
#   OPEN-V22-1 (ports): both tenancies cannot bind 2026/5005 at once.
#     DRAFT DEFAULT: the ROOT tenancy runs the services; the second tenancy
#     is created QUIET (folders, vault, PTS and server.py materialised, but
#     no control service or server started, no ports bound).
#   OPEN-V22-2 (pointer): where the chosen location is recorded.
#     DRAFT DEFAULT: a public pointer file in the root pair,
#     .bughub/config/second-pair-pointer.json (paths + public GUID_BA /
#     GUID_CA of the second tenancy only, no secrets), plus a reciprocal
#     root-pair-pointer.json in the second pair.
#   OPEN-V22-3: GUID_AB public/secret status (treated secret, see above).
#   OPEN-V22-4: whether a quiet second tenancy should record a 5005
#     bootstrap lease in its own machine database (this draft inherits the
#     tested script's seeding inside the second pair's own database; it
#     binds no port).
#   OPEN-V22-5 (node type, CORRECTION Dbug 2026-12-16 voice): not every
#     GUID_BA is a superid node. Uppercase letter present => superid;
#     all-digits GUID_BA (very unlikely) => id. Every other character
#     mix (no uppercase, not all digits: lowercase/dash/digit mixes) is
#     UNDEFINED — definitions to be nailed down in the pre-foundation
#     documentation; this draft does NOT invent a type for them (the
#     earlier "no uppercase + numeral => openid" rule was invented and
#     is removed). DRAFT DEFAULT, FLAGGED FOR DBUG'S RULING before the
#     2026-12-22 hard-lock: the installer STOPS with a clear message
#     before creating this tenancy. Trade-off, stated plainly: a
#     no-uppercase GUID_BA occurs about (37/63)^11 = 0.29% of the time
#     (~3 in 1,000 installs; all-digits is ~1.6e-9, negligible), so
#     stopping will hit roughly 3 in 1,000 installs, and in a
#     multi-instance run it can stop a later child tenancy after
#     earlier pairs exist. The alternative, silently regenerating
#     GUID_B until a defined type appears, never stops but changes the
#     GUID entropy distribution (it conditions GUID_B on its first 11
#     characters). A provisional placeholder type would invent a
#     definition, so it is not used. Dbug to rule: stop, regenerate,
#     or define the missing mixes. Framing (Dbug, 2026-12-16):
#     muse.ai users install Bugworld in their own Muse VM; the UBI
#     MCP server sits behind its own memory wall, services do not.
# ==============================================================================
# ==============================================================================
# initialize_ipo_regime_v2.sh — COMBINED IPO REGIME INITIALIZATION (v2)
# ==============================================================================
# STATUS: v2 — BUILT 2026-12-08. RUN 4 SUCCEEDED 2026-12-08 22:38 GMT
# (first full run: all six steps, "DONE - YOUR TENANCY IS READY");
# RUN 5, RUN 6, RUN 7, RUN 8 and RUN 9 all SUCCEEDED 2026-12-09 (each
# run log ends "DONE - YOUR TENANCY IS READY"). Run it only when
# Douglas says so.
# INSTALL LOCATION (Douglas, 2026-12-10): the pair does not have to live
# at $HOME/. If --dbug-root / --bughub-root are given, they are
# used as-is (the two folders must sit side by side in one folder,
# named dbug and .bughub, under $HOME). If they are not given,
# this script ASKS: press Enter to use the usual place ($HOME/dbug
# + $HOME/.bughub), or type another folder to hold the pair. If
# the chosen place is not the usual one, the script warns in plain words
# that $HOME/dbug and $HOME/.bughub will be left completely
# untouched, and asks for YES before anything is made. The ports do not
# move with the folders (control service 2026, server 5005), so if
# something is already answering on 2026 this script stops before
# making anything. Built from the 2026-12-07 draft (2,596 lines) + the
# real files + the v2 working draft built 2026-12-08.
# The known startup crash (Q1: leaseRoutes.js undefined config) is
# fixed, and the database error found in the first live run of the v1
# draft (Step 3, 2026-12-08 22:14 GMT — see LIVE RUN below) is fixed
# too. The full change list is in CHANGES IN V2 below and in the
# build log (initialize_ipo_regime_v2_BUILD_LOG.md).
# CHANGES IN V2 (vs the 2026-12-07 draft; full record in the build log)
#   C-01  Q1 FIXED — the startup crash. leaseRoutes.js is now the REAL
#         file: it takes (router, config, portAllocator), and the
#         factory passes config. All five lease routes are restored.
#   C-02  Q3 — the REAL cellular port allocator is ported (10-port cells,
#         live bind checks, any count 1-1000, contiguous rejected). The
#         draft's contiguous allocator is gone, and the factory now
#         awaits async handlers, as the real factory does.
#   C-03  Q2 / OPEN-12 FIXED — the schema now matches the live database:
#         bugworld_instances has is_primary, workspace_root,
#         protocol_version, health, registered_at, last_heartbeat_at,
#         deregistered_at, and status DEFAULT 'registered' with no
#         restrictive CHECK. The REAL instanceRoutes.js is ported
#         (register with reconcile, heartbeat, deregister, list, get).
#         database.js now carries the real migration, and
#         port_allocations carries block_id.
#   C-04  Q7 — bughub.json now follows the live v1 layout (orchestrator
#         block with year_port and rollover, primary_bugworld block)
#         plus the fields implementation B needs. The rollover instant
#         is the real one from the live file, not the candidate's
#         placeholder.
#   C-05  Q13 FIXED — the manifest's literal "<BUGHUB_ROOT>" placeholder
#         is now the real path $HOME/.bughub/db/bugbase.db.
#   C-06  Q6 — the package.json "type": "commonjs" change is now
#         documented (A-12): the real package says "type": "module",
#         under which the CommonJS orchestrator cannot load at all.
#   C-07  OPEN-14 — the 5005 bootstrap lease is now recorded in the
#         machine database from the beginning (Douglas's ruling
#         2026-12-07 ~21:22 GMT; v2 working draft "UBI on the leased
#         5005"): PRIMARY instance row, one block row for cell
#         5000-5009 (mode ipo_bootstrap), one allocation row for port
#         5005, one lifecycle_events row. Idempotent.
#   C-08  OPEN-01 — server.py now tries 5005 first, then falls back in
#         order 2020, 2010, 2000 (v2 working draft, PENDING LOCK).
#         The installer reads the port the server actually binds from
#         its log and probes that port. The standalone server.py copy
#         was updated to match, so the two stay identical.
#   C-09  OPEN-15 (partial) — the materialized PTS is now recorded in
#         node_pts. mcp_activations is recorded by server.py itself
#         on bind, with heartbeat (OPEN-28 resolved 2026-12-16;
#         health_endpoint is tcp://127.0.0.1:<port>, truthfully).
#   C-10  Settled rulings now implemented, not just noted: the machine
#         registry records UCI at 2004 (the settled post-swap value;
#         the .ps1 wrote 2002), and the reservation reason says 2004.
#   C-11  Implementation choice (Q6): implementation B (serviceFactory,
#         CommonJS, no extra pieces) is the one this installer builds.
#         Implementation A (the standalone Express main.js) is NOT
#         built: it needs the express package, hardcodes Windows
#         paths, and its /bootstrap/authorize gate needs tiangan-core,
#         which does not exist in this phase (OPEN-29/Q5).
#   C-12  LIVE-RUN FIX (2026-12-08 22:14 GMT): the database error that
#         stopped the v1 draft at Step 3. The generated
#         initialize-bugbase.js used datetime("now") with double
#         quotes; this VM's SQLite reads double-quoted strings as
#         column names, so it failed with 'no such column: "now"'.
#         Fixed to datetime('now'). The same check found a second
#         instance in the same file (type = "table" → type = 'table')
#         and proved the whole generated output clean: every other
#         SQL string literal in the installer already uses single
#         quotes. Proven by re-running the exact failing step against
#         a scratch database (see the build log).
#   What v2 does NOT do (still open, see the OPEN list): the SPAS-07
#   ping-back handshake to 5005 (OPEN-26); the SPAS-06 "lease pool
#   begins 5030" reconciliation (OPEN-27); the channel tree (OPEN-05);
#   the cassette mechanism (out of scope, SCOPE point 1).
# LIVE RUN 2026-12-08 22:14 GMT (v1 draft, run by Douglas's direction):
#   FAILED at Step 3 of 6 (exit 1). Steps 1-2 worked (folders, fresh
#   public codes, sessions, vault, journal). Step 3 created
#   $HOME/.bughub/ and bugbase.db, then stopped on the database
#   error fixed in C-12. Nothing was started; nothing listened on
#   2026 or 5005. Steps 4-6 were never reached, so the Q1 orchestrator
#   crash is still UNTESTED live — it is fixed in this file and proven
#   only by the component tests in the build log, not by a live run.
#   Full log: workspace/tools/sh/initialize_ipo_regime_RUN_2026-12-08.log
# FILENAME: initialize_ipo_regime_v2.sh (OPEN-00). The v1 draft keeps its
# name, initialize_ipo_regime.sh, untouched. Whether v2 becomes the
# installer filename is for Douglas to confirm. The two source scripts
# were initialize_ipo_regime.ps1 and initialize_bughub.ps1, and Douglas
# ruled on 2026-12-07 18:45 GMT that they are to be COMBINED into one.
#
# HOW TO RUN IT (one command — nothing to work out first):
#   Open a terminal, go to the folder holding this file, then run:
#       ./initialize_ipo_regime_v2.sh
#   Press Enter to accept every default: environment 0, folders under
#   $HOME/, the control service on port 2026, your server on port
#   5005 (or the first free fallback port: 2020, 2010, 2000). You will
#   be asked for a user name and to type the words
#   INITIALIZE IPO REGIME to confirm. That is all. One run makes one
#   tenancy.
#
# LATER (not this script): the Electron/Tauri packaged executable is
# what removes this burden entirely for new users — download and
# double-click, no terminal and no dependencies to install. This
# script is the VM-test form of that installer.
#
# PURPOSE
#   Materialize, on the admin-m Linux VM, a PRIMARY BUGWORLD IPO regime
#   in the "initial probationary onboarding" regime phase (Douglas,
#   2026-12-07 ~20:10 GMT): the dbug foundation (sessions, vault,
#   identity), the machine-scoped .bughub control plane with its
#   orchestrator service, and the Path To Server (PTS) for the bugworld
#   node UNELEVATED_UBI, whose MCP server (server.py) runs on port 5005
#   and connects to the .bughub orchestrator on port 2026. The
#   orchestrator is installed, built and started BEFORE the PTS step,
#   per Douglas's ruling. See SCOPE below — this phase is kept as simple
#   as possible, on purpose.
#
# SOURCES PORTED (read in full 2026-12-07; nothing invented beyond the
# adaptations listed under ADAPTATIONS):
#   - workspace/user/files/initialize_ipo_regime.ps1   (600 lines)
#   - workspace/user/files/initialize_bughub.ps1       (442 lines)
#   - workspace/user/files/build_bughub_orchestrator.ps1 (1103 lines)
#   - workspace/user/files/conform_bughub_layout.ps1   (408 lines, layout only)
#   - ~/memory/governance.md (IPO REGIME entries)
#   - ~/memory/2026-12-07.md (PTS / scaffold entries)
#   - workspace/user/files/install_new_bugworld.ps1 (GUID generation only:
#     New-Fsc62Identifier, BigInteger base-63 conversion)
#   - workspace/user/files/basic_spas_reference_v2.html (SPAS-30, SPAS-31)
#   - workspace/user/files/NAMING_AND_ROLES_v0.4_patch_2026-12-07.md
#     (Rule 7: base_name/code_name and the OCCR, USER-RULED 2026-12-07)
#   - workspace/user/files/SPAS_v2_patch_2026-12-07.html (SPAS-30
#     replacement incl. DERIVED node-type rule and OCCR doctrine;
#     SPAS-31 odd_char_count insert; SPAS-07 VM-test insert; SPAS-44
#     machine scope; SPAS-27 open-decisions register)
#   - workspace/user/files/ (real orchestrator files, uploaded 2026-12-07):
#     leaseRoutes.js, instanceRoutes.js, serviceFactory.js,
#     portAllocator.js, database.js (ported verbatim in v2, LF endings)
#   - workspace/goals/spas-governance-and-naming-and-roles/files/
#     v2-spec-2026-12-08/ (v2 working draft, PENDING LOCK): bootstrap
#     ports (UCI 2004, UBI 5005 first then 2020/2010/2000, 2005 final
#     anchor), "UBI on the leased 5005"
#
# SETTLED RULINGS THIS DRAFT FOLLOWS
#   R-01  Default root is $HOME/. dbug is $HOME/dbug/,
#         .bughub is $HOME/.bughub/. NEVER /dbug/ or /home/dbug/
#         (VM replacement deletes those; $HOME/dbug/ survived the
#         2026-12-07 09:36 GMT replacement). INSTALL LOCATION (Douglas,
#         2026-12-10): a different folder under $HOME may hold the
#         pair instead, chosen at install time — the pair names stay dbug
#         and .bughub, only the folder holding them moves, and the pair
#         at $HOME is left completely untouched. The new pair must
#         still sit under $HOME (anything outside home is deleted
#         on a VM replacement) and never inside $HOME/workspace.
#   R-02  GUIDs are GENERATED FRESH on every run (Douglas's ruling,
#         2026-12-07 ~19:53 GMT, correcting the earlier reading): GUID_A,
#         GUID_B and GUID_C are generated at install time from 128-bit
#         entropy (16 random bytes) converted into a number expressed in
#         base 63 using the 63 characters of the FSC62+ alphabet
#         [a-z, 0-9, A-Z, -]. GUID_BA and GUID_CA are then the first 11
#         characters of GUID_B and GUID_C respectively. The generation
#         method is a port of New-Fsc62Identifier
#         (install_new_bugworld.ps1); its alphabet order was verified
#         identical to Douglas's stated order. There are NO default GUID
#         values and NO --guid-ba / --guid-ca options in this script.
#         eDE47BT-H6v and ayDxEiEh0dN were WORKED EXAMPLES ONLY, to show
#         how the PTS is built; they must never be used as install values.
#         DECLARED GENERATION (SPAS-31 patch, 2026-12-07): the patch asks
#         for one declared source or declared generation of the GUIDs
#         when none exist. This draft's answer is DECLARED GENERATION —
#         fresh GUIDs on every run; no file is read for GUID values.
#   R-03  ENV is an optional parameter, default "0". Any FSC62++ characters
#         are permissible: [a-z, 0-9, A-Z, -, _] (Douglas's ruling,
#         2026-12-07 ~19:36 GMT). The scripts' old digits-only validation
#         is superseded.
#         ENV STATUS (SPAS-30 patch, 2026-12-07): the patch lists the ENV
#         character set as OPEN (FSC62++ user-ruled vs digits-only
#         installer scripts, "which rule governs is undecided").
#         Douglas's chat ruling 2026-12-07 ~19:36 GMT governs: any
#         FSC62++ characters are permissible, default 0. Recorded here
#         explicitly so the question does not resurface.
#   R-04  .bughub orchestrator binds port 2026 (Douglas's scaffold ruling,
#         2026-12-07 ~19:34 GMT). This SETTLES the 2026-vs-19001 flag: the
#         .ps1 build output says 19001; this draft adapts it to 2026 (see
#         ADAPTATIONS). Health: http://127.0.0.1:2026/bughub/v1/health.
#   R-05  UNELEVATED_UBI MCP server (server.py) binds port 5005 first,
#         falling back in order 2020, then 2010, then 2000 (v2 working
#         draft, PENDING LOCK, 2026-12-08). Port 2005 is the final
#         anchor, kept separate. The installer probes the port the
#         server actually binds.
#   R-06  PTS (SPAS-30/31; OCCR USER-RULED 2026-12-07 — NAMING_AND_ROLES
#         v0.4 patch Rule 7, SPAS-30 doctrine in the SPAS v2 patch
#         2026-12-07): the memory wall ends at {ENV}. Behind the wall,
#         the path is built from the node's code_name, NOT from GUID_BA.
#         code_name = base_name when the base_name length is even;
#         code_name = base_name + "-" when odd (OCCR; GUID_BA is 11
#         chars, so the code_name is always GUID_BA + "-").
#         Expansion: one directory per character of the code_name.
#         Derived pair: the last two characters of the code_name combined
#         into one directory. WORKED EXAMPLES ONLY (made-up values, never
#         install values): for GUID_BA eDE47BT-H6v:
#         $HOME/dbug/superid/eDE47BT-H6v/0/e/D/E/4/7/B/T/-/H/6/v/-/v-/mcp/server.py
#         for GUID_BA Xk7-Qm2PzaB (SPAS v2 patch worked example):
#         $HOME/dbug/superid/Xk7-Qm2PzaB/0/X/k/7/-/Q/m/2/P/z/a/B/-/B-/mcp/server.py
#         Agent examples (same bugworld): -p ->
#         $HOME/dbug/agent/Xk7-Qm2PzaB/0/-/p/-p/mcp/server.py ;
#         x -> $HOME/dbug/agent/Xk7-Qm2PzaB/0/x/-/x-/mcp/server.py
#   R-07  Execution sequence (locked scaffold, 2026-12-07 ~19:34 GMT):
#         (1) hierarchy check — if $HOME/.bughub/ does not exist,
#         HALT and OFFER reinstatement of the primary pair; (2) materialize
#         dbug/workspace sessions for GUID_BA/ENV and GUID_CA/ENV;
#         (3) materialize .bughub; (4) npm install, node src/main.js
#         --dry-run, start orchestrator, verify health at :2026;
#         (5) materialize the UBI PTS with embedded Python; (6) write
#         server.py, start it on 5005, verify it reaches the orchestrator.
#   R-08  Sibling-pair rule: one .bughub + dbug pair per directory under
#         $HOME/; $HOME/.bughub/ is the machine-scoped BIGGEST
#         BROTHER OF ALL; its orchestrator is the NUMBER ONE PRIMARY TOP
#         SENIORITY BIG BROTHER.
#   R-09  Confirmation phrase: the operator must type exactly
#         "INITIALIZE IPO REGIME" to proceed (kept from the .ps1 pattern).
#   R-10  Existing files are never overwritten (kept from the .ps1 build
#         script's New-TextFile behaviour). An existing .bughub control
#         plane is never modified — only missing files/directories are
#         created. An existing dbug root does NOT cause a refusal (the
#         .ps1 refusal is superseded by the scaffold, which materializes
#         into the existing $HOME/dbug/).
#   R-11  VM TEST, BOOTSTRAP ONLY (SPAS-07 patch, USER-RULED 2026-12-07):
#         for the combined initialisation script on the VM, the
#         UNELEVATED_UBI server.py starts on port 5005 and connects to
#         the .bughub orchestrator on 2026, which must already be
#         installed, built and started. The script materialises the PTS
#         itself in Python, without the cassette mechanism and without
#         the activate-bugworld-node service. 5005 is the initial
#         bootstrap port only; port 2005 remains the final anchor, and
#         the two are kept separate in code (see OPEN-17).
#   R-12  NODE-TYPE DERIVATION (CORRECTED, Dbug 2026-12-16 voice;
#         supersedes the SPAS-30 DERIVED rule as previously written
#         here): for GUID_BA, an uppercase letter present means
#         superid; an all-digits GUID_BA means id; every other
#         character mix is UNDEFINED in the pre-foundation
#         documentation so far and must not be assigned an invented
#         type (the previous "no uppercase + numeral means openid"
#         rule was invented and is withdrawn). Draft handling of an
#         undefined mix: stop before creating this tenancy
#         (OPEN-V22-5, flagged for Dbug's ruling). GUID_CA is not
#         classified by this draft at all: whether the same
#         derivation applies to the client node is OPEN, and the old
#         assumed validity check on GUID_C rested on the withdrawn
#         rule, so it is removed.
#   R-13  DESIGN — "make this easy for new users like me" (Douglas,
#         2026-12-07 ~20:07 GMT). See the DESIGN section below.
#   R-14  PHASE — "initial probationary onboarding" regime phase
#         (Douglas, 2026-12-07 ~20:10 GMT). Keep it as simple as
#         possible; that is what this phase is for. See SCOPE below.
#
# DESIGN — "MAKE THIS EASY FOR NEW USERS LIKE ME" (Douglas, 2026-12-07
# ~20:07 GMT; further input ~20:07 GMT: new users may not know very
# much about how to run a script or install dependencies)
#   1. Plain words on screen. No unexplained jargon in anything the
#      user reads. Where a technical term must appear (GUID_BA, PTS,
#      orchestrator), its plain meaning is given in the same line the
#      first time it appears.
#   2. Safe defaults everywhere. ENV 0, paths under $HOME/,
#      ports 2026 and 5005. A new user can accept every default and
#      still get a working tenancy.
#   3. One run, one tenancy. The script takes the user through the six
#      steps in order and says what it just did and what happens next.
#   4. No bare errors. Every failure or halt says, in plain words, what
#      went wrong and what the user should do next.
#   5. Dependencies are CHECKED, never installed. The check runs first,
#      before anything else. If something is missing the script stops
#      and says which thing it is, what it is in one simple sentence,
#      and exactly how to get it. No sudo, no package-manager installs
#      — that needs Douglas's say-so.
#
# SCOPE — THE "INITIAL PROBATIONARY ONBOARDING" REGIME PHASE (Douglas,
# 2026-12-07 ~20:10 GMT). Keep it as simple as possible; that is what
# this phase is for. Exactly four points — nothing else belongs here:
#   1. No cassette mechanism. The script does not install, load or run
#      any cassette, and it does not use the activate-bugworld-node
#      service. (The ported database plan still contains a
#      cassette_provenance table and cassette-labelled port rows, copied
#      word for word from initialize_bughub.ps1; they are unused. The
#      ported setup program also prints two lines naming the anchor
#      services; those are labels only, not a mechanism. Verified
#      2026-12-07: no code in this script touches a cassette.)
#   2. No services in dbug. Nothing is installed as a service under
#      $HOME/dbug/ — no service files, no system services.
#   3. Just one service called orchestrator, in .bughub. The
#      orchestrator is the only service this script installs and
#      starts, and it lives in $HOME/.bughub/src/. It is run
#      directly (node main.js), not installed as a system service.
#   4. Just one MCP server file called server.py, for the
#      UNELEVATED_UBI node. server.py is a file, not an installed
#      service: it is written to its PTS path and run directly from
#      there (python3 server.py) on port 5005.
#   Anything beyond these four points is out of scope for this phase.
#   If a later phase needs more, that phase must say so by ruling.
#
# ADAPTATIONS (deliberate changes from the .ps1 sources, all flagged here)
#   A-01  Port 19001 -> 2026 in service.manifest.json and config/defaults.json
#         (R-04 settles the flag).
#   A-02  Orchestrator source lives in $HOME/.bughub/src/ per the
#         scaffold, NOT in .bughub/services/orchestrator/ per the .ps1
#         build. Therefore config.js resolves the service root as
#         <bughub>/src (was <bughub>/services/orchestrator), the
#         manifest "entry" is "main.js" (was "src/main.js", which would
#         resolve to src/src/main.js in this layout), and the package.json
#         scripts are "node main.js" / "node main.js --dry-run" (were
#         "node src/main.js" / "node src/main.js --dry-run").
#   A-03  config.js BUGHUB_ROOT default 'C:\.bughub' -> '$HOME/.bughub'.
#   A-04  .bughub/db/bugbase.db is created (see OPEN-02): the scaffold shows
#         no db/ under .bughub, but the ported orchestrator's config.js
#         throws unless <bughub>/db/bugbase.db exists, so step 4 could not
#         run without it. The machine database is created with the
#         initialize_bughub.ps1 schema and initializer.
#   A-05  .bughub/logs/ and .bughub/runtime/ are created (see OPEN-02):
#         the scaffold omits them; initialize_bughub.ps1 and
#         conform_bughub_layout.ps1 expect them, and the schema/initializer
#         files live in runtime/.
#   A-06  The scaffold names the secrets files bugworld_session_*.json;
#         the .ps1 names them BUGWORLD_SECRETS.json and <timestamp>.json.
#         This draft writes bugworld_session_vault.json (master vault,
#         schema v2) and bugworld_session_<timestamp>.json (dated public
#         record, schema v1). Exact filenames PENDING LOCK (see OPEN-06).
#   A-07  The .ps1 writes identity.json under
#         channel/{GUID_BA}/{ENV}/{ProtocolVersion}/config/. The scaffold
#         places identity.json in the BA session config and omits channel/.
#         This draft follows the scaffold (see OPEN-05).
#   A-08  Windows icacls ACLs are mapped to Linux chmod 700 (restricted
#         directories) / 600 (restricted files). This mapping is the obvious
#         one but was NOT ruled (see OPEN-07).
#   A-09  GUID generation is a port of New-Fsc62Identifier
#         (install_new_bugworld.ps1): 16 crypto-random bytes, read as an
#         unsigned little-endian BigInteger, converted to base 63 by
#         repeated division, 22 digits, each digit indexing the FSC62+
#         alphabet. Alphabet order verified identical to Douglas's
#         stated order [a-z, 0-9, A-Z, -] (install_new_bugworld.ps1
#         line 64). The SAME alphabet string appears in
#         initialize_ipo_regime.ps1 ($Script:Fsc62Plus =
#         'abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-');
#         both files match Douglas's stated FSC62+ order. This REPLACES
#         the char-picking method of initialize_ipo_regime.ps1
#         (New-Fsc62Identity), per Douglas's ruling 2026-12-07 ~19:53 GMT.
#         The base-63 method has no uppercase guarantee; validity is
#         enforced by regenerating until the base name satisfies the
#         SPAS-30 DERIVED rule (S-02/S-03).
#   A-10  Service PIDs are written to .bughub/runtime/orchestrator.pid and
#         .bughub/runtime/ubi-server.pid so the services can be stopped
#         later. No PID convention exists in the .ps1 set.
#   A-11  server.py is an adaptation of the real dsa_1 file
#         (<dbug folder>/team/<base_name>/0/000000/dsa_1/mcp/server.py),
#         not the .ps1 set: same length-prefixed JSON/TCP protocol,
#         port 2100 -> 5005 (bootstrap; 2005 kept separate), and one
#         fix — an empty connection is closed and the server keeps
#         serving, instead of the original "if not d: break", which
#         stopped the whole server. See OPEN-01.
#   A-12  package.json "type": "commonjs" (Q6, now documented): the real
#         package.json says "type": "module", under which the CommonJS
#         orchestrator files cannot load at all (require is not defined
#         in ES module scope — proven). The draft changed the type
#         without recording it; v2 records the change here.
#   A-13  The 5005 bootstrap lease is seeded in the machine database
#         (OPEN-14): PRIMARY instance row, one block row for cell
#         5000-5009 (mode ipo_bootstrap), one allocation row for port
#         5005, one lifecycle_events row. The mode name is admin-p's
#         suggestion, not a ruling.
#   A-14  server.py tries 5005 first, then 2020, 2010, 2000 (v2 working
#         draft, PENDING LOCK). The reply carries the port actually
#         bound. The standalone server.py copy was updated to match.
#   A-15  The materialized PTS is recorded in node_pts (OPEN-15,
#         partial). mcp_activations is recorded by server.py itself
#         on bind, with heartbeat (OPEN-28 resolved 2026-12-16).
#   A-16  bughub.json follows the live v1 layout (OPEN-04): year_port
#         under orchestrator with the real rollover instant,
#         primary_bugworld block, settled anchors in port_doctrine.
#   A-17  The schema follows the live database shape (OPEN-12):
#         bugworld_instances with is_primary and the migration columns,
#         port_allocations with block_id; the UCI anchor is 2004.
#   A-18  The database error found in the first live run (2026-12-08
#         22:14 GMT, Step 3) is fixed: datetime('now') with single
#         quotes, and type = 'table' with single quotes (C-12). The
#         whole generated output was checked for double-quoted SQL
#         string literals; no others remain.
#
# SECRECY (Douglas, 2026-12-07 ~19:56 GMT; confirmed by
# initialize_ipo_regime.ps1 in its own words — GUID_BA and GUID_CA are
# PUBLIC; only the full-length values are secret)
#   SECRET — GUID_A, GUID_B, GUID_C (the full 22-character values).
#   They appear ONLY in the restricted master vault
#   (workspace/.secrets/bugworld_session_vault.json, 0600). NEVER print
#   them, NEVER put them in the public record, NEVER log them. The
#   script's output refers to them only by role name, never by value.
#   GUID_A is the API key (strictly private); GUID_B and GUID_C are
#   identification codes and also secret.
#   PUBLIC — GUID_BA and GUID_CA (the 11-character base names). The
#   script prints them on screen labelled "Public BUGWORLD identity
#   (GUID_BA)" and "Public CLIENT identity (GUID_CA)" (as the .ps1 does).
#   GUID_BA goes in the dated public record (with environment, protocol
#   version, peer mode — no full GUIDs, no GUID_CA). Both base names
#   appear in identity.json, guid_ca.json, the recovery journal, and as
#   directory names (sessions/{GUID_BA}/, sessions/{GUID_CA}/, and
#   GUID_BA in the PTS path). Directories holding secrets are 0700;
#   secret files are 0600.
#
# SETTLED — FORMERLY OPEN, NOW RULED (kept here so deprecated decisions
# cannot resurface as open questions; do not delete)
#   S-01  (was OPEN-12) OCCR: USER-RULED 2026-12-07 (NAMING_AND_ROLES
#         v0.4 patch Rule 7; SPAS-30 doctrine in the SPAS v2 patch
#         2026-12-07). code_name = base_name when the base_name length
#         is even; code_name = base_name + "-" when odd. Settled
#         2026-12-07.
#   S-02  (was OPEN-13) Node-type derivation: SUPERSEDED 2026-12-16 by
#         Dbug's correction (see R-12 / OPEN-V22-5). The rule previously
#         recorded here (uppercase => superid; no uppercase + numeral
#         => openid; neither => regenerate) is withdrawn: the openid
#         branch was invented. Corrected rule: uppercase present =>
#         superid; all digits => id; other mixes undefined (OPEN).
#   S-03  (was OPEN-19) Uppercase guarantee: SUPERSEDED 2026-12-16 with
#         S-02. There is no uppercase guarantee and no regeneration:
#         a no-uppercase GUID_BA occurs about (37/63)^11 = 0.29% of
#         the time (~3 in 1,000, not 1 in 120,000 as previously
#         written here), and unless it is all digits (~1.6e-9) its
#         node type is undefined, so this draft stops (OPEN-V22-5).
#
# RENUMBERING NOTE (2026-12-07): the OPEN list was renumbered when
# S-01/S-02/S-03 were settled and new items added. Old OPEN-14 is now
# OPEN-12, old OPEN-15 is now OPEN-13, old OPEN-16 is now OPEN-14, old
# OPEN-17 is now OPEN-15, old OPEN-18 is now OPEN-16. OPEN-00 to
# OPEN-11 are unchanged.
#
# OPEN — DO NOT TREAT AS DECIDED
#   OPEN-00  Filename: this file is initialize_ipo_regime_v2.sh. The v1
#            draft keeps its name, untouched. Whether v2 becomes the
#            installer filename is for Douglas to confirm.
#   OPEN-01  server.py protocol: SETTLED 2026-12-07 from the real file
#            (<dbug folder>/team/<base_name>/0/000000/dsa_1/mcp/server.py,
#            uploaded by Douglas). The project's "MCP server" is NOT
#            standard MCP JSON-RPC: it is a raw TCP server, one message
#            per connection, each message a JSON object with a 4-byte
#            big-endian length prefix, replies framed the same way.
#            server.py implements that protocol on 127.0.0.1, trying
#            5005 first and falling back in order 2020, 2010, 2000 (v2
#            working draft, PENDING LOCK, 2026-12-08); 2005 is the
#            final anchor, kept separate. Remaining OPEN sub-items:
#            which actions UBI needs beyond FORCE_ATA_CLI (UNVERIFIED),
#            and host 127.0.0.1 vs BUGWORLD_HOST=0.0.0.0 (UNVERIFIED).
#   OPEN-02  .bughub layout gaps: the scaffold has no db/, logs/, runtime/
#            or services/ under .bughub, while conform_bughub_layout.ps1
#            expects config/bughub.json, db/bugbase.db, logs/, runtime/,
#            .archive/, services/. The scaffold also places a bugbase.db in
#            the dbug BA session db/ (not in .bughub), while
#            initialize_bughub.ps1 puts bugbase.db at the .bughub ROOT and
#            the orchestrator's config.js requires <bughub>/db/bugbase.db.
#            This draft follows the scaffold for what it specifies and
#            creates db/, logs/ and runtime/ as well (A-04, A-05) so the
#            orchestrator can start. Which layout is canonical, whether
#            there is one database or two, and what the session bugbase.db
#            is for, all await Douglas's ruling. The session bugbase.db is
#            created with the initialize_bughub.ps1 schema (the only schema
#            in evidence); its intended contents are PENDING LOCK.
#   OPEN-03  main.ts vs main.js: the scaffold says .bughub/src/main.ts; the
#            .ps1 build writes JavaScript main.js. This draft ports the
#            .ps1 JavaScript orchestrator into src/ as main.js + routes +
#            supporting files. No TypeScript rewrite has been invented.
#            (conform_bughub_layout.ps1 line 400 also calls the orchestrator
#            "the TypeScript reference implementation".)
#   OPEN-04  config/bughub.json contents: RESOLVED FOR THIS PHASE in v2.
#            This installer writes the live v1 layout (orchestrator
#            block with year_port and rollover, primary_bugworld block)
#            plus the fields the ported orchestrator's config.js
#            requires (machine_name, database.driver,
#            control.listen_host/listen_port/api_prefix,
#            port_doctrine.secondary_lease_range_start/end), and the
#            settled anchors (UCI 2004, UBI 2005) in port_doctrine.
#            The v2-candidate shape (schema_version 2, UCI 2002,
#            UBI 2008, peer_api 2007, placeholder rollover instant)
#            was NOT adopted: it contradicts settled rulings.
#   OPEN-05  The .ps1 creates a channel/{GUID_BA}/{ENV}/{ProtocolVersion}/
#            config/ tree (identity.json, config-reference.json,
#            peers.json). The scaffold omits channel/ and places
#            identity.json in the BA session config. This draft follows the
#            scaffold and does not create channel/, config-reference.json
#            or peers.json. Whether the channel tree is still wanted is OPEN.
#   OPEN-06  Secrets filenames (see A-06): bugworld_session_vault.json and
#            bugworld_session_<timestamp>.json are this draft's reading of
#            the scaffold's bugworld_session_*.json pattern. PENDING LOCK.
#   OPEN-07  Linux permission mapping (see A-08): chmod 700/600 in place of
#            Windows icacls. Not ruled.
#   OPEN-08  Foundation differences: initialize_ipo_regime.ps1 and
#            install_new_bugworld.ps1 build different foundations (GUID
#            generation method, identity/vault contents, hard-coded 'dbug'
#            client profile in the latter). This draft ports
#            initialize_ipo_regime.ps1 only. Whether install_new_bugworld
#            is the additional-instance procedure and NOT part of the
#            combined script is still to be confirmed by Douglas.
#   OPEN-09  reset_bugworld.ps1 as uploaded is a placeholder (prints "not
#            been implemented yet", exits 1), yet NAMING_AND_ROLES rests
#            ownership rights over GUID_BA/GUID_CA on having run it (even
#            in simulation mode). Unresolved.
#   OPEN-10  Three-port separation: PRIMARY orchestrator 2005 (v2; v1 was
#            2003), .bughub orchestrator 2026 (R-04), MCP server 5005
#            (R-05). Recorded here so the three are not conflated. The
#            2002/2004 swap (agent-dashboard 2002, UCI anchor 2004,
#            PENDING LOCK) is settled: v2 writes UCI 2004 in the
#            machine registry and in the reservation reason (the .ps1
#            wrote the pre-swap 2002; the change is recorded, not
#            silent). UBI anchor 2005.
#   OPEN-11  list_services.ps1 and validate_ipo_foundation.ps1 are
#            referenced by scripts in the set but were not uploaded. The
#            set may be incomplete.
#   OPEN-12  (was OPEN-14) RESOLVED IN V2. The schema now follows the
#            live database shape (is_primary, workspace_root,
#            protocol_version, health, registered_at, last_heartbeat_at,
#            deregistered_at; status DEFAULT 'registered', no
#            restrictive CHECK), and the REAL instanceRoutes.js is
#            ported, so its INSERT succeeds. Proven by test in the
#            build log (schema + real INSERT against a scratch DB).
#   OPEN-13  (was OPEN-15) The manifest declares logging
#            "winston-daily-rotate" but no winston dependency is installed
#            (package.json dependencies are {}) and logger.js writes JSON
#            lines to stdout. Pre-existing inconsistency, ported verbatim.
#   OPEN-14  (was OPEN-16) RESOLVED IN V2. The 5005 bootstrap lease is
#            seeded in the machine database from the beginning
#            (Douglas's ruling 2026-12-07 ~21:22 GMT; v2 working draft
#            "UBI on the leased 5005"): PRIMARY instance row, one
#            block row for cell 5000-5009 (mode ipo_bootstrap), one
#            allocation row for port 5005, one lifecycle_events row.
#            Idempotent. See also OPEN-23 (5005 wording) and OPEN-26
#            (the ping-back handshake is NOT implemented).
#   OPEN-15  (was OPEN-17) PARTLY RESOLVED IN V2. The materialized PTS
#            is now recorded in node_pts (all values known, no
#            invention). The activation IS recorded in
#            mcp_activations by server.py itself on bind, with a
#            2-second heartbeat; health_endpoint is recorded
#            truthfully as tcp://127.0.0.1:<port> -- no HTTP health
#            endpoint is invented (OPEN-28 resolved 2026-12-16).
#   OPEN-16  (was OPEN-18) Case collisions: one directory per character in
#            a mixed-case alphabet works on Linux (case-sensitive) but A
#            and a are the same directory on default Windows/macOS
#            filesystems, so PTS paths would merge there. The VM test
#            proceeds with literal characters; the Electron/Tauri build
#            will need a case-folding or hashing strategy. (SPAS-30 patch
#            open question; SPAS-27 register.)
#   OPEN-17  Finalisation sequence (SPAS-07 patch, 2026-12-07): whether
#            the combined script also performs the finalisation sequence
#            (bind 2005, receipt, ping-back, release 5005). Patch
#            proposal: no, bootstrap only. This draft is bootstrap only
#            (R-11). RULED 2026-12-07 ~21:05 GMT (Douglas): the move
#            happens LATER, not in this script — later on the binding
#            moves from 5005 to 2005. The script stays bootstrap only;
#            the finalisation sequence itself is a later step, not yet
#            specified in this draft.
#   OPEN-18  Declined re-instatement (SPAS-44 open question 1, patch
#            2026-12-07): what the script does if the user declines the
#            re-instatement of the primary .bughub. Current behaviour:
#            prints a warning and exits 1 with no changes made. That
#            behaviour is UNRULED — recorded here, not decided.
#   OPEN-19  Pair placement depth (SPAS-44 open question 2): direct
#            subdirectories only, or any depth under $HOME/? This
#            draft installs the primary pair at the $HOME/ root
#            only.
#   OPEN-20  Subordinate orchestrator port/registration contract (SPAS-44
#            open question 3): the port and registration contract for a
#            subordinate orchestrator, since 2026 is machine-scoped
#            (SPAS-03).
#   OPEN-21  Deference endpoint contract (SPAS-44 open question 4): the
#            endpoint contract by which a subordinate orchestrator defers
#            to the biggest brother.
#   OPEN-22  Content source before the repositories are recreated
#            (SPAS-44 open question 5): the source of the .bughub and
#            dbug contents before the repositories are recreated. This
#            draft generates them from the .ps1 heredocs (the only source
#            in evidence).
#   OPEN-23  5005 wording (SPAS-27 register; SPAS-06, SPAS-07): leased,
#            stolen, or the reserved cell-00 bootstrap port? v2 treats
#            5005 as LEASED for the bootstrap (a seeded lease, mode
#            ipo_bootstrap; see OPEN-14), following Douglas's ruling
#            and the v2 working draft. The ping-back/promotion wording
#            is still open (OPEN-26).
#   OPEN-24  SPAS-30 placement (SPAS-30 patch open question; SPAS-27
#            register): does SPAS-30 belong in SPAS or in the Identity
#            and PTS file (File 2)?
#   OPEN-25  docker-compose.yml port map (uploaded 2026-12-07) uses the
#            2001-2012 scheme: orchestrator 2002, agent-dashboard 2003,
#            bugswitch-control 2005, calculator-electron 2007,
#            maths-reader 2008. This conflicts with the settled rulings
#            (orchestrator 2026, agent-dashboard 2002, UCI anchor 2004,
#            UBI anchor 2005). RULED 2026-12-07 ~21:05 GMT (Douglas):
#            the settled rulings govern for these ports — the .bughub
#            orchestrator is on 2026, the MCP server binds 5005, and
#            LATER the binding moves to 2005, which is canonical
#            thereafter for the PRIMARY instance of the BUGWORLD
#            project. Other instances do NOT get 2005: they lease ports
#            from the PRIMARY .bughub orchestrator as and when the need
#            arises. Still OPEN: the status of the other 2001-2012
#            service ports in the compose file (tiangan-core 2001 was
#            confirmed by Douglas 2026-12-07; the rest unruled). Note
#            the compose file is also the source of the v2-candidate's
#            2007/2008 values (see the comparison report, section 5.4).
#   OPEN-26  SPAS-07 ping-back handshake (NEW in v2): Douglas ruled
#            2026-12-07 ~21:22 GMT that the .bughub orchestrator should
#            message back to 5005 confirming its legality, but the
#            lease cannot be confirmed before connecting. The seeded
#            lease (OPEN-14) is the "hard-code the prior lease
#            agreement into a table" half of that ruling. The
#            message-back half (nonce, ping, healthy, then
#            promotion_confirmed) is NOT implemented: the protocol is
#            a proposal, not a ruling, and "promotion_confirmed" is
#            UNVERIFIED admin-q wording. For this phase the Step 6
#            probe (server answers + orchestrator answers) is the
#            verification.
#   OPEN-27  SPAS-06 "lease pool begins 5030" (NEW in v2): SPAS-06
#            reserves cells 00-02 (5000-5029) for temporary IPO ports
#            and says the lease pool begins at 5030, but the real
#            allocator and the live reservation both start the pool at
#            5000. v2 does NOT change the pool start: the seeded 5005
#            lease makes the cellular allocator skip cell 5000-5009
#            anyway, so 5005 is protected in practice. The 5030
#            reconciliation is still open.
#   OPEN-28  RESOLVED 2026-12-16: mcp_activations is recorded by
#            server.py itself on bind (port, process, started_at),
#            heartbeating every 2 seconds into this pair's local
#            bugbase.db; graceful stop records itself, a stale
#            heartbeat (7 seconds) means presumed stopped, and the
#            next activation reconciles the previous row as
#            ended_without_graceful_stop. health_endpoint is
#            tcp://127.0.0.1:<port>; no HTTP endpoint is invented.
#   OPEN-29  /bootstrap/authorize gate (NEW in v2; Q5): the gate in the
#            real main.js (implementation A) checks that the PRIMARY
#            bugworld exists, that tiangan-core's manifest exists, and
#            that the root pair sits at the drive root. It is NOT in this phase:
#            tiangan-core does not exist yet in IPO, and the gate's
#            paths are Windows-hardcoded. The orchestrator listens on
#            127.0.0.1 only, which is this phase's access control.
#
# REQUIREMENTS (checked FIRST, before anything else is done — see the
# dependency check at the top of the script. Nothing is installed for
# you; if something is missing the script stops and tells you, in
# plain words, what it is and exactly how to get it.)
#   bash — the shell this script runs in.
#   python3 — the language the installer uses to make your secret codes
#     and build your server's path.
#   node >= 22.5 (with node:sqlite built in) — the program that runs
#     the control service.
#   npm — installs the control service's extra pieces; it comes with
#     Node.js.
#   git — the tool for getting code from the internet. This draft does
#     not call git itself; it is checked because the installer family
#     expects it to be there.
#   curl — a small tool for checking that a web address answers (used
#     for the health checks).
#   Verified on this VM 2026-12-07: Python 3.12.3, Node v24.22.1,
#   npm 10.9.4, git; node:sqlite works.
#
# USAGE
#   ./initialize_ipo_regime.sh [--env <FSC62++ string>] [--user-name <name>]
#       [--protocol-version <version>]
#   Defaults: --env 0 --protocol-version 2026 --user-name (prompted)
#   GUID_A, GUID_B and GUID_C are generated fresh on every run (R-02);
#   there are no --guid-ba / --guid-ca options and no default GUID values.
#
#   The operator must type exactly: INITIALIZE IPO REGIME
# ==============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Install roots (R-01, as extended 2026-12-10). The DEFAULT pair lives at
# the root of $HOME. Never /dbug/ or /home/dbug/. These are plain
# variables, not readonly: the install-location step below may change
# them (by option or by the operator's answer) before anything is made.
# HATCH_ROOT used to be defined here; it was never used anywhere, so it
# is gone — DEFAULT_PARENT is the folder that holds the pair.
# ---------------------------------------------------------------------------
DEFAULT_PARENT="$HOME"
DBUG_ROOT="$DEFAULT_PARENT/dbug"
BUGHUB_ROOT="$DEFAULT_PARENT/.bughub"
DBUG_ROOT_GIVEN=false
BUGHUB_ROOT_GIVEN=false

readonly FSC62PLUS="abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-"
readonly FSC62PLUSPLUS="abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-_"

ORCHESTRATOR_PORT=2026
UBI_PORT=2005
UCI_PORT=2004
REQUESTED_UCI_PORT=""
REQUESTED_ORCHESTRATOR_PORT=""
REQUESTED_UBI_PORT=""
PROTOCOL_VERSION_DEFAULT="2026"
BUGWORLD_YEAR=2026
TRANSITION_UTC="2027-02-06T15:56:07.253000Z"
NOW_UTC=""
FORK_MODE=""            # root | non-root | child
ROOT_PARENT="/"
CHOSEN_LOCATION=""
CHOSEN_LOCATION_GIVEN=false
PROJECT_ROOT_PREEXISTED_EMPTY=false
SCAN_TRUNCATED=false
SCAN_ERROR=""
SCAN_CANDIDATES=""
PROJECT_NAME="bugworld_project_0"
PROJECT_NAME_GIVEN=false
INSTANCE_COUNT=2
INSTANCE_COUNT_GIVEN=false
PAIR_INDEX=""
SENIORITY=""
HIERARCHY_ROLE=""            # dominant | subsidiary (declared, see header)
SENIORITY_RANK=""            # 0 = most senior dominant; +1 per level down
DOMINANT_BUGHUB_ROOT=""
DOMINANT_ORCHESTRATOR_PORT=""
PARENT_BUGHUB_ROOT=""
PARENT_ORCHESTRATOR_PORT=""
PROJECT_ROOT_PATH=""
TOP_FOLDER_NAME=""
TOTAL_INSTANCES=""
PORT_OFFSET=0
HIERARCHY_CHECK=false
MACHINE_SCAN_ONLY=false
SCAN_TOP_KIND=""
SCAN_TOP_PATH=""
SCAN_AUTHORITY_KIND=""
SCAN_AUTHORITY_PATH=""
SCAN_AUTHORITY_REASON=""
SCAN_CANDIDATE_DECISIONS=""
SCAN_STALE_CANDIDATES=""
STALE_FOLDER_DECISIONS=""
CHECK_PROJECT_PATH=""
CHILD_TENANCY=false
CONFIRMED=false
EXISTING_ROOT_ACTION=""
OVERWRITE_GENERATED=false
EXISTING_ROOT_START_FAILED=false

ENV_VALUE="0"
PROTOCOL_VERSION="$PROTOCOL_VERSION_DEFAULT"
USER_NAME=""
ENV_GIVEN=false
SECOND_PAIR_PARENT=""
SECOND_PAIR_ANSWERED=true
QUIET_TENANCY=false
OPEN_DASHBOARD=true
[ "${BUGWORLD_NO_OPEN:-}" = "1" ] && OPEN_DASHBOARD=false
ALLOW_OUTSIDE_HOME=false
SECOND_GUID_BA=""
SECOND_GUID_CA=""

# ---------------------------------------------------------------------------
# Logging helpers (port of the .ps1 Write-Section / Write-Info / Write-Ok /
# Write-Warn / Write-Fatal functions).
# ---------------------------------------------------------------------------
log_section() { printf '\n%s\n' "$1"; }
log_info()    { printf 'INFO %s\n' "$1"; }
log_ok()      { printf 'OK %s\n' "$1"; }
log_warn()    { printf 'WARN %s\n' "$1"; }
log_fatal()   { printf 'STOPPED: %s\n' "$1" >&2; exit 1; }

# RUN16 fix (2026-12-21): one typed confirmation per run, asked by the
# parent only (child tenancies never re-ask). A mis-type re-prompts,
# up to 3 attempts total, then returns non-zero so the caller stops
# truthfully. Confirmation always precedes materialisation/deletion,
# so "nothing has been changed/deleted" stays true.
confirm_typed_phrase() {
    local _phrase="$1" _attempt _answer
    for _attempt in 1 2 3; do
        printf '    %s\n' "$_phrase"
        printf 'Type the words to go ahead: '
        _answer=""
        read -r _answer || true
        if [ "$_answer" = "$_phrase" ]; then return 0; fi
        if [ "$_attempt" -lt 3 ]; then
            printf 'Those words did not match. Nothing has been changed yet. Please type exactly (attempt %s of 3):\n' "$((_attempt + 1))"
        fi
    done
    return 1
}

# ---------------------------------------------------------------------------
# DEPENDENCY CHECK — runs FIRST, before anything else is done (DESIGN 5).
# Nothing is installed for you. If something is missing, the script
# stops here and says, in plain words, which thing it is, what it is,
# and exactly how to get it. Then run the installer again.
# ---------------------------------------------------------------------------
check_dependency() {
    local _cmd="$1" _what="$2" _how="$3"
    if command -v "$_cmd" >/dev/null 2>&1; then
        return 0
    fi
    printf '\n%s\n' "This installer needs $_cmd, and it is not installed on this computer."
    printf '%s\n' "What it is: $_what"
    printf '%s\n' "How to get it: $_how"
    printf '%s\n' "Nothing has been changed. Please install it, then run this installer again."
    exit 1
}

# Grade 0 / no-Python (Dbug 2026-12-19): BUGWORLD_SIMULATE_NO_PYTHON=1
# simulates Python being unavailable for ACTIVATION only. The unelevated
# UBI/UCI servers are then materialised but not started (Grade 0.1, not
# 0.2), the dashboard shows them not running, tutorials.html explains the
# next steps, and the installer still succeeds (exit 0). The Node
# Orchestrator is a service (not graded) and may still run.
SIMULATE_NO_PYTHON=false
[ "${BUGWORLD_SIMULATE_NO_PYTHON:-}" = "1" ] && SIMULATE_NO_PYTHON=true
PYTHON_FOR_ACTIVATION=true
if [ "$SIMULATE_NO_PYTHON" = "true" ]; then
    PYTHON_FOR_ACTIVATION=false
    log_warn "BUGWORLD_SIMULATE_NO_PYTHON=1: simulating no Python for the activation phase. Unelevated UBI/UCI will be registered and materialised at Grade 0.1 and NOT started; this install can still succeed. See tutorials.html (Grade 0 / no Python) for next steps."
elif ! command -v python3 >/dev/null 2>&1; then
    printf '\n%s\n' "Python 3 was not found on this computer."
    printf '%s\n' "What that means in Bugworld terms: without Python your unelevated UBI and UCI servers cannot run yet, so they would stay at Grade 0.1 (registered and materialised, not activated/running). Grade 0.2 needs the servers verified running. The dashboard and tutorials.html explain this and the copy-paste steps to install Python and start the servers."
    printf '%s\n' "Honest limitation of this draft: the installer generation phase itself still uses python3 (secret codes, server paths, dashboard), so it cannot finish generating an install on a machine with truly no python3 yet. Nothing has been changed."
    printf '%s\n' "How to get Python: on Ubuntu or Debian, open a terminal (Ctrl+Alt+T) and run: sudo apt install python3 — or download it from https://www.python.org/downloads/ — then run this installer again."
    exit 1
fi
check_dependency node "Node.js — the program that runs the control service. You need version 22.5 or newer." "Download it from https://nodejs.org/en/download — pick the version for your computer (22.5 or newer)."
check_dependency npm "npm — the tool that installs the control service's extra pieces. It normally comes with Node.js." "Install Node.js (see above) — npm comes with it."
check_dependency git "Git — the tool for getting code from the internet." "On Ubuntu or Debian, run: sudo apt install git — or download it from https://git-scm.com/downloads"
check_dependency curl "curl — a small tool for checking that a web address answers." "On Ubuntu or Debian, run: sudo apt install curl"

# Node >= 22.5 is required for the built-in node:sqlite module.
NODE_VERSION="$(node --version | sed 's/^v//')"
NODE_MAJOR="${NODE_VERSION%%.*}"
NODE_MINOR="$(printf '%s' "$NODE_VERSION" | cut -d. -f2)"
if [ "$NODE_MAJOR" -lt 22 ] || { [ "$NODE_MAJOR" -eq 22 ] && [ "$NODE_MINOR" -lt 5 ]; }; then
    printf '\n%s\n' "Your Node.js is version $NODE_VERSION, but this installer needs version 22.5 or newer."
    printf '%s\n' "Please update Node.js from https://nodejs.org/en/download, then run this installer again. Nothing has been changed."
    exit 1
fi
node -e "require('node:sqlite')" 2>/dev/null || {
    printf '\n%s\n' "Your Node.js does not include its built-in database piece (node:sqlite), which the control service needs."
    printf '%s\n' "Please install Node.js version 22.5 or newer from https://nodejs.org/en/download, then run this installer again. Nothing has been changed."
    exit 1
}

# ---------------------------------------------------------------------------
# Usage / argument parsing
# ---------------------------------------------------------------------------
usage() {
    cat <<'EOF_USAGE'
Usage: initialize_ipo_regime.v2.2-draft2.sh
       [--root [--root-parent <folder>] |
        --non-root [--location <folder>] [--project-name <name>]
                   [--instances <2-10>]]
       [--env <name>] [--user-name <display name>]
       [--protocol-version <version>] [--now-utc <ISO instant>] [--no-open]

DRAFT v2.2 second draft (pre-foundation, not locked, local only).
The fork: scenario one installs the sibling pair at the root
(Orchestrator on the year port, 2026 in Bugworld 2026; unelevated UBI
straight to canonical 2005). Scenario two (--non-root, or press Enter at
the fork question) installs bugworld_project_0 (renameable) at a chosen
location, flat bugworld_project_1..9 siblings inside it, 2-10 instances
(minimum two embedded; outer renameable, inner exactly
bugworld_project_1), 5000-series
ports (pair 1: 5005/5026 ... pair 10: 5905/5926, DBPA bump +10000).

Questions (Enter accepts defaults): root run asks 4 — fork, username,
ENV, confirmation phrase. Chosen-location run asks 7 — fork, username,
ENV, location, project name, instance count, confirmation phrase.
Options supplied are not asked. You must type INITIALIZE IPO REGIME.
Whole-machine scan runs before install (root pair outranks; else
verified scenario-two outer by contents + bugworld_project_1 marker;
bounded, system dirs excluded). --machine-scan reports it only;
--scan-root <folder> is a test hook bounding the scan roots.
Dashboard (Douglas, 2026-12-18): every instance gets
dbug/workspace/dashboard.html (embedded in this installer, so a new
user needs no dbug folder first). After an install
a runtime index page is built listing every active dashboard (2 up to
10 in scenario two; one in scenario one; index.html sits in EVERY
pair's dbug/workspace next to dashboard.html — Dbug rulings
2026-12-19 and forensic ruling 2026-12-21), and only the top index
page is opened in the default browser, each
dashboard (reached via its links) showing only its own project's
three servers. --no-open (or BUGWORLD_NO_OPEN=1) skips opening;
headless/no-display and browser failures never fail the install.
Grade 0 (pre-foundation, unelevated = not admin_role): each unelevated
UBI/UCI node is registered in the client bugbase at Grade 0, Grade 0.1
when its server.py is materialised at its deterministic PTS, and Grade
0.2 only when its server is verified running. Grades 1/2/3 are
admin_role only; services are not graded (running/not running only).
BUGWORLD_SIMULATE_NO_PYTHON=1 simulates no Python for activation: nodes
stay Grade 0.1, servers not started, installer still exits 0, dashboard
shows not running + grade, tutorials.html explains next steps. Enter at
the fork defaults to scenario two in both scripts (Douglas ruling);
type ROOT explicitly for scenario one at the root. Core three (Orchestrator,
unelevated UBI, unelevated UCI) auto-start by default yes.
Hierarchy: root .bughub is the dominant central hub; otherwise the
top project folder's Orchestrator is dominant and flat sibling pairs are
subsidiaries deferring directly to the dominant. --hierarchy-check (with --root
or --non-root) or --check-project <folder> reports the chain and
changes nothing. --port-offset <n> is an internal test hook.
EOF_USAGE
}

while [ $# -gt 0 ]; do
    case "$1" in
        --env)                ENV_VALUE="$2"; ENV_GIVEN=true; shift 2 ;;
        --user-name)          USER_NAME="$2"; shift 2 ;;
        --protocol-version)   PROTOCOL_VERSION="$2"; shift 2 ;;
        --dbug-root)          DBUG_ROOT="$2"; DBUG_ROOT_GIVEN=true; shift 2 ;;
        --bughub-root)        BUGHUB_ROOT="$2"; BUGHUB_ROOT_GIVEN=true; shift 2 ;;
        --root)               FORK_MODE="root"; shift ;;
        --root-parent)        ROOT_PARENT="$2"; FORK_MODE="root"; shift 2 ;;
        --non-root)           FORK_MODE="non-root"; shift ;;
        --location)           CHOSEN_LOCATION="$2"; CHOSEN_LOCATION_GIVEN=true; FORK_MODE="non-root"; shift 2 ;;
        --project-name)       PROJECT_NAME="$2"; PROJECT_NAME_GIVEN=true; FORK_MODE="non-root"; shift 2 ;;
        --instances)          INSTANCE_COUNT="$2"; INSTANCE_COUNT_GIVEN=true; FORK_MODE="non-root"; shift 2 ;;
        --now-utc)            NOW_UTC="$2"; shift 2 ;;
        --pair-index)         PAIR_INDEX="$2"; shift 2 ;;
        --seniority)          SENIORITY="$2"; shift 2 ;;
        --hierarchy-role)     HIERARCHY_ROLE="$2"; shift 2 ;;
        --seniority-rank)     SENIORITY_RANK="$2"; shift 2 ;;
        --dominant-bughub-root) DOMINANT_BUGHUB_ROOT="$2"; shift 2 ;;
        --dominant-orchestrator-port) DOMINANT_ORCHESTRATOR_PORT="$2"; shift 2 ;;
        --parent-bughub-root) PARENT_BUGHUB_ROOT="$2"; shift 2 ;;
        --parent-orchestrator-port) PARENT_ORCHESTRATOR_PORT="$2"; shift 2 ;;
        --project-root)       PROJECT_ROOT_PATH="$2"; shift 2 ;;
        --top-folder-name)    TOP_FOLDER_NAME="$2"; shift 2 ;;
        --total-instances)    TOTAL_INSTANCES="$2"; shift 2 ;;
        --port-offset)        PORT_OFFSET="$2"; shift 2 ;;
        --hierarchy-check)    HIERARCHY_CHECK=true; shift ;;
        --machine-scan)       MACHINE_SCAN_ONLY=true; shift ;;
        --existing-root-action) EXISTING_ROOT_ACTION="$2"; shift 2 ;;
        --scan-root)          BUGWORLD_SCAN_ROOTS="${BUGWORLD_SCAN_ROOTS:+$BUGWORLD_SCAN_ROOTS:}$2"; export BUGWORLD_SCAN_ROOTS; shift 2 ;;
        --check-project)      CHECK_PROJECT_PATH="$2"; HIERARCHY_CHECK=true; shift 2 ;;
        --orchestrator-port)  ORCHESTRATOR_PORT="$2"; REQUESTED_ORCHESTRATOR_PORT="$2"; shift 2 ;;
        --ubi-port)           UBI_PORT="$2"; REQUESTED_UBI_PORT="$2"; shift 2 ;;
        --uci-port)           UCI_PORT="$2"; REQUESTED_UCI_PORT="$2"; shift 2 ;;
        --child-tenancy)      CHILD_TENANCY=true; FORK_MODE="child"; CONFIRMED=true; shift ;;
        --second-pair-parent) SECOND_PAIR_PARENT="$2"; SECOND_PAIR_ANSWERED=true; shift 2 ;;
        --no-second-pair)     SECOND_PAIR_PARENT=""; SECOND_PAIR_ANSWERED=true; shift ;;
        --quiet-tenancy)      QUIET_TENANCY=true; shift ;;
        --no-open)            OPEN_DASHBOARD=false; shift ;;
        --allow-outside-home) ALLOW_OUTSIDE_HOME=true; shift ;;
        --help|-h)            usage; exit 0 ;;
        *)                    log_fatal "I don't recognise the option '$1'. The options are --root, --root-parent, --non-root, --location, --project-name, --instances, --env, --user-name, --protocol-version, --now-utc, --machine-scan, --scan-root and --no-open, or --help to see them. Nothing has been changed.";;
    esac
done

# ---------------------------------------------------------------------------
# INSTALL LOCATION (Douglas, 2026-12-10) — choose where the pair lives.
# The pair is always two folders side by side in ONE folder, named dbug
# and .bughub. Only the folder that holds them moves; the names do not.
# Defaults: $HOME/dbug + $HOME/.bughub. A place other than
# the usual one leaves that pair completely untouched. The ports do NOT
# move with the folders (control service 2026, server 5005), so if
# something is already answering on 2026 this script stops before
# making anything. This runs before the user-name question and before
# Step 1, so nothing at all has been made when it asks.
# ---------------------------------------------------------------------------
validate_install_roots() {
    local _parent
    case "$DBUG_ROOT" in /*) ;; *) log_fatal "The tenancy folder '$DBUG_ROOT' is not a full path starting with /. Nothing has been changed." ;; esac
    case "$BUGHUB_ROOT" in /*) ;; *) log_fatal "The control folder '$BUGHUB_ROOT' is not a full path starting with /. Nothing has been changed." ;; esac
    [ "$(basename "$DBUG_ROOT")" = "dbug" ] || log_fatal "The tenancy folder must be named 'dbug' (you gave '$DBUG_ROOT'). Nothing has been changed."
    [ "$(basename "$BUGHUB_ROOT")" = ".bughub" ] || log_fatal "The control folder must be named '.bughub' (you gave '$BUGHUB_ROOT'). Nothing has been changed."
    _parent="$(dirname "$DBUG_ROOT")"
    [ "$_parent" = "$(dirname "$BUGHUB_ROOT")" ] || log_fatal "The two folders must sit side by side in the same folder. Nothing has been changed."
    if [ "$ALLOW_OUTSIDE_HOME" != "true" ] && [ "$FORK_MODE" != "root" ] && [ "$FORK_MODE" != "child" ]; then
        case "$_parent" in
            $HOME|$HOME/*) ;;
            *) log_fatal "The pair must live under $HOME (you gave '$_parent'), unless this is a root installation. Anything outside home may be deleted when the machine is replaced. Nothing has been changed." ;;
        esac
    fi
    case "$_parent" in
        */dbug|*/dbug/*|*/.bughub|*/.bughub/*)
            log_fatal "The pair would sit inside an existing pair folder ('$_parent'). That location is forbidden. Nothing has been changed." ;;
    esac
    [ -d "$_parent" ] || log_fatal "The folder '$_parent' does not exist. Nothing has been changed."
}

# Which Bugworld iteration are we in? Year port 2026 only until the
# Chinese New Year new moon transition; then 2027.
# Transition table cached inline to microseconds (Dbug, 2026-12-16):
# Lunar New Year new-moon instants, Skyfield/JPL DE440s. 2027 value is
# Dbug's canonical instant (recomputed 2026-12-16 as ...07.253406Z,
# 202 microseconds later — ΔT model difference). Script stays the same
# across years; config.json is generated from this table.
#   into 2027  2027-02-06T15:56:07.253000Z
#   into 2028  2028-01-26T15:12:31.044744Z
#   into 2029  2029-02-13T10:31:31.675719Z
#   into 2030  2030-02-02T16:07:31.715394Z  (Beijing 2030-02-03)
#   into 2031  2031-01-23T04:31:01.021972Z
#   into 2032  2032-02-11T06:24:16.960850Z
TRANSITION_TABLE="2027 2027-02-06T15:56:07.253000Z
2028 2028-01-26T15:12:31.044744Z
2029 2029-02-13T10:31:31.675719Z
2030 2030-02-02T16:07:31.715394Z
2031 2031-01-23T04:31:01.021972Z
2032 2032-02-11T06:24:16.960850Z"
resolve_bugworld_year() {
    local _now="${NOW_UTC:-$(date -u +%Y-%m-%dT%H:%M:%S.%6NZ)}"
    BUGWORLD_YEAR=2026
    TRANSITION_INSTANT=""
    NEXT_TRANSITION=""
    local _year _instant
    while read -r _year _instant; do
        if [ ! "$_now" \< "$_instant" ]; then
            BUGWORLD_YEAR="$_year"; TRANSITION_INSTANT="$_instant"
        elif [ -z "$NEXT_TRANSITION" ]; then
            NEXT_TRANSITION="$_instant"
        fi
    done <<EOF_TABLE
$TRANSITION_TABLE
EOF_TABLE
    TRANSITION_UTC="${NEXT_TRANSITION:-$TRANSITION_INSTANT}"
    ORCH_YEAR_ENDING=$((BUGWORLD_YEAR - 2000))
    PROTOCOL_VERSION_DEFAULT="$BUGWORLD_YEAR"
    if [ "$PROTOCOL_VERSION" = "2026" ]; then PROTOCOL_VERSION="$BUGWORLD_YEAR"; fi
    log_info "Bugworld iteration check: now (UTC) $_now; this is Bugworld $BUGWORLD_YEAR (Orchestrator ending $ORCH_YEAR_ENDING); next transition ${NEXT_TRANSITION:-beyond table}."
}

# DBPA strategy: if the requested port is occupied, bump by 10000.
port_is_free() {
    python3 - "$1" <<'EOF_PORTFREE'
import socket, sys
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
try:
    s.bind(("127.0.0.1", int(sys.argv[1])))
except OSError:
    sys.exit(1)
s.close()
EOF_PORTFREE
}
dbpa_resolve() {
    local _port="$1" _label="$2"
    while ! port_is_free "$_port"; do
        if [ "$_port" -gt 55535 ]; then
            log_fatal "DBPA: no free port for $_label at or above $1 within the TCP range. Nothing has been changed."
        fi
        log_warn "DBPA: port $_port ($_label) is occupied; bumping by 10000 to $((_port + 10000))." >&2
        _port=$((_port + 10000))
    done
    printf '%s' "$_port"
}

# ---------------------------------------------------------------------------
# HIERARCHY (Dbug, 2026-12-16): one central hub manages port bindings.
# Root .bughub = most senior dominant ("number one boss"); otherwise the
# top project folder's Orchestrator is dominant; subsidiaries defer up.
# Declared at install in bughub.json + bugbase.db — Muse's proposal,
# NOT confirmed by Dbug (flagged design decision). Verification is by
# folder SHAPE (.bughub/dbug pair), never by folder name, so a renamed
# top folder is detected exactly like bugworld_project_0.
# ---------------------------------------------------------------------------
pair_at() { [ -d "$1/.bughub" ] || [ -d "$1/dbug" ]; }

# Nearest ancestor folder (starting at $1, walking up to /) that holds a
# sibling pair. Echoes the folder, or nothing. Callers pass a folder
# ABOVE their own pair so a pair never detects itself as its own senior.
find_senior_above() {
    local _dir="${1%/}"; [ -n "$_dir" ] || _dir="/"
    case "$_dir" in /*) ;; *) return 0 ;; esac
    while :; do
        if pair_at "$_dir"; then printf '%s' "$_dir"; return 0; fi
        [ "$_dir" = "/" ] && return 0
        local _next; _next="$(dirname "$_dir")"
        [ "$_next" = "$_dir" ] && return 0
        _dir="$_next"
    done
}

# Flat subsidiary projects inside a project top folder: echoes each
# bugworld_project_N sibling folder (1..9, same level) that holds a pair.
list_subsidiaries() {
    local _top="$1" _n=1
    while [ "$_n" -le 9 ]; do
        if pair_at "$_top/bugworld_project_$_n"; then
            printf '%s\n' "$_top/bugworld_project_$_n"
        fi
        _n=$((_n + 1))
    done
}

# Declared orchestrator port of an existing pair, from its bughub.json.
declared_orchestrator_port() {
    python3 - "$1/.bughub/config/bughub.json" <<'EOF_DECLPORT' 2>/dev/null || true
import json, sys
try:
    c = json.load(open(sys.argv[1]))
    print(c["control"]["listen_port"])
except Exception:
    pass
EOF_DECLPORT
}

# Canonical services map as JSON for a hundred-block base (2000 root,
# 5000/5100/... scenario two). Orchestrator offset = year ending.
canonical_services_json() {
    python3 - "$1" "${ORCH_YEAR_ENDING:-26}" <<'EOF_CANON'
import json, sys
base, ending = int(sys.argv[1]), int(sys.argv[2])
services = [
    (0, "emergency-reserved", True), (1, "tiangan-core", False),
    (2, "agent-dashboard", False), (3, "alias-monitor", False),
    (4, "uci", False), (5, "ubi", False), (6, "script-writer", False),
    (7, "peer-api", False), (8, "bugswitch-control", False),
    (9, "first-foundation", False), (10, "emergency-reserved", True),
    (11, "theia-blueprint", False), (12, "gaia-machine", False),
    (13, "operations-report", False), (14, "encoder-model", False),
    (15, "secret-moon", False), (16, "bbc-book-editor", False),
    (17, "multiplayer-api", False), (18, "bank-account-manager", False),
    (19, "second-foundation", False), (20, "emergency-reserved", True),
    (21, "dsa1", False), (ending, "bughub-orchestrator", False),
]
print(json.dumps({
    "base": base, "span": [base, base + 40],
    "orchestrator_offset": ending,
    "services": [{"offset": o, "port": base + o, "name": n,
                  "emergency_reserved": e} for o, n, e in services],
}))
EOF_CANON
}

# Look-up / look-down verification report for the pair whose folders sit
# in $1 (its parent folder). $2 = declared role (may be empty).
# Warns, never fails: a mismatch is flagged for Dbug, not silently fixed.
hierarchy_report() {
    local _own_parent="${1%/}" _declared="${2:-}"
    local _above _subs
    if [ "$_own_parent" = "/" ]; then _above=""; else _above="$(find_senior_above "$(dirname "$_own_parent")")"; fi
    _subs="$(list_subsidiaries "$_own_parent")"
    log_info "Hierarchy check for pair at $_own_parent (declared role: ${_declared:-not declared}):"
    if [ -n "$_above" ]; then
        log_info "  look-up: senior pair above at $_above (.bughub: $_above/.bughub) — this pair defers up to it."
        if [ "$_declared" = "dominant" ]; then
            log_warn "  MISMATCH (flagged): declared dominant, but a senior pair exists above at $_above; the senior above is the dominant central hub."
        fi
    else
        log_info "  look-up: no senior pair above — this pair is the most senior dominant (central hub) for its chain."
        if [ "$_declared" = "subsidiary" ]; then
            log_warn "  MISMATCH (flagged): declared subsidiary, but no senior pair was found above."
        fi
    fi
    if [ -n "$_subs" ]; then
        log_info "  look-down: subsidiary pair(s) flat inside:"
        printf '%s\n' "$_subs" | while read -r _sub; do log_info "    $_sub"; done
    else
        log_info "  look-down: no flat subsidiary pairs inside."
    fi
}

# ---------------------------------------------------------------------------
# WHOLE-MACHINE SCAN (Dbug, 2026-12-16; redraft sequence stage 1).
# Before install AND before delete, scan the machine for the top of
# the hierarchy / port-leasing authority:
#   1. a verified root pair (.bughub + dbug at a scan root, i.e. the
#      filesystem root by default) outranks everything;
#   2. otherwise a verified scenario-two outer folder (ANY name: the
#      outer bugworld_project_0 is renameable) whose contents prove
#      it: .bughub + dbug pair markers AND a child named exactly
#      bugworld_project_1 holding its own verified pair. The inner
#      bugworld_project_1 name is the marker and is never renamed;
#      scenario two therefore has a minimum of TWO embedded
#      instances (2-10), so the marker always exists.
# Verification is by CONTENTS, never by the outer folder name: a pair
# is verified only if .bughub holds config/bughub.json, config.json,
# db/bugbase.db or src/main.js AND dbug holds workspace/ or a node
# type directory (agent, alias, id, openid, superid). Secret vault
# contents are never read; .secrets is never descended into.
# Bounded scan, documented exclusions: system directories (/proc,
# /sys, /dev, /run, /usr, /bin, /sbin, /lib, /lib64, /etc, /snap,
# /boot), any node_modules/.git/target/.cache/__pycache__/.secrets,
# symlinks are not followed, verified pair interiors are not
# descended into, permission errors are counted and tolerated.
# Bounds (overridable for throwaway tests): BUGWORLD_SCAN_ROOTS
# (colon-separated, default /), BUGWORLD_SCAN_MAX_SECONDS (30),
# BUGWORLD_SCAN_MAX_ENTRIES (200000), BUGWORLD_SCAN_MAX_DEPTH (12).
# If a bound truncates the scan that is reported plainly: "no top
# found" then means "none found within the bound", never proof of
# absence. Child tenancy runs skip the scan (the parent scanned).
# Output: human lines plus SCAN_TOP_KIND=/SCAN_TOP_PATH=/
# SCAN_CANDIDATE=/SCAN_STATS= machine lines for the caller.
# ---------------------------------------------------------------------------
machine_scan() {
    python3 -u - <<'EOF_MACHINE_SCAN'
import heapq, os, sys, time
roots = [r for r in os.environ.get("BUGWORLD_SCAN_ROOTS", "/").split(":") if r]
max_seconds = float(os.environ.get("BUGWORLD_SCAN_MAX_SECONDS", "30"))
max_entries = int(os.environ.get("BUGWORLD_SCAN_MAX_ENTRIES", "200000"))
max_depth = int(os.environ.get("BUGWORLD_SCAN_MAX_DEPTH", "12"))
excluded_abs = {"/proc", "/sys", "/dev", "/run", "/usr", "/bin", "/sbin",
                "/lib", "/lib64", "/etc", "/snap", "/boot"}
excluded_names = {"node_modules", ".git", "target", ".cache",
                  "__pycache__", ".secrets", ".vscode", ".mozilla",
                  ".local/share/Trash",
                  ".theia-ide", ".theia", "site-packages",
                  "dist-packages", "accountpictures", ".venv",
                  "venv", ".nuget", ".m2", ".gradle", ".cargo",
                  ".rustup", ".npm", ".yarn", "globalstorage",
                  "workspacestorage", "appdata", "user data",
                  "code cache", "gpucache", "cache_storage",
                  "service worker", "cacheddata", "crashpad",
                  "windows", "program files",
                  "program files (x86)", "programdata",
                  "$recycle.bin", "system volume information",
                  "recovery"}
# B09: browser/editor cache trees eat the scan bound (RUN7). Blind
# crawl only: position checks above and explicit --project/--location
# paths are never excluded, so a project under such a tree is still
# found by position/explicit path.
excluded_fragments = ("/User Data/", "/.vscode/extensions/",
    "/.config/google-chrome/", "/.config/chromium/",
    "/.config/microsoft-edge/", "/.config/BraveSoftware/",
    "/.mozilla/", "/AppData/Local/Google/Chrome/",
    "/AppData/Local/Microsoft/Edge/", "/AppData/Roaming/Code/",
    "/Library/Application Support/Google/Chrome/",
    "/Library/Caches/", "/.local/share/Trash/")
def is_excluded(path, name):
    if path in excluded_abs or name.lower() in excluded_names:
        return True
    probe = path.replace(os.sep, "/") + "/"
    return any(f in probe for f in excluded_fragments)
def _excluded_name(name):
    n = name.lower()
    return (n in excluded_names or n in (".bughub", "dbug")
            or n.startswith("python3") or n.startswith("python-")
            or n.startswith(".python"))
def _scan_prio(name):
    n = name.lower()
    if n.startswith("bugworld"): return 0
    if n.startswith("dbug"): return 1
    if n in ("users", "home", "documents", "desktop"): return 2
    return 3
node_types = ("agent", "alias", "id", "openid", "superid")
start = time.monotonic()
deadline = start + max_seconds
truncated_reason = ""
scan_error = ""
def _expired():
    return time.monotonic() >= deadline
visited = perm_errors = excluded = 0
truncated = False
candidates = []  # (kind, path); kind root_pair | scenario_two_outer | legacy_single_pair

def is_dir(p):
    try:
        return os.path.isdir(p) and not os.path.islink(p)
    except OSError:
        return False

def verified_pair(folder):
    hub, ten = os.path.join(folder, ".bughub"), os.path.join(folder, "dbug")
    if not (is_dir(hub) and is_dir(ten)):
        return False
    hub_ok = any(os.path.exists(os.path.join(hub, m)) for m in
                 ("config/bughub.json", "config.json", "db/bugbase.db",
                  "src/main.js"))
    ten_ok = is_dir(os.path.join(ten, "workspace")) or any(
        is_dir(os.path.join(ten, t)) for t in node_types)
    return hub_ok and ten_ok

def classify(folder, is_scan_root):
    """Return candidate kind for folder, or None. Contents, not name."""
    if not verified_pair(folder):
        return None
    inner = os.path.join(folder, "bugworld_project_1")
    if is_system_root(folder):
        return "root_pair"
    if is_home_canonical(folder):
        return "home_root"
    if is_dir(inner) and verified_pair(inner):
        return "scenario_two_outer"
    return "legacy_single_pair"


def canon(p):
    return os.path.normcase(os.path.abspath(p))
system_root = os.path.abspath(os.environ.get("BUGWORLD_SYSTEM_ROOT") or (os.environ.get("SystemDrive", "C:") + "\\" if os.name == "nt" else "/"))
home_root = os.path.abspath(os.environ.get("BUGWORLD_HOME_ROOT") or os.path.expanduser("~"))
def is_system_root(folder):
    return canon(folder) == canon(system_root)
def is_home_canonical(folder):
    return canon(folder) == canon(home_root) or (canon(os.path.dirname(folder)) == canon(home_root) and os.path.basename(folder) == "bugworld_project_0")
def pair_state(folder):
    hub, ten = os.path.join(folder, ".bughub"), os.path.join(folder, "dbug")
    if verified_pair(folder):
        return "authentic"
    if is_dir(hub) or is_dir(ten):
        return "incomplete"
    return "absent"
# Position + shallow checks FIRST (RUN4/RUN10): system root, home,
# every scan root, bugworld_project_0..9 under each, and the nested
# same-name leftover (bugworld_project_0/bugworld_project_0, RUN9)
# are checked before the deep walk, so a slow/truncated deep scan
# can never hide a shallow install.
def _record_position(_pos_kind, _pos_path, _always=True):
    _state = pair_state(_pos_path)
    if _always or _state != "absent":
        print("SCAN_POSITION=%s %s %s" % (_pos_kind, _pos_path, _state), flush=True)
    if _state == "authentic":
        _kind = _pos_kind if _pos_kind in ("root_pair", "home_root") else (classify(_pos_path, False) or "legacy_single_pair")
        if all(canon(_pos_path) != canon(_p) for _k, _p in candidates):
            candidates.append((_kind, _pos_path))
            print("  position check: authentic Bug World pair at %s (%s) - found shallow, before deep scan." % (_pos_path, _kind), flush=True)
    elif _state == "incomplete":
        print("SCAN_INCOMPLETE_POSITION=%s %s" % (_pos_kind, _pos_path), flush=True)
        print("  WARNING: incomplete Bug World pair at %s - not authentic, NOT given dominance." % _pos_path, flush=True)
    return _state
_record_position("root_pair", system_root)
_record_position("home_root", home_root)
_record_position("home_root", os.path.join(home_root, "bugworld_project_0"))
_shallow_bases, _seen_base = [], set()
for _b in [system_root, home_root] + [os.path.abspath(r) for r in roots]:
    if canon(_b) not in _seen_base:
        _seen_base.add(canon(_b)); _shallow_bases.append(_b)
_shallow_checked = 0
for _base in _shallow_bases:
    for _i in range(10):
        _proj = os.path.join(_base, "bugworld_project_%d" % _i)
        _shallow_checked += 1
        _record_position("shallow_project", _proj, _always=False)
        _nested = os.path.join(_proj, "bugworld_project_%d" % _i)
        _shallow_checked += 1
        _record_position("shallow_nested", _nested, _always=False)
print("SCAN_SHALLOW_CHECKED=%d bases=%s" % (_shallow_checked, ",".join(_shallow_bases)), flush=True)
print("Deep whole-machine scan now starting (bound %ss / %d entries / depth %d; progress every 20000 entries or 5s)..."
      % (max_seconds, max_entries, max_depth), flush=True)
try:
    if os.environ.get("BUGWORLD_SCAN_SIMULATE_ERROR") == "1":
        raise RuntimeError("simulated deep-scan failure 100% literal")
    _last_progress = time.monotonic()
    for root in roots:
        root = os.path.abspath(root)
        _r_visited, _r_excluded, _r_perm = visited, excluded, perm_errors
        _r_truncated, _r_start, _r_reason = False, time.monotonic(), ""
        print("Machine scan root: %s (bound %ss / %d entries / depth %d; "
              "system dirs excluded, permission errors tolerated)"
              % (root, max_seconds, max_entries, max_depth))
        # RUN10: breadth-first (shallow/nested projects first),
        # bugworld-named children prioritised; DFS let deep cache
        # trees eat the whole bound before shallow candidates.
        stack = [(0, 0, 0, root, False)]; _seq = 1
        while stack:
            if visited >= max_entries or _expired():
                truncated = True; _r_truncated = True
                _r_reason = "entry_bound" if visited >= max_entries else ("global_deadline_exceeded_before_root" if visited == _r_visited and canon(root) != canon(roots[0]) else "deadline_exceeded")
                truncated_reason = truncated_reason or _r_reason
                break
            depth, _prio, _s, folder, suppressed = heapq.heappop(stack)
            visited += 1
            if visited % 20000 == 0 or time.monotonic() - _last_progress >= 5:
                _last_progress = time.monotonic()
                print("SCAN_PROGRESS=visited=%d elapsed_seconds=%.1f bound_seconds=%s bound_entries=%d current=%s"
                      % (visited, _last_progress - start, max_seconds, max_entries, folder), flush=True)
            kind = classify(folder, folder == root)
            if kind and not suppressed:
                if all(canon(folder) != canon(_p) for _k, _p in candidates):
                    candidates.append((kind, folder))
                # Pair interiors (incl. any secret vault) are never
                # scanned (.bughub/dbug excluded below). Descend only
                # to report other installs: descendants of a scenario-
                # two outer are its subsidiary chain (suppressed as
                # separate tops); descendants of a root pair are still
                # candidates (root outranks, but extent is reported).
                if kind != "root_pair":
                    suppressed = True
            if depth >= max_depth:
                continue
            try:
                _it = os.scandir(folder)
            except OSError:
                perm_errors += 1
                continue
            _examined = 0
            with _it:
              for entry in _it:
                _examined += 1
                if _examined % 128 == 0 and time.monotonic() - start > max_seconds:
                    truncated = True; _r_truncated = True; _r_reason = "deadline_exceeded_during_enumeration"; truncated_reason = truncated_reason or _r_reason; break
                if _excluded_name(entry.name):
                    excluded += 1
                    continue
                try:
                    if entry.is_symlink() or not entry.is_dir(follow_symlinks=False):
                        continue
                except OSError:
                    perm_errors += 1
                    continue
                path = os.path.join(folder, entry.name)
                if is_excluded(path, entry.name):
                    excluded += 1
                    continue
                _seq += 1; heapq.heappush(stack, (depth + 1, _scan_prio(entry.name), _seq, path, suppressed))
        print("SCAN_ROOT_STATS=root=%s visited=%d permission_errors=%d excluded=%d truncated=%s truncated_reason=%s elapsed_seconds=%.2f"
              % (root, visited - _r_visited, perm_errors - _r_perm,
                 excluded - _r_excluded, "true" if _r_truncated else "false",
                 _r_reason or "none", time.monotonic() - _r_start), flush=True)

except Exception as _scan_exc:
    # RUN12/13: deep-scan failure must never hide shallow proof
    # or show a traceback. Shallow candidates stand; the deep
    # remainder is UNKNOWN (fail closed, honest reason).
    truncated = True
    scan_error = type(_scan_exc).__name__ + ": " + str(_scan_exc).replace(chr(10), " ")
    truncated_reason = truncated_reason or "scan_error"
    print("SCAN_DEEP_ERROR=" + scan_error, flush=True)
    print("  WARNING: the deep scan stopped early (" + scan_error + "). Installs already found by the shallow position checks above are still shown; anything beyond that is UNKNOWN, not 'none found'.", flush=True)
# De-duplicate, keep order; a candidate inside another candidate's
# outer is subsidiary, not a separate top (scan does not descend
# into verified outers, so this is belt-and-braces).
seen, uniq = set(), []
for kind, path in candidates:
    if path not in seen:
        seen.add(path); uniq.append((kind, path))
candidates = uniq
# Suppress a nested candidate inside an authentic scenario-two/home
# outer (it is that project's subsidiary, not a separate delete
# choice); a root pair does NOT suppress a separate project.
candidates = [(k, p) for k, p in candidates if not any(
    q != p and qk in ("scenario_two_outer", "home_root")
    and canon(p).startswith(canon(q) + os.sep) for qk, q in candidates)]

candidates.sort(key=lambda kp: (canon(kp[1]), kp[0]))
roots_found = [p for k, p in candidates if k == "root_pair"]
home_found = [p for k, p in candidates if k == "home_root"]
outers = [p for k, p in candidates if k == "scenario_two_outer"]
legacy = [p for k, p in candidates if k == "legacy_single_pair"]
for kind, path in candidates:
    print("SCAN_CANDIDATE=%s %s" % (kind, path))
    if kind == "root_pair":
        print("  scan found verified root pair at %s — top of the "
              "hierarchy, port-leasing authority (outranks any "
              "scenario-two outer)." % path)
    elif kind == "scenario_two_outer":
        print("  scan found verified scenario-two outer at %s "
              "(contents verified; bugworld_project_1 marker present)."
              % path)
    else:
        print("  scan found legacy single pair at %s (no "
              "bugworld_project_1 marker; pre-minimum-two install, "
              "not a scenario-two top)." % path)
if roots_found:
    top_kind, top_path = "root_pair", roots_found[0]
elif home_found:
    top_kind, top_path = "home_root", home_found[0]
elif len(outers) == 1:
    top_kind, top_path = "scenario_two_outer", outers[0]
elif len(outers) > 1:
    top_kind, top_path = "ambiguous_multiple", ""
elif truncated:
    top_kind, top_path = "unknown_truncated", ""
else:
    top_kind, top_path = "none", ""
elapsed = time.monotonic() - start
print("SCAN_STATS=visited=%d permission_errors=%d excluded=%d "
      "truncated=%s truncated_reason=%s elapsed_seconds=%.2f"
      % (visited, perm_errors, excluded,
         "true" if truncated else "false", truncated_reason or "none", elapsed))
print("SCAN_TRUNCATED=%s" % ("true" if truncated else "false"))
print("SCAN_ERROR=%s" % (scan_error or "none"))
if truncated and not scan_error:
    print("  WARNING: scan hit its bound and was truncated; the top "
          "beyond the bound is UNKNOWN (not 'none found'). Position "
          "checks above still stand on their stated basis.")
if top_kind == "ambiguous_multiple":
    print("  WARNING: %d unrelated scenario-two outers found and no "
          "root pair; port-leasing authority is ambiguous and needs "
          "a ruling." % len(outers))
print("SCAN_TOP_KIND=%s" % top_kind)
print("SCAN_TOP_PATH=%s" % top_path)

# Dominance ruling (Douglas, 2026-12-20): a folder found by scan is
# NOT dominant merely for existing. An existing top is port-leasing
# authority only if its Orchestrator is running/healthy (health body
# bughub_root must match this candidate, so another install answering
# on the same port cannot impersonate it) or the user explicitly
# confirms it via BUGWORLD_CONFIRM_EXISTING_TOP=<path> (or =1 when
# exactly one candidate). Otherwise it is a stale-folder warning and
# a new install stands as its own dominant.
import datetime, json, urllib.request
def declared_port(kind, path):
    for rel in (".bughub/config/bughub.json", ".bughub/config.json"):
        try:
            c = json.load(open(os.path.join(path, rel)))
            p = (c.get("control") or {}).get("listen_port") or c.get("orchestrator_port")
            if p:
                return int(p)
        except Exception:
            pass
    yy = datetime.date.today().year % 100
    return 2000 + yy if kind == "root_pair" else 5000 + yy
def orchestrator_healthy(kind, path):
    port = declared_port(kind, path)
    try:
        with urllib.request.urlopen(
                "http://127.0.0.1:%d/bughub/v1/health" % port, timeout=2) as r:
            body = json.loads(r.read().decode("utf-8", "replace"))
    except Exception:
        return False, port
    want = os.path.normcase(os.path.abspath(os.path.join(path, ".bughub")))
    got = os.path.normcase(os.path.abspath(str(body.get("bughub_root") or "")))
    return (body.get("status") == "ok" and got == want), port
tops = [(k, p) for k, p in candidates if k in ("root_pair", "home_root", "scenario_two_outer")]
healthy = []
for kind, path in tops:
    ok, port = orchestrator_healthy(kind, path)
    print("SCAN_CANDIDATE_HEALTH=%s %s port=%d %s"
          % (kind, path, port, "healthy" if ok else "not-running"))
    if ok:
        healthy.append((kind, path))
    elif kind not in ("root_pair", "home_root"):
        print("  WARNING: stale Bug World folder at %s - its Orchestrator "
              "is not running/healthy, so it is NOT given dominance." % path)
confirm = os.environ.get("BUGWORLD_CONFIRM_EXISTING_TOP", "").strip()
confirmed = None
if confirm:
    if confirm == "1" and len(tops) == 1:
        confirmed = tops[0]
    else:
        for kind, path in tops:
            if os.path.normcase(os.path.abspath(confirm)) == os.path.normcase(os.path.abspath(path)):
                confirmed = (kind, path)
authority_kind, authority_path, authority_reason = "none", "", "none"
healthy_outers = [p for k, p in healthy if k == "scenario_two_outer"]
# Deterministic precedence (Douglas 2026-12-20): system-root position,
# then canonical home-root position, then explicit user confirmation,
# then exactly one healthy outer. Multiple healthy outers fail closed.
# Stale non-position folders never win; delete never auto-promotes one.
if roots_found:
    authority_kind, authority_path, authority_reason = "root_pair", roots_found[0], "root-position"
elif home_found:
    # Prefer bugworld_project_0 outer over naked home pair if both exist:
    # canonical sort puts home first, so choose the outer explicitly.
    _home_choice = [p for p in home_found if os.path.basename(p) == "bugworld_project_0"] or home_found
    authority_kind, authority_path, authority_reason = "home_root", _home_choice[0], "home-root-position"
elif confirmed:
    authority_kind, authority_path = confirmed
    authority_reason = "user-confirmed"
elif len(healthy_outers) == 1:
    authority_kind, authority_path, authority_reason = "scenario_two_outer", healthy_outers[0], "healthy"
elif len(healthy_outers) > 1:
    authority_kind, authority_reason = "ambiguous_healthy", "ambiguous-healthy"
elif tops:
    authority_reason = "stale-only"
print("SCAN_AUTHORITY_KIND=%s" % authority_kind)
print("SCAN_AUTHORITY_PATH=%s" % authority_path)
print("SCAN_AUTHORITY_REASON=%s" % authority_reason)
for kind, path in tops:
    _sel = bool(authority_path) and canon(path) == canon(authority_path)
    _why = authority_reason if _sel else ("position-outranked" if kind in ("root_pair", "home_root") else "healthy" if (kind, path) in healthy else "stale-not-running")
    print("SCAN_CANDIDATE_DECISION=%s|%s|%s|%s" % (path, kind, "selected" if _sel else "rejected", _why))
for kind, path in candidates:
    if kind in ("scenario_two_outer", "legacy_single_pair") and (kind, path) not in healthy:
        print("SCAN_STALE_CANDIDATE=%s|%s" % (kind, path))
EOF_MACHINE_SCAN
}

# Run the scan, print it, and record SCAN_TOP_KIND/SCAN_TOP_PATH.
# Skipped for child tenancies (parent already scanned).
run_machine_scan() {
    if [ "$CHILD_TENANCY" = "true" ] || [ "${BUGWORLD_SCAN_DONE:-}" = "1" ]; then
        log_info "Machine scan: skipped in child tenancy (parent scanned before install)."
        return 0
    fi
    log_section "WHOLE-MACHINE SCAN - TOP OF HIERARCHY / PORT-LEASING AUTHORITY"
    local _scan_out
    local _scan_file
    _scan_file="$(mktemp)"
    machine_scan | tee "$_scan_file"
    _scan_out="$(cat "$_scan_file")"
    rm -f "$_scan_file"  # output already streamed live by tee (RUN4)
    SCAN_TOP_KIND="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_TOP_KIND=//p' | tail -1)"
    SCAN_TOP_PATH="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_TOP_PATH=//p' | tail -1)"
    SCAN_AUTHORITY_KIND="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_AUTHORITY_KIND=//p' | tail -1)"
    SCAN_AUTHORITY_PATH="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_AUTHORITY_PATH=//p' | tail -1)"
    SCAN_AUTHORITY_REASON="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_AUTHORITY_REASON=//p' | tail -1)"
    SCAN_CANDIDATE_DECISIONS="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_CANDIDATE_DECISION=//p')"
    SCAN_STALE_CANDIDATES="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_STALE_CANDIDATE=//p')"
    SCAN_TRUNCATED="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_TRUNCATED=//p' | tail -1)"
    [ -n "$SCAN_TRUNCATED" ] || SCAN_TRUNCATED=false
    SCAN_ERROR="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_ERROR=//p' | tail -1)"
    [ "$SCAN_ERROR" = "none" ] && SCAN_ERROR=""
    _deep_err="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_DEEP_ERROR=//p' | tail -1)"
    [ -n "$_deep_err" ] && SCAN_ERROR="$_deep_err"
    # RUN12/13: shallow authentic proof dominates deep crash/truncate.
    _shallow="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_POSITION=\([^ ]*\) \(.*\) authentic$/\1 \2/p')"
    if [ -n "$_shallow" ]; then
        while read -r _sk _spath; do
            [ -n "${_spath:-}" ] || continue
            case "$_sk" in root_pair|home_root) _ck="$_sk" ;;
                *) if [ -d "$_spath/bugworld_project_1" ]; then _ck=scenario_two_outer; else _ck=legacy_single_pair; fi ;;
            esac
            case "
$SCAN_CANDIDATES
" in *" $_spath
"*) : ;; *) SCAN_CANDIDATES="${SCAN_CANDIDATES:+$SCAN_CANDIDATES
}$_ck $_spath" ;; esac
        done <<< "$_shallow"
    fi
    if [ -z "$SCAN_TOP_KIND" ]; then
        _root_line="$(printf '%s\n' "$SCAN_CANDIDATES" | sed -n 's/^root_pair //p' | head -1)"
        _home_line="$(printf '%s\n' "$SCAN_CANDIDATES" | sed -n 's/^home_root //p' | head -1)"
        if [ -n "$_root_line" ]; then SCAN_TOP_KIND=root_pair; SCAN_TOP_PATH="$_root_line"
        elif [ -n "$_home_line" ]; then SCAN_TOP_KIND=home_root; SCAN_TOP_PATH="$_home_line"
        elif [ -n "$SCAN_ERROR" ]; then SCAN_TOP_KIND=unknown_scan_error
        elif [ "$SCAN_TRUNCATED" = "true" ]; then SCAN_TOP_KIND=unknown_truncated
        else SCAN_TOP_KIND=unknown_scan_error; SCAN_ERROR="scan produced no verdict"; fi
    fi
    if [ -z "$SCAN_AUTHORITY_PATH" ]; then
        case "$SCAN_TOP_KIND" in
            root_pair) SCAN_AUTHORITY_KIND=root_pair; SCAN_AUTHORITY_PATH="$SCAN_TOP_PATH"; SCAN_AUTHORITY_REASON=root-position ;;
            home_root) SCAN_AUTHORITY_KIND=home_root; SCAN_AUTHORITY_PATH="$SCAN_TOP_PATH"; SCAN_AUTHORITY_REASON=home-root-position ;;
        esac
    fi
    # Douglas ruling 2026-12-20: existence is not dominance. Only a
    # healthy running Orchestrator, or explicit user confirmation
    # (BUGWORLD_CONFIRM_EXISTING_TOP), makes an existing top the
    # port-leasing authority; stale folders are warnings only.
    case "$SCAN_AUTHORITY_REASON" in
        root-position|home-root-position|healthy|user-confirmed) log_info "Scan verdict: existing top at $SCAN_AUTHORITY_PATH ($SCAN_AUTHORITY_KIND, $SCAN_AUTHORITY_REASON) is the port-leasing authority." ;;
        ambiguous_healthy) log_warn "Scan verdict: multiple healthy scenario-two outers - authority ambiguous." ;;
        stale-only) log_warn "Scan verdict: stale Bug World folder(s) found but none running/healthy or user-confirmed - NOT given dominance; a new install stands as its own dominant." ;;
        *) if [ -n "$SCAN_ERROR" ]; then log_warn "Scan verdict: UNKNOWN - the deep scan stopped early ($SCAN_ERROR) and no shallow top was proven. This is not proof that no top exists; no dominance is claimed."; elif [ "$SCAN_TRUNCATED" = "true" ] || [ "$SCAN_TOP_KIND" = "unknown_truncated" ]; then log_warn "Scan verdict: UNKNOWN beyond the scan bound (truncated) - this is not proof that no top exists. Position checks above stand on their stated basis; an undiscovered top may exist outside the bound."; elif [ "$SCAN_TOP_KIND" = "none" ]; then log_info "Scan verdict: no existing top found (scan completed within its bound)."; else log_warn "Scan verdict: UNKNOWN ($SCAN_TOP_KIND) - no dominance is claimed."; fi ;;
    esac
}

# Optional stale-folder deletion (Douglas 2026-12-20): fixed dominance
# rule; deletion is a separate choice. Default keep. Interactive runs
# are offered each verified stale outer/pair, typed phrase per folder.
# Non-interactive runs delete only paths named exactly in
# BUGWORLD_DELETE_STALE_TOPS (';'-separated). Never root/home-root,
# healthy, authority, ancestor, or current target. Reversible trash.
offer_delete_stale_folders() {
    local _target="$1" _line _kind _path _explicit _answer _trash _dest
    [ -n "$SCAN_STALE_CANDIDATES" ] || return 0
    while IFS='|' read -r _kind _path; do
        [ -n "$_path" ] || continue
        case "$_target" in "$_path"|"$_path"/*) STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|kept|protected-ancestor-or-target"; continue;; esac
        case "$_path" in "$_target"/*) STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|kept|protected-inside-target"; continue;; esac
        if [ "$_path" = "$SCAN_AUTHORITY_PATH" ]; then
            STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|kept|protected-authority"; continue
        fi
        _explicit=false
        case ";${BUGWORLD_DELETE_STALE_TOPS:-};" in *";$_path;"*) _explicit=true;; esac
        if [ "$_explicit" != "true" ]; then
            if [ -t 0 ] && [ "${BUGWORLD_OFFER_DELETE_STALE:-1}" != "0" ]; then
                printf 'Stale Bug World folder found: %s\nType DELETE STALE FOLDER to move it to Trash, or press Enter to keep it: ' "$_path" >&2
                read -r _answer || _answer=""
                [ "$_answer" = "DELETE STALE FOLDER" ] || { STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|kept|default-keep"; continue; }
            else
                STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|kept|default-keep"; continue
            fi
        fi
        if command -v gio >/dev/null 2>&1 && gio trash "$_path" 2>/dev/null; then
            log_ok "Stale folder moved to Trash (reversible): $_path"
            STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|deleted|trash"
        else
            _trash="${XDG_DATA_HOME:-$HOME/.local/share}/Trash/files"
            mkdir -p "$_trash" && _dest="$_trash/$(basename "$_path").bugworld-stale-$(date +%Y%m%d%H%M%S)-$$" && mv "$_path" "$_dest" && {
                log_ok "Stale folder moved to Trash (reversible): $_path -> $_dest"
                STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|deleted|trash"
            } || { log_warn "Could not trash stale folder; kept: $_path"; STALE_FOLDER_DECISIONS="${STALE_FOLDER_DECISIONS}
$_path|kept|trash-failed"; }
        fi
    done <<EOF_STALE
$SCAN_STALE_CANDIDATES
EOF_STALE
    export BUGWORLD_STALE_FOLDER_DECISIONS="$STALE_FOLDER_DECISIONS"
}

# ---------------------------------------------------------------------------
# EXISTING ROOT PAIR (RUN4, Douglas 2026-12-20; parity with the .ps1):
# dbug + .bughub already at the root with services stopped must not
# exit 0 doing nothing. Interactive menu, safest default first:
#   [1] Start services (Enter default; logs/pid files only)
#   [2] Repair (fresh codes; missing created, existing preserved)
#   [3] Overwrite (as repair + generated code/config/pages refreshed;
#       .secrets and databases never overwritten)
#   [4] Delete-and-reinstall (interactive only, explicit typed phrase;
#       never non-interactive or by option/environment)
#   [Q] Quit, change nothing
# Non-interactive defaults to start, or --existing-root-action /
# BUGWORLD_EXISTING_ROOT_ACTION (start|repair|overwrite only).
# ---------------------------------------------------------------------------
health_url_ok() {
    curl -fsS --max-time 2 "$1" >/dev/null 2>&1
}
# Pid files must tell the truth (Dbug forensic ruling 2026-12-21):
# after a server health check passes, resolve the ACTUAL listening
# PID for its port and rewrite the pid file if it differs (logging
# the correction). ss -tlnp parsing, lsof fallback; if neither is
# available (or no PID is visible) the pid file is left as-is.
# This NEVER fails the install.
listening_pid_for_port() {
    local _port="$1" _pid=""
    if command -v ss >/dev/null 2>&1; then
        _pid="$(ss -tlnp 2>/dev/null | awk -v p=":$_port" '$4 ~ p"$" { if (match($0, /pid=[0-9]+/)) { print substr($0, RSTART + 4, RLENGTH - 4); exit } }')" || _pid=""
    fi
    if [ -z "$_pid" ] && command -v lsof >/dev/null 2>&1; then
        _pid="$(lsof -nP -iTCP:"$_port" -sTCP:LISTEN -t 2>/dev/null | head -n 1)" || _pid=""
    fi
    printf '%s' "$_pid"
}
reconcile_pid_file() {
    # reconcile_pid_file <label> <port> <pid-file>
    local _label="$1" _port="$2" _pid_file="$3" _actual="" _recorded=""
    [ -n "$_port" ] && [ -n "$_pid_file" ] || return 0
    _actual="$(listening_pid_for_port "$_port")" || _actual=""
    [ -n "$_actual" ] || return 0
    if [ -f "$_pid_file" ]; then
        _recorded="$(cat "$_pid_file" 2>/dev/null)" || _recorded=""
    fi
    if [ "$_recorded" != "$_actual" ]; then
        mkdir -p "$(dirname "$_pid_file")" 2>/dev/null || true
        if printf '%s' "$_actual" > "$_pid_file" 2>/dev/null; then
            log_info "Pid file corrected for $_label on port $_port: ${_recorded:-none} -> $_actual ($_pid_file)."
        fi
    fi
    return 0
}
# Print existing pair info as key=value lines from runtime config,
# falling back to services_manifest.json pts paths, then canonical.
# ---------------------------------------------------------------------------
# Option B workspace-config relocation (Dbug ruling 2026-12-21): there
# is NO dbug/workspace/config directory. The authoritative runtime
# config (bugworld_runtime.json + bugworld-runtime.js mirror;
# JSON snake_case / JS hyphens, Dbug naming ruling 2026-12-21) and
# the PSP cascade
# resolvers (psp_cascade.py / psp-cascade.js) live together in
# dbug/workspace/sessions/<GUID_BA>/<ENV>/config - the GUID_BA (pair /
# Bugworld) session config, beside guid_ca.json / identity.json /
# services_manifest.json. Generated index/dashboard/tutorials pages
# bake that relative sessions path in at install time (pages are no
# longer generic across installs; whole-tree transplant still works).
# A reader that knows the pair/workspace but not GUID_BA (existing-root
# check, index writer in the scenario-two parent, link check, delete)
# scans sessions/*/*/config/bugworld_runtime.json, preferring an
# Orchestrator-port match, then the newest file (a repair writes a
# fresh session; older sessions may be stale). The pre-rename
# bugworld-runtime.json name in sessions/ and the pre-Option-B
# workspace/config location is a READ-ONLY legacy fallback for finding
# an old install's ports; the installer never creates it, and a
# repair/overwrite over an old-layout pair migrates it away (known
# installer files removed, folder removed once empty; unknown files
# are named and left, never silently deleted). Parity with the .ps1
# Find-RuntimeConfigPath / Remove-LegacyWorkspaceConfig.
# ---------------------------------------------------------------------------
find_runtime_config() {
    # find_runtime_config <workspace> [orchestrator-port] -> path or empty
    python3 - "$1" "${2:-0}" <<'EOF_FIND_RUNTIME'
import glob, json, os, sys
ws, orch = sys.argv[1], int(sys.argv[2] or 0)
cands = []
# New name first; pre-rename bugworld-runtime.json is a read-only
# legacy fallback so old installs remain detectable.
for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
    for path in glob.glob(os.path.join(ws, "sessions", "*", "*", "config",
                                       _name)):
        try:
            data = json.load(open(path, encoding="utf-8"))
        except Exception:
            continue
        cands.append((path, data))
if cands:
    # Newest wins (a repair writes a fresh session; older sessions
    # may be stale), among Orchestrator-port matches first.
    cands.sort(key=lambda item: os.path.getmtime(item[0]))
    if orch:
        for path, data in reversed(cands):
            if int((data.get("ports") or {}).get("orchestrator") or 0) == orch:
                print(path); raise SystemExit
    print(cands[-1][0]); raise SystemExit
# Legacy pre-Option-B location + pre-rename name (read-only).
legacy = os.path.join(ws, "config", "bugworld-runtime.json")
if os.path.isfile(legacy):
    print(legacy)
EOF_FIND_RUNTIME
}
remove_legacy_workspace_config() {
    # remove_legacy_workspace_config <workspace>
    local _legacy_dir="$1/config" _known _remaining
    [ -d "$_legacy_dir" ] || return 0
    # Known installer files in the legacy folder (pre-rename JSON
    # name included; bugworld_runtime.json listed too so a stray
    # copy there is still cleaned by migration, never created).
    for _known in bugworld-runtime.json bugworld_runtime.json bugworld-runtime.js psp_cascade.py psp-cascade.js; do
        rm -f -- "$_legacy_dir/$_known"
    done
    rm -rf -- "$_legacy_dir/__pycache__"
    _remaining="$(ls -A "$_legacy_dir" 2>/dev/null)"
    if [ -z "$_remaining" ]; then
        rmdir "$_legacy_dir" 2>/dev/null || true
        if [ ! -d "$_legacy_dir" ]; then
            log_ok "Option B migration: legacy dbug/workspace/config removed; runtime config now lives in sessions/<GUID_BA>/<ENV>/config."
        fi
    else
        log_warn "Option B migration: legacy dbug/workspace/config still holds unknown file(s) and was left in place (nothing unknown is deleted): $(printf '%s' "$_remaining" | tr '\n' ' '). The authoritative runtime config is in sessions/<GUID_BA>/<ENV>/config; remove the legacy folder by hand once you have checked those files."
    fi
}
existing_root_info() {
    python3 - "$1" "$BUGWORLD_YEAR" <<'EOF_EXISTING_INFO'
import glob, json, os, sys
root, year = sys.argv[1], int(sys.argv[2])
info = {"orch": year, "ubi": 2005, "uci": 2004, "ubi_pts": "", "uci_pts": "",
        "guid_ba": "", "guid_ca": ""}
# Option B: sessions/<GUID_BA>/<ENV>/config, preferring the pair's
# Orchestrator port from .bughub/config/bughub.json, then newest;
# pre-Option-B workspace/config is a read-only legacy fallback.
_orch_hint = 0
try:
    _orch_hint = int(json.load(open(os.path.join(
        root, ".bughub/config/bughub.json")))["control"]["listen_port"])
except Exception:
    pass
_cands = []
# New name first; pre-rename bugworld-runtime.json = legacy fallback.
for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
    for _p in glob.glob(os.path.join(root, "dbug/workspace/sessions", "*", "*",
                                     "config", _name)):
        try:
            _cands.append((_p, json.load(open(_p))))
        except Exception:
            pass
runtime_path = None
_cands.sort(key=lambda item: os.path.getmtime(item[0]))
for _p, _d in reversed(_cands):  # newest Orchestrator-port match wins
    if _orch_hint and int((_d.get("ports") or {}).get("orchestrator") or 0) == _orch_hint:
        runtime_path = _p; break
if runtime_path is None and _cands:
    runtime_path = _cands[-1][0]
if runtime_path is None:
    # Legacy pre-Option-B location + pre-rename name (read-only).
    runtime_path = os.path.join(root, "dbug/workspace/config/bugworld-runtime.json")
try:
    runtime = json.load(open(runtime_path))
    ports = runtime.get("ports") or {}
    info["orch"] = int(ports.get("orchestrator") or info["orch"])
    info["ubi"] = int(ports.get("unelevated_ubi") or info["ubi"])
    info["uci"] = int(ports.get("unelevated_uci") or info["uci"])
    info["guid_ba"] = runtime.get("guid_ba") or ""
    info["guid_ca"] = runtime.get("guid_ca") or ""
    nodes = runtime.get("nodes") or {}
    for key, field in (("unelevated_ubi", "ubi_pts"), ("unelevated_uci", "uci_pts")):
        rel = (nodes.get(key) or {}).get("pts_relative")
        if rel:
            info[field] = os.path.join(root, rel)
except Exception:
    pass
if not info["ubi_pts"] or not info["uci_pts"]:
    for manifest_path in glob.glob(os.path.join(
            root, "dbug/workspace/sessions/**/services_manifest.json"), recursive=True):
        try:
            manifest = json.load(open(manifest_path))
        except Exception:
            continue
        for srv in manifest.get("running_servers") or []:
            if srv.get("node") == "UBI" and srv.get("pts_path") and not info["ubi_pts"]:
                info["ubi_pts"] = srv["pts_path"] if os.path.isabs(srv["pts_path"]) else os.path.join(root, srv["pts_path"])
            if srv.get("node") == "UCI" and srv.get("pts_path") and not info["uci_pts"]:
                info["uci_pts"] = srv["pts_path"] if os.path.isabs(srv["pts_path"]) else os.path.join(root, srv["pts_path"])
for key in ("orch", "ubi", "uci", "ubi_pts", "uci_pts", "guid_ba", "guid_ca"):
    print("%s=%s" % (key, info[key]))
EOF_EXISTING_INFO
}
start_existing_root_services() {
    local _root="$1" _orch="$2" _ubi="$3" _uci="$4" _ubi_pts="$5" _uci_pts="$6" _gba="$7" _gca="$8"
    local _hub="$_root/.bughub" _all_ok=true _attempt _started _bound
    mkdir -p "$_hub/logs" "$_hub/runtime"
    if health_url_ok "http://127.0.0.1:$_orch/bughub/v1/health"; then
        log_ok "Orchestrator already answers on $_orch."
        reconcile_pid_file "Orchestrator" "$_orch" "$_hub/runtime/orchestrator.pid"
    elif [ ! -f "$_hub/src/main.js" ]; then
        log_warn "Cannot start Orchestrator: $_hub/src/main.js is missing. Choose Repair to create missing files."
        _all_ok=false
    else
        ( cd "$_hub/src" || exit 1
          BUGHUB_ROOT="$_hub" setsid nohup node main.js < /dev/null > "$_hub/logs/orchestrator.log" 2>&1 &
          printf '%s' "$!" > "$_hub/runtime/orchestrator.pid" )
        _started=false
        for _attempt in $(seq 1 30); do
            if health_url_ok "http://127.0.0.1:$_orch/bughub/v1/health"; then _started=true; break; fi
            sleep 1
        done
        if [ "$_started" = "true" ]; then
            log_ok "Orchestrator started and answers on $_orch."
            reconcile_pid_file "Orchestrator" "$_orch" "$_hub/runtime/orchestrator.pid"
        else log_warn "Orchestrator did not answer on $_orch within 30 seconds; see $_hub/logs/orchestrator.log."; _all_ok=false; fi
    fi
    local _label _port _pts _env_name _pid_name _log_name
    for _spec in "UBI|$_ubi|$_ubi_pts|BUGWORLD_UBI_PORT|ubi-server.pid|ubi-server.log" \
                 "UCI|$_uci|$_uci_pts|BUGWORLD_UCI_PORT|uci-server.pid|uci-server.log"; do
        IFS='|' read -r _label _port _pts _env_name _pid_name _log_name <<EOF_SPEC
$_spec
EOF_SPEC
        if health_url_ok "http://127.0.0.1:$_port/health"; then
            log_ok "Unelevated $_label already answers HTTP /health on $_port."
            reconcile_pid_file "unelevated $_label" "$_port" "$_hub/runtime/$_pid_name"
            continue
        fi
        if [ -z "$_pts" ] || [ ! -f "$_pts" ]; then
            log_warn "Cannot start unelevated $_label: its server.py was not found from the runtime config/manifest. Choose Repair to materialise it."
            _all_ok=false
            continue
        fi
        env "$_env_name=$_port" BUGWORLD_NODE_ROLE="$_label" BUGWORLD_ORCHESTRATOR_PORT="$_orch" \
            GUID_BA="$_gba" GUID_CA="$_gca" \
            BUGWORLD_HEARTBEAT_SECONDS="${BUGWORLD_HEARTBEAT_SECONDS:-15}" \
            setsid nohup python3 -u "$_pts" < /dev/null > "$_hub/logs/$_log_name" 2>&1 &
        printf '%s' "$!" > "$_hub/runtime/$_pid_name"
        _bound=""
        for _attempt in $(seq 1 30); do
            if [ -f "$_hub/logs/$_log_name" ]; then
                _bound="$(grep -o 'listening on 127.0.0.1:[0-9]*' "$_hub/logs/$_log_name" | head -n 1 | sed 's/.*://')" || true
                [ -n "$_bound" ] && break
            fi
            sleep 1
        done
        [ -n "$_bound" ] || _bound="$_port"
        _started=false
        for _attempt in $(seq 1 30); do
            if health_url_ok "http://127.0.0.1:$_bound/health"; then _started=true; break; fi
            sleep 1
        done
        if [ "$_started" = "true" ]; then
            log_ok "Unelevated $_label started and answers HTTP /health on bound port $_bound."
            reconcile_pid_file "unelevated $_label" "$_bound" "$_hub/runtime/$_pid_name"
        else log_warn "Unelevated $_label did not answer HTTP /health on bound port $_bound within 30 seconds; see $_hub/logs/$_log_name. (An older framed-TCP-only server.py cannot answer /health; choose Repair or Overwrite.)"; _all_ok=false; fi
    done
    [ "$_all_ok" = "true" ]
}
# Returns 0 = proceed with install flow, 1 = done (nothing more to do).
resolve_existing_root_pair() {
    local _root="$1" _info _orch _ubi _uci _ubi_pts _uci_pts _gba _gca
    _info="$(existing_root_info "$_root")"
    _orch="$(printf '%s\n' "$_info" | sed -n 's/^orch=//p')"
    _ubi="$(printf '%s\n' "$_info" | sed -n 's/^ubi=//p')"
    _uci="$(printf '%s\n' "$_info" | sed -n 's/^uci=//p')"
    _ubi_pts="$(printf '%s\n' "$_info" | sed -n 's/^ubi_pts=//p')"
    _uci_pts="$(printf '%s\n' "$_info" | sed -n 's/^uci_pts=//p')"
    _gba="$(printf '%s\n' "$_info" | sed -n 's/^guid_ba=//p')"
    _gca="$(printf '%s\n' "$_info" | sed -n 's/^guid_ca=//p')"
    local _orch_ok=false _ubi_ok=false _uci_ok=false
    health_url_ok "http://127.0.0.1:$_orch/bughub/v1/health" && _orch_ok=true
    health_url_ok "http://127.0.0.1:$_ubi/health" && _ubi_ok=true
    health_url_ok "http://127.0.0.1:$_uci/health" && _uci_ok=true
    log_info "Existing root pair health: Orchestrator $_orch $([ "$_orch_ok" = "true" ] && echo answering || echo 'not answering'); unelevated UBI $_ubi $([ "$_ubi_ok" = "true" ] && echo answering || echo 'not answering'); unelevated UCI $_uci $([ "$_uci_ok" = "true" ] && echo answering || echo 'not answering')."
    if [ "$_orch_ok" = "true" ] && [ "$_ubi_ok" = "true" ] && [ "$_uci_ok" = "true" ]; then
        log_ok "All three root services are already running. Nothing will be changed."
        return 1
    fi
    local _forced="${EXISTING_ROOT_ACTION:-${BUGWORLD_EXISTING_ROOT_ACTION:-}}"
    case "$_forced" in
        ""|start|repair|overwrite) ;;
        *) log_fatal "Existing-root action '$_forced' is not allowed by option/environment (start, repair or overwrite only; delete-and-reinstall is interactive typed-phrase only). Nothing has been changed." ;;
    esac
    local _interactive=false
    if [ -t 0 ] && [ "${BUGWORLD_NONINTERACTIVE:-}" != "1" ]; then _interactive=true; fi
    while true; do
        local _action="$_forced" _choice=""
        if [ -z "$_action" ]; then
            if [ "$_interactive" != "true" ]; then
                _action="start"
                log_info "Non-interactive run: defaulting to the safest option, start services (delete is never offered non-interactively)."
            else
                log_section "EXISTING ROOT PAIR - WHAT WOULD YOU LIKE TO DO?"
                printf '%s\n' "  [1] Start services (safest; Enter default - changes no files except logs/pid files)" >&2
                printf '%s\n' "  [2] Repair (fresh tenancy codes; missing files created, existing files preserved)" >&2
                printf '%s\n' "  [3] Overwrite (as repair, plus generated code/config/pages refreshed; secrets and databases preserved)" >&2
                printf '%s\n' "  [4] Delete-and-reinstall (deletes dbug and .bughub at the root; typed phrase required)" >&2
                printf '%s\n' "  [Q] Quit, change nothing" >&2
                printf 'Choice (press Enter for 1, start services): ' >&2
                read -r _choice || _choice="Q"
                case "$_choice" in
                    ""|1) _action="start" ;;
                    2) _action="repair" ;;
                    3) _action="overwrite" ;;
                    4) _action="delete" ;;
                    Q|q) _action="quit" ;;
                    *) log_warn "Please choose 1, 2, 3, 4 or Q."; continue ;;
                esac
            fi
        fi
        case "$_action" in
            quit)
                log_info "Nothing has been changed."
                return 1 ;;
            start)
                if start_existing_root_services "$_root" "$_orch" "$_ubi" "$_uci" "$_ubi_pts" "$_uci_pts" "$_gba" "$_gca"; then
                    log_ok "Existing root services are running. Nothing else has been changed."
                    return 1
                fi
                log_warn "Start services did not bring all three services up."
                if [ "$_interactive" = "true" ] && [ -z "$_forced" ]; then continue; fi
                EXISTING_ROOT_START_FAILED=true
                return 1 ;;
        esac
        # repair / overwrite / delete need services stopped.
        _orch_ok=false; _ubi_ok=false; _uci_ok=false
        health_url_ok "http://127.0.0.1:$_orch/bughub/v1/health" && _orch_ok=true
        health_url_ok "http://127.0.0.1:$_ubi/health" && _ubi_ok=true
        health_url_ok "http://127.0.0.1:$_uci/health" && _uci_ok=true
        if [ "$_orch_ok" = "true" ] || [ "$_ubi_ok" = "true" ] || [ "$_uci_ok" = "true" ]; then
            log_warn "Some root services are answering. Stop them first (installer menu [2] Delete stops recorded services, or stop the pid files under .bughub/runtime), then run Install again for repair/overwrite/delete-and-reinstall."
            if [ "$_interactive" = "true" ] && [ -z "$_forced" ]; then continue; fi
            log_fatal "Refusing repair/overwrite/delete while root services are answering. Nothing has been changed."
        fi
        case "$_action" in
            repair)
                log_ok "Repair chosen: existing files will be preserved, missing files created, fresh tenancy codes generated."
                return 0 ;;
            overwrite)
                OVERWRITE_GENERATED=true
                log_ok "Overwrite chosen: generated code/config/pages will be refreshed; .secrets and databases will not be overwritten."
                return 0 ;;
            delete)
                [ "$_interactive" = "true" ] || log_fatal "Delete-and-reinstall is interactive only. Nothing has been changed."
                log_warn "This will permanently delete exactly these two folders and everything in them:"
                printf '    %s\n    %s\n' "$_root/dbug" "$_root/.bughub" >&2
                printf 'Type DELETE ROOT PAIR AND REINSTALL to delete and reinstall, or press Enter to go back: ' >&2
                local _phrase=""
                read -r _phrase || _phrase=""
                if [ "$_phrase" != "DELETE ROOT PAIR AND REINSTALL" ]; then
                    log_info "Typed phrase did not match; nothing has been deleted."
                    _forced=""
                    continue
                fi
                rm -rf "$_root/dbug" "$_root/.bughub"
                if [ -e "$_root/dbug" ] || [ -e "$_root/.bughub" ]; then
                    log_fatal "The root pair folders could not be fully deleted. Stop and look before reinstalling."
                fi
                log_ok "Root pair deleted. A fresh scenario-one install will now proceed."
                return 0 ;;
        esac
    done
}

resolve_fork() {
    resolve_bugworld_year
    if [ "$CHILD_TENANCY" = "true" ]; then
        # Internal per-pair run: roots and ports were given by the parent.
        validate_install_roots
        return 0
    fi
    run_machine_scan
    if [ "$MACHINE_SCAN_ONLY" = "true" ]; then
        log_ok "Machine scan complete. Nothing has been changed."
        exit 0
    fi
    if [ -n "$CHECK_PROJECT_PATH" ]; then
        # Report-only: structural look-up/look-down, renamed top folder OK.
        CHECK_PROJECT_PATH="${CHECK_PROJECT_PATH%/}"
        [ -d "$CHECK_PROJECT_PATH" ] || log_fatal "No folder at $CHECK_PROJECT_PATH to check. Nothing has been changed."
        pair_at "$CHECK_PROJECT_PATH" || log_fatal "$CHECK_PROJECT_PATH holds no sibling pair (.bughub/dbug), so it is not a Bugworld project top folder. Nothing has been changed."
        log_section "HIERARCHY CHECK - $CHECK_PROJECT_PATH"
        log_info "Top folder name: $(basename "$CHECK_PROJECT_PATH") (name does not matter; shape decides)."
        hierarchy_report "$CHECK_PROJECT_PATH" ""
        log_ok "Hierarchy check complete. Nothing has been changed."
        exit 0
    fi
    if [ -z "$FORK_MODE" ]; then
        local _answer=""
        log_section "THE FORK - WHERE WILL BUGWORLD LIVE?" >&2
        log_info "Scenario one (preferred): install the sibling pair (.bughub + dbug) at the root of this machine." >&2
        log_info "  Orchestrator on $BUGWORLD_YEAR, unelevated UBI straight to canonical 2005." >&2
        log_info "Scenario two: you cannot, or do not wish to, install at the root." >&2
        log_info "  bugworld_project_0 (renameable) at a location you choose, 2-10 flat sibling instances (minimum two), 5000-series ports." >&2
        # B03: one word, one meaning. Enter = scenario two (listed
        # first, recommended); ROOT = scenario one. YES/Y/NO/garbage
        # re-prompt, never silently map to either scenario.
        while :; do
            printf 'Press Enter for scenario two (chosen location, recommended), or type ROOT for scenario one at the root: ' >&2
            if ! read -r _answer; then
                log_fatal "No answer was given at the fork, so no install was started. Nothing has been changed."
            fi
            case "$_answer" in
                "") FORK_MODE="non-root"; break ;;
                ROOT|root) FORK_MODE="root"; break ;;
                *) log_warn "Please press Enter for scenario two (chosen location), or type ROOT for scenario one at the root. (YES is not an answer here.)" >&2 ;;
            esac
        done
    fi
    if [ "$FORK_MODE" = "root" ]; then
        ROOT_PARENT="${ROOT_PARENT%/}"; [ -n "$ROOT_PARENT" ] || ROOT_PARENT="/"
        if [ "$ROOT_PARENT" = "/" ]; then
            DBUG_ROOT="/dbug"; BUGHUB_ROOT="/.bughub"
        else
            DBUG_ROOT="$ROOT_PARENT/dbug"; BUGHUB_ROOT="$ROOT_PARENT/.bughub"
        fi
        ALLOW_OUTSIDE_HOME=true
        validate_install_roots
        HIERARCHY_ROLE="dominant"; SENIORITY_RANK=0
        DOMINANT_BUGHUB_ROOT="$BUGHUB_ROOT"; PARENT_BUGHUB_ROOT=""
        if [ "$HIERARCHY_CHECK" = "true" ]; then
            log_section "HIERARCHY CHECK - ROOT PAIR AT $ROOT_PARENT"
            if pair_at "$ROOT_PARENT"; then
                log_info "Root pair present at $ROOT_PARENT: it is the top/most senior dominant (number one boss)."
            else
                log_info "No root pair at $ROOT_PARENT yet: installing here would make it the dominant central hub."
            fi
            hierarchy_report "$ROOT_PARENT" "dominant"
            if pair_at "$ROOT_PARENT/bugworld_project_0"; then
                log_info "  look-down: project at $ROOT_PARENT/bugworld_project_0 is a subsidiary of this root dominant."
            fi
            log_ok "Hierarchy check complete. Nothing has been changed."
            exit 0
        fi
        if [ "$SCAN_AUTHORITY_KIND" = "scenario_two_outer" ]; then
            log_warn "Scan found healthy/confirmed scenario-two top at $SCAN_AUTHORITY_PATH; installing a root pair makes the root the new top / port-leasing authority and that outer its subsidiary in principle (its manifest will be stale - flagged, no demotion protocol yet)."
        elif [ "$SCAN_AUTHORITY_REASON" = "stale-only" ]; then
            log_warn "Scan found stale Bug World folder(s) only; none is given dominance over this root install."
        fi
        # Script test: does the pair already exist at the root?
        if [ -e "$DBUG_ROOT" ] && [ -e "$BUGHUB_ROOT" ]; then
            log_section "ALREADY INSTALLED AT THE ROOT"
            log_info "dbug and .bughub already exist at $ROOT_PARENT - scenario one is already in place."
            if resolve_existing_root_pair "$ROOT_PARENT"; then
                log_info "Continuing with the scenario-one install flow at the root."
            else
                if [ "$EXISTING_ROOT_START_FAILED" = "true" ]; then
                    log_fatal "Existing root services could not all be started. Nothing else was changed; run Install interactively and choose Repair or Overwrite, or check the logs under .bughub/logs."
                fi
                exit 0
            fi
        elif [ -e "$DBUG_ROOT" ] || [ -e "$BUGHUB_ROOT" ]; then
            log_warn "Only half of the root pair exists at $ROOT_PARENT; the missing half will be rebuilt."
        fi
        ORCHESTRATOR_PORT="$BUGWORLD_YEAR"
        UBI_PORT=2005
        UCI_PORT=2004
        REQUESTED_ORCHESTRATOR_PORT="$ORCHESTRATOR_PORT"
        REQUESTED_UBI_PORT="$UBI_PORT"
        SENIORITY="${SENIORITY:-root}"
        ORCHESTRATOR_PORT="$(dbpa_resolve "$ORCHESTRATOR_PORT" "Bughub Orchestrator")"
        UBI_PORT="$(dbpa_resolve "$UBI_PORT" "unelevated UBI")"
        UCI_PORT="$(dbpa_resolve "$UCI_PORT" "unelevated UCI")"
        DOMINANT_ORCHESTRATOR_PORT="$ORCHESTRATOR_PORT"
        log_info "Scenario one: root pair at $ROOT_PARENT, Orchestrator $ORCHESTRATOR_PORT, unelevated UBI $UBI_PORT."
        log_info "Hierarchy: this root .bughub is the most senior dominant (central hub); it leases/releases ports."
        hierarchy_report "$ROOT_PARENT" "dominant"
    fi
    # Non-root questions (location / name / count) are asked after
    # username and ENV, in resolve_project_questions below, so the
    # question order is: fork, username, ENV, location, name, count,
    # confirmation.
}
resolve_fork

# ---------------------------------------------------------------------------
# (Prerequisite checks live at the top of the script now — they run
# before anything else, so a missing tool is caught before any work
# begins. See the DEPENDENCY CHECK above.)
# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
# GUID generation — port of New-Fsc62Identifier (install_new_bugworld.ps1).
# 16 crypto-random bytes (128-bit entropy), read as an unsigned
# little-endian integer (the .ps1 appends a zero byte to force unsigned;
# Python ints are arbitrary precision, so the plain little-endian value
# is identical), converted to base 63 by repeated division: 22 digits,
# each digit indexing the FSC62+ alphabet [a-z, 0-9, A-Z, -]. Exactly 22
# digits are always emitted, even once the value reaches zero (digit 'a').
# Alphabet order verified identical to Douglas's stated order
# (install_new_bugworld.ps1 line 64). This method has NO uppercase
# guarantee; validity is enforced by regenerating until the base name
# satisfies the SPAS-30 DERIVED rule (S-02/S-03). It replaces the
# char-picking method of initialize_ipo_regime.ps1 (New-Fsc62Identity).
# ---------------------------------------------------------------------------
new_fsc62_identifier() {
    python3 - <<'EOF_GUIDGEN'
import secrets

alphabet = "abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-"
value = int.from_bytes(secrets.token_bytes(16), "little")
digits = []
for _ in range(22):
    value, remainder = divmod(value, 63)
    digits.append(alphabet[remainder])
code = "".join(digits)
assert len(code) == 22
print(code)
EOF_GUIDGEN
}

test_fsc62_identifier() {
    local _identity="$1"
    local _length="${2:-22}"
    [ "${#_identity}" -eq "$_length" ] || return 1
    case "$_identity" in
        *[!a-zA-Z0-9-]*) return 1 ;;
    esac
    return 0
}

# ---------------------------------------------------------------------------
# Resolve GUIDs (R-02, corrected 2026-12-07 ~19:53 GMT; node-type
# correction Dbug 2026-12-16, R-12 / OPEN-V22-5).
# GUID_A, GUID_B and GUID_C are GENERATED FRESH on every run from 128-bit
# entropy via the base-63 conversion above. GUID_BA and GUID_CA are then
# the first 11 characters of GUID_B and GUID_C respectively. There are no
# --guid-ba / --guid-ca options and no default GUID values anywhere in
# this script: eDE47BT-H6v and ayDxEiEh0dN were WORKED EXAMPLES ONLY.
# Generation applies NO character-mix filter and NO regeneration: the
# old filter (uppercase or numeral, from the withdrawn invented openid
# rule) is removed, because filtering/regenerating would silently
# condition the GUID distribution. Instead GUID_BA is classified after
# generation: uppercase present => superid; all digits => id; any other
# mix => node type UNDEFINED, and this draft stops before creating this
# tenancy (OPEN-V22-5, flagged for Dbug's ruling before hard-lock).
# GUID_CA is not classified (OPEN: whether the same derivation applies
# to the client node is not yet defined).
# ---------------------------------------------------------------------------
# node_type_for_guid: NEVER-BLOCK classification (OPEN-V22-5 closed by
# Dbug ruling 2026-12-19: GUID character-mix classification never stops or
# blocks install; classify to the appropriate type and build the PTS).
# Deterministic character-mix rules, identical in shell, embedded Python
# PTS builder and the .ps1: uppercase letter present => superid; all
# digits => id; lowercase/dash with at least one digit => openid;
# lowercase/dash only => alias. (agent is the PARAM/admin-side node type,
# not produced from a GUID character mix.) Explicit character classes so
# the test is identical in every locale. Always prints a type, always
# returns 0.
node_type_for_guid() {
    if [[ "$1" =~ [ABCDEFGHIJKLMNOPQRSTUVWXYZ] ]]; then
        printf '%s' "superid"; return 0
    fi
    if [[ "$1" =~ ^[0123456789]+$ ]]; then
        printf '%s' "id"; return 0
    fi
    if [[ "$1" =~ [0123456789] ]]; then
        printf '%s' "openid"; return 0
    fi
    printf '%s' "alias"; return 0
}
# Back-compatible name (older comments/tests refer to it).
node_type_for_guid_ba() { node_type_for_guid "$1"; }

# Scenario-two parent (FORK_MODE=non-root) mints NO tenancy codes:
# each child tenancy generates its own GUID_A/B/C, so a parent pair
# would be a throwaway the children never use (Dbug forensic ruling
# 2026-12-21). Safe empty defaults keep set -u happy; nothing in
# the parent path (run_project_parent and its helpers) reads
# GUID_BA/GUID_CA/INSTANCE_ID/UBI_NODE_TYPE/UCI_NODE_TYPE - those
# are tenancy-only. Root/child/standalone runs generate as before.
GUID_A=""; GUID_B=""; GUID_C=""; GUID_BA=""; GUID_CA=""
UBI_NODE_TYPE=""; UCI_NODE_TYPE=""; INSTANCE_ID=""
if [ "$FORK_MODE" != "non-root" ]; then
    GUID_A="$(new_fsc62_identifier)"
    GUID_B="$(new_fsc62_identifier)"
    GUID_C="$(new_fsc62_identifier)"
    test_fsc62_identifier "$GUID_A" 22 || log_fatal "A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help."
    test_fsc62_identifier "$GUID_B" 22 || log_fatal "A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help."
    test_fsc62_identifier "$GUID_C" 22 || log_fatal "A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help."

    # Two-part structure (Dbug, 2026-12-16): GUID_B = GUID_BA (public, first
    # 11) + GUID_BB (secret, second 11); GUID_C = GUID_CA (public) + GUID_CB
    # (secret); GUID_A = GUID_AA (completely secret, never revealed) + GUID_AB
    # (status unstated — treated as secret in this draft, OPEN-V22-3).
    # The secret second halves are deliberately NOT materialised as separate
    # variables and are never printed; the full GUID_A/B/C exist only in the
    # master vault (chmod 600). Client node = GUID_CA; Bugworld node = GUID_BA.
    GUID_BA="${GUID_B:0:11}"
    GUID_CA="${GUID_C:0:11}"
    test_fsc62_identifier "$GUID_BA" 11 || log_fatal "A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help."
    test_fsc62_identifier "$GUID_CA" 11 || log_fatal "A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help."

    # Classify BOTH unelevated nodes now (Grade 0, Dbug 2026-12-19):
    # unelevated UBI from GUID_BA and unelevated UCI from GUID_CA, by the
    # same never-block character-mix rules. Neither classification can stop
    # the install. Unelevated means NOT admin_role; Grades 1/2/3 are
    # admin_role only and do not apply here.
    UBI_NODE_TYPE="$(node_type_for_guid "$GUID_BA")"
    UCI_NODE_TYPE="$(node_type_for_guid "$GUID_CA")"
    log_info "Unelevated node types (never-block classification): UBI GUID_BA $GUID_BA => $UBI_NODE_TYPE; UCI GUID_CA $GUID_CA => $UCI_NODE_TYPE. Both start at Grade 0 (registered) in the client bugbase."

    # Instance UUID for the machine database: the PRIMARY instance row this
    # installer records (for the 5005 bootstrap lease) and the node_pts row
    # (for the materialized PTS). Generated fresh on every run; it is a
    # plain UUID, not a GUID, and it is not secret.
    INSTANCE_ID="$(node -e "console.log(require('node:crypto').randomUUID())")"
fi

# ---------------------------------------------------------------------------
# Resolve user_name — v2.2 (Dbug, 2026-12-16): DISPLAY-ONLY.
# The username is a friendly name the system uses to address the user
# (as Muse calls Dbug "Dbug Pro"). It is NOT part of the encoding
# systems and NOT the name of a node, so characters are left as open as
# possible: upper/lower case, spaces, punctuation — e.g.
# "Douglas Dixon Westbury". The old 2-20 lowercase [a-z0-9_-] rule,
# which bled in from node-name discussions, is removed. The username is
# never used in any path; it is JSON-escaped wherever it is stored.
# Only empty names and control characters are refused (they cannot be
# displayed or stored safely). A generous 256-character cap prevents
# accidents; it is a safety cap, not an encoding rule.
# TODO (future): structured name parts — title, first name, any number
# of middle names, last name.
# ---------------------------------------------------------------------------
json_escape() {
    python3 -c 'import json,sys; print(json.dumps(sys.argv[1])[1:-1])' "$1"
}
resolve_user_name() {
    local _requested="$1"
    if [ -z "$_requested" ]; then
        local _default="${USER:-user}"
        log_section "YOUR USERNAME" >&2
        log_info "Your username is simply the name this system will use to address you." >&2
        log_info "Use upper or lower case and spaces if you like — for example: Douglas Dixon Westbury" >&2
        printf 'Type your username (press Enter to use %s): ' "$_default" >&2
        read -r _requested || true
        [ -n "$_requested" ] || _requested="$_default"
    fi
    # Trim leading/trailing whitespace only; keep the name as typed inside.
    _requested="$(printf '%s' "$_requested" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
    [ -n "$_requested" ] || log_fatal "That username is empty. Please run the installer again and type a name."
    if printf '%s' "$_requested" | LC_ALL=C grep -q '[[:cntrl:]]'; then
        log_fatal "That username contains control characters, which cannot be displayed safely. Please run the installer again and type a name without them."
    fi
    [ "${#_requested}" -le 256 ] || log_fatal "That username is longer than 256 characters. Please run the installer again with a shorter name."
    printf '%s' "$_requested"
}
USER_NAME="$(resolve_user_name "$USER_NAME")"
USER_NAME_JSON="$(json_escape "$USER_NAME")"
DISPLAY_NAME="$USER_NAME"
DBUG_DISPLAY_NAME="dbug_$USER_NAME"
ADMIN_DISPLAY_NAME="admin_$USER_NAME"
DBUG_DISPLAY_NAME_JSON="$(json_escape "$DBUG_DISPLAY_NAME")"
ADMIN_DISPLAY_NAME_JSON="$(json_escape "$ADMIN_DISPLAY_NAME")"

# ---------------------------------------------------------------------------
# Resolve ENV (R-03): any FSC62++ characters, non-empty, any length.
# v2.2: ENV is one of the installer's questions (user-settable). Unlike
# the username, ENV is part of paths/encoding, so its character set stays.
# ---------------------------------------------------------------------------
if [ "$ENV_GIVEN" != "true" ] && [ "$QUIET_TENANCY" != "true" ]; then
    printf '\n%s\n' "ENVIRONMENT (ENV)" >&2
    printf '%s\n' "The ENV names this tenancy's environment. The usual value is 0." >&2
    printf 'Type the ENV (press Enter to use 0): ' >&2
    read -r ENV_VALUE || true
fi
if [ -z "$ENV_VALUE" ]; then ENV_VALUE="0"; fi
ENV_VALUE="$(printf '%s' "$ENV_VALUE" | tr -d '[:space:]')"
case "$ENV_VALUE" in
    ''|*[!a-zA-Z0-9_-]*) log_fatal "The environment name '$ENV_VALUE' is not allowed. It may only use letters (a-z, A-Z), numbers (0-9), a dash (-) or an underscore (_). The usual value is 0. Please run the installer again with a name that fits, or leave it out to use 0." ;;
esac

# ---------------------------------------------------------------------------
# SCENARIO TWO QUESTIONS + PARENT ORCHESTRATION (fork design, 2026-12-16).
# Question order overall: fork, username, ENV, location, project name,
# instance count, confirmation phrase. Enter accepts every default.
# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
# B04/B05/B06 (RUN8/RUN9, 2026-12-20): validate project name + chosen
# location together, as a resolved absolute project path, AT PROMPT
# TIME - before WHAT WILL HAPPEN and before the confirmation phrase.
# Nothing is created before validation passes. Interactive answers
# re-prompt with a plain-English reason; flag-supplied values are
# validated identically and refused loudly (flags never bypass).
# Note on bugworld_project_0: it is the proven Enter-default outer
# name, so the default is exempt; a typed/flagged bugworld_project_N
# (any N, including 0) is refused as a reserved instance name.
# ---------------------------------------------------------------------------
VALIDATION_ERROR=""
validate_project_target() {
    # $1 location  $2 name  $3 name-is-enter-default(0/1)
    # $4 allow-existing-empty-project-folder(0/1, B06 use-as only)
    local _loc="${1%/}" _name="$2" _is_default="${3:-0}" _allow_empty="${4:-0}"
    local _lower _anc
    [ -n "$_loc" ] || _loc="/"
    VALIDATION_ERROR=""
    case "$_loc" in /*) ;; *) VALIDATION_ERROR="The location '$_loc' is not a full path starting with /."; return 1 ;; esac
    [ -d "$_loc" ] || { VALIDATION_ERROR="The folder '$_loc' does not exist. Choose a folder that already exists; the project folder will be created inside it."; return 1; }
    case "$_name" in
        ""|.|..|*/*|*\\*) VALIDATION_ERROR="That project name cannot be used as a folder name (no slashes, not . or ..)."; return 1 ;;
        " "*|*" "|.*|*.) VALIDATION_ERROR="Project names may not start or end with a space or a dot (you gave '$_name')."; return 1 ;;
    esac
    if printf '%s' "$_name" | LC_ALL=C grep -q '[[:cntrl:]]'; then
        VALIDATION_ERROR="That project name contains control characters."; return 1
    fi
    _lower="$(printf '%s' "$_name" | tr '[:upper:]' '[:lower:]')"
    case "$_lower" in
        dbug|.bughub)
            VALIDATION_ERROR="'$_name' is forbidden as a project name: every instance already holds folders named dbug and .bughub, so a project called '$_name' would nest its tenancy inside a pair folder (the RUN8 failure). Try bugworld_project_0 (press Enter) or another name."; return 1 ;;
        workspace|sessions|.secrets)
            VALIDATION_ERROR="'$_name' is reserved inside every tenancy and cannot be a project name. Try bugworld_project_0 (press Enter) or another name."; return 1 ;;
        con|prn|aux|nul|com[1-9]|lpt[1-9])
            VALIDATION_ERROR="'$_name' is a reserved device name on Windows and cannot be a folder name there. Choose another name."; return 1 ;;
        bugworld_project_[0-9]*)
            case "$_lower" in bugworld_project_*[!0-9]*) ;; *)
                if [ "$_name" = "bugworld_project_0" ] && [ "$_is_default" = "1" ]; then :; else
                    VALIDATION_ERROR="'$_name' is reserved for the flat instance folders inside a project (bugworld_project_1 .. bugworld_project_9; bugworld_project_0 is only the Enter default). Press Enter for the default, or choose a different name."; return 1
                fi ;;
            esac ;;
    esac
    # Forbidden locations: inside a pair folder, or inside an existing
    # project/instance folder. A senior pair at / or $HOME is the
    # proven hierarchy (project sits beside dbug/.bughub there), not
    # "inside" it; the component check still bars /dbug/... etc.
    case "/$_loc/" in
        */dbug/*|*/.bughub/*|*/.secrets/*)
            VALIDATION_ERROR="The location '$_loc' sits inside a pair folder (dbug/.bughub/.secrets). Choose a folder outside any existing pair."; return 1 ;;
    esac
    _anc="$_loc"
    while :; do
        if pair_at "$_anc"; then
            if [ "$_anc" = "/" ] || [ "$_anc" = "$HOME" ]; then break; fi
            VALIDATION_ERROR="The location '$_loc' is inside the existing Bugworld pair/project at '$_anc'. Choose a folder outside it (a new project must not nest inside an existing project or instance)."; return 1
        fi
        [ "$_anc" = "/" ] && break
        _anc="$(dirname "$_anc")"
    done
    if [ "$_loc" = "/" ]; then PROJECT_ROOT="/$_name"; else PROJECT_ROOT="$_loc/$_name"; fi
    if [ -e "$PROJECT_ROOT" ]; then
        if [ "$_allow_empty" = "1" ] && [ -d "$PROJECT_ROOT" ] && [ -z "$(ls -A "$PROJECT_ROOT" 2>/dev/null)" ]; then
            PROJECT_ROOT_PREEXISTED_EMPTY=true; return 0
        fi
        if pair_at "$PROJECT_ROOT"; then
            VALIDATION_ERROR="$PROJECT_ROOT already holds a Bugworld pair (authentic or incomplete). This installer will not merge into or overwrite it; delete it first or choose another name/location."
        else
            VALIDATION_ERROR="$PROJECT_ROOT already exists and is not an empty folder this run may use. Choose another name/location; nothing there will be touched."
        fi
        return 1
    fi
    PROJECT_ROOT_PREEXISTED_EMPTY=false
    return 0
}

truthful_nothing_changed() {
    # B05: claim "nothing changed" only when verified. $1 = path that
    # must not exist (or may pre-exist empty, B06 use-as).
    if [ -n "${1:-}" ] && [ -e "$1" ] && [ "$PROJECT_ROOT_PREEXISTED_EMPTY" != "true" ]; then
        printf 'Leftover: %s still exists - it has NOT been removed. Look before retrying.' "$1"
    elif [ -n "${1:-}" ] && [ -e "$1" ]; then
        printf 'Nothing has been changed (%s was already there, empty, and is untouched).' "$1"
    else
        printf 'Nothing has been changed.'
    fi
}

resolve_project_questions() {
    [ "$FORK_MODE" = "non-root" ] || return 0
    local _retry=0 _name_is_default=0 _allow_empty=0 _answer=""
    while :; do
        if [ -z "$CHOSEN_LOCATION" ] || [ "$_retry" = "1" ]; then
            if [ "$CHOSEN_LOCATION_GIVEN" = "true" ] && [ "$_retry" = "0" ]; then :; else
                log_section "CHOSEN LOCATION" >&2
                log_info "The chosen location is the PARENT folder: the project folder will live INSIDE it." >&2
                printf 'Where shall the project folder live? Press Enter for %s, or type a parent folder: ' "$HOME" >&2
                read -r CHOSEN_LOCATION || true
                [ -n "$CHOSEN_LOCATION" ] || CHOSEN_LOCATION="$HOME"
            fi
        fi
        CHOSEN_LOCATION="${CHOSEN_LOCATION%/}"; [ -n "$CHOSEN_LOCATION" ] || CHOSEN_LOCATION="/"
        if [ "$PROJECT_NAME_GIVEN" != "true" ] || [ "$_retry" = "1" ]; then
            if [ "$PROJECT_NAME_GIVEN" = "true" ] && [ "$_retry" = "0" ]; then
                _name_is_default=0
            else
                printf 'Name of the project folder? Press Enter for bugworld_project_0, or type any name you wish: ' >&2
                read -r PROJECT_NAME || true
                if [ -z "$PROJECT_NAME" ]; then PROJECT_NAME="bugworld_project_0"; _name_is_default=1; else _name_is_default=0; fi
            fi
        else
            _name_is_default=0
        fi
        _allow_empty=0
        if ! validate_project_target "$CHOSEN_LOCATION" "$PROJECT_NAME" "$_name_is_default" 0; then
            if [ "$CHOSEN_LOCATION_GIVEN" = "true" ] && [ "$PROJECT_NAME_GIVEN" = "true" ] && [ "$_retry" = "0" ]; then
                log_fatal "$VALIDATION_ERROR Nothing has been changed."
            fi
            log_warn "$VALIDATION_ERROR" >&2
            log_warn "Nothing has been created. Please answer again." >&2
            _retry=1; continue
        fi
        log_info "Project folder will be: $PROJECT_ROOT (inside parent folder $CHOSEN_LOCATION)" >&2
        # B06: chosen-location basename == project name (RUN9 nesting).
        if [ "$(basename "$CHOSEN_LOCATION")" = "$PROJECT_NAME" ]; then
            log_warn "Nesting warning: you chose parent folder $CHOSEN_LOCATION and project name $PROJECT_NAME, so the project would nest as $PROJECT_ROOT." >&2
            if [ "$CHOSEN_LOCATION_GIVEN" = "true" ] && [ "$PROJECT_NAME_GIVEN" = "true" ] && [ "$_retry" = "0" ]; then
                log_warn "Both were given explicitly by option, so the nested path above is kept exactly as given. Nothing has been created yet." >&2
                break
            fi
            while :; do
                printf 'Press Enter to use %s AS the project folder (recommended), type NEST to keep %s, or type RE-ENTER to answer again: ' "$CHOSEN_LOCATION" "$PROJECT_ROOT" >&2
                read -r _answer || true
                case "$_answer" in
                    ""|USE|use)
                        local _as_project="$CHOSEN_LOCATION"
                        CHOSEN_LOCATION="$(dirname "$_as_project")"
                        if validate_project_target "$CHOSEN_LOCATION" "$PROJECT_NAME" "$_name_is_default" 1; then
                            log_ok "Using $_as_project as the project folder itself (parent: $CHOSEN_LOCATION)." >&2
                            _answer="__done__"
                        else
                            log_warn "$VALIDATION_ERROR" >&2
                            log_warn "That folder cannot be used as the project folder. Type NEST to nest inside it, or RE-ENTER." >&2
                            CHOSEN_LOCATION="$_as_project"
                            validate_project_target "$CHOSEN_LOCATION" "$PROJECT_NAME" "$_name_is_default" 0 || true
                            _answer=""
                        fi
                        ;;
                    NEST|nest) log_warn "Keeping the nested layout: $PROJECT_ROOT" >&2; _answer="__done__" ;;
                    RE-ENTER|re-enter) _answer="__retry__" ;;
                    *) log_warn "Please press Enter (use as project folder), or type NEST or RE-ENTER." >&2; _answer="" ;;
                esac
                [ -n "$_answer" ] && break
            done
            if [ "$_answer" = "__retry__" ]; then _retry=1; continue; fi
        fi
        break
    done
    # Instance count, validated at prompt time with re-prompt.
    while :; do
        if [ "$INSTANCE_COUNT_GIVEN" != "true" ]; then
            printf 'How many Bugworld instances (2-10, minimum two embedded)? Press Enter for 2: ' >&2
            read -r INSTANCE_COUNT || true
            [ -n "$INSTANCE_COUNT" ] || INSTANCE_COUNT=2
        fi
        case "$INSTANCE_COUNT" in
            2|3|4|5|6|7|8|9|10) break ;;
            1) _answer="Scenario two needs a minimum of TWO embedded instances (2-10): the outer folder (renameable) plus exactly bugworld_project_1 inside it, which is the marker the machine scan verifies by contents. One instance is refused." ;;
            *) _answer="Instance count must be between 2 and 10 (you gave '$INSTANCE_COUNT')." ;;
        esac
        if [ "$INSTANCE_COUNT_GIVEN" = "true" ]; then log_fatal "$_answer Nothing has been changed."; fi
        log_warn "$_answer Nothing has been created. Please answer again." >&2
    done
    case "$PORT_OFFSET" in
        ''|*[!0-9]*) log_fatal "--port-offset must be a whole number (you gave '$PORT_OFFSET'). Nothing has been changed." ;;
    esac
    # Pre-validate ALL instance paths before confirmation (B04/B05):
    # every flat sibling target must be creatable inside PROJECT_ROOT,
    # which itself was validated above and does not exist yet (or is
    # the verified-empty B06 use-as folder).
    local _n=1
    while [ "$_n" -lt "$INSTANCE_COUNT" ]; do
        case "$PROJECT_ROOT/bugworld_project_$_n" in
            "$PROJECT_ROOT"/bugworld_project_[1-9]) ;;
            *) log_fatal "Instance path $PROJECT_ROOT/bugworld_project_$_n failed pre-validation. Nothing has been changed." ;;
        esac
        [ ! -e "$PROJECT_ROOT/bugworld_project_$_n" ] || log_fatal "$PROJECT_ROOT/bugworld_project_$_n already exists. Nothing has been changed."
        _n=$((_n + 1))
    done
    if [ "$HIERARCHY_CHECK" = "true" ]; then
        log_section "HIERARCHY CHECK - $PROJECT_ROOT"
        if pair_at "$PROJECT_ROOT"; then
            log_info "Project pair present at $PROJECT_ROOT (top folder name: $PROJECT_NAME)."
            hierarchy_report "$PROJECT_ROOT" ""
        else
            log_info "No project pair at $PROJECT_ROOT yet."
            local _senior
            _senior="$(find_senior_above "$CHOSEN_LOCATION")"
            if [ -n "$_senior" ]; then
                log_info "  look-up: senior pair above at $_senior — a project installed here would be its subsidiary; the senior above stays dominant."
            else
                log_info "  look-up: no senior pair above — a project installed here would have its top folder Orchestrator as dominant central hub."
            fi
        fi
        log_ok "Hierarchy check complete. Nothing has been changed."
        exit 0
    fi
}
resolve_project_questions

# Parent run for scenario two: confirm once, then create the flat
# sibling projects, invoking this script once per pair as a child tenancy (separate
# tenancy each, services running on its 5000-series ports, DBPA applied).

# Dashboard browser opening (Douglas, 2026-12-18): best effort only.
# --no-open / BUGWORLD_NO_OPEN=1 skips; headless (no DISPLAY and no
# WAYLAND_DISPLAY on Linux) skips; any opener failure is a warning,
# never an install failure.
open_dashboard_pages() {
    if [ "$OPEN_DASHBOARD" != "true" ]; then
        log_info "Dashboard: browser opening skipped (--no-open)."
        return 0
    fi
    if [ "$(uname -s 2>/dev/null)" = "Linux" ] && [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
        log_info "Dashboard: headless/no display, browser opening skipped. Open manually: $*"
        return 0
    fi
    local _page
    for _page in "$@"; do
        if command -v xdg-open >/dev/null 2>&1; then
            (xdg-open "$_page" >/dev/null 2>&1 &) || log_warn "Dashboard: could not open $_page in the default browser (install unaffected)."
        elif command -v open >/dev/null 2>&1; then
            (open "$_page" >/dev/null 2>&1 &) || log_warn "Dashboard: could not open $_page in the default browser (install unaffected)."
        else
            log_warn "Dashboard: no xdg-open/open found; open manually: $_page"
        fi
        log_ok "Dashboard page: $_page"
    done
    return 0
}


# Runtime index page (Douglas, 2026-12-18; location ruled by Dbug
# 2026-12-19; every-pair ruled 2026-12-21): a third page built by
# the installer at runtime, from which the user may visit every
# active dashboard page. Both scenarios: index.html in EVERY pair's
# dbug/workspace next to dashboard.html (memory-wall rule: the file
# set outside sessions/<GUID_BA> and sessions/<GUID_CA> is identical
# across projects). Scenario one / standalone lists the one
# dashboard. Scenario two: the parent writes index.html into every
# pair, each listing 2 up to 10 dashboards with hrefs relative to
# that pair's own index (self_pair).
# Entries arrive on stdin in the manifest pipe format:
# pair|role|rank|parent|ubi|orch|parent_root|uci
# Optional third argument "standalone"/"workspace" selects links
# relative to dbug/workspace/.
# Tutorials placeholder (Douglas, 2026-12-19): dbug/workspace/tutorials.html
# beside index.html/dashboard.html in EVERY instance; index and dashboard
# link to it. Placeholder for the IPO tutorial course; links added later.

# ---------------------------------------------------------------------------
# PSP runtime config + cascade resolvers (Dbug 2026-12-19 17:45 GMT;
# Option B relocation 2026-12-21).
# write_runtime_config <name> <sibling_name> <sibling_href> writes
# $WORKSPACE_ROOT/sessions/<GUID_BA>/<ENV>/config/bugworld_runtime.json
# (+ bugworld-runtime.js mirror for
# file:// pages, where fetch() of JSON is blocked) holding ONLY
# public/runtime values: GUID_BA, GUID_CA, ENV, bugworld_year, node
# types, this pair's ports, hierarchy role/sibling and RELATIVE paths
# (PTS, sessions, config). No secret values, no absolute paths. Pages
# and services read this at runtime; nothing installation-specific is
# embedded in them. An existing "instances" list (written by
# write_index_page for every pair) is preserved.
# The generic cascade resolvers (psp_cascade.py / psp-cascade.js)
# implement: secrets-file presence -> Bugworld config guid_ca.json ->
# sessions/<GUID_CA>/<ENV>/config -> ata_state.json existence, yielding
# GUID_BA/ENV/GUID_CA/year/ports/PTS paths for whatever installation
# they find themselves in.
# ---------------------------------------------------------------------------
write_runtime_config() {
    local _rc_name="$1" _rc_sibling="$2" _rc_href="$3"
    local _rc_dir="$WORKSPACE_ROOT/sessions/$GUID_BA/$ENV_VALUE/config"
    mkdir -p "$_rc_dir"
    python3 - "$_rc_dir/bugworld_runtime.json" "$_rc_name" \
        "$HIERARCHY_ROLE" "$_rc_sibling" "$_rc_href" "$GUID_BA" "$GUID_CA" \
        "$ENV_VALUE" "$BUGWORLD_YEAR" "$UBI_NODE_TYPE" "$UCI_NODE_TYPE" \
        "$ORCHESTRATOR_PORT" "$UBI_PORT" "$UCI_PORT" \
        "${DOMINANT_ORCHESTRATOR_PORT:-$ORCHESTRATOR_PORT}" \
        "${PAIR_INDEX:-}" "$FORK_MODE" <<'EOF_RUNTIMECFG'
import json, os, sys
(path, name, role, sibling, href, ba, ca, env, year, ubi_type, uci_type,
 orch, ubi, uci, dom, pair, fork) = sys.argv[1:18]
def rel_pts(base, ntype):
    # Memory wall is always GUID_BA/ENV (Dbug 2026-12-21); the
    # character breakup is of the node's own base_name.
    code = base + "-" if len(base) % 2 == 1 else base
    return "/".join(["dbug", ntype, ba, env] + list(code) +
                    [code[-2:], "mcp", "server.py"])
cfg = {
  "schema_version": 1,
  "psp": "Portable Services Principle of Bugworld: services/pages read "
         "this runtime config or derive values by the PSP cascade; "
         "nothing installation-specific is hard-coded in them.",
  "name": name, "role": role,
  "siblingName": sibling, "siblingHref": href,
  "guid_ba": ba, "guid_ca": ca, "env": env,
  "bugworld_year": int(year),
  "github_org": "bugworld" + str(year),
  "fork_mode": fork, "pair_index": int(pair) if pair else None,
  "ports": {"orchestrator": int(orch), "unelevated_ubi": int(ubi),
            "unelevated_uci": int(uci),
            "dominant_orchestrator": int(dom)},
  "orchestratorPort": int(orch), "ubiPort": int(ubi), "uciPort": int(uci),
  "dominantOrchestratorPort": int(dom),
  "nodes": {
    "unelevated_ubi": {"role": "UNELEVATED_UBI", "base_name": ba,
                       "type": ubi_type, "port": int(ubi),
                       "canonical_port": 2005, "port_ending": 5,
                       "pts_relative": rel_pts(ba, ubi_type)},
    "unelevated_uci": {"role": "UNELEVATED_UCI", "base_name": ca,
                       "type": uci_type, "port": int(uci),
                       "canonical_port": 2004, "port_ending": 4,
                       "pts_relative": rel_pts(ca, uci_type)}},
  "relative_paths": {
    "workspace": "dbug/workspace",
    "config_dir": "dbug/workspace/sessions/%s/%s/config" % (ba, env),
    "runtime_config": "dbug/workspace/sessions/%s/%s/config/bugworld_runtime.json" % (ba, env),
    "secrets_file": "dbug/workspace/.secrets/bugworld_session_vault.json",
    "bugworld_session_config": "dbug/workspace/sessions/%s/%s/config" % (ba, env),
    "client_session_config": "dbug/workspace/sessions/%s/%s/config" % (ca, env),
    "client_ata_state": "dbug/workspace/sessions/%s/%s/config/ata_state.json" % (ca, env),
    "tutorials_manifest": "dbug/workspace/tutorials/tutorials_manifest.json"},
}
# Preserve instances from this session's config, or from a
# pre-Option-B workspace/config copy when migrating an old pair.
preserve_from = path
if not os.path.exists(preserve_from):
    # Legacy pre-Option-B location + pre-rename name (read-only).
    legacy = os.path.join(os.path.dirname(os.path.dirname(
        os.path.dirname(os.path.dirname(path)))),
        "config", "bugworld-runtime.json")
    if os.path.exists(legacy):
        preserve_from = legacy
if os.path.exists(preserve_from):
    try:
        old = json.load(open(preserve_from, encoding="utf-8"))
        if isinstance(old.get("instances"), list):
            cfg["instances"] = old["instances"]
    except Exception:
        pass
with open(path, "w", encoding="utf-8") as fh:
    json.dump(cfg, fh, indent=2); fh.write("\n")
# JS mirror keeps its hyphenated name (naming ruling 2026-12-21:
# JSON snake_case, JS hyphens) - map explicitly, never derive it
# from the .json name.
with open(os.path.join(os.path.dirname(path), "bugworld-runtime.js"),
          "w", encoding="utf-8") as fh:
    fh.write("window.BUGWORLD_RUNTIME = " + json.dumps(cfg, indent=2) + ";\n")
print("OK PSP runtime config: " + path)
EOF_RUNTIMECFG
    cat > "$_rc_dir/psp_cascade.py" <<'EOF_PSP_PY'
#!/usr/bin/env python3
"""PSP cascade resolver (Portable Services Principle of Bugworld).

Generic: contains no installation-specific values. Placed in (or run
against) any Bugworld installation it derives GUID_BA, ENV, GUID_CA,
the Bugworld year, ports and node PTS paths by cascade:
  1. locate the pair root by walking up from a start path looking for
     dbug/workspace/ (or .bughub/ beside dbug/);
  2. secrets file presence: dbug/workspace/.secrets/
     bugworld_session_vault.json must exist (existence ONLY; secret
     values are never read);
  3. Bugworld config for GUID_CA: sessions/<GUID_BA>/<ENV>/config/
     guid_ca.json (public) yields GUID_BA (folder), ENV (folder) and
     GUID_CA (file);
  4. client config folder sessions/<GUID_CA>/<ENV>/config, checking
     ata_state.json existence there ({} = pre-foundation marker);
  5. Bugworld year / ports / node types from the runtime config
     dbug/workspace/sessions/<GUID_BA>/<ENV>/config/
     bugworld_runtime.json (Option B, Dbug 2026-12-21: no
     dbug/workspace/config directory; this resolver lives beside
     the runtime config; pre-rename bugworld-runtime.json is a
     read-only legacy fallback), falling back to
     .bughub/config.json /
     .bughub/config/bughub.json for the year.
Usage: python3 psp_cascade.py [start-path]  -> JSON on stdout.
"""
import glob
import json
import os
import sys


def _read_json(path):
    try:
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    except Exception:
        return None


def find_pair_root(start):
    cur = os.path.abspath(start)
    if os.path.isfile(cur):
        cur = os.path.dirname(cur)
    while True:
        if os.path.isdir(os.path.join(cur, "dbug", "workspace")):
            return cur
        if os.path.basename(cur) == "dbug" and os.path.isdir(
                os.path.join(cur, "workspace")):
            return os.path.dirname(cur)
        if os.path.basename(cur) == "workspace" and os.path.basename(
                os.path.dirname(cur)) == "dbug":
            return os.path.dirname(os.path.dirname(cur))
        parent = os.path.dirname(cur)
        if parent == cur:
            return None
        cur = parent


def _find_runtime(workspace, own_base=None, own_env=None, beside=None):
    """Option B (Dbug 2026-12-21): authoritative runtime config lives at
    sessions/<GUID_BA>/<ENV>/config/bugworld_runtime.json; there is no
    dbug/workspace/config directory. A reader that does not know
    GUID_BA scans sessions/*/*/config/, preferring a guid match for
    its own memory-wall base, then the newest file (a repair writes a
    fresh session, so newest is current; older sessions may be stale).
    The pre-rename bugworld-runtime.json name and the pre-Option-B
    workspace/config location are read-only legacy fallbacks so old
    installs remain readable/deletable."""
    if beside:
        for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
            data = _read_json(os.path.join(beside, _name))
            if isinstance(data, dict) and data:
                return data
    cands = []
    for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
        for path in glob.glob(os.path.join(
                workspace, "sessions", "*", "*", "config", _name)):
            data = _read_json(path)
            if isinstance(data, dict) and data:
                cands.append((path, data))
    if cands:
        cands.sort(key=lambda item: os.path.getmtime(item[0]))
        if own_base:
            for path, data in reversed(cands):  # newest guid match
                if own_base in (data.get("guid_ba"), data.get("guid_ca")) \
                        and (not own_env
                             or str(data.get("env")) == str(own_env)):
                    return data
        return cands[-1][1]
    # Legacy pre-Option-B location + pre-rename name (read-only).
    return _read_json(os.path.join(
        workspace, "config", "bugworld-runtime.json")) or {}


def _rel_pts(base, ntype, env, wall=None):
    # Wall always GUID_BA (passed in); breakup is base_name's.
    code = base + "-" if len(base) % 2 == 1 else base
    return "/".join(["dbug", ntype, wall or base, env] + list(code) +
                    [code[-2:], "mcp", "server.py"])


def resolve(start=None):
    explicit_start = start is not None
    start = start or os.path.dirname(os.path.abspath(__file__))
    pair = find_pair_root(start)
    if not pair:
        raise SystemExit("PSP cascade: no Bugworld pair root above %s" % start)
    workspace = os.path.join(pair, "dbug", "workspace")
    secrets = os.path.join(workspace, ".secrets",
                           "bugworld_session_vault.json")
    secrets_present = os.path.isfile(secrets)  # presence only, never read
    # Beside this resolver first (its Option B home is the runtime
    # config folder itself); an explicit start path inside
    # sessions/<GUID_BA>/<ENV>/config hints that session instead.
    hint_base = hint_env = None
    parts = os.path.abspath(start).split(os.sep)
    if "sessions" in parts:
        i = len(parts) - 1 - parts[::-1].index("sessions")
        if len(parts) > i + 2:
            hint_base, hint_env = parts[i + 1], parts[i + 2]
    runtime = _find_runtime(
        workspace, own_base=hint_base, own_env=hint_env,
        beside=None if explicit_start else
        os.path.dirname(os.path.abspath(__file__)))
    # Cascade step 3: current runtime config first (RUN4 repair fix:
    # older sessions from a previous install remain under sessions/,
    # so the first guid_ca.json found may be stale); guid_ca.json
    # under sessions/ is the fallback when runtime values are absent.
    ba = runtime.get("guid_ba"); ca = runtime.get("guid_ca")
    env = runtime.get("env")
    if not ca:
        for pointer in sorted(glob.glob(os.path.join(
                workspace, "sessions", "*", "*", "config", "guid_ca.json"))):
            data = _read_json(pointer) or {}
            if data.get("GUID_CA"):
                parts = pointer.split(os.sep)
                ba, env, ca = parts[-4], parts[-3], data["GUID_CA"]
                break
    if not (ba and ca and env is not None):
        raise SystemExit("PSP cascade: could not derive GUID_BA/ENV/GUID_CA")
    env = str(env)
    client_config = os.path.join(workspace, "sessions", ca, env, "config")
    ata_state = os.path.join(client_config, "ata_state.json")
    year = runtime.get("bugworld_year")
    if not year:
        for cand in (os.path.join(pair, ".bughub", "config.json"),
                     os.path.join(pair, ".bughub", "config", "bughub.json")):
            data = _read_json(cand) or {}
            year = data.get("bugworld_year") or (
                data.get("orchestrator") or {}).get("year_port")
            if year:
                break
    nodes = runtime.get("nodes") or {}
    out_nodes = {}
    for key, base in (("unelevated_ubi", ba), ("unelevated_uci", ca)):
        node = dict(nodes.get(key) or {})
        ntype = node.get("type")
        rel = node.get("pts_relative")
        if ntype:
            corrected = _rel_pts(base, ntype, env, ba)
            # Prefer corrected wall when materialised; otherwise keep
            # a recorded pre-correction path so old installs restart.
            if os.path.isfile(os.path.join(pair, corrected)):
                rel = corrected
            elif not rel:
                rel = corrected
        out_nodes[key] = {
            "base_name": base, "type": ntype,
            "port": node.get("port"), "pts_relative": rel,
            "pts_path": os.path.join(pair, rel) if rel else None,
            "pts_exists": bool(rel) and os.path.isfile(os.path.join(pair, rel)),
        }
    return {
        "psp_cascade": ["secrets_file_presence", "bugworld_config_guid_ca",
                        "client_config_folder", "ata_state_existence"],
        "pair_root": pair, "secrets_file_present": secrets_present,
        "guid_ba": ba, "guid_ca": ca, "env": env,
        "bugworld_year": int(year) if year else None,
        "github_org": ("bugworld%d" % int(year)) if year else None,
        "client_config_dir": client_config,
        "ata_state_path": ata_state,
        "ata_state_present": os.path.isfile(ata_state),
        "ports": runtime.get("ports") or {},
        "nodes": out_nodes,
    }


if __name__ == "__main__":
    print(json.dumps(resolve(sys.argv[1] if len(sys.argv) > 1 else None),
                     indent=2))
EOF_PSP_PY
    cat > "$_rc_dir/psp-cascade.js" <<'EOF_PSP_JS'
'use strict';
/* PSP cascade resolver (Portable Services Principle of Bugworld).
   Generic: no installation-specific values. Same cascade as
   psp_cascade.py: secrets-file presence (existence only, secret
   values never read) -> sessions/<GUID_BA>/<ENV>/config/guid_ca.json
   -> sessions/<GUID_CA>/<ENV>/config -> ata_state.json existence;
   yields GUID_BA, ENV, GUID_CA, Bugworld year, ports, PTS paths.
   Usage: node psp-cascade.js [start-path]  -> JSON on stdout.
   Or: const { resolveCascade } = require('./psp-cascade.js'); */
const fs = require('node:fs');
const path = require('node:path');
function readJson(p) { try { return JSON.parse(fs.readFileSync(p, 'utf8')); } catch (e) { return null; } }
function findPairRoot(start) {
  let cur = path.resolve(start);
  try { if (fs.statSync(cur).isFile()) cur = path.dirname(cur); } catch (e) {}
  while (true) {
    if (fs.existsSync(path.join(cur, 'dbug', 'workspace'))) return cur;
    if (path.basename(cur) === 'dbug' && fs.existsSync(path.join(cur, 'workspace'))) return path.dirname(cur);
    if (path.basename(cur) === 'workspace' && path.basename(path.dirname(cur)) === 'dbug') return path.dirname(path.dirname(cur));
    const parent = path.dirname(cur);
    if (parent === cur) return null;
    cur = parent;
  }
}
function relPts(base, type, env, wall) {
  // Wall always GUID_BA; breakup is the node's own base_name.
  const code = base.length % 2 === 1 ? base + '-' : base;
  return ['dbug', type, wall || base, env].concat(code.split(''), [code.slice(-2), 'mcp', 'server.py']).join('/');
}
function findRuntime(workspace, hint) {
  // Option B (Dbug 2026-12-21): authoritative runtime config lives at
  // sessions/<GUID_BA>/<ENV>/config/bugworld_runtime.json; there is no
  // dbug/workspace/config directory. A reader that does not know
  // GUID_BA scans sessions/*/*/config/, preferring a hint match
  // (own guid base, or this pair's Orchestrator port), then the
  // newest file (a repair writes a fresh session). The pre-rename
  // bugworld-runtime.json name and the pre-Option-B
  // workspace/config location are read-only legacy fallbacks.
  hint = hint || {};
  if (hint.beside) {
    for (const name of ['bugworld_runtime.json', 'bugworld-runtime.json']) {
      const beside = readJson(path.join(hint.beside, name));
      if (beside) return beside;
    }
  }
  const sessions = path.join(workspace, 'sessions');
  const cands = [];
  if (fs.existsSync(sessions)) {
    for (const b of fs.readdirSync(sessions)) {
      const bDir = path.join(sessions, b);
      let envs = [];
      try { if (!fs.statSync(bDir).isDirectory()) continue; envs = fs.readdirSync(bDir); } catch (e) { continue; }
      for (const e of envs) {
        for (const name of ['bugworld_runtime.json', 'bugworld-runtime.json']) {
          const p = path.join(bDir, e, 'config', name);
          const data = readJson(p);
          if (data) { let m = 0; try { m = fs.statSync(p).mtimeMs; } catch (err) {} cands.push({ p, data, m }); }
        }
      }
    }
  }
  if (cands.length) {
    cands.sort((a, b) => a.m - b.m);
    for (let i = cands.length - 1; i >= 0; i--) {  // newest hint match
      const c = cands[i];
      if (hint.base && (c.data.guid_ba === hint.base || c.data.guid_ca === hint.base)
          && (!hint.env || String(c.data.env) === String(hint.env))) return c.data;
      if (hint.orchPort && c.data.ports && Number(c.data.ports.orchestrator) === Number(hint.orchPort)) return c.data;
    }
    return cands[cands.length - 1].data;
  }
  // Legacy pre-Option-B location + pre-rename name (read-only).
  return readJson(path.join(workspace, 'config', 'bugworld-runtime.json')) || {};
}
function resolveCascade(start) {
  const pair = findPairRoot(start || __dirname);
  if (!pair) throw new Error('PSP cascade: no Bugworld pair root above ' + (start || __dirname));
  const workspace = path.join(pair, 'dbug', 'workspace');
  const secretsPresent = fs.existsSync(path.join(workspace, '.secrets', 'bugworld_session_vault.json'));
  const hint = {};
  if (!start) hint.beside = __dirname;
  const startParts = path.resolve(start || __dirname).split(path.sep);
  const sessIdx = startParts.lastIndexOf('sessions');
  if (sessIdx >= 0 && startParts.length > sessIdx + 2) {
    hint.base = startParts[sessIdx + 1]; hint.env = startParts[sessIdx + 2];
  }
  const runtime = findRuntime(workspace, hint);
  // Runtime config first (RUN4 repair fix: stale sessions may remain).
  let ba = runtime.guid_ba || null, env = runtime.env || null, ca = runtime.guid_ca || null;
  const sessions = path.join(workspace, 'sessions');
  if (!ca && fs.existsSync(sessions)) {
    outer: for (const b of fs.readdirSync(sessions).sort()) {
      const bDir = path.join(sessions, b);
      if (!fs.statSync(bDir).isDirectory()) continue;
      for (const e of fs.readdirSync(bDir).sort()) {
        const data = readJson(path.join(bDir, e, 'config', 'guid_ca.json'));
        if (data && data.GUID_CA) { ba = b; env = e; ca = data.GUID_CA; break outer; }
      }
    }
  }
  if (!ca) { ba = runtime.guid_ba; ca = runtime.guid_ca; env = runtime.env; }
  if (!ba || !ca || env === null || env === undefined) throw new Error('PSP cascade: could not derive GUID_BA/ENV/GUID_CA');
  env = String(env);
  const clientConfig = path.join(workspace, 'sessions', ca, env, 'config');
  const ataState = path.join(clientConfig, 'ata_state.json');
  let year = runtime.bugworld_year || null;
  if (!year) {
    for (const cand of [path.join(pair, '.bughub', 'config.json'), path.join(pair, '.bughub', 'config', 'bughub.json')]) {
      const d = readJson(cand) || {};
      year = d.bugworld_year || (d.orchestrator || {}).year_port || null;
      if (year) break;
    }
  }
  const nodes = {};
  for (const [key, base] of [['unelevated_ubi', ba], ['unelevated_uci', ca]]) {
    const node = (runtime.nodes || {})[key] || {};
    let rel = node.pts_relative || null;
    if (node.type) {
      const corrected = relPts(base, node.type, env, ba);
      if (fs.existsSync(path.join(pair, corrected))) rel = corrected;
      else if (!rel) rel = corrected;
    }
    nodes[key] = { base_name: base, type: node.type || null, port: node.port || null,
      pts_relative: rel, pts_path: rel ? path.join(pair, rel) : null,
      pts_exists: rel ? fs.existsSync(path.join(pair, rel)) : false };
  }
  return { psp_cascade: ['secrets_file_presence', 'bugworld_config_guid_ca', 'client_config_folder', 'ata_state_existence'],
    pair_root: pair, secrets_file_present: secretsPresent,
    guid_ba: ba, guid_ca: ca, env, bugworld_year: year ? Number(year) : null,
    github_org: year ? 'bugworld' + year : null,
    client_config_dir: clientConfig, ata_state_path: ataState,
    ata_state_present: fs.existsSync(ataState),
    ports: runtime.ports || {}, nodes };
}
if (require.main === module) console.log(JSON.stringify(resolveCascade(process.argv[2]), null, 2));
module.exports = { resolveCascade, findPairRoot };
EOF_PSP_JS
    log_ok "PSP runtime config + cascade resolvers: $_rc_dir/bugworld_runtime.json (+ bugworld-runtime.js mirror, psp_cascade.py, psp-cascade.js)"
    remove_legacy_workspace_config "$WORKSPACE_ROOT"
}

write_tutorials_page() {
    # $2 = relative href back to the index page: index.html beside
    # this page for EVERY pair (index.html in every project, Dbug
    # forensic ruling 2026-12-21). Parity with
    # Write-TutorialsPage -IndexHref in the .ps1.
    local _tut_path="$1" _index_href="${2:-index.html}" _ws_dir _tut_dir
    _ws_dir="$(dirname "$_tut_path")"
    _tut_dir="$_ws_dir/tutorials"
    mkdir -p "$_tut_dir"
    # Canonical tutorial list, initially empty (Douglas, 2026-12-19):
    # workspace/tutorials/ beside sessions/. tutorials.html reads this
    # manifest, so adding tutorials never touches index/dashboard/
    # tutorials pages. file:// fetch of JSON is blocked by browsers, so a
    # generated .js mirror is loaded by script tag as fallback; JSON stays
    # canonical and is fetched when served over http(s).
    cat > "$_tut_dir/tutorials_manifest.json" <<'EOF_TUT_MANIFEST'
{
  "version": 1,
  "tutorials": []
}
EOF_TUT_MANIFEST
    cat > "$_tut_dir/tutorials-manifest.js" <<'EOF_TUT_MANIFEST_JS'
window.BUGWORLD_TUTORIALS_MANIFEST = {
  "version": 1,
  "tutorials": []
};
EOF_TUT_MANIFEST_JS
    cat > "$_tut_path" <<'EOF_TUTORIALS'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>BUGWORLD Tutorials</title>
<style>
body{background:#0d1117;color:#e6edf3;font-family:system-ui,sans-serif;margin:2rem}
h1{border-bottom:2px solid #1f6feb;padding-bottom:.5rem}
.card{background:#161b22;border:1px solid #30363d;border-radius:10px;padding:1rem 1.25rem;margin:1rem 0}
a{color:#58a6ff;font-weight:600}footer{color:#8b949e;margin-top:2rem}
pre{background:#0d1117;border:1px solid #30363d;border-radius:8px;padding:1rem;overflow:auto;font-size:.82rem}
input{background:#0d1117;color:#e6edf3;border:1px solid #30363d;border-radius:6px;padding:.5rem;width:min(32rem,90%)}
</style></head><body>
<h1>BUGWORLD Tutorials</h1>
<p>Welcome to Bug World. This is the beginning of the tutorial course
&mdash; the Initial Probationary Onboarding (IPO) learning curve, guiding
new users step by step: creating a node, creating its PTS, registering the
PTS in the client bugbase, materialising servers, running them and stopping
them &mdash; by copying and pasting templates into your terminal
(PowerShell on Windows, shell on Linux). Later, the script writer service
will provide those scripts for you.</p>
<section class="card"><h2>Grade 0 &mdash; where every unelevated node starts</h2>
<p>In pre-foundation (the Initial Probationary Onboarding regime) your two
unelevated nodes &mdash; <strong>UNELEVATED_UBI</strong> and
<strong>UNELEVATED_UCI</strong> &mdash; are graded in the
<strong>Grade 0</strong> family. <em>Unelevated</em> means
<strong>not admin_role</strong>. Grades 1, 2 and 3 belong to the
admin_role/foundation side only; they do not apply yet. Services
(including the Orchestrator) are <strong>not graded</strong> &mdash; the
dashboard shows them simply as running or not running.</p>
<ul>
<li><strong>Grade 0</strong> &mdash; registered: the unelevated node row
exists in your client bugbase
(<code>sessions/&lt;GUID_CA&gt;/&lt;ENV&gt;/db/bugbase.db</code>,
table <code>node_pts</code>). This needs no Python and no terminal.</li>
<li><strong>Grade 0.1</strong> &mdash; materialised: the node's
<code>server.py</code> file has been written at the end of its PTS
(Path To Server: <code>dbug/&lt;type&gt;/&lt;base_name&gt;/&lt;ENV&gt;/&hellip;/mcp/server.py</code>),
but the server is <strong>not running</strong> yet.</li>
<li><strong>Grade 0.2</strong> &mdash; registered + materialised +
activated: the server is running and has been verified answering its
health check.</li>
</ul>
<p><strong>If you have no Python:</strong> that is fine &mdash; you are
not stuck and nothing is broken. Your install still succeeds, this page
and the dashboard still open, and your nodes sit safely at
<strong>Grade 0.1</strong> with the dashboard showing the unelevated
UBI/UCI servers <strong>not running</strong>. The servers are Python
programs, so they cannot run until Python is installed. Install Python
(steps below), then start each <code>server.py</code> (copy-paste steps
below); once a server answers its health check it is Grade 0.2.
Honest note for this draft: the installer's own generation phase still
uses Python, so a machine with truly no Python at all is told so clearly
before anything is changed &mdash; install Python first, then run Setup
again.</p>
<p><strong>New to all this?</strong> That is expected &mdash; this page
assumes you know almost nothing, and that is fine. The Linux steps use
basic Debian/Ubuntu wording, but the same ideas work on any Linux
distribution (your terminal and package names may differ slightly).
Take it one small step at a time; you cannot break Bugworld by reading
this page or by opening a terminal. If you get stuck or want someone to
walk beside you step by step, get an AI assistant such as
<strong>Muse</strong> to guide you &mdash; paste it the exact words on
your screen and ask what they mean.</p>
<h3>Opening a terminal (you may never have used one)</h3>
<p>A terminal is a window where you type or paste a command and press
Enter to run it. You do not need to learn it all at once: open it,
copy a snippet from this page, paste it in, press Enter, and read what
it prints. Pasting: right-click in the terminal window and choose
Paste, or press Ctrl+Shift+V on Linux / Ctrl+V in Windows Terminal and
PowerShell.</p>
<h3>Windows &mdash; get the latest PowerShell (official Microsoft)</h3>
<p>Download and install the latest PowerShell from Microsoft's official
page: <a href="https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows">Install PowerShell on Windows &mdash; Microsoft Learn</a>
(<code>https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows</code>).
The easiest way is WinGet: open the PowerShell or Windows Terminal you
already have, paste this, and press Enter:</p>
<pre>winget install --id Microsoft.PowerShell --source winget</pre>
<p>Alternatives on that Microsoft page: the MSI installer package, or
the Microsoft Store. Afterwards open the new PowerShell (its command is
<code>pwsh</code> &mdash; search the Start menu for PowerShell, or type
<code>pwsh</code> and press Enter) and check the version by pasting:</p>
<pre>$PSVersionTable.PSVersion</pre>
<p>To check/install Python on Windows, paste
<code>python --version</code>; if it is missing, install it from
<code>https://www.python.org/downloads/</code> (tick
&ldquo;Add Python to PATH&rdquo;), then open a fresh <code>pwsh</code>
window and check again.</p>
<h3>Linux &mdash; your terminal is already built in</h3>
<p>Linux already has a terminal: press <strong>Ctrl+Alt+T</strong>, or
open <strong>GNOME Terminal</strong> (Ubuntu/GNOME) or
<strong>Konsole</strong> (KDE) from your applications menu. It runs a
shell such as <strong>bash</strong> or <strong>zsh</strong>. You do
<strong>not</strong> need Git Bash on Linux &mdash; Git Bash is a
Windows thing. Paste a snippet with Ctrl+Shift+V and press Enter.
Check Python with:</p>
<pre>python3 --version</pre>
<p>If Python is missing on Ubuntu/Debian, paste:</p>
<pre>sudo apt update &amp;&amp; sudo apt install python3</pre>
<h3>Next steps: start your Grade 0.1 servers (copy-paste)</h3>
<p>Your dashboard shows each node's grade and whether its server is
running. To move a node from Grade 0.1 to Grade 0.2, start its
<code>server.py</code> from the PTS path recorded for it in the client
bugbase / shown by the installer. Linux shell example (replace the path
with your node's own <code>server.py</code> path; do this once for UBI
and once for UCI, in separate terminal windows):</p>
<pre>python3 &lt;path-to-your-dbug-folder&gt;/&lt;type&gt;/&lt;base_name&gt;/&lt;ENV&gt;/&hellip;/mcp/server.py</pre>
<p>Windows PowerShell (<code>pwsh</code>) example:</p>
<pre>python &lt;path-to-your-dbug-folder&gt;\&lt;type&gt;\&lt;base_name&gt;\&lt;ENV&gt;\&hellip;\mcp\server.py</pre>
<p>Leave that terminal window open while the server runs; closing it or
pressing Ctrl+C stops the server (the node falls back to not running
until started again). Then refresh the dashboard: a server that answers
shows running, and its node is Grade 0.2.</p>
</section>
<section class="card"><h2>00 &mdash; Download tutorials</h2>
<p>Your first tutorial: download the latest tutorials from GitHub, from
the organisation for the <strong>current Bugworld year</strong>:
<code><span class="bw-org">bugworld&lt;year&gt;</span>/dbug</code>, path
<code>dbug/workspace/tutorials</code> in that repository. The
organisation is <code>bugworld&lt;year&gt;</code> for the Bugworld year
recorded in your runtime config
(<code>dbug/workspace/__BUGWORLD_RUNTIME_JSON__</code>) &mdash;
currently <strong>Bugworld <span class="bw-year">&lt;year&gt;</span></strong>
for this installation. Nothing about the year is hard-coded in this
page (PSP &mdash; Portable Services Principle): the page reads the
runtime config when it opens, and each snippet below reads the same
runtime config when you run it, so after a Chinese New Year transition
updates the runtime config the snippets follow automatically. The
<code>tutorials_manifest.json</code> there is updated with the latest tutorials inventory; the snippet downloads it (and the tutorials it
lists) into your <code>workspace/tutorials/</code> folder, beside
<code>sessions/</code> inside <code>workspace/</code>, and then you
refresh this list. Open a terminal in your
<code>dbug/workspace</code> folder and copy-paste one snippet.
Run it again any time to update; nothing else is touched.</p>
<h3>Windows &mdash; PowerShell</h3>
<pre>$cfg=Get-Content __BUGWORLD_RUNTIME_JSON__ -Raw | ConvertFrom-Json
$bugworldYear=$cfg.bugworld_year  # from your runtime config, never hard-coded
$org=&quot;bugworld$bugworldYear&quot;
$base=&quot;https://raw.githubusercontent.com/$org/dbug/main/workspace/tutorials&quot;
New-Item -ItemType Directory -Force tutorials | Out-Null
$m=Invoke-RestMethod &quot;$base/tutorials_manifest.json&quot;
$m | ConvertTo-Json -Depth 5 | Set-Content tutorials/tutorials_manifest.json
&quot;window.BUGWORLD_TUTORIALS_MANIFEST = $($m | ConvertTo-Json -Depth 5);&quot; | Set-Content tutorials/tutorials-manifest.js
$m.tutorials | ForEach-Object { Invoke-WebRequest &quot;$base/$($_.href -replace &#x27;^tutorials/&#x27;,&#x27;&#x27;)&quot; -OutFile $_.href }
&#x27;Done - refresh tutorials.html&#x27;</pre>
<h3>Linux &mdash; shell</h3>
<pre>python3 - &lt;&lt;&#x27;PY&#x27;
import json, urllib.request, pathlib
cfg=json.load(open(&#x27;__BUGWORLD_RUNTIME_JSON__&#x27;))
bugworld_year=cfg[&#x27;bugworld_year&#x27;]  # from your runtime config, never hard-coded
org=f&#x27;bugworld{bugworld_year}&#x27;
base=f&#x27;https://raw.githubusercontent.com/{org}/dbug/main/workspace/tutorials&#x27;
pathlib.Path(&#x27;tutorials&#x27;).mkdir(exist_ok=True)
m=json.load(urllib.request.urlopen(base+&#x27;/tutorials_manifest.json&#x27;))
pathlib.Path(&#x27;tutorials/tutorials_manifest.json&#x27;).write_text(json.dumps(m,indent=2))
pathlib.Path(&#x27;tutorials/tutorials-manifest.js&#x27;).write_text(&#x27;window.BUGWORLD_TUTORIALS_MANIFEST = &#x27;+json.dumps(m,indent=2)+&#x27;;&#x27;)
for t in m[&#x27;tutorials&#x27;]:
    data=urllib.request.urlopen(base+&#x27;/&#x27;+t[&#x27;href&#x27;].removeprefix(&#x27;tutorials/&#x27;)).read()
    pathlib.Path(t[&#x27;href&#x27;]).write_bytes(data)
print(&#x27;Done - refresh tutorials.html&#x27;)
PY</pre>
</section>
<section class="card"><h2>Tutorials</h2>
<p><input id="q" type="search" placeholder="Search tutorials&hellip;" aria-label="Search tutorials"></p>
<div id="list"><p>Loading tutorial list&hellip;</p></div></section>
<p><a href="__BUGWORLD_INDEX_HREF__">BUGWORLD Index</a> &middot;
<a href="dashboard.html">Dashboard</a></p>
<footer>BUGWORLD &middot; DBUG without the e &middot; Bugs are free !!!</footer>
<script src="__BUGWORLD_RUNTIME_JS__"></script>
<script src="tutorials/tutorials-manifest.js"></script>
<script>
// Canonical list: tutorials/tutorials_manifest.json (edit that; regenerate
// the .js mirror). Browsers block fetch() of local files under file://, so
// under file:// this page uses the .js mirror loaded above; served over
// http(s) it fetches the canonical JSON. Adding tutorials therefore never
// requires touching index.html, dashboard.html or this page.
// PSP: year/org derived at runtime from __BUGWORLD_RUNTIME_JS__
// (Option B sessions path baked in at install time).
// (window.BUGWORLD_RUNTIME), never embedded in this page.
(function(){const r=window.BUGWORLD_RUNTIME||{};const y=r.bugworld_year;
 if(y){document.querySelectorAll('.bw-year').forEach(e=>e.textContent=y);
 document.querySelectorAll('.bw-org').forEach(e=>e.textContent='bugworld'+y);}})();
let TUTORIALS=[];
function render(){
  const q=document.getElementById('q').value.toLowerCase();
  const items=TUTORIALS.filter(t=>!q||JSON.stringify(t).toLowerCase().includes(q));
  const el=document.getElementById('list');
  if(!items.length){el.innerHTML='<p>No tutorials yet &mdash; they will appear here as they are added to <code>tutorials/tutorials_manifest.json</code>.</p>';return;}
  el.innerHTML=items.map(t=>{
    const title=String(t.title||t.href||'Tutorial');
    const href=String(t.href||'#');
    const desc=t.description?'<p>'+String(t.description).replace(/</g,'&lt;')+'</p>':'';
    return '<div class="card"><h3><a href="'+href.replace(/"/g,'&quot;')+'">'+title.replace(/</g,'&lt;')+'</a></h3>'+desc+'</div>';
  }).join('');
}
async function load(){
  let m=window.BUGWORLD_TUTORIALS_MANIFEST||{tutorials:[]};
  if(location.protocol==='http:'||location.protocol==='https:'){
    try{const r=await fetch('tutorials/tutorials_manifest.json');if(r.ok)m=await r.json();}catch(e){}
  }
  TUTORIALS=Array.isArray(m.tutorials)?m.tutorials:[];
  render();
}
document.getElementById('q').addEventListener('input',render);
load();
</script></body></html>
EOF_TUTORIALS
    # PSP + Option B (2026-12-21): no year/port is substituted into
    # this page. It reads the runtime config at open time and its
    # download snippets read it at run time, deriving the GitHub org
    # bugworld<year> then. The relative sessions path to that config
    # (this pair's GUID_BA/ENV, known at generation time) and the
    # RELATIVE index href (triangle back-link) are baked in.
    if [ -z "${GUID_BA:-}" ] || [ -z "${ENV_VALUE:-}" ]; then
        log_fatal "Tutorials page cannot be built: GUID_BA/ENV are not known, so the Option B sessions runtime-config path cannot be baked in. Nothing else was changed by this step."
    fi
    python3 -c 'import sys; p, href, rel = sys.argv[1], sys.argv[2], sys.argv[3]; s = open(p, encoding="utf-8").read(); assert "__BUGWORLD_INDEX_HREF__" in s, "tutorials index-href placeholder missing"; s = s.replace("__BUGWORLD_RUNTIME_JSON__", rel + "/bugworld_runtime.json").replace("__BUGWORLD_RUNTIME_JS__", rel + "/bugworld-runtime.js").replace("__BUGWORLD_INDEX_HREF__", href); open(p, "w", encoding="utf-8").write(s)' "$_tut_path" "$_index_href" "sessions/$GUID_BA/$ENV_VALUE/config"
    log_ok "Tutorials page (Option B sessions runtime path baked in; year/org from runtime config at runtime) + empty manifest: $_tut_path ; $_tut_dir/tutorials_manifest.json (beside sessions/)"
}

write_index_page() {
    local _index_path="$1" _top_name="$2" _href_style="${3:-project}" _self_pair="${4:-1}"
    # PSP + Option B: the instance list (names/roles/ports/hrefs) is
    # runtime config, not page content. index.html is written into
    # EVERY pair's dbug/workspace (memory-wall rule, Dbug forensic
    # ruling 2026-12-21), and the list - hrefs relative to THAT
    # pair's index (self_pair) - is merged into THAT pair's runtime
    # config under sessions/<GUID_BA>/<ENV>/config (the scenario-two
    # parent does not know any pair's GUID_BA, so the config is
    # found by scanning that workspace's sessions, preferring this
    # pair's own Orchestrator port, then the newest file), that
    # relative sessions path is baked into index.html, and the page
    # renders from window.BUGWORLD_RUNTIME. dbug/workspace/config
    # is never created; a pre-Option-B copy there is migrated away.
    python3 -c '
import glob, json, os, sys
index_path, top_name, href_style = sys.argv[1], sys.argv[2], sys.argv[3]
self_pair = int(sys.argv[4]) if len(sys.argv) > 4 else 1
instances = []
for line in sys.stdin:
    line = line.strip()
    if not line: continue
    pair, role, rank, parent, ubi, orch, parent_root, uci = line.split("|")
    pair = int(pair)
    name = top_name if pair == 1 else f"bugworld_project_{pair - 1}"
    if href_style in ("standalone", "workspace"):
        # B07: hrefs are relative to THIS index (dbug/workspace/ of
        # pair self_pair). Top workspace -> ../../<sibling>/...;
        # subsidiary workspace -> ../../../dbug/... (top) and
        # ../../../bugworld_project_N/... (other subsidiaries).
        if pair == self_pair:
            href = "dashboard.html"
        elif self_pair == 1:
            href = f"../../bugworld_project_{pair - 1}/dbug/workspace/dashboard.html"
        elif pair == 1:
            href = "../../../dbug/workspace/dashboard.html"
        else:
            href = f"../../../bugworld_project_{pair - 1}/dbug/workspace/dashboard.html"
    else:
        href = "dbug/workspace/dashboard.html" if pair == 1 else f"bugworld_project_{pair - 1}/dbug/workspace/dashboard.html"
    instances.append({"name": name, "role": role, "pair_index": pair,
        "orchestrator_port": int(orch), "ubi_port": int(ubi),
        "uci_port": int(uci), "dashboard_href": href})
ws_dir = os.path.dirname(index_path)
# The self pair Orchestrator port identifies its runtime config
# in its own workspace (for a subsidiary, instances[0] is the TOP
# pair and would never match here); fall back to the newest file.
self_orch = next((i["orchestrator_port"] for i in instances
                  if i["pair_index"] == self_pair), 0)
if not self_orch and instances:
    self_orch = instances[0]["orchestrator_port"]
cands = []
# New name first; pre-rename bugworld-runtime.json = legacy fallback.
for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
    for cand in glob.glob(os.path.join(ws_dir, "sessions", "*", "*",
                                       "config", _name)):
        try: cands.append((cand, json.load(open(cand, encoding="utf-8"))))
        except Exception: pass
cfg_path = None
cands.sort(key=lambda item: os.path.getmtime(item[0]))
for cand, data in reversed(cands):  # newest own-port match wins
    if self_orch and int((data.get("ports") or {}).get("orchestrator") or 0) == self_orch:
        cfg_path = cand; break
if cfg_path is None and cands:
    cfg_path = cands[-1][0]
if cfg_path is None:
    # Legacy pre-Option-B location + pre-rename name (read/migrate).
    legacy = os.path.join(ws_dir, "config", "bugworld-runtime.json")
    if os.path.isfile(legacy):
        cfg_path = legacy
if cfg_path is None:
    raise SystemExit("Index page cannot be built: no runtime config "
                     "found under " + ws_dir + "/sessions/<GUID_BA>/"
                     "<ENV>/config (Option B). The install remains in "
                     "place; delete it and retry.")
try: cfg = json.load(open(cfg_path, encoding="utf-8"))
except Exception: cfg = {}
if cfg_path.startswith(os.path.join(ws_dir, "config") + os.sep):
    if not cfg.get("guid_ba") or cfg.get("env") is None:
        raise SystemExit("Index page cannot migrate the pre-Option-B "
                         "runtime config at " + cfg_path + ": it carries "
                         "no guid_ba/env, so its sessions home is "
                         "unknown. Nothing was changed by this step.")
    cfg_dir = os.path.join(ws_dir, "sessions", str(cfg["guid_ba"]),
                           str(cfg["env"]), "config")
    os.makedirs(cfg_dir, exist_ok=True)
    cfg_path = os.path.join(cfg_dir, "bugworld_runtime.json")
    rel = "dbug/workspace/sessions/%s/%s/config" % (cfg["guid_ba"], cfg["env"])
    cfg.setdefault("relative_paths", {})["config_dir"] = rel
    cfg["relative_paths"]["runtime_config"] = rel + "/bugworld_runtime.json"
cfg["instances"] = instances
with open(cfg_path, "w", encoding="utf-8") as fh:
    json.dump(cfg, fh, indent=2); fh.write("\n")
# JS mirror keeps its hyphenated name - map explicitly, never
# derive it from the .json name (naming ruling 2026-12-21).
with open(os.path.join(os.path.dirname(cfg_path),
                       "bugworld-runtime.js"), "w", encoding="utf-8") as fh:
    fh.write("window.BUGWORLD_RUNTIME = " + json.dumps(cfg, indent=2) + ";\n")
# Migrate a pre-Option-B workspace/config away (known files only).
legacy_dir = os.path.join(ws_dir, "config")
if os.path.isdir(legacy_dir):
    # Known installer files only (pre-rename JSON name included).
    for known in ("bugworld-runtime.json", "bugworld_runtime.json",
                  "bugworld-runtime.js", "psp_cascade.py",
                  "psp-cascade.js"):
        try: os.remove(os.path.join(legacy_dir, known))
        except OSError: pass
    try: os.rmdir(legacy_dir)
    except OSError:
        print("WARNING Option B migration: legacy dbug/workspace/config "
              "still holds unknown file(s) and was left in place: " +
              ", ".join(sorted(os.listdir(legacy_dir))))
# Explicit hyphenated JS mirror name beside the .json (never
# derived from it: bugworld_runtime.json -> bugworld-runtime.js).
runtime_rel_js = os.path.join(
    os.path.dirname(os.path.relpath(cfg_path, ws_dir)),
    "bugworld-runtime.js").replace(os.sep, "/")
page = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>BUGWORLD Index</title>
<style>
body{background:#0d1117;color:#e6edf3;font-family:system-ui,sans-serif;margin:2rem}
h1{border-bottom:2px solid #1f6feb;padding-bottom:.5rem}
.card{background:#161b22;border:1px solid #30363d;border-radius:10px;padding:1rem 1.25rem;margin:1rem 0}
.role{font-size:.7rem;background:#1f6feb;border-radius:999px;padding:.15rem .6rem;vertical-align:middle}
a{color:#58a6ff;font-weight:600}.online{color:#3fb950}.offline{color:#f85149}
footer{color:#8b949e;margin-top:2rem}
</style></head><body>
<h1>BUGWORLD Index</h1>
<p><span id="count">1</span> active dashboard page(s). Each dashboard shows only its own project&#8217;s three servers.</p>
<p><a href="dashboard.html">Open dashboard</a> &middot; <a href="tutorials.html">BUGWORLD Tutorials</a> &mdash; start the tutorial course here.</p>
<div id="cards"><section class="card"><h2>Dashboard</h2><p><a href="dashboard.html">Open dashboard</a></p></section></div>
<footer>BUGWORLD &middot; DBUG without the e &middot; Bugs are free !!!</footer>
<script src="__BUGWORLD_RUNTIME_JS__"></script>
<script>
// PSP + Option B: instances/ports come from __BUGWORLD_RUNTIME_JS__
// at runtime (sessions path baked in at install time); no values
// are embedded in this page.
const _rawInstances = (window.BUGWORLD_RUNTIME && window.BUGWORLD_RUNTIME.instances) || [];
const INSTANCES = Array.isArray(_rawInstances) ? _rawInstances : [_rawInstances];
function esc(s){return String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/"/g,"&quot;");}
if(INSTANCES.length){document.getElementById("count").textContent = INSTANCES.length;}
if(INSTANCES.length){document.getElementById("cards").innerHTML = INSTANCES.map(function(i){
  return "<section class=\\"card\\" data-orch=\\""+i.orchestrator_port+"\\" data-ubi=\\""+i.ubi_port+"\\" data-uci=\\""+i.uci_port+"\\">"
    +"<h2>"+esc(i.name)+" <span class=\\"role\\">"+esc(String(i.role).toUpperCase())+"</span></h2>"
    +"<p>Orchestrator "+i.orchestrator_port+" &middot; UBI "+i.ubi_port+" &middot; UCI "+i.uci_port+"</p>"
    +"<p class=\\"status\\">Checking servers&hellip;</p>"
    +"<p><a href=\\""+esc(i.dashboard_href)+"\\">Open dashboard</a></p></section>";
}).join("");}
async function probe(port, path){try{const r=await fetch("http://127.0.0.1:"+port+path);return r.ok;}catch(e){return false;}}
async function refresh(){
  for(const card of document.querySelectorAll(".card")){
    const checks=[[card.dataset.orch,"/bughub/v1/health"],[card.dataset.ubi,"/health"],[card.dataset.uci,"/health"]];
    let up=0; for(const [port,path] of checks){ if(await probe(port,path)) up++; }
    const el=card.querySelector(".status");
    el.textContent=up+" of 3 servers online";
    el.className="status "+(up===3?"online":"offline");
  }
}
refresh(); setInterval(refresh,5000);
</script></body></html>
"""
open(index_path, "w").write(page.replace("__BUGWORLD_RUNTIME_JS__", runtime_rel_js))
print(f"OK index page built: {index_path} ({len(instances)} dashboard(s) in runtime config {cfg_path}; Option B path {runtime_rel_js} baked in)")
' "$_index_path" "$_top_name" "$_href_style" "$_self_pair"
    log_ok "Index page: $_index_path"
}


# B07/B08 link check (parity: Assert-RelativePageLinks in the .ps1):
# check_page_links <workspace> [index_href]
# index_href defaults to index.html and is index.html for EVERY
# pair in new installs (index.html in every project, Dbug forensic
# ruling 2026-12-21: index beside dashboard/tutorials everywhere).
# A non-local index_href is still accepted so an old-layout
# subsidiary workspace (no index of its own, linking up and across
# to the outer/top index) can be checked truthfully. Every relative STATIC href/src
# must resolve; no absolute/file/drive-letter href to a sibling page;
# the full relative triangle must be present. Only static markup
# attributes are validated: <script> blocks are stripped first, so JS
# string concatenation / template fragments such as
# href="'+CFG.siblingHref+'" or href="'+href.replace(...) are never
# mistaken for links (their runtime values come from the runtime
# config, whose *_href/siblingHref values are checked below).
check_page_links() {
    local _ws="$1" _index_href="${2:-index.html}"
    python3 - "$_ws" "$_index_href" <<'EOF_LINKCHECK'
import json, os, re, sys
ws, index_href = sys.argv[1], sys.argv[2]
local_index = index_href == "index.html"
pages = (["index.html"] if local_index else []) + ["dashboard.html", "tutorials.html"]
triangle = {"index.html": ["dashboard.html", "tutorials.html"],
            "dashboard.html": [index_href, "tutorials.html"],
            "tutorials.html": [index_href, "dashboard.html"]}
failures = []
def check_href(where, href):
    if not href or href.startswith(("http://", "https://", "mailto:", "data:", "#", "javascript:")):
        return
    # Defence in depth (script blocks are already stripped): a JS
    # concatenation/template fragment is not a static link.
    if "'" in href or "${" in href or "{{" in href:
        return
    if href.startswith(("/", "file:")) or re.match(r"^[A-Za-z]:[\\/]", href):
        failures.append(f"{where}: absolute href {href!r} (PSP: sibling pages are relative)")
        return
    rel = href.split("#")[0].split("?")[0]
    if not rel:
        return
    target = os.path.normpath(os.path.join(ws, rel))
    if not os.path.exists(target):
        failures.append(f"{where}: link {href!r} -> {target} does not exist")
for page in pages:
    path = os.path.join(ws, page)
    if not os.path.isfile(path):
        failures.append(f"{page}: missing at {path}"); continue
    html = open(path, encoding="utf-8", errors="replace").read()
    # Static markup only: drop script BODIES but keep the opening
    # tag, so JS string-built hrefs are ignored and a JS string can
    # never satisfy the triangle check, while a baked
    # <script src="sessions/..."> (Option B) is link-checked.
    static = re.sub(r"(<script\b[^>]*>).*?</script\s*>", r"\1", html, flags=re.I | re.S)
    for need in triangle[page]:
        if f'href="{need}"' not in static and f"href='{need}'" not in static:
            failures.append(f"{page}: triangle link to {need} missing")
    for dq, sq in re.findall(r"(?:href|src)\s*=\s*\"([^\"]*)\"|(?:href|src)\s*=\s*'([^']*)'", static):
        check_href(page, dq or sq)
# Runtime-config hrefs (index cards + dashboard sibling link) are the
# values the JS-built links actually use, so they must also resolve,
# relative to this workspace. Checked in EVERY workspace, not only
# where index.html lives.
# Option B: newest sessions/<GUID_BA>/<ENV>/config runtime config
# (bugworld_runtime.json; pre-rename bugworld-runtime.json is a
# legacy fallback); pre-Option-B workspace/config only as legacy.
import glob as _glob
_cands = []
for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
    _cands += _glob.glob(os.path.join(ws, "sessions", "*", "*",
                                      "config", _name))
cfg_path = max(_cands, key=os.path.getmtime) if _cands else os.path.join(
    ws, "config", "bugworld-runtime.json")  # legacy name/location
if os.path.isfile(cfg_path):
    try:
        cfg = json.load(open(cfg_path, encoding="utf-8"))
        hrefs = [("config siblingHref", cfg.get("siblingHref", ""))]
        for inst in cfg.get("instances", []) or []:
            if isinstance(inst, dict):
                hrefs.append(("config dashboard_href", inst.get("dashboard_href", "")))
                hrefs.append(("config tutorials_href", inst.get("tutorials_href", "")))
        for where, href in hrefs:
            if isinstance(href, str):
                check_href(where, href)
    except Exception as exc:
        failures.append(f"runtime config unreadable: {exc}")
if failures:
    for f in failures:
        print("LINK CHECK FAILED: " + f)
    sys.exit(1)
print(f"OK link check (static relative index/dashboard/tutorials triangle, index href {index_href}): {ws}")
EOF_LINKCHECK
}

# ---------------------------------------------------------------------------
# Scoped Bugworld port purge (Dbug approved 2026-12-20, after RUN7).
# Scans ONLY Bugworld ports (2004/2005/2026 and 5004/5005/5026 ..
# 5904/5905/5926). It acts only on the ports this operation needs, so
# other Bugworld installs are reported, never killed. A holder is
# identified (PID/name/path/cmdline/health). Provably ours (cmdline/cwd
# inside a Bugworld install, or Bugworld health signature) is stopped
# as a process tree, graceful then force. A foreign holder needs the
# typed phrase PURGE FOREIGN PROCESS <pid>; PID <= 4 and this script's
# own ancestry are never touched. BUGWORLD_PURGE_PORTS overrides the
# scan/act list (test hook for throwaway ports).
# ---------------------------------------------------------------------------
bugworld_canonical_ports() {
  if [ -n "${BUGWORLD_PURGE_PORTS:-}" ]; then echo "$BUGWORLD_PURGE_PORTS" | tr ',' ' '; return; fi
  local _p="2004 2005 2026" _b
  for _b in 5000 5100 5200 5300 5400 5500 5600 5700 5800 5900; do
    _p="$_p $((_b+4)) $((_b+5)) $((_b+26))"
  done
  echo "$_p"
}
purge_listeners() {
  python3 - "$@" <<'EOF_PURGE_LISTEN' 2>/dev/null || true
import re, subprocess, sys
ports=set(sys.argv[1:])
try: out=subprocess.run(["ss","-ltnp"],capture_output=True,text=True,timeout=10).stdout
except Exception: out=""
for line in out.splitlines()[1:]:
    f=line.split()
    if len(f)<4: continue
    local=f[3]
    if ":" not in local: continue
    port=local.rsplit(":",1)[1]
    if port not in ports: continue
    m=re.search(r"pid=(\d+)",line)
    print("%s|%s|%s"%(port,local,m.group(1) if m else ""))
EOF_PURGE_LISTEN
}
purge_health_signature() {
  python3 - "$1" "$2" <<'EOF_PURGE_HEALTH' 2>/dev/null
import json,sys,urllib.request
port,pid=sys.argv[1],sys.argv[2]
for path in ("/bughub/v1/health","/health"):
    try:
        with urllib.request.urlopen("http://127.0.0.1:%s%s"%(port,path),timeout=2) as r:
            d=json.load(r)
    except Exception: continue
    svc=str(d.get("service",""))
    if svc=="bughub-orchestrator" and d.get("bughub_root"):
        print("health: bughub-orchestrator root=%s"%d["bughub_root"]); raise SystemExit(0)
    if svc.startswith("activate-") and svc.endswith("-node") and str(d.get("pid",""))==pid:
        print("health: %s pid=%s"%(svc,pid)); raise SystemExit(0)
raise SystemExit(1)
EOF_PURGE_HEALTH
}
purge_is_ours() {
  local _pid="$1" _port="$2" _cmd _cwd _exe
  _cmd="$(tr '\0' ' ' < "/proc/$_pid/cmdline" 2>/dev/null || true)"
  _cwd="$(readlink "/proc/$_pid/cwd" 2>/dev/null || true)"
  _exe="$(readlink "/proc/$_pid/exe" 2>/dev/null || true)"
  case "$_cmd $_cwd $_exe" in *"/.bughub/"*|*"/dbug/"*|*"bugworld_project"*) return 0;; esac
  purge_health_signature "$_port" "$_pid" >/dev/null && return 0
  return 1
}
purge_describe() {
  local _pid="$1" _addr="$2" _name _cmd _cwd _exe
  _name="$(cat "/proc/$_pid/comm" 2>/dev/null || echo unknown)"
  _cmd="$(tr '\0' ' ' < "/proc/$_pid/cmdline" 2>/dev/null || true)"
  _cwd="$(readlink "/proc/$_pid/cwd" 2>/dev/null || true)"
  _exe="$(readlink "/proc/$_pid/exe" 2>/dev/null || true)"
  echo "  holder: PID $_pid, process '$_name', exe '${_exe:-unknown}', cwd '${_cwd:-unknown}', listening on $_addr, command line: ${_cmd:-(unavailable)}"
}
purge_stop_tree() {
  local _pid="$1" _desc _p _w=0
  _desc="$(python3 - "$_pid" <<'EOF_PURGE_DESC' 2>/dev/null || true
import os,sys
root=int(sys.argv[1]); ch={}
for d in os.listdir("/proc"):
    if not d.isdigit(): continue
    try:
        s=open("/proc/%s/stat"%d).read(); pp=int(s[s.rindex(")")+2:].split()[1])
    except Exception: continue
    ch.setdefault(pp,[]).append(int(d))
order=[]; stack=[root]
while stack:
    x=stack.pop()
    for k in ch.get(x,[]):
        if k>4: order.append(k); stack.append(k)
print(" ".join(str(x) for x in order))
EOF_PURGE_DESC
)"
  echo "  stopping process tree: $_pid${_desc:+ descendants $_desc} (graceful first)"
  for _p in $_desc "$_pid"; do [ "$_p" -gt 4 ] && kill "$_p" 2>/dev/null || true; done
  while kill -0 "$_pid" 2>/dev/null && [ "$_w" -lt 5 ]; do sleep 1; _w=$((_w+1)); done
  for _p in $_desc "$_pid"; do
    if [ "$_p" -gt 4 ] && kill -0 "$_p" 2>/dev/null; then kill -9 "$_p" 2>/dev/null || true; fi
  done
  sleep 1
  kill -0 "$_pid" 2>/dev/null && return 1
  return 0
}
purge_bugworld_ports() {
  # $1 = space-separated ports this operation needs.
  local _need=" $1 " _scan _holders _port _addr _pid _purged="" _phrase
  _scan="$(bugworld_canonical_ports) $1"
  echo "Scoped Bugworld port purge: scanning Bugworld ports only; acting only on ports this operation needs:$1"
  _holders="$(purge_listeners $_scan)"
  if [ -z "$_holders" ]; then echo "  purge: no Bugworld port holders found."; return 0; fi
  # Pass 1: confirm every foreign holder BEFORE stopping anything, so
  # a refusal leaves all holders untouched. Read from fd 3 (saved
  # stdin) because the holder loop itself consumes stdin.
  exec 3<&0 || true
  local _confirmed=" "
  while IFS='|' read -r _port _addr _pid; do
    [ -n "${_port:-}" ] && [ -n "${_pid:-}" ] || continue
    case "$_addr" in 127.0.0.1:*|\[::1\]:*) ;; *) continue;; esac
    case "$_need" in *" $_port "*) ;; *) continue;; esac
    if [ "$_pid" -le 4 ] || [ "$_pid" = "$$" ] || [ "$_pid" = "$PPID" ]; then continue; fi
    if ! purge_is_ours "$_pid" "$_port"; then
      purge_describe "$_pid" "$_addr"
      echo "  FOREIGN holder on Bugworld port $_port. It will NOT be stopped unless you type exactly:"
      echo "    PURGE FOREIGN PROCESS $_pid"
      printf 'Type the words, or press Enter to stop safely: '
      _phrase=""; read -r _phrase <&3 || true
      if [ "$_phrase" != "PURGE FOREIGN PROCESS $_pid" ]; then
        echo "STOPPED: foreign holder PID $_pid on port $_port was not purged; no holders were stopped."
        return 1
      fi
      echo "  foreign holder purge confirmed by typed phrase."
      _confirmed="$_confirmed$_pid "
    fi
  done <<< "$_holders"
  while IFS='|' read -r _port _addr _pid; do
    [ -n "${_port:-}" ] || continue
    case "$_addr" in 127.0.0.1:*|\[::1\]:*) ;; *) echo "  info: port $_port non-loopback listener $_addr PID ${_pid:-unknown}; not touched."; continue;; esac
    if [ -z "${_pid:-}" ]; then
      case "$_need" in *" $_port "*) echo "STOPPED: port $_port held by a process not visible to this user; cannot identify or purge it."; return 1;; *) echo "  info: port $_port held (PID unknown), not needed here; left alone."; continue;; esac
    fi
    purge_describe "$_pid" "$_addr"
    case "$_need" in *" $_port "*) ;; *) echo "  info: port $_port is not needed by this operation; holder left alone."; continue;; esac
    if [ "$_pid" -le 4 ] || [ "$_pid" = "$$" ] || [ "$_pid" = "$PPID" ]; then
      echo "STOPPED: port $_port holder PID $_pid is protected (PID <= 4 or this script); never purged."; return 1
    fi
    if purge_is_ours "$_pid" "$_port"; then
      echo "  provably Bugworld (path/health signature); purging."
    else
      case "$_confirmed" in *" $_pid "*) echo "  foreign holder PID $_pid purge was confirmed in pass 1; purging.";;
        *) echo "STOPPED: foreign holder PID $_pid on port $_port was not confirmed; not purged."; return 1;; esac
    fi
    purge_stop_tree "$_pid" || { echo "STOPPED: holder PID $_pid on port $_port would not stop."; return 1; }
    _purged="$_purged $_port/PID$_pid"
  done <<< "$_holders"
  local _w=0
  while [ "$_w" -lt 10 ]; do
    local _still=""
    while IFS='|' read -r _port _addr _pid; do
      [ -n "${_port:-}" ] || continue
      case "$_need" in *" $_port "*) case "$_addr" in 127.0.0.1:*|\[::1\]:*) _still="$_still $_port";; esac;; esac
    done <<< "$(purge_listeners $_scan)"
    [ -z "$_still" ] && break
    sleep 1; _w=$((_w+1))
  done
  if [ -n "${_still:-}" ]; then echo "STOPPED: Bugworld port(s) still busy after purge wait:$_still"; return 1; fi
  echo "  purge verified: needed Bugworld ports are free on loopback.${_purged:+ Purged:$_purged}"
  return 0
}

run_project_parent() {
    [ "$FORK_MODE" = "non-root" ] || return 0
    log_section "WHAT WILL HAPPEN - PLEASE READ THIS FIRST"
    log_info "Scenario two: $INSTANCE_COUNT instance(s) under $PROJECT_ROOT"
    log_info "Flat layout: $PROJECT_NAME holds .bughub, dbug and bugworld_project_1 .. bugworld_project_$((INSTANCE_COUNT - 1)) side by side (not nested)."
    log_info "Each bugworld_project_N folder holds its own .bughub/dbug pair."
    log_info "Ports: pair n unelevated UCI 5004+(n-1)*100 (ending 04), unelevated UBI 5005+(n-1)*100 (ending 05), Orchestrator 5000+(n-1)*100+$ORCH_YEAR_ENDING (Bugworld $BUGWORLD_YEAR ending); six running servers for two instances; DBPA bump +10000 if occupied. Elevated UCI ending 24 is NOT started (UCI is unelevated). Supervisor starts no canonical services by default."
    # Hierarchy: a senior pair above the chosen location (root .bughub
    # is the number one boss) stays dominant; otherwise this project's
    # top folder Orchestrator is the dominant central hub.
    local _senior_above _top_role _top_rank _dominant_root _dominant_port
    _senior_above="$(find_senior_above "$CHOSEN_LOCATION")"
    # Whole-machine scan verdict (stage 1): an existing top elsewhere
    # on the machine is the port-leasing authority even if it is not
    # an ancestor of the chosen location. Ambiguous multiple outers
    # with no root pair fail closed before anything is created.
    if [ "$SCAN_AUTHORITY_KIND" = "ambiguous_healthy" ]; then
        log_fatal "Machine scan found multiple healthy scenario-two outers and no healthy root pair, so the port-leasing authority is ambiguous. Nothing has been changed; confirm one with BUGWORLD_CONFIRM_EXISTING_TOP=<path> or tidy up first."
    fi
    # Root/home-root position outranks an ancestor outer elsewhere.
    if { [ "$SCAN_AUTHORITY_REASON" = "root-position" ] || [ "$SCAN_AUTHORITY_REASON" = "home-root-position" ]; } && [ -n "$SCAN_AUTHORITY_PATH" ] && [ "$SCAN_AUTHORITY_PATH" != "$PROJECT_ROOT" ]; then
        _senior_above="$SCAN_AUTHORITY_PATH"
        log_info "Machine scan: position dominant at $SCAN_AUTHORITY_PATH ($SCAN_AUTHORITY_REASON) outranks any ancestor; this project will be its subsidiary."
    elif [ -z "$_senior_above" ] && [ -n "$SCAN_AUTHORITY_PATH" ] && [ "$SCAN_AUTHORITY_PATH" != "$PROJECT_ROOT" ]; then
        _senior_above="$SCAN_AUTHORITY_PATH"
        log_info "Machine scan: existing top at $SCAN_AUTHORITY_PATH ($SCAN_AUTHORITY_KIND, $SCAN_AUTHORITY_REASON) is the port-leasing authority; this project will be its subsidiary."
    elif [ -z "$_senior_above" ] && [ "$SCAN_AUTHORITY_REASON" = "stale-only" ]; then
        log_warn "Machine scan found stale Bug World folder(s) (see warnings above); none holds root/home-root position, is running/healthy or user-confirmed, so none is given dominance - this project stands as its own dominant."
    fi
    if [ -n "$_senior_above" ]; then
        _top_role="subsidiary"; _top_rank=1
        _dominant_root="$_senior_above/.bughub"
        _dominant_port="$(declared_orchestrator_port "$_senior_above")"
        log_info "Hierarchy: existing top at $_senior_above is the dominant central hub; $PROJECT_NAME will be its subsidiary and defer up to it."
    else
        _top_role="dominant"; _top_rank=0
        _dominant_root="$PROJECT_ROOT/.bughub"; _dominant_port=""
        log_info "Hierarchy: no healthy or user-confirmed existing top, so the $PROJECT_NAME Orchestrator will be the most senior dominant (central hub); flat sibling pairs defer directly to it."
    fi
    if [ "$PORT_OFFSET" -ne 0 ]; then
        log_warn "Test hook: --port-offset $PORT_OFFSET shifts requested ports (live ports untouched)."
    fi
    log_info "Username: $USER_NAME (display only). ENV: $ENV_VALUE. Bugworld $BUGWORLD_YEAR."
    offer_delete_stale_folders "$PROJECT_ROOT"
    # B04/B05: plan is generated from the validated path; re-validate
    # immediately before confirmation so the printed plan can never
    # describe a forbidden target. Nothing created yet at this point.
    if [ "$PROJECT_ROOT_PREEXISTED_EMPTY" = "true" ]; then
        validate_project_target "$CHOSEN_LOCATION" "$PROJECT_NAME" 1 1 || log_fatal "$VALIDATION_ERROR $(truthful_nothing_changed "$PROJECT_ROOT")"
    else
        validate_project_target "$CHOSEN_LOCATION" "$PROJECT_NAME" 1 0 || log_fatal "$VALIDATION_ERROR $(truthful_nothing_changed "$PROJECT_ROOT")"
    fi
    printf '\n%s\n' "If you are happy with the plan above, type exactly this and press Enter:"
    confirm_typed_phrase "INITIALIZE IPO REGIME" || log_fatal "Those words did not match after 3 attempts, so no install was started. $(truthful_nothing_changed "$PROJECT_ROOT")"
    local _purge_ports="" _lvl
    for ((_lvl=0; _lvl<INSTANCE_COUNT; _lvl++)); do
        _purge_ports="$_purge_ports $((5004 + _lvl * 100 + PORT_OFFSET)) $((5005 + _lvl * 100 + PORT_OFFSET)) $((5000 + _lvl * 100 + ORCH_YEAR_ENDING + PORT_OFFSET))"
    done
    purge_bugworld_ports "$_purge_ports" || log_fatal "Scoped Bugworld port purge did not clear the ports this install needs. No install was started."
    local _level=0 _parent="$PROJECT_ROOT" _ubi _uci _orch _log _status
    local _prev_parent="$_parent" _prev_orch="" _top_orch="" _manifest_entries=""
    while [ "$_level" -lt "$INSTANCE_COUNT" ]; do
        local _pair=$((_level + 1))
        _ubi=$((5005 + _level * 100 + PORT_OFFSET)); _uci=$((5004 + _level * 100 + PORT_OFFSET)); _orch=$((5000 + _level * 100 + ORCH_YEAR_ENDING + PORT_OFFSET))
        local _ubi_req="$_ubi" _uci_req="$_uci" _orch_req="$_orch"
        _uci="$(dbpa_resolve "$_uci" "pair $_pair unelevated UCI")"
        _ubi="$(dbpa_resolve "$_ubi" "pair $_pair unelevated UBI")"
        _orch="$(dbpa_resolve "$_orch" "pair $_pair Orchestrator")"
        mkdir -p "$_parent"
        log_section "Instance $_pair of $INSTANCE_COUNT: $_parent (UCI $_uci, UBI $_ubi, Orchestrator $_orch)"
        _log="$(mktemp)"
        set +e
        local _role _rank _parent_root _parent_port
        if [ "$_pair" -eq 1 ]; then
            _role="$_top_role"; _rank="$_top_rank"
            if [ -n "$_senior_above" ]; then _parent_root="$_dominant_root"; _parent_port="$_dominant_port";
            else _parent_root=""; _parent_port=""; fi
            # Only a dominant top folder's own port is the dominant port;
            # an external dominant with no readable config stays unknown.
            if [ "$_top_role" = "dominant" ] && [ -z "$_dominant_port" ]; then _dominant_port="$_orch"; fi
        else
            _role="subsidiary"; _rank=$((_top_rank + _level))
            _parent_root="$PROJECT_ROOT/.bughub"; _parent_port="$_top_orch"
        fi
        BUGWORLD_SCAN_DONE=1 bash "$0" --child-tenancy --allow-outside-home \
            --dbug-root "$_parent/dbug" --bughub-root "$_parent/.bughub" \
            --pair-index "$_pair" --seniority "pair_$_pair" \
            --hierarchy-role "$_role" --seniority-rank "$_rank" \
            --dominant-bughub-root "$_dominant_root" \
            --dominant-orchestrator-port "$_dominant_port" \
            --parent-bughub-root "$_parent_root" \
            --parent-orchestrator-port "$_parent_port" \
            --project-root "$PROJECT_ROOT" --top-folder-name "$PROJECT_NAME" \
            --total-instances "$INSTANCE_COUNT" --port-offset "$PORT_OFFSET" \
            --ubi-port "$_ubi" --uci-port "$_uci" --orchestrator-port "$_orch" \
            --env "$ENV_VALUE" --user-name "$USER_NAME" \
            --protocol-version "$PROTOCOL_VERSION" --now-utc "${NOW_UTC:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}" > "$_log" 2>&1
        _status=$?
        set -e
        cat "$_log"; rm -f "$_log"
        if [ "$_status" -ne 0 ]; then
            if [ "$_pair" -eq 1 ] && [ "$PROJECT_ROOT_PREEXISTED_EMPTY" != "true" ] && [ -d "$PROJECT_ROOT" ]; then
                # B05 rollback: no instance completed and this run
                # created PROJECT_ROOT, so remove exactly that tree
                # (stopping only processes provably inside it first).
                log_warn "Instance 1 failed; rolling back the project folder this run created: $PROJECT_ROOT"
                python3 - "$PROJECT_ROOT" <<'EOF_ROLLBACK_STOP' || true
import os, signal, sys, time
root = sys.argv[1]
def ours(pid):
    try:
        cmd = open(f"/proc/{pid}/cmdline", "rb").read().decode("utf-8", "replace")
        cwd = os.readlink(f"/proc/{pid}/cwd")
    except OSError:
        return False
    return (root + "/") in cmd or cwd == root or cwd.startswith(root + "/")
pids = [int(d) for d in os.listdir("/proc") if d.isdigit() and int(d) != os.getpid() and ours(int(d))]
for pid in pids:
    try: os.kill(pid, signal.SIGTERM)
    except OSError: pass
time.sleep(2)
for pid in pids:
    try: os.kill(pid, 0); os.kill(pid, signal.SIGKILL)
    except OSError: pass
print(f"rollback: stopped {len(pids)} process(es) provably inside {root}")
EOF_ROLLBACK_STOP
                rm -rf -- "$PROJECT_ROOT"
                if [ -e "$PROJECT_ROOT" ]; then
                    log_fatal "Instance $_pair could not be created (exit $_status) and rollback left $PROJECT_ROOT behind. Leftover: $PROJECT_ROOT - remove it with: delete_ipo_regime.v2.2-draft2.sh --project $PROJECT_ROOT"
                fi
                log_fatal "Instance $_pair could not be created (exit $_status). Rolled back: $PROJECT_ROOT was created by this run and has been removed; verified gone. Nothing else was changed."
            fi
            log_fatal "Instance $_pair could not be created (exit $_status). Earlier instances are left exactly as they are under $PROJECT_ROOT (listed in the log above); no silent cleanup was attempted. Remove the whole project with: delete_ipo_regime.v2.2-draft2.sh --project $PROJECT_ROOT"
        fi
        # Record requested vs bound ports (DBPA evidence) in the pair config.
        python3 - "$_parent/.bughub/config/port-binding.json" "$_pair" "$_ubi_req" "$_ubi" "$_orch_req" "$_orch" "$_uci_req" "$_uci" <<'EOF_BINDING'
import json, sys
path, pair, ubi_req, ubi, orch_req, orch, uci_req, uci = sys.argv[1], int(sys.argv[2]), *map(int, sys.argv[3:])
json.dump({"pair_index": pair, "unelevated_ubi_requested": ubi_req, "unelevated_ubi_bound": ubi,
           "unelevated_uci_requested": uci_req, "unelevated_uci_bound": uci,
           "orchestrator_requested": orch_req, "orchestrator_bound": orch,
           "dbpa_bumps": {"ubi": (ubi-ubi_req)//10000, "uci": (uci-uci_req)//10000, "orchestrator": (orch-orch_req)//10000}},
          open(path, "w"), indent=2)
EOF_BINDING
        _manifest_entries="$_manifest_entries
$_pair|$_role|$_rank|$_parent|$_ubi|$_orch|$_parent_root|$_uci"
        _prev_parent="$_parent"; _prev_orch="$_orch"; [ "$_level" -eq 0 ] && _top_orch="$_orch"
        _level=$((_level + 1))
        _parent="$PROJECT_ROOT/bugworld_project_$_level"
    done
    export BUGWORLD_DOMINANCE_REASON="$SCAN_AUTHORITY_REASON" BUGWORLD_SCAN_DECISIONS="$SCAN_CANDIDATE_DECISIONS"
    # Hierarchy manifest behind the Bugworld fork (Dbug ruling
    # 2026-12-21 15:22 GMT, refined 15:22-15:29 GMT): hierarchy.json
    # is written to sessions/<GUID_BA>/<ENV>/config/hierarchy.json
    # in EVERY pair, each copy carrying the whole declared chain
    # plus a "self" object for that pair (role, seniority_rank,
    # underneath_dominant_bughub) and dominant_orchestrator_location
    # (where the dominant bughub Orchestrator service is in the
    # filesystem at large: relative path from this file, plus the
    # absolute dominant_bughub_root recorded at install). PURPOSE:
    # from inside every Bugworld you must be able to know its
    # position in the hierarchy - whether it sits underneath the
    # dominant bughub, and where that dominant Orchestrator is.
    # RATIONALE for the Bugworld fork: saved in
    # sessions/<GUID_BA>/<ENV>/config it survives a reset of the
    # client; the client bugbase and client-fork config
    # (sessions/<GUID_CA>/...) are lost on client reset, while
    # Bugworld-fork config survives. PSP tension, recorded
    # honestly: the absolute dominant_bughub_root goes stale on
    # transplant, while the relative path survives whole-tree
    # moves but not separation from an external dominant - so both
    # are recorded, clearly labelled. It is NOT written to
    # .bughub/config/hierarchy.json (old location; delete still
    # recognises it as a legacy marker). The parent does not know
    # the GUID_BAs: per pair, the BA config dir is found by globbing
    # <pair>/dbug/workspace/sessions/*/<ENV>/config/identity.json
    # (BA config has identity.json/guid_ca.json; the CA config has
    # client_profile.json instead). (If the dominant is an external
    # root pair, its own manifest is NOT rewritten by this draft -
    # flagged: dominant-side registration protocol still to be
    # defined.)
    printf '%s\n' "$_manifest_entries" | python3 -c '
import glob, json, os, sys
dominant_root, dominant_port, top_role, project_root, top_name, env = sys.argv[1:7]
pairs = []
for line in sys.stdin:
    line = line.strip()
    if not line: continue
    pair, role, rank, parent, ubi, orch, parent_root, uci = line.split("|")
    pairs.append({"pair_index": int(pair), "role": role,
                  "seniority_rank": int(rank), "pair_parent": parent,
                  "bughub_root": parent + "/.bughub",
                  "unelevated_ubi_port": int(ubi), "unelevated_uci_port": int(uci),
                  "orchestrator_port": int(orch),
                  "parent_bughub_root": parent_root or None})
manifest = {"design_status": "deterministic_dominance_douglas_2026-12-20",
           "dominance_reason": (os.environ.get("BUGWORLD_DOMINANCE_REASON") if os.environ.get("BUGWORLD_DOMINANCE_REASON") not in ("", "stale-only", "none") else ("ancestor" if top_role == "subsidiary" else "new-install")),
           "scan_candidate_decisions": [l for l in os.environ.get("BUGWORLD_SCAN_DECISIONS", "").splitlines() if l],
           "stale_folder_decisions": [l for l in os.environ.get("BUGWORLD_STALE_FOLDER_DECISIONS", "").splitlines() if l],
           "central_hub": "dominant leases/releases ports; subsidiaries defer directly to the dominant",
           "dominant_bughub_root": dominant_root,
           "dominant_orchestrator_port": int(dominant_port) if dominant_port else None,
           "project_root": project_root, "top_folder_name": top_name,
           "top_role": top_role, "pairs": pairs}
for entry in pairs:
    parent = entry["pair_parent"]
    cands = sorted(glob.glob(os.path.join(
        parent, "dbug", "workspace", "sessions", "*", env, "config",
        "identity.json")))
    if not cands:
        raise SystemExit(
            "STOPPED: hierarchy manifest cannot be written for pair "
            + str(entry["pair_index"]) + ": no sessions/<GUID_BA>/"
            + env + "/config/identity.json under " + parent
            + ". The install remains in place; delete it and retry.")
    def orch_match(identity_path):
        cfg_dir = os.path.dirname(identity_path)
        for name in ("bugworld_runtime.json", "bugworld-runtime.json"):
            try:
                data = json.load(open(os.path.join(cfg_dir, name),
                                      encoding="utf-8"))
                if int((data.get("ports") or {}).get("orchestrator")
                       or 0) == entry["orchestrator_port"]:
                    return True
            except Exception:
                pass
        return False
    matches = [c for c in cands if orch_match(c)]
    chosen = max(matches or cands, key=os.path.getmtime)
    out = os.path.join(os.path.dirname(chosen), "hierarchy.json")
    doc = dict(manifest)
    # Own position explicitly: underneath the dominant bughub
    # unless this pair IS the dominant (an external dominant makes
    # every pair in this project underneath it).
    underneath = (os.path.normpath(entry["bughub_root"])
                  != os.path.normpath(dominant_root))
    doc["self"] = {"pair_index": entry["pair_index"],
                   "role": entry["role"],
                   "seniority_rank": entry["seniority_rank"],
                   "pair_parent": parent,
                   "underneath_dominant_bughub": underneath}
    # Where the dominant Orchestrator service is in the filesystem
    # at large. Relative path resolves per PSP when the whole tree
    # moves together; absolute root is as recorded at install and
    # answers the external-dominant case (it goes stale on
    # transplant - see the write-site comment above).
    doc["dominant_orchestrator_location"] = {
        "dominant_bughub_root_relative_to_this_file":
            os.path.relpath(dominant_root, os.path.dirname(out))
              .replace(os.sep, "/"),
        "dominant_bughub_root": dominant_root,
        "dominant_orchestrator_port":
            int(dominant_port) if dominant_port else None}
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(doc, fh, indent=2); fh.write("\n")
    print("OK hierarchy manifest (pair %s, %s): %s"
          % (entry["pair_index"], entry["role"], out))
' "$_dominant_root" "$_dominant_port" "$_top_role" "$PROJECT_ROOT" "$PROJECT_NAME" "$ENV_VALUE"
    log_ok "Hierarchy manifest: sessions/<GUID_BA>/$ENV_VALUE/config/hierarchy.json in every pair ($INSTANCE_COUNT pair(s), each with its own self object; dominant: $_dominant_root; no .bughub/config/hierarchy.json written)"
    # Douglas ruling 2026-12-18: supervisor check records ALL running
    # servers in services_manifest.json with timestamp + activated/
    # running status. Each child recorded its own three; now the
    # parent health-probes every server and finalises EVERY instance
    # manifest (dominant and subsidiaries alike) with the full set:
    # six servers for two instances (Orchestrator + unelevated UCI +
    # unelevated UBI per instance). Canonical services stay empty;
    # supervisor still starts none of them by default.
    log_section "Supervisor check: recording all running servers in services_manifest.json"
    printf '%s\n' "$_manifest_entries" | python3 -c '
import glob, json, os, sys, datetime, urllib.request
project_root, top_name = sys.argv[1], sys.argv[2]
now = datetime.datetime.now(datetime.timezone.utc).isoformat()
servers, manifest_paths = [], []
for line in sys.stdin:
    line = line.strip()
    if not line: continue
    pair, role, rank, parent, ubi, orch, parent_root, uci = line.split("|")
    pair = int(pair)
    project = top_name if pair == 1 else f"bugworld_project_{pair - 1}"
    for name, node, port, canon, path in [
        ("bughub-orchestrator", "ORCHESTRATOR", int(orch), None, "/bughub/v1/health"),
        ("activate-uci-node", "UCI", int(uci), 2004, "/health"),
        ("activate-ubi-node", "UBI", int(ubi), 2005, "/health")]:
        url = f"http://127.0.0.1:{port}{path}"
        try:
            with urllib.request.urlopen(url, timeout=3) as r:
                ok = r.status == 200
        except Exception:
            ok = False
        entry = {"name": name, "instance": project, "project": project,
                 "pair_index": pair, "role": role, "node": node,
                 "elevation": "unelevated", "port": port,
                 "status": "activated/running" if ok else "not_responding",
                 "timestamp": now, "checked_at": now, "health_url": url}
        # Grade 0: unelevated nodes graded by verified running state;
        # Orchestrator is a service, not graded.
        if node in ("UCI", "UBI"):
            entry["grade"] = "0.2" if ok else "0.1"
        else:
            entry["graded"] = False
        if canon: entry["canonical_port"] = canon
        servers.append(entry)
    manifest_paths += sorted(glob.glob(os.path.join(
        parent, "dbug", "workspace", "sessions", "*", "0", "config",
        "services_manifest.json")))
for mp in manifest_paths:
    m = json.load(open(mp))
    m["running_servers"] = servers
    m["running_servers_recorded_at"] = now
    m["running_servers_scope"] = "all instances (six servers for two instances)"
    m.setdefault("canonical_services", [])
    m["supervisor_default_start_canonical_services"] = False
    json.dump(m, open(mp, "w"), indent=2)
    print(f"OK services_manifest.json running servers recorded ({len(servers)}): {mp}")
for e in servers:
    print("INFO running server: %s %s:%s %s at %s" % (e["project"], e["node"], e["port"], e["status"], now))
' "$PROJECT_ROOT" "$PROJECT_NAME"
    log_ok "services_manifest.json CHECKED: all running servers recorded with timestamp and activated/running status; canonical services empty, supervisor starts none by default"
    hierarchy_report "$PROJECT_ROOT" "$_top_role"
    # Runtime index page (Douglas, 2026-12-18; location ruled by Dbug
    # 2026-12-19; every-pair ruled 2026-12-21): index.html is built
    # in EVERY pair's dbug/workspace next to dashboard.html (memory-
    # wall rule), each listing every active dashboard (2 up to 10 in
    # scenario two) with hrefs relative to that pair's index, then
    # open ONLY the top index page in the default browser;
    # dashboards are reached via its links. Guarded, never fatal.
    local _i_pair _i_rest _i_ws
    while IFS='|' read -r _i_pair _i_rest; do
        [ -n "$_i_pair" ] || continue
        if [ "$_i_pair" -eq 1 ]; then
            _i_ws="$PROJECT_ROOT/dbug/workspace"
        else
            _i_ws="$PROJECT_ROOT/bugworld_project_$((_i_pair - 1))/dbug/workspace"
        fi
        printf '%s\n' "$_manifest_entries" | write_index_page "$_i_ws/index.html" "$PROJECT_NAME" workspace "$_i_pair"
    done <<< "$_manifest_entries"
    # B07: every workspace now has its own index.html (written
    # above, before any checking); dashboard/tutorials in every
    # pair link to the index beside them (index.html). Verify the
    # relative triangle in EVERY instance workspace, and check them
    # all before failing, so one bad workspace never hides the
    # state of the others (parity: Assert-RelativePageLinks .ps1).
    local _e_pair _e_rest _e_ws _link_failed=0
    while IFS='|' read -r _e_pair _e_rest; do
        [ -n "$_e_pair" ] || continue
        if [ "$_e_pair" -eq 1 ]; then
            _e_ws="$PROJECT_ROOT/dbug/workspace"
        else
            _e_ws="$PROJECT_ROOT/bugworld_project_$((_e_pair - 1))/dbug/workspace"
        fi
        check_page_links "$_e_ws" "index.html" || _link_failed=1
    done <<< "$_manifest_entries"
    if [ "$_link_failed" -ne 0 ]; then
        echo "STOPPED: page link check failed (see LINK CHECK FAILED lines above). The project remains at $PROJECT_ROOT; delete it with: delete_ipo_regime.v2.2-draft2.sh --project $PROJECT_ROOT" >&2
        exit 1
    fi
    open_dashboard_pages "$PROJECT_ROOT/dbug/workspace/index.html"
    log_section "DONE - YOUR BUGWORLD PROJECT IS READY"
    log_ok "$INSTANCE_COUNT instance(s) created under $PROJECT_ROOT, each a separate tenancy. Core three per instance auto-start by default yes (Orchestrator service not graded; unelevated UBI/UCI Grade 0.2 when verified running, Grade 0.1 not running without Python — see each dashboard/tutorials.html)."
    log_ok "Delete with: delete_ipo_regime.v2.2-draft2.sh --project $PROJECT_ROOT"
    exit 0
}
run_project_parent

# ---------------------------------------------------------------------------
# HIERARCHY DECLARATION for this pair (root or child tenancy).
# Parent runs pass role/rank/dominant/parent explicitly; a standalone
# run derives them structurally (look-up). Declared in bughub.json and
# bugbase.db — Muse's proposal, NOT confirmed by Dbug (flagged).
# ---------------------------------------------------------------------------
PAIR_PARENT="$(dirname "$BUGHUB_ROOT")"
if [ -z "$HIERARCHY_ROLE" ]; then
    _senior_above="$(find_senior_above "$(dirname "$PAIR_PARENT")")"
    if [ "$FORK_MODE" = "root" ] || [ -z "$_senior_above" ]; then
        HIERARCHY_ROLE="dominant"; SENIORITY_RANK="${SENIORITY_RANK:-0}"
        DOMINANT_BUGHUB_ROOT="${DOMINANT_BUGHUB_ROOT:-$BUGHUB_ROOT}"
        DOMINANT_ORCHESTRATOR_PORT="${DOMINANT_ORCHESTRATOR_PORT:-$ORCHESTRATOR_PORT}"
    else
        HIERARCHY_ROLE="subsidiary"; SENIORITY_RANK="${SENIORITY_RANK:-1}"
        PARENT_BUGHUB_ROOT="${PARENT_BUGHUB_ROOT:-$_senior_above/.bughub}"
        DOMINANT_BUGHUB_ROOT="${DOMINANT_BUGHUB_ROOT:-$_senior_above/.bughub}"
        DOMINANT_ORCHESTRATOR_PORT="${DOMINANT_ORCHESTRATOR_PORT:-$(declared_orchestrator_port "$_senior_above")}"
    fi
fi
[ -n "$SENIORITY_RANK" ] || SENIORITY_RANK=0
[ -n "$DOMINANT_BUGHUB_ROOT" ] || DOMINANT_BUGHUB_ROOT="$BUGHUB_ROOT"
# An external dominant with no readable config keeps an unknown (null)
# port; only the dominant itself defaults to its own Orchestrator port.
if [ "$HIERARCHY_ROLE" = "dominant" ] && [ -z "$DOMINANT_ORCHESTRATOR_PORT" ]; then
    DOMINANT_ORCHESTRATOR_PORT="$ORCHESTRATOR_PORT"
fi
DOMINANT_ORCHESTRATOR_PORT_JSON="${DOMINANT_ORCHESTRATOR_PORT:-null}"
[ -n "$TOP_FOLDER_NAME" ] || TOP_FOLDER_NAME="$(basename "${PROJECT_ROOT_PATH:-$PAIR_PARENT}")"
if [ -n "$PAIR_INDEX" ]; then
    CANONICAL_BASE=$((5000 + (PAIR_INDEX - 1) * 100 + PORT_OFFSET))
else
    CANONICAL_BASE=2000
fi
if [ -n "$PARENT_BUGHUB_ROOT" ]; then
    PARENT_BUGHUB_ROOT_JSON="\"$PARENT_BUGHUB_ROOT\""
else
    PARENT_BUGHUB_ROOT_JSON="null"
fi
CANONICAL_SERVICES_JSON="$(canonical_services_json "$CANONICAL_BASE")"
HIERARCHY_JSON="$(python3 - "$HIERARCHY_ROLE" "$SENIORITY_RANK" "$DOMINANT_BUGHUB_ROOT" \
    "$DOMINANT_ORCHESTRATOR_PORT" "$PARENT_BUGHUB_ROOT" "$PARENT_ORCHESTRATOR_PORT" \
    "$PROJECT_ROOT_PATH" "$TOP_FOLDER_NAME" "$TOTAL_INSTANCES" <<'EOF_HIERJSON'
import json, sys
role, rank, dom_root, dom_port, par_root, par_port, proj, top, total = sys.argv[1:10]
print(json.dumps({
    "design_status": "deterministic_dominance_douglas_2026-12-20",
    "dominance_reason": __import__("os").environ.get("BUGWORLD_DOMINANCE_REASON") or ("new-install" if role == "dominant" else "ancestor"),
    "role": role, "seniority_rank": int(rank),
    "central_hub": role == "dominant",
    "leases_managed_by": "dominant",
    "dominant_bughub_root": dom_root,
    "dominant_orchestrator_port": int(dom_port) if dom_port else None,
    "parent_bughub_root": par_root or None,
    "parent_orchestrator_port": int(par_port) if par_port else None,
    "project_root": proj or None, "top_folder_name": top or None,
    "total_instances": int(total) if total else None,
}))
EOF_HIERJSON
)"

# ---------------------------------------------------------------------------
# Timestamps (port of the .ps1 ISO-8601 'o' format and yyMMdd_HHmmss_ffffff; JSON snake_case underscores, Dbug 2026-12-21)
# ---------------------------------------------------------------------------
TIMESTAMP_ISO="$(date -u +"%Y-%m-%dT%H:%M:%S.%6NZ")"
TIMESTAMP_FILE="$(date -u +"%y%m%d_%H%M%S_%6N")"
MACHINE_NAME="$(hostname)"

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
WORKSPACE_ROOT="$DBUG_ROOT/workspace"
SECRETS_ROOT="$WORKSPACE_ROOT/.secrets"
SECRETS_ARCHIVE_ROOT="$SECRETS_ROOT/.archive"
SESSIONS_ROOT="$WORKSPACE_ROOT/sessions"

BUGWORLD_SESSION_ROOT="$SESSIONS_ROOT/$GUID_BA"
BUGWORLD_ENV_ROOT="$BUGWORLD_SESSION_ROOT/$ENV_VALUE"
BUGWORLD_CONFIG_ROOT="$BUGWORLD_ENV_ROOT/config"
BUGWORLD_DB_ROOT="$BUGWORLD_ENV_ROOT/db"
BUGWORLD_LOGS_ROOT="$BUGWORLD_ENV_ROOT/logs"

CLIENT_SESSION_ROOT="$SESSIONS_ROOT/$GUID_CA"
CLIENT_ENV_ROOT="$CLIENT_SESSION_ROOT/$ENV_VALUE"
CLIENT_CONFIG_ROOT="$CLIENT_ENV_ROOT/config"
CLIENT_DB_ROOT="$CLIENT_ENV_ROOT/db"
CLIENT_LOGS_ROOT="$CLIENT_ENV_ROOT/logs"

BUGHUB_CONFIG_ROOT="$BUGHUB_ROOT/config"
BUGHUB_DB_ROOT="$BUGHUB_ROOT/db"
BUGHUB_LOGS_ROOT="$BUGHUB_ROOT/logs"
BUGHUB_RUNTIME_ROOT="$BUGHUB_ROOT/runtime"
BUGHUB_ARCHIVE_ROOT="$BUGHUB_ROOT/.archive"
BUGHUB_ARCHIVE_DOWNLOADS_ROOT="$BUGHUB_ARCHIVE_ROOT/downloads"
BUGHUB_SRC_ROOT="$BUGHUB_ROOT/src"
BUGHUB_SRC_ROUTES_ROOT="$BUGHUB_SRC_ROOT/routes"
BUGHUB_SRC_ARCHIVE_ROOT="$BUGHUB_SRC_ROOT/.archive"

MASTER_VAULT_PATH="$SECRETS_ROOT/bugworld_session_vault.json"
PUBLIC_RECORD_PATH="$SECRETS_ROOT/bugworld_session_${TIMESTAMP_FILE}.json"
JOURNAL_PATH="$SECRETS_ARCHIVE_ROOT/ipo_regime_journal_${TIMESTAMP_FILE}.json"
GUID_CA_POINTER_PATH="$BUGWORLD_CONFIG_ROOT/guid_ca.json"
IPO_VALIDATOR_BA_PATH="$BUGWORLD_CONFIG_ROOT/ata_state.json"
IPO_VALIDATOR_CA_PATH="$CLIENT_CONFIG_ROOT/ata_state.json"
CLIENT_PROFILE_PATH="$CLIENT_CONFIG_ROOT/client_profile.json"
IDENTITY_PATH="$BUGWORLD_CONFIG_ROOT/identity.json"

BUGHUB_CONFIG_PATH="$BUGHUB_CONFIG_ROOT/bughub.json"
BUGHUB_DB_PATH="$BUGHUB_DB_ROOT/bugbase.db"
SESSION_DB_PATH="$BUGWORLD_DB_ROOT/bugbase.db"
# Client bugbase (Grade 0 home, Dbug 2026-12-19): unelevated node rows +
# grade live here, NOT in a BUGWORLD/admin bugbase (pre-foundation).
CLIENT_DB_PATH="$CLIENT_DB_ROOT/bugbase.db"
SCHEMA_PATH="$BUGHUB_RUNTIME_ROOT/bugbase-schema.sql"
INITIALIZER_PATH="$BUGHUB_RUNTIME_ROOT/initialize-bugbase.js"
INITIALIZER_CONFIG_PATH="$BUGHUB_RUNTIME_ROOT/initialize-bugbase.json"
SEED_SCRIPT_PATH="$BUGHUB_RUNTIME_ROOT/seed-ipo-bootstrap-lease.js"
SEED_CONFIG_PATH="$BUGHUB_RUNTIME_ROOT/seed-ipo-bootstrap-lease.json"
RECORD_PTS_SCRIPT_PATH="$BUGHUB_RUNTIME_ROOT/record-pts.js"
RECORD_PTS_CONFIG_PATH="$BUGHUB_RUNTIME_ROOT/record-pts.json"

# ---------------------------------------------------------------------------
# File helpers — never overwrite an existing file (port of New-TextFile).
# Restricted files: chmod 600. Restricted directories: chmod 700 (A-08).
# ---------------------------------------------------------------------------
make_dir() {
    local _path="$1"
    local _restricted="${2:-0}"
    if [ ! -d "$_path" ]; then
        mkdir -p "$_path"
        log_ok "Created directory: $_path"
    else
        log_info "Directory already exists: $_path"
    fi
    if [ "$_restricted" = "1" ]; then chmod 700 "$_path"; fi
}

write_new_file() {
    # write_new_file <path> <restricted 0|1> ; content arrives on stdin.
    local _path="$1"
    local _restricted="${2:-0}"
    local _parent
    _parent="$(dirname "$_path")"
    [ -d "$_parent" ] || mkdir -p "$_parent"
    if [ -e "$_path" ]; then
        # Explicit overwrite choice (existing root pair menu [3]):
        # refresh generated code/config/pages, never secrets/databases.
        if [ "${OVERWRITE_GENERATED:-false}" = "true" ]; then
            case "$_path" in
                */.secrets/*|*.db)
                    log_warn "File already exists and was not overwritten (protected): $_path"
                    cat > /dev/null
                    return 0 ;;
                *)
                    cat > "$_path"
                    if [ "$_restricted" = "1" ]; then chmod 600 "$_path"; fi
                    log_ok "Overwritten (explicit overwrite choice): $_path"
                    return 0 ;;
            esac
        fi
        log_warn "File already exists and was not overwritten: $_path"
        cat > /dev/null
        return 0
    fi
    cat > "$_path"
    if [ "$_restricted" = "1" ]; then chmod 600 "$_path"; fi
    log_ok "Created file: $_path"
}

# write_generated_file: like write_new_file but always refreshes an
# installer-generated code file (seed script, portAllocator) so a
# repair run picks up installer fixes. Never used for secrets/data.
write_generated_file() {
    local _path="$1"
    local _parent
    _parent="$(dirname "$_path")"
    [ -d "$_parent" ] || mkdir -p "$_parent"
    cat > "$_path"
    log_ok "Generated file written: $_path"
}

# ---------------------------------------------------------------------------
# Recovery journal — port of New-RecoveryJournal / Save-RecoveryJournal
# (initialize_ipo_regime.ps1). Written before mutation (in_progress) and
# rewritten at the end (completed). The combined script adds
# bughub_created, orchestrator_started, ubi_pts_materialized and
# ubi_server_started, which the .ps1 journal does not have.
# ---------------------------------------------------------------------------
write_journal() {
    local _status="$1"
    local _bughub_created="${2:-false}"
    local _orchestrator_started="${3:-false}"
    local _ubi_pts="${4:-false}"
    local _ubi_server="${5:-false}"
    local _completed_at=""
    if [ "$_status" = "completed" ]; then
        _completed_at=", \"completed_at\": \"$(date -u +"%Y-%m-%dT%H:%M:%S.%6NZ")\""
    fi
    cat > "$JOURNAL_PATH" <<EOF_JOURNAL
{
  "schema_version": 1,
  "operation": "initialize_ipo_regime",
  "status": "$_status"${_completed_at},
  "started_at": "$TIMESTAMP_ISO",
  "machine_name": "$MACHINE_NAME",
  "dbug_root": "$DBUG_ROOT",
  "environment": "$ENV_VALUE",
  "bugworld_year": $BUGWORLD_YEAR,
  "safety_lock": true,
  "bug_switch": true,
  "protocol_version": "$PROTOCOL_VERSION",
  "client_user_name": "$USER_NAME_JSON",
  "fork_mode": "$FORK_MODE", "pair_index": "${PAIR_INDEX:-}", "orchestrator_port": $ORCHESTRATOR_PORT, "ubi_port": $UBI_PORT,
  "quiet_tenancy": $QUIET_TENANCY,
  "guid_ba": "$GUID_BA",
  "guid_ca": "$GUID_CA",
  "bughub_root": "$BUGHUB_ROOT",
  "existing_bughub_detected": $EXISTING_BUGHUB_DETECTED,
  "services_installed": true,
  "peer_mode_enabled": false,
  "bughub_created": $_bughub_created,
  "orchestrator_started": $_orchestrator_started,
  "ubi_pts_materialized": $_ubi_pts,
  "ubi_server_started": $_ubi_server,
  "canonical_bugbase_created": true,
  "steps_completed": []
}
EOF_JOURNAL
    chmod 600 "$JOURNAL_PATH"
}

# ---------------------------------------------------------------------------
# Create the optional second pair by running THIS script quietly against
# the chosen location. The child generates its own GUID_A/B/C (separate
# tenancy), materialises folders/vault/PTS/server.py, and binds NO ports.
# Only its public codes (GUID_BA/GUID_CA) are read back, from its printed
# summary. Secret parts are never printed by either run.
# ---------------------------------------------------------------------------
# ---------------------------------------------------------------------------
# GRADE 0 RECORDER (Dbug 2026-12-19). grade0_record <UBI|UCI> <grade>
# <evidence> upserts the unelevated node's row in the CLIENT bugbase
# (authoritative Grade 0 home) and mirrors it in the pair .bughub
# bugbase node_pts when present. Written with Node's built-in sqlite so
# registration/materialisation recording does not itself need Python.
# grade TEXT: 0 registered, 0.1 materialised, 0.2 activated+verified.
# Migration: CREATE TABLE IF NOT EXISTS (client) + ALTER TABLE ADD
# COLUMN grade/... when an older node_pts already exists. PTS paths are
# the deterministic PTS_PATH / UCI_PTS_PATH globals set in Step 5.
# ---------------------------------------------------------------------------
grade0_record() {
    local _node="$1" _grade="$2" _evidence="$3" _base _type _pts _role
    if [ "$_node" = "UBI" ]; then
        _base="$GUID_BA"; _type="$UBI_NODE_TYPE"; _pts="$PTS_PATH"; _role="UNELEVATED_UBI"
    else
        _base="$GUID_CA"; _type="$UCI_NODE_TYPE"; _pts="$UCI_PTS_PATH"; _role="UNELEVATED_UCI"
    fi
    mkdir -p "$(dirname "$CLIENT_DB_PATH")"
    node - "$CLIENT_DB_PATH" "$BUGHUB_DB_PATH" "$INSTANCE_ID" "$_node" "$_role" \
        "$_base" "$_type" "$_pts" "$_grade" "$_evidence" "$DBUG_ROOT" <<'EOF_GRADE0'
const { DatabaseSync } = require('node:sqlite');
const fs = require('node:fs'); const crypto = require('node:crypto');
const [clientDb, pairDb, instanceId, node, role, base, type, pts, grade, evidence, rootPath] = process.argv.slice(2);
if (!['0','0.1','0.2'].includes(grade)) { console.error('FATAL Grade 0 family only (0, 0.1, 0.2); got '+grade); process.exit(1); }
const mat = grade === '0' ? 'not_materialized' : 'materialized';
const now = new Date().toISOString();
function resolveInstanceId(db) {
  // Repair/overwrite (RUN4): the seed reuses the existing instance row
  // by root_path, while this run generated a fresh instanceId. The
  // pair bugbase node_pts FK would reject the fresh id, so resolve to
  // the existing row (by root_path when given, else the pair's row).
  try {
    const cols = db.prepare('PRAGMA table_info(bugworld_instances)').all();
    if (!cols.length) return instanceId;
    if (db.prepare('SELECT instance_id FROM bugworld_instances WHERE instance_id=?').get(instanceId)) return instanceId;
    if (rootPath) {
      const byRoot = db.prepare('SELECT instance_id FROM bugworld_instances WHERE root_path=?').get(rootPath);
      if (byRoot) return byRoot.instance_id;
    }
    const any = db.prepare('SELECT instance_id FROM bugworld_instances ORDER BY created_at LIMIT 1').get();
    if (any) return any.instance_id;
  } catch (e) { }
  return instanceId;
}
function upsert(path, createTable) {
  const db = new DatabaseSync(path);
  if (createTable) db.exec(`CREATE TABLE IF NOT EXISTS node_pts (
    pts_id TEXT PRIMARY KEY, instance_id TEXT NOT NULL, node_base_name TEXT NOT NULL,
    node_classification TEXT NOT NULL, pts_type TEXT NOT NULL CHECK (pts_type IN ('UCI','UBI','OTHER')),
    pts_path TEXT NOT NULL UNIQUE, materialization_state TEXT NOT NULL DEFAULT 'not_materialized',
    materialized_at TEXT, grade TEXT NOT NULL DEFAULT '0', node_role TEXT,
    elevation TEXT NOT NULL DEFAULT 'unelevated', grade_checked_at TEXT, grade_evidence TEXT,
    created_at TEXT NOT NULL, updated_at TEXT NOT NULL)`);
  const cols = db.prepare('PRAGMA table_info(node_pts)').all().map(r=>r.name);
  if (!cols.length) { db.close(); return false; }
  for (const [n,d] of [['grade',"TEXT NOT NULL DEFAULT '0'"],['node_role','TEXT'],
      ['elevation',"TEXT NOT NULL DEFAULT 'unelevated'"],['grade_checked_at','TEXT'],['grade_evidence','TEXT']])
    if (!cols.includes(n)) db.exec(`ALTER TABLE node_pts ADD COLUMN ${n} ${d}`);
  const ex = db.prepare('SELECT pts_id FROM node_pts WHERE pts_path=?').get(pts);
  if (ex) db.prepare(`UPDATE node_pts SET grade=?,node_role=?,elevation='unelevated',materialization_state=?,
      materialized_at=CASE WHEN ?='materialized' THEN COALESCE(materialized_at,?) ELSE materialized_at END,
      grade_checked_at=?,grade_evidence=?,updated_at=? WHERE pts_path=?`)
    .run(grade,role,mat,mat,now,now,evidence,now,pts);
  else db.prepare(`INSERT INTO node_pts (pts_id,instance_id,node_base_name,node_classification,pts_type,pts_path,
      materialization_state,materialized_at,grade,node_role,elevation,grade_checked_at,grade_evidence,created_at,updated_at)
      VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`)
    .run(crypto.randomUUID(),resolveInstanceId(db),base,type,node,pts,mat,mat==='materialized'?now:null,grade,role,'unelevated',now,evidence,now,now);
  db.close(); return true;
}
upsert(clientDb, true);
let mirrored = false;
try { if (fs.existsSync(pairDb)) mirrored = upsert(pairDb, false); } catch (e) { console.log('WARN Grade 0 mirror to pair bugbase failed: '+e.message); }
console.log(`OK Grade 0 recorded: ${role} grade ${grade} (${evidence}) client=${clientDb}${mirrored?' mirrored=pair-bugbase':''}`);
EOF_GRADE0
}

# ===========================================================================
# MAIN FLOW
# ===========================================================================
log_section "BUGWORLD 2026 - SETTING UP YOUR TENANCY"
log_info "This installer sets up your own tenancy: your folders, your secret codes, a control service, and your server. Six steps, in order."

# ---------------------------------------------------------------------------
# STEP 1 — HIERARCHY CHECK (R-07 step 1, R-08 sibling-pair rule)
#   If the chosen control folder does not exist, HALT and OFFER
#   reinstatement of the pair. On YES, proceed (the script creates it
#   and the sibling dbug). On anything else, exit without creating
#   anything. Behaviour on decline (exit 1, no changes) is UNRULED
#   (OPEN-18). If it exists, detect the control-plane markers (port of
#   Test-ExistingBugHubRoot) and report that it will not be modified.
#   $HOME/dbug/ already exists on this VM (PERSISTENCE_TEST.txt,
#   README.md); the .ps1 refusal on an existing dbug root is superseded
#   by the scaffold (R-10).
# ---------------------------------------------------------------------------
EXISTING_BUGHUB_DETECTED=false
BUGHUB_CREATED=false
log_section "Step 1 of 6 - Checking the main control folder"
if [ ! -d "$BUGHUB_ROOT" ]; then
    log_section "The main control folder is missing"
    log_warn "There is no main control folder yet at: $BUGHUB_ROOT"
    log_warn "Without it there is no main control service (the 'biggest brother') to keep tenancies in order, and their port numbers could clash."
    printf 'There is no main control folder yet, so there is nothing keeping tenancies in order.\n'
    _reinstate_answer="YES"
    log_info "It will be made now, together with your tenancy folders (the confirmation phrase below covers this)."
    if [ "$_reinstate_answer" != "YES" ]; then
        log_warn "Understood — nothing has been changed."
        log_warn "If you change your mind, run the installer again and answer YES."
        exit 1
    fi
    log_ok "Reinstatement accepted. The primary pair will be created."
    BUGHUB_CREATED=true
else
    EXISTING_BUGHUB_DETECTED=true
    log_section "The main control folder already exists"
    log_warn "A main control folder already exists at: $BUGHUB_ROOT"
    _config_marker="$BUGHUB_CONFIG_ROOT/bughub.json"
    _database_marker="$BUGHUB_DB_ROOT/bugbase.db"
    _service_marker="$BUGHUB_ROOT/services"
    if [ -e "$_config_marker" ] || [ -e "$_database_marker" ] || [ -d "$_service_marker" ]; then
        log_info "It looks like a control folder."
    else
        log_warn "It does not look like a control folder I recognise."
    fi
    printf '\n%s\n' "This script will not overwrite any file that is already there."
    printf '%s\n' "Only missing folders and files will be created."
    printf '\n%s\n' "Your tenancy can still be set up safely."
fi

if [ -d "$DBUG_ROOT" ]; then
    log_section "Your tenancy folder already exists"
    log_info "Your tenancy folder already exists at: $DBUG_ROOT"
    log_info "Your tenancy will be set up inside it. Files that are already there will not be overwritten."
fi
log_ok "Done: the main control folder is sorted. Next: your tenancy's folders and secret codes."

# ---------------------------------------------------------------------------
# INITIALIZATION PLAN (printed before the confirmation phrase, as in the .ps1)
# ---------------------------------------------------------------------------
log_section "WHAT WILL HAPPEN - PLEASE READ THIS FIRST"
log_info "Your tenancy's folders will live under: $DBUG_ROOT"
log_info "The control service's folders will live under: $BUGHUB_ROOT"
log_info "Working files: $WORKSPACE_ROOT"
log_info "Secret codes (locked away): $SECRETS_ROOT"
log_info "Session folders: $SESSIONS_ROOT"
log_info "Environment: $ENV_VALUE (your tenancy's environment name; 0 is the usual one)"
log_info "Rules version (protocol version): $PROTOCOL_VERSION"
log_info "Your user name: $USER_NAME"
log_info "Your tenancy's public code (GUID_BA - the public code that names your tenancy's folders): $GUID_BA"
log_info "Your public client code (GUID_CA - the public code that names your client folders): $GUID_CA"
log_info "Your display name: $DISPLAY_NAME (unelevated: $DBUG_DISPLAY_NAME; elevated: $ADMIN_DISPLAY_NAME)"
if [ "$CHILD_TENANCY" != "true" ]; then offer_delete_stale_folders "$PAIR_PARENT"; fi
log_info "Fork mode: $FORK_MODE. Pair index: ${PAIR_INDEX:-root}. Seniority: ${SENIORITY:-root}."
log_info "Hierarchy: role $HIERARCHY_ROLE, rank $SENIORITY_RANK; dominant central hub $DOMINANT_BUGHUB_ROOT (Orchestrator port ${DOMINANT_ORCHESTRATOR_PORT:-unknown}) leases/releases ports."
hierarchy_report "$PAIR_PARENT" "$HIERARCHY_ROLE"
log_info "Control service (the orchestrator - the program that keeps tenancies in order): http://127.0.0.1:$ORCHESTRATOR_PORT/bughub/v1/health"
log_info "Your server (UNELEVATED_UBI - the program that will answer for your tenancy): port $UBI_PORT (DBPA-resolved)"
if [ "$EXISTING_BUGHUB_DETECTED" = "true" ]; then
    log_info "Main control folder: already there; its files will not be changed."
else
    log_info "Main control folder: not there yet; it will be created by this script."
fi
printf '\n%s\n' "What this script will do, in order:"
printf '%s\n' "  1. Make your tenancy's folders and secret codes."
printf '%s\n' "  2. Install and start the control service (the orchestrator) on port $ORCHESTRATOR_PORT."
printf '%s\n' "  3. Build your server's path (the PTS) and start your server on port $UBI_PORT."
printf '%s\n' "It will not switch on peer mode, and it will not overwrite any file that already exists."
printf '\n'

# RUN16 fix: exactly one typed confirmation per install run. The
# scenario-two parent already asked it; a child tenancy never
# re-asks and does not even print the phrase. Only a standalone/root
# run asks here, with re-prompt on a mis-type.
if [ "$CONFIRMED" != "true" ] && [ "$CHILD_TENANCY" != "true" ] && [ "$QUIET_TENANCY" != "true" ]; then
    printf '\n%s\n' "One last check before anything is made. If you are happy with the plan above, type exactly this and press Enter:"
    printf '%s\n' "Anything else stops the script safely and changes nothing."
    confirm_typed_phrase "INITIALIZE IPO REGIME" || log_fatal "Those words did not match after 3 attempts, so nothing has been changed. If you meant to go ahead, run the installer again and type exactly: INITIALIZE IPO REGIME"
fi
if [ "$CHILD_TENANCY" != "true" ]; then
    purge_bugworld_ports "${UCI_PORT:-2004} ${UBI_PORT:-2005} ${ORCHESTRATOR_PORT:-2026}" || log_fatal "Scoped Bugworld port purge did not clear the ports this install needs. Nothing has been changed."
fi


# ---------------------------------------------------------------------------
# STEP 2 — MATERIALIZE dbug/workspace (R-07 step 2; scaffold layout)
#   sessions/{GUID_BA}/{ENV}/config : ata_state.json, guid_ca.json, identity.json
#   sessions/{GUID_BA}/{ENV}/db     : bugbase.db (see OPEN-02)
#   sessions/{GUID_BA}/{ENV}/logs   : (empty)
#   sessions/{GUID_CA}/{ENV}/config : ata_state.json, client_profile.json
#   sessions/{GUID_CA}/{ENV}/db     : (empty)
#   sessions/{GUID_CA}/{ENV}/logs   : (empty)
#   workspace/.secrets/             : bugworld_session_vault.json (A-06),
#                                     bugworld_session_<YYMMDD_HHMMSS_ffffff>.json
#   workspace/.secrets/.archive/    : ipo_regime_journal_<YYMMDD_HHMMSS_ffffff>.json
#   NOTE: no channel/ tree is created (A-07, OPEN-05).
# ---------------------------------------------------------------------------
log_section "Step 2 of 6 - Making your tenancy's folders"
make_dir "$DBUG_ROOT"
make_dir "$WORKSPACE_ROOT"
make_dir "$SECRETS_ROOT" 1
make_dir "$SECRETS_ARCHIVE_ROOT" 1
make_dir "$SESSIONS_ROOT"
make_dir "$BUGWORLD_SESSION_ROOT"
make_dir "$BUGWORLD_ENV_ROOT"
make_dir "$BUGWORLD_CONFIG_ROOT"
make_dir "$BUGWORLD_DB_ROOT"
make_dir "$BUGWORLD_LOGS_ROOT"
make_dir "$CLIENT_SESSION_ROOT"
make_dir "$CLIENT_ENV_ROOT"
make_dir "$CLIENT_CONFIG_ROOT"
make_dir "$CLIENT_DB_ROOT"
make_dir "$CLIENT_LOGS_ROOT"

# Dashboard (Douglas, 2026-12-18): embedded copy of
# dbug/workspace/dashboard.html from the dbug repo (15847 bytes),
# materialised into EVERY instance; per-project config injected below
# so each page shows ONLY its own three servers (modular design). Self-contained installer: a
# new user does not need the dbug folder first.
log_section "Writing the dashboard page (dbug/workspace/dashboard.html)"
mkdir -p "$WORKSPACE_ROOT"
if command -v base64 >/dev/null 2>&1; then
    base64 -d > "$WORKSPACE_ROOT/dashboard.html" <<'EOF_DASHBOARD_B64'
PCFET0NUWVBFIGh0bWw+CjxodG1sIGxhbmc9ImVuIj4KPGhlYWQ+CjxtZXRhIGNoYXJzZXQ9IlVU
Ri04Ij4KPG1ldGEgbmFtZT0idmlld3BvcnQiIGNvbnRlbnQ9IndpZHRoPWRldmljZS13aWR0aCwg
aW5pdGlhbC1zY2FsZT0xLjAiPgo8dGl0bGU+QlVHV09STEQg4oCUIEFnZW50IERhc2hib2FyZDwv
dGl0bGU+CjwhLS0KICBCVUdXT1JMRCBBZ2VudCBEYXNoYm9hcmQg4oCUIHByZS1mb3VuZGF0aW9u
LCBzY2VuYXJpbyB0d28uCiAgRG91Z2xhcyBydWxpbmcgMjAyNi0xMi0xOCAobW9kdWxhciBkZXNp
Z24pOiBlYWNoIHByb2plY3QncyBwYWdlCiAgc2hvd3MgT05MWSBpdHMgb3duIHRocmVlIHNlcnZl
cnMg4oCUIEJ1Z2h1YiBPcmNoZXN0cmF0b3IsIHVuZWxldmF0ZWQKICBVQkkgTUNQLCB1bmVsZXZh
dGVkIFVDSSBNQ1Ag4oCUIDMgb2YgMy4gVGhlIGluc3RhbGxlciBpbmplY3RzIHRoaXMKICBpbnN0
YW5jZSdzIGNvbmZpZyAobmFtZSwgcm9sZSwgcG9ydHMsIHNpYmxpbmcgbGluaykgYXQgaW5zdGFs
bDsKICB0aGUgZGVmYXVsdCBiZWxvdyBpcyBidWd3b3JsZF9wcm9qZWN0XzAgZG9taW5hbnQuIFVD
SSB1bmVsZXZhdGVkCiAgZW5kaW5nIDA0IChlbGV2YXRlZCBlbmRpbmcgMjQgTk9UIHN0YXJ0ZWQg
aW4gcHJlLWZvdW5kYXRpb24pLgogIFN0YW5kYWxvbmUgc2luZ2xlIGZpbGUsIG5vIGV4dGVybmFs
IGRlcGVuZGVuY2llczogQnVncyBhcmUgZnJlZSAhISEKICBEQlVHIGlzIHNwZWxsZWQgd2l0aG91
dCBhbiBlLgoKICBDT1JTIG5vdGU6IGhlYWx0aCBpcyBwb2xsZWQgZnJvbSB0aGUgYnJvd3Nlci4g
SWYgYSBzZXJ2ZXIgc2VuZHMgbm8KICBDT1JTIGhlYWRlcnMsIGEgbm9ybWFsIGZldGNoIGlzIGJs
b2NrZWQgZXZlbiB0aG91Z2ggdGhlIHNlcnZlciBpcwogIHVwLCBzbyBlYWNoIGNoZWNrIGZhbGxz
IGJhY2sgdG8gYSBuby1jb3JzICJvcGFxdWUiIHByb2JlOiBhIGxpdmUKICBwb3J0IGFuc3dlcnMg
b3BhcXVlbHkgKHNob3duIE9OTElORSwgZGV0YWlsIG5vdGVzIENPUlMpLCBhIGRlYWQKICBwb3J0
IHJlamVjdHMgKHNob3duIFVOUkVBQ0hBQkxFKS4gQWRkaW5nCiAgQWNjZXNzLUNvbnRyb2wtQWxs
b3ctT3JpZ2luIHRvIHRoZSBoZWFsdGggZW5kcG9pbnRzIHdvdWxkIGxldCB0aGUKICBkYXNoYm9h
cmQgcmVhZCB0aGUgSlNPTiBkZXRhaWwgZGlyZWN0bHkuCi0tPgo8c3R5bGU+Cjpyb290ey0tYmc6
IzEwMTQxODstLXBhbmVsOiMxYTIwMjc7LS1ib3JkZXI6IzMzNDA0ZDstLXRleHQ6I2U2ZWRmMzst
LW11dGVkOiM5YWE3YjQ7LS1hY2NlbnQ6IzAwODBGRjstLXN1Y2Nlc3M6IzJlYTA0MzstLXdhcm46
I2QyOTkyMjstLWVycm9yOiNmODUxNDl9Cip7Ym94LXNpemluZzpib3JkZXItYm94fWJvZHl7YmFj
a2dyb3VuZDp2YXIoLS1iZyk7Y29sb3I6dmFyKC0tdGV4dCk7Zm9udC1mYW1pbHk6J1NlZ29lIFVJ
JyxzeXN0ZW0tdWksc2Fucy1zZXJpZjttYXJnaW46MDtwYWRkaW5nOjIwcHh9Ci5jb250YWluZXJ7
bWF4LXdpZHRoOjEyMDBweDttYXJnaW46MCBhdXRvfS5oZWFkZXJ7ZGlzcGxheTpmbGV4O2p1c3Rp
ZnktY29udGVudDpzcGFjZS1iZXR3ZWVuO2FsaWduLWl0ZW1zOmNlbnRlcjtnYXA6MTZweDtmbGV4
LXdyYXA6d3JhcDtib3JkZXItYm90dG9tOjNweCBzb2xpZCB2YXIoLS1hY2NlbnQpO3BhZGRpbmct
Ym90dG9tOjEycHg7bWFyZ2luLWJvdHRvbToyMHB4fQpoMXttYXJnaW46MDtmb250LXNpemU6MS43
ZW19LmJhbGx7ZGlzcGxheTppbmxpbmUtYmxvY2s7d2lkdGg6MjJweDtoZWlnaHQ6MjJweDtib3Jk
ZXItcmFkaXVzOjUwJTtiYWNrZ3JvdW5kOnJhZGlhbC1ncmFkaWVudChjaXJjbGUgYXQgMzUlIDMw
JSwjYmZlMGZmIDAsIzAwODBGRiA0NSUsIzAwNWJiNSAxMDAlKTt2ZXJ0aWNhbC1hbGlnbjotM3B4
O21hcmdpbi1yaWdodDo4cHh9Ci5iYWRnZXtiYWNrZ3JvdW5kOiMwZDJhNGE7cGFkZGluZzo2cHgg
MTRweDtib3JkZXItcmFkaXVzOjIwcHg7Ym9yZGVyOjFweCBzb2xpZCB2YXIoLS1hY2NlbnQpO2Nv
bG9yOiNiZmUwZmY7Zm9udC13ZWlnaHQ6NjAwfQoudGFic3tkaXNwbGF5OmZsZXg7Z2FwOjZweDtm
bGV4LXdyYXA6d3JhcDttYXJnaW4tYm90dG9tOjB9LnRhYntwYWRkaW5nOjEwcHggMThweDtjdXJz
b3I6cG9pbnRlcjtiYWNrZ3JvdW5kOnZhcigtLXBhbmVsKTtib3JkZXI6MXB4IHNvbGlkIHZhcigt
LWJvcmRlcik7Ym9yZGVyLWJvdHRvbTpub25lO2JvcmRlci1yYWRpdXM6NnB4IDZweCAwIDA7Y29s
b3I6dmFyKC0tbXV0ZWQpfQoudGFiLmFjdGl2ZXtjb2xvcjp2YXIoLS10ZXh0KTtib3JkZXItdG9w
OjNweCBzb2xpZCB2YXIoLS1hY2NlbnQpO2ZvbnQtd2VpZ2h0OjcwMH0KLnBhbmVse2Rpc3BsYXk6
bm9uZTtiYWNrZ3JvdW5kOnZhcigtLXBhbmVsKTtwYWRkaW5nOjIwcHg7Ym9yZGVyOjFweCBzb2xp
ZCB2YXIoLS1ib3JkZXIpO2JvcmRlci1yYWRpdXM6MCA2cHggNnB4IDZweH0ucGFuZWwuYWN0aXZl
e2Rpc3BsYXk6YmxvY2t9CmJ1dHRvbntwYWRkaW5nOjhweCAxNnB4O2JhY2tncm91bmQ6dmFyKC0t
YWNjZW50KTtjb2xvcjojZmZmO2JvcmRlcjpub25lO2JvcmRlci1yYWRpdXM6NnB4O2N1cnNvcjpw
b2ludGVyO2ZvbnQtd2VpZ2h0OjYwMH0KdGFibGV7d2lkdGg6MTAwJTtib3JkZXItY29sbGFwc2U6
Y29sbGFwc2U7bWFyZ2luLXRvcDoxNHB4fXRoLHRke3BhZGRpbmc6MTBweDt0ZXh0LWFsaWduOmxl
ZnQ7Ym9yZGVyLWJvdHRvbToxcHggc29saWQgdmFyKC0tYm9yZGVyKX10aHtjb2xvcjojYmZlMGZm
fQoub2t7Y29sb3I6dmFyKC0tc3VjY2Vzcyk7Zm9udC13ZWlnaHQ6NzAwfS5lcnJ7Y29sb3I6dmFy
KC0tZXJyb3IpO2ZvbnQtd2VpZ2h0OjcwMH0ud2Fybntjb2xvcjp2YXIoLS13YXJuKTtmb250LXdl
aWdodDo3MDB9Lm11dGVke2NvbG9yOnZhcigtLW11dGVkKTtmb250LXNpemU6LjllbX0KLmdyaWR7
ZGlzcGxheTpncmlkO2dyaWQtdGVtcGxhdGUtY29sdW1uczpyZXBlYXQoYXV0by1maXQsbWlubWF4
KDI4MHB4LDFmcikpO2dhcDoxOHB4fS5jYXJke2JhY2tncm91bmQ6dmFyKC0tYmcpO3BhZGRpbmc6
MTZweDtib3JkZXI6MXB4IHNvbGlkIHZhcigtLWJvcmRlcik7Ym9yZGVyLXJhZGl1czo4cHh9LmNh
cmQgaDN7bWFyZ2luLXRvcDowO2NvbG9yOiNiZmUwZmZ9CnByZXtiYWNrZ3JvdW5kOiMwYjBlMTE7
cGFkZGluZzoxNHB4O2JvcmRlci1yYWRpdXM6NnB4O292ZXJmbG93OmF1dG87Ym9yZGVyOjFweCBz
b2xpZCB2YXIoLS1ib3JkZXIpO21heC1oZWlnaHQ6MzIwcHh9CnNlbGVjdHtwYWRkaW5nOjhweDti
YWNrZ3JvdW5kOnZhcigtLWJnKTtjb2xvcjp2YXIoLS10ZXh0KTtib3JkZXI6MXB4IHNvbGlkIHZh
cigtLWJvcmRlcik7Ym9yZGVyLXJhZGl1czo2cHg7bWFyZ2luLXJpZ2h0OjhweH0KZm9vdGVye21h
cmdpbi10b3A6MjJweDtjb2xvcjp2YXIoLS1tdXRlZCk7dGV4dC1hbGlnbjpjZW50ZXJ9Ci5wcm9q
ZWN0e21hcmdpbi10b3A6MjJweH0ucHJvamVjdCBoM3ttYXJnaW46MCAwIDRweDtjb2xvcjojYmZl
MGZmfQoudGFne2Rpc3BsYXk6aW5saW5lLWJsb2NrO3BhZGRpbmc6MnB4IDEwcHg7Ym9yZGVyLXJh
ZGl1czoxMnB4O2JvcmRlcjoxcHggc29saWQgdmFyKC0tYWNjZW50KTtjb2xvcjojYmZlMGZmO2Zv
bnQtc2l6ZTouOGVtO2ZvbnQtd2VpZ2h0OjcwMDt2ZXJ0aWNhbC1hbGlnbjoycHg7bWFyZ2luLWxl
ZnQ6OHB4fQoudGFnLnN1Yntib3JkZXItY29sb3I6dmFyKC0tYm9yZGVyKTtjb2xvcjp2YXIoLS1t
dXRlZCl9Ci5zZXJ2ZXJze2Rpc3BsYXk6Z3JpZDtncmlkLXRlbXBsYXRlLWNvbHVtbnM6cmVwZWF0
KGF1dG8tZml0LG1pbm1heCgyNjBweCwxZnIpKTtnYXA6MTZweDttYXJnaW4tdG9wOjEycHh9Ci5z
ZXJ2ZXJ7YmFja2dyb3VuZDp2YXIoLS1iZyk7cGFkZGluZzoxNnB4O2JvcmRlcjoxcHggc29saWQg
dmFyKC0tYm9yZGVyKTtib3JkZXItcmFkaXVzOjhweH0KLnNlcnZlciBoNHttYXJnaW46MCAwIDZw
eDtmb250LXNpemU6MS4wNWVtfQouZG90e2Rpc3BsYXk6aW5saW5lLWJsb2NrO3dpZHRoOjEycHg7
aGVpZ2h0OjEycHg7Ym9yZGVyLXJhZGl1czo1MCU7YmFja2dyb3VuZDp2YXIoLS13YXJuKTt2ZXJ0
aWNhbC1hbGlnbjotMXB4O21hcmdpbi1yaWdodDo4cHh9Ci5kb3Qub25saW5le2JhY2tncm91bmQ6
dmFyKC0tc3VjY2Vzcyl9LmRvdC51bnJlYWNoYWJsZXtiYWNrZ3JvdW5kOnZhcigtLWVycm9yKX0K
LnBvcnR7Zm9udC1zaXplOjEuNmVtO2ZvbnQtd2VpZ2h0OjgwMDtjb2xvcjojYmZlMGZmfQoubWV0
YXtjb2xvcjp2YXIoLS1tdXRlZCk7Zm9udC1zaXplOi45ZW07bGluZS1oZWlnaHQ6MS41NTttYXJn
aW4tdG9wOjhweH0KLnN1bW1hcnl7Zm9udC1zaXplOjEuMDVlbTttYXJnaW46MTBweCAwfQouY29u
dHJvbHN7ZGlzcGxheTpmbGV4O2dhcDoxMnB4O2FsaWduLWl0ZW1zOmNlbnRlcjtmbGV4LXdyYXA6
d3JhcDttYXJnaW4tdG9wOjEwcHh9Cjwvc3R5bGU+CjwvaGVhZD4KPGJvZHk+CjxkaXYgY2xhc3M9
ImNvbnRhaW5lciI+CjxkaXYgY2xhc3M9ImhlYWRlciI+PGgxPjxzcGFuIGNsYXNzPSJiYWxsIj48
L3NwYW4+QlVHV09STEQgQWdlbnQgRGFzaGJvYXJkPC9oMT48ZGl2IGNsYXNzPSJiYWRnZSI+REJV
RyB3aXRob3V0IHRoZSBlIMK3IEJ1Z3MgYXJlIGZyZWUgISEhPC9kaXY+PC9kaXY+CjxkaXYgY2xh
c3M9InRhYnMiPgo8ZGl2IGNsYXNzPSJ0YWIgYWN0aXZlIiBvbmNsaWNrPSJzaG93VGFiKCdzZXJ2
aWNlcycsZXZlbnQpIj5TZXJ2aWNlczwvZGl2Pgo8ZGl2IGNsYXNzPSJ0YWIiIG9uY2xpY2s9InNo
b3dUYWIoJ2dvdmVybmFuY2UnLGV2ZW50KSI+R292ZXJuYW5jZTwvZGl2Pgo8ZGl2IGNsYXNzPSJ0
YWIiIG9uY2xpY2s9InNob3dUYWIoJ2NvbW1hbmRzJyxldmVudCkiPkNvbW1hbmRzPC9kaXY+Cjxk
aXYgY2xhc3M9InRhYiIgb25jbGljaz0ic2hvd1RhYignYWJvdXQnLGV2ZW50KSI+QWJvdXQ8L2Rp
dj4KPC9kaXY+Cgo8c2VjdGlvbiBpZD0ic2VydmljZXMiIGNsYXNzPSJwYW5lbCBhY3RpdmUiPgo8
aDIgaWQ9InNlcnZpY2VzLWhlYWRpbmciPlByZS1mb3VuZGF0aW9uIElQTyByZWdpbWUg4oCUIHRo
aXMgcHJvamVjdCdzIHRocmVlIHNlcnZlcnM8L2gyPgo8cCBjbGFzcz0ibXV0ZWQiIGlkPSJzZXJ2
aWNlcy1pbnRybyI+VGhpcyBwYWdlIHNob3dzIG9ubHkgdGhlIHRocmVlIHNlcnZlcnMgcnVubmlu
ZyBmcm9tIHRoaXMgcHJvamVjdC48L3A+CjxkaXYgY2xhc3M9InN1bW1hcnkiIGlkPSJzdW1tYXJ5
Ij5DaGVja2luZyB0aGUgdGhyZWUgc2VydmVyc+KApjwvZGl2Pgo8cCBjbGFzcz0ibXV0ZWQiIGlk
PSJzaWJsaW5nLWxpbmsiPjwvcD4KPGRpdiBjbGFzcz0iY29udHJvbHMiPgo8YnV0dG9uIG9uY2xp
Y2s9InBvbGxBbGwoKSI+UmVmcmVzaCBub3c8L2J1dHRvbj4KPGxhYmVsIGNsYXNzPSJtdXRlZCI+
QXV0by1yZWZyZXNoCjxzZWxlY3QgaWQ9ImludGVydmFsIiBvbmNoYW5nZT0ic2V0SW50ZXJ2YWxN
cyh0aGlzLnZhbHVlKSI+CjxvcHRpb24gdmFsdWU9IjAiPm9mZjwvb3B0aW9uPgo8b3B0aW9uIHZh
bHVlPSIyMDAwIj5ldmVyeSAyIHNlY29uZHM8L29wdGlvbj4KPG9wdGlvbiB2YWx1ZT0iNTAwMCIg
c2VsZWN0ZWQ+ZXZlcnkgNSBzZWNvbmRzPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9IjE1MDAwIj5l
dmVyeSAxNSBzZWNvbmRzPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9IjYwMDAwIj5ldmVyeSA2MCBz
ZWNvbmRzPC9vcHRpb24+Cjwvc2VsZWN0PjwvbGFiZWw+CjxzcGFuIGNsYXNzPSJtdXRlZCIgaWQ9
Imxhc3QtY2hlY2tlZCI+TGFzdCBjaGVja2VkOiDigJQ8L3NwYW4+CjwvZGl2Pgo8ZGl2IGlkPSJw
cm9qZWN0cyI+PC9kaXY+CjxwIGNsYXNzPSJtdXRlZCIgc3R5bGU9Im1hcmdpbi10b3A6MThweCI+
RWxldmF0ZWQgVUNJIChlbmRpbmcgMjQpIGFuZCB0aGUgY2Fub25pY2FsIHNlcnZpY2VzIGFyZSBu
b3Qgc3RhcnRlZCBpbiBwcmUtZm91bmRhdGlvbiDigJQgdGhlIHN1cGVydmlzb3IgY2hlY2sgc3Rh
cnRzIG5vbmUgb2YgdGhlbSBieSBkZWZhdWx0LiBzZXJ2aWNlc19tYW5pZmVzdC5qc29uLCBpbiB0
aGUgQnVnIFdvcmxkIGJyYW5jaCBvZiBzZXNzaW9ucyB1bmRlciBjb25maWcsIHJlY29yZHMgd2hp
Y2ggc2VydmljZXMgYXJlIGF2YWlsYWJsZSBhcyBmb3VuZGF0aW9uIHN0YWdlcyBhcnJpdmUuPC9w
Pgo8L3NlY3Rpb24+Cgo8c2VjdGlvbiBpZD0iZ292ZXJuYW5jZSIgY2xhc3M9InBhbmVsIj4KPGgy
PkdvdmVybmFuY2Ug4oCUIHNpbXVsYXRlZCBhZG1pbiByb2xlczwvaDI+CjxkaXYgY2xhc3M9Imdy
aWQiPgo8ZGl2IGNsYXNzPSJjYXJkIj48aDM+U2ltdWxhdGVkIGFkbWluIHJvbGVzIOKAlCBUZWFt
IDI3Mjg3ODwvaDM+Cjx0YWJsZT48dGhlYWQ+PHRyPjx0aD5Ob2RlPC90aD48dGg+Um9sZTwvdGg+
PHRoPkFnZW50PC90aD48L3RyPjwvdGhlYWQ+PHRib2R5Pgo8dHI+PHRkPi1wPC90ZD48dGQ+c2lt
dWxhdGVkIGFkbWluIHJvbGU8L3RkPjx0ZD5hZG1pbi1wPC90ZD48L3RyPgo8dHI+PHRkPi1xPC90
ZD48dGQ+c2ltdWxhdGVkIGFkbWluIHJvbGU8L3RkPjx0ZD5hZG1pbi1xPC90ZD48L3RyPgo8dHI+
PHRkPi1tPC90ZD48dGQ+c2ltdWxhdGVkIGFkbWluIHJvbGU8L3RkPjx0ZD5hZG1pbi1tPC90ZD48
L3RyPgo8L3Rib2R5PjwvdGFibGU+CjxwIGNsYXNzPSJtdXRlZCI+VGhlc2UgYWRtaW4gcm9sZXMg
YXJlIHNpbXVsYXRlZCwgZm9yIFRlYW0gMjcyODc4LCB1bnRpbCB0aGUgdHJhbnNpdGlvbiB0byBG
SVJTVCBGT1VOREFUSU9OLiBUaGV5IGFyZSBub3QgVGVhbSAwMDAwMDAsIGFuZCBub3QgdGhlIERh
c2hib2FyZCBTZWNyZXQgQWdlbnRzLjwvcD48L2Rpdj4KPGRpdiBjbGFzcz0iY2FyZCI+PGgzPlJl
c2VydmVkIHBvcnRzPC9oMz4KPHRhYmxlPjx0aGVhZD48dHI+PHRoPlBvcnQ8L3RoPjx0aD5Vc2U8
L3RoPjwvdHI+PC90aGVhZD48dGJvZHk+Cjx0cj48dGQ+MjAwMTwvdGQ+PHRkPnRpYW5nYW4tY29y
ZTwvdGQ+PC90cj4KPHRyPjx0ZD4yMDA0PC90ZD48dGQ+VU5FTEVWQVRFRF9VQ0ksIGNhbm9uaWNh
bCAoc2NlbmFyaW8gdHdvOiA1MDA0IC8gNTEwNCk8L3RkPjwvdHI+Cjx0cj48dGQ+MjAwNTwvdGQ+
PHRkPlVORUxFVkFURURfVUJJLCBjYW5vbmljYWwgKHNjZW5hcmlvIHR3bzogNTAwNSAvIDUxMDUp
PC90ZD48L3RyPgo8dHI+PHRkPjIwMjA8L3RkPjx0ZD5FbWVyZ2VuY3kgcmVzZXJ2ZTwvdGQ+PC90
cj4KPHRyPjx0ZD4yMDIx4oCTMjAyMzwvdGQ+PHRkPkVMRVZBVEVEX2RzYV8xLzIvMyDigJQgRGFz
aGJvYXJkIFNlY3JldCBBZ2VudHMsIFRlYW0gMDAwMDAwIChGSVJTVCBGT1VOREFUSU9OKTwvdGQ+
PC90cj4KPHRyPjx0ZD4yMDI0PC90ZD48dGQ+RUxFVkFURURfVUNJIChzY2VuYXJpbyB0d286IDUw
MjQgLyA1MTI0IOKAlCBub3Qgc3RhcnRlZCBpbiBwcmUtZm91bmRhdGlvbik8L3RkPjwvdHI+Cjx0
cj48dGQ+MjAyNTwvdGQ+PHRkPkVMRVZBVEVEX1VCSTwvdGQ+PC90cj4KPHRyPjx0ZD4yMDI2PC90
ZD48dGQ+LmJ1Z2h1YiBvcmNoZXN0cmF0b3IsIGNhbm9uaWNhbCAoc2NlbmFyaW8gdHdvOiA1MDI2
IGRvbWluYW50IC8gNTEyNiBzdWJzaWRpYXJ5KTwvdGQ+PC90cj4KPC90Ym9keT48L3RhYmxlPjwv
ZGl2Pgo8L2Rpdj4KPC9zZWN0aW9uPgoKPHNlY3Rpb24gaWQ9ImNvbW1hbmRzIiBjbGFzcz0icGFu
ZWwiPgo8aDI+Q29tbWFuZCBkaXNwYXRjaDwvaDI+CjxwIGNsYXNzPSJtdXRlZCIgaWQ9ImNvbW1h
bmRzLWludHJvIj5Db21tYW5kcyBnbyB0aHJvdWdoIHRoZSBkb21pbmFudCBCdWdodWIgT3JjaGVz
dHJhdG9yLiBOb3RoaW5nIGlzIHNlbnQgdW50aWwgeW91IHByZXNzIERpc3BhdGNoLjwvcD4KPHNl
bGVjdCBpZD0iY21kLWFnZW50Ij4KPG9wdGlvbiB2YWx1ZT0idGlhbmdhbi1jb3JlIj50aWFuZ2Fu
LWNvcmUgKDIwMDEpPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9ImFnZW50LWRhc2hib2FyZCI+YWdl
bnQtZGFzaGJvYXJkPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9InRoZWlhLWJsdWVwcmludCI+dGhl
aWEtYmx1ZXByaW50PC9vcHRpb24+Cjwvc2VsZWN0Pgo8c2VsZWN0IGlkPSJjbWQtYWN0aW9uIj48
b3B0aW9uPnJlcG9ydEhlYWx0aDwvb3B0aW9uPjxvcHRpb24+cmVzdGFydDwvb3B0aW9uPjxvcHRp
b24+Zmx1c2hDYWNoZTwvb3B0aW9uPjxvcHRpb24+cnVuU2NlbmFyaW88L29wdGlvbj48L3NlbGVj
dD4KPGJ1dHRvbiBvbmNsaWNrPSJkaXNwYXRjaENvbW1hbmQoKSI+RGlzcGF0Y2g8L2J1dHRvbj4K
PHByZSBpZD0iY21kLWxvZyI+Tm8gY29tbWFuZHMgZGlzcGF0Y2hlZC48L3ByZT4KPC9zZWN0aW9u
PgoKPHNlY3Rpb24gaWQ9ImFib3V0IiBjbGFzcz0icGFuZWwiPgo8aDI+QWJvdXQgdGhpcyBkYXNo
Ym9hcmQ8L2gyPgo8cCBpZD0iYWJvdXQtaW50cm8iPlRoZSBhZ2VudC1kYXNoYm9hcmQgc2Vydmlj
ZSBmb3IgQlVHV09STEQuPC9wPgo8cD5QcmUtZm91bmRhdGlvbiBsZWFkcyBkZXRlcm1pbmlzdGlj
YWxseSB0byBGSVJTVCBGT1VOREFUSU9OLCB0aGVuIFNFQ09ORCBGT1VOREFUSU9OLiBGSVJTVCBG
T1VOREFUSU9OIGlzIEFUQSB3aXRoIG9uZSB0ZWFtLCBhbmQgdGhhdCB0ZWFtIG11c3QgYmUgVGVh
bSAwMDAwMDAuIFNFQ09ORCBGT1VOREFUSU9OIGlzIERPVUJMRV9BVEE6IFRlYW0gMDAwMDAwIHBs
dXMgYW55IG90aGVyIHNlY29uZCB0ZWFtIGluIGFkZGl0aW9uLiBVbnRpbCB0aGVuLCBhZG1pbi1w
LCBhZG1pbi1xIGFuZCBhZG1pbi1tIGFyZSBzaW11bGF0ZWQgYWRtaW4gcm9sZXMgZm9yIFRlYW0g
MjcyODc4LCBhbmQgdGhlIHN1cGVydmlzb3Igc3RhcnRzIG5vbmUgb2YgdGhlIGNhbm9uaWNhbCBz
ZXJ2aWNlcyBieSBkZWZhdWx0LjwvcD4KPHA+PHN0cm9uZz5CdWdzIGFyZSBmcmVlICEhITwvc3Ry
b25nPiBObyBwYWlkIHBsYW4sIG5vIGNhcmQsIG5vIGNoYXJnZS4gREJVRyBpcyBzcGVsbGVkIHdp
dGhvdXQgYW4gZS48L3A+Cjwvc2VjdGlvbj4KPGZvb3Rlcj5CVUdXT1JMRCDCtyBhZ2VudC1kYXNo
Ym9hcmQgwrcgQnVncyBhcmUgZnJlZSAhISE8L2Zvb3Rlcj4KPC9kaXY+CjxzY3JpcHQ+Cid1c2Ug
c3RyaWN0JzsKLyogUGVyLXByb2plY3QgY29uZmlnIGluamVjdGVkIGJ5IHRoZSBpbnN0YWxsZXIg
KERvdWdsYXMsIDIwMjYtMTItMTgpOgogICB0aGlzIHBhZ2Ugc2hvd3MgT05MWSB0aGlzIHByb2pl
Y3QncyB0aHJlZSBzZXJ2ZXJzLiAqLwpjb25zdCBEQVNIQk9BUkRfQ09ORklHPS8qQlVHV09STERf
Q09ORklHX1NUQVJUKi97Im5hbWUiOiJidWd3b3JsZF9wcm9qZWN0XzAiLCJyb2xlIjoiZG9taW5h
bnQiLCJvcmNoZXN0cmF0b3JQb3J0Ijo1MDI2LCJ1YmlQb3J0Ijo1MDA1LCJ1Y2lQb3J0Ijo1MDA0
LCJkb21pbmFudE9yY2hlc3RyYXRvclBvcnQiOjUwMjYsInNpYmxpbmdOYW1lIjoiYnVnd29ybGRf
cHJvamVjdF8xIiwic2libGluZ0hyZWYiOiIuLi8uLi9idWd3b3JsZF9wcm9qZWN0XzEvZGJ1Zy93
b3Jrc3BhY2UvZGFzaGJvYXJkLmh0bWwifS8qQlVHV09STERfQ09ORklHX0VORCovOwpjb25zdCBD
Rkc9REFTSEJPQVJEX0NPTkZJRzsKY29uc3QgUFJPSkVDVD17bmFtZTpDRkcubmFtZSxyb2xlOkNG
Ry5yb2xlLAogbm90ZTpDRkcucm9sZT09PSdkb21pbmFudCc/J0RvbWluYW50IGluc3RhbmNlIOKA
lCBpdHMgT3JjaGVzdHJhdG9yIGhvbGRzIEdVSURfQSBhbmQgYWxsb2NhdGVzIHBvcnRzLic6J1N1
YnNpZGlhcnkgaW5zdGFuY2Ug4oCUIGRlZmVycyB0byB0aGUgZG9taW5hbnQgT3JjaGVzdHJhdG9y
IGZvciBwb3J0IGFsbG9jYXRpb24uJywKIHNlcnZlcnM6WwogIHtrZXk6J29yY2gnLG5hbWU6J0J1
Z2h1YiBPcmNoZXN0cmF0b3InLG5vZGU6Jy5idWdodWInLGVsZXZhdGlvbjonb3JjaGVzdHJhdG9y
Jyxwb3J0OkNGRy5vcmNoZXN0cmF0b3JQb3J0LHBhdGg6Jy9idWdodWIvdjEvaGVhbHRoJ30sCiAg
e2tleTondWJpJyxuYW1lOidVQkkgTUNQIHNlcnZlcicsbm9kZTonVUJJIG5vZGUnLGVsZXZhdGlv
bjondW5lbGV2YXRlZCcscG9ydDpDRkcudWJpUG9ydCxwYXRoOicvaGVhbHRoJ30sCiAge2tleTon
dWNpJyxuYW1lOidVQ0kgTUNQIHNlcnZlcicsbm9kZTonVUNJIG5vZGUgKGNsaWVudCknLGVsZXZh
dGlvbjondW5lbGV2YXRlZCcscG9ydDpDRkcudWNpUG9ydCxwYXRoOicvaGVhbHRoJ30KIF19Owpj
b25zdCBQUk9KRUNUUz1bUFJPSkVDVF07CmNvbnN0IEFMTD1QUk9KRUNULnNlcnZlcnMubWFwKHM9
Pih7Li4ucyxwcm9qZWN0OlBST0pFQ1QubmFtZSxwcm9qZWN0Um9sZTpQUk9KRUNULnJvbGV9KSk7
CmRvY3VtZW50LnRpdGxlPSdCVUdXT1JMRCDigJQgJytDRkcubmFtZSsnIERhc2hib2FyZCc7CmRv
Y3VtZW50LmdldEVsZW1lbnRCeUlkKCdzZXJ2aWNlcy1oZWFkaW5nJykudGV4dENvbnRlbnQ9J1By
ZS1mb3VuZGF0aW9uIElQTyByZWdpbWUg4oCUICcrQ0ZHLm5hbWUrJyAoJytDRkcucm9sZSsnKSwg
aXRzIHRocmVlIHNlcnZlcnMnOwpkb2N1bWVudC5nZXRFbGVtZW50QnlJZCgnc2VydmljZXMtaW50
cm8nKS50ZXh0Q29udGVudD0nTW9kdWxhciBkZXNpZ246IHRoaXMgcGFnZSBzaG93cyBvbmx5IHRo
ZSB0aHJlZSBzZXJ2ZXJzIHJ1bm5pbmcgZnJvbSAnK0NGRy5uYW1lKycg4oCUIEJ1Z2h1YiBPcmNo
ZXN0cmF0b3IsIHVuZWxldmF0ZWQgVUJJIE1DUCBhbmQgdW5lbGV2YXRlZCBVQ0kgTUNQLiBIZWFs
dGggaXMgY2hlY2tlZCBpbiB5b3VyIGJyb3dzZXIgYWdhaW5zdCAxMjcuMC4wLjE7IFVOUkVBQ0hB
QkxFIHNpbXBseSBtZWFucyB0aGF0IHNlcnZlciBpcyBub3QgcnVubmluZyBoZXJlLic7CmlmKENG
Ry5zaWJsaW5nSHJlZil7ZG9jdW1lbnQuZ2V0RWxlbWVudEJ5SWQoJ3NpYmxpbmctbGluaycpLmlu
bmVySFRNTD0nU2libGluZyBwcm9qZWN0OiA8YSBocmVmPSInK0NGRy5zaWJsaW5nSHJlZisnIiBz
dHlsZT0iY29sb3I6I2JmZTBmZiI+JysoQ0ZHLnNpYmxpbmdOYW1lfHwnc2libGluZyBkYXNoYm9h
cmQnKSsnIGRhc2hib2FyZDwvYT4g4oCUIGl0cyBvd24gcGFnZSBzaG93cyBpdHMgb3duIHRocmVl
IHNlcnZlcnMuJzt9CmRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdjb21tYW5kcy1pbnRybycpLnRl
eHRDb250ZW50PSdDb21tYW5kcyBnbyB0aHJvdWdoIHRoZSBkb21pbmFudCBCdWdodWIgT3JjaGVz
dHJhdG9yIG9uIHBvcnQgJytDRkcuZG9taW5hbnRPcmNoZXN0cmF0b3JQb3J0KycuIE5vdGhpbmcg
aXMgc2VudCB1bnRpbCB5b3UgcHJlc3MgRGlzcGF0Y2guJzsKZG9jdW1lbnQuZ2V0RWxlbWVudEJ5
SWQoJ2Fib3V0LWludHJvJykudGV4dENvbnRlbnQ9J1RoZSBhZ2VudC1kYXNoYm9hcmQgc2Vydmlj
ZSBmb3IgQlVHV09STEQsIHNob3dpbmcgJytDRkcubmFtZSsnICgnK0NGRy5yb2xlKycpIG9ubHk6
IGl0cyBCdWdodWIgT3JjaGVzdHJhdG9yLCB1bmVsZXZhdGVkIFVCSSBNQ1Agc2VydmVyIGFuZCB1
bmVsZXZhdGVkIFVDSSBNQ1Agc2VydmVyIOKAlCB0aHJlZSBzZXJ2ZXJzLCBsaXZlIG9uIHRoZSBT
ZXJ2aWNlcyB0YWIuIFRoZSBzaWJsaW5nIHByb2plY3QgaGFzIGl0cyBvd24gZGFzaGJvYXJkIHBh
Z2UgZm9yIGl0cyBvd24gdGhyZWUuJzsKY29uc3Qgc3RhdGU9e307IC8vIGtleSAtPiB7c3RhdHVz
OidjaGVja2luZyd8J29ubGluZSd8J3VucmVhY2hhYmxlJyxkZXRhaWwsY2hlY2tlZEF0LG1zfQps
ZXQgdGltZXI9bnVsbDsKCmZ1bmN0aW9uIHJlbmRlcigpewogY29uc3QgaG9zdD1kb2N1bWVudC5n
ZXRFbGVtZW50QnlJZCgncHJvamVjdHMnKTtob3N0LmlubmVySFRNTD0nJzsKIGZvcihjb25zdCBw
IG9mIFBST0pFQ1RTKXsKICBjb25zdCBzZWM9ZG9jdW1lbnQuY3JlYXRlRWxlbWVudCgnZGl2Jyk7
c2VjLmNsYXNzTmFtZT0ncHJvamVjdCc7CiAgc2VjLmlubmVySFRNTD1gPGgzPiR7cC5uYW1lfTxz
cGFuIGNsYXNzPSJ0YWcke3Aucm9sZT09PSdzdWJzaWRpYXJ5Jz8nIHN1Yic6Jyd9Ij4ke3Aucm9s
ZS50b1VwcGVyQ2FzZSgpfTwvc3Bhbj48L2gzPjxkaXYgY2xhc3M9Im11dGVkIj4ke3Aubm90ZX08
L2Rpdj5gOwogIGNvbnN0IGdyaWQ9ZG9jdW1lbnQuY3JlYXRlRWxlbWVudCgnZGl2Jyk7Z3JpZC5j
bGFzc05hbWU9J3NlcnZlcnMnOwogIGZvcihjb25zdCBzIG9mIHAuc2VydmVycyl7CiAgIGNvbnN0
IHN0PXN0YXRlW3Mua2V5XXx8e3N0YXR1czonY2hlY2tpbmcnLGRldGFpbDonY2hlY2tpbmfigKYn
fTsKICAgY29uc3QgbGFiZWw9c3Quc3RhdHVzPT09J29ubGluZSc/J09OTElORSc6c3Quc3RhdHVz
PT09J3VucmVhY2hhYmxlJz8nVU5SRUFDSEFCTEUnOidDSEVDS0lOR+KApic7CiAgIGNvbnN0IGNs
cz1zdC5zdGF0dXM9PT0nb25saW5lJz8nb2snOnN0LnN0YXR1cz09PSd1bnJlYWNoYWJsZSc/J2Vy
cic6J3dhcm4nOwogICBjb25zdCBjYXJkPWRvY3VtZW50LmNyZWF0ZUVsZW1lbnQoJ2RpdicpO2Nh
cmQuY2xhc3NOYW1lPSdzZXJ2ZXInO2NhcmQuaWQ9J2NhcmQtJytzLmtleTsKICAgY2FyZC5pbm5l
ckhUTUw9YDxoND48c3BhbiBjbGFzcz0iZG90ICR7c3Quc3RhdHVzfSI+PC9zcGFuPiR7cy5uYW1l
fTwvaDQ+CiAgICA8ZGl2IGNsYXNzPSJwb3J0Ij4ke3MucG9ydH08L2Rpdj4KICAgIDxkaXYgY2xh
c3M9IiR7Y2xzfSI+JHtsYWJlbH08L2Rpdj4KICAgIDxkaXYgY2xhc3M9Im1ldGEiPiR7cy5ub2Rl
fSDCtyAke3MuZWxldmF0aW9ufTxicj4ke3AubmFtZX0gKCR7cC5yb2xlfSk8YnI+R0VUIDEyNy4w
LjAuMToke3MucG9ydH0ke3MucGF0aH08YnI+JHtzdC5kZXRhaWx8fCcnfSR7c3QuY2hlY2tlZEF0
P2A8YnI+Q2hlY2tlZCAke3N0LmNoZWNrZWRBdH0ke3N0Lm1zIT1udWxsP2AgwrcgJHtzdC5tc30g
bXNgOicnfWA6Jyd9PC9kaXY+YDsKICAgZ3JpZC5hcHBlbmRDaGlsZChjYXJkKTsKICB9CiAgc2Vj
LmFwcGVuZENoaWxkKGdyaWQpO2hvc3QuYXBwZW5kQ2hpbGQoc2VjKTsKIH0KIGNvbnN0IG9ubGlu
ZT1BTEwuZmlsdGVyKHM9PihzdGF0ZVtzLmtleV18fHt9KS5zdGF0dXM9PT0nb25saW5lJykubGVu
Z3RoOwogY29uc3QgZG9uZT1BTEwuZmlsdGVyKHM9PnN0YXRlW3Mua2V5XSYmc3RhdGVbcy5rZXld
LnN0YXR1cyE9PSdjaGVja2luZycpLmxlbmd0aDsKIGRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdz
dW1tYXJ5JykuaW5uZXJIVE1MPWRvbmU8QUxMLmxlbmd0aAogID9gQ2hlY2tpbmcgdGhlIHRocmVl
IHNlcnZlcnPigKYgKCR7ZG9uZX0gb2YgMyBhbnN3ZXJlZClgCiAgOmA8c3Ryb25nIGNsYXNzPSIk
e29ubGluZT09PTM/J29rJzpvbmxpbmU+MD8nd2Fybic6J2Vycid9Ij4ke29ubGluZX0gb2YgMyBz
ZXJ2ZXJzIG9ubGluZTwvc3Ryb25nPiA8c3BhbiBjbGFzcz0ibXV0ZWQiPmZvciAke0NGRy5uYW1l
fTwvc3Bhbj5gOwp9CmFzeW5jIGZ1bmN0aW9uIHByb2JlKHVybCxvcHRzLHRpbWVvdXRNcyl7CiBj
b25zdCBjdHJsPW5ldyBBYm9ydENvbnRyb2xsZXIoKTtjb25zdCB0PXNldFRpbWVvdXQoKCk9PmN0
cmwuYWJvcnQoKSx0aW1lb3V0TXMpOwogdHJ5e3JldHVybiBhd2FpdCBmZXRjaCh1cmwsey4uLm9w
dHMsc2lnbmFsOmN0cmwuc2lnbmFsLGNhY2hlOiduby1zdG9yZSd9KTt9CiBmaW5hbGx5e2NsZWFy
VGltZW91dCh0KTt9Cn0KYXN5bmMgZnVuY3Rpb24gY2hlY2socyl7CiBjb25zdCBzdGFydGVkPXBl
cmZvcm1hbmNlLm5vdygpO2NvbnN0IHVybD1gaHR0cDovLzEyNy4wLjAuMToke3MucG9ydH0ke3Mu
cGF0aH1gOwogY29uc3QgZmluaXNoPShzdGF0dXMsZGV0YWlsKT0+e3N0YXRlW3Mua2V5XT17c3Rh
dHVzLGRldGFpbCxjaGVja2VkQXQ6bmV3IERhdGUoKS50b0xvY2FsZVRpbWVTdHJpbmcoJ2VuLUdC
JyksbXM6TWF0aC5yb3VuZChwZXJmb3JtYW5jZS5ub3coKS1zdGFydGVkKX07cmVuZGVyKCk7fTsK
IHRyeXsKICBjb25zdCByZXM9YXdhaXQgcHJvYmUodXJsLHt9LDI1MDApOwogIGlmKCFyZXMub2sp
dGhyb3cgbmV3IEVycm9yKCdIVFRQICcrcmVzLnN0YXR1cyk7CiAgbGV0IGRldGFpbD0ncmVzcG9u
ZGluZyc7CiAgdHJ5e2NvbnN0IGQ9YXdhaXQgcmVzLmpzb24oKTtkZXRhaWw9ZC5zdGF0dXN8fGQu
aGVhbHRofHxkLnNlcnZpY2V8fCdyZXNwb25kaW5nJzt9Y2F0Y2goZSl7Lyogbm9uLUpTT04gaGVh
bHRoIGlzIHN0aWxsIGEgcmVzcG9uc2UgKi99CiAgZmluaXNoKCdvbmxpbmUnLGRldGFpbCk7CiB9
Y2F0Y2goZSl7CiAgLyogQ09SUyBmYWxsYmFjazogYSBsaXZlIHNlcnZlciB3aXRob3V0IENPUlMg
aGVhZGVycyBibG9ja3MgdGhlCiAgICAgcmVhZGFibGUgZmV0Y2ggYWJvdmUsIGJ1dCBhbiBvcGFx
dWUgbm8tY29ycyBwcm9iZSBzdGlsbCByZXNvbHZlcy4KICAgICBBIGRlYWQgcG9ydCByZWplY3Rz
IGJvdGguICovCiAgdHJ5e2F3YWl0IHByb2JlKHVybCx7bW9kZTonbm8tY29ycyd9LDI1MDApO2Zp
bmlzaCgnb25saW5lJywncmVzcG9uZGluZyAob3BhcXVlIOKAlCBubyBDT1JTIGhlYWRlcnMpJyk7
fQogIGNhdGNoKGUyKXtmaW5pc2goJ3VucmVhY2hhYmxlJywnbm90IHJ1bm5pbmcgaGVyZScpO30K
IH0KfQphc3luYyBmdW5jdGlvbiBwb2xsQWxsKCl7CiBmb3IoY29uc3QgcyBvZiBBTEwpaWYoIXN0
YXRlW3Mua2V5XSlzdGF0ZVtzLmtleV09e3N0YXR1czonY2hlY2tpbmcnLGRldGFpbDonY2hlY2tp
bmfigKYnfTsKIHJlbmRlcigpOwogYXdhaXQgUHJvbWlzZS5hbGwoQUxMLm1hcChjaGVjaykpOwog
ZG9jdW1lbnQuZ2V0RWxlbWVudEJ5SWQoJ2xhc3QtY2hlY2tlZCcpLnRleHRDb250ZW50PSdMYXN0
IGNoZWNrZWQ6ICcrbmV3IERhdGUoKS50b0xvY2FsZVRpbWVTdHJpbmcoJ2VuLUdCJyk7Cn0KZnVu
Y3Rpb24gc2V0SW50ZXJ2YWxNcyh2KXsKIGlmKHRpbWVyKWNsZWFySW50ZXJ2YWwodGltZXIpO3Rp
bWVyPW51bGw7CiBjb25zdCBtcz1wYXJzZUludCh2LDEwKTtpZihtcz4wKXRpbWVyPXNldEludGVy
dmFsKHBvbGxBbGwsbXMpOwp9CmZ1bmN0aW9uIHNob3dUYWIoaWQsZXZ0KXtkb2N1bWVudC5xdWVy
eVNlbGVjdG9yQWxsKCcudGFiJykuZm9yRWFjaCh0PT50LmNsYXNzTGlzdC5yZW1vdmUoJ2FjdGl2
ZScpKTtkb2N1bWVudC5xdWVyeVNlbGVjdG9yQWxsKCcucGFuZWwnKS5mb3JFYWNoKHA9PnAuY2xh
c3NMaXN0LnJlbW92ZSgnYWN0aXZlJykpO2V2dC50YXJnZXQuY2xhc3NMaXN0LmFkZCgnYWN0aXZl
Jyk7ZG9jdW1lbnQuZ2V0RWxlbWVudEJ5SWQoaWQpLmNsYXNzTGlzdC5hZGQoJ2FjdGl2ZScpO2lm
KGlkPT09J3NlcnZpY2VzJylwb2xsQWxsKCk7fQphc3luYyBmdW5jdGlvbiBkaXNwYXRjaENvbW1h
bmQoKXtjb25zdCBhZ2VudD1kb2N1bWVudC5nZXRFbGVtZW50QnlJZCgnY21kLWFnZW50JykudmFs
dWUsYWN0aW9uPWRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdjbWQtYWN0aW9uJykudmFsdWUsbG9n
PWRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdjbWQtbG9nJyk7bG9nLnRleHRDb250ZW50PSdEaXNw
YXRjaGluZyB2aWEgZG9taW5hbnQgb3JjaGVzdHJhdG9yICgnK0NGRy5kb21pbmFudE9yY2hlc3Ry
YXRvclBvcnQrJynigKYnO3RyeXtjb25zdCByZXM9YXdhaXQgZmV0Y2goJ2h0dHA6Ly8xMjcuMC4w
LjE6JytDRkcuZG9taW5hbnRPcmNoZXN0cmF0b3JQb3J0KycvYWdlbnRzLycrZW5jb2RlVVJJQ29t
cG9uZW50KGFnZW50KSsnL2NvbW1hbmQnLHttZXRob2Q6J1BPU1QnLGhlYWRlcnM6eydDb250ZW50
LVR5cGUnOidhcHBsaWNhdGlvbi9qc29uJ30sYm9keTpKU09OLnN0cmluZ2lmeSh7YWN0aW9uLGNv
cnJlbGF0aW9uSWQ6J2NtZC0nK0RhdGUubm93KCksdGltZXN0YW1wOm5ldyBEYXRlKCkudG9JU09T
dHJpbmcoKX0pfSk7bG9nLnRleHRDb250ZW50PSdTdGF0dXM6ICcrcmVzLnN0YXR1cysnXG4nK2F3
YWl0IHJlcy50ZXh0KCk7fWNhdGNoKGUpe2xvZy50ZXh0Q29udGVudD0nRXJyb3I6ICcrZS5tZXNz
YWdlKydcbklzIHRoZSBkb21pbmFudCBCdWdodWIgT3JjaGVzdHJhdG9yIHJ1bm5pbmcgb24gcG9y
dCA1MDI2Pyc7fX0KcmVuZGVyKCk7cG9sbEFsbCgpO3NldEludGVydmFsTXMoZG9jdW1lbnQuZ2V0
RWxlbWVudEJ5SWQoJ2ludGVydmFsJykudmFsdWUpOwo8L3NjcmlwdD4KPC9ib2R5Pgo8
L2h0bWw+
Cg==
EOF_DASHBOARD_B64
else
    python3 -c 'import base64,sys; open(sys.argv[1],"wb").write(base64.b64decode(sys.stdin.read()))' \
        "$WORKSPACE_ROOT/dashboard.html" <<'EOF_DASHBOARD_B64_PY'
PCFET0NUWVBFIGh0bWw+CjxodG1sIGxhbmc9ImVuIj4KPGhlYWQ+CjxtZXRhIGNoYXJzZXQ9IlVU
Ri04Ij4KPG1ldGEgbmFtZT0idmlld3BvcnQiIGNvbnRlbnQ9IndpZHRoPWRldmljZS13aWR0aCwg
aW5pdGlhbC1zY2FsZT0xLjAiPgo8dGl0bGU+QlVHV09STEQg4oCUIEFnZW50IERhc2hib2FyZDwv
dGl0bGU+CjwhLS0KICBCVUdXT1JMRCBBZ2VudCBEYXNoYm9hcmQg4oCUIHByZS1mb3VuZGF0aW9u
LCBzY2VuYXJpbyB0d28uCiAgRG91Z2xhcyBydWxpbmcgMjAyNi0xMi0xOCAobW9kdWxhciBkZXNp
Z24pOiBlYWNoIHByb2plY3QncyBwYWdlCiAgc2hvd3MgT05MWSBpdHMgb3duIHRocmVlIHNlcnZl
cnMg4oCUIEJ1Z2h1YiBPcmNoZXN0cmF0b3IsIHVuZWxldmF0ZWQKICBVQkkgTUNQLCB1bmVsZXZh
dGVkIFVDSSBNQ1Ag4oCUIDMgb2YgMy4gVGhlIGluc3RhbGxlciBpbmplY3RzIHRoaXMKICBpbnN0
YW5jZSdzIGNvbmZpZyAobmFtZSwgcm9sZSwgcG9ydHMsIHNpYmxpbmcgbGluaykgYXQgaW5zdGFs
bDsKICB0aGUgZGVmYXVsdCBiZWxvdyBpcyBidWd3b3JsZF9wcm9qZWN0XzAgZG9taW5hbnQuIFVD
SSB1bmVsZXZhdGVkCiAgZW5kaW5nIDA0IChlbGV2YXRlZCBlbmRpbmcgMjQgTk9UIHN0YXJ0ZWQg
aW4gcHJlLWZvdW5kYXRpb24pLgogIFN0YW5kYWxvbmUgc2luZ2xlIGZpbGUsIG5vIGV4dGVybmFs
IGRlcGVuZGVuY2llczogQnVncyBhcmUgZnJlZSAhISEKICBEQlVHIGlzIHNwZWxsZWQgd2l0aG91
dCBhbiBlLgoKICBDT1JTIG5vdGU6IGhlYWx0aCBpcyBwb2xsZWQgZnJvbSB0aGUgYnJvd3Nlci4g
SWYgYSBzZXJ2ZXIgc2VuZHMgbm8KICBDT1JTIGhlYWRlcnMsIGEgbm9ybWFsIGZldGNoIGlzIGJs
b2NrZWQgZXZlbiB0aG91Z2ggdGhlIHNlcnZlciBpcwogIHVwLCBzbyBlYWNoIGNoZWNrIGZhbGxz
IGJhY2sgdG8gYSBuby1jb3JzICJvcGFxdWUiIHByb2JlOiBhIGxpdmUKICBwb3J0IGFuc3dlcnMg
b3BhcXVlbHkgKHNob3duIE9OTElORSwgZGV0YWlsIG5vdGVzIENPUlMpLCBhIGRlYWQKICBwb3J0
IHJlamVjdHMgKHNob3duIFVOUkVBQ0hBQkxFKS4gQWRkaW5nCiAgQWNjZXNzLUNvbnRyb2wtQWxs
b3ctT3JpZ2luIHRvIHRoZSBoZWFsdGggZW5kcG9pbnRzIHdvdWxkIGxldCB0aGUKICBkYXNoYm9h
cmQgcmVhZCB0aGUgSlNPTiBkZXRhaWwgZGlyZWN0bHkuCi0tPgo8c3R5bGU+Cjpyb290ey0tYmc6
IzEwMTQxODstLXBhbmVsOiMxYTIwMjc7LS1ib3JkZXI6IzMzNDA0ZDstLXRleHQ6I2U2ZWRmMzst
LW11dGVkOiM5YWE3YjQ7LS1hY2NlbnQ6IzAwODBGRjstLXN1Y2Nlc3M6IzJlYTA0MzstLXdhcm46
I2QyOTkyMjstLWVycm9yOiNmODUxNDl9Cip7Ym94LXNpemluZzpib3JkZXItYm94fWJvZHl7YmFj
a2dyb3VuZDp2YXIoLS1iZyk7Y29sb3I6dmFyKC0tdGV4dCk7Zm9udC1mYW1pbHk6J1NlZ29lIFVJ
JyxzeXN0ZW0tdWksc2Fucy1zZXJpZjttYXJnaW46MDtwYWRkaW5nOjIwcHh9Ci5jb250YWluZXJ7
bWF4LXdpZHRoOjEyMDBweDttYXJnaW46MCBhdXRvfS5oZWFkZXJ7ZGlzcGxheTpmbGV4O2p1c3Rp
ZnktY29udGVudDpzcGFjZS1iZXR3ZWVuO2FsaWduLWl0ZW1zOmNlbnRlcjtnYXA6MTZweDtmbGV4
LXdyYXA6d3JhcDtib3JkZXItYm90dG9tOjNweCBzb2xpZCB2YXIoLS1hY2NlbnQpO3BhZGRpbmct
Ym90dG9tOjEycHg7bWFyZ2luLWJvdHRvbToyMHB4fQpoMXttYXJnaW46MDtmb250LXNpemU6MS43
ZW19LmJhbGx7ZGlzcGxheTppbmxpbmUtYmxvY2s7d2lkdGg6MjJweDtoZWlnaHQ6MjJweDtib3Jk
ZXItcmFkaXVzOjUwJTtiYWNrZ3JvdW5kOnJhZGlhbC1ncmFkaWVudChjaXJjbGUgYXQgMzUlIDMw
JSwjYmZlMGZmIDAsIzAwODBGRiA0NSUsIzAwNWJiNSAxMDAlKTt2ZXJ0aWNhbC1hbGlnbjotM3B4
O21hcmdpbi1yaWdodDo4cHh9Ci5iYWRnZXtiYWNrZ3JvdW5kOiMwZDJhNGE7cGFkZGluZzo2cHgg
MTRweDtib3JkZXItcmFkaXVzOjIwcHg7Ym9yZGVyOjFweCBzb2xpZCB2YXIoLS1hY2NlbnQpO2Nv
bG9yOiNiZmUwZmY7Zm9udC13ZWlnaHQ6NjAwfQoudGFic3tkaXNwbGF5OmZsZXg7Z2FwOjZweDtm
bGV4LXdyYXA6d3JhcDttYXJnaW4tYm90dG9tOjB9LnRhYntwYWRkaW5nOjEwcHggMThweDtjdXJz
b3I6cG9pbnRlcjtiYWNrZ3JvdW5kOnZhcigtLXBhbmVsKTtib3JkZXI6MXB4IHNvbGlkIHZhcigt
LWJvcmRlcik7Ym9yZGVyLWJvdHRvbTpub25lO2JvcmRlci1yYWRpdXM6NnB4IDZweCAwIDA7Y29s
b3I6dmFyKC0tbXV0ZWQpfQoudGFiLmFjdGl2ZXtjb2xvcjp2YXIoLS10ZXh0KTtib3JkZXItdG9w
OjNweCBzb2xpZCB2YXIoLS1hY2NlbnQpO2ZvbnQtd2VpZ2h0OjcwMH0KLnBhbmVse2Rpc3BsYXk6
bm9uZTtiYWNrZ3JvdW5kOnZhcigtLXBhbmVsKTtwYWRkaW5nOjIwcHg7Ym9yZGVyOjFweCBzb2xp
ZCB2YXIoLS1ib3JkZXIpO2JvcmRlci1yYWRpdXM6MCA2cHggNnB4IDZweH0ucGFuZWwuYWN0aXZl
e2Rpc3BsYXk6YmxvY2t9CmJ1dHRvbntwYWRkaW5nOjhweCAxNnB4O2JhY2tncm91bmQ6dmFyKC0t
YWNjZW50KTtjb2xvcjojZmZmO2JvcmRlcjpub25lO2JvcmRlci1yYWRpdXM6NnB4O2N1cnNvcjpw
b2ludGVyO2ZvbnQtd2VpZ2h0OjYwMH0KdGFibGV7d2lkdGg6MTAwJTtib3JkZXItY29sbGFwc2U6
Y29sbGFwc2U7bWFyZ2luLXRvcDoxNHB4fXRoLHRke3BhZGRpbmc6MTBweDt0ZXh0LWFsaWduOmxl
ZnQ7Ym9yZGVyLWJvdHRvbToxcHggc29saWQgdmFyKC0tYm9yZGVyKX10aHtjb2xvcjojYmZlMGZm
fQoub2t7Y29sb3I6dmFyKC0tc3VjY2Vzcyk7Zm9udC13ZWlnaHQ6NzAwfS5lcnJ7Y29sb3I6dmFy
KC0tZXJyb3IpO2ZvbnQtd2VpZ2h0OjcwMH0ud2Fybntjb2xvcjp2YXIoLS13YXJuKTtmb250LXdl
aWdodDo3MDB9Lm11dGVke2NvbG9yOnZhcigtLW11dGVkKTtmb250LXNpemU6LjllbX0KLmdyaWR7
ZGlzcGxheTpncmlkO2dyaWQtdGVtcGxhdGUtY29sdW1uczpyZXBlYXQoYXV0by1maXQsbWlubWF4
KDI4MHB4LDFmcikpO2dhcDoxOHB4fS5jYXJke2JhY2tncm91bmQ6dmFyKC0tYmcpO3BhZGRpbmc6
MTZweDtib3JkZXI6MXB4IHNvbGlkIHZhcigtLWJvcmRlcik7Ym9yZGVyLXJhZGl1czo4cHh9LmNh
cmQgaDN7bWFyZ2luLXRvcDowO2NvbG9yOiNiZmUwZmZ9CnByZXtiYWNrZ3JvdW5kOiMwYjBlMTE7
cGFkZGluZzoxNHB4O2JvcmRlci1yYWRpdXM6NnB4O292ZXJmbG93OmF1dG87Ym9yZGVyOjFweCBz
b2xpZCB2YXIoLS1ib3JkZXIpO21heC1oZWlnaHQ6MzIwcHh9CnNlbGVjdHtwYWRkaW5nOjhweDti
YWNrZ3JvdW5kOnZhcigtLWJnKTtjb2xvcjp2YXIoLS10ZXh0KTtib3JkZXI6MXB4IHNvbGlkIHZh
cigtLWJvcmRlcik7Ym9yZGVyLXJhZGl1czo2cHg7bWFyZ2luLXJpZ2h0OjhweH0KZm9vdGVye21h
cmdpbi10b3A6MjJweDtjb2xvcjp2YXIoLS1tdXRlZCk7dGV4dC1hbGlnbjpjZW50ZXJ9Ci5wcm9q
ZWN0e21hcmdpbi10b3A6MjJweH0ucHJvamVjdCBoM3ttYXJnaW46MCAwIDRweDtjb2xvcjojYmZl
MGZmfQoudGFne2Rpc3BsYXk6aW5saW5lLWJsb2NrO3BhZGRpbmc6MnB4IDEwcHg7Ym9yZGVyLXJh
ZGl1czoxMnB4O2JvcmRlcjoxcHggc29saWQgdmFyKC0tYWNjZW50KTtjb2xvcjojYmZlMGZmO2Zv
bnQtc2l6ZTouOGVtO2ZvbnQtd2VpZ2h0OjcwMDt2ZXJ0aWNhbC1hbGlnbjoycHg7bWFyZ2luLWxl
ZnQ6OHB4fQoudGFnLnN1Yntib3JkZXItY29sb3I6dmFyKC0tYm9yZGVyKTtjb2xvcjp2YXIoLS1t
dXRlZCl9Ci5zZXJ2ZXJze2Rpc3BsYXk6Z3JpZDtncmlkLXRlbXBsYXRlLWNvbHVtbnM6cmVwZWF0
KGF1dG8tZml0LG1pbm1heCgyNjBweCwxZnIpKTtnYXA6MTZweDttYXJnaW4tdG9wOjEycHh9Ci5z
ZXJ2ZXJ7YmFja2dyb3VuZDp2YXIoLS1iZyk7cGFkZGluZzoxNnB4O2JvcmRlcjoxcHggc29saWQg
dmFyKC0tYm9yZGVyKTtib3JkZXItcmFkaXVzOjhweH0KLnNlcnZlciBoNHttYXJnaW46MCAwIDZw
eDtmb250LXNpemU6MS4wNWVtfQouZG90e2Rpc3BsYXk6aW5saW5lLWJsb2NrO3dpZHRoOjEycHg7
aGVpZ2h0OjEycHg7Ym9yZGVyLXJhZGl1czo1MCU7YmFja2dyb3VuZDp2YXIoLS13YXJuKTt2ZXJ0
aWNhbC1hbGlnbjotMXB4O21hcmdpbi1yaWdodDo4cHh9Ci5kb3Qub25saW5le2JhY2tncm91bmQ6
dmFyKC0tc3VjY2Vzcyl9LmRvdC51bnJlYWNoYWJsZXtiYWNrZ3JvdW5kOnZhcigtLWVycm9yKX0K
LnBvcnR7Zm9udC1zaXplOjEuNmVtO2ZvbnQtd2VpZ2h0OjgwMDtjb2xvcjojYmZlMGZmfQoubWV0
YXtjb2xvcjp2YXIoLS1tdXRlZCk7Zm9udC1zaXplOi45ZW07bGluZS1oZWlnaHQ6MS41NTttYXJn
aW4tdG9wOjhweH0KLnN1bW1hcnl7Zm9udC1zaXplOjEuMDVlbTttYXJnaW46MTBweCAwfQouY29u
dHJvbHN7ZGlzcGxheTpmbGV4O2dhcDoxMnB4O2FsaWduLWl0ZW1zOmNlbnRlcjtmbGV4LXdyYXA6
d3JhcDttYXJnaW4tdG9wOjEwcHh9Cjwvc3R5bGU+CjwvaGVhZD4KPGJvZHk+CjxkaXYgY2xhc3M9
ImNvbnRhaW5lciI+CjxkaXYgY2xhc3M9ImhlYWRlciI+PGgxPjxzcGFuIGNsYXNzPSJiYWxsIj48
L3NwYW4+QlVHV09STEQgQWdlbnQgRGFzaGJvYXJkPC9oMT48ZGl2IGNsYXNzPSJiYWRnZSI+REJV
RyB3aXRob3V0IHRoZSBlIMK3IEJ1Z3MgYXJlIGZyZWUgISEhPC9kaXY+PC9kaXY+CjxkaXYgY2xh
c3M9InRhYnMiPgo8ZGl2IGNsYXNzPSJ0YWIgYWN0aXZlIiBvbmNsaWNrPSJzaG93VGFiKCdzZXJ2
aWNlcycsZXZlbnQpIj5TZXJ2aWNlczwvZGl2Pgo8ZGl2IGNsYXNzPSJ0YWIiIG9uY2xpY2s9InNo
b3dUYWIoJ2dvdmVybmFuY2UnLGV2ZW50KSI+R292ZXJuYW5jZTwvZGl2Pgo8ZGl2IGNsYXNzPSJ0
YWIiIG9uY2xpY2s9InNob3dUYWIoJ2NvbW1hbmRzJyxldmVudCkiPkNvbW1hbmRzPC9kaXY+Cjxk
aXYgY2xhc3M9InRhYiIgb25jbGljaz0ic2hvd1RhYignYWJvdXQnLGV2ZW50KSI+QWJvdXQ8L2Rp
dj4KPC9kaXY+Cgo8c2VjdGlvbiBpZD0ic2VydmljZXMiIGNsYXNzPSJwYW5lbCBhY3RpdmUiPgo8
aDIgaWQ9InNlcnZpY2VzLWhlYWRpbmciPlByZS1mb3VuZGF0aW9uIElQTyByZWdpbWUg4oCUIHRo
aXMgcHJvamVjdCdzIHRocmVlIHNlcnZlcnM8L2gyPgo8cCBjbGFzcz0ibXV0ZWQiIGlkPSJzZXJ2
aWNlcy1pbnRybyI+VGhpcyBwYWdlIHNob3dzIG9ubHkgdGhlIHRocmVlIHNlcnZlcnMgcnVubmlu
ZyBmcm9tIHRoaXMgcHJvamVjdC48L3A+CjxkaXYgY2xhc3M9InN1bW1hcnkiIGlkPSJzdW1tYXJ5
Ij5DaGVja2luZyB0aGUgdGhyZWUgc2VydmVyc+KApjwvZGl2Pgo8cCBjbGFzcz0ibXV0ZWQiIGlk
PSJzaWJsaW5nLWxpbmsiPjwvcD4KPGRpdiBjbGFzcz0iY29udHJvbHMiPgo8YnV0dG9uIG9uY2xp
Y2s9InBvbGxBbGwoKSI+UmVmcmVzaCBub3c8L2J1dHRvbj4KPGxhYmVsIGNsYXNzPSJtdXRlZCI+
QXV0by1yZWZyZXNoCjxzZWxlY3QgaWQ9ImludGVydmFsIiBvbmNoYW5nZT0ic2V0SW50ZXJ2YWxN
cyh0aGlzLnZhbHVlKSI+CjxvcHRpb24gdmFsdWU9IjAiPm9mZjwvb3B0aW9uPgo8b3B0aW9uIHZh
bHVlPSIyMDAwIj5ldmVyeSAyIHNlY29uZHM8L29wdGlvbj4KPG9wdGlvbiB2YWx1ZT0iNTAwMCIg
c2VsZWN0ZWQ+ZXZlcnkgNSBzZWNvbmRzPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9IjE1MDAwIj5l
dmVyeSAxNSBzZWNvbmRzPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9IjYwMDAwIj5ldmVyeSA2MCBz
ZWNvbmRzPC9vcHRpb24+Cjwvc2VsZWN0PjwvbGFiZWw+CjxzcGFuIGNsYXNzPSJtdXRlZCIgaWQ9
Imxhc3QtY2hlY2tlZCI+TGFzdCBjaGVja2VkOiDigJQ8L3NwYW4+CjwvZGl2Pgo8ZGl2IGlkPSJw
cm9qZWN0cyI+PC9kaXY+CjxwIGNsYXNzPSJtdXRlZCIgc3R5bGU9Im1hcmdpbi10b3A6MThweCI+
RWxldmF0ZWQgVUNJIChlbmRpbmcgMjQpIGFuZCB0aGUgY2Fub25pY2FsIHNlcnZpY2VzIGFyZSBu
b3Qgc3RhcnRlZCBpbiBwcmUtZm91bmRhdGlvbiDigJQgdGhlIHN1cGVydmlzb3IgY2hlY2sgc3Rh
cnRzIG5vbmUgb2YgdGhlbSBieSBkZWZhdWx0LiBzZXJ2aWNlc19tYW5pZmVzdC5qc29uLCBpbiB0
aGUgQnVnIFdvcmxkIGJyYW5jaCBvZiBzZXNzaW9ucyB1bmRlciBjb25maWcsIHJlY29yZHMgd2hp
Y2ggc2VydmljZXMgYXJlIGF2YWlsYWJsZSBhcyBmb3VuZGF0aW9uIHN0YWdlcyBhcnJpdmUuPC9w
Pgo8L3NlY3Rpb24+Cgo8c2VjdGlvbiBpZD0iZ292ZXJuYW5jZSIgY2xhc3M9InBhbmVsIj4KPGgy
PkdvdmVybmFuY2Ug4oCUIHNpbXVsYXRlZCBhZG1pbiByb2xlczwvaDI+CjxkaXYgY2xhc3M9Imdy
aWQiPgo8ZGl2IGNsYXNzPSJjYXJkIj48aDM+U2ltdWxhdGVkIGFkbWluIHJvbGVzIOKAlCBUZWFt
IDI3Mjg3ODwvaDM+Cjx0YWJsZT48dGhlYWQ+PHRyPjx0aD5Ob2RlPC90aD48dGg+Um9sZTwvdGg+
PHRoPkFnZW50PC90aD48L3RyPjwvdGhlYWQ+PHRib2R5Pgo8dHI+PHRkPi1wPC90ZD48dGQ+c2lt
dWxhdGVkIGFkbWluIHJvbGU8L3RkPjx0ZD5hZG1pbi1wPC90ZD48L3RyPgo8dHI+PHRkPi1xPC90
ZD48dGQ+c2ltdWxhdGVkIGFkbWluIHJvbGU8L3RkPjx0ZD5hZG1pbi1xPC90ZD48L3RyPgo8dHI+
PHRkPi1tPC90ZD48dGQ+c2ltdWxhdGVkIGFkbWluIHJvbGU8L3RkPjx0ZD5hZG1pbi1tPC90ZD48
L3RyPgo8L3Rib2R5PjwvdGFibGU+CjxwIGNsYXNzPSJtdXRlZCI+VGhlc2UgYWRtaW4gcm9sZXMg
YXJlIHNpbXVsYXRlZCwgZm9yIFRlYW0gMjcyODc4LCB1bnRpbCB0aGUgdHJhbnNpdGlvbiB0byBG
SVJTVCBGT1VOREFUSU9OLiBUaGV5IGFyZSBub3QgVGVhbSAwMDAwMDAsIGFuZCBub3QgdGhlIERh
c2hib2FyZCBTZWNyZXQgQWdlbnRzLjwvcD48L2Rpdj4KPGRpdiBjbGFzcz0iY2FyZCI+PGgzPlJl
c2VydmVkIHBvcnRzPC9oMz4KPHRhYmxlPjx0aGVhZD48dHI+PHRoPlBvcnQ8L3RoPjx0aD5Vc2U8
L3RoPjwvdHI+PC90aGVhZD48dGJvZHk+Cjx0cj48dGQ+MjAwMTwvdGQ+PHRkPnRpYW5nYW4tY29y
ZTwvdGQ+PC90cj4KPHRyPjx0ZD4yMDA0PC90ZD48dGQ+VU5FTEVWQVRFRF9VQ0ksIGNhbm9uaWNh
bCAoc2NlbmFyaW8gdHdvOiA1MDA0IC8gNTEwNCk8L3RkPjwvdHI+Cjx0cj48dGQ+MjAwNTwvdGQ+
PHRkPlVORUxFVkFURURfVUJJLCBjYW5vbmljYWwgKHNjZW5hcmlvIHR3bzogNTAwNSAvIDUxMDUp
PC90ZD48L3RyPgo8dHI+PHRkPjIwMjA8L3RkPjx0ZD5FbWVyZ2VuY3kgcmVzZXJ2ZTwvdGQ+PC90
cj4KPHRyPjx0ZD4yMDIx4oCTMjAyMzwvdGQ+PHRkPkVMRVZBVEVEX2RzYV8xLzIvMyDigJQgRGFz
aGJvYXJkIFNlY3JldCBBZ2VudHMsIFRlYW0gMDAwMDAwIChGSVJTVCBGT1VOREFUSU9OKTwvdGQ+
PC90cj4KPHRyPjx0ZD4yMDI0PC90ZD48dGQ+RUxFVkFURURfVUNJIChzY2VuYXJpbyB0d286IDUw
MjQgLyA1MTI0IOKAlCBub3Qgc3RhcnRlZCBpbiBwcmUtZm91bmRhdGlvbik8L3RkPjwvdHI+Cjx0
cj48dGQ+MjAyNTwvdGQ+PHRkPkVMRVZBVEVEX1VCSTwvdGQ+PC90cj4KPHRyPjx0ZD4yMDI2PC90
ZD48dGQ+LmJ1Z2h1YiBvcmNoZXN0cmF0b3IsIGNhbm9uaWNhbCAoc2NlbmFyaW8gdHdvOiA1MDI2
IGRvbWluYW50IC8gNTEyNiBzdWJzaWRpYXJ5KTwvdGQ+PC90cj4KPC90Ym9keT48L3RhYmxlPjwv
ZGl2Pgo8L2Rpdj4KPC9zZWN0aW9uPgoKPHNlY3Rpb24gaWQ9ImNvbW1hbmRzIiBjbGFzcz0icGFu
ZWwiPgo8aDI+Q29tbWFuZCBkaXNwYXRjaDwvaDI+CjxwIGNsYXNzPSJtdXRlZCIgaWQ9ImNvbW1h
bmRzLWludHJvIj5Db21tYW5kcyBnbyB0aHJvdWdoIHRoZSBkb21pbmFudCBCdWdodWIgT3JjaGVz
dHJhdG9yLiBOb3RoaW5nIGlzIHNlbnQgdW50aWwgeW91IHByZXNzIERpc3BhdGNoLjwvcD4KPHNl
bGVjdCBpZD0iY21kLWFnZW50Ij4KPG9wdGlvbiB2YWx1ZT0idGlhbmdhbi1jb3JlIj50aWFuZ2Fu
LWNvcmUgKDIwMDEpPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9ImFnZW50LWRhc2hib2FyZCI+YWdl
bnQtZGFzaGJvYXJkPC9vcHRpb24+CjxvcHRpb24gdmFsdWU9InRoZWlhLWJsdWVwcmludCI+dGhl
aWEtYmx1ZXByaW50PC9vcHRpb24+Cjwvc2VsZWN0Pgo8c2VsZWN0IGlkPSJjbWQtYWN0aW9uIj48
b3B0aW9uPnJlcG9ydEhlYWx0aDwvb3B0aW9uPjxvcHRpb24+cmVzdGFydDwvb3B0aW9uPjxvcHRp
b24+Zmx1c2hDYWNoZTwvb3B0aW9uPjxvcHRpb24+cnVuU2NlbmFyaW88L29wdGlvbj48L3NlbGVj
dD4KPGJ1dHRvbiBvbmNsaWNrPSJkaXNwYXRjaENvbW1hbmQoKSI+RGlzcGF0Y2g8L2J1dHRvbj4K
PHByZSBpZD0iY21kLWxvZyI+Tm8gY29tbWFuZHMgZGlzcGF0Y2hlZC48L3ByZT4KPC9zZWN0aW9u
PgoKPHNlY3Rpb24gaWQ9ImFib3V0IiBjbGFzcz0icGFuZWwiPgo8aDI+QWJvdXQgdGhpcyBkYXNo
Ym9hcmQ8L2gyPgo8cCBpZD0iYWJvdXQtaW50cm8iPlRoZSBhZ2VudC1kYXNoYm9hcmQgc2Vydmlj
ZSBmb3IgQlVHV09STEQuPC9wPgo8cD5QcmUtZm91bmRhdGlvbiBsZWFkcyBkZXRlcm1pbmlzdGlj
YWxseSB0byBGSVJTVCBGT1VOREFUSU9OLCB0aGVuIFNFQ09ORCBGT1VOREFUSU9OLiBGSVJTVCBG
T1VOREFUSU9OIGlzIEFUQSB3aXRoIG9uZSB0ZWFtLCBhbmQgdGhhdCB0ZWFtIG11c3QgYmUgVGVh
bSAwMDAwMDAuIFNFQ09ORCBGT1VOREFUSU9OIGlzIERPVUJMRV9BVEE6IFRlYW0gMDAwMDAwIHBs
dXMgYW55IG90aGVyIHNlY29uZCB0ZWFtIGluIGFkZGl0aW9uLiBVbnRpbCB0aGVuLCBhZG1pbi1w
LCBhZG1pbi1xIGFuZCBhZG1pbi1tIGFyZSBzaW11bGF0ZWQgYWRtaW4gcm9sZXMgZm9yIFRlYW0g
MjcyODc4LCBhbmQgdGhlIHN1cGVydmlzb3Igc3RhcnRzIG5vbmUgb2YgdGhlIGNhbm9uaWNhbCBz
ZXJ2aWNlcyBieSBkZWZhdWx0LjwvcD4KPHA+PHN0cm9uZz5CdWdzIGFyZSBmcmVlICEhITwvc3Ry
b25nPiBObyBwYWlkIHBsYW4sIG5vIGNhcmQsIG5vIGNoYXJnZS4gREJVRyBpcyBzcGVsbGVkIHdp
dGhvdXQgYW4gZS48L3A+Cjwvc2VjdGlvbj4KPGZvb3Rlcj5CVUdXT1JMRCDCtyBhZ2VudC1kYXNo
Ym9hcmQgwrcgQnVncyBhcmUgZnJlZSAhISE8L2Zvb3Rlcj4KPC9kaXY+CjxzY3JpcHQ+Cid1c2Ug
c3RyaWN0JzsKLyogUGVyLXByb2plY3QgY29uZmlnIGluamVjdGVkIGJ5IHRoZSBpbnN0YWxsZXIg
KERvdWdsYXMsIDIwMjYtMTItMTgpOgogICB0aGlzIHBhZ2Ugc2hvd3MgT05MWSB0aGlzIHByb2pl
Y3QncyB0aHJlZSBzZXJ2ZXJzLiAqLwpjb25zdCBEQVNIQk9BUkRfQ09ORklHPS8qQlVHV09STERf
Q09ORklHX1NUQVJUKi97Im5hbWUiOiJidWd3b3JsZF9wcm9qZWN0XzAiLCJyb2xlIjoiZG9taW5h
bnQiLCJvcmNoZXN0cmF0b3JQb3J0Ijo1MDI2LCJ1YmlQb3J0Ijo1MDA1LCJ1Y2lQb3J0Ijo1MDA0
LCJkb21pbmFudE9yY2hlc3RyYXRvclBvcnQiOjUwMjYsInNpYmxpbmdOYW1lIjoiYnVnd29ybGRf
cHJvamVjdF8xIiwic2libGluZ0hyZWYiOiIuLi8uLi9idWd3b3JsZF9wcm9qZWN0XzEvZGJ1Zy93
b3Jrc3BhY2UvZGFzaGJvYXJkLmh0bWwifS8qQlVHV09STERfQ09ORklHX0VORCovOwpjb25zdCBD
Rkc9REFTSEJPQVJEX0NPTkZJRzsKY29uc3QgUFJPSkVDVD17bmFtZTpDRkcubmFtZSxyb2xlOkNG
Ry5yb2xlLAogbm90ZTpDRkcucm9sZT09PSdkb21pbmFudCc/J0RvbWluYW50IGluc3RhbmNlIOKA
lCBpdHMgT3JjaGVzdHJhdG9yIGhvbGRzIEdVSURfQSBhbmQgYWxsb2NhdGVzIHBvcnRzLic6J1N1
YnNpZGlhcnkgaW5zdGFuY2Ug4oCUIGRlZmVycyB0byB0aGUgZG9taW5hbnQgT3JjaGVzdHJhdG9y
IGZvciBwb3J0IGFsbG9jYXRpb24uJywKIHNlcnZlcnM6WwogIHtrZXk6J29yY2gnLG5hbWU6J0J1
Z2h1YiBPcmNoZXN0cmF0b3InLG5vZGU6Jy5idWdodWInLGVsZXZhdGlvbjonb3JjaGVzdHJhdG9y
Jyxwb3J0OkNGRy5vcmNoZXN0cmF0b3JQb3J0LHBhdGg6Jy9idWdodWIvdjEvaGVhbHRoJ30sCiAg
e2tleTondWJpJyxuYW1lOidVQkkgTUNQIHNlcnZlcicsbm9kZTonVUJJIG5vZGUnLGVsZXZhdGlv
bjondW5lbGV2YXRlZCcscG9ydDpDRkcudWJpUG9ydCxwYXRoOicvaGVhbHRoJ30sCiAge2tleTon
dWNpJyxuYW1lOidVQ0kgTUNQIHNlcnZlcicsbm9kZTonVUNJIG5vZGUgKGNsaWVudCknLGVsZXZh
dGlvbjondW5lbGV2YXRlZCcscG9ydDpDRkcudWNpUG9ydCxwYXRoOicvaGVhbHRoJ30KIF19Owpj
b25zdCBQUk9KRUNUUz1bUFJPSkVDVF07CmNvbnN0IEFMTD1QUk9KRUNULnNlcnZlcnMubWFwKHM9
Pih7Li4ucyxwcm9qZWN0OlBST0pFQ1QubmFtZSxwcm9qZWN0Um9sZTpQUk9KRUNULnJvbGV9KSk7
CmRvY3VtZW50LnRpdGxlPSdCVUdXT1JMRCDigJQgJytDRkcubmFtZSsnIERhc2hib2FyZCc7CmRv
Y3VtZW50LmdldEVsZW1lbnRCeUlkKCdzZXJ2aWNlcy1oZWFkaW5nJykudGV4dENvbnRlbnQ9J1By
ZS1mb3VuZGF0aW9uIElQTyByZWdpbWUg4oCUICcrQ0ZHLm5hbWUrJyAoJytDRkcucm9sZSsnKSwg
aXRzIHRocmVlIHNlcnZlcnMnOwpkb2N1bWVudC5nZXRFbGVtZW50QnlJZCgnc2VydmljZXMtaW50
cm8nKS50ZXh0Q29udGVudD0nTW9kdWxhciBkZXNpZ246IHRoaXMgcGFnZSBzaG93cyBvbmx5IHRo
ZSB0aHJlZSBzZXJ2ZXJzIHJ1bm5pbmcgZnJvbSAnK0NGRy5uYW1lKycg4oCUIEJ1Z2h1YiBPcmNo
ZXN0cmF0b3IsIHVuZWxldmF0ZWQgVUJJIE1DUCBhbmQgdW5lbGV2YXRlZCBVQ0kgTUNQLiBIZWFs
dGggaXMgY2hlY2tlZCBpbiB5b3VyIGJyb3dzZXIgYWdhaW5zdCAxMjcuMC4wLjE7IFVOUkVBQ0hB
QkxFIHNpbXBseSBtZWFucyB0aGF0IHNlcnZlciBpcyBub3QgcnVubmluZyBoZXJlLic7CmlmKENG
Ry5zaWJsaW5nSHJlZil7ZG9jdW1lbnQuZ2V0RWxlbWVudEJ5SWQoJ3NpYmxpbmctbGluaycpLmlu
bmVySFRNTD0nU2libGluZyBwcm9qZWN0OiA8YSBocmVmPSInK0NGRy5zaWJsaW5nSHJlZisnIiBz
dHlsZT0iY29sb3I6I2JmZTBmZiI+JysoQ0ZHLnNpYmxpbmdOYW1lfHwnc2libGluZyBkYXNoYm9h
cmQnKSsnIGRhc2hib2FyZDwvYT4g4oCUIGl0cyBvd24gcGFnZSBzaG93cyBpdHMgb3duIHRocmVl
IHNlcnZlcnMuJzt9CmRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdjb21tYW5kcy1pbnRybycpLnRl
eHRDb250ZW50PSdDb21tYW5kcyBnbyB0aHJvdWdoIHRoZSBkb21pbmFudCBCdWdodWIgT3JjaGVz
dHJhdG9yIG9uIHBvcnQgJytDRkcuZG9taW5hbnRPcmNoZXN0cmF0b3JQb3J0KycuIE5vdGhpbmcg
aXMgc2VudCB1bnRpbCB5b3UgcHJlc3MgRGlzcGF0Y2guJzsKZG9jdW1lbnQuZ2V0RWxlbWVudEJ5
SWQoJ2Fib3V0LWludHJvJykudGV4dENvbnRlbnQ9J1RoZSBhZ2VudC1kYXNoYm9hcmQgc2Vydmlj
ZSBmb3IgQlVHV09STEQsIHNob3dpbmcgJytDRkcubmFtZSsnICgnK0NGRy5yb2xlKycpIG9ubHk6
IGl0cyBCdWdodWIgT3JjaGVzdHJhdG9yLCB1bmVsZXZhdGVkIFVCSSBNQ1Agc2VydmVyIGFuZCB1
bmVsZXZhdGVkIFVDSSBNQ1Agc2VydmVyIOKAlCB0aHJlZSBzZXJ2ZXJzLCBsaXZlIG9uIHRoZSBT
ZXJ2aWNlcyB0YWIuIFRoZSBzaWJsaW5nIHByb2plY3QgaGFzIGl0cyBvd24gZGFzaGJvYXJkIHBh
Z2UgZm9yIGl0cyBvd24gdGhyZWUuJzsKY29uc3Qgc3RhdGU9e307IC8vIGtleSAtPiB7c3RhdHVz
OidjaGVja2luZyd8J29ubGluZSd8J3VucmVhY2hhYmxlJyxkZXRhaWwsY2hlY2tlZEF0LG1zfQps
ZXQgdGltZXI9bnVsbDsKCmZ1bmN0aW9uIHJlbmRlcigpewogY29uc3QgaG9zdD1kb2N1bWVudC5n
ZXRFbGVtZW50QnlJZCgncHJvamVjdHMnKTtob3N0LmlubmVySFRNTD0nJzsKIGZvcihjb25zdCBw
IG9mIFBST0pFQ1RTKXsKICBjb25zdCBzZWM9ZG9jdW1lbnQuY3JlYXRlRWxlbWVudCgnZGl2Jyk7
c2VjLmNsYXNzTmFtZT0ncHJvamVjdCc7CiAgc2VjLmlubmVySFRNTD1gPGgzPiR7cC5uYW1lfTxz
cGFuIGNsYXNzPSJ0YWcke3Aucm9sZT09PSdzdWJzaWRpYXJ5Jz8nIHN1Yic6Jyd9Ij4ke3Aucm9s
ZS50b1VwcGVyQ2FzZSgpfTwvc3Bhbj48L2gzPjxkaXYgY2xhc3M9Im11dGVkIj4ke3Aubm90ZX08
L2Rpdj5gOwogIGNvbnN0IGdyaWQ9ZG9jdW1lbnQuY3JlYXRlRWxlbWVudCgnZGl2Jyk7Z3JpZC5j
bGFzc05hbWU9J3NlcnZlcnMnOwogIGZvcihjb25zdCBzIG9mIHAuc2VydmVycyl7CiAgIGNvbnN0
IHN0PXN0YXRlW3Mua2V5XXx8e3N0YXR1czonY2hlY2tpbmcnLGRldGFpbDonY2hlY2tpbmfigKYn
fTsKICAgY29uc3QgbGFiZWw9c3Quc3RhdHVzPT09J29ubGluZSc/J09OTElORSc6c3Quc3RhdHVz
PT09J3VucmVhY2hhYmxlJz8nVU5SRUFDSEFCTEUnOidDSEVDS0lOR+KApic7CiAgIGNvbnN0IGNs
cz1zdC5zdGF0dXM9PT0nb25saW5lJz8nb2snOnN0LnN0YXR1cz09PSd1bnJlYWNoYWJsZSc/J2Vy
cic6J3dhcm4nOwogICBjb25zdCBjYXJkPWRvY3VtZW50LmNyZWF0ZUVsZW1lbnQoJ2RpdicpO2Nh
cmQuY2xhc3NOYW1lPSdzZXJ2ZXInO2NhcmQuaWQ9J2NhcmQtJytzLmtleTsKICAgY2FyZC5pbm5l
ckhUTUw9YDxoND48c3BhbiBjbGFzcz0iZG90ICR7c3Quc3RhdHVzfSI+PC9zcGFuPiR7cy5uYW1l
fTwvaDQ+CiAgICA8ZGl2IGNsYXNzPSJwb3J0Ij4ke3MucG9ydH08L2Rpdj4KICAgIDxkaXYgY2xh
c3M9IiR7Y2xzfSI+JHtsYWJlbH08L2Rpdj4KICAgIDxkaXYgY2xhc3M9Im1ldGEiPiR7cy5ub2Rl
fSDCtyAke3MuZWxldmF0aW9ufTxicj4ke3AubmFtZX0gKCR7cC5yb2xlfSk8YnI+R0VUIDEyNy4w
LjAuMToke3MucG9ydH0ke3MucGF0aH08YnI+JHtzdC5kZXRhaWx8fCcnfSR7c3QuY2hlY2tlZEF0
P2A8YnI+Q2hlY2tlZCAke3N0LmNoZWNrZWRBdH0ke3N0Lm1zIT1udWxsP2AgwrcgJHtzdC5tc30g
bXNgOicnfWA6Jyd9PC9kaXY+YDsKICAgZ3JpZC5hcHBlbmRDaGlsZChjYXJkKTsKICB9CiAgc2Vj
LmFwcGVuZENoaWxkKGdyaWQpO2hvc3QuYXBwZW5kQ2hpbGQoc2VjKTsKIH0KIGNvbnN0IG9ubGlu
ZT1BTEwuZmlsdGVyKHM9PihzdGF0ZVtzLmtleV18fHt9KS5zdGF0dXM9PT0nb25saW5lJykubGVu
Z3RoOwogY29uc3QgZG9uZT1BTEwuZmlsdGVyKHM9PnN0YXRlW3Mua2V5XSYmc3RhdGVbcy5rZXld
LnN0YXR1cyE9PSdjaGVja2luZycpLmxlbmd0aDsKIGRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdz
dW1tYXJ5JykuaW5uZXJIVE1MPWRvbmU8QUxMLmxlbmd0aAogID9gQ2hlY2tpbmcgdGhlIHRocmVl
IHNlcnZlcnPigKYgKCR7ZG9uZX0gb2YgMyBhbnN3ZXJlZClgCiAgOmA8c3Ryb25nIGNsYXNzPSIk
e29ubGluZT09PTM/J29rJzpvbmxpbmU+MD8nd2Fybic6J2Vycid9Ij4ke29ubGluZX0gb2YgMyBz
ZXJ2ZXJzIG9ubGluZTwvc3Ryb25nPiA8c3BhbiBjbGFzcz0ibXV0ZWQiPmZvciAke0NGRy5uYW1l
fTwvc3Bhbj5gOwp9CmFzeW5jIGZ1bmN0aW9uIHByb2JlKHVybCxvcHRzLHRpbWVvdXRNcyl7CiBj
b25zdCBjdHJsPW5ldyBBYm9ydENvbnRyb2xsZXIoKTtjb25zdCB0PXNldFRpbWVvdXQoKCk9PmN0
cmwuYWJvcnQoKSx0aW1lb3V0TXMpOwogdHJ5e3JldHVybiBhd2FpdCBmZXRjaCh1cmwsey4uLm9w
dHMsc2lnbmFsOmN0cmwuc2lnbmFsLGNhY2hlOiduby1zdG9yZSd9KTt9CiBmaW5hbGx5e2NsZWFy
VGltZW91dCh0KTt9Cn0KYXN5bmMgZnVuY3Rpb24gY2hlY2socyl7CiBjb25zdCBzdGFydGVkPXBl
cmZvcm1hbmNlLm5vdygpO2NvbnN0IHVybD1gaHR0cDovLzEyNy4wLjAuMToke3MucG9ydH0ke3Mu
cGF0aH1gOwogY29uc3QgZmluaXNoPShzdGF0dXMsZGV0YWlsKT0+e3N0YXRlW3Mua2V5XT17c3Rh
dHVzLGRldGFpbCxjaGVja2VkQXQ6bmV3IERhdGUoKS50b0xvY2FsZVRpbWVTdHJpbmcoJ2VuLUdC
JyksbXM6TWF0aC5yb3VuZChwZXJmb3JtYW5jZS5ub3coKS1zdGFydGVkKX07cmVuZGVyKCk7fTsK
IHRyeXsKICBjb25zdCByZXM9YXdhaXQgcHJvYmUodXJsLHt9LDI1MDApOwogIGlmKCFyZXMub2sp
dGhyb3cgbmV3IEVycm9yKCdIVFRQICcrcmVzLnN0YXR1cyk7CiAgbGV0IGRldGFpbD0ncmVzcG9u
ZGluZyc7CiAgdHJ5e2NvbnN0IGQ9YXdhaXQgcmVzLmpzb24oKTtkZXRhaWw9ZC5zdGF0dXN8fGQu
aGVhbHRofHxkLnNlcnZpY2V8fCdyZXNwb25kaW5nJzt9Y2F0Y2goZSl7Lyogbm9uLUpTT04gaGVh
bHRoIGlzIHN0aWxsIGEgcmVzcG9uc2UgKi99CiAgZmluaXNoKCdvbmxpbmUnLGRldGFpbCk7CiB9
Y2F0Y2goZSl7CiAgLyogQ09SUyBmYWxsYmFjazogYSBsaXZlIHNlcnZlciB3aXRob3V0IENPUlMg
aGVhZGVycyBibG9ja3MgdGhlCiAgICAgcmVhZGFibGUgZmV0Y2ggYWJvdmUsIGJ1dCBhbiBvcGFx
dWUgbm8tY29ycyBwcm9iZSBzdGlsbCByZXNvbHZlcy4KICAgICBBIGRlYWQgcG9ydCByZWplY3Rz
IGJvdGguICovCiAgdHJ5e2F3YWl0IHByb2JlKHVybCx7bW9kZTonbm8tY29ycyd9LDI1MDApO2Zp
bmlzaCgnb25saW5lJywncmVzcG9uZGluZyAob3BhcXVlIOKAlCBubyBDT1JTIGhlYWRlcnMpJyk7
fQogIGNhdGNoKGUyKXtmaW5pc2goJ3VucmVhY2hhYmxlJywnbm90IHJ1bm5pbmcgaGVyZScpO30K
IH0KfQphc3luYyBmdW5jdGlvbiBwb2xsQWxsKCl7CiBmb3IoY29uc3QgcyBvZiBBTEwpaWYoIXN0
YXRlW3Mua2V5XSlzdGF0ZVtzLmtleV09e3N0YXR1czonY2hlY2tpbmcnLGRldGFpbDonY2hlY2tp
bmfigKYnfTsKIHJlbmRlcigpOwogYXdhaXQgUHJvbWlzZS5hbGwoQUxMLm1hcChjaGVjaykpOwog
ZG9jdW1lbnQuZ2V0RWxlbWVudEJ5SWQoJ2xhc3QtY2hlY2tlZCcpLnRleHRDb250ZW50PSdMYXN0
IGNoZWNrZWQ6ICcrbmV3IERhdGUoKS50b0xvY2FsZVRpbWVTdHJpbmcoJ2VuLUdCJyk7Cn0KZnVu
Y3Rpb24gc2V0SW50ZXJ2YWxNcyh2KXsKIGlmKHRpbWVyKWNsZWFySW50ZXJ2YWwodGltZXIpO3Rp
bWVyPW51bGw7CiBjb25zdCBtcz1wYXJzZUludCh2LDEwKTtpZihtcz4wKXRpbWVyPXNldEludGVy
dmFsKHBvbGxBbGwsbXMpOwp9CmZ1bmN0aW9uIHNob3dUYWIoaWQsZXZ0KXtkb2N1bWVudC5xdWVy
eVNlbGVjdG9yQWxsKCcudGFiJykuZm9yRWFjaCh0PT50LmNsYXNzTGlzdC5yZW1vdmUoJ2FjdGl2
ZScpKTtkb2N1bWVudC5xdWVyeVNlbGVjdG9yQWxsKCcucGFuZWwnKS5mb3JFYWNoKHA9PnAuY2xh
c3NMaXN0LnJlbW92ZSgnYWN0aXZlJykpO2V2dC50YXJnZXQuY2xhc3NMaXN0LmFkZCgnYWN0aXZl
Jyk7ZG9jdW1lbnQuZ2V0RWxlbWVudEJ5SWQoaWQpLmNsYXNzTGlzdC5hZGQoJ2FjdGl2ZScpO2lm
KGlkPT09J3NlcnZpY2VzJylwb2xsQWxsKCk7fQphc3luYyBmdW5jdGlvbiBkaXNwYXRjaENvbW1h
bmQoKXtjb25zdCBhZ2VudD1kb2N1bWVudC5nZXRFbGVtZW50QnlJZCgnY21kLWFnZW50JykudmFs
dWUsYWN0aW9uPWRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdjbWQtYWN0aW9uJykudmFsdWUsbG9n
PWRvY3VtZW50LmdldEVsZW1lbnRCeUlkKCdjbWQtbG9nJyk7bG9nLnRleHRDb250ZW50PSdEaXNw
YXRjaGluZyB2aWEgZG9taW5hbnQgb3JjaGVzdHJhdG9yICgnK0NGRy5kb21pbmFudE9yY2hlc3Ry
YXRvclBvcnQrJynigKYnO3RyeXtjb25zdCByZXM9YXdhaXQgZmV0Y2goJ2h0dHA6Ly8xMjcuMC4w
LjE6JytDRkcuZG9taW5hbnRPcmNoZXN0cmF0b3JQb3J0KycvYWdlbnRzLycrZW5jb2RlVVJJQ29t
cG9uZW50KGFnZW50KSsnL2NvbW1hbmQnLHttZXRob2Q6J1BPU1QnLGhlYWRlcnM6eydDb250ZW50
LVR5cGUnOidhcHBsaWNhdGlvbi9qc29uJ30sYm9keTpKU09OLnN0cmluZ2lmeSh7YWN0aW9uLGNv
cnJlbGF0aW9uSWQ6J2NtZC0nK0RhdGUubm93KCksdGltZXN0YW1wOm5ldyBEYXRlKCkudG9JU09T
dHJpbmcoKX0pfSk7bG9nLnRleHRDb250ZW50PSdTdGF0dXM6ICcrcmVzLnN0YXR1cysnXG4nK2F3
YWl0IHJlcy50ZXh0KCk7fWNhdGNoKGUpe2xvZy50ZXh0Q29udGVudD0nRXJyb3I6ICcrZS5tZXNz
YWdlKydcbklzIHRoZSBkb21pbmFudCBCdWdodWIgT3JjaGVzdHJhdG9yIHJ1bm5pbmcgb24gcG9y
dCA1MDI2Pyc7fX0KcmVuZGVyKCk7cG9sbEFsbCgpO3NldEludGVydmFsTXMoZG9jdW1lbnQuZ2V0
RWxlbWVudEJ5SWQoJ2ludGVydmFsJykudmFsdWUpOwo8L3NjcmlwdD4KPC9ib2R5Pgo8
L2h0bWw+
Cg==
EOF_DASHBOARD_B64_PY
fi

# Per-project dashboard (Douglas, 2026-12-18; PSP 2026-12-19): each
# page shows only its own project's three servers, with sibling link,
# all read from the runtime config at open time — nothing embedded.
_DASH_NAME="$(basename "$PAIR_PARENT")"
# B07 relative triangle: index.html lives in EVERY pair's workspace
# (memory-wall rule, Dbug forensic ruling 2026-12-21; the scenario-
# two parent writes it into every pair, a standalone/root pair
# writes its own), so dashboard/tutorials always link to the index
# beside them. Sibling dashboard hrefs still go up-and-across.
# All hrefs relative (PSP).
_INDEX_HREF="index.html"
if [ "${PAIR_INDEX:-}" = "1" ]; then
    _DASH_SIBLING="bugworld_project_1"; _DASH_HREF="../../bugworld_project_1/dbug/workspace/dashboard.html"
elif [ -n "${PAIR_INDEX:-}" ]; then
    _DASH_SIBLING="$TOP_FOLDER_NAME"; _DASH_HREF="../../../dbug/workspace/dashboard.html"
else
    _DASH_SIBLING=""; _DASH_HREF=""
fi
# PSP + Option B: values go to the runtime config; the relative
# sessions path to it is baked into the dashboard page.
write_runtime_config "$_DASH_NAME" "$_DASH_SIBLING" "$_DASH_HREF"
python3 - "$WORKSPACE_ROOT/dashboard.html" "$_INDEX_HREF" "sessions/$GUID_BA/$ENV_VALUE/config/bugworld-runtime.js" <<'EOF_DASHCFG'
import re, sys
path, index_href, runtime_rel_js = sys.argv[1], sys.argv[2], sys.argv[3]
html = open(path).read()
# Replace the install-time injected config block (which embedded this
# pair's name/role/ports/sibling) with runtime derivation from
# window.BUGWORLD_RUNTIME (Option B sessions path, loaded below).
runtime_cfg = (
  "(function(){var r=window.BUGWORLD_RUNTIME||{};"
  "return {name:r.name||'Bugworld',role:r.role||'',"
  "orchestratorPort:r.orchestratorPort||0,ubiPort:r.ubiPort||0,"
  "uciPort:r.uciPort||0,"
  "dominantOrchestratorPort:r.dominantOrchestratorPort||r.orchestratorPort||0,"
  "siblingName:r.siblingName||'',siblingHref:r.siblingHref||''};})()")
html2 = re.sub(r"/\*BUGWORLD_CONFIG_START\*/.*?/\*BUGWORLD_CONFIG_END\*/",
               runtime_cfg, html, flags=re.S)
assert html2 != html, "dashboard config marker not found"
html2 = html2.replace("config/bugworld-runtime.js", runtime_rel_js)
if runtime_rel_js not in html2:
    html2 = html2.replace("<script>\n'use strict';",
        '<script src="' + runtime_rel_js + '"></script>\n<script>\n\'use strict\';', 1)
# Canonical-table / dispatch literals naming one installation's ports:
# make them schema-generic (year port = Bugworld year ending).
html2 = html2.replace(
  ".bughub orchestrator, canonical (scenario two: 5026 dominant / 5126 subsidiary)",
  ".bughub orchestrator, canonical year port (scenario two: 50<yy> dominant / 51<yy> subsidiary, yy = Bugworld year ending)")
html2 = html2.replace(
  "Is the dominant Bughub Orchestrator running on port 5026?",
  "Is the dominant Bughub Orchestrator running on its runtime-config port?")
html = html2
if "bugworld-triangle-nav" not in html2:
    html2 = html2.replace("</body>", '<p id="bugworld-triangle-nav" style="margin:1rem 0"><a href="' + index_href + '">BUGWORLD Index</a> &middot; <a href="dashboard.html">Dashboard</a> &middot; <a href="tutorials.html">BUGWORLD Tutorials</a></p></body>', 1)
# Grade 0 panel (Dbug 2026-12-19): per unelevated node show grade +
# running/not running, probed live from /health (answering = Grade 0.2
# activated; not answering = Grade 0.1 materialised, not running, e.g.
# no Python yet). The recorded grade lives in the client bugbase
# node_pts.grade. Services (Orchestrator) are NOT graded: running /
# not running only. Static text already states Grade 0 / 0.1 / not
# running so the page is truthful before/without JavaScript probing.
if "grade0-panel" not in html2:
    panel = (
      '<section id="grade0-panel" style="margin:1rem 0;padding:1rem;border:1px solid #30363d;border-radius:10px">'
      '<h2>Grade 0 &mdash; unelevated nodes (pre-foundation, not admin_role)</h2>'
      '<p>Grade 0 = registered in the client bugbase; Grade 0.1 = materialised '
      '(server.py written at its PTS) but not running; Grade 0.2 = registered + '
      'materialised + activated (server verified running). Grades 1/2/3 are '
      'admin_role only. Services are not graded.</p>'
      '<p>UNELEVATED_UBI: <strong id="grade0-ubi">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>'
      '<p>UNELEVATED_UCI: <strong id="grade0-uci">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>'
      '<p>Orchestrator service (not graded): <strong id="grade0-orch">checking&hellip;</strong></p>'
      '<p>If a server is not running (for example Python is not installed yet), '
      'the node stays safely at Grade 0.1. See <a href="tutorials.html">BUGWORLD '
      'Tutorials</a> &mdash; Grade 0 / no Python / opening a terminal &mdash; for '
      'copy-paste next steps.</p>'
      '<script>(function(){'
      'async function probe(port,path){if(!port)return false;try{var r=await fetch("http://127.0.0.1:"+port+path);return r.ok;}catch(e){try{await fetch("http://127.0.0.1:"+port+path,{mode:"no-cors"});return true;}catch(e2){return false;}}}'
      'async function node(id,port){var el=document.getElementById(id);if(!el)return;'
      'el.textContent=(await probe(port,"/health"))?"Grade 0.2 \u2014 running (activated, health verified)":"Grade 0.1 \u2014 not running (materialised; see tutorials.html)";}'
      'async function svc(id,port){var el=document.getElementById(id);if(!el)return;'
      'el.textContent=(await probe(port,"/bughub/v1/health"))?"running":"not running";}'
      'var R=window.BUGWORLD_RUNTIME||{};'
      'function refresh(){node("grade0-ubi",R.ubiPort||(R.ports&&R.ports.unelevated_ubi));node("grade0-uci",R.uciPort||(R.ports&&R.ports.unelevated_uci));svc("grade0-orch",R.orchestratorPort||(R.ports&&R.ports.orchestrator)||R.dominantOrchestratorPort||(R.instances&&R.instances[0]&&R.instances[0].orchestrator_port));}'
      'refresh();setInterval(refresh,5000);})();</script></section>')
    html2 = html2.replace("</body>", panel + "</body>", 1)
open(path, "w").write(html2)
print("OK dashboard: ports/name/role from " + runtime_rel_js + " at runtime (Option B sessions path baked in)")
EOF_DASHCFG
log_ok "Dashboard written (per-project, own three servers): $WORKSPACE_ROOT/dashboard.html"
write_tutorials_page "$WORKSPACE_ROOT/tutorials.html" "$_INDEX_HREF"

log_section "Writing the safety journal (a note of what this run did, so it can be undone if needed)"
mkdir -p "$(dirname "$JOURNAL_PATH")"
write_journal "in_progress" "$BUGHUB_CREATED" false false false
log_ok "Safety journal written: $JOURNAL_PATH"

log_section "Making the locked vault for your secret codes, and the public record (which holds only your public tenancy code)"
# Master vault, schema v3 (Dbug 2026-12-21 evening: explicit
# bugworld_year plus safety_lock/bug_switch Booleans, both true;
# protocol_version retained for compatibility; no GUID_D/E/F yet).
write_new_file "$MASTER_VAULT_PATH" 1 <<EOF_VAULT
{
  "schema_version": 3,
  "created_at": "$TIMESTAMP_ISO",
  "GUID_A": "$GUID_A",
  "GUID_B": "$GUID_B",
  "GUID_C": "$GUID_C",
  "GUID_BA": "$GUID_BA",
  "GUID_CA": "$GUID_CA",
  "environment": "$ENV_VALUE",
  "bugworld_year": $BUGWORLD_YEAR,
  "safety_lock": true,
  "bug_switch": true,
  "protocol_version": "$PROTOCOL_VERSION",
  "client_user_name": "$USER_NAME_JSON",
  "client_profile_schema_version": 1,
  "peer_mode_enabled": false
}
EOF_VAULT

# Dated public record, schema v1 (port of initialize_ipo_regime.ps1).
write_new_file "$PUBLIC_RECORD_PATH" 0 <<EOF_PUBLIC
{
  "schema_version": 1,
  "created_at": "$TIMESTAMP_ISO",
  "GUID_BA": "$GUID_BA",
  "environment": "$ENV_VALUE",
  "protocol_version": "$PROTOCOL_VERSION",
  "peer_mode_enabled": false
}
EOF_PUBLIC

log_section "Making your tenancy's session folders"
# GUID_CA pointer, schema v1 (port of initialize_ipo_regime.ps1).
write_new_file "$GUID_CA_POINTER_PATH" 0 <<EOF_GUIDCA
{
  "schema_version": 1,
  "GUID_CA": "$GUID_CA",
  "created_at": "$TIMESTAMP_ISO"
}
EOF_GUIDCA

# Peer-channel identity, schema v2 (port of initialize_ipo_regime.ps1).
# Placed in the BA session config per the scaffold (A-07, OPEN-05).
# listen_port is the real (DBPA-resolved) unelevated UBI port;
# peer_mode_enabled false: peer mode is disabled. dbug_root is
# RELATIVE (Dbug forensic ruling 2026-12-21): identity.json sits in
# dbug/workspace/sessions/<GUID_BA>/<ENV>/config, five levels below
# dbug/, so "../../../../.." resolves to dbug/ in any transplant.
# (The safety journal's dbug_root is unchanged - not ruled.)
write_new_file "$IDENTITY_PATH" 0 <<EOF_IDENTITY
{
  "schema_version": 2,
  "machine_name": "$MACHINE_NAME",
  "guid_ba": "$GUID_BA",
  "guid_ca": "$GUID_CA",
  "environment": "$ENV_VALUE",
  "protocol_version": "$PROTOCOL_VERSION",
  "dbug_root": "../../../../..",
  "listen_host": "127.0.0.1",
  "listen_port": $UBI_PORT,
  "peer_mode_enabled": false,
  "created_at": "$TIMESTAMP_ISO",
  "updated_at": "$TIMESTAMP_ISO"
}
EOF_IDENTITY

log_section "Making your profile and the checklist"
# Client profile, schema v1 (port of initialize_ipo_regime.ps1).
write_new_file "$CLIENT_PROFILE_PATH" 0 <<EOF_PROFILE
{
  "schema_version": 1,
  "created_at": "$TIMESTAMP_ISO",
  "user_name": "$USER_NAME_JSON",
  "display_name": "$USER_NAME_JSON",
  "dbug_display_name": "$DBUG_DISPLAY_NAME_JSON",
  "admin_display_name": "$ADMIN_DISPLAY_NAME_JSON",
  "theme": "dark",
  "preferences": {
    "notifications": true
  }
}
EOF_PROFILE

# IPO validator / ATA state (Dbug forensic ruling 2026-12-21):
# ata_state.json holds {} (valid empty JSON object), not zero bytes;
# its EXISTENCE is the pre-foundation marker. The scaffold places
# ata_state.json in BOTH session configs.
write_new_file "$IPO_VALIDATOR_BA_PATH" 0 <<'EOF_ATA_BA'
{}
EOF_ATA_BA
write_new_file "$IPO_VALIDATOR_CA_PATH" 0 <<'EOF_ATA_CA'
{}
EOF_ATA_CA
log_ok "Done: your tenancy's folders, secret codes and profile are made. Next: the control service's folders and files."

# ---------------------------------------------------------------------------
# STEP 3 — MATERIALIZE .bughub (R-07 step 3; scaffold layout + A-04/A-05)
#   config/bughub.json (year_port 2026 under orchestrator; shape settled for this phase, OPEN-04)
#   .archive/downloads/ (immutable provenance, SPAS-13)
#   db/bugbase.db (A-04; created with the initialize_bughub.ps1 schema)
#   logs/, runtime/ (A-05)
#   runtime/bugbase-schema.sql, runtime/initialize-bugbase.js,
#   runtime/initialize-bugbase.json (ports of initialize_bughub.ps1)
#   runtime/seed-ipo-bootstrap-lease.js (NEW in v2: seeds the 5005 lease)
#   runtime/record-pts.js (NEW in v2: records the PTS in node_pts)
#   src/service.manifest.json, src/package.json, src/config.js, src/database.js, src/logger.js, src/portAllocator.js,
#   src/routes/*.js, src/serviceFactory.js, src/main.js
#   (ports of build_bughub_orchestrator.ps1; adaptations A-01/A-02/A-03)
#   NOTE: the scaffold says src/main.ts (OPEN-03); this draft writes
#   JavaScript main.js and does not invent a TypeScript rewrite.
# ---------------------------------------------------------------------------
log_section "Step 3 of 6 - Making the control service's folders"
make_dir "$BUGHUB_ROOT"
make_dir "$BUGHUB_CONFIG_ROOT"
make_dir "$BUGHUB_DB_ROOT"
make_dir "$BUGHUB_LOGS_ROOT"
make_dir "$BUGHUB_RUNTIME_ROOT"
make_dir "$BUGHUB_ARCHIVE_ROOT"
make_dir "$BUGHUB_ARCHIVE_DOWNLOADS_ROOT"
make_dir "$BUGHUB_SRC_ROOT"
make_dir "$BUGHUB_SRC_ROUTES_ROOT"
make_dir "$BUGHUB_SRC_ARCHIVE_ROOT"

log_section "Writing the control service's settings"
# config/bughub.json — NO script in the set writes this file (OPEN-04).
# v2 shape: the live v1 layout (orchestrator block with year_port and
# rollover, primary_bugworld block) plus the fields the ported
# orchestrator's config.js requires (machine_name, database.driver,
# control.listen_host/listen_port/api_prefix,
# port_doctrine.secondary_lease_range_start/end). year_port now sits
# under orchestrator, as in the live file and the v2-candidate, instead
# of at the top level. The rollover instant is the real one from the
# live file (2027-02-06T00:00:00Z), not the candidate's placeholder.
# port_doctrine also records the settled anchors (UCI 2004, UBI 2005).
# schema_version stays 1: this file follows the live v1 layout; the
# v2-candidate's schema_version 2 describes a different, unadopted shape
# (UCI 2002 pre-swap, UBI 2008, peer_api 2007, placeholder instant).
write_new_file "$BUGHUB_CONFIG_PATH" 0 <<EOF_BUGHUBJSON

{
  "schema_version": 1,
  "machine_name": "$MACHINE_NAME",
  "orchestrator": {
    "year_port": $BUGWORLD_YEAR,
    "rollover": {
      "new_year_port": 2027,
      "iso_instant": "2027-02-06T15:56:07.253000Z",
      "prior_year_port": 2026, "fork_mode": "$FORK_MODE",
      "source": "local_config",
      "grace_days": 7
    },
    "legacy_fallback_port": 19001,
    "port_class": "machine_control_plane"
  },
  "database": {
    "driver": "node:sqlite"
  },
  "control": {
    "listen_host": "127.0.0.1",
    "listen_port": $ORCHESTRATOR_PORT,
    "api_prefix": "/bughub/v1"
  },
  "port_doctrine": {
    "fork_mode": "$FORK_MODE",
    "pair_index": ${PAIR_INDEX:-null},
    "seniority": "${SENIORITY:-root}",
    "hierarchy_role": "$HIERARCHY_ROLE",
    "seniority_rank": $SENIORITY_RANK,
    "dominant_bughub_root": "$DOMINANT_BUGHUB_ROOT",
    "dominant_orchestrator_port": $DOMINANT_ORCHESTRATOR_PORT_JSON,
    "parent_bughub_root": $PARENT_BUGHUB_ROOT_JSON,
    "central_hub": $([ "$HIERARCHY_ROLE" = "dominant" ] && echo true || echo false),
    "orchestrator_port": $ORCHESTRATOR_PORT,
    "unelevated_ubi_port": $UBI_PORT,
    "dbpa_bump": 10000, "bugworld_year": $BUGWORLD_YEAR, "orchestrator_year_ending": ${ORCH_YEAR_ENDING:-26},
    "cells": {"direction": "downward", "max_cells": 5, "tens_digits": [9,8,7,6,5], "zero_port_reserved": true},
    "secondary_lease_range_start": null,
    "secondary_lease_range_end": null,
    "unpromoted_uci_port": 2004,
    "unpromoted_ubi_port": 2005
  },
  "hierarchy": $HIERARCHY_JSON,
  "canonical_services": $CANONICAL_SERVICES_JSON,
  "primary_bugworld": {
    "uniqueness_check": true,
    "root": "$DBUG_ROOT",
    "authenticity_check": true
  }
}
EOF_BUGHUBJSON

# .bughub/config.json generated from the inline transition table.
cat > "$BUGHUB_ROOT/config.json" <<EOF_CONFIGJSON
{
  "bugworld_year": $BUGWORLD_YEAR,
  "orchestrator_ending": $ORCH_YEAR_ENDING,
  "transition_instant": "${TRANSITION_INSTANT:-}",
  "next_transition": "${NEXT_TRANSITION:-}",
  "fork_mode": "$FORK_MODE",
  "pair_index": ${PAIR_INDEX:-null},
  "orchestrator_port": $ORCHESTRATOR_PORT,
  "unelevated_ubi_port": $UBI_PORT,
  "hierarchy": $HIERARCHY_JSON,
  "canonical_services": $CANONICAL_SERVICES_JSON
}
EOF_CONFIGJSON

log_section "Writing the control service's database plan"
# Bugbase schema — port of New-BughubSchemaFile (initialize_bughub.ps1),
# with the v2 corrections: bugworld_instances follows the live database
# shape (OPEN-12, fixed), port_allocations carries block_id, and the
# UCI anchor in the machine registry insert is 2004, the settled
# post-swap value (OPEN-10; the .ps1 wrote the pre-swap 2002).
write_new_file "$SCHEMA_PATH" 0 <<'EOF_SCHEMA'
PRAGMA journal_mode = WAL;
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS machine_registry (
    machine_id TEXT PRIMARY KEY,
    machine_name TEXT NOT NULL,
    bughub_root TEXT NOT NULL,
    database_path TEXT NOT NULL,
    first_foundation_start INTEGER NOT NULL,
    first_foundation_end INTEGER NOT NULL,
    second_foundation_start INTEGER NOT NULL,
    second_foundation_end INTEGER NOT NULL,
    machine_control_start INTEGER NOT NULL,
    machine_control_end INTEGER NOT NULL,
    unpromoted_uci_port INTEGER NOT NULL,
    unpromoted_ubi_port INTEGER NOT NULL,
    bughub_control_port INTEGER NOT NULL,
    schema_version INTEGER NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS bugworld_instances (
    instance_id TEXT PRIMARY KEY,
    instance_name TEXT NOT NULL,
    root_path TEXT NOT NULL UNIQUE,
    is_primary INTEGER NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1)),
    guid_ba TEXT,
    guid_ca TEXT,
    status TEXT NOT NULL DEFAULT 'registered',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    workspace_root TEXT,
    protocol_version TEXT,
    health TEXT DEFAULT 'unknown',
    registered_at TEXT,
    last_heartbeat_at TEXT,
    deregistered_at TEXT
);

CREATE TABLE IF NOT EXISTS port_allocations (
    allocation_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    service_name TEXT NOT NULL,
    port INTEGER NOT NULL UNIQUE,
    protocol TEXT NOT NULL DEFAULT 'tcp',
    allocation_mode TEXT NOT NULL,
    lease_state TEXT NOT NULL DEFAULT 'active',
    allocated_at TEXT NOT NULL,
    released_at TEXT,
    block_id TEXT,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE TABLE IF NOT EXISTS port_allocation_blocks (
    block_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    start_port INTEGER NOT NULL,
    end_port INTEGER NOT NULL,
    service_count INTEGER NOT NULL,
    allocation_mode TEXT NOT NULL,
    lease_state TEXT NOT NULL DEFAULT 'active',
    allocated_at TEXT NOT NULL,
    released_at TEXT,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE TABLE IF NOT EXISTS orchestration_links (
    link_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    local_orchestrator_port INTEGER NOT NULL,
    bughub_endpoint TEXT NOT NULL,
    connection_state TEXT NOT NULL DEFAULT 'disconnected',
    last_seen_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE TABLE IF NOT EXISTS lifecycle_events (
    event_id TEXT PRIMARY KEY,
    instance_id TEXT,
    event_type TEXT NOT NULL,
    event_status TEXT NOT NULL DEFAULT 'recorded',
    payload_json TEXT,
    created_at TEXT NOT NULL,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE TABLE IF NOT EXISTS port_reservations (
    reservation_id TEXT PRIMARY KEY,
    range_start INTEGER NOT NULL,
    range_end INTEGER NOT NULL,
    scope TEXT NOT NULL,
    owner TEXT NOT NULL,
    authority TEXT NOT NULL,
    reason TEXT NOT NULL,
    reserved_at TEXT NOT NULL,
    released_at TEXT,
    UNIQUE (range_start, range_end, scope)
);

CREATE TABLE IF NOT EXISTS node_pts (
    pts_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    node_base_name TEXT NOT NULL,
    node_classification TEXT NOT NULL,
    pts_type TEXT NOT NULL CHECK (pts_type IN ('UCI', 'UBI', 'OTHER')),
    pts_path TEXT NOT NULL UNIQUE,
    materialization_state TEXT NOT NULL DEFAULT 'not_materialized' CHECK (materialization_state IN ('not_materialized', 'materialized', 'materialization_failed')),
    materialized_at TEXT,
    grade TEXT NOT NULL DEFAULT '0',
    node_role TEXT,
    elevation TEXT NOT NULL DEFAULT 'unelevated',
    grade_checked_at TEXT,
    grade_evidence TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE TABLE IF NOT EXISTS mcp_activations (
    activation_id TEXT PRIMARY KEY,
    pts_id TEXT NOT NULL,
    activation_service_name TEXT NOT NULL,
    activation_service_port INTEGER NOT NULL,
    health_endpoint TEXT NOT NULL,
    underlying_node TEXT NOT NULL,
    process_id INTEGER,
    started_at TEXT NOT NULL,
    readiness_state TEXT NOT NULL DEFAULT 'activating' CHECK (readiness_state IN ('activating', 'ready', 'failed', 'stopped')),
    health_state TEXT NOT NULL DEFAULT 'unknown' CHECK (health_state IN ('unknown', 'not_materialized', 'materialized_not_ready', 'activating', 'healthy', 'failed', 'stopped')),
    last_health_checked_at TEXT,
    last_heartbeat_at TEXT,
    stopped_at TEXT,
    stop_kind TEXT,
    state TEXT,
    FOREIGN KEY (pts_id) REFERENCES node_pts (pts_id)
);

CREATE TABLE IF NOT EXISTS cassette_provenance (
    provenance_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    cassette_name TEXT NOT NULL,
    cassette_version TEXT NOT NULL,
    cassette_sha256 TEXT NOT NULL,
    cassette_path TEXT NOT NULL,
    grammar_version TEXT NOT NULL,
    inserted_at TEXT,
    loaded_at TEXT,
    load_state TEXT NOT NULL DEFAULT 'created' CHECK (load_state IN ('created', 'validated', 'inserted', 'loaded', 'failed', 'retired')),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE TABLE IF NOT EXISTS acquisition_artifacts (
    artifact_id TEXT PRIMARY KEY,
    instance_id TEXT,
    artifact_name TEXT NOT NULL,
    artifact_version TEXT NOT NULL,
    platform TEXT NOT NULL,
    repository TEXT NOT NULL,
    release_tag TEXT NOT NULL,
    commit_sha TEXT NOT NULL,
    archive_sha256 TEXT NOT NULL,
    signature_verified INTEGER NOT NULL DEFAULT 0 CHECK (signature_verified IN (0, 1)),
    incoming_path TEXT NOT NULL,
    verified_path TEXT NOT NULL,
    downloaded_at TEXT NOT NULL,
    verified_at TEXT NOT NULL,
    retention_policy TEXT NOT NULL DEFAULT 'retain_provenance_indefinitely',
    FOREIGN KEY (instance_id) REFERENCES acquisition_artifacts (artifact_id)
);

CREATE TABLE IF NOT EXISTS acquisition_provenance_archive (
    provenance_id TEXT PRIMARY KEY,
    artifact_id TEXT NOT NULL,
    archive_record_path TEXT NOT NULL UNIQUE,
    recorded_at TEXT NOT NULL,
    FOREIGN KEY (artifact_id) REFERENCES acquisition_artifacts (artifact_id)
);

CREATE TABLE IF NOT EXISTS early_ipo_gates (
    gate_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    gate_name TEXT NOT NULL,
    required_state TEXT NOT NULL,
    observed_state TEXT NOT NULL,
    passed INTEGER NOT NULL CHECK (passed IN (0, 1)),
    checked_at TEXT NOT NULL,
    details_json TEXT,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE INDEX IF NOT EXISTS idx_port_allocations_instance ON port_allocations (instance_id);
CREATE INDEX IF NOT EXISTS idx_port_allocations_port ON port_allocations (port);
CREATE INDEX IF NOT EXISTS idx_port_allocation_blocks_instance ON port_allocation_blocks (instance_id);
CREATE INDEX IF NOT EXISTS idx_orchestration_links_instance ON orchestration_links (instance_id);
CREATE INDEX IF NOT EXISTS idx_lifecycle_events_instance ON lifecycle_events (instance_id);
CREATE INDEX IF NOT EXISTS idx_node_pts_type ON node_pts (instance_id, pts_type);
CREATE INDEX IF NOT EXISTS idx_mcp_activations_service ON mcp_activations (activation_service_name, activation_service_port);

INSERT INTO port_reservations (reservation_id, range_start, range_end, scope, owner, authority, reason, reserved_at)
VALUES
    ('spas-0000-series', 0, 999, 'spas_hardcoded', 'First System groups and pre-millennial PTS', 'SPAS', 'Hard-coded SPAS allocation; protected from BUGHUB leasing.', datetime('now')),
    ('spas-1000-series', 1000, 1999, 'spas_hardcoded', 'First System millennial PTS', 'SPAS', 'Hard-coded SPAS allocation; protected from BUGHUB leasing.', datetime('now')),
    ('spas-2000-ff', 2001, 2009, 'spas_hardcoded', 'First Foundation', 'SPAS', 'Canonical BUGWORLD services.', datetime('now')),
    ('spas-2000-sf', 2011, 2019, 'spas_hardcoded', 'Second Foundation', 'SPAS', 'Canonical BUGWORLD services.', datetime('now')),
    ('spas-2000-machine', 2020, 2029, 'spas_hardcoded', 'Machine Control Plane', 'SPAS', 'Includes .bughub orchestrator (2026). UCI and UBI are First Foundation identity anchors at ports 2004 and 2005.', datetime('now')),
    ('spas-3000-series', 3000, 3999, 'spas_cassette', 'Optional Third System PTS', 'CASSETTE', 'Cassette-managed SPAS allocation; protected from BUGHUB leasing.', datetime('now')),
    ('spas-4000-series', 4000, 4999, 'spas_hardcoded', 'Promoted clients, admin triad, and DSA promoted allocations', 'SPAS', 'Hard-coded SPAS allocation; protected from BUGHUB leasing.', datetime('now')),
    ('bughub-secondary-lease-pool', 5000, 5999, 'bughub_secondary_lease', 'Custom applications; client reserved; not SPAS', 'BUGHUB', 'Initial BUGHUB secondary BUGWORLD dynamic lease pool.', datetime('now')),
    ('spas-6000-series', 6000, 6999, 'spas_cassette', 'SAL nodes', 'CASSETTE', 'Cassette-managed SPAS allocation; protected from BUGHUB leasing.', datetime('now')),
    ('spas-7000-series', 7000, 7999, 'spas_cassette', 'NCZ unpromoted PTS', 'CASSETTE', 'Cassette-managed SPAS allocation; protected from BUGHUB leasing.', datetime('now')),
    ('spas-8000-series', 8000, 8999, 'spas_cassette', 'NCZ promoted APTS', 'CASSETTE', 'Cassette-managed SPAS allocation; protected from BUGHUB leasing.', datetime('now')),
    ('spas-9000-series', 9000, 9999, 'spas_cassette', 'HAL nodes', 'CASSETTE', 'Cassette-managed SPAS allocation; protected from BUGHUB leasing.', datetime('now'));
EOF_SCHEMA

# Node initializer — verbatim port of New-BughubInitializerFile
# (initialize_bughub.ps1). Creates the machine database if it does not
# exist; refuses to overwrite an existing database.
write_new_file "$INITIALIZER_PATH" 0 <<'EOF_INITJS'
'use strict';
const { DatabaseSync } = require('node:sqlite');
const fs = require('node:fs');
const configPath = process.argv[2];

function fail(message) { console.error('FATAL ' + message); process.exit(1); }
function info(message) { console.log('INFO ' + message); }
function ok(message) { console.log('OK ' + message); }

try {
    if (!configPath) fail('Configuration path was not supplied.');
    if (!fs.existsSync(configPath)) fail('Configuration file not found: ' + configPath);
    const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
    if (!config.databasePath) fail('Configuration is missing databasePath.');
    if (!config.schemaPath) fail('Configuration is missing schemaPath.');
    if (!config.machineName) fail('Configuration is missing machineName.');
    if (!config.bughubRoot) fail('Configuration is missing bughubRoot.');
    if (fs.existsSync(config.databasePath)) {
        console.log('WARN Database already exists: ' + config.databasePath);
        console.log('WARN This initializer will not overwrite or alter the existing database.');
        process.exit(0);
    }
    if (!fs.existsSync(config.schemaPath)) fail('Schema file not found: ' + config.schemaPath);

    info('Creating machine database: ' + config.databasePath);
    const database = new DatabaseSync(config.databasePath);
    database.exec(fs.readFileSync(config.schemaPath, 'utf8'));

    const insertMachine = database.prepare([
        'INSERT INTO machine_registry (machine_id, machine_name, bughub_root, database_path,',
        'first_foundation_start, first_foundation_end, second_foundation_start, second_foundation_end,',
        'machine_control_start, machine_control_end, unpromoted_uci_port, unpromoted_ubi_port, bughub_control_port,',
        'schema_version, created_at, updated_at) VALUES (',
        'lower(hex(randomblob(16))), ?, ?, ?, 2001, 2009, 2011, 2019, 2020, 2029, 2004, 2005, 2026, 1, datetime(\'now\'), datetime(\'now\'))'
    ].join('\n'));

    insertMachine.run(config.machineName, config.bughubRoot, config.databasePath);

    const tables = database.prepare('SELECT name FROM sqlite_master WHERE type = \'table\' ORDER BY name').all();
    for (const table of tables) info('Table created: ' + table.name);

    const registry = database.prepare([
        'SELECT machine_name, bughub_root, first_foundation_start, first_foundation_end,',
        'second_foundation_start, second_foundation_end, machine_control_start, machine_control_end,',
        'unpromoted_uci_port, unpromoted_ubi_port, bughub_control_port, schema_version FROM machine_registry'
    ].join('\n')).get();

    ok('Machine registry created.');
    ok('Machine name: ' + registry.machine_name);
    ok('First Foundation range: ' + registry.first_foundation_start + '-' + registry.first_foundation_end);
    ok('Second Foundation range: ' + registry.second_foundation_start + '-' + registry.second_foundation_end);
    ok('Machine Control range: ' + registry.machine_control_start + '-' + registry.machine_control_end);
    ok('UCI identity anchor: activate-client-node at port ' + registry.unpromoted_uci_port);
    ok('UBI identity anchor: activate-bugworld-node at port ' + registry.unpromoted_ubi_port);
    ok('Machine Control: .bughub orchestrator at port ' + registry.bughub_control_port);
    ok('Database schema version: ' + registry.schema_version);
    ok('No BUGWORLD instances were created, started, stopped, or modified.');
    database.close();
} catch (error) {
    fail(error && error.message ? error.message : String(error));
}
EOF_INITJS

# Initializer config - port of New-BughubConfigFile (initialize_bughub.ps1),
# with databasePath under db/ (A-04) instead of the .bughub root.
# One-shot helper input (2026-12-21): written fresh every run (parity
# with the .ps1 Write-TextFile; a stale copy must never be reused)
# and deleted once the database step below has succeeded.
mkdir -p "$(dirname "$INITIALIZER_CONFIG_PATH")"
cat > "$INITIALIZER_CONFIG_PATH" <<EOF_INITJSON
{
  "databasePath": "$BUGHUB_DB_PATH",
  "schemaPath": "$SCHEMA_PATH",
  "machineName": "$MACHINE_NAME",
  "bughubRoot": "$BUGHUB_ROOT"
}
EOF_INITJSON

log_section "Writing the bootstrap-lease seeder and the PTS recorder"
# runtime/seed-ipo-bootstrap-lease.js — NEW in v2 (OPEN-14, Douglas's
# ruling 2026-12-07 ~21:22 GMT; v2 working draft "UBI on the leased
# 5005"). Records the prior lease agreement for the UBI bootstrap port
# (5005) in the machine database: the PRIMARY instance row, one block
# row for cell 5000-5009 (mode ipo_bootstrap), one allocation row for
# port 5005, and one lifecycle_events row. Idempotent: if port 5005
# already holds an active lease, it leaves it alone.
write_generated_file "$SEED_SCRIPT_PATH" <<'EOF_SEEDJS'
'use strict';

// seed-ipo-bootstrap-lease.js — NEW in v2.
//
// Records the prior lease agreement for the UBI bootstrap port (5005)
// in the machine database, from the beginning of the installation
// (Douglas's ruling, 2026-12-07 ~21:22 GMT; v2 working draft:
// "UBI on the leased 5005").
//
// What it writes, in one transaction:
//   - the PRIMARY instance row in bugworld_instances (if not already
//     there; matched by root_path, so a re-run reuses the existing row)
//   - one block row in port_allocation_blocks for cell 5000-5009,
//     allocation_mode 'ipo_bootstrap', lease_state 'active'
//   - one row in port_allocations for port 5005, service 'ubi-bootstrap',
//     mode 'ipo_bootstrap', lease_state 'active', carrying the block_id
//   - one row in lifecycle_events, event_type 'ipo_bootstrap_lease_seeded'
//
// The block mode 'ipo_bootstrap' is admin-p's suggestion (2026-12-07
// ~21:30 GMT), not a ruling; it marks this lease as the bootstrap
// lease so it is never confused with an ordinary secondary lease.
// The lease is released in one transaction when UBI moves to 2005 or
// the test ends (a later step, not this script).
//
// Idempotent: if port 5005 already holds an active lease, the script
// leaves it alone and exits 0. It also adds the block_id column and the
// instance-registry columns if they are missing (the same migration the
// real database.js performs), so it works against an older database.
//
// Usage: node seed-ipo-bootstrap-lease.js <config.json>
// Config: databasePath, instanceId, instanceName, rootPath,
// workspaceRoot, guidBa, guidCa, protocolVersion.

const { DatabaseSync } = require('node:sqlite');
const fs = require('node:fs');
const crypto = require('node:crypto');

function fail(message) { console.error('FATAL ' + message); process.exit(1); }
function info(message) { console.log('INFO ' + message); }
function ok(message) { console.log('OK ' + message); }

function ensureColumn(database, tableName, columnName, columnDefinition) {
    const columns = database.prepare(`
        PRAGMA table_info(${tableName})
    `).all().map(column => column.name);

    if (!columns.includes(columnName)) {
        database.exec(`
            ALTER TABLE ${tableName}
            ADD COLUMN ${columnName} ${columnDefinition}
        `);
    }
}

const configPath = process.argv[2];

if (!configPath) fail('Configuration path was not supplied.');
if (!fs.existsSync(configPath)) fail('Configuration file not found: ' + configPath);

const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));

for (const key of ['databasePath', 'instanceId', 'instanceName', 'rootPath', 'workspaceRoot', 'guidBa', 'guidCa', 'protocolVersion']) {
    if (!config[key]) fail('Configuration is missing ' + key + '.');
}

const database = new DatabaseSync(config.databasePath);

database.exec('PRAGMA foreign_keys = ON;');

// Make sure the columns this seed needs exist (same migration as the
// real database.js; harmless if they already exist).
ensureColumn(database, 'port_allocations', 'block_id', 'TEXT');
ensureColumn(database, 'bugworld_instances', 'guid_ba', 'TEXT');
ensureColumn(database, 'bugworld_instances', 'guid_ca', 'TEXT');
ensureColumn(database, 'bugworld_instances', 'workspace_root', 'TEXT');
ensureColumn(database, 'bugworld_instances', 'protocol_version', 'TEXT');
ensureColumn(database, 'bugworld_instances', 'health', "TEXT DEFAULT 'unknown'");
ensureColumn(database, 'bugworld_instances', 'registered_at', 'TEXT');
ensureColumn(database, 'bugworld_instances', 'last_heartbeat_at', 'TEXT');
ensureColumn(database, 'bugworld_instances', 'deregistered_at', 'TEXT');

// RUN4 (2026-12-20): seed BOTH bootstrap leases - unelevated UBI
// (canonical 2005 / ending 05) and unelevated UCI (canonical 2004 /
// ending 04, config.uciPort, default ubiPort-1) - in the same cell
// block. Idempotent per port: an existing active lease is left alone
// and only the missing port is seeded.
const seedPorts = [
    { port: Number(config.ubiPort), service: 'ubi-bootstrap', label: 'UBI' },
    { port: Number(config.uciPort || (Number(config.ubiPort) - 1)), service: 'uci-bootstrap', label: 'UCI' }
].filter((entry, index, all) => entry.port > 0 && all.findIndex(e => e.port === entry.port) === index);
const existingByPort = new Map();
for (const entry of seedPorts) {
    const row = database.prepare(`
        SELECT allocation_id, block_id
        FROM port_allocations
        WHERE port = ?
          AND lease_state = 'active'
    `).get(entry.port);
    if (row) {
        existingByPort.set(entry.port, row);
        console.log('WARN Port ' + entry.port + ' (' + entry.label + ') already has an active lease (block ' + row.block_id + '); leaving it alone.');
    }
}
const missingPorts = seedPorts.filter(entry => !existingByPort.has(entry.port));
if (!missingPorts.length) {
    database.close();
    process.exit(0);
}
const now = new Date().toISOString();
let blockId = null;
for (const row of existingByPort.values()) { if (row.block_id) { blockId = row.block_id; break; } }
const reuseBlock = Boolean(blockId);
if (!blockId) blockId = crypto.randomUUID();
database.exec('BEGIN');
try {
    database.prepare(`
        INSERT OR IGNORE INTO bugworld_instances (
            instance_id, instance_name, root_path, workspace_root,
            guid_ba, guid_ca, protocol_version,
            is_primary, status, health,
            created_at, updated_at, registered_at, last_heartbeat_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, 0, 'registered', 'unknown', ?, ?, ?, ?)
    `).run(
        config.instanceId, config.instanceName, config.rootPath,
        config.workspaceRoot, config.guidBa, config.guidCa,
        config.protocolVersion, now, now, now, now
    );
    const instanceRow = database.prepare(`
        SELECT instance_id FROM bugworld_instances WHERE root_path = ?
    `).get(config.rootPath);
    const instanceId = instanceRow.instance_id;
    if (!reuseBlock) {
        const cellStart = Math.floor(seedPorts[0].port / 10) * 10;
        database.prepare(`
            INSERT INTO port_allocation_blocks (
                block_id, instance_id, start_port, end_port,
                service_count, allocation_mode, lease_state, allocated_at
            ) VALUES (?, ?, ?, ?, ?, 'ipo_bootstrap', 'active', ?)
        `).run(blockId, instanceId, cellStart, cellStart + 9, seedPorts.length, now);
    }
    for (const entry of missingPorts) {
        database.prepare(`
            INSERT INTO port_allocations (
                allocation_id, instance_id, service_name, port, protocol,
                allocation_mode, lease_state, allocated_at, block_id
            ) VALUES (?, ?, ?, ?, 'tcp', 'ipo_bootstrap', 'active', ?, ?)
        `).run(crypto.randomUUID(), instanceId, entry.service, entry.port, now, blockId);
    }
    database.prepare(`
        INSERT INTO lifecycle_events (
            event_id, instance_id, event_type, event_status, payload_json, created_at
        ) VALUES (?, ?, 'ipo_bootstrap_lease_seeded', 'recorded', ?, ?)
    `).run(
        crypto.randomUUID(), instanceId,
        JSON.stringify({ block_id: blockId, ports: missingPorts.map(e => e.port), ubi_port: seedPorts[0].port, uci_port: seedPorts.length > 1 ? seedPorts[1].port : null, pair_index: config.pairIndex, fork_mode: config.forkMode, allocation_mode: 'ipo_bootstrap' }),
        now
    );
    database.exec('COMMIT');
}
catch (error) {
    database.exec('ROLLBACK');
    fail(error.message);
}
for (const entry of missingPorts) {
    ok('IPO bootstrap lease seeded for ' + entry.label + ' port ' + entry.port + ' (block ' + blockId + ').');
    info('Port ' + entry.port + ' is held for the unelevated ' + entry.label + ' server.');
}
database.close();
EOF_SEEDJS

# runtime/record-pts.js — NEW in v2 (OPEN-15, partial). Records the
# materialized UBI PTS in the node_pts table. Idempotent: if the PTS
# path is already recorded, it leaves it alone. mcp_activations is
# recorded by server.py itself on bind, with heartbeat (OPEN-28
# resolved 2026-12-16), not here.
write_generated_file "$RECORD_PTS_SCRIPT_PATH" <<'EOF_RECORDPTSJS'
'use strict';
// record-pts.js — records an unelevated node's PTS + Grade 0 state in
// node_pts (OPEN-15 partial; Grade 0 Dbug 2026-12-19). Idempotent
// upsert by pts_path: re-recording updates grade/materialisation
// instead of leaving a stale row. Migration: ALTER TABLE adds grade /
// node_role / elevation / grade_checked_at / grade_evidence when an
// older node_pts table already exists. Grade is TEXT: '0' registered,
// '0.1' materialised, '0.2' activated+verified running. Grades 1/2/3
// are admin_role only and are never written here.
// Usage: node record-pts.js <config.json>
// Config: databasePath, instanceId, nodeBaseName, nodeClassification,
// ptsPath, ptsType ('UBI'|'UCI'), nodeRole, grade, gradeEvidence.
const { DatabaseSync } = require('node:sqlite');
const fs = require('node:fs');
const crypto = require('node:crypto');
function fail(m){ console.error('FATAL '+m); process.exit(1); }
const configPath = process.argv[2];
if (!configPath) fail('Configuration path was not supplied.');
if (!fs.existsSync(configPath)) fail('Configuration file not found: '+configPath);
const config = JSON.parse(fs.readFileSync(configPath,'utf8'));
for (const k of ['databasePath','instanceId','nodeBaseName','nodeClassification','ptsPath'])
  if (!config[k]) fail('Configuration is missing '+k+'.');
const ptsType = config.ptsType || 'UBI';
const grade = String(config.grade ?? '0.1');
if (!['0','0.1','0.2'].includes(grade)) fail('Grade 0 family only here (0, 0.1, 0.2); got '+grade);
const matState = grade === '0' ? 'not_materialized' : 'materialized';
const now = new Date().toISOString();
const db = new DatabaseSync(config.databasePath);
db.exec('PRAGMA foreign_keys = ON;');
const cols = db.prepare("PRAGMA table_info(node_pts)").all().map(r=>r.name);
for (const [name,def] of [['grade',"TEXT NOT NULL DEFAULT '0'"],['node_role','TEXT'],
    ['elevation',"TEXT NOT NULL DEFAULT 'unelevated'"],['grade_checked_at','TEXT'],['grade_evidence','TEXT']])
  if (!cols.includes(name)) db.exec(`ALTER TABLE node_pts ADD COLUMN ${name} ${def}`);
// Repair/overwrite (RUN4): resolve fresh run instanceId to the
// existing instance row reused by root_path (seed), else node_pts FK fails.
let resolvedInstanceId = config.instanceId;
try {
  const instCols = db.prepare('PRAGMA table_info(bugworld_instances)').all();
  if (instCols.length && !db.prepare('SELECT instance_id FROM bugworld_instances WHERE instance_id=?').get(config.instanceId)) {
    let row = null;
    if (config.rootPath) row = db.prepare('SELECT instance_id FROM bugworld_instances WHERE root_path=?').get(config.rootPath);
    if (!row) row = db.prepare('SELECT instance_id FROM bugworld_instances ORDER BY created_at LIMIT 1').get();
    if (row) resolvedInstanceId = row.instance_id;
  }
} catch (e) { }
const existing = db.prepare('SELECT pts_id FROM node_pts WHERE pts_path = ?').get(config.ptsPath);
if (existing) {
  db.prepare(`UPDATE node_pts SET grade=?, node_role=?, elevation='unelevated',
    materialization_state=?, materialized_at=CASE WHEN ?='materialized' THEN COALESCE(materialized_at,?) ELSE materialized_at END,
    grade_checked_at=?, grade_evidence=?, updated_at=? WHERE pts_path=?`)
    .run(grade, config.nodeRole||null, matState, matState, now, now, config.gradeEvidence||null, now, config.ptsPath);
  console.log(`OK PTS grade updated: ${ptsType} grade ${grade} ${config.ptsPath}`);
} else {
  db.prepare(`INSERT INTO node_pts (pts_id, instance_id, node_base_name, node_classification,
      pts_type, pts_path, materialization_state, materialized_at, grade, node_role,
      elevation, grade_checked_at, grade_evidence, created_at, updated_at)
    VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`)
    .run(crypto.randomUUID(), resolvedInstanceId, config.nodeBaseName, config.nodeClassification,
      ptsType, config.ptsPath, matState, matState==='materialized'?now:null, grade,
      config.nodeRole||null, 'unelevated', now, config.gradeEvidence||null, now, now);
  console.log(`OK PTS recorded: ${ptsType} grade ${grade} ${config.ptsPath}`);
}
db.close();
EOF_RECORDPTSJS

log_section "Setting up the control service's database"
if [ ! -e "$BUGHUB_DB_PATH" ]; then
    node "$INITIALIZER_PATH" "$INITIALIZER_CONFIG_PATH" || log_fatal "The control service's database could not be set up. Please look at the lines just above this message, then run the installer again. If it fails a second time, stop and ask for help — do not delete anything by hand."
    [ -e "$BUGHUB_DB_PATH" ] || log_fatal "The control service's database file was expected at $BUGHUB_DB_PATH but is not there. Please run the installer again. If it fails a second time, stop and ask for help — do not delete anything by hand."
    log_ok "Machine database: $BUGHUB_DB_PATH"
else
    log_warn "Database already exists: $BUGHUB_DB_PATH"
fi
# One-shot helper input cleanup (2026-12-21): initialize-bugbase.json
# holds absolute paths and is only an input to the helper above, so
# it is deleted once that step has succeeded (or was not needed). On
# failure log_fatal exits first and the file remains for diagnosis;
# a retry rewrites it fresh. Same rule for the seed/record-pts
# inputs below. delete-in-progress.json is NOT one-shot installer
# input: it is the delete marker supervise honours, semantics
# unchanged.
rm -f -- "$INITIALIZER_CONFIG_PATH"

log_section "Recording the bootstrap leases for UBI port $UBI_PORT and UCI port $((UBI_PORT - 1)) (canonical 2004)"
# The prior lease agreement for the UBI bootstrap port, hard-coded into
# the machine database from the beginning (Douglas's ruling 2026-12-07
# ~21:22 GMT; v2 working draft: "UBI on the leased 5005"). The seed
# config is written fresh on every run with plain cat (not
# write_new_file): it holds this run's GUID_BA/GUID_CA, and an old copy
# must never be reused.
cat > "$SEED_CONFIG_PATH" <<EOF_SEEDJSON
{
  "databasePath": "$BUGHUB_DB_PATH",
  "instanceId": "$INSTANCE_ID",
  "instanceName": "PRIMARY",
  "rootPath": "$DBUG_ROOT",
  "workspaceRoot": "$WORKSPACE_ROOT",
  "guidBa": "$GUID_BA",
  "guidCa": "$GUID_CA",
  "protocolVersion": "$PROTOCOL_VERSION",
  "ubiPort": $UBI_PORT,
  "uciPort": $((UBI_PORT - 1)),
  "pairIndex": ${PAIR_INDEX:-null},
  "forkMode": "$FORK_MODE"
}
EOF_SEEDJSON
chmod 600 "$SEED_CONFIG_PATH"
node "$SEED_SCRIPT_PATH" "$SEED_CONFIG_PATH" || log_fatal "The bootstrap lease for port $UBI_PORT could not be recorded. Please look at the lines just above this message, then run the installer again. If it fails a second time, stop and ask for help."
rm -f -- "$SEED_CONFIG_PATH"
log_ok "Bootstrap leases recorded for UBI port $UBI_PORT and UCI port $((UBI_PORT - 1)) (one-shot seed input deleted)."

# Hierarchy declaration in bugbase.db (design decision, NOT confirmed):
# this pair's role/rank/dominant/parent plus the canonical services map
# mirrored to this pair's hundred-block. Idempotent.
python3 - "$BUGHUB_DB_PATH" "$HIERARCHY_JSON" "$CANONICAL_SERVICES_JSON" \
    "$FORK_MODE" "${PAIR_INDEX:-}" "${SENIORITY:-root}" <<'EOF_HIERDB' || log_fatal "The hierarchy declaration could not be recorded in $BUGHUB_DB_PATH. Please look at the lines just above."
import json, sqlite3, sys, datetime
db_path, hier, canon, fork, pair, seniority = sys.argv[1:7]
h, c = json.loads(hier), json.loads(canon)
db = sqlite3.connect(db_path)
db.executescript('''
CREATE TABLE IF NOT EXISTS hierarchy_declaration (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    design_status TEXT NOT NULL, role TEXT NOT NULL,
    seniority_rank INTEGER NOT NULL, central_hub INTEGER NOT NULL,
    dominant_bughub_root TEXT, dominant_orchestrator_port INTEGER,
    parent_bughub_root TEXT, parent_orchestrator_port INTEGER,
    project_root TEXT, top_folder_name TEXT, total_instances INTEGER,
    fork_mode TEXT, pair_index INTEGER, seniority TEXT,
    declared_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS canonical_service_ports (
    offset INTEGER NOT NULL, port INTEGER NOT NULL, name TEXT NOT NULL,
    emergency_reserved INTEGER NOT NULL, base INTEGER NOT NULL,
    PRIMARY KEY (base, offset));
''')
db.execute("INSERT OR REPLACE INTO hierarchy_declaration VALUES (1,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
    (h["design_status"], h["role"], h["seniority_rank"], 1 if h["central_hub"] else 0,
     h["dominant_bughub_root"], h["dominant_orchestrator_port"],
     h["parent_bughub_root"], h["parent_orchestrator_port"],
     h["project_root"], h["top_folder_name"], h["total_instances"],
     fork, int(pair) if pair else None, seniority,
     datetime.datetime.now(datetime.timezone.utc).isoformat()))
db.executemany("INSERT OR REPLACE INTO canonical_service_ports VALUES (?,?,?,?,?)",
    [(s["offset"], s["port"], s["name"], 1 if s["emergency_reserved"] else 0, c["base"])
     for s in c["services"]])
db.commit(); db.close()
print("OK Hierarchy declared in bugbase.db: role=%s rank=%s dominant=%s" % (h["role"], h["seniority_rank"], h["dominant_bughub_root"]))
EOF_HIERDB

# Session bugbase.db (scaffold: BA session db/ holds bugbase.db; OPEN-02).
# Created with the same schema, WITHOUT a machine_registry row: this is a
# session database, not a machine database. Its intended contents are
# PENDING LOCK.
if [ ! -e "$SESSION_DB_PATH" ]; then
    node -e "const {DatabaseSync}=require('node:sqlite');const fs=require('node:fs');const db=new DatabaseSync(process.argv[1]);db.exec(fs.readFileSync(process.argv[2],'utf8'));db.close();" "$SESSION_DB_PATH" "$SCHEMA_PATH" || log_fatal "Your tenancy's database could not be set up at $SESSION_DB_PATH. Please run the installer again. If it fails a second time, stop and ask for help — do not delete anything by hand."
    log_ok "Session database: $SESSION_DB_PATH"
else
    log_warn "Session database already exists: $SESSION_DB_PATH"
fi
# Bugworld-fork state (Dbug 2026-12-21 evening): year + safety lock +
# bug switch live on the Bugworld side, so a client reset cannot lose
# them. Idempotent singleton row; initialize records both switches on.
node -e "const {DatabaseSync}=require('node:sqlite');const db=new DatabaseSync(process.argv[1]);const year=Number(process.argv[2]);db.exec('CREATE TABLE IF NOT EXISTS bugworld_state (id INTEGER PRIMARY KEY CHECK (id = 1), bugworld_year INTEGER NOT NULL, safety_lock INTEGER NOT NULL CHECK (safety_lock IN (0,1)), bug_switch INTEGER NOT NULL CHECK (bug_switch IN (0,1)), recorded_at TEXT NOT NULL)');const cols=db.prepare('PRAGMA table_info(bugworld_state)').all().map(r=>r.name);for(const [n,d] of [['bugworld_year','INTEGER NOT NULL DEFAULT 2026'],['safety_lock','INTEGER NOT NULL DEFAULT 1'],['bug_switch','INTEGER NOT NULL DEFAULT 1'],['recorded_at','TEXT NOT NULL DEFAULT \'\'']]){if(!cols.includes(n))db.exec('ALTER TABLE bugworld_state ADD COLUMN '+n+' '+d);}db.prepare('INSERT OR REPLACE INTO bugworld_state (id,bugworld_year,safety_lock,bug_switch,recorded_at) VALUES (1,?,1,1,?)').run(year,new Date().toISOString());db.close();" "$SESSION_DB_PATH" "$BUGWORLD_YEAR" || log_fatal "Bugworld state could not be recorded in $SESSION_DB_PATH."
log_ok "Bugworld state recorded (year $BUGWORLD_YEAR, safety_lock on, bug_switch on): $SESSION_DB_PATH"

log_section "Writing the control service's description file"
# service.manifest.json — port of build_bughub_orchestrator.ps1, adapted:
# listen_port 19001 -> 2026 (A-01); entry "src/main.js" -> "main.js"
# because the manifest sits in src/ in this layout (A-02).
# INSTALL LOCATION (Douglas, 2026-12-10): the manifest below carries
# the database path as a literal. Only point it at the CHOSEN control
# folder if this file was just made — never rewrite a file that already
# exists (R-10). The .ps1 does the same .Replace; the bash draft never
# did, so an alternative-location install used to keep the old path.
_manifest_existed=false
[ -e "$BUGHUB_SRC_ROOT/service.manifest.json" ] && _manifest_existed=true
write_new_file "$BUGHUB_SRC_ROOT/service.manifest.json" 0 <<'EOF_MANIFEST'
{
  "schema_version": 1,
  "name": "bughub-orchestrator",
  "scope": "machine",
  "language": "javascript",
  "entry": "main.js",
  "listen_host": "127.0.0.1",
  "listen_port": null,
  "listen_port_source": "PSP cascade/runtime config: .bughub/config/bughub.json control.listen_port (dbug/workspace/sessions/<GUID_BA>/<ENV>/config/bugworld_runtime.json ports.orchestrator)",
  "port_class": "machine_control_plane",
  "health_path": "/bughub/v1/health",
  "api_prefix": "/bughub/v1",
  "database": {
    "scope": "machine",
    "path": "../db/bugbase.db",
    "path_source": "relative to this manifest (src/); PSP cascade derives the pair root",
    "driver": "node:sqlite"
  },
  "logging": "winston-daily-rotate",
  "dependencies": []
}
EOF_MANIFEST
# PSP: manifest stays generic (no port/absolute path written into it).

log_section "Writing the control service's package list"
# package.json — port of build_bughub_orchestrator.ps1, adapted (A-02):
# scripts are "node main.js" / "node main.js --dry-run" because the
# service root is src/ itself in the scaffold layout.
write_new_file "$BUGHUB_SRC_ROOT/package.json" 0 <<'EOF_PACKAGE'
{
  "name": "bughub-orchestrator",
  "version": "0.1.0",
  "private": true,
  "type": "commonjs",
  "engines": {
    "node": ">=22.5.0"
  },
  "scripts": {
    "start": "node main.js",
    "dry-run": "node main.js --dry-run"
  },
  "dependencies": {}
}
EOF_PACKAGE

# defaults.json removed (Dbug 2026-12-21 evening): it was a stale
# duplicate; only allocation_modes was read, now derived in config.js
# from portAllocator constants. Remove a stale copy left by an
# old-layout install, and src/config only if it is then empty.
if [ -f "$BUGHUB_SRC_ROOT/config/defaults.json" ]; then
    rm -f -- "$BUGHUB_SRC_ROOT/config/defaults.json"
    log_ok "Stale src/config/defaults.json removed (allocation_modes now derived from portAllocator constants)."
fi
rmdir "$BUGHUB_SRC_ROOT/config" 2>/dev/null || true

log_section "Writing the control service's settings reader"
# src/config.js — port of build_bughub_orchestrator.ps1, adapted (A-02, A-03):
# BUGHUB_ROOT default 'C:\.bughub' -> '$HOME/.bughub'; service root
# is <bughub>/src, not <bughub>/services/orchestrator.
# INSTALL LOCATION (Douglas, 2026-12-10): the fallback path below is a
# literal for the usual place. Point it at the CHOSEN control folder
# only if this file was just made — never rewrite one that already
# exists (R-10). At run time the BUGHUB_ROOT setting (exported in
# Step 4) is used first, so the fallback is only a safety net — but it
# must still name the right folder. The .ps1 does the same .Replace.
_configjs_existed=false
[ -e "$BUGHUB_SRC_ROOT/config.js" ] && _configjs_existed=true
write_generated_file "$BUGHUB_SRC_ROOT/config.js" <<'EOF_CONFIGJS'
'use strict';

const fs = require('node:fs');
const path = require('node:path');
const { ALLOCATION_MODE, MAX_SERVICES_PER_INSTANCE } = require('./portAllocator');

function readJsonFile(filePath) {
    if (!fs.existsSync(filePath)) {
        return null;
    }

    return JSON.parse(fs.readFileSync(filePath, 'utf8'));
}

// PSP cascade (Portable Services Principle of Bugworld): this file is
// generic. The .bughub root is derived from this file's own location
// (src/config.js -> ../) unless BUGHUB_ROOT overrides; GUID_BA / ENV /
// GUID_CA / Bugworld year come from the runtime config beside it
// (../dbug/workspace/sessions/<GUID_BA>/<ENV>/config/
// bugworld_runtime.json; Option B, Dbug 2026-12-21 - no
// dbug/workspace/config directory) cross-checked by
// cascade: secrets-file presence (existence only) ->
// sessions/<GUID_BA>/<ENV>/config/guid_ca.json ->
// sessions/<GUID_CA>/<ENV>/config/ata_state.json existence. A copy
// transplanted into another Bugworld resolves that Bugworld's values.
function findRuntime(workspace, hint) {
  // Option B (Dbug 2026-12-21): authoritative runtime config lives at
  // sessions/<GUID_BA>/<ENV>/config/bugworld_runtime.json; there is no
  // dbug/workspace/config directory. A reader that does not know
  // GUID_BA scans sessions/*/*/config/, preferring a hint match
  // (own guid base, or this pair's Orchestrator port), then the
  // newest file (a repair writes a fresh session). The pre-rename
  // bugworld-runtime.json name and the pre-Option-B
  // workspace/config location are read-only legacy fallbacks.
  hint = hint || {};
  if (hint.beside) {
    for (const name of ['bugworld_runtime.json', 'bugworld-runtime.json']) {
      const beside = readJsonFile(path.join(hint.beside, name));
      if (beside) return beside;
    }
  }
  const sessions = path.join(workspace, 'sessions');
  const cands = [];
  if (fs.existsSync(sessions)) {
    for (const b of fs.readdirSync(sessions)) {
      const bDir = path.join(sessions, b);
      let envs = [];
      try { if (!fs.statSync(bDir).isDirectory()) continue; envs = fs.readdirSync(bDir); } catch (e) { continue; }
      for (const e of envs) {
        for (const name of ['bugworld_runtime.json', 'bugworld-runtime.json']) {
          const p = path.join(bDir, e, 'config', name);
          const data = readJsonFile(p);
          if (data) { let m = 0; try { m = fs.statSync(p).mtimeMs; } catch (err) {} cands.push({ p, data, m }); }
        }
      }
    }
  }
  if (cands.length) {
    cands.sort((a, b) => a.m - b.m);
    for (let i = cands.length - 1; i >= 0; i--) {  // newest hint match
      const c = cands[i];
      if (hint.base && (c.data.guid_ba === hint.base || c.data.guid_ca === hint.base)
          && (!hint.env || String(c.data.env) === String(hint.env))) return c.data;
      if (hint.orchPort && c.data.ports && Number(c.data.ports.orchestrator) === Number(hint.orchPort)) return c.data;
    }
    return cands[cands.length - 1].data;
  }
  // Legacy pre-Option-B location + pre-rename name (read-only).
  return readJsonFile(path.join(workspace, 'config', 'bugworld-runtime.json')) || {};
}
function pspCascade(bughubRoot) {
    const pairRoot = path.dirname(bughubRoot);
    const workspace = path.join(pairRoot, 'dbug', 'workspace');
    const secretsPresent = fs.existsSync(path.join(
        workspace, '.secrets', 'bugworld_session_vault.json'));
    const machine = readJsonFile(path.join(
        bughubRoot, 'config', 'bughub.json')) || {};
    const runtime = findRuntime(workspace, {
        orchPort: machine.control && machine.control.listen_port });
    // Runtime config first (RUN4 repair fix: stale sessions may remain).
    let guidBa = runtime.guid_ba || null, env = runtime.env || null, guidCa = runtime.guid_ca || null;
    const sessions = path.join(workspace, 'sessions');
    if (!guidCa && fs.existsSync(sessions)) {
        outer: for (const b of fs.readdirSync(sessions).sort()) {
            const bDir = path.join(sessions, b);
            if (!fs.statSync(bDir).isDirectory()) continue;
            for (const e of fs.readdirSync(bDir).sort()) {
                const data = readJsonFile(path.join(bDir, e, 'config', 'guid_ca.json'));
                if (data && data.GUID_CA) { guidBa = b; env = e; guidCa = data.GUID_CA; break outer; }
            }
        }
    }
    if (!guidCa) { guidBa = runtime.guid_ba || null; guidCa = runtime.guid_ca || null; env = runtime.env || null; }
    const ataStatePresent = (guidCa && env !== null) ? fs.existsSync(path.join(
        workspace, 'sessions', guidCa, String(env), 'config', 'ata_state.json')) : false;
    return { pairRoot, secretsPresent, guidBa, guidCa,
             env: env === null ? null : String(env),
             bugworldYear: runtime.bugworld_year || null,
             ataStatePresent, runtime };
}

function resolveConfig() {
    const bughubRoot = process.env.BUGHUB_ROOT || path.resolve(__dirname, '..');
    const psp = pspCascade(bughubRoot);
    const configPath = path.join(bughubRoot, 'config', 'bughub.json');
    const machineConfig = readJsonFile(configPath);

    if (!machineConfig) {
        throw new Error(`BUGHUB machine configuration not found: ${configPath}`);
    }

    const databasePath = path.join(bughubRoot, 'db', 'bugbase.db');

    if (!fs.existsSync(databasePath)) {
        throw new Error(`BUGHUB machine database not found: ${databasePath}`);
    }

    return {
        schemaVersion: 1,
        serviceName: 'bughub-orchestrator',
        scope: 'machine',
        bughubRoot,
        configPath,
        machineName: machineConfig.machine_name,
        databasePath,
        databaseDriver: machineConfig.database.driver,
        listenHost: machineConfig.control.listen_host,
        listenPort: machineConfig.control.listen_port,
        apiPrefix: machineConfig.control.api_prefix,
        pairIndex: machineConfig.port_doctrine.pair_index,
        seniority: machineConfig.port_doctrine.seniority,
        hierarchy: machineConfig.hierarchy || null,
        hierarchyRole: machineConfig.port_doctrine.hierarchy_role || null,
        seniorityRank: machineConfig.port_doctrine.seniority_rank,
        centralHub: machineConfig.port_doctrine.central_hub === true,
        dominantBughubRoot: machineConfig.port_doctrine.dominant_bughub_root || null,
        dominantOrchestratorPort: machineConfig.port_doctrine.dominant_orchestrator_port || null,
        canonicalServices: machineConfig.canonical_services || null,
        unelevatedUbiPort: machineConfig.port_doctrine.unelevated_ubi_port,
        orchestratorPort: machineConfig.control.listen_port,
        secondaryLeaseRangeStart: null,
        secondaryLeaseRangeEnd: null,
        allocationModes: { [ALLOCATION_MODE]: MAX_SERVICES_PER_INSTANCE },
        psp,
        guidBa: psp.guidBa, guidCa: psp.guidCa, env: psp.env,
        bugworldYear: psp.bugworldYear,
        dryRun: process.argv.includes('--dry-run')
    };
}

module.exports = {
    resolveConfig,
    pspCascade
};
EOF_CONFIGJS
# PSP: no absolute path is written into config.js; it derives its root.

log_section "Writing the control service's database file"
# src/database.js — port of the REAL file (workspace/user/files/database.js),
# including migrateInstanceRegistry: the eight instance-registry columns
# are added if missing, so the database matches the live shape even if
# it was created by an older schema (Q2).
write_new_file "$BUGHUB_SRC_ROOT/database.js" 0 <<'EOF_DATABASEJS'
'use strict';

const { DatabaseSync } = require('node:sqlite');


function ensureColumn(database, tableName, columnName, columnDefinition) {
    const columns = database.prepare(`
        PRAGMA table_info(${tableName})
    `).all().map(column => column.name);

    if (!columns.includes(columnName)) {
        database.exec(`
            ALTER TABLE ${tableName}
            ADD COLUMN ${columnName} ${columnDefinition}
        `);
    }
}


function migrateInstanceRegistry(database) {
    ensureColumn(database, 'bugworld_instances', 'guid_ba', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'guid_ca', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'workspace_root', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'protocol_version', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'health', "TEXT DEFAULT 'unknown'");
    ensureColumn(database, 'bugworld_instances', 'registered_at', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'last_heartbeat_at', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'deregistered_at', 'TEXT');
}


function openDatabase(databasePath) {
    const database = new DatabaseSync(databasePath);


    database.exec('PRAGMA journal_mode = WAL;');
    database.exec('PRAGMA foreign_keys = ON;');


    migrateInstanceRegistry(database);


    return database;
}


module.exports = {
    openDatabase
};
EOF_DATABASEJS

log_section "Writing the control service's log writer"
# src/logger.js — verbatim port of build_bughub_orchestrator.ps1.
write_new_file "$BUGHUB_SRC_ROOT/logger.js" 0 <<'EOF_LOGGERJS'
'use strict';

function createLogger() {
    function write(level, message, metadata = {}) {
        const entry = {
            timestamp: new Date().toISOString(),
            level,
            message,
            ...metadata
        };

        console.log(JSON.stringify(entry));
    }

    return {
        info: (message, metadata) => write('info', message, metadata),
        warn: (message, metadata) => write('warn', message, metadata),
        error: (message, metadata) => write('error', message, metadata)
    };
}

module.exports = {
    createLogger
};
EOF_LOGGERJS

log_section "Writing the control service's port-handling file"
# src/portAllocator.js — port of the REAL file (workspace/user/files/portAllocator.js),
# the cellular allocator (10-port cells, live bind checks, any count 1-1000,
# contiguous rejected). Replaces the draft's contiguous allocator (Q3).
# The real file is the authority: the live database shows cellular rows.
write_generated_file "$BUGHUB_SRC_ROOT/portAllocator.js" <<'EOF_ALLOCATORJS'
'use strict';

/*
 * portAllocator.js -- NEW v2.2 allocator (Dbug ruling 2026-12-20).
 * Merged 2026-12-20 (Dbug approval): M Pro amended allocator
 * (header, bugswitch-control, year range to 2049,
 * topOrchestratorPort/cellsForProject helpers) merged with the
 * Muse Productions scan-cache exclusions (Edge/Chrome/VS Code
 * AppData, B09) and scan root-stats/unknown_truncated handling
 * from the PS1-embedded copy. Existing lease API unchanged.
 *
 * CELL MAP -- five lease cells per project, 45 usable ports each.
 * Project n (bugworld_project_0 .. bugworld_project_9) owns the
 * hundred-block 5000+100n .. 5099+100n. Lease cells (endings):
 *   50-59, 60-69, 70-79, 80-89, 90-99
 * leased downward 90s first. The 0-ending port of each cell
 * (x50, x60, x70, x80, x90) is emergency reserve, never allocated,
 * leaving 9 usable ports per cell, 45 per project.
 *   bugworld_project_0: 5050-5099 cells in block 5000-5099
 *   bugworld_project_1: 5150-5199 cells in block 5100-5199
 *   ... through ...
 *   bugworld_project_9: 5950-5999 cells in block 5900-5999
 * Endings 00-49 of each block are never leased as cells: UCI x04,
 * UBI x05 and the Orchestrator year ending live there.
 *
 * TOP-SENIORITY ORCHESTRATOR -- yearly port = Bugworld year:
 * 2026..2049 (topOrchestratorPort). Bugworld years turn at the
 * precise Chinese New Year new-moon moment, not 1 January;
 * 2026 -> 2027 at 2027-02-06T15:56:07.253000Z (canonical;
 * exact root-find .253204Z, rounded by Dbug ruling 2026-12-19).
 * Subsidiary Orchestrators mirror the year ending in their block
 * (5026/5126/... in 2026). Endings 26-49 stay clear of the lease
 * cells above, which is why cells start at ending 50.
 *
 * PRINCIPLES: PTL Please Tread Lightly; RUP Respect Unknown
 * Processes; PSP Portable Services Principle. This allocator
 * never terminates unrelated/unknown processes.
 *
 * DBPA (Deterministic Bump Port Allocation) scope, Dbug
 * 2026-12-20: if our own canonical port is bound by a stale
 * process we instigated, purge that holder first and bind the
 * canonical port where it is expected -- do not reflexively bump
 * 2005 -> 12005. DBPA +10,000 is for foreign/unresolvable
 * collisions. (Purging is the installer's job, not this file's.)
 */

/*
 * DRAFT v2.2 -- pre-foundation -- Bugworld 2026 -- NOT LOCKED.
 * Hard-lock date: 2026-12-22. Do not deploy over the running
 * .bughub/src/portAllocator.js without Dbug Pro's approval.
 *
 * Design settled by Dbug on 2026-12-16:
 *
 * - At most ten sibling pairs on a machine, in the 5000 series.
 *   Pair n (1-10) binds unelevated UBI 5005+(n-1)*100 and the
 *   Bughub Orchestrator 5026+(n-1)*100:
 *   pair 1: 5005/5026, pair 2: 5105/5126, ... pair 10: 5905/5926.
 * - Those sibling-pair ports are RESERVED. This allocator no longer
 *   has the right to allocate any port in 5000-5999 freely; the old
 *   whole-range (5000-5999) allocation is deprecated.
 * - If a pair's bound ports are occupied, apply the DBPA strategy
 *   (Deterministic Bump Port Allocation): bump by 10,000
 *   (5005 -> 15005 -> 25005), within the real TCP range.
 * - Further allocations to an instance come only through its Bughub
 *   Orchestrator (its immediate neighbour, or deferring to a more
 *   senior Orchestrator; the root/home pair has top seniority), as
 *   leases under that jurisdiction. A lease is a better chance of
 *   no collision, not an absolute guarantee; if a collision still
 *   happens, DBPA applies.
 * - Cells are reused, working DOWN. A cell is 10 ports, tens-aligned,
 *   and the 0-ending port is held in reserve for emergencies and is
 *   never allocated. Within an instance's hundred-block only cells
 *   with tens digit 5-9 may be leased (endings 50-99): five cells (Douglas ruling 2026-12-18; ending 49 reserved for Orchestrator year-port to 5049 in 2049)
 *   maximum, because the years 2026-2031 are reserved (the Bugworld
 *   2026...2031 organisations exist; in Bugworld 2027 the ending
 *   becomes 27, not 26 -- hence working down, away from the years).
 *   Worked example, pair 2 (5105/5126): cells 5190-5199, 5180-5189,
 *   5170-5179, 5160-5169, 5150-5159, in that order.
 *   That's it; don't give any more.
 * - Five cells = 50 ports, 45 usable once the five reserved
 *   0-ending ports are excluded.
 *
 * Everything goes through the Bughub DB, bugbase.db: leases in
 * port_allocation_blocks/port_allocations, reservations in
 * port_reservations, sibling pairs in sibling_pairs, DBPA bumps in
 * port_bumps, and an audit trail in lifecycle_events. Schema
 * additions are drafted in bugbase-schema.v2.2-draft.sql and are
 * also ensured idempotently here so the draft can run against a
 * throwaway copy of the current database.
 *
 * Interface: createPortAllocator(database, config, logger) and the
 * five lease methods keep their original names and response shape
 * ({ status, body }). Changes are listed in
 * portAllocator-v2.2-draft-notes.md; the headline one is that a
 * lease request must now resolve to a pair index (options.pair_index,
 * bugworld_instances.pair_index if that column exists, or
 * config.pairIndex), because cells are leased inside one pair's
 * hundred-block and nowhere else.
 *
 * Hierarchy (Dbug, 2026-12-16): one central hub manages bindings.
 * A .bughub at the root has priority -- top, most senior dominant,
 * "number one boss". Otherwise the bugworld_project_0 (or
 * user-renamed top folder) Orchestrator is most senior dominant.
 * Subsidiary, less-dominant Orchestrators defer directly to the dominant: they
 * answer their own allocations but check up the line, and the
 * dominant leases ports and releases them to avoid collision. A
 * renamed top folder is determined by looking UP (is there a root
 * .bughub / parent pair above?) and INSIDE (are flat
 * bugworld_project_1..9 siblings inside?).
 *
 * Redraft (Dbug, 2026-12-16): scenario two forces a minimum of TWO
 * embedded instances (2-10) -- outer folder renameable, inner exactly
 * bugworld_project_1, the findable marker. Before install and
 * before delete the scripts scan the whole machine (bounded;
 * system dirs excluded; permission errors tolerated; contents
 * verified, never outer name) for the top / port-leasing authority:
 * verified root pair outranks, else the verified scenario-two
 * outer. scanMachineHierarchy below is the same scan for the
 * Orchestrator; it is NOT run on every startup (install/delete run
 * it), so a running Orchestrator never rescans the machine.
 *
 * DESIGN DECISION, FLAGGED, NOT CONFIRMED BY DBUG: seniority
 * declared at install (config/bughub.json port_doctrine, mirrored
 * in bugbase.db) was Muse's proposal. This draft implements it as
 * a declaration that is VERIFIED by the look-up/down filesystem
 * check; the filesystem wins. On a declared-vs-verified mismatch
 * the allocator fails closed (409, no lease) and records the
 * mismatch in bugbase.db, rather than self-promoting to dominant
 * or leasing under a stale declaration. A subsidiary whose
 * dominant is unreachable also fails closed (503, no local lease).
 * Both behaviours need Dbug's ruling before lock.
 */

const crypto = require('node:crypto');
const fs = require('node:fs');
const http = require('node:http');
const https = require('node:https');
const path = require('node:path');

const CELL_SIZE = 10;
const USABLE_PORTS_PER_CELL = 9; // the 0-ending port is emergency reserve
const MAX_PAIRS = 10;
const SCENARIO_TWO_MIN_INSTANCES = 2; // outer + bugworld_project_1 marker
const SCENARIO_TWO_MAX_INSTANCES = 10;
const SERIES_START = 5000;
const SERIES_END = 5999;
const UBI_BASE_PORT = 5005;
const ORCHESTRATOR_BASE_PORT = 5026; // derived: 5000 + Bugworld year ending
const PAIR_STEP = 100;
const CELL_TENS_DIGITS_DOWNWARD = [9, 8, 7, 6, 5]; // five cells, endings 90-99 down to 50-59
const MAX_CELLS_PER_INSTANCE = CELL_TENS_DIGITS_DOWNWARD.length; // five
const MAX_SERVICES_PER_INSTANCE = MAX_CELLS_PER_INSTANCE * USABLE_PORTS_PER_CELL; // 45
const DBPA_BUMP = 10000;
const MAX_TCP_PORT = 65535;
const ALLOCATION_STRATEGY = 'sibling_pair_cellular_downward_v2_2';
const ALLOCATION_MODE = '5x9';
// Bugworld year drives the Orchestrator port ending (5026 in 2026,
// 5027 in 2027, ...). It is NOT derived from the calendar date:
// Bugworld years turn at the Chinese New Year new moon, so the
// year is declared in config (port_doctrine.bugworld_year).
const DEFAULT_BUGWORLD_YEAR = 2026;

/*
 * Canonical root services (Dbug, 2026-12-16). 2000/2010/2020 are
 * emergency-reserved. The Orchestrator port follows the Bugworld
 * year (2026, then 2027, ...); every other allocation is fixed.
 * Scenario-two instances mirror the same offsets in their pair
 * hundred-block (5000-5040, 5100-5140, ... 5900-5940), so e.g.
 * tiangan-core is 5001 in pair 1 and 5101 in pair 2, UBI is
 * 5005/5105, and the Orchestrator is 5026/5126 in Bugworld 2026.
 */
const CANONICAL_SERVICES = [
    { name: 'emergency-reserve-2000', root_port: 2000, emergency_reserve: true },
    { name: 'tiangan-core', root_port: 2001 },
    { name: 'agent-dashboard', root_port: 2002 },
    { name: 'alias-monitor', root_port: 2003 },
    { name: 'uci', root_port: 2004 },
    { name: 'ubi', root_port: 2005 },
    { name: 'script-writer', root_port: 2006 },
    { name: 'peer-api', root_port: 2007 },
    { name: 'bugswitch-control', root_port: 2008 },
    { name: 'first-foundation', root_port: 2009 },
    { name: 'emergency-reserve-2010', root_port: 2010, emergency_reserve: true },
    { name: 'theia-blueprint', root_port: 2011 },
    { name: 'gaia-machine', root_port: 2012 },
    { name: 'operations-report', root_port: 2013 },
    { name: 'encoder-model', root_port: 2014 },
    { name: 'secret-moon', root_port: 2015 },
    { name: 'bbc-book-editor', root_port: 2016 },
    { name: 'multiplayer-api', root_port: 2017 },
    { name: 'bank-account-manager', root_port: 2018 },
    { name: 'second-foundation', root_port: 2019 },
    { name: 'emergency-reserve-2020', root_port: 2020, emergency_reserve: true },
    { name: 'dsa1', root_port: 2021 },
    { name: 'bughub-orchestrator', root_port: 2026, follows_bugworld_year: true }
];

function orchestratorEndingForYear(bugworldYear) {
    const year = bugworldYear === undefined || bugworldYear === null
        ? DEFAULT_BUGWORLD_YEAR
        : bugworldYear;

    if (!Number.isInteger(year) || year < 2026 || year > 2049) {
        throw new RangeError(
            `bugworld_year must be an integer between 2026 and 2049: ${year}`
        );
    }

    return year % 100;
}

function canonicalRootServices(bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const ending = orchestratorEndingForYear(bugworldYear);

    return CANONICAL_SERVICES.map(service => ({
        name: service.name,
        port: service.follows_bugworld_year ? 2000 + ending : service.root_port,
        emergency_reserve: service.emergency_reserve === true,
        follows_bugworld_year: service.follows_bugworld_year === true
    }));
}

function canonicalServicesForPair(pairIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const pair = siblingPairPorts(pairIndex, bugworldYear);

    return canonicalRootServices(bugworldYear).map(service => ({
        name: service.name,
        // Mirror the root offset (2001 -> +1) into the pair block
        // (5001, 5101, ...). The Orchestrator offset is the year
        // ending, which siblingPairPorts already applied.
        port: pair.block_start + (service.port - 2000),
        emergency_reserve: service.emergency_reserve,
        follows_bugworld_year: service.follows_bugworld_year
    }));
}

function isValidPairIndex(pairIndex) {
    return Number.isInteger(pairIndex) && pairIndex >= 1 && pairIndex <= MAX_PAIRS;
}

function siblingPairPorts(pairIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    if (!isValidPairIndex(pairIndex)) {
        throw new RangeError(`pair_index must be an integer between 1 and ${MAX_PAIRS}`);
    }

    const offset = (pairIndex - 1) * PAIR_STEP;
    const blockStart = SERIES_START + offset;

    return {
        pair_index: pairIndex,
        bugworld_year: bugworldYear,
        block_start: blockStart,
        block_end: blockStart + 99,
        unelevated_ubi_port: UBI_BASE_PORT + offset,
        // Orchestrator ending follows the Bugworld year:
        // 5026/5126/.../5926 in 2026, 5027/5127/... in 2027.
        orchestrator_port: blockStart + orchestratorEndingForYear(bugworldYear)
    };
}

function siblingPairTable(bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const table = [];

    for (let pairIndex = 1; pairIndex <= MAX_PAIRS; pairIndex++) {
        table.push(siblingPairPorts(pairIndex, bugworldYear));
    }

    return table;
}

function reservedSiblingPorts(bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const ports = [];

    for (const pair of siblingPairTable(bugworldYear)) {
        ports.push(pair.unelevated_ubi_port, pair.orchestrator_port);
    }

    return ports.sort((a, b) => a - b);
}

function isReservedSiblingPort(port, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    return reservedSiblingPorts(bugworldYear).includes(port);
}

function isEmergencyReservePort(port) {
    return Number.isInteger(port) && port % CELL_SIZE === 0;
}

/*
 * The five leasable cells of a pair's hundred-block, in lease order:
 * working down from the top, tens digit 9 first, 5 last. Cells with
 * tens digit 0-4 are never leased; year endings 26-49 live there.
 */
function cellsForPair(pairIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const pair = siblingPairPorts(pairIndex, bugworldYear);

    return CELL_TENS_DIGITS_DOWNWARD.map(tensDigit => {
        const cellStart = pair.block_start + tensDigit * CELL_SIZE;

        return {
            cell_start: cellStart,
            cell_end: cellStart + CELL_SIZE - 1,
            emergency_reserve_port: cellStart,
            usable_ports: usablePortsInCell(cellStart)
        };
    });
}

/*
 * Usable ports of a cell, in allocation order: working down from the
 * top of the cell (for example 5199 down to 5191), never touching
 * the 0-ending emergency reserve port (5190).
 */
function usablePortsInCell(cellStart) {
    const ports = [];

    for (let port = cellStart + CELL_SIZE - 1; port > cellStart; port--) {
        ports.push(port);
    }

    return ports;
}

function isLeasableCellPort(pairIndex, port, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    if (!isValidPairIndex(pairIndex) || !Number.isInteger(port)) {
        return false;
    }

    if (isEmergencyReservePort(port) || isReservedSiblingPort(port, bugworldYear)) {
        return false;
    }

    return cellsForPair(pairIndex, bugworldYear).some(cell =>
        port >= cell.cell_start && port <= cell.cell_end
    );
}

/*
 * DBPA strategy: bump by 10,000 until the port is free or the TCP
 * range runs out. Pure sequence first, then the checked resolver.
 */
function dbpaSequence(port, maxBumps = 6) {
    const sequence = [port];

    for (let bump = 1; bump <= maxBumps; bump++) {
        const bumped = port + bump * DBPA_BUMP;

        if (bumped > MAX_TCP_PORT) {
            break;
        }

        sequence.push(bumped);
    }

    return sequence;
}

async function resolveDbpaPort(port, isAvailable) {
    for (const candidate of dbpaSequence(port)) {
        if (await isAvailable(candidate)) {
            return {
                requested_port: port,
                bound_port: candidate,
                bumps: (candidate - port) / DBPA_BUMP,
                dbpa_applied: candidate !== port
            };
        }
    }

    return {
        requested_port: port,
        bound_port: null,
        bumps: null,
        dbpa_applied: true,
        error: `No DBPA bump of port ${port} is available within ${MAX_TCP_PORT}`
    };
}


/*
 * ------------------------------------------------------------------
 * Port-allocation hierarchy determination (Dbug, 2026-12-16).
 *
 * One central hub manages bindings. Dominance, most senior first:
 *   1. a .bughub at the root ("number one boss");
 *   2. otherwise the bugworld_project_0 Orchestrator, or the
 *      user-renamed top folder's Orchestrator;
 *   3. subsidiary Orchestrators flat inside the top folder
 *      (bugworld_project_1 .. bugworld_project_9 side by side, NOT
 *      nested inside each other), each deferring directly to the
 *      dominant.
 *
 * Determination is by looking UP and DOWN the filesystem from this
 * pair's .bughub directory. Only directory existence is checked;
 * no ancestor config, database or vault contents are read.
 *   - Look up: every ancestor folder that itself contains a
 *     .bughub is a senior pair folder. The nearest is the parent,
 *     the topmost is the dominant. This finds a root .bughub above
 *     a bugworld_project_0, and the top folder above a subsidiary.
 *   - Look inside: a bugworld_project_1/.bughub inside this
 *     pair folder confirms this folder is the top of a scenario-two
 *     flat layout -- which is how a renamed top folder (not literally
 *     called bugworld_project_0) is recognised as top.
 *
 * DESIGN DECISION, FLAGGED, NOT CONFIRMED BY DBUG: seniority
 * declared at install in config/bughub.json port_doctrine (and
 * mirrored in bugbase.db) was Muse's proposal. Here the
 * declaration is treated as a claim to be verified by look-up/down;
 * the filesystem wins, and a mismatch is reported (and, in the
 * allocator, fails closed) instead of being silently obeyed.
 * ------------------------------------------------------------------
 */

const PROJECT_FOLDER_PATTERN = /^bugworld_project_([0-9])$/;

function projectIndexForFolderName(folderName) {
    const match = PROJECT_FOLDER_PATTERN.exec(folderName || '');

    return match ? Number(match[1]) : null;
}

function normalizeDeclaredHierarchy(declared) {
    if (!declared) {
        return null;
    }

    if (typeof declared === 'string') {
        return { seniority: declared };
    }

    return {
        role: declared.role || null,
        seniority: declared.seniority === undefined ? null : declared.seniority,
        depth: declared.depth === undefined ? null : declared.depth,
        pair_index: declared.pair_index === undefined ? null : declared.pair_index,
        parent_bughub_root: declared.parent_bughub_root || null,
        dominant_bughub_root: declared.dominant_bughub_root || null
    };
}

function declaredDominanceClaim(declared) {
    if (!declared) {
        return null;
    }

    const words = [declared.role, declared.seniority]
        .filter(value => typeof value === 'string')
        .map(value => value.toLowerCase());

    if (words.some(word =>
        ['dominant', 'root', 'top', 'most_senior', 'number_one_boss'].includes(word))) {
        return 'dominant';
    }

    if (words.some(word =>
        ['subsidiary', 'junior', 'less_dominant', 'deferring'].includes(word))) {
        return 'subsidiary';
    }

    // Legacy labels such as 'pair-2' name a pair, not a dominance
    // claim, so they neither confirm nor contradict verification.
    return null;
}


/*
 * Whole-machine scan (Dbug, 2026-12-16), mirroring machine_scan in
 * the install/delete shell drafts exactly in semantics:
 *   1. verified root pair at a scan root outranks everything;
 *   2. else verified scenario-two outer (any name; contents prove
 *      it: .bughub + dbug markers AND child exactly
 *      bugworld_project_1 holding its own verified pair);
 *   3. a pair without the bugworld_project_1 marker is a legacy
 *      single pair (pre-minimum-two), never a scenario-two top.
 * Bounded: roots (default ['/']; BUGWORLD_SCAN_ROOTS colon-list or
 * options.roots for tests), maxSeconds 30, maxEntries 200000,
 * maxDepth 12. Excluded: /proc /sys /dev /run /usr /bin /sbin /lib
 * /lib64 /etc /snap /boot, any node_modules/.git/target/.cache/
 * __pycache__/.secrets (secret vault never read or descended into),
 * symlinks not followed, verified pair interiors not descended
 * into. Permission errors counted and tolerated. Truncation is
 * reported, never silently treated as absence.
 */
const SCAN_EXCLUDED_ABS = new Set(['/proc', '/sys', '/dev', '/run',
    '/usr', '/bin', '/sbin', '/lib', '/lib64', '/etc', '/snap', '/boot']);
const SCAN_EXCLUDED_NAMES = new Set(['node_modules', '.git', 'target',
    '.cache', '__pycache__', '.secrets', '.bughub', 'dbug',
    // B09: browser/editor cache trees (RUN7) - blind crawl only;
    // position checks and explicit paths are never excluded.
    'user data', '.vscode', 'appdata', 'code cache', 'gpucache',
    'cache_storage', 'service worker', 'cacheddata', 'crashpad',
    '.theia-ide', '.theia', 'site-packages', 'dist-packages',
    'accountpictures', '.venv', 'venv', '.nuget', '.m2',
    '.gradle', '.cargo', '.rustup', '.npm', '.yarn',
    'globalstorage', 'workspacestorage',
    'windows', 'program files', 'program files (x86)', 'programdata',
    '$recycle.bin', 'system volume information', 'recovery']);
const SCAN_NODE_TYPES = ['agent', 'alias', 'id', 'openid', 'superid'];

function scanIsDir(candidate) {
    try {
        return fs.lstatSync(candidate).isDirectory();
    } catch {
        return false;
    }
}

function verifiedPair(folder) {
    const hub = path.join(folder, '.bughub');
    const tenancy = path.join(folder, 'dbug');
    if (!scanIsDir(hub) || !scanIsDir(tenancy)) return false;
    const hubOk = ['config/bughub.json', 'config.json',
        'db/bugbase.db', 'src/main.js']
        .some(marker => fs.existsSync(path.join(hub, marker)));
    const tenancyOk = scanIsDir(path.join(tenancy, 'workspace'))
        || SCAN_NODE_TYPES.some(t => scanIsDir(path.join(tenancy, t)));
    return hubOk && tenancyOk;
}

function scanMachineHierarchy(options = {}) {
    const roots = (options.roots
        || (process.env.BUGWORLD_SCAN_ROOTS
            ? process.env.BUGWORLD_SCAN_ROOTS.split(':').filter(Boolean)
            : ['/'])).map(r => path.resolve(r));
    const maxSeconds = options.maxSeconds ?? 30;
    const maxEntries = options.maxEntries ?? 200000;
    const maxDepth = options.maxDepth ?? 12;
    const started = Date.now();
    let visited = 0;
    let permissionErrors = 0;
    let excluded = 0;
    let truncated = false;
    const candidates = [];

    const rootStats = [];
    for (const root of roots) {
        const rootStarted = Date.now();
        const rootVisited0 = visited;
        const rootExcluded0 = excluded;
        const rootPerm0 = permissionErrors;
        let rootTruncated = false;
        const stack = [[root, 0, false]]; let stackHead = 0;
        while (stackHead < stack.length) {
            if (visited >= maxEntries
                || (Date.now() - started) / 1000 > maxSeconds) {
                truncated = true;
                rootTruncated = true;
                break;
            }
            let [folder, depth, suppressed] = stack[stackHead++];
            visited += 1;
            if (verifiedPair(folder)) {
                const inner = path.join(folder, 'bugworld_project_1');
                const hasMarker = scanIsDir(inner) && verifiedPair(inner);
                const kind = folder === root
                    ? 'root_pair'
                    : hasMarker ? 'scenario_two_outer' : 'legacy_single_pair';
                if (!suppressed) candidates.push({ kind, path: folder });
                // Pair interiors never scanned (.bughub/dbug
                // excluded below); outer descendants are the
                // subsidiary chain, root descendants still count.
                if (kind !== 'root_pair') suppressed = true;
            }
            if (depth >= maxDepth) continue;
            let entries;
            try {
                entries = fs.readdirSync(folder, { withFileTypes: true });
            } catch {
                permissionErrors += 1;
                continue;
            }
            entries.sort((a, b) => {
                const prio = n => n.toLowerCase().startsWith('bugworld') ? 0
                    : n.toLowerCase().startsWith('dbug') ? 1 : 2;
                return prio(a.name) - prio(b.name)
                    || a.name.localeCompare(b.name);
            });
            let examined = 0;
            for (const entry of entries) {
                examined += 1;
                if (examined % 128 === 0
                    && (Date.now() - started) / 1000 > maxSeconds) {
                    truncated = true; rootTruncated = true; break;
                }
                const lname = entry.name.toLowerCase();
                if (SCAN_EXCLUDED_NAMES.has(lname)
                    || lname.startsWith('python3')
                    || lname.startsWith('python-')) {
                    excluded += 1;
                    continue;
                }
                if (entry.isSymbolicLink() || !entry.isDirectory()) continue;
                const child = path.join(folder, entry.name);
                if (SCAN_EXCLUDED_ABS.has(child)) {
                    excluded += 1;
                    continue;
                }
                stack.push([child, depth + 1, suppressed]);
            }
        }
        rootStats.push({ root, visited: visited - rootVisited0,
            permission_errors: permissionErrors - rootPerm0,
            excluded: excluded - rootExcluded0,
            truncated: rootTruncated,
            elapsed_seconds: (Date.now() - rootStarted) / 1000 });
    }
    const unique = [...new Map(candidates.map(c => [c.path, c])).values()];
    const rootPairs = unique.filter(c => c.kind === 'root_pair');
    const outers = unique.filter(c => c.kind === 'scenario_two_outer');
    let topKind = 'none';
    let topPath = null;
    if (rootPairs.length > 0) {
        topKind = 'root_pair'; topPath = rootPairs[0].path;
    } else if (outers.length === 1) {
        topKind = 'scenario_two_outer'; topPath = outers[0].path;
    } else if (outers.length > 1) {
        topKind = 'ambiguous_multiple';
    } else if (truncated) {
        // B09: truncated means unknown beyond the bound, never 'none'.
        topKind = 'unknown_truncated';
    }
    return {
        top_kind: topKind,
        top_path: topPath,
        candidates: unique,
        stats: {
            visited,
            permission_errors: permissionErrors,
            excluded,
            truncated,
            elapsed_seconds: (Date.now() - started) / 1000,
            root_stats: rootStats,
            roots,
            bounds: { max_seconds: maxSeconds, max_entries: maxEntries,
                max_depth: maxDepth }
        },
        scenario_two_min_instances: SCENARIO_TWO_MIN_INSTANCES,
        scenario_two_max_instances: SCENARIO_TWO_MAX_INSTANCES
    };
}

function isValidScenarioTwoInstanceCount(count) {
    return Number.isInteger(count)
        && count >= SCENARIO_TWO_MIN_INSTANCES
        && count <= SCENARIO_TWO_MAX_INSTANCES;
}

function determineHierarchy(options = {}) {
    const exists = options.existsSync || fs.existsSync;
    const declared = normalizeDeclaredHierarchy(options.declared);

    if (!options.bughubRoot) {
        return {
            determined: false,
            verification: 'unverified_no_bughub_root',
            role: null,
            is_dominant: null,
            depth: null,
            declared,
            mismatch: null,
            evidence: {}
        };
    }

    const bughubRoot = path.resolve(options.bughubRoot);

    if (path.basename(bughubRoot) !== '.bughub') {
        // BUGHUB_ROOT is expected to be the .bughub directory
        // itself. Anything else (e.g. a test boot root mimicking
        // .bughub contents) cannot be placed in the hierarchy by
        // look-up/down, so say so rather than guessing dominance.
        return {
            determined: false,
            verification: 'unverified_bughub_root_not_dot_bughub',
            bughub_root: bughubRoot,
            role: null,
            is_dominant: null,
            depth: null,
            declared,
            mismatch: null,
            evidence: { bughub_root_basename: path.basename(bughubRoot) }
        };
    }

    const pairFolder = path.dirname(bughubRoot);
    const pairFolderName = path.basename(pairFolder);
    const projectIndex = projectIndexForFolderName(pairFolderName);

    // Flat layout (corrected 2026-12-17): bugworld_project_1..9 are
    // siblings inside the top folder, NOT nested inside each other.
    // Look inside: a top folder holds bugworld_project_1; a subsidiary
    // bugworld_project_N looks sideways for bugworld_project_{N+1}
    // beside it in the same top folder.
    const nestedProject1 = exists(path.join(pairFolder, 'bugworld_project_1', '.bughub'));
    const nestedNextProject = projectIndex === null || projectIndex === 0
        ? nestedProject1
        : exists(path.join(
            path.dirname(pairFolder),
            `bugworld_project_${projectIndex + 1}`, '.bughub'));
    const siblingDbug = exists(path.join(pairFolder, 'dbug'));

    // Look up: senior pair folders above us, nearest first. An
    // ancestor containing a .bughub is a senior pair; the topmost
    // such ancestor is the dominant (root .bughub if there is one,
    // otherwise the top project folder).
    const seniorAncestors = [];
    let ancestor = path.dirname(pairFolder);

    while (true) {
        if (exists(path.join(ancestor, '.bughub'))) {
            seniorAncestors.push({
                pair_folder: ancestor,
                bughub_root: path.join(ancestor, '.bughub'),
                folder_name: path.basename(ancestor),
                project_index: projectIndexForFolderName(path.basename(ancestor))
            });
        }

        const parent = path.dirname(ancestor);

        if (parent === ancestor) {
            break;
        }

        ancestor = parent;
    }

    const depth = seniorAncestors.length;
    const isDominant = depth === 0;
    const parentNode = seniorAncestors[0] || null;
    const dominantNode = seniorAncestors[seniorAncestors.length - 1] || null;

    let role;
    let dominantKind = null;

    if (!isDominant) {
        role = 'subsidiary';
    } else if (projectIndex === 0) {
        role = 'dominant';
        dominantKind = 'bugworld_project_0_top';
    } else if (projectIndex !== null) {
        // Named bugworld_project_N (N>=1) but no senior ancestor:
        // the top folder above is missing (moved/orphaned install).
        role = 'dominant';
        dominantKind = 'orphaned_project_top';
    } else if (nestedProject1) {
        role = 'dominant';
        dominantKind = 'renamed_top_folder';
    } else {
        // A lone .bughub+dbug pair with nothing nested below is
        // dominant either way, but since the 2026-12-16 redraft a
        // scenario-two top MUST embed bugworld_project_1 (minimum
        // two instances), so a lone pair is either the root pair
        // or a legacy single-instance install -- never a verified
        // scenario-two top. The machine scan classifies it
        // legacy_single_pair unless it sits at a scan root.
        role = 'dominant';
        dominantKind = 'root_or_standalone_top';
    }

    if (!isDominant) {
        const dominantProjectIndex = dominantNode.project_index;

        dominantKind = dominantProjectIndex === 0
            ? 'bugworld_project_0_top'
            : dominantProjectIndex !== null
                ? 'project_top'
                : exists(path.join(dominantNode.pair_folder, 'bugworld_project_1', '.bughub'))
                    ? 'renamed_top_folder'
                    : 'root';
    }

    // Pair index inferred from position: project_N is pair N+1;
    // a renamed/standalone top is pair 1; a root .bughub is the
    // canonical root pair and is not assigned a 5000-series pair
    // index here (open question for Dbug when root and
    // bugworld_project_0 coexist).
    const inferredPairIndex = projectIndex !== null
        ? projectIndex + 1
        : dominantKind === 'renamed_top_folder'
            ? 1
            : null;

    const verification = !isDominant || projectIndex === 0 || nestedProject1
        ? 'verified_look_up_down'
        : dominantKind === 'orphaned_project_top'
            ? 'partially_verified_orphaned_project'
            : 'partially_verified_no_nested_project_1';

    const hierarchy = {
        determined: true,
        verification,
        bughub_root: bughubRoot,
        pair_folder: pairFolder,
        pair_folder_name: pairFolderName,
        project_index: projectIndex,
        inferred_pair_index: inferredPairIndex,
        role,
        is_dominant: isDominant,
        dominant_kind: dominantKind,
        depth,
        parent_bughub_root: parentNode ? parentNode.bughub_root : null,
        parent_pair_folder: parentNode ? parentNode.pair_folder : null,
        dominant_bughub_root: isDominant ? bughubRoot : dominantNode.bughub_root,
        dominant_pair_folder: isDominant ? pairFolder : dominantNode.pair_folder,
        chain_bughub_roots: [
            ...seniorAncestors.map(node => node.bughub_root).reverse(),
            bughubRoot
        ],
        declared,
        mismatch: null,
        evidence: {
            look_up_senior_ancestors: seniorAncestors.map(node => node.bughub_root),
            look_down_nested_bugworld_project_1: nestedProject1,
            bugworld_project_1_marker_present: nestedProject1,
            look_inside_flat_bugworld_project_1: nestedProject1,
            scenario_two_min_instances: SCENARIO_TWO_MIN_INSTANCES,
            scenario_two_minimum_met: nestedProject1,
            look_down_nested_next_project: nestedNextProject,
            sibling_dbug_present: siblingDbug
        }
    };

    hierarchy.mismatch = hierarchyMismatch(hierarchy, declared);

    return hierarchy;
}

function hierarchyMismatch(hierarchy, declared) {
    if (!declared || !hierarchy.determined) {
        return null;
    }

    const reasons = [];
    const claim = declaredDominanceClaim(declared);

    if (claim === 'dominant' && !hierarchy.is_dominant) {
        reasons.push('declared_dominant_but_senior_orchestrator_exists_above');
    }

    if (claim === 'subsidiary' && hierarchy.is_dominant) {
        reasons.push('declared_subsidiary_but_verified_dominant');
    }

    if (declared.depth !== null && declared.depth !== hierarchy.depth) {
        reasons.push(
            `declared_depth_${declared.depth}_but_verified_depth_${hierarchy.depth}`);
    }

    if (declared.pair_index !== null
        && hierarchy.inferred_pair_index !== null
        && declared.pair_index !== hierarchy.inferred_pair_index) {
        reasons.push(
            `declared_pair_index_${declared.pair_index}_but_inferred_${hierarchy.inferred_pair_index}`);
    }

    for (const [field, verified] of [
        ['parent_bughub_root', hierarchy.parent_bughub_root],
        ['dominant_bughub_root', hierarchy.dominant_bughub_root]
    ]) {
        if (declared[field]
            && path.resolve(declared[field]) !== (verified ? path.resolve(verified) : null)) {
            reasons.push(`declared_${field}_does_not_match_verified`);
        }
    }

    return reasons.length === 0 ? null : { reasons, declared };
}

function tableExists(database, tableName) {
    return database.prepare(`
        SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?
    `).get(tableName) !== undefined;
}

function ensureColumn(database, tableName, columnName, columnDefinition) {
    if (!tableExists(database, tableName)) {
        return;
    }

    const columns = database.prepare(`
        PRAGMA table_info(${tableName})
    `).all().map(column => column.name);

    if (!columns.includes(columnName)) {
        database.exec(`
            ALTER TABLE ${tableName}
            ADD COLUMN ${columnName} ${columnDefinition}
        `);
    }
}

/*
 * v2.2 schema additions, ensured idempotently. The same DDL is
 * drafted for review in bugbase-schema.v2.2-draft.sql. Existing
 * tables already carry leases (port_allocation_blocks,
 * port_allocations), reservations (port_reservations) and audit
 * events (lifecycle_events); what they cannot yet say is pair
 * index, seniority, cell direction, the zero-reserve, or a DBPA
 * bump. Those are the additions below.
 */
function ensureV22Schema(database) {
    ensureColumn(database, 'bugworld_instances', 'pair_index', 'INTEGER');
    ensureColumn(database, 'bugworld_instances', 'seniority', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'hierarchy_role', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'parent_bughub_root', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'dominant_bughub_root', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'pair_index', 'INTEGER');
    ensureColumn(database, 'port_allocation_blocks', 'cell_direction', "TEXT DEFAULT 'downward'");
    ensureColumn(database, 'port_allocation_blocks', 'jurisdiction_authority', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'seniority', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'hierarchy_role', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'dominant_bughub_root', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'deferred_from_bughub_root', 'TEXT');
    ensureColumn(database, 'port_allocations', 'pair_index', 'INTEGER');
    ensureColumn(database, 'port_allocations', 'cell_start', 'INTEGER');

    database.exec(`
        CREATE TABLE IF NOT EXISTS sibling_pairs (
            pair_index INTEGER PRIMARY KEY CHECK (pair_index BETWEEN 1 AND 10),
            block_start INTEGER NOT NULL,
            block_end INTEGER NOT NULL,
            unelevated_ubi_port INTEGER NOT NULL UNIQUE,
            orchestrator_port INTEGER NOT NULL UNIQUE,
            seniority TEXT,
            instance_id TEXT,
            reserved_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
        );

        CREATE TABLE IF NOT EXISTS port_bumps (
            bump_id TEXT PRIMARY KEY,
            instance_id TEXT,
            pair_index INTEGER,
            service_name TEXT,
            requested_port INTEGER NOT NULL,
            bound_port INTEGER,
            bumps INTEGER,
            reason TEXT,
            recorded_at TEXT NOT NULL,
            FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
        );

        CREATE INDEX IF NOT EXISTS idx_sibling_pairs_instance
            ON sibling_pairs (instance_id);
        CREATE INDEX IF NOT EXISTS idx_port_bumps_instance
            ON port_bumps (instance_id);
        CREATE INDEX IF NOT EXISTS idx_port_allocations_pair
            ON port_allocations (pair_index, cell_start);

        -- Central-hub hierarchy registry: every Orchestrator this
        -- hub knows about, its verified role/depth, its parent and
        -- its dominant. The dominant's bugbase.db is the record
        -- subsidiaries defer to; a subsidiary mirrors its own chain
        -- here so its deferral is auditable locally too.
        CREATE TABLE IF NOT EXISTS orchestrator_hierarchy (
            bughub_root TEXT PRIMARY KEY,
            pair_folder TEXT,
            role TEXT,
            dominant_kind TEXT,
            depth INTEGER,
            pair_index INTEGER,
            parent_bughub_root TEXT,
            dominant_bughub_root TEXT,
            declared_seniority TEXT,
            verification TEXT,
            mismatch_json TEXT,
            updated_at TEXT NOT NULL
        );
    `);

    ensureColumn(database, 'sibling_pairs', 'hierarchy_role', 'TEXT');
    ensureColumn(database, 'sibling_pairs', 'dominant_bughub_root', 'TEXT');
}

/*
 * Seed the reservations that make the design durable in bugbase.db:
 * ten sibling-pair hundred-blocks, and the emergency zero-reserve
 * port of every leasable cell. The old free secondary lease pool
 * reservation over 5000-5999 is marked released (deprecated), not
 * deleted, so the history stays readable.
 */
function seedReservations(database, now, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    if (!tableExists(database, 'port_reservations')) {
        return;
    }

    const insertReservation = database.prepare(`
        INSERT OR IGNORE INTO port_reservations (
            reservation_id, range_start, range_end, scope, owner,
            authority, reason, reserved_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `);

    for (const pair of siblingPairTable(bugworldYear)) {
        database.prepare(`
            INSERT INTO sibling_pairs (
                pair_index, block_start, block_end, unelevated_ubi_port,
                orchestrator_port, reserved_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(pair_index) DO UPDATE SET
                block_start = excluded.block_start,
                block_end = excluded.block_end,
                unelevated_ubi_port = excluded.unelevated_ubi_port,
                orchestrator_port = excluded.orchestrator_port,
                updated_at = excluded.updated_at
        `).run(
            pair.pair_index, pair.block_start, pair.block_end,
            pair.unelevated_ubi_port, pair.orchestrator_port, now, now
        );

        insertReservation.run(
            `sibling-pair-${pair.pair_index}`,
            pair.block_start,
            pair.block_end,
            'sibling_pair_reserved',
            `Sibling pair ${pair.pair_index} (UBI ${pair.unelevated_ubi_port}, Orchestrator ${pair.orchestrator_port})`,
            'BUGHUB',
            'Reserved hundred-block: sibling-pair ports plus downward cells ending 50-99 only; years 2026-2031 reserved. No free allocation in 5000-5999.',
            now
        );

        for (const cell of cellsForPair(pair.pair_index, bugworldYear)) {
            insertReservation.run(
                `emergency-zero-pair-${pair.pair_index}-cell-${cell.cell_start}`,
                cell.emergency_reserve_port,
                cell.emergency_reserve_port,
                'emergency_zero_reserve',
                `Sibling pair ${pair.pair_index} cell ${cell.cell_start}-${cell.cell_end}`,
                'BUGHUB',
                '0-ending port of a leasable cell, held in reserve for emergencies; never allocated.',
                now
            );
        }
    }

    database.prepare(`
        UPDATE port_reservations
        SET released_at = COALESCE(released_at, ?)
        WHERE reservation_id = 'bughub-secondary-lease-pool'
    `).run(now);
}

function recordLifecycleEvent(database, instanceId, eventType, payload, now) {
    if (!tableExists(database, 'lifecycle_events')) {
        return null;
    }

    const eventId = crypto.randomUUID();

    database.prepare(`
        INSERT INTO lifecycle_events (
            event_id, instance_id, event_type, event_status,
            payload_json, created_at
        ) VALUES (?, ?, ?, 'recorded', ?, ?)
    `).run(eventId, instanceId || null, eventType, JSON.stringify(payload || {}), now);

    return eventId;
}

function recordDbpaBump(database, bump, now) {
    const bumpId = crypto.randomUUID();

    database.prepare(`
        INSERT INTO port_bumps (
            bump_id, instance_id, pair_index, service_name,
            requested_port, bound_port, bumps, reason, recorded_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).run(
        bumpId,
        bump.instance_id || null,
        bump.pair_index === undefined ? null : bump.pair_index,
        bump.service_name || null,
        bump.requested_port,
        bump.bound_port === undefined ? null : bump.bound_port,
        bump.bumps === undefined ? null : bump.bumps,
        bump.reason || null,
        now
    );

    recordLifecycleEvent(database, bump.instance_id, 'dbpa_bump_recorded', {
        bump_id: bumpId,
        pair_index: bump.pair_index === undefined ? null : bump.pair_index,
        service_name: bump.service_name || null,
        requested_port: bump.requested_port,
        bound_port: bump.bound_port === undefined ? null : bump.bound_port,
        bumps: bump.bumps === undefined ? null : bump.bumps,
        reason: bump.reason || null
    }, now);

    return bumpId;
}

/*
 * Record a determined hierarchy in bugbase.db: this Orchestrator,
 * its parent and its dominant in orchestrator_hierarchy, plus a
 * lifecycle audit event. Everything through the database.
 */
function recordHierarchy(database, hierarchy, now) {
    if (!hierarchy || !hierarchy.determined
        || !tableExists(database, 'orchestrator_hierarchy')) {
        return;
    }

    const upsert = database.prepare(`
        INSERT INTO orchestrator_hierarchy (
            bughub_root, pair_folder, role, dominant_kind, depth,
            pair_index, parent_bughub_root, dominant_bughub_root,
            declared_seniority, verification, mismatch_json, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(bughub_root) DO UPDATE SET
            pair_folder = excluded.pair_folder,
            role = excluded.role,
            dominant_kind = excluded.dominant_kind,
            depth = excluded.depth,
            pair_index = excluded.pair_index,
            parent_bughub_root = excluded.parent_bughub_root,
            dominant_bughub_root = excluded.dominant_bughub_root,
            declared_seniority = excluded.declared_seniority,
            verification = excluded.verification,
            mismatch_json = excluded.mismatch_json,
            updated_at = excluded.updated_at
    `);

    const declaredSeniority = hierarchy.declared
        ? (hierarchy.declared.role || hierarchy.declared.seniority || null)
        : null;

    upsert.run(
        hierarchy.bughub_root,
        hierarchy.pair_folder,
        hierarchy.role,
        hierarchy.dominant_kind,
        hierarchy.depth,
        hierarchy.inferred_pair_index,
        hierarchy.parent_bughub_root,
        hierarchy.dominant_bughub_root,
        declaredSeniority === null ? null : String(declaredSeniority),
        hierarchy.verification,
        hierarchy.mismatch ? JSON.stringify(hierarchy.mismatch) : null,
        now
    );

    // Parent and dominant stubs, so the chain is readable from any
    // one bugbase.db. Their own rows are completed when they run.
    for (const [bughubRoot, role] of [
        [hierarchy.parent_bughub_root, 'parent'],
        [hierarchy.dominant_bughub_root, 'dominant']
    ]) {
        if (bughubRoot && bughubRoot !== hierarchy.bughub_root) {
            database.prepare(`
                INSERT OR IGNORE INTO orchestrator_hierarchy (
                    bughub_root, pair_folder, role, updated_at
                ) VALUES (?, ?, ?, ?)
            `).run(bughubRoot, path.dirname(bughubRoot), role, now);
        }
    }

    recordLifecycleEvent(
        database,
        null,
        hierarchy.mismatch ? 'hierarchy_mismatch_detected' : 'hierarchy_determined',
        {
            bughub_root: hierarchy.bughub_root,
            role: hierarchy.role,
            dominant_kind: hierarchy.dominant_kind,
            depth: hierarchy.depth,
            parent_bughub_root: hierarchy.parent_bughub_root,
            dominant_bughub_root: hierarchy.dominant_bughub_root,
            verification: hierarchy.verification,
            mismatch: hierarchy.mismatch
        },
        now
    );
}

/*
 * Default deferral transport: HTTP to the dominant Orchestrator's
 * lease endpoints. Tests inject an in-process client instead, so
 * no real port is bound or contacted. The dominant is the central
 * hub: it leases and releases, the subsidiary only forwards.
 */
function createHttpDominantClient(options = {}) {
    const baseUrl = (options.baseUrl || '').replace(/\/$/, '');
    const apiPrefix = options.apiPrefix || '/bughub/v1';
    const timeoutMs = options.timeoutMs || 5000;

    function call(method, route, body) {
        return new Promise((resolve, reject) => {
            const url = new URL(`${baseUrl}${apiPrefix}${route}`);
            const transport = url.protocol === 'https:' ? https : http;
            const payload = body === undefined ? null : JSON.stringify(body);

            const request = transport.request(url, {
                method,
                timeout: timeoutMs,
                headers: payload
                    ? {
                        'Content-Type': 'application/json',
                        'Content-Length': Buffer.byteLength(payload)
                    }
                    : {}
            }, response => {
                let raw = '';

                response.on('data', chunk => { raw += chunk; });
                response.on('end', () => {
                    try {
                        resolve({
                            status: response.statusCode,
                            body: raw ? JSON.parse(raw) : {}
                        });
                    } catch (error) {
                        reject(new Error(
                            `Dominant Orchestrator returned non-JSON: ${error.message}`));
                    }
                });
            });

            request.on('timeout', () => {
                request.destroy(new Error(
                    `Dominant Orchestrator at ${baseUrl} timed out after ${timeoutMs}ms`));
            });
            request.on('error', reject);

            if (payload) {
                request.write(payload);
            }

            request.end();
        });
    }

    return {
        requestLease: payload => call('POST', '/port-leases/request', payload),
        releaseLease: blockId => call(
            'POST', `/port-leases/${encodeURIComponent(blockId)}/release`, {}),
        getLease: blockId => call(
            'GET', `/port-leases/${encodeURIComponent(blockId)}`),
        verifyLease: blockId => call(
            'POST', `/port-leases/${encodeURIComponent(blockId)}/verify`, {})
    };
}

function createPortAllocator(database, config, logger) {
    function ensureAllocationSchema() {
        const columns = database.prepare(`
            PRAGMA table_info(port_allocations)
        `).all().map(column => column.name);

        if (!columns.includes('block_id')) {
            database.exec(`
                ALTER TABLE port_allocations
                ADD COLUMN block_id TEXT
            `);
        }
    }

    const bugworldYear = config && config.bugworldYear !== undefined
        ? config.bugworldYear
        : DEFAULT_BUGWORLD_YEAR;

    // Throws on an out-of-range declared year rather than leasing
    // under a wrong Orchestrator ending.
    orchestratorEndingForYear(bugworldYear);

    /*
     * Hierarchy: supplied by config (config.v2.2-draft.js determines
     * it), or determined here from config.bughubRoot. With neither,
     * this is a legacy/standalone allocator and leases locally as
     * before. Declared seniority (config.seniority /
     * config.hierarchyDeclaration) is a claim verified by
     * look-up/down -- flagged design decision, not confirmed by Dbug.
     */
    const hierarchy = config && config.hierarchy
        ? config.hierarchy
        : config && config.bughubRoot
            ? determineHierarchy({
                bughubRoot: config.bughubRoot,
                declared: config.hierarchyDeclaration
                    || (config.seniority !== undefined
                        ? { seniority: config.seniority, pair_index: config.pairIndex }
                        : null)
            })
            : null;

    const isSubsidiary = Boolean(
        hierarchy && hierarchy.determined && hierarchy.is_dominant === false);
    const hierarchyMismatchDetected = Boolean(hierarchy && hierarchy.mismatch);

    /*
     * Deferral transport to the dominant. An injected client wins
     * (tests); otherwise an HTTP client to the configured dominant
     * URL. config.dominantClient === null disables deferral, in
     * which case a subsidiary fails closed instead of leasing
     * locally behind the dominant's back.
     */
    const dominantClient = config && config.dominantClient !== undefined
        ? config.dominantClient
        : config && config.dominantOrchestratorUrl
            ? createHttpDominantClient({
                baseUrl: config.dominantOrchestratorUrl,
                apiPrefix: config.apiPrefix
            })
            : null;

    ensureAllocationSchema();
    ensureV22Schema(database);
    seedReservations(database, new Date().toISOString(), bugworldYear);
    recordHierarchy(database, hierarchy, new Date().toISOString());

    if (hierarchyMismatchDetected && logger && logger.warn) {
        logger.warn('Declared seniority does not match verified hierarchy', {
            bughub_root: hierarchy.bughub_root,
            role: hierarchy.role,
            mismatch: hierarchy.mismatch
        });
    }

    function instanceHasPairIndexColumn() {
        return database.prepare(`
            PRAGMA table_info(bugworld_instances)
        `).all().map(column => column.name).includes('pair_index');
    }

    async function isPortAvailable(port) {
        // Injectable checker (tests simulate occupation without
        // binding any real port). Production behaviour is the
        // bind-probe below.
        if (config && typeof config.isPortAvailable === 'function') {
            return Boolean(await config.isPortAvailable(port));
        }

        return new Promise(resolve => {
            const server = http.createServer();

            server.once('error', () => {
                resolve(false);
            });

            server.once('listening', () => {
                server.close(() => {
                    resolve(true);
                });
            });

            server.listen(port, '127.0.0.1');
        });
    }

    function getPortConflict(port) {
        const allocation = database.prepare(`
            SELECT
                allocation_id,
                instance_id,
                service_name,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocations
            WHERE port = ?
        `).get(port);

        if (allocation && allocation.lease_state === 'active') {
            return {
                type: 'bughub_active_lease',
                port,
                authority: 'bughub',
                allocation_id: allocation.allocation_id,
                instance_id: allocation.instance_id,
                service_name: allocation.service_name,
                lease_state: allocation.lease_state,
                allocated_at: allocation.allocated_at,
                released_at: allocation.released_at,
                message: `Port ${port} is already actively leased by BUGHUB.`,
                workaround: 'Release the active BUGHUB lease through the controlled lease-release endpoint.'
            };
        }

        if (allocation && allocation.lease_state === 'released') {
            return {
                type: 'external_localhost_listener',
                port,
                authority: 'external',
                allocation_id: allocation.allocation_id,
                instance_id: allocation.instance_id,
                service_name: allocation.service_name,
                lease_state: allocation.lease_state,
                allocated_at: allocation.allocated_at,
                released_at: allocation.released_at,
                message: `Port ${port} was released by BUGHUB, but an unrelated service is still listening on 127.0.0.1:${port}.`,
                workaround: 'Do not terminate the process automatically. Identify and stop the conflicting service through its own controlled lifecycle procedure.'
            };
        }

        return {
            type: 'external_localhost_listener',
            port,
            authority: 'external',
            message: `Port ${port} is occupied by an unrelated service listening on 127.0.0.1:${port}.`,
            workaround: 'Do not terminate the process automatically. Identify and stop the conflicting service through its own controlled lifecycle procedure.'
        };
    }

    /*
     * A cell is bindable when every usable port is free. The reserved
     * 0-ending port is observed and reported, but its occupation does
     * not block the lease: it only means the emergency reserve for
     * that cell is already compromised.
     */
    async function isCellBindable(cell) {
        const conflicts = [];

        for (const port of cell.usable_ports) {
            const available = await isPortAvailable(port);

            if (!available) {
                conflicts.push(getPortConflict(port));
            }
        }

        const reserveAvailable = await isPortAvailable(cell.emergency_reserve_port);

        return {
            bindable: conflicts.length === 0,
            conflicts,
            emergency_reserve: {
                port: cell.emergency_reserve_port,
                state: reserveAvailable ? 'held_in_reserve' : 'occupied_externally'
            }
        };
    }

    function isCellDatabaseAvailable(cell) {
        const activeCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM port_allocations
            WHERE port BETWEEN ? AND ?
              AND lease_state = 'active'
        `).get(cell.cell_start, cell.cell_end).count;

        return activeCount === 0;
    }

    function activeCellsForInstance(instanceId) {
        const allocations = database.prepare(`
            SELECT port
            FROM port_allocations
            WHERE instance_id = ?
              AND lease_state = 'active'
        `).all(instanceId);

        const cellStarts = new Set(
            allocations.map(allocation =>
                Math.floor(allocation.port / CELL_SIZE) * CELL_SIZE
            )
        );

        return [...cellStarts].sort((a, b) => b - a);
    }

    /*
     * Select cells for one pair only, working down. There is no pool
     * beyond the pair's own five cells: if they are gone, the answer
     * is no, not a wander into another pair's hundred-block.
     */
    async function allocateCells(pairIndex, serviceCount, alreadyHeldCellStarts) {
        const cellsRequired = Math.ceil(serviceCount / USABLE_PORTS_PER_CELL);
        const selectedCells = [];
        const rejectedCells = [];

        for (const cell of cellsForPair(pairIndex, bugworldYear)) {
            if (selectedCells.length >= cellsRequired) {
                break;
            }

            if (alreadyHeldCellStarts.includes(cell.cell_start)) {
                rejectedCells.push({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    reason: 'already_leased_to_this_instance'
                });

                continue;
            }

            if (!isCellDatabaseAvailable(cell)) {
                rejectedCells.push({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    reason: 'active_bughub_lease'
                });

                continue;
            }

            const bindCheck = await isCellBindable(cell);

            if (!bindCheck.bindable) {
                rejectedCells.push({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    reason: 'external_or_bind_conflict',
                    conflicts: bindCheck.conflicts,
                    emergency_reserve: bindCheck.emergency_reserve
                });

                continue;
            }

            selectedCells.push({
                cell_start: cell.cell_start,
                cell_end: cell.cell_end,
                emergency_reserve_port: cell.emergency_reserve_port,
                emergency_reserve_state: bindCheck.emergency_reserve.state,
                usable_ports: cell.usable_ports
            });
        }

        return {
            selectedCells,
            rejectedCells,
            cellsRequired
        };
    }

    function resolvePairIndex(instance, options) {
        if (options && options.pair_index !== undefined) {
            return options.pair_index;
        }

        if (instance && instance.pair_index !== undefined && instance.pair_index !== null) {
            return instance.pair_index;
        }

        if (config && config.pairIndex !== undefined) {
            return config.pairIndex;
        }

        return null;
    }

    function hierarchySummary() {
        if (!hierarchy) {
            return null;
        }

        return {
            determined: hierarchy.determined,
            verification: hierarchy.verification,
            role: hierarchy.role,
            is_dominant: hierarchy.is_dominant,
            dominant_kind: hierarchy.dominant_kind || null,
            depth: hierarchy.depth,
            bughub_root: hierarchy.bughub_root || null,
            parent_bughub_root: hierarchy.parent_bughub_root || null,
            dominant_bughub_root: hierarchy.dominant_bughub_root || null,
            mismatch: hierarchy.mismatch || null
        };
    }

    function jurisdiction() {
        return {
            authority: isSubsidiary
                ? 'dominant_bughub_orchestrator_via_deferral'
                : 'bughub_orchestrator',
            seniority: hierarchy && hierarchy.determined
                ? hierarchy.role
                : config && config.seniority !== undefined ? config.seniority : null,
            hierarchy: hierarchySummary(),
            guarantee: 'better_chance_not_absolute',
            on_collision: 'apply_dbpa_strategy_bump_by_10000'
        };
    }

    function describeHierarchy() {
        return {
            status: 200,
            body: {
                bugworld_year: bugworldYear,
                hierarchy: hierarchySummary(),
                chain_bughub_roots: hierarchy && hierarchy.chain_bughub_roots
                    ? hierarchy.chain_bughub_roots
                    : null,
                evidence: hierarchy ? hierarchy.evidence : null,
                deferral: {
                    required: isSubsidiary,
                    transport_configured: dominantClient !== null,
                    dominant_bughub_root: hierarchy
                        ? hierarchy.dominant_bughub_root || null
                        : null
                },
                canonical_root_services: canonicalRootServices(bugworldYear)
            }
        };
    }

    /*
     * Declared-vs-verified mismatch: fail closed. Leasing under a
     * stale declaration (e.g. still claiming dominant after a root
     * .bughub appeared above, or after the folder was moved) is
     * exactly how two hubs end up managing the same bindings.
     * FLAGGED design decision for Dbug's ruling.
     */
    function hierarchyMismatchRefusal(action) {
        recordLifecycleEvent(database, null, 'port_lease_refused', {
            reason: 'hierarchy_mismatch',
            action,
            mismatch: hierarchy.mismatch,
            verified_role: hierarchy.role,
            dominant_bughub_root: hierarchy.dominant_bughub_root
        }, new Date().toISOString());

        return {
            status: 409,
            body: {
                error: 'Declared seniority does not match verified hierarchy',
                hierarchy: hierarchySummary(),
                mismatch: hierarchy.mismatch,
                policy: 'Seniority declared at install is verified by looking up (root .bughub / parent) and down (flat bugworld_project_1); the filesystem wins and no lease is granted under a mismatched declaration.',
                workaround: 'Correct port_doctrine seniority/hierarchy in config/bughub.json to match the verified hierarchy, or move the install back, then retry.'
            }
        };
    }

    function dominantUnreachableRefusal(action, error) {
        recordLifecycleEvent(database, null, 'hierarchy_deferral_failed', {
            action,
            dominant_bughub_root: hierarchy.dominant_bughub_root,
            error: error ? error.message : 'no dominant transport configured'
        }, new Date().toISOString());

        return {
            status: 503,
            body: {
                error: 'Dominant Orchestrator unreachable; subsidiary will not lease locally',
                hierarchy: hierarchySummary(),
                detail: error ? error.message : 'No dominant transport configured',
                policy: 'A subsidiary Orchestrator defers directly to the dominant; the dominant leases and releases ports to avoid collision. If the dominant cannot be reached, the request fails closed rather than leasing behind its back.',
                workaround: 'Start the dominant Orchestrator (or fix dominant_orchestrator_url in config/bughub.json), then retry.'
            }
        };
    }

    async function deferToDominant(action, payload, invoke) {
        if (!dominantClient || typeof dominantClient[action] !== 'function') {
            return dominantUnreachableRefusal(action, null);
        }

        let result;

        try {
            result = await invoke(dominantClient);
        } catch (error) {
            return dominantUnreachableRefusal(action, error);
        }

        recordLifecycleEvent(database, payload.instance_id || null,
            'hierarchy_deferred_to_dominant', {
                action,
                dominant_bughub_root: hierarchy.dominant_bughub_root,
                dominant_status: result.status,
                block_id: result.body ? result.body.block_id || null : null
            }, new Date().toISOString());

        return {
            status: result.status,
            body: {
                ...result.body,
                deferred: true,
                answered_by: 'dominant_bughub_orchestrator',
                deferred_from_bughub_root: hierarchy.bughub_root,
                hierarchy: hierarchySummary()
            }
        };
    }

    /*
     * Where this pair would actually bind today: its reserved ports,
     * or their DBPA bumps if occupied. Observes only; binds nothing
     * permanently and records nothing (recording is an open question).
     */
    async function describePair(pairIndex, options = {}) {
        const pair = siblingPairPorts(pairIndex, bugworldYear);
        const ubi = await resolveDbpaPort(pair.unelevated_ubi_port, isPortAvailable);
        const orchestrator = await resolveDbpaPort(pair.orchestrator_port, isPortAvailable);

        if (options.record !== false) {
            const now = new Date().toISOString();

            for (const [serviceName, resolution] of [
                ['unelevated_ubi', ubi],
                ['bughub_orchestrator', orchestrator]
            ]) {
                if (resolution.dbpa_applied) {
                    recordDbpaBump(database, {
                        instance_id: options.instance_id || null,
                        pair_index: pairIndex,
                        service_name: serviceName,
                        requested_port: resolution.requested_port,
                        bound_port: resolution.bound_port,
                        bumps: resolution.bumps,
                        reason: 'sibling_pair_port_occupied'
                    }, now);
                }
            }

            recordLifecycleEvent(database, options.instance_id, 'sibling_pair_described', {
                pair_index: pairIndex,
                unelevated_ubi: ubi,
                orchestrator
            }, now);
        }

        return {
            ...pair,
            reserved: true,
            unelevated_ubi: ubi,
            orchestrator,
            leasable_cells: cellsForPair(pairIndex, bugworldYear).map(cell => ({
                cell_start: cell.cell_start,
                cell_end: cell.cell_end,
                emergency_reserve_port: cell.emergency_reserve_port
            })),
            max_cells: MAX_CELLS_PER_INSTANCE,
            max_services: MAX_SERVICES_PER_INSTANCE
        };
    }

    function getLeaseAllocations(blockId) {
        return database.prepare(`
            SELECT
                allocation_id,
                service_name,
                port,
                protocol,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocations
            WHERE block_id = ?
            ORDER BY port DESC
        `).all(blockId);
    }

    function listLeases() {
        const blocks = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                service_count,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocation_blocks
            ORDER BY allocated_at DESC
        `).all();

        return {
            status: 200,
            body: {
                lease_count: blocks.length,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_size: CELL_SIZE,
                usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                max_pairs: MAX_PAIRS,
                max_cells_per_instance: MAX_CELLS_PER_INSTANCE,
                bugworld_year: bugworldYear,
                jurisdiction: jurisdiction(),
                leases: blocks.map(block => ({
                    ...block,
                    allocation_count: getLeaseAllocations(block.block_id).length
                }))
            }
        };
    }

    function getLeaseLocally(blockId) {
        if (!blockId) {
            return {
                status: 400,
                body: {
                    error: 'block_id is required'
                }
            };
        }

        const block = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                service_count,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocation_blocks
            WHERE block_id = ?
        `).get(blockId);

        if (!block) {
            return {
                status: 404,
                body: {
                    error: `Port block not found: ${blockId}`
                }
            };
        }

        const allocations = getLeaseAllocations(blockId);

        const cells = [];
        let currentCell = null;

        for (const allocation of allocations) {
            const cellStart = Math.floor(allocation.port / CELL_SIZE) * CELL_SIZE;
            const cellEnd = cellStart + CELL_SIZE - 1;

            if (!currentCell || currentCell.cell_start !== cellStart) {
                currentCell = {
                    cell_start: cellStart,
                    cell_end: cellEnd,
                    emergency_reserve_port: cellStart
                };

                cells.push(currentCell);
            }
        }

        return {
            status: 200,
            body: {
                ...block,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_size: CELL_SIZE,
                usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                cells,
                allocation_count: allocations.length,
                allocations
            }
        };
    }

    /*
     * A subsidiary answers its own allocations, but the lease rows
     * live in the dominant's bugbase.db: a local miss defers up.
     * Returns a plain result locally (legacy shape), or a Promise
     * when deferring; route handlers already await results.
     */
    function getLease(blockId) {
        const local = getLeaseLocally(blockId);

        if (!isSubsidiary || local.status !== 404) {
            return local;
        }

        return deferToDominant('getLease', {},
            client => client.getLease(blockId));
    }

    async function verifyLease(blockId) {
        if (!blockId) {
            return {
                status: 400,
                body: {
                    error: 'block_id is required'
                }
            };
        }

        if (isSubsidiary && getLeaseLocally(blockId).status === 404) {
            return deferToDominant('verifyLease', {},
                client => client.verifyLease(blockId));
        }

        const block = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                service_count,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocation_blocks
            WHERE block_id = ?
        `).get(blockId);

        if (!block) {
            return {
                status: 404,
                body: {
                    error: `Port block not found: ${blockId}`
                }
            };
        }

        if (block.lease_state !== 'active') {
            return {
                status: 409,
                body: {
                    error: 'Port block is not active',
                    block_id: block.block_id,
                    lease_state: block.lease_state,
                    message: 'Only an active lease can be verified.',
                    workaround: 'Request a new lease if the required ports are needed again.'
                }
            };
        }

        const allocations = getLeaseAllocations(blockId)
            .filter(allocation => allocation.lease_state === 'active');

        const verificationStartedAt = new Date().toISOString();
        const ports = [];
        let verifiedCount = 0;
        let conflictCount = 0;

        for (const allocation of allocations) {
            const available = await isPortAvailable(allocation.port);

            if (available) {
                verifiedCount++;

                ports.push({
                    port: allocation.port,
                    state: 'verified',
                    authority: 'bughub',
                    allocation_id: allocation.allocation_id,
                    service_name: allocation.service_name,
                    message: `Port ${allocation.port} is recorded active by BUGHUB and is currently bindable.`
                });

                continue;
            }

            conflictCount++;

            const conflict = getPortConflict(allocation.port);

            ports.push({
                port: allocation.port,
                state: 'external_conflict',
                authority: conflict.authority,
                allocation_id: allocation.allocation_id,
                service_name: allocation.service_name,
                message: conflict.message,
                workaround: conflict.workaround,
                dbpa_suggestion: dbpaSequence(allocation.port).slice(1)
            });
        }

        const verificationCompletedAt = new Date().toISOString();
        const verificationState = conflictCount === 0
            ? 'verified'
            : 'degraded';

        recordLifecycleEvent(database, block.instance_id, 'port_lease_verified', {
            block_id: blockId,
            verification_state: verificationState,
            port_count: allocations.length,
            verified_count: verifiedCount,
            conflict_count: conflictCount
        }, verificationCompletedAt);

        logger.warn('Sibling-pair cell lease verification completed', {
            block_id: blockId,
            instance_id: block.instance_id,
            verification_state: verificationState,
            port_count: allocations.length,
            verified_count: verifiedCount,
            conflict_count: conflictCount
        });

        return {
            status: 200,
            body: {
                block_id: block.block_id,
                instance_id: block.instance_id,
                lease_state: block.lease_state,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_size: CELL_SIZE,
                usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                jurisdiction: jurisdiction(),
                verification_state: verificationState,
                verification_started_at: verificationStartedAt,
                verification_completed_at: verificationCompletedAt,
                port_count: allocations.length,
                verified_count: verifiedCount,
                conflict_count: conflictCount,
                ports,
                policy: 'BUGHUB does not terminate unrelated processes automatically.',
                note: 'Verification observes port availability only. It does not terminate, restart, close, or release another process.'
            }
        };
    }

    async function requestLease(instanceId, serviceCount, contiguous = false, options = {}) {
        if (!instanceId) {
            return {
                status: 400,
                body: {
                    error: 'instance_id is required'
                }
            };
        }

        if (!Number.isInteger(serviceCount) || serviceCount < 1) {
            return {
                status: 400,
                body: {
                    error: 'service_count must be a positive integer'
                }
            };
        }

        if (serviceCount > MAX_SERVICES_PER_INSTANCE) {
            return {
                status: 400,
                body: {
                    error: `service_count ${serviceCount} exceeds the maximum of ${MAX_SERVICES_PER_INSTANCE} usable ports per instance (five cells of nine usable ports; the 0-ending port of each cell is emergency reserve)`,
                    max_services_per_instance: MAX_SERVICES_PER_INSTANCE,
                    max_cells_per_instance: MAX_CELLS_PER_INSTANCE,
                    workaround: 'Request at most 45 services for one instance, or use another sibling pair.'
                }
            };
        }

        if (hierarchyMismatchDetected) {
            return hierarchyMismatchRefusal('request_lease');
        }

        /*
         * Subsidiary: defer directly to the dominant. The dominant (central
         * hub) leases the ports in its bugbase.db; this Orchestrator
         * answers its own allocation request only by forwarding it
         * and relaying the dominant's answer. No local lease rows
         * are written here, only the deferral audit event.
         */
        if (isSubsidiary) {
            const deferredPairIndex = options.pair_index !== undefined
                ? options.pair_index
                : config && config.pairIndex !== undefined
                    ? config.pairIndex
                    : hierarchy.inferred_pair_index;
            const payload = {
                instance_id: instanceId,
                service_count: serviceCount,
                contiguous: contiguous === true,
                pair_index: deferredPairIndex,
                deferred_from: options.deferred_from || {
                    bughub_root: hierarchy.bughub_root,
                    pair_folder: hierarchy.pair_folder,
                    pair_index: deferredPairIndex,
                    role: hierarchy.role,
                    depth: hierarchy.depth
                }
            };

            return deferToDominant('requestLease', payload,
                client => client.requestLease(payload));
        }

        const pairIndexColumn = instanceHasPairIndexColumn()
            ? ', pair_index'
            : '';

        let instance = database.prepare(`
            SELECT instance_id${pairIndexColumn}
            FROM bugworld_instances
            WHERE instance_id = ?
        `).get(instanceId);

        if (!instance && options.deferred_from && options.deferred_from.bughub_root) {
            /*
             * Central hub: a subsidiary instance deferring its first
             * lease is registered in the dominant's bugbase.db, so
             * the dominant's record of bindings is complete.
             * FLAGGED design decision: whether registration must
             * instead happen centrally before any lease is an open
             * question for Dbug (instanceRoutes is outside this
             * strand). Only the deferred-from path is recorded; no
             * config/vault contents are read.
             */
            const registeredAt = new Date().toISOString();
            const deferredPairIndex = isValidPairIndex(options.pair_index)
                ? options.pair_index
                : options.deferred_from.pair_index;

            try {
                database.prepare(`
                    INSERT INTO bugworld_instances (
                        instance_id, instance_name, root_path,
                        created_at, updated_at, pair_index, seniority,
                        hierarchy_role, parent_bughub_root,
                        dominant_bughub_root
                    ) VALUES (?, ?, ?, ?, ?, ?, 'subsidiary', 'subsidiary', ?, ?)
                `).run(
                    instanceId,
                    instanceId,
                    options.deferred_from.pair_folder
                        || path.dirname(options.deferred_from.bughub_root),
                    registeredAt,
                    registeredAt,
                    isValidPairIndex(deferredPairIndex) ? deferredPairIndex : null,
                    hierarchy && hierarchy.determined ? hierarchy.bughub_root : null,
                    hierarchy && hierarchy.determined ? hierarchy.dominant_bughub_root : null
                );
            } catch (error) {
                return {
                    status: 409,
                    body: {
                        error: `Could not register deferred instance in dominant bugbase.db: ${error.message}`,
                        instance_id: instanceId
                    }
                };
            }

            recordLifecycleEvent(database, instanceId,
                'hierarchy_deferred_instance_registered', {
                    deferred_from: options.deferred_from
                }, registeredAt);

            instance = database.prepare(`
                SELECT instance_id${pairIndexColumn}
                FROM bugworld_instances
                WHERE instance_id = ?
            `).get(instanceId);
        }

        if (!instance) {
            return {
                status: 404,
                body: {
                    error: `BUGWORLD instance not found: ${instanceId}`
                }
            };
        }

        const pairIndex = resolvePairIndex(instance, options);

        if (!isValidPairIndex(pairIndex)) {
            return {
                status: 400,
                body: {
                    error: `pair_index is required and must be an integer between 1 and ${MAX_PAIRS}; cells are leased only inside that pair's hundred-block`,
                    workaround: 'Pass pair_index in the lease request, record it on the instance, or set config.pairIndex for this Orchestrator.'
                }
            };
        }

        if (contiguous === true) {
            return {
                status: 400,
                body: {
                    error: 'Contiguous allocation is not supported by the cellular allocator',
                    policy: 'BUGHUB leases downward 10-port cells inside the pair hundred-block, with the 0-ending port of each cell held in reserve for emergencies.',
                    workaround: 'Submit the request without contiguous=true.'
                }
            };
        }

        const heldCellStarts = activeCellsForInstance(instanceId);
        const cellsRequired = Math.ceil(serviceCount / USABLE_PORTS_PER_CELL);

        if (heldCellStarts.length + cellsRequired > MAX_CELLS_PER_INSTANCE) {
            recordLifecycleEvent(database, instanceId, 'port_lease_refused', {
                reason: 'instance_cell_limit_reached',
                pair_index: pairIndex,
                service_count: serviceCount,
                cells_already_held: heldCellStarts.length,
                cells_required: cellsRequired,
                max_cells_per_instance: MAX_CELLS_PER_INSTANCE
            }, new Date().toISOString());

            return {
                status: 409,
                body: {
                    error: 'Instance cell limit reached',
                    instance_id: instanceId,
                    pair_index: pairIndex,
                    cells_already_held: heldCellStarts.length,
                    cells_required: cellsRequired,
                    max_cells_per_instance: MAX_CELLS_PER_INSTANCE,
                    policy: 'At most five cells (endings 50-99) may be leased to one instance; the years 2026-2031 are reserved. That is it; do not give any more.',
                    workaround: 'Release an existing lease, request fewer services, or use another sibling pair.'
                }
            };
        }

        const allocation = await allocateCells(pairIndex, serviceCount, heldCellStarts);

        if (allocation.selectedCells.length < allocation.cellsRequired) {
            recordLifecycleEvent(database, instanceId, 'port_lease_refused', {
                reason: 'insufficient_bindable_cells_in_pair_block',
                pair_index: pairIndex,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_available: allocation.selectedCells.length,
                rejected_cells: allocation.rejectedCells
            }, new Date().toISOString());

            logger.warn('Sibling-pair cell allocation incomplete', {
                instance_id: instanceId,
                pair_index: pairIndex,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_selected: allocation.selectedCells.length,
                rejected_cells: allocation.rejectedCells
            });

            return {
                status: 409,
                body: {
                    error: 'Insufficient bindable port cells available in this pair hundred-block',
                    instance_id: instanceId,
                    pair_index: pairIndex,
                    requested_service_count: serviceCount,
                    cells_required: allocation.cellsRequired,
                    cells_available: allocation.selectedCells.length,
                    cell_size: CELL_SIZE,
                    usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                    allocation_strategy: ALLOCATION_STRATEGY,
                    pair: siblingPairPorts(pairIndex, bugworldYear),
                    rejected_cells: allocation.rejectedCells,
                    policy: 'BUGHUB does not terminate unrelated processes automatically, and does not lease outside the pair hundred-block.',
                    workaround: 'Release inactive BUGHUB leases, resolve external conflicts through their owning service lifecycle procedure, request fewer services, or apply the DBPA strategy to a colliding service port.'
                }
            };
        }

        const blockId = crypto.randomUUID();
        const now = new Date().toISOString();
        const cellStarts = allocation.selectedCells.map(cell => cell.cell_start);
        const cellEnds = allocation.selectedCells.map(cell => cell.cell_end);
        const deferredFrom = options.deferred_from || null;
        const recordedSeniority = deferredFrom
            ? 'subsidiary'
            : hierarchy && hierarchy.determined
                ? hierarchy.role
                : config && config.seniority !== undefined
                    ? String(config.seniority)
                    : null;
        const dominantBughubRoot = hierarchy && hierarchy.determined
            ? hierarchy.dominant_bughub_root
            : null;

        database.exec('BEGIN');

        try {
            database.prepare(`
                INSERT INTO port_allocation_blocks (
                    block_id,
                    instance_id,
                    start_port,
                    end_port,
                    service_count,
                    allocation_mode,
                    lease_state,
                    allocated_at,
                    pair_index,
                    cell_direction,
                    jurisdiction_authority,
                    seniority,
                    hierarchy_role,
                    dominant_bughub_root,
                    deferred_from_bughub_root
                )
                VALUES (?, ?, ?, ?, ?, ?, 'active', ?, ?, 'downward', ?, ?, ?, ?, ?)
            `).run(
                blockId,
                instanceId,
                Math.min(...cellStarts),
                Math.max(...cellEnds),
                serviceCount,
                ALLOCATION_MODE,
                now,
                pairIndex,
                deferredFrom
                    ? 'dominant_bughub_orchestrator'
                    : 'bughub_orchestrator',
                recordedSeniority,
                deferredFrom ? 'subsidiary' : recordedSeniority,
                dominantBughubRoot,
                deferredFrom ? deferredFrom.bughub_root || null : null
            );

            database.prepare(`
                UPDATE bugworld_instances
                SET pair_index = ?,
                    seniority = COALESCE(seniority, ?),
                    hierarchy_role = COALESCE(hierarchy_role, ?),
                    dominant_bughub_root = COALESCE(dominant_bughub_root, ?),
                    updated_at = ?
                WHERE instance_id = ?
            `).run(
                pairIndex,
                recordedSeniority,
                deferredFrom ? 'subsidiary' : recordedSeniority,
                dominantBughubRoot,
                now,
                instanceId
            );

            database.prepare(`
                UPDATE sibling_pairs
                SET instance_id = ?,
                    seniority = COALESCE(seniority, ?),
                    hierarchy_role = COALESCE(hierarchy_role, ?),
                    dominant_bughub_root = COALESCE(dominant_bughub_root, ?),
                    updated_at = ?
                WHERE pair_index = ?
            `).run(
                instanceId,
                recordedSeniority,
                deferredFrom ? 'subsidiary' : recordedSeniority,
                dominantBughubRoot,
                now,
                pairIndex
            );

            const allocations = [];
            let serviceIndex = 0;

            for (const selectedCell of allocation.selectedCells) {
                for (const port of selectedCell.usable_ports) {
                    if (serviceIndex >= serviceCount) {
                        break;
                    }

                    const serviceName = `service_${serviceIndex + 1}`;

                    const existing = database.prepare(`
                        SELECT allocation_id
                        FROM port_allocations
                        WHERE port = ?
                    `).get(port);

                    let allocationId;

                    if (existing) {
                        allocationId = existing.allocation_id;

                        database.prepare(`
                            UPDATE port_allocations
                            SET instance_id = ?,
                                service_name = ?,
                                allocation_mode = ?,
                                lease_state = 'active',
                                allocated_at = ?,
                                released_at = NULL,
                                block_id = ?,
                                pair_index = ?,
                                cell_start = ?
                            WHERE allocation_id = ?
                        `).run(
                            instanceId,
                            serviceName,
                            ALLOCATION_MODE,
                            now,
                            blockId,
                            pairIndex,
                            selectedCell.cell_start,
                            allocationId
                        );
                    }
                    else {
                        allocationId = crypto.randomUUID();

                        database.prepare(`
                            INSERT INTO port_allocations (
                                allocation_id,
                                instance_id,
                                service_name,
                                port,
                                protocol,
                                allocation_mode,
                                lease_state,
                                allocated_at,
                                block_id,
                                pair_index,
                                cell_start
                            )
                            VALUES (?, ?, ?, ?, 'tcp', ?, 'active', ?, ?, ?, ?)
                        `).run(
                            allocationId,
                            instanceId,
                            serviceName,
                            port,
                            ALLOCATION_MODE,
                            now,
                            blockId,
                            pairIndex,
                            selectedCell.cell_start
                        );
                    }

                    allocations.push({
                        allocation_id: allocationId,
                        service_name: serviceName,
                        port
                    });

                    serviceIndex++;
                }
            }

            recordLifecycleEvent(database, instanceId, 'port_lease_allocated', {
                block_id: blockId,
                pair_index: pairIndex,
                service_count: serviceCount,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_direction: 'downward',
                deferred_from: deferredFrom,
                dominant_bughub_root: dominantBughubRoot,
                cells: allocation.selectedCells.map(cell => ({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    emergency_reserve_port: cell.emergency_reserve_port
                })),
                allocations
            }, now);

            database.exec('COMMIT');

            logger.info('Sibling-pair cell lease allocated', {
                instance_id: instanceId,
                pair_index: pairIndex,
                block_id: blockId,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_selected: allocation.selectedCells.length,
                allocation_strategy: ALLOCATION_STRATEGY
            });

            return {
                status: 201,
                body: {
                    block_id: blockId,
                    instance_id: instanceId,
                    pair_index: pairIndex,
                    pair: siblingPairPorts(pairIndex, bugworldYear),
                    allocation_mode: ALLOCATION_MODE,
                    allocation_strategy: ALLOCATION_STRATEGY,
                    cell_size: CELL_SIZE,
                    usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                    jurisdiction: jurisdiction(),
                    service_count: serviceCount,
                    cells_required: allocation.cellsRequired,
                    cells: allocation.selectedCells.map(cell => ({
                        cell_start: cell.cell_start,
                        cell_end: cell.cell_end,
                        emergency_reserve_port: cell.emergency_reserve_port,
                        emergency_reserve_state: cell.emergency_reserve_state
                    })),
                    allocations
                }
            };
        }
        catch (error) {
            database.exec('ROLLBACK');
            logger.error('Sibling-pair cell lease failed', {
                error: error.message
            });

            return {
                status: 500,
                body: {
                    error: error.message
                }
            };
        }
    }

    function releaseLeaseLocally(blockId) {
        if (!blockId) {
            return {
                status: 400,
                body: {
                    error: 'block_id is required'
                }
            };
        }

        const block = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                lease_state
            FROM port_allocation_blocks
            WHERE block_id = ?
        `).get(blockId);

        if (!block) {
            return {
                status: 404,
                body: {
                    error: `Port block not found: ${blockId}`
                }
            };
        }

        if (block.lease_state !== 'active') {
            return {
                status: 409,
                body: {
                    error: 'Port block is not active',
                    block_id: block.block_id,
                    lease_state: block.lease_state,
                    message: 'This port block has already been released or is otherwise not active.',
                    workaround: 'No further release action is required.'
                }
            };
        }

        const now = new Date().toISOString();

        database.exec('BEGIN');

        try {
            database.prepare(`
                UPDATE port_allocations
                SET lease_state = 'released',
                    released_at = ?
                WHERE block_id = ?
                  AND lease_state = 'active'
            `).run(now, blockId);

            database.prepare(`
                UPDATE port_allocation_blocks
                SET lease_state = 'released',
                    released_at = ?
                WHERE block_id = ?
            `).run(now, blockId);

            recordLifecycleEvent(database, block.instance_id, 'port_lease_released', {
                block_id: blockId,
                released_at: now
            }, now);

            database.exec('COMMIT');

            logger.info('Sibling-pair cell lease released', {
                block_id: blockId,
                instance_id: block.instance_id
            });

            return {
                status: 200,
                body: {
                    block_id: blockId,
                    instance_id: block.instance_id,
                    lease_state: 'released',
                    released_at: now,
                    allocation_strategy: ALLOCATION_STRATEGY,
                    message: 'BUGHUB lease records were released. The allocator does not terminate or close processes directly.',
                    note: 'If an unrelated process still holds a port, it must be stopped through its own controlled lifecycle procedure before that port can be leased again.'
                }
            };
        }
        catch (error) {
            database.exec('ROLLBACK');
            logger.error('Sibling-pair cell release failed', {
                error: error.message
            });

            return {
                status: 500,
                body: {
                    error: error.message
                }
            };
        }
    }

    /*
     * The dominant releases ports, so a subsidiary defers release
     * directly to the dominant too. A legacy block that only exists locally
     * (leased before the hierarchy was determined) is released
     * locally only if the dominant does not know it. Release is
     * allowed even under a declared-vs-verified mismatch: freeing
     * ports through the verified path cannot create a collision.
     * Returns a plain result locally, or a Promise when deferring.
     */
    function releaseLease(blockId) {
        if (!isSubsidiary || !blockId) {
            return releaseLeaseLocally(blockId);
        }

        return (async () => {
            const deferred = await deferToDominant('releaseLease', {},
                client => client.releaseLease(blockId));

            if (deferred.status === 404
                && getLeaseLocally(blockId).status === 200) {
                const local = releaseLeaseLocally(blockId);

                return {
                    status: local.status,
                    body: {
                        ...local.body,
                        released_locally_legacy_block: true,
                        hierarchy: hierarchySummary()
                    }
                };
            }

            return deferred;
        })();
    }

    return {
        listLeases,
        getLease,
        requestLease,
        verifyLease,
        releaseLease,
        describePair,
        describeHierarchy,
        hierarchy: hierarchySummary(),
        bugworldYear,
        recordDbpaBump(bump) {
            return recordDbpaBump(database, bump, new Date().toISOString());
        }
    };
}

const TOP_ORCHESTRATOR_FIRST_YEAR = 2026;
const TOP_ORCHESTRATOR_LAST_YEAR = 2049;

/* Yearly port of the top-seniority .bughub Orchestrator: the
 * Bugworld year itself, 2026..2049. Years turn at the Chinese
 * New Year new moon (2026->2027 canonical 2027-02-06T15:56:07.253000Z;
 * exact root-find .253204Z). */
function topOrchestratorPort(bugworldYear) {
    if (!Number.isInteger(bugworldYear)
        || bugworldYear < TOP_ORCHESTRATOR_FIRST_YEAR
        || bugworldYear > TOP_ORCHESTRATOR_LAST_YEAR) {
        throw new RangeError(
            `bugworld_year must be an integer between ${TOP_ORCHESTRATOR_FIRST_YEAR} and ${TOP_ORCHESTRATOR_LAST_YEAR}: ${bugworldYear}`
        );
    }
    return bugworldYear;
}

/* Five lease cells for bugworld_project_<projectIndex>, 0..9.
 * Project 0 is pair_index 1 (block 5000), project 9 pair 10. */
function cellsForProject(projectIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    if (!Number.isInteger(projectIndex) || projectIndex < 0 || projectIndex > 9) {
        throw new RangeError(`project_index must be an integer between 0 and 9: ${projectIndex}`);
    }
    return cellsForPair(projectIndex + 1, bugworldYear).map(cell => ({
        project_index: projectIndex,
        project_name: `bugworld_project_${projectIndex}`,
        ...cell
    }));
}


module.exports = {
    createPortAllocator,
    CELL_SIZE,
    USABLE_PORTS_PER_CELL,
    MAX_PAIRS,
    MAX_CELLS_PER_INSTANCE,
    MAX_SERVICES_PER_INSTANCE,
    ALLOCATION_MODE,
    ALLOCATION_STRATEGY,
    DEFAULT_BUGWORLD_YEAR,
    CANONICAL_SERVICES,
    orchestratorEndingForYear,
    canonicalRootServices,
    canonicalServicesForPair,
    isValidPairIndex,
    siblingPairPorts,
    siblingPairTable,
    reservedSiblingPorts,
    isReservedSiblingPort,
    isEmergencyReservePort,
    cellsForPair,
    topOrchestratorPort,
    cellsForProject,
    usablePortsInCell,
    isLeasableCellPort,
    dbpaSequence,
    resolveDbpaPort,
    determineHierarchy,
    scanMachineHierarchy,
    verifiedPair,
    isValidScenarioTwoInstanceCount,
    SCENARIO_TWO_MIN_INSTANCES,
    SCENARIO_TWO_MAX_INSTANCES,
    hierarchyMismatch,
    normalizeDeclaredHierarchy,
    createHttpDominantClient,
    ensureV22Schema,
    seedReservations,
    recordHierarchy,
    recordLifecycleEvent,
    recordDbpaBump
};
EOF_ALLOCATORJS

log_section "Writing the control service's health-check page"
# src/routes/healthRoutes.js — verbatim port of build_bughub_orchestrator.ps1.
write_new_file "$BUGHUB_SRC_ROUTES_ROOT/healthRoutes.js" 0 <<'EOF_HEALTHJS'
'use strict';

function registerHealthRoutes(router, config, startedAt) {
    router.get(`${config.apiPrefix}/health`, () => {
        return {
            status: 200,
            body: {
                status: 'ok',
                service: config.serviceName,
                scope: config.scope,
                machine_name: config.machineName,
                bughub_root: config.bughubRoot,
                schema_version: config.schemaVersion,
                uptime: Math.floor((Date.now() - startedAt) / 1000),
                timestamp: new Date().toISOString()
            }
        };
    });
}

module.exports = {
    registerHealthRoutes
};
EOF_HEALTHJS

log_section "Writing the control service's machine pages"
# src/routes/machineRoutes.js — verbatim port of build_bughub_orchestrator.ps1.
write_new_file "$BUGHUB_SRC_ROUTES_ROOT/machineRoutes.js" 0 <<'EOF_MACHINEJS'
'use strict';

function registerMachineRoutes(router, config) {
    router.get(`${config.apiPrefix}/machine`, () => {
        return {
            status: 200,
            body: {
                machine_name: config.machineName,
                bughub_root: config.bughubRoot,
                database_path: config.databasePath,
                database_driver: config.databaseDriver,
                listen_host: config.listenHost,
                listen_port: config.listenPort,
                api_prefix: config.apiPrefix,
                secondary_lease_range_start: config.secondaryLeaseRangeStart,
                secondary_lease_range_end: config.secondaryLeaseRangeEnd,
                allocation_modes: config.allocationModes,
                schema_version: config.schemaVersion
            }
        };
    });
}

module.exports = {
    registerMachineRoutes
};
EOF_MACHINEJS

log_section "Writing the control service's booking pages"
# src/routes/reservationRoutes.js — verbatim port of build_bughub_orchestrator.ps1.
write_new_file "$BUGHUB_SRC_ROUTES_ROOT/reservationRoutes.js" 0 <<'EOF_RESERVATIONJS'
'use strict';

function registerReservationRoutes(router, database, config) {
    router.get(`${config.apiPrefix}/reservations`, () => {
        const reservations = database.prepare(`
            SELECT
                reservation_id,
                range_start,
                range_end,
                scope,
                owner,
                authority,
                reason,
                reserved_at,
                released_at
            FROM port_reservations
            ORDER BY range_start
        `).all();

        return {
            status: 200,
            body: {
                reservations
            }
        };
    });
}

module.exports = {
    registerReservationRoutes
};
EOF_RESERVATIONJS

log_section "Writing the control service's tenancy pages"
# src/routes/instanceRoutes.js — port of the REAL file
# (workspace/user/files/instanceRoutes.js): register (with reconcile on
# re-register), heartbeat, deregister, list, get. This FIXES OPEN-12:
# the real INSERT uses the live bugworld_instances shape, and the v2
# schema now matches that shape (is_primary, workspace_root,
# protocol_version, health, registered_at, last_heartbeat_at,
# deregistered_at; status DEFAULT 'registered', no restrictive CHECK).
write_new_file "$BUGHUB_SRC_ROUTES_ROOT/instanceRoutes.js" 0 <<'EOF_INSTANCEJS'
'use strict';

const crypto = require('node:crypto');
const fs = require('node:fs');


function getInstance(database, instanceId) {
    return database.prepare(`
        SELECT
            instance_id,
            instance_name,
            root_path,
            workspace_root,
            guid_ba,
            guid_ca,
            protocol_version,
            is_primary,
            status,
            health,
            created_at,
            updated_at,
            registered_at,
            last_heartbeat_at,
            deregistered_at
        FROM bugworld_instances
        WHERE instance_id = ?
    `).get(instanceId);
}


function countActiveLeases(database, instanceId) {
    return database.prepare(`
        SELECT COUNT(*) AS count
        FROM port_allocation_blocks
        WHERE instance_id = ?
          AND lease_state = 'active'
    `).get(instanceId).count;
}


function getActiveLeases(database, instanceId) {
    return database.prepare(`
        SELECT
            block_id,
            start_port,
            end_port,
            service_count,
            allocation_mode,
            lease_state,
            allocated_at
        FROM port_allocation_blocks
        WHERE instance_id = ?
          AND lease_state = 'active'
        ORDER BY allocated_at DESC
    `).all(instanceId);
}


function findExistingInstance(database, instanceId, rootPath) {
    return database.prepare(`
        SELECT instance_id
        FROM bugworld_instances
        WHERE instance_id = ?
           OR root_path = ?
        LIMIT 1
    `).get(instanceId, rootPath);
}


function registerInstanceRoutes(router, database, config, logger, portAllocator) {
    // MCP server -> boss Orchestrator registration ping + heartbeat
    // (Douglas ruling 2026-12-18): each of the four MCP servers
    // (UBI+UCI in both Bug Worlds) pings its respective boss in the
    // Bughub Orchestrator at startup and heartbeats regularly, so the
    // Orchestrator is aware it exists. Last-seen/status recorded here
    // in bugbase.db (mcp_server_heartbeats).
    database.prepare(`
        CREATE TABLE IF NOT EXISTS mcp_server_heartbeats (
            server_key TEXT PRIMARY KEY,
            service TEXT,
            node TEXT,
            elevation TEXT,
            port INTEGER,
            canonical_port INTEGER,
            port_ending INTEGER,
            instance_id TEXT,
            guid_ba TEXT,
            guid_ca TEXT,
            process_id INTEGER,
            status TEXT,
            health TEXT,
            event TEXT,
            started_at TEXT,
            first_seen_at TEXT,
            last_seen_at TEXT,
            last_status_change TEXT,
            heartbeat_count INTEGER NOT NULL DEFAULT 0
        )
    `).run();
    // Storage design (2026-12-18): do NOT append every heartbeat.
    // One row per MCP service, overwritten each beat (last_seen,
    // status, heartbeat_count, first_seen, last_status_change).
    // Beat every 15s; stale after 45s, offline after 60s (3-4
    // missed). Only transitions are logged as events, never every
    // beat: no unbounded growth.
    database.prepare(`
        CREATE TABLE IF NOT EXISTS mcp_server_events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            server_key TEXT NOT NULL,
            from_status TEXT,
            to_status TEXT NOT NULL,
            at TEXT NOT NULL
        )
    `).run();
    const effectiveStatus = (lastSeenAt, nowMs) => {
        const ageSeconds = (nowMs - Date.parse(lastSeenAt)) / 1000;
        if (ageSeconds <= 45) return 'online';
        if (ageSeconds <= 60) return 'stale';
        return 'offline';
    };
    const recordTransition = (serverKey, fromStatus, toStatus, now) => {
        database.prepare(
            'INSERT INTO mcp_server_events (server_key, from_status, to_status, at) VALUES (?, ?, ?, ?)'
        ).run(serverKey, fromStatus, toStatus, now);
        logger.info('MCP server status transition', {
            server_key: serverKey, from_status: fromStatus, to_status: toStatus
        });
    };
    const staleChecker = setInterval(() => {
        try {
            const nowMs = Date.now();
            const now = new Date(nowMs).toISOString();
            const rows = database.prepare(
                'SELECT server_key, status, last_seen_at FROM mcp_server_heartbeats'
            ).all();
            for (const row of rows) {
                const eff = effectiveStatus(row.last_seen_at, nowMs);
                if (eff !== row.status) {
                    database.prepare(
                        'UPDATE mcp_server_heartbeats SET status = ?, last_status_change = ? WHERE server_key = ?'
                    ).run(eff, now, row.server_key);
                    recordTransition(row.server_key, row.status, eff, now);
                }
            }
        } catch (error) {
            logger.error('MCP heartbeat stale check failed', { error: error.message });
        }
    }, 15000);
    if (staleChecker.unref) staleChecker.unref();

    router.post(`${config.apiPrefix}/mcp-servers/heartbeat`, (body) => {
        const now = new Date().toISOString();
        const node = body.node || null;
        const port = Number(body.port) || null;
        if (!node || !port) {
            return { status: 400, body: { error: 'node and port are required' } };
        }
        const serverKey = body.server_key || `${node}:${port}`;
        const previous = database.prepare(
            'SELECT status FROM mcp_server_heartbeats WHERE server_key = ?'
        ).get(serverKey);
        database.prepare(`
            INSERT INTO mcp_server_heartbeats (
                server_key, service, node, elevation, port, canonical_port,
                port_ending, instance_id, guid_ba, guid_ca, process_id,
                status, health, event, started_at, first_seen_at,
                last_seen_at, last_status_change, heartbeat_count)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
            ON CONFLICT(server_key) DO UPDATE SET
                service = excluded.service, node = excluded.node,
                elevation = excluded.elevation, port = excluded.port,
                canonical_port = excluded.canonical_port,
                port_ending = excluded.port_ending,
                instance_id = excluded.instance_id,
                guid_ba = excluded.guid_ba, guid_ca = excluded.guid_ca,
                process_id = excluded.process_id, status = 'online',
                health = excluded.health, event = excluded.event,
                started_at = excluded.started_at,
                last_seen_at = excluded.last_seen_at,
                last_status_change = CASE
                    WHEN mcp_server_heartbeats.status <> 'online'
                    THEN excluded.last_status_change
                    ELSE mcp_server_heartbeats.last_status_change END,
                heartbeat_count = mcp_server_heartbeats.heartbeat_count + 1
        `).run(serverKey, body.service || null, node,
            body.elevation || 'unelevated', port,
            Number(body.canonical_port) || null,
            Number(body.port_ending) || null,
            body.instance_id || null, body.guid_ba || null,
            body.guid_ca || null, Number(body.pid) || null,
            'online', body.health || 'ok',
            body.event || 'heartbeat', body.started_at || null, now, now, now);
        if (!previous) {
            recordTransition(serverKey, null, 'online', now);
        } else if (previous.status !== 'online') {
            recordTransition(serverKey, previous.status, 'online', now);
        }
        if (body.instance_id) {
            database.prepare(`
                UPDATE bugworld_instances
                SET last_heartbeat_at = ?, health = 'ok', updated_at = ?
                WHERE instance_id = ?
            `).run(now, now, body.instance_id);
        }
        logger.info('MCP server heartbeat received', {
            server_key: serverKey, node, port, event: body.event || 'heartbeat'
        });
        const row = database.prepare(
            'SELECT * FROM mcp_server_heartbeats WHERE server_key = ?'
        ).get(serverKey);
        return { status: 200, body: { status: 'ok', boss: 'bughub-orchestrator',
            server_key: serverKey, last_seen_at: row.last_seen_at,
            heartbeat_count: row.heartbeat_count } };
    });

    router.get(`${config.apiPrefix}/mcp-servers`, () => {
        const nowMs = Date.now();
        const rows = database.prepare(
            'SELECT * FROM mcp_server_heartbeats ORDER BY port'
        ).all().map((row) => ({ ...row,
            effective_status: effectiveStatus(row.last_seen_at, nowMs),
            last_seen_age_seconds: Math.round(
                (nowMs - Date.parse(row.last_seen_at)) / 1000) }));
        return { status: 200, body: { status: 'ok', count: rows.length,
            heartbeat_interval_seconds: 15, stale_after_seconds: 45,
            offline_after_seconds: 60, mcp_servers: rows } };
    });

    router.post(`${config.apiPrefix}/instances/register`, (body) => {
        const instanceId = body.instance_id === undefined ? null : body.instance_id;
        const instanceName = body.instance_name;
        const rootPath = body.root_path;
        const workspaceRoot = body.workspace_root === undefined ? null : body.workspace_root;
        const guidBa = body.guid_ba === undefined ? null : body.guid_ba;
        const guidCa = body.guid_ca === undefined ? null : body.guid_ca;
        const protocolVersion = body.protocol_version === undefined ? null : body.protocol_version;
        const isPrimary = body.is_primary === true;
        const now = new Date().toISOString();


        if (!instanceName || !rootPath) {
            return {
                status: 400,
                body: {
                    error: 'instance_name and root_path are required'
                }
            };
        }


        if (isPrimary) {
            return {
                status: 403,
                body: {
                    error: 'PRIMARY BUGWORLD instances are not eligible for .bughub port leasing'
                }
            };
        }


        if (!fs.existsSync(rootPath)) {
            return {
                status: 400,
                body: {
                    error: `root_path does not exist: ${rootPath}`
                }
            };
        }


        if (workspaceRoot && !fs.existsSync(workspaceRoot)) {
            return {
                status: 400,
                body: {
                    error: `workspace_root does not exist: ${workspaceRoot}`
                }
            };
        }


        const existing = findExistingInstance(database, instanceId, rootPath);


        if (existing) {
            const existingInstanceId = existing.instance_id;


            database.prepare(`
                UPDATE bugworld_instances
                SET instance_id = ?,
                    instance_name = ?,
                    root_path = ?,
                    workspace_root = ?,
                    guid_ba = ?,
                    guid_ca = ?,
                    protocol_version = ?,
                    status = 'registered',
                    health = 'unknown',
                    updated_at = ?,
                    registered_at = COALESCE(registered_at, ?),
                    deregistered_at = NULL
                WHERE instance_id = ?
            `).run(
                instanceId || existingInstanceId,
                instanceName,
                rootPath,
                workspaceRoot,
                guidBa,
                guidCa,
                protocolVersion,
                now,
                now,
                existingInstanceId
            );


            logger.info('BUGWORLD instance registration reconciled', {
                instance_id: instanceId || existingInstanceId,
                root_path: rootPath
            });


            return {
                status: 200,
                body: {
                    instance_id: instanceId || existingInstanceId,
                    instance_name: instanceName,
                    root_path: rootPath,
                    workspace_root: workspaceRoot,
                    guid_ba: guidBa,
                    guid_ca: guidCa,
                    protocol_version: protocolVersion,
                    is_primary: false,
                    status: 'registered',
                    health: 'unknown',
                    registered_at: now,
                    reconciled: true
                }
            };
        }


        const newInstanceId = instanceId || crypto.randomUUID();


        database.prepare(`
            INSERT INTO bugworld_instances (
                instance_id,
                instance_name,
                root_path,
                workspace_root,
                guid_ba,
                guid_ca,
                protocol_version,
                is_primary,
                status,
                health,
                created_at,
                updated_at,
                registered_at,
                last_heartbeat_at
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, 0, 'registered', 'unknown', ?, ?, ?, ?)
        `).run(
            newInstanceId,
            instanceName,
            rootPath,
            workspaceRoot,
            guidBa,
            guidCa,
            protocolVersion,
            now,
            now,
            now,
            now
        );


        logger.info('BUGWORLD instance registered', {
            instance_id: newInstanceId,
            root_path: rootPath
        });


        return {
            status: 201,
            body: {
                instance_id: newInstanceId,
                instance_name: instanceName,
                root_path: rootPath,
                workspace_root: workspaceRoot,
                guid_ba: guidBa,
                guid_ca: guidCa,
                protocol_version: protocolVersion,
                is_primary: false,
                status: 'registered',
                health: 'unknown',
                registered_at: now,
                reconciled: false
            }
        };
    });


    router.post(`${config.apiPrefix}/instances/:instanceId/heartbeat`, (body, parameters) => {
        const instanceId = parameters.instanceId;
        const now = new Date().toISOString();
        const health = body.health || 'ok';


        if (!['ok', 'degraded', 'unhealthy'].includes(health)) {
            return {
                status: 400,
                body: {
                    error: 'health must be one of: ok, degraded, unhealthy'
                }
            };
        }


        const instance = getInstance(database, instanceId);


        if (!instance) {
            return {
                status: 404,
                body: {
                    error: `BUGWORLD instance not found: ${instanceId}`
                }
            };
        }


        if (instance.status === 'deregistered') {
            return {
                status: 409,
                body: {
                    error: 'Instance is deregistered',
                    instance_id: instanceId,
                    status: instance.status,
                    workaround: 'Register the instance again before sending heartbeats.'
                }
            };
        }


        database.prepare(`
            UPDATE bugworld_instances
            SET health = ?,
                last_heartbeat_at = ?,
                updated_at = ?
            WHERE instance_id = ?
        `).run(health, now, now, instanceId);


        logger.info('BUGWORLD instance heartbeat received', {
            instance_id: instanceId,
            health
        });


        return {
            status: 200,
            body: {
                instance_id: instanceId,
                status: instance.status,
                health,
                last_heartbeat_at: now
            }
        };
    });


    router.post(`${config.apiPrefix}/instances/:instanceId/deregister`, (body, parameters) => {
        const instanceId = parameters.instanceId;
        const releaseActiveLeases = body.release_active_leases === true;
        const now = new Date().toISOString();


        const instance = getInstance(database, instanceId);


        if (!instance) {
            return {
                status: 404,
                body: {
                    error: `BUGWORLD instance not found: ${instanceId}`
                }
            };
        }


        if (instance.status === 'deregistered') {
            return {
                status: 409,
                body: {
                    error: 'Instance is already deregistered',
                    instance_id: instanceId,
                    status: instance.status,
                    deregistered_at: instance.deregistered_at
                }
            };
        }


        const activeLeaseCount = countActiveLeases(database, instanceId);


        if (activeLeaseCount > 0 && !releaseActiveLeases) {
            return {
                status: 409,
                body: {
                    error: 'Instance owns active port leases',
                    instance_id: instanceId,
                    active_lease_count: activeLeaseCount,
                    active_leases: getActiveLeases(database, instanceId),
                    workaround: 'Release the active leases first, or submit the request with release_active_leases=true.'
                }
            };
        }


        const releasedLeases = [];


        if (releaseActiveLeases) {
            const activeLeases = getActiveLeases(database, instanceId);


            for (const lease of activeLeases) {
                const result = portAllocator.releaseLease(lease.block_id);


                if (result.status === 200) {
                    releasedLeases.push({
                        block_id: lease.block_id,
                        lease_state: 'released'
                    });
                }
            }
        }


        database.prepare(`
            UPDATE bugworld_instances
            SET status = 'deregistered',
                health = 'unknown',
                updated_at = ?,
                deregistered_at = ?
            WHERE instance_id = ?
        `).run(now, now, instanceId);


        logger.info('BUGWORLD instance deregistered', {
            instance_id: instanceId,
            released_lease_count: releasedLeases.length
        });


        return {
            status: 200,
            body: {
                instance_id: instanceId,
                status: 'deregistered',
                deregistered_at: now,
                released_lease_count: releasedLeases.length,
                released_leases: releasedLeases,
                message: 'Instance registry record was marked deregistered. Historical registry and lease records remain retained.',
                policy: 'BUGHUB does not delete BUGWORLD roots, workspaces, external backups, or unrelated files during deregistration.'
            }
        };
    });


    router.get(`${config.apiPrefix}/instances`, () => {
        const instances = database.prepare(`
            SELECT
                instance_id,
                instance_name,
                root_path,
                workspace_root,
                guid_ba,
                guid_ca,
                protocol_version,
                is_primary,
                status,
                health,
                created_at,
                updated_at,
                registered_at,
                last_heartbeat_at,
                deregistered_at
            FROM bugworld_instances
            ORDER BY created_at DESC
        `).all();


        return {
            status: 200,
            body: {
                instance_count: instances.length,
                instances: instances.map(instance => ({
                    ...instance,
                    active_lease_count: countActiveLeases(database, instance.instance_id)
                }))
            }
        };
    });


    router.get(`${config.apiPrefix}/instances/:instanceId`, (body, parameters) => {
        const instance = getInstance(database, parameters.instanceId);


        if (!instance) {
            return {
                status: 404,
                body: {
                    error: `BUGWORLD instance not found: ${parameters.instanceId}`
                }
            };
        }


        return {
            status: 200,
            body: {
                ...instance,
                active_lease_count: countActiveLeases(database, instance.instance_id),
                active_leases: getActiveLeases(database, instance.instance_id)
            }
        };
    });
}


module.exports = {
    registerInstanceRoutes
};
EOF_INSTANCEJS

log_section "Writing the control service's port-lease pages"
# src/routes/leaseRoutes.js — port of the REAL file
# (workspace/user/files/leaseRoutes.js). This FIXES Q1, the startup-fatal
# crash: the real file takes (router, config, portAllocator) and the
# factory passes config. All five routes are restored (list, get,
# request, verify, release).
write_new_file "$BUGHUB_SRC_ROUTES_ROOT/leaseRoutes.js" 0 <<'EOF_LEASEJS'
'use strict';

function registerLeaseRoutes(router, config, portAllocator) {
    router.get(`${config.apiPrefix}/port-leases`, () => {
        return portAllocator.listLeases();
    });

    router.get(`${config.apiPrefix}/port-leases/:blockId`, (body, parameters) => {
        return portAllocator.getLease(parameters.blockId);
    });

    router.post(`${config.apiPrefix}/port-leases/request`, async (body) => {
        return await portAllocator.requestLease(
            body.instance_id,
            body.service_count,
            body.contiguous === true
        );
    });

    router.post(`${config.apiPrefix}/port-leases/:blockId/verify`, (body, parameters) => {
        return portAllocator.verifyLease(parameters.blockId);
    });

    router.post(`${config.apiPrefix}/port-leases/:blockId/release`, (body, parameters) => {
        return portAllocator.releaseLease(parameters.blockId);
    });
}

module.exports = {
    registerLeaseRoutes
};
EOF_LEASEJS

log_section "Writing the control service's starter file"
# src/serviceFactory.js — port of the REAL file
# (workspace/user/files/serviceFactory.js). The real factory awaits async
# route handlers (the cellular allocator is async), returns 500 (not 400)
# on request-handling failure, and logs the request path. This is
# required by the cellular allocator port (Q3).
write_new_file "$BUGHUB_SRC_ROOT/serviceFactory.js" 0 <<'EOF_FACTORYJS'
'use strict';

const http = require('node:http');
const { resolveConfig } = require('./config');
const { openDatabase } = require('./database');
const { createLogger } = require('./logger');
const { createPortAllocator } = require('./portAllocator');
const { registerHealthRoutes } = require('./routes/healthRoutes');
const { registerMachineRoutes } = require('./routes/machineRoutes');
const { registerReservationRoutes } = require('./routes/reservationRoutes');
const { registerInstanceRoutes } = require('./routes/instanceRoutes');
const { registerLeaseRoutes } = require('./routes/leaseRoutes');


function createRouter() {
    const routes = [];


    return {
        get(path, handler) {
            routes.push({
                method: 'GET',
                path,
                handler
            });
        },
        post(path, handler) {
            routes.push({
                method: 'POST',
                path,
                handler
            });
        },
        routes
    };
}


function createService() {
    const config = resolveConfig();
    const logger = createLogger();
    const startedAt = Date.now();


    if (config.dryRun) {
        logger.info('BUGHUB orchestrator dry-run validation started', {
            bughub_root: config.bughubRoot,
            database_path: config.databasePath,
            listen_host: config.listenHost,
            listen_port: config.listenPort
        });


        const database = openDatabase(config.databasePath);


        const reservationCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM port_reservations
        `).get().count;


        const instanceCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM bugworld_instances
        `).get().count;


        const allocationCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM port_allocations
        `).get().count;


        database.close();


        logger.info('BUGHUB orchestrator dry-run validation passed', {
            reservation_count: reservationCount,
            instance_count: instanceCount,
            allocation_count: allocationCount
        });


        return {
            start() {
                logger.info('Dry-run complete. Service was not started.');
            }
        };
    }


    const database = openDatabase(config.databasePath);
    const router = createRouter();
    const portAllocator = createPortAllocator(database, config, logger);


    registerHealthRoutes(router, config, startedAt);
    registerMachineRoutes(router, config);
    registerReservationRoutes(router, database, config);
    registerInstanceRoutes(router, database, config, logger, portAllocator);
    registerLeaseRoutes(router, config, portAllocator);


    const server = http.createServer((request, response) => {
        const url = new URL(request.url, `http://${request.headers.host || '127.0.0.1'}`);
        const pathName = url.pathname;
        // CORS (2026-12-18): dashboard polls health from the browser.
        response.setHeader('Access-Control-Allow-Origin', '*');
        response.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
        response.setHeader('Access-Control-Allow-Headers', 'Content-Type');
        if (request.method === 'OPTIONS') {
            response.writeHead(204);
            response.end();
            return;
        }


        for (const route of router.routes) {
            if (route.method !== request.method) {
                continue;
            }


            const parameterNames = [];
            const routePattern = route.path
                .replace(/:([A-Za-z0-9_]+)/g, (match, name) => {
                    parameterNames.push(name);
                    return '([^/]+)';
                });


            const match = pathName.match(new RegExp(`^${routePattern}$`));


            if (!match) {
                continue;
            }


            const parameters = {};


            parameterNames.forEach((name, index) => {
                parameters[name] = decodeURIComponent(match[index + 1]);
            });


            if (request.method === 'POST') {
                let rawBody = '';


                request.on('data', chunk => {
                    rawBody += chunk;
                });


                request.on('end', async () => {
                    try {
                        const requestBody = rawBody
                            ? JSON.parse(rawBody)
                            : {};


                        const result = await route.handler(requestBody, parameters);


                        if (!result || typeof result.status !== 'number' || !result.body) {
                            throw new Error('Route handler returned an invalid response');
                        }


                        response.writeHead(result.status, {
                            'Content-Type': 'application/json'
                        });


                        response.end(JSON.stringify(result.body));
                    }
                    catch (error) {
                        logger.error('Request handling failed', {
                            path: pathName,
                            error: error.message
                        });


                        response.writeHead(500, {
                            'Content-Type': 'application/json'
                        });


                        response.end(JSON.stringify({
                            error: 'Request handling failed',
                            detail: error.message
                        }));
                    }
                });


                return;
            }


            Promise.resolve(route.handler({}, parameters))
                .then(result => {
                    if (!result || typeof result.status !== 'number' || !result.body) {
                        throw new Error('Route handler returned an invalid response');
                    }


                    response.writeHead(result.status, {
                        'Content-Type': 'application/json'
                    });


                    response.end(JSON.stringify(result.body));
                })
                .catch(error => {
                    logger.error('Request handling failed', {
                        path: pathName,
                        error: error.message
                    });


                    response.writeHead(500, {
                        'Content-Type': 'application/json'
                    });


                    response.end(JSON.stringify({
                        error: 'Request handling failed',
                        detail: error.message
                    }));
                });


            return;
        }


        response.writeHead(404, {
            'Content-Type': 'application/json'
        });


        response.end(JSON.stringify({
            error: 'Endpoint not found'
        }));
    });


    return {
        start() {
            server.listen(config.listenPort, config.listenHost, () => {
                logger.info('BUGHUB orchestrator listening', {
                    listen_host: config.listenHost,
                    listen_port: config.listenPort,
                    health_path: `${config.apiPrefix}/health`
                });
            });
        }
    };
}


module.exports = {
    createService
};
EOF_FACTORYJS

log_section "Writing the control service's main file"
# src/main.js — verbatim port of build_bughub_orchestrator.ps1.
# (The scaffold says src/main.ts; see OPEN-03. No TypeScript rewrite.)
write_new_file "$BUGHUB_SRC_ROOT/main.js" 0 <<'EOF_MAINJS'
'use strict';

const { createService } = require('./serviceFactory');

const service = createService();

service.start();
EOF_MAINJS
log_ok "Done: the control service's folders and files are written. Next: installing its extra pieces and starting it."

# ---------------------------------------------------------------------------
# OVERLAY portAllocator v2.2 drafts (fork design): downward five cells,
# zero-reserve, DBPA recording, everything through bugbase.db. Copied
# from ../orchestrator/ when present (local repo layout); otherwise the
# REAL v2.2 allocator embedded above (byte-identical to
# orchestrator/portAllocator.v2.2-draft.js, RUN4 2026-12-20) is used -
# no stub, standalone-safe.
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ORCH_DRAFT_DIR="$SCRIPT_DIR/../orchestrator"
if [ -f "$ORCH_DRAFT_DIR/portAllocator.v2.2-draft.js" ]; then
    cp "$ORCH_DRAFT_DIR/portAllocator.v2.2-draft.js" "$BUGHUB_SRC_ROOT/portAllocator.js"
    python3 - "$BUGHUB_SRC_ROOT/portAllocator.js" "$((5000 + ${ORCH_YEAR_ENDING:-26}))" <<'EOF_ALLOCYEAR'
import re, sys
path, base = sys.argv[1], sys.argv[2]
text = open(path, encoding='utf-8').read()
text = re.sub(r'const ORCHESTRATOR_BASE_PORT = \d+;( // derived:[^\n]*)?',
              f'const ORCHESTRATOR_BASE_PORT = {base}; // derived: 5000 + Bugworld year ending', text)
open(path, 'w', encoding='utf-8').write(text)
EOF_ALLOCYEAR
    [ -f "$ORCH_DRAFT_DIR/database.v2.2-draft.js" ] && cp "$ORCH_DRAFT_DIR/database.v2.2-draft.js" "$BUGHUB_SRC_ROOT/database.js"
    [ -f "$ORCH_DRAFT_DIR/serviceFactory.v2.2-draft.js" ] && cp "$ORCH_DRAFT_DIR/serviceFactory.v2.2-draft.js" "$BUGHUB_SRC_ROOT/serviceFactory.js"
    [ -f "$ORCH_DRAFT_DIR/leaseRoutes.v2.2-draft.js" ] && cp "$ORCH_DRAFT_DIR/leaseRoutes.v2.2-draft.js" "$BUGHUB_SRC_ROUTES_ROOT/leaseRoutes.js"
    log_ok "portAllocator v2.2 draft overlay applied (downward cells, bugbase.db leases)."
else
    python3 - "$BUGHUB_SRC_ROOT/portAllocator.js" "$((5000 + ${ORCH_YEAR_ENDING:-26}))" <<'EOF_ALLOCYEAR2'
import re, sys
path, base = sys.argv[1], sys.argv[2]
text = open(path, encoding='utf-8').read()
text = re.sub(r'const ORCHESTRATOR_BASE_PORT = \d+;( // derived:[^\n]*)?',
              f'const ORCHESTRATOR_BASE_PORT = {base}; // derived: 5000 + Bugworld year ending', text)
open(path, 'w', encoding='utf-8').write(text)
EOF_ALLOCYEAR2
    log_ok "portAllocator: real v2.2 allocator embedded in this script used (five lease cells (endings 50-99), bugbase.db leases); no overlay beside script needed."
fi

# ---------------------------------------------------------------------------
# STEP 4 — INSTALL, DRY-RUN, START ORCHESTRATOR, VERIFY HEALTH (R-07 step 4)
#   Per the .ps1 build script's "Next controlled validation": npm install,
#   then node src/main.js --dry-run. In the scaffold layout the service
#   root is .bughub/src/, so the commands run there as "node main.js"
#   (A-02). The orchestrator must bind port 2026 (R-04).
# ---------------------------------------------------------------------------
ORCHESTRATOR_PID_FILE="$BUGHUB_RUNTIME_ROOT/orchestrator.pid"
ORCHESTRATOR_LOG="$BUGHUB_LOGS_ROOT/orchestrator.log"
if [ "$QUIET_TENANCY" = "true" ]; then
    log_section "Step 4 of 6 - Quiet tenancy: control service NOT started (OPEN-V22-1 draft default)"
    ORCHESTRATOR_STARTED=false
else
log_section "Step 4 of 6 - Installing the control service's extra pieces"
export BUGHUB_ROOT
if python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if (d.get("dependencies") or d.get("devDependencies")) else 1)' "$BUGHUB_SRC_ROOT/package.json" 2>/dev/null; then
    (
        cd "$BUGHUB_SRC_ROOT" || exit 1
        npm install --no-audit --no-fund || log_fatal "The control service's extra pieces could not be installed. Please check that this computer is connected to the internet, then run the installer again. If it fails a second time, stop and ask for help."
    )
    log_ok "Extra pieces installed (npm install --no-audit --no-fund)."
else
    log_ok "Extra pieces: package.json declares no dependencies, so npm install is skipped entirely (nothing to fetch, no audit/fund noise)."
fi

log_section "Test-running the control service without starting it"
(
    cd "$BUGHUB_SRC_ROOT" || exit 1
    node main.js --dry-run || log_fatal "The control service would not start in its test run. The details are in the lines just above. Please stop and ask for help — do not try to start it by hand."
)
log_ok "The test run passed - the control service starts cleanly."

log_section "Starting the control service"
(
    cd "$BUGHUB_SRC_ROOT" || exit 1
    setsid nohup node main.js < /dev/null > "$ORCHESTRATOR_LOG" 2>&1 &
    printf '%s' "$!" > "$ORCHESTRATOR_PID_FILE"
)
log_ok "The control service is running (its process number is in $ORCHESTRATOR_PID_FILE; its log is at $ORCHESTRATOR_LOG)"

log_section "Checking the control service answers"
ORCHESTRATOR_STARTED=false
for _attempt in $(seq 1 30); do
    if curl -fsS "http://127.0.0.1:$ORCHESTRATOR_PORT/bughub/v1/health" >/dev/null 2>&1; then
        ORCHESTRATOR_STARTED=true
        break
    fi
    sleep 1
done
if [ "$ORCHESTRATOR_STARTED" != "true" ]; then
    log_fatal "The control service started but did not answer within 30 seconds. Its log is at $ORCHESTRATOR_LOG — please look at the last lines of that file. If you cannot see the problem, stop and ask for help."
fi
log_ok "The control service answers: http://127.0.0.1:$ORCHESTRATOR_PORT/bughub/v1/health"
reconcile_pid_file "Orchestrator" "$ORCHESTRATOR_PORT" "$ORCHESTRATOR_PID_FILE"
log_info "Next: building your server's path."
fi

# ---------------------------------------------------------------------------
# STEP 5 — MATERIALIZE THE UBI PTS WITH EMBEDDED PYTHON (R-07 step 5)
#   Memory wall ends at {ENV} (R-06). code_name = base_name when even,
#   base_name + "-" when odd (OCCR, USER-RULED, S-01). One directory per code_name character;
#   derived pair = last two characters combined; then mcp/server.py.
#   The Python block below is delimited PTS-PYTHON-BEGIN / PTS-PYTHON-END
#   so it can be extracted and tested on its own.
# ---------------------------------------------------------------------------
log_section "Step 5 of 6 - Building your servers' paths (the PTS for unelevated UBI and unelevated UCI)"
# Deterministic PTS for BOTH unelevated nodes (Grade 0, Dbug 2026-12-19;
# memory-wall correction 2026-12-21 21:09-21:13 GMT):
# dbug/<type>/{GUID_BA}/{ENV}/<one dir per base_name code_name char>/
# <derived pair>/mcp/server.py. Wall is ALWAYS GUID_BA/ENV; UBI base
# GUID_BA, UCI base GUID_CA (GUID_CA never forms the wall; sole
# exception is the workspace/sessions fork). OCCR counts base_name:
# odd length appends '-' to form code_name (11 -> 12, derived pair =
# last base char + '-'; ZTTD: even length never gets a trailing dash).
# Classification never blocks (OPEN-V22-5 closed).
build_pts_path() {
    python3 - "$DBUG_ROOT" "$1" "$ENV_VALUE" "$GUID_BA" <<'EOF_PTS'
import os, sys
def node_type_for_fsc62(base_name):
    if any("A" <= c <= "Z" for c in base_name): return "superid"
    if base_name and all("0" <= c <= "9" for c in base_name): return "id"
    if any("0" <= c <= "9" for c in base_name): return "openid"
    return "alias"
def derive_code_name(base_name):
    return base_name + "-" if len(base_name) % 2 == 1 else base_name
dbug_root, base_name, env, wall = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
node_type = node_type_for_fsc62(base_name)
code_name = derive_code_name(base_name)
pts_path = os.path.join(dbug_root, node_type, wall, env,
                        "/".join(code_name), code_name[-2:], "mcp", "server.py")
os.makedirs(os.path.dirname(pts_path), exist_ok=True)
print(pts_path)
EOF_PTS
}
PTS_PATH="$(build_pts_path "$GUID_BA")"
UCI_PTS_PATH="$(build_pts_path "$GUID_CA")"
PTS_DIR="$(dirname "$PTS_PATH")"
UCI_PTS_DIR="$(dirname "$UCI_PTS_PATH")"
log_ok "Unelevated UBI PTS ($UBI_NODE_TYPE): $PTS_PATH"
log_ok "Unelevated UCI PTS ($UCI_NODE_TYPE): $UCI_PTS_PATH"
# Grade 0 = registered. Record both unelevated node rows in the client
# bugbase (authoritative) mirrored to the pair bugbase, before any
# server.py is written. record-pts.js exercises the pair-bugbase upsert;
# grade0_record writes client + mirror with the same values.
cat > "$RECORD_PTS_CONFIG_PATH" <<EOF_RECORDPTSJSON
{
  "databasePath": "$BUGHUB_DB_PATH",
  "instanceId": "$INSTANCE_ID",
  "rootPath": "$DBUG_ROOT",
  "nodeBaseName": "$GUID_BA",
  "nodeClassification": "$UBI_NODE_TYPE",
  "ptsPath": "$PTS_PATH",
  "ptsType": "UBI",
  "nodeRole": "UNELEVATED_UBI",
  "grade": "0",
  "gradeEvidence": "registered: unelevated node row created in client bugbase (Grade 0)"
}
EOF_RECORDPTSJSON
chmod 600 "$RECORD_PTS_CONFIG_PATH"
node "$RECORD_PTS_SCRIPT_PATH" "$RECORD_PTS_CONFIG_PATH" || log_fatal "Your UBI server's path could not be recorded. Please look at the lines just above this message, then run the installer again."
rm -f -- "$RECORD_PTS_CONFIG_PATH"
RECORD_PTS_UCI_CONFIG_PATH="$BUGHUB_RUNTIME_ROOT/record-pts-uci.json"
cat > "$RECORD_PTS_UCI_CONFIG_PATH" <<EOF_RECORDPTSUCIJSON
{
  "databasePath": "$BUGHUB_DB_PATH",
  "instanceId": "$INSTANCE_ID",
  "rootPath": "$DBUG_ROOT",
  "nodeBaseName": "$GUID_CA",
  "nodeClassification": "$UCI_NODE_TYPE",
  "ptsPath": "$UCI_PTS_PATH",
  "ptsType": "UCI",
  "nodeRole": "UNELEVATED_UCI",
  "grade": "0",
  "gradeEvidence": "registered: unelevated node row created in client bugbase (Grade 0)"
}
EOF_RECORDPTSUCIJSON
chmod 600 "$RECORD_PTS_UCI_CONFIG_PATH"
node "$RECORD_PTS_SCRIPT_PATH" "$RECORD_PTS_UCI_CONFIG_PATH" || log_fatal "Your UCI server's path could not be recorded. Please look at the lines just above this message, then run the installer again."
rm -f -- "$RECORD_PTS_UCI_CONFIG_PATH"
grade0_record UBI 0 "registered: unelevated node row created in client bugbase (Grade 0)"
grade0_record UCI 0 "registered: unelevated node row created in client bugbase (Grade 0)"
log_ok "Grade 0 registered: UNELEVATED_UBI and UNELEVATED_UCI rows in client bugbase $CLIENT_DB_PATH"
log_info "Next: writing your servers' files (Grade 0.1 materialised), then activation (Grade 0.2) if Python is available."

# ---------------------------------------------------------------------------
# STEP 6 — WRITE server.py, START IT ON 5005, VERIFY (R-07 step 6)
#   server.py is the real protocol server (OPEN-01, settled 2026-12-07
#   from the dsa_1 file): legacy raw TCP, one JSON message per connection
#   with a 4-byte big-endian length prefix, replies framed the same way,
#   PLUS (Douglas ruling 2026-12-18, both MCP templates developed to
#   current needs) HTTP on the same port: GET /health JSON identity,
#   POST /mcp JSON-RPC initialize/ping, CORS + OPTIONS, and a
#   registration ping + regular heartbeat to its boss Orchestrator
#   (POST /bughub/v1/mcp-servers/heartbeat). It
#   binds 127.0.0.1:5005 first, falling back to 2020, then 2010, then
#   2000 (v2 working draft, PENDING LOCK, 2026-12-08); 2005 is the final
#   anchor, kept separate. It answers {"status": "ok", "port": <bound
#   port>}, or {"status": "ata_complete", "port": <bound port>} for
#   FORCE_ATA_CLI. This is NOT standard MCP JSON-RPC. No other actions
#   are invented.
# ---------------------------------------------------------------------------
log_section "Step 6 of 6 - Writing your server's file"
SERVER_PY_PATH="$PTS_PATH"
write_new_file "$SERVER_PY_PATH" 0 <<'EOF_SERVERPY'
#!/usr/bin/env python3
"""UNELEVATED_UBI server.

Adapted from the real server.py at
<dbug folder>/<type>/{GUID_BA}/<ENV>/.../mcp/server.py (PSP: no absolute path is baked in)
(the dsa_1 node server, uploaded by Douglas 2026-12-07).

PROTOCOL (in plain words): dual protocol on one port (2026-12-18).
Legacy: plain TCP, each message a JSON object with a 4-byte big-endian
length in front of it, each reply framed the same way, one message per
connection (the original dsa_1 protocol, unchanged). HTTP: GET /health
returns this node's JSON identity (status ok, node UBI, unelevated,
canonical 2005, ending 05), POST /mcp answers JSON-RPC initialize/ping,
OPTIONS/CORS headers are sent so the dashboard can poll from a browser.
BOSS HEARTBEAT (Douglas ruling 2026-12-18): at startup this server
pings its boss in the Bughub Orchestrator to register its existence,
then heartbeats every BUGWORLD_HEARTBEAT_SECONDS (default 15) to
POST /bughub/v1/mcp-servers/heartbeat; the Orchestrator records
last-seen/status in bugbase.db. Boss address from
BUGWORLD_ORCHESTRATOR_URL or BUGWORLD_ORCHESTRATOR_PORT.

PORTS: this server listens on 127.0.0.1. It tries port 5005 first; if
5005 is already in use, it falls back in order 2020, then 2010, then
2000, and takes the first port it can bind (v2 working draft, PENDING
LOCK, 2026-12-08). The port it actually binds is printed when it
starts listening, and every reply carries that port. Port 2005 is the
final anchor for this node and is kept separate in the code; this file
never binds 2005.

REPLIES: any message gets {"status": "ok", "port": <bound port>}. A
message with action "FORCE_ATA_CLI" gets {"status": "ata_complete",
"port": <bound port>} instead. That action is copied verbatim from the
dsa_1 file; what it means for this node is UNVERIFIED.

ACTIVATION AND HEARTBEAT (v2.2 draft, 2026-12-16): materialisation of
this file at the node's PTS is recorded by the installer in node_pts.
Activation is recorded here, by the server itself, because only the
server knows it bound the port, its process id, and whether it later
stopped gracefully. On bind it opens an mcp_activations row in this
pair's own .bughub/db/bugbase.db (the local pair database, not the
dominant's: activation is local process state, unlike port leases,
which are machine jurisdiction and live only in the dominant's
bugbase.db), first closing any still-open activation for the same PTS
as ended_without_graceful_stop with stopped_at set to that row's last
heartbeat. While running it updates last_heartbeat_at every
HEARTBEAT_SECONDS; a fresh heartbeat is the only positive proof of
running. On SIGTERM/SIGINT it records its own graceful stop. If it is
killed, crashes, or the VM restarts, it records nothing: the heartbeat
goes stale (three missed beats) and the activation is then
presumed_stopped -- last-seen preserved, certainty never claimed.
Recording is best-effort: a database failure is logged and never stops
the server serving. health_endpoint is recorded truthfully as
http://127.0.0.1:<port>/health (HTTP health added 2026-12-18).

ADAPTATION (one fix, flagged here): the original file stopped the
whole server when a connection arrived empty ("if not d: break").
Here an empty connection is simply closed and the server keeps
serving. Nothing else about the protocol was changed.

OPEN (not decided):
- Which actions this node needs beyond FORCE_ATA_CLI: UNVERIFIED.
- Whether this server should listen on 127.0.0.1 only, or on
  BUGWORLD_HOST=0.0.0.0 as the docker-compose.mcp.yml files do:
  UNVERIFIED.
"""
import glob
import json
import os
import signal
import socket
import sqlite3
import threading
import time
import urllib.request
import uuid
from datetime import datetime, timezone

STARTED_AT = None  # set in main()
BOUND_PORT = None   # set in main()

LISTEN_HOST = "127.0.0.1"


# PSP cascade (Portable Services Principle of Bugworld, Dbug
# 2026-12-19): this file is generic and identical for UBI and UCI.
# Nothing installation-specific (GUID, ENV, year, port, absolute
# path) is embedded. At runtime it derives, for whatever Bugworld it
# finds itself in: pair root by walking up to dbug/workspace;
# secrets-file presence (existence only, secret values never read);
# GUID_CA from the Bugworld config sessions/<GUID_BA>/<ENV>/config/
# guid_ca.json; client config sessions/<GUID_CA>/<ENV>/config with
# ata_state.json existence check; year/ports/types from
# dbug/workspace/sessions/<GUID_BA>/<ENV>/config/
# bugworld_runtime.json (Option B, Dbug 2026-12-21: no
# dbug/workspace/config directory). Its own role (UBI vs
# UCI) comes from its own memory-wall segment <type>/<base>/<ENV>:
# base == GUID_BA -> UBI, base == GUID_CA -> UCI. Transplanted into
# another Bugworld, it binds that Bugworld's port for its node.
def _psp_read_json(path):
    try:
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    except Exception:
        return None


def _find_runtime(workspace, own_base=None, own_env=None, beside=None):
    """Option B (Dbug 2026-12-21): authoritative runtime config lives at
    sessions/<GUID_BA>/<ENV>/config/bugworld_runtime.json; there is no
    dbug/workspace/config directory. A reader that does not know
    GUID_BA scans sessions/*/*/config/, preferring a guid match for
    its own memory-wall base, then the newest file (a repair writes a
    fresh session, so newest is current; older sessions may be stale).
    The pre-rename bugworld-runtime.json name and the pre-Option-B
    workspace/config location are read-only legacy fallbacks so old
    installs remain readable/deletable."""
    if beside:
        for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
            data = _psp_read_json(os.path.join(beside, _name))
            if isinstance(data, dict) and data:
                return data
    cands = []
    for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
        for path in glob.glob(os.path.join(
                workspace, "sessions", "*", "*", "config", _name)):
            data = _psp_read_json(path)
            if isinstance(data, dict) and data:
                cands.append((path, data))
    if cands:
        cands.sort(key=lambda item: os.path.getmtime(item[0]))
        if own_base:
            for path, data in reversed(cands):  # newest guid match
                if own_base in (data.get("guid_ba"), data.get("guid_ca")) \
                        and (not own_env
                             or str(data.get("env")) == str(own_env)):
                    return data
        return cands[-1][1]
    # Legacy pre-Option-B location + pre-rename name (read-only).
    return _psp_read_json(os.path.join(
        workspace, "config", "bugworld-runtime.json")) or {}


def psp_resolve():
    here = os.path.dirname(os.path.abspath(__file__))
    cur, pair = here, None
    while True:
        if os.path.isdir(os.path.join(cur, "dbug", "workspace")):
            pair = cur
            break
        parent = os.path.dirname(cur)
        if parent == cur:
            break
        cur = parent
    if not pair:
        return {}
    workspace = os.path.join(pair, "dbug", "workspace")
    secrets_present = os.path.isfile(os.path.join(
        workspace, ".secrets", "bugworld_session_vault.json"))
    # Own memory-wall segment first: wall is always GUID_BA/ENV
    # (Dbug 2026-12-21), hinting this pair's runtime config. Old
    # pre-correction UCI trees hint GUID_CA and still match.
    here_parts = here.split(os.sep)
    hint_base = hint_env = None
    if "dbug" in here_parts:
        i = len(here_parts) - 1 - here_parts[::-1].index("dbug")
        if len(here_parts) > i + 3:
            hint_base, hint_env = here_parts[i + 2], here_parts[i + 3]
    runtime = _find_runtime(workspace, own_base=hint_base,
                            own_env=hint_env)
    # Runtime config first (RUN4 repair fix: stale sessions from a
    # previous install remain, and picking the first guid_ca.json
    # made a repaired UCI resolve as UBI on the UBI port).
    ba, ca, env = (runtime.get("guid_ba"), runtime.get("guid_ca"),
                   runtime.get("env"))
    sessions = os.path.join(workspace, "sessions")
    if not ca and os.path.isdir(sessions):
        for b in sorted(os.listdir(sessions)):
            b_dir = os.path.join(sessions, b)
            if not os.path.isdir(b_dir):
                continue
            for e in sorted(os.listdir(b_dir)):
                data = _psp_read_json(os.path.join(
                    b_dir, e, "config", "guid_ca.json")) or {}
                if data.get("GUID_CA"):
                    ba, env, ca = b, e, data["GUID_CA"]
                    break
            if ca:
                break
    if not ca:
        ba, ca, env = (runtime.get("guid_ba"), runtime.get("guid_ca"),
                       runtime.get("env"))
    ata_present = bool(ca and env is not None and os.path.isfile(
        os.path.join(workspace, "sessions", ca, str(env), "config",
                     "ata_state.json")))
    # Own PTS: .../dbug/<type>/{GUID_BA}/<ENV>/<base code_name
    # char-dirs>/<derived>/mcp/ (wall always GUID_BA, Dbug
    # 2026-12-21; pre-correction UCI wall was GUID_CA). Role comes
    # from whose code_name the character breakup spells.
    parts = here.split(os.sep)
    own_base = own_type = own_env = own_wall = None
    own_code = ""
    if "dbug" in parts:
        i = len(parts) - 1 - parts[::-1].index("dbug")
        if len(parts) > i + 3:
            own_type, own_wall, own_env = parts[i + 1], parts[i + 2], parts[i + 3]
            own_code = "".join(parts[i + 4:-2]) if len(parts) > i + 5 else ""
    def _code(base_name):
        return base_name + "-" if base_name and len(base_name) % 2 == 1 else (base_name or "")
    if own_code and ca and own_code == _code(ca):
        own_base = ca
    elif own_code and ba and own_code == _code(ba):
        own_base = ba
    elif own_wall and own_wall == ca:
        own_base = ca  # pre-correction UCI tree
    else:
        own_base = ba
    role = os.environ.get("BUGWORLD_NODE_ROLE")
    if not role:
        role = "UCI" if (own_base and own_base == ca) else "UBI"
    nodes = runtime.get("nodes") or {}
    node_cfg = nodes.get("unelevated_uci" if role == "UCI"
                         else "unelevated_ubi") or {}
    return {"pair_root": pair, "secrets_file_present": secrets_present,
            "guid_ba": ba, "guid_ca": ca,
            "env": str(env) if env is not None else None,
            "bugworld_year": runtime.get("bugworld_year"),
            "ata_state_present": ata_present,
            "own_base_name": own_base, "own_type": own_type,
            "own_env": own_env, "role": role,
            "port": node_cfg.get("port"),
            "orchestrator_port": (runtime.get("ports") or {}).get(
                "orchestrator"),
            "runtime": runtime}


PSP = psp_resolve()
NODE_ROLE = PSP.get("role") or "UBI"


def _bootstrap_ports():
    override = os.environ.get("BUGWORLD_PORT") or os.environ.get(
        "BUGWORLD_UCI_PORT" if NODE_ROLE == "UCI" else "BUGWORLD_UBI_PORT")
    if override:
        return (int(override),)
    if PSP.get("port"):
        return (int(PSP["port"]),)
    # No runtime config found (standalone copy): generic SPAS bootstrap
    # order by role ending; canonical anchors 2004/2005 never bound.
    return (5004, 2020, 2010, 2000) if NODE_ROLE == "UCI" else \
        (5005, 2020, 2010, 2000)


BOOTSTRAP_PORTS = _bootstrap_ports()

HEARTBEAT_SECONDS = 2.0
# Three missed beats: an open activation whose heartbeat is older than
# this is presumed stopped (never certainly stopped).
HEARTBEAT_STALE_SECONDS = 7.0


def utc_now():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"


def find_bugbase_db():
    override = os.environ.get("BUGHUB_DB")
    if override:
        return override
    root = os.environ.get("BUGHUB_ROOT")
    if root:
        candidate = os.path.join(root, "db", "bugbase.db")
        if os.path.exists(candidate):
            return candidate
    # Walk up from this file: .../<pair>/dbug/<type>/<GUID_BA>/<ENV>/
    # <one directory per character>/<derived pair>/mcp/server.py, and
    # the pair's database is <pair>/.bughub/db/bugbase.db.
    here = os.path.dirname(os.path.abspath(__file__))
    current = here
    while True:
        if os.path.basename(current) == "dbug":
            candidate = os.path.join(
                os.path.dirname(current), ".bughub", "db", "bugbase.db")
            if os.path.exists(candidate):
                return candidate
        parent = os.path.dirname(current)
        if parent == current:
            return None
        current = parent


class ActivationRecorder:
    """Records activation, heartbeat and graceful stop in bugbase.db."""

    def __init__(self, port):
        self.port = port
        self.db_path = find_bugbase_db()
        self.activation_id = None
        self.instance_id = None
        self._stop = threading.Event()
        self._thread = None

    def _connect(self):
        conn = sqlite3.connect(self.db_path, timeout=5)
        conn.execute("PRAGMA busy_timeout = 5000")
        return conn

    @staticmethod
    def _migrate(conn):
        columns = [row[1] for row in conn.execute(
            "PRAGMA table_info(mcp_activations)")]
        for name, definition in (
                ("last_heartbeat_at", "TEXT"),
                ("stopped_at", "TEXT"),
                ("stop_kind", "TEXT"),
                ("state", "TEXT")):
            if name not in columns:
                conn.execute(
                    "ALTER TABLE mcp_activations ADD COLUMN %s %s"
                    % (name, definition))

    def activate(self):
        if not self.db_path:
            print("activation not recorded: no bugbase.db found",
                  flush=True)
            return
        try:
            conn = self._connect()
            try:
                self._migrate(conn)
                pts_path = os.path.abspath(__file__)
                row = conn.execute(
                    "SELECT pts_id, instance_id, node_base_name"
                    " FROM node_pts WHERE pts_path = ?",
                    (pts_path,)).fetchone()
                if row is None:
                    print("activation not recorded: no node_pts row for %s"
                          % pts_path, flush=True)
                    return
                pts_id, self.instance_id, node_base_name = row
                now = utc_now()
                conn.execute("BEGIN IMMEDIATE")
                # Reconcile: a still-open activation for this PTS ended
                # without recording a graceful stop (kill, crash or VM
                # restart). Close it at its last heartbeat, preserving
                # last-seen; do not claim a certain stop time.
                conn.execute(
                    "UPDATE mcp_activations"
                    " SET state = 'stopped',"
                    "     stop_kind = 'ended_without_graceful_stop',"
                    "     stopped_at = COALESCE(last_heartbeat_at,"
                    "                           started_at),"
                    "     health_state = 'unknown'"
                    " WHERE pts_id = ? AND stopped_at IS NULL",
                    (pts_id,))
                self.activation_id = str(uuid.uuid4())
                conn.execute(
                    "INSERT INTO mcp_activations ("
                    " activation_id, pts_id, activation_service_name,"
                    " activation_service_port, health_endpoint,"
                    " underlying_node, process_id, started_at,"
                    " readiness_state, health_state,"
                    " last_health_checked_at, last_heartbeat_at, state)"
                    " VALUES (?, ?, 'unelevated-ubi', ?, ?, ?, ?, ?,"
                    "         'ready', 'healthy', ?, ?, 'running')",
                    (self.activation_id, pts_id, self.port,
                     "http://%s:%d/health" % (LISTEN_HOST, self.port),
                     node_base_name, os.getpid(), now, now, now))
                conn.commit()
            finally:
                conn.close()
        except Exception as exc:  # recording must never stop serving
            print("activation recording failed: %r" % (exc,), flush=True)
            self.activation_id = None
            return
        print("activation recorded: %s on port %d"
              % (self.activation_id, self.port), flush=True)
        self._thread = threading.Thread(
            target=self._heartbeat_loop, name="ubi-heartbeat", daemon=True)
        self._thread.start()

    def _heartbeat_loop(self):
        while not self._stop.wait(HEARTBEAT_SECONDS):
            self.heartbeat()

    def heartbeat(self):
        if not self.activation_id:
            return
        try:
            now = utc_now()
            conn = self._connect()
            try:
                conn.execute(
                    "UPDATE mcp_activations"
                    " SET last_heartbeat_at = ?,"
                    "     last_health_checked_at = ?,"
                    "     health_state = 'healthy', state = 'running'"
                    " WHERE activation_id = ? AND stopped_at IS NULL",
                    (now, now, self.activation_id))
                if self.instance_id:
                    conn.execute(
                        "UPDATE bugworld_instances"
                        " SET last_heartbeat_at = ?, health = 'ok',"
                        "     updated_at = ?"
                        " WHERE instance_id = ?",
                        (now, now, self.instance_id))
                conn.commit()
            finally:
                conn.close()
        except Exception as exc:
            print("heartbeat recording failed: %r" % (exc,), flush=True)

    def record_graceful_stop(self):
        self._stop.set()
        if not self.activation_id:
            return
        try:
            now = utc_now()
            conn = self._connect()
            try:
                conn.execute(
                    "UPDATE mcp_activations"
                    " SET state = 'stopped', stop_kind = 'graceful',"
                    "     stopped_at = ?, health_state = 'stopped'"
                    " WHERE activation_id = ? AND stopped_at IS NULL",
                    (now, self.activation_id))
                conn.commit()
            finally:
                conn.close()
            print("graceful stop recorded: %s" % self.activation_id,
                  flush=True)
        except Exception as exc:
            print("graceful-stop recording failed: %r" % (exc,),
                  flush=True)


def identity():
    canonical = 2004 if NODE_ROLE == "UCI" else 2005
    ending = 4 if NODE_ROLE == "UCI" else 5
    return {
        "status": "ok", "service": "activate-%s-node" % NODE_ROLE.lower(),
        "node": NODE_ROLE,
        "elevation": "unelevated", "mode": "activate",
        "phase": "pre-foundation", "host": LISTEN_HOST, "port": BOUND_PORT,
        "canonical_port": canonical, "port_ending": ending,
        "port_ending_label": "%02d" % ending,
        "pid": os.getpid(), "started_at": STARTED_AT,
        "instance_id": os.environ.get("BUGWORLD_INSTANCE_ID"),
        "guid_ba": os.environ.get("GUID_BA") or PSP.get("guid_ba"),
        "guid_ca": os.environ.get("GUID_CA") or PSP.get("guid_ca"),
        "env": PSP.get("env"), "bugworld_year": PSP.get("bugworld_year"),
    }


def boss_url():
    url = os.environ.get("BUGWORLD_ORCHESTRATOR_URL")
    if url:
        return url.rstrip("/")
    port = os.environ.get("BUGWORLD_ORCHESTRATOR_PORT") or \
        PSP.get("orchestrator_port")
    if port:
        return "http://127.0.0.1:%s" % port
    return None


def ping_boss(event):
    """Registration ping / heartbeat to the boss Orchestrator."""
    base = boss_url()
    if not base:
        return
    payload = dict(identity())
    payload.update({"event": event, "health": "ok",
                    "server_key": "%s:%s" % (NODE_ROLE, BOUND_PORT)})
    try:
        req = urllib.request.Request(
            base + "/bughub/v1/mcp-servers/heartbeat",
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json"}, method="POST")
        with urllib.request.urlopen(req, timeout=3) as resp:
            resp.read()
        print("boss %s ok -> %s" % (event, base), flush=True)
    except Exception as exc:  # heartbeat must never stop serving
        print("boss %s failed: %r" % (event, exc), flush=True)


def boss_heartbeat_loop(stop_event):
    try:
        interval = float(os.environ.get("BUGWORLD_HEARTBEAT_SECONDS", "15"))
    except ValueError:
        interval = 10.0
    if interval <= 0:
        interval = 15.0
    ping_boss("register")
    while not stop_event.wait(interval):
        ping_boss("heartbeat")


CORS_HEADERS = (
    "Access-Control-Allow-Origin: *\r\n"
    "Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n"
    "Access-Control-Allow-Headers: Content-Type\r\n"
)


def send_http(conn, code, obj):
    body = json.dumps(obj).encode("utf-8")
    head = ("HTTP/1.1 %d OK\r\nContent-Type: application/json\r\n"
            "Content-Length: %d\r\n%sConnection: close\r\n\r\n"
            % (code, len(body), CORS_HEADERS)).encode("utf-8")
    conn.sendall(head + body)


def handle_http(conn, first):
    data = first
    while b"\r\n\r\n" not in data and len(data) < 65536:
        chunk = conn.recv(4096)
        if not chunk:
            break
        data += chunk
    head, _, body = data.partition(b"\r\n\r\n")
    lines = head.decode("utf-8", "replace").split("\r\n")
    parts = lines[0].split(" ") if lines else []
    method = parts[0] if parts else ""
    path = (parts[1] if len(parts) > 1 else "/").split("?")[0]
    length = 0
    for line in lines[1:]:
        if line.lower().startswith("content-length:"):
            try:
                length = int(line.split(":", 1)[1].strip())
            except ValueError:
                length = 0
    while len(body) < length:
        chunk = conn.recv(4096)
        if not chunk:
            break
        body += chunk
    if method == "OPTIONS":
        conn.sendall(("HTTP/1.1 204 No Content\r\n%s"
                      "Content-Length: 0\r\nConnection: close\r\n\r\n"
                      % CORS_HEADERS).encode("utf-8"))
        return
    if method in ("GET", "HEAD") and path in ("/health", "/"):
        send_http(conn, 200, identity())
        return
    if method == "POST" and path == "/mcp":
        try:
            msg = json.loads(body.decode("utf-8") or "{}")
        except (ValueError, UnicodeDecodeError):
            msg = {}
        mid = msg.get("id") if isinstance(msg, dict) else None
        m = msg.get("method") if isinstance(msg, dict) else None
        if m == "initialize":
            send_http(conn, 200, {"jsonrpc": "2.0", "id": mid, "result": {
                "protocolVersion": "pre-foundation-stub",
                "serverInfo": {"name": "activate-ubi-node",
                               "version": "0.1.0"},
                "capabilities": {}, "bugworld": identity()}})
        elif m == "ping":
            send_http(conn, 200, {"jsonrpc": "2.0", "id": mid,
                                  "result": identity()})
        else:
            send_http(conn, 200, {"jsonrpc": "2.0", "id": mid, "error": {
                "code": -32601,
                "message": "Method not found (pre-foundation stub)"}})
        return
    send_http(conn, 404, {"status": "not_found",
                          "service": "activate-ubi-node", "path": path})


def bind_first_available():
    for port in BOOTSTRAP_PORTS:
        server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        try:
            server.bind((LISTEN_HOST, port))
        except OSError:
            server.close()
            continue
        return server, port
    return None, None


def main():
    global STARTED_AT, BOUND_PORT
    STARTED_AT = utc_now()
    server, port = bind_first_available()
    if server is None:
        print("UNELEVATED_%s could not bind any bootstrap port %s" % (NODE_ROLE, BOOTSTRAP_PORTS), flush=True)
        raise SystemExit(1)
    server.listen(5)
    server.settimeout(0.5)
    BOUND_PORT = port
    recorder = ActivationRecorder(port)
    recorder.activate()
    stopping = threading.Event()
    # Boss registration ping + heartbeat (2026-12-18).
    threading.Thread(target=boss_heartbeat_loop, args=(stopping,),
                     name="ubi-boss-heartbeat", daemon=True).start()

    def handle_signal(signum, frame):
        stopping.set()

    signal.signal(signal.SIGTERM, handle_signal)
    signal.signal(signal.SIGINT, handle_signal)
    print("UNELEVATED_UBI listening on %s:%d" % (LISTEN_HOST, port), flush=True)
    try:
        while not stopping.is_set():
            try:
                conn, addr = server.accept()
            except socket.timeout:
                continue
            try:
                data = conn.recv(4096)
                if not data:
                    # Empty connection: close it and keep serving. (The
                    # original file broke out of the whole loop here, so one
                    # empty connection killed the server.)
                    print("connection from %s closed without sending anything; still serving" % (addr,), flush=True)
                    continue
                if data[:4] in (b"GET ", b"POST", b"OPTI", b"HEAD"):
                    handle_http(conn, data)
                    continue
                try:
                    while len(data) < 4:
                        chunk = conn.recv(4096)
                        if not chunk:
                            break
                        data += chunk
                    length = int.from_bytes(data[:4], "big")
                    while len(data) < 4 + length:
                        chunk = conn.recv(4096)
                        if not chunk:
                            break
                        data += chunk
                    request = json.loads(data[4:4 + length].decode("utf-8"))
                except (ValueError, IndexError, UnicodeDecodeError) as exc:
                    # Bad message: close that connection and keep serving.
                    print("bad message from %s (%s); closing that connection" % (addr, exc), flush=True)
                    continue
                response = {"status": "ok", "port": port}
                if isinstance(request, dict) and request.get("action") == "FORCE_ATA_CLI":
                    response["status"] = "ata_complete"
                print("message from %s: action=%s" % (addr, request.get("action") if isinstance(request, dict) else None), flush=True)
                payload = json.dumps(response).encode("utf-8")
                conn.sendall(len(payload).to_bytes(4, "big") + payload)
            finally:
                conn.close()
    finally:
        recorder.record_graceful_stop()
        server.close()


if __name__ == "__main__":
    main()
EOF_SERVERPY
# PSP: no port is written into server.py; it derives it by cascade.
chmod +x "$SERVER_PY_PATH"
if [ "$PYTHON_FOR_ACTIVATION" = "true" ]; then
    python3 -m py_compile "$SERVER_PY_PATH" || log_fatal "Your server's file could not be checked ($SERVER_PY_PATH). This is a fault in the installer itself, not in anything you did. Please stop and tell us — do not edit the file by hand."
else
    log_warn "Python unavailable for activation (simulated): UBI server.py materialised but not syntax-checked or started; node stays Grade 0.1."
fi
log_ok "Unelevated UBI server.py materialised: $SERVER_PY_PATH"

# Unelevated UCI PTS materialisation (Grade 0, Dbug 2026-12-19): the UCI
# server.py is adapted from the UBI server.py identity/port (UNELEVATED_UCI,
# activate-uci-node, canonical 2004, ending 04, UCI port) and written at
# the deterministic UCI PTS from GUID_CA. Exactly one unelevated PTS per
# node, ending mcp/server.py.
UCI_SERVER_PY_PATH="$UCI_PTS_PATH"
mkdir -p "$(dirname "$UCI_SERVER_PY_PATH")"
if [ -e "$UCI_SERVER_PY_PATH" ]; then
    log_warn "File already exists and was not overwritten: $UCI_SERVER_PY_PATH"
else
    # PSP: byte-identical copy. Role/port/identity are derived at
    # runtime from its own memory-wall segment + cascade, so the same
    # file serves UBI in one Bugworld and UCI in another.
    cp "$SERVER_PY_PATH" "$UCI_SERVER_PY_PATH"
    log_ok "Created file: $UCI_SERVER_PY_PATH"
fi
chmod +x "$UCI_SERVER_PY_PATH"
if [ "$PYTHON_FOR_ACTIVATION" = "true" ]; then
    python3 -m py_compile "$UCI_SERVER_PY_PATH" || log_fatal "The UCI server file could not be checked ($UCI_SERVER_PY_PATH). This is a fault in the installer itself."
else
    log_warn "Python unavailable for activation (simulated): UCI server.py materialised but not syntax-checked or started; node stays Grade 0.1."
fi
log_ok "Unelevated UCI server.py materialised at its PTS: $UCI_SERVER_PY_PATH (unelevated, ending 04, canonical 2004)"
# Grade 0.1 = materialised (both server.py files now exist at their PTS).
grade0_record UBI 0.1 "materialised: server.py written at PTS $PTS_PATH (Grade 0.1)"
grade0_record UCI 0.1 "materialised: server.py written at PTS $UCI_PTS_PATH (Grade 0.1)"
log_ok "Grade 0.1 materialised: UNELEVATED_UBI and UNELEVATED_UCI"

UBI_BOUND_PORT=""
UBI_STARTED=false
UBI_GRADE="0.1"
if [ "$QUIET_TENANCY" = "true" ]; then
    log_section "Quiet tenancy: UBI server NOT started, no port bound; node stays Grade 0.1 materialised"
    grade0_record UBI 0.1 "materialised, not activated: quiet tenancy, server not started (Grade 0.1)"
elif [ "$PYTHON_FOR_ACTIVATION" != "true" ]; then
    log_section "No Python for activation: unelevated UBI server NOT started"
    log_warn "UNELEVATED_UBI stays at Grade 0.1 (registered + materialised, not running). This is expected without Python and does not fail the install. Open tutorials.html (Grade 0 / no Python) for copy-paste steps to install Python and start $SERVER_PY_PATH; the dashboard shows the server not running with its grade."
    grade0_record UBI 0.1 "materialised, not activated: Python unavailable/simulated for activation, server not running (Grade 0.1)"
else
log_section "Starting your server"
UBI_PID_FILE="$BUGHUB_RUNTIME_ROOT/ubi-server.pid"
UBI_LOG="$BUGWORLD_LOGS_ROOT/ubi-server.log"
BUGWORLD_NODE_ROLE="UBI" BUGWORLD_UBI_PORT="$UBI_PORT" BUGWORLD_ORCHESTRATOR_PORT="$ORCHESTRATOR_PORT" BUGWORLD_INSTANCE_ID="$INSTANCE_ID" GUID_BA="$GUID_BA" GUID_CA="$GUID_CA" BUGWORLD_HEARTBEAT_SECONDS="${BUGWORLD_HEARTBEAT_SECONDS:-15}" setsid nohup python3 -u "$SERVER_PY_PATH" < /dev/null > "$UBI_LOG" 2>&1 &
printf '%s' "$!" > "$UBI_PID_FILE"
log_ok "Your server is running (its process number is in $UBI_PID_FILE; its log is at $UBI_LOG)"

log_section "Checking your server answers and the control service answers"
UBI_PROBE="$(mktemp)"
cat > "$UBI_PROBE" <<'EOF_UBIPROBE'
import json, socket, sys
port = int(sys.argv[1])
with socket.create_connection(("127.0.0.1", port), timeout=5) as s:
    payload = json.dumps({}).encode("utf-8")
    s.sendall(len(payload).to_bytes(4, "big") + payload)
    header = s.recv(4)
    if len(header) != 4:
        sys.exit(1)
    length = int.from_bytes(header, "big")
    body = b""
    while len(body) < length:
        chunk = s.recv(length - len(body))
        if not chunk:
            sys.exit(1)
        body += chunk
    reply = json.loads(body.decode("utf-8"))
    assert reply.get("status") == "ok" and reply.get("port") == port, reply
print("OK")
EOF_UBIPROBE
# Which port did the server actually bind? It tries 5005 first, then
# 2020, 2010, 2000 (v2 working draft, PENDING LOCK). Read the port from
# the line it prints when it starts listening.
UBI_BOUND_PORT=""
for _attempt in $(seq 1 30); do
    if [ -f "$UBI_LOG" ]; then
        UBI_BOUND_PORT="$(grep -o 'listening on 127.0.0.1:[0-9]*' "$UBI_LOG" | head -n 1 | sed 's/.*://')" || true
        [ -n "$UBI_BOUND_PORT" ] && break
    fi
    sleep 1
done
[ -n "$UBI_BOUND_PORT" ] || log_fatal "Your server started but did not say which port it is on. Its log is at $UBI_LOG — please look at the last lines of that file. If you cannot see the problem, stop and ask for help."
if [ "$UBI_BOUND_PORT" != "$UBI_PORT" ]; then
    log_warn "Your server bound port $UBI_BOUND_PORT instead of $UBI_PORT."
fi
UBI_STARTED=false
for _attempt in $(seq 1 30); do
    if python3 "$UBI_PROBE" "$UBI_BOUND_PORT" >/dev/null 2>&1; then
        UBI_STARTED=true
        break
    fi
    sleep 1
done
rm -f "$UBI_PROBE"
if [ "$UBI_STARTED" != "true" ]; then
    log_fatal "Your server started but did not answer within 30 seconds. Its log is at $UBI_LOG — please look at the last lines of that file. If you cannot see the problem, stop and ask for help."
fi
log_ok "Your server answers on port $UBI_BOUND_PORT"
reconcile_pid_file "unelevated UBI" "$UBI_BOUND_PORT" "$UBI_PID_FILE"
if curl -fsS "http://127.0.0.1:$UBI_BOUND_PORT/health" >/dev/null 2>&1; then
    log_ok "Unelevated UBI HTTP health answers: http://127.0.0.1:$UBI_BOUND_PORT/health"
else
    log_warn "Unelevated UBI HTTP /health did not answer on port $UBI_BOUND_PORT (legacy framed protocol answered)."
fi
if ! curl -fsS "http://127.0.0.1:$ORCHESTRATOR_PORT/bughub/v1/health" >/dev/null 2>&1; then
    log_fatal "Your server is running, but the control service cannot be reached. The control service may have stopped. Please check its log at $ORCHESTRATOR_LOG, then run the installer again. If it fails again, stop and ask for help."
fi
log_ok "The control service answers at $ORCHESTRATOR_PORT"
# Grade 0.2 only now: registered + materialised + activated, health verified.
UBI_GRADE="0.2"
grade0_record UBI 0.2 "activated: server verified running, health http://127.0.0.1:$UBI_BOUND_PORT/health (Grade 0.2)"
log_ok "Grade 0.2 activated: UNELEVATED_UBI verified running on port $UBI_BOUND_PORT"
fi


# ---------------------------------------------------------------------------
# UNELEVATED UCI MCP SERVER — materialise + activate (Douglas ruling
# 2026-12-18: documentation is correct, script must match it).
# The UCI server is its PTS server.py (materialised above from
# GUID_CA), byte-identical to the UBI one; there is no separate UCI
# Node stub (legacy stub removed 2026-12-21, parity with the .ps1).
# Modes: materialise creates the PTS server.py; activate starts it
# unelevated on ending 04 (5004/5104, canonical 2004).
# activate-elevated (ending 24, 5024/5124, different location) is NOT used:
# UCI is unelevated at the moment. Supervisor starts no canonical services
# by default. Also writes services_manifest.json (Bug World branch of
# sessions, inside config), registers UCI and records UBI+UCI status in
# the client sessions/.../db/bugbase.db, and records the safety lock
# reserving all 5000-series allocations for Bug World processes.
# ---------------------------------------------------------------------------
UCI_PID_FILE="$BUGHUB_RUNTIME_ROOT/uci-server.pid"
UCI_LOG="$CLIENT_LOGS_ROOT/uci-server.log"
SERVICES_MANIFEST_PATH="$BUGWORLD_CONFIG_ROOT/services_manifest.json"
CLIENT_DB_PATH="$CLIENT_DB_ROOT/bugbase.db"
log_section "Unelevated UCI MCP server: PTS server.py only (no legacy stub)"
# Legacy UCI stub removal (Dbug 2026-12-21): the pre-Option-B
# installer materialised a fallback Node stub
# (.bughub/runtime/activate-uci-node.js here,
# .bughub/runtime/uci/uci-server.js in the .ps1) that was never the
# PTS server and never ran - activation always uses the UCI PTS
# server.py. It is no longer materialised; a copy left by an
# old-layout install is removed on repair/overwrite (the PTS is
# materialised by this run, so nothing needs the stub). Supervise
# keeps a read-only fallback to an existing stub for pre-Grade-0
# installs that have no UCI PTS at all.
for _legacy_stub in "$BUGHUB_RUNTIME_ROOT/activate-uci-node.js" "$BUGHUB_RUNTIME_ROOT/uci/uci-server.js"; do
    if [ -f "$_legacy_stub" ]; then
        rm -f -- "$_legacy_stub"
        log_ok "Legacy UCI Node stub removed (not the PTS server): $_legacy_stub"
    fi
done
rmdir "$BUGHUB_RUNTIME_ROOT/uci" 2>/dev/null || true
log_info "Unelevated UCI PTS server.py (Grade 0.1 materialised): $UCI_PTS_PATH"
UCI_STARTED=false
UCI_GRADE="0.1"
if [ "$QUIET_TENANCY" = "true" ]; then
    log_section "Quiet tenancy: UCI server NOT started, no port bound; node stays Grade 0.1 materialised"
    grade0_record UCI 0.1 "materialised, not activated: quiet tenancy, server not started (Grade 0.1)"
elif [ "$PYTHON_FOR_ACTIVATION" != "true" ]; then
    log_section "No Python for activation: unelevated UCI server NOT started"
    log_warn "UNELEVATED_UCI stays at Grade 0.1 (registered + materialised, not running). This is expected without Python and does not fail the install. Open tutorials.html (Grade 0 / no Python) for copy-paste steps to install Python and start $UCI_PTS_PATH; the dashboard shows the server not running with its grade."
    grade0_record UCI 0.1 "materialised, not activated: Python unavailable/simulated for activation, server not running (Grade 0.1)"
else
    log_section "Activating unelevated UCI MCP server from its PTS on port $UCI_PORT (mode: activate)"
    BUGWORLD_NODE_ROLE="UCI" BUGWORLD_UCI_PORT="$UCI_PORT" BUGWORLD_ORCHESTRATOR_PORT="$ORCHESTRATOR_PORT" BUGWORLD_INSTANCE_ID="$INSTANCE_ID" GUID_BA="$GUID_BA" GUID_CA="$GUID_CA" BUGWORLD_HEARTBEAT_SECONDS="${BUGWORLD_HEARTBEAT_SECONDS:-15}" setsid nohup python3 -u "$UCI_PTS_PATH" < /dev/null > "$UCI_LOG" 2>&1 &
    printf '%s' "$!" > "$UCI_PID_FILE"
    # Bound-port log reading (RUN4): health-check and record the port
    # the server actually bound, from its listening line.
    UCI_BOUND_PORT=""
    for _attempt in $(seq 1 30); do
        if [ -f "$UCI_LOG" ]; then
            UCI_BOUND_PORT="$(grep -o 'listening on 127.0.0.1:[0-9]*' "$UCI_LOG" | head -n 1 | sed 's/.*://')" || true
            [ -n "$UCI_BOUND_PORT" ] && break
        fi
        sleep 1
    done
    [ -n "$UCI_BOUND_PORT" ] || log_fatal "The unelevated UCI server started but did not say which port it is on (node remains Grade 0.1). Its log is at $UCI_LOG."
    if [ "$UCI_BOUND_PORT" != "$UCI_PORT" ]; then
        log_warn "Unelevated UCI bound port $UCI_BOUND_PORT instead of requested $UCI_PORT; health check and records use the bound port."
        UCI_PORT="$UCI_BOUND_PORT"
    fi
    for _attempt in $(seq 1 30); do
        if curl -fsS "http://127.0.0.1:$UCI_PORT/health" >/dev/null 2>&1; then UCI_STARTED=true; break; fi
        sleep 1
    done
    [ "$UCI_STARTED" = "true" ] || log_fatal "The unelevated UCI server did not answer HTTP /health on bound port $UCI_PORT within 30 seconds (node remains Grade 0.1). Its log is at $UCI_LOG."
    log_ok "Unelevated UCI server answers on port $UCI_PORT (pid file $UCI_PID_FILE)"
    reconcile_pid_file "unelevated UCI" "$UCI_PORT" "$UCI_PID_FILE"
    UCI_GRADE="0.2"
    grade0_record UCI 0.2 "activated: server verified running, health http://127.0.0.1:$UCI_PORT/health (Grade 0.2)"
    log_ok "Grade 0.2 activated: UNELEVATED_UCI verified running on port $UCI_PORT"
fi
# services_manifest.json + client bugbase.db records + safety lock.
python3 - "$SERVICES_MANIFEST_PATH" "$CLIENT_DB_PATH" "$UCI_PORT" "$UBI_PORT" "$ORCHESTRATOR_PORT" "$UCI_STARTED" "$QUIET_TENANCY" "$GUID_BA" "$GUID_CA" "${PAIR_INDEX:-}" "${HIERARCHY_ROLE:-}" "$(basename "$PAIR_PARENT")" "${UBI_STARTED:-false}" "${ORCHESTRATOR_STARTED:-false}" "${UBI_GRADE:-0.1}" "${UCI_GRADE:-0.1}" "$PTS_PATH" "$UCI_PTS_PATH" <<'EOF_RECORDS'
import json, os, sqlite3, sys, datetime
manifest_path, client_db, uci_port, ubi_port, orch_port, uci_started, quiet, guid_ba, guid_ca = sys.argv[1:10]
pair_index = int(sys.argv[10]) if len(sys.argv) > 10 and sys.argv[10].isdigit() else None
hierarchy_role = sys.argv[11] if len(sys.argv) > 11 and sys.argv[11] else None
project_name = sys.argv[12] if len(sys.argv) > 12 and sys.argv[12] else None
ubi_started = len(sys.argv) > 13 and sys.argv[13] == "true"
orch_started = len(sys.argv) > 14 and sys.argv[14] == "true"
ubi_grade = sys.argv[15] if len(sys.argv) > 15 else "0.1"
uci_grade = sys.argv[16] if len(sys.argv) > 16 else "0.1"
ubi_pts = sys.argv[17] if len(sys.argv) > 17 else None
uci_pts = sys.argv[18] if len(sys.argv) > 18 else None
uci_started = (uci_started == "true")
uci_port, ubi_port, orch_port = int(uci_port), int(ubi_port), int(orch_port)
now = datetime.datetime.now(datetime.timezone.utc).isoformat()
def srv_status(started):
    if started: return "activated/running"
    return "not_started_quiet_tenancy" if quiet == "true" else "not_running_grade_0.1_no_python"
manifest = {
  "schema_version": 1, "phase": "pre-foundation", "recorded_at": now,
  "supervisor_default_start_canonical_services": False,
  "safety_lock": {"enabled": True, "reserved_series": "5000-series",
                  "reserved_for": "Bug World processes only"},
  "available_services": [
    {"service": "activate-uci-node", "node": "UCI", "elevation": "unelevated",
     "canonical_port": 2004, "port_ending": 4, "port": uci_port,
     "entry": "workspace/services/activate-uci-node/index.js",
     "staging": "foundation-stage home; pre-foundation UCI runs from its PTS server.py (no legacy Node stub)",
     "modes": ["materialise", "activate", "activate-elevated"],
     "supervisor_default_start": True, "ready": True, "foundation_stage": "pre-foundation", "grade": uci_grade, "pts_path": uci_pts},
    {"service": "activate-ubi-node", "node": "UBI", "elevation": "unelevated",
     "canonical_port": 2005, "port_ending": 5, "port": ubi_port,
     "entry": "workspace/services/activate-ubi-node/index.js",
     "staging": "foundation-stage home; installer embeds logic at pre-foundation",
     "modes": ["materialise", "activate", "activate-elevated"],
     "supervisor_default_start": True, "ready": True, "foundation_stage": "pre-foundation", "grade": ubi_grade, "pts_path": ubi_pts},
  ],
  # Douglas ruling 2026-12-18: record the running servers in the
  # manifest with timestamp + activated/running status. This child
  # records its own three; the scenario-two parent then finalises
  # every instance manifest with ALL running servers (six for two
  # instances), health-probed at check time. Unelevated UCI/UBI:
  # no admin roles in pre-foundation.
  "running_servers": [
    {"name": "bughub-orchestrator", "instance": project_name, "project": project_name,
     "pair_index": pair_index, "role": hierarchy_role, "node": "ORCHESTRATOR",
     "elevation": "unelevated", "port": orch_port,
     "status": srv_status(orch_started), "graded": False,
     "timestamp": now, "checked_at": now,
     "health_url": f"http://127.0.0.1:{orch_port}/bughub/v1/health"},
    {"name": "activate-uci-node", "instance": project_name, "project": project_name,
     "pair_index": pair_index, "role": hierarchy_role, "node": "UCI",
     "elevation": "unelevated", "port": uci_port, "canonical_port": 2004,
     "status": srv_status(uci_started), "grade": uci_grade, "pts_path": uci_pts,
     "timestamp": now, "checked_at": now,
     "health_url": f"http://127.0.0.1:{uci_port}/health"},
    {"name": "activate-ubi-node", "instance": project_name, "project": project_name,
     "pair_index": pair_index, "role": hierarchy_role, "node": "UBI",
     "elevation": "unelevated", "port": ubi_port, "canonical_port": 2005,
     "status": srv_status(ubi_started), "grade": ubi_grade, "pts_path": ubi_pts,
     "timestamp": now, "checked_at": now,
     "health_url": f"http://127.0.0.1:{ubi_port}/health"},
  ],
  "canonical_services": [],  # amendable: add {service, ready, supervisor_default_start, foundation_stage} at first/second foundation
  "grade0": {"UBI": ubi_grade, "UCI": uci_grade,
             "note": "Grade 0 registered, 0.1 materialised, 0.2 activated+verified running; unelevated = not admin_role; Grades 1/2/3 admin_role only; services not graded. Core three auto-start default yes; canonical/optional services default no."},
  "note": "Pre-foundation: canonical services empty, supervisor starts no canonical services by default (core three Orchestrator+unelevated UCI/UBI default yes); running_servers records actual status + Grade 0 grade per unelevated node.",
}
os.makedirs(os.path.dirname(manifest_path), exist_ok=True)
with open(manifest_path, "w") as f: json.dump(manifest, f, indent=2)
os.makedirs(os.path.dirname(client_db), exist_ok=True)
db = sqlite3.connect(client_db)
db.executescript("""
CREATE TABLE IF NOT EXISTS node_status (
  node TEXT PRIMARY KEY, service TEXT, elevation TEXT, port INTEGER,
  canonical_port INTEGER, port_ending INTEGER, status TEXT,
  guid_ba TEXT, guid_ca TEXT, recorded_at TEXT);
CREATE TABLE IF NOT EXISTS safety_lock (
  id INTEGER PRIMARY KEY CHECK (id = 1), enabled INTEGER,
  reserved_series TEXT, reserved_for TEXT, recorded_at TEXT);
CREATE TABLE IF NOT EXISTS services_manifest_record (
  id INTEGER PRIMARY KEY CHECK (id = 1), manifest_path TEXT, recorded_at TEXT);
""")
cols = [r[1] for r in db.execute("PRAGMA table_info(node_status)")]
if "grade" not in cols:
    db.execute("ALTER TABLE node_status ADD COLUMN grade TEXT")
if "pts_path" not in cols:
    db.execute("ALTER TABLE node_status ADD COLUMN pts_path TEXT")
for node, service, port, canon, ending, started, grade, pts in [
    ("UCI", "activate-uci-node", uci_port, 2004, 4, uci_started, uci_grade, uci_pts),
    ("UBI", "activate-ubi-node", ubi_port, 2005, 5, ubi_started, ubi_grade, ubi_pts)]:
    status = srv_status(started)
    db.execute("INSERT OR REPLACE INTO node_status VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
               (node, service, "unelevated", port, canon, ending, status, guid_ba, guid_ca, now, grade, pts))
db.execute("INSERT OR REPLACE INTO safety_lock VALUES (1,1,'5000-series','Bug World processes only',?)", (now,))
db.execute("INSERT OR REPLACE INTO services_manifest_record VALUES (1,?,?)", (manifest_path, now))
db.commit(); db.close()
print("records written")
EOF_RECORDS
log_ok "services_manifest.json CREATED: $SERVICES_MANIFEST_PATH (Bug World branch of sessions, inside config)"
# Supervisor/service check: CREATE (above) then CHECK (here), in that
# order, explicit and logged. Consult the manifest for available
# services; default is to start NONE of the canonical services; record
# the outcome in the client bugbase.db. Schema is amendable: later
# foundation stages add services with ready / supervisor_default_start
# flags without breaking this pre-foundation check.
log_section "Supervisor check: reading services_manifest.json"
python3 - "$SERVICES_MANIFEST_PATH" "$CLIENT_DB_PATH" <<'EOF_MANIFESTCHECK'
import json, sqlite3, sys, datetime
manifest_path, client_db = sys.argv[1], sys.argv[2]
manifest = json.load(open(manifest_path))
available = [s.get("service") for s in manifest.get("available_services", [])]
canonical = manifest.get("canonical_services", [])
default_start = manifest.get("supervisor_default_start_canonical_services", False)
to_start = [s.get("service") for s in canonical
            if s.get("ready") and s.get("supervisor_default_start")]
if not default_start:
    to_start = []
now = datetime.datetime.now(datetime.timezone.utc).isoformat()
running_servers = manifest.get("running_servers", [])
outcome = {"available_services": available, "canonical_services": canonical,
           "supervisor_default_start_canonical_services": default_start,
           "canonical_services_started": to_start, "checked_at": now,
           "running_servers_recorded": len(running_servers)}
print("INFO Manifest check: available services: " + (", ".join(available) or "none"))
print(f"INFO Manifest check: canonical services known: {len(canonical)}; supervisor default start: {default_start}; starting: {to_start or 'none (default: no)'}")
print(f"INFO Manifest check: running servers recorded: {len(running_servers)} " +
      ", ".join(f"{r.get('node')}:{r.get('port')} {r.get('status')}" for r in running_servers))
db = sqlite3.connect(client_db)
db.execute("CREATE TABLE IF NOT EXISTS services_manifest_check (id INTEGER PRIMARY KEY CHECK (id = 1), manifest_path TEXT, outcome_json TEXT, checked_at TEXT)")
db.execute("INSERT OR REPLACE INTO services_manifest_check VALUES (1,?,?,?)",
           (manifest_path, json.dumps(outcome), now))
db.commit(); db.close()
print("OK Manifest check outcome recorded in client bugbase.db")
EOF_MANIFESTCHECK
log_ok "services_manifest.json CHECKED: supervisor starts no canonical services by default"
log_ok "Client bugbase.db (UCI registered, UBI+UCI status, safety lock): $CLIENT_DB_PATH"

# ---------------------------------------------------------------------------
# COMPLETION
# ---------------------------------------------------------------------------
if [ "$QUIET_TENANCY" = "true" ]; then
    write_journal "completed" "$BUGHUB_CREATED" false true false
else
    write_journal "completed" "$BUGHUB_CREATED" true true true
fi
log_ok "Safety journal finished: $JOURNAL_PATH"

if [ "$QUIET_TENANCY" = "true" ]; then
    log_section "DONE - YOUR QUIET TENANCY IS READY"
    log_ok "What you have now: a separate quiet tenancy with its own secret codes (locked away) and folders. No services were started and no ports were bound."
elif [ "$PYTHON_FOR_ACTIVATION" != "true" ]; then
    log_section "DONE - YOUR TENANCY IS READY (Grade 0.1: servers materialised, not running)"
    log_ok "Install succeeded without Python for activation: unelevated UBI and UCI are registered + materialised at Grade 0.1 and NOT running; the Orchestrator service (not graded) is on port $ORCHESTRATOR_PORT. Open index.html/dashboard.html to see grade + not running, and tutorials.html for copy-paste next steps."
else
    log_section "DONE - YOUR TENANCY IS READY"
    log_ok "What you have now: your own tenancy, with its own secret codes (locked away), its own folders, a control service on port $ORCHESTRATOR_PORT, unelevated UBI Grade ${UBI_GRADE:-0.1} on port ${UBI_BOUND_PORT:-$UBI_PORT} and unelevated UCI Grade ${UCI_GRADE:-0.1} on port $UCI_PORT."
fi
log_ok "Dashboard: $WORKSPACE_ROOT/dashboard.html"
if [ "$CHILD_TENANCY" != "true" ] && [ "$QUIET_TENANCY" != "true" ]; then
    # Scenario one / standalone (Dbug ruling 2026-12-19): runtime index
    # at dbug/workspace/index.html listing the one dashboard, opened in
    # the default browser unless --no-open.
    _index_dir="$(dirname "$DBUG_ROOT")"
    printf '%s\n' "1|$HIERARCHY_ROLE|${SENIORITY_RANK:-0}|$_index_dir|${UBI_BOUND_PORT:-$UBI_PORT}|$ORCHESTRATOR_PORT||$UCI_PORT" \
        | write_index_page "$WORKSPACE_ROOT/index.html" "$TOP_FOLDER_NAME" standalone 1
    check_page_links "$WORKSPACE_ROOT" || log_fatal "Page link check failed for $WORKSPACE_ROOT (see LINK CHECK FAILED lines above). The install remains at $PAIR_PARENT."
    open_dashboard_pages "$WORKSPACE_ROOT/index.html"
fi
log_ok "Tenancy folders: $DBUG_ROOT"
log_ok "Control service folders: $BUGHUB_ROOT"
log_ok "Your tenancy's public code (GUID_BA): $GUID_BA"
log_ok "Your public client code (GUID_CA): $GUID_CA"
log_ok "Your user name: $USER_NAME"
log_ok "Environment: $ENV_VALUE"
log_ok "Rules version: $PROTOCOL_VERSION"
if [ "$QUIET_TENANCY" = "true" ]; then
    log_ok "Control service: not started (quiet tenancy). Server file: $PTS_PATH (not started)."
else
    log_ok "Control service (not graded): http://127.0.0.1:$ORCHESTRATOR_PORT/bughub/v1/health (its process number is in $BUGHUB_RUNTIME_ROOT/orchestrator.pid)"
    log_ok "Unelevated UBI: Grade ${UBI_GRADE:-0.1}, server.py at $PTS_PATH (port $UBI_PORT)"
    log_ok "Unelevated UCI: Grade ${UCI_GRADE:-0.1}, server.py at $UCI_PTS_PATH (port $UCI_PORT)"
    log_ok "Client bugbase (Grade 0 rows): $CLIENT_DB_PATH"
fi
log_ok "Master vault (your secret codes, locked): $MASTER_VAULT_PATH"
log_ok "Your profile: $CLIENT_PROFILE_PATH"
log_ok "Checklist: $IPO_VALIDATOR_BA_PATH and $IPO_VALIDATOR_CA_PATH"
log_ok "Control service database: $BUGHUB_DB_PATH"
log_ok "Tenancy database: $SESSION_DB_PATH"
log_ok "Peer mode: off"
if [ "$QUIET_TENANCY" != "true" ]; then
printf '\n%s\n' "To stop the three programs when you are done:"
printf '%s\n' "  kill \$(cat $BUGHUB_RUNTIME_ROOT/ubi-server.pid)   (stops your server)"
printf '%s\n' "  kill \$(cat $BUGHUB_RUNTIME_ROOT/uci-server.pid)   (stops the unelevated UCI server)"
printf '%s\n' "  kill \$(cat $BUGHUB_RUNTIME_ROOT/orchestrator.pid)   (stops the control service)"
fi
printf '\n%s\n' "DRAFT v2.2 second draft (pre-foundation, not locked, local only): fork design and open points are in the header."
