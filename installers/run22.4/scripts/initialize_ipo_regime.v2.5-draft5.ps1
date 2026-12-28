# =============================================================================
# initialize_ipo_regime.v2.5-draft5.ps1 - Windows mirror of initialize_ipo_regime.v2.5-draft5.sh
# v2.5-draft3 (RUN22.2, Love ruling 2026-12-28): prebuilt handler.exe /
# orchestrator.exe may be supplied by the wrapper via
# BUGWORLD_PREBUILT_HANDLER[_SHA256] and
# BUGWORLD_PREBUILT_ORCHESTRATOR[_SHA256] and (RUN22.4, v2.5-draft5,
# Love's journal-first ruling 2026-12-28)
# BUGWORLD_PREBUILT_GENERATOR[_SHA256] + BUGWORLD_GENERATOR_SOURCE;
# each is SHA-256 verified (.NET SHA-256, Get-Sha256Hex) before use,
# never run unverified, then copied beside its source (go\handler.exe,
# .bughub\go\orchestrator.exe, .bughub\go\bugworld-generator.exe
# beside .bughub\go\bugworld-generator.go). The generator replaces
# every Python/Node generation helper this script used: machine scan,
# database seeding (journal-append to
# .bughub\runtime\bugworld-journal.json; bugbase.db is created at
# the combined Python+Node toolchain handover, not at Grade 0 - when
# Node is usable and the JavaScript Orchestrator is selected,
# runtime\import-journal.js creates/imports the database from the
# journal during this install, otherwise the journal alone stands),
# session DB / bugworld_state / record-pts / hierarchy records, and
# the UBI health probe (http-health). No Python, no Node and no git
# are needed to initialize; server.py py_compile validation moves to
# the toolchain stage (first Python arrival).
# so no Go toolchain is needed by a new client. Priority: existing
# binary in place > verified prebuilt > compile from source if Go
# present > materialise-only Grade 0.1; on OverwriteGenerated the
# verified prebuilt replaces the binary in place. RUN21 proved
# v2.4-draft1 initialize+delete on BUGBASE-PC1 2026-12-28; this
# v2.5-draft3 passed the RUN22.2 test on BUGBASE-PC1 2026-12-28; this v2.5-draft5 build hardens the port purge and awaits its RUN22.4 test.
# v2.4 (Love ruling 2026-12-27, staged Go-bootstrap Orchestrator): the
# canonical JavaScript Orchestrator (.bughub\src\main.js) is always
# materialised, AND beside src\ sits go\orchestrator.go, the Go
# bootstrap Orchestrator (standard library only), compiled from that
# inspectable source with GOPROXY=off to go\orchestrator.exe, plus
# runtime\import-journal.js for the later handover. Exactly one
# Orchestrator binds the SPAS year port, whoever runs it: node main.js
# starts ONLY when Node >= 22.5 AND node:sqlite actually works (an
# in-memory database probe; the version number alone is not enough),
# otherwise the Go bootstrap starts where node main.js would have
# started, on the same port, with the same runtime\orchestrator.pid
# and logs\orchestrator.log conventions. BUGWORLD_SIMULATE_NO_NODE=1
# forces the Go selection for the Orchestrator. Generation itself
# needs neither Node nor Python (bugworld-generator, journal-first),
# so the simulation proves a whole fresh install with truly no Node:
# Go handlers + Go bootstrap Orchestrator, Grade 0.2, journal records
# standing until the toolchain handover creates bugbase.db. Before a JavaScript start, this pair's own
# runtime\orchestrator-journal.json (written by the Go bootstrap) is
# imported into bugbase.db by runtime\import-journal.js, which also
# synthesises one idempotent handover transition event; a foreign
# journal is never imported or deleted. /health says who is standing
# in: handler 'js' or 'go-bootstrap'. v2.3 hybrid pair per node is
# unchanged: mcp\server.py AND sibling go\handler.go, IPO services
# start as compiled Go handlers, server.py materialised only. RUN20
# and v2.3 originals untouched. (v2.4-draft1 was proven on
# BUGBASE-PC1 in RUN21, 2026-12-28; v2.5-draft3 passed RUN22.2; v2.5-draft5 awaits RUN22.4.)
# Douglas rulings 2026-12-18. Bugs are free !!!
# PSP - Portable Services Principle of Bugworld (Dbug ruling
# 2026-12-19 17:45-17:49 GMT; parity with the .sh): the memory wall
# <type>/<GUID_BA>/<ENV>/ is installation-specific, so nothing
# installation-specific (GUID_BA, GUID_CA, ENV, Bugworld year,
# absolute paths, memory-wall segments, this pair's ports) is
# hard-coded in generated service files or pages, including the
# .bughub Orchestrator files and tutorials_manifest.json. OPTION B
# (Dbug ruling 2026-12-21): there is NO dbug\workspace\config
# directory. The authoritative runtime config lives at
# dbug\workspace\sessions\<GUID_BA>\<ENV>\config\
# bugworld_runtime.json (+ bugworld-runtime.js mirror for file://
# pages; public/runtime values only), and generated
# index/dashboard/tutorials.html bake that relative sessions path in
# at install time (pages no longer generic across installs;
# whole-tree transplant still works; values still read at runtime).
# NAMING (Dbug forensic ruling 2026-12-21): generated JSON files are
# snake_case, generated JS files are hyphenated (tutorials-manifest.js
# mirrors tutorials_manifest.json; bugworld-runtime.js mirrors
# bugworld_runtime.json). The pre-rename bugworld-runtime.json name
# is recognised READ-ONLY as a legacy fallback for old installs.
# Values come from that runtime config or the PSP cascade:
# secrets-file presence (existence only) -> sessions\<GUID_BA>\
# <ENV>\config\guid_ca.json -> sessions\<GUID_CA>\<ENV>\config ->
# ata_state.json existence; yielding GUID_BA, ENV, GUID_CA, year.
# Generic resolvers live beside the runtime config:
# sessions\<GUID_BA>\<ENV>\config\psp_cascade.py and
# psp-cascade.js; server.py and Orchestrator src\config.js embed
# the cascade. Config-class files hold values; code/pages do not.
# Legacy UCI Node stub no longer materialised (2026-12-21); one-shot
# runtime/*.json helper inputs are deleted on success. Remaining
# absolute paths are config-class records only, by design:
# .bughub/config.json + config/bughub.json, sessions/<GUID_BA>/<ENV>/
# config/hierarchy.json (behind the Bugworld fork, every pair;
# dominant/parent/project roots - hierarchy facts about OTHER
# pairs) and services_manifest.json (pts_path), bugbase.db rows, the safety
# journal, logs and pid files. Pages and service code hold none.
# CONFIG AUTHORITY (2026-12-21 audit; comment only, no schema change,
# no config file removed): .bughub\config\bughub.json is the
# Orchestrator authority; dbug\workspace\sessions\<GUID_BA>\<ENV>\
# config\bugworld_runtime.json (the Option B sessions home) is the
# PSP/pages/server.py authority; .bughub\config.json is a transition
# record/mirror only and is NON-authoritative. The name
# canonical_services has two distinct semantics - do not conflate
# them: the hundred-block map in .bughub\config (bughub.json, mirrored
# in config.json) versus the empty supervisor list in
# services_manifest.json (sessions config; supervisor starts none).
# GRADE 0 (Dbug ruling 2026-12-19 17:36 GMT, parity with the .sh):
# pre-foundation, unelevated (unelevated = NOT admin_role). Per unelevated
# node row in the CLIENT bugbase (sessions\<GUID_CA>\<ENV>\db\bugbase.db,
# table node_pts, grade TEXT; mirrored in pair .bughub\db\bugbase.db):
# Grade 0 registered, 0.1 materialised (server.py at deterministic PTS),
# 0.2 registered+materialised+activated (verified running). Grades 1/2/3
# admin_role only. Services (incl. Orchestrator) NOT graded. No Python /
# no terminal assumed possible: install succeeds, index opens, dashboard
# shows servers not running + grade, tutorials.html explains Grade 0 /
# no-Python / terminal + latest PowerShell from Microsoft. Env
# BUGWORLD_SIMULATE_NO_PYTHON=1 is now a no-op kept for compatibility:
# generation and activation need no Python at all (Go handlers run the
# services, server.py is materialised only and its py_compile check
# moves to the Python+Node toolchain stage). PTS deterministic BOTH UBI GUID_BA
# and UCI GUID_CA. MEMORY WALL CORRECTION (Dbug 2026-12-21
# 21:09-21:13 GMT): wall inside every first-level dbug directory
# (agent, alias, id, openid, superid, channel, space, forum, group,
# team, cassette) is ALWAYS {GUID_BA}/{ENV}; GUID_CA never forms the
# wall outside the sole workspace/sessions fork exception. PTS =
# dbug\<type>\{GUID_BA}\<ENV>\<base code_name char-dirs>\<derived>\
# mcp\server.py. Classification NEVER blocks (OPEN-V22-5 closed): uppercase
# superid; all digits id; lowercase/dash+digit openid; lowercase/dash
# alias; agent is PARAM/admin-side. Enter default (Douglas ruling): scenario
# two in both .ps1 and .sh; root is explicit only (type ROOT). Core three auto-start default yes;
# optional/canonical services default no.
# Pre-foundation. Windows initialize+delete proven in RUN21
# (BUGBASE-PC1, 2026-12-28, v2.4-draft1); v2.5-draft3 passed RUN22.2; v2.5-draft5 awaits RUN22.4.
# Scenario one = sibling pair .bughub+dbug at root (dominant
# Orchestrator at root, unambiguous). Scenario two = non-root,
# bugworld_project_0 (renamable) + flat bugworld_project_1..9, minimum two
# instances. Six servers for two instances: Orchestrator year-ending port
# (5026 in 2026 ... 5049 in 2049), unelevated UCI ending 04 materialised +
# activated, unelevated UBI ending 05; elevated UCI ending 24 (2024/5024/5124)
# and elevated UBI ending 25 (2025/5025/5125) canonical, NOT started:
# elevated = admin role, none in pre-foundation, needed for first foundation.
# services_manifest.json CREATE then CHECK (sessions Bug World branch/config),
# canonical services empty, supervisor starts none by default. Safety lock
# reserves 5000-5999 (10 canonical projects x 100 ports). Five cells:
# endings 90-99, 80-89, 70-79, 60-69, 50-59; zero-ending emergency only;
# 45 usable; dominant Orchestrator allocates. Boss heartbeat 15s, one row
# per MCP service overwritten in .bughub bugbase.db.
# =============================================================================
#Requires -Version 5.1
# ==============================================================================
# initialize_ipo_regime.v2.2-draft2.ps1 - DRAFT v2.2 (second draft),
# PRE-FOUNDATION, WINDOWS / PowerShell port of
# initialize_ipo_regime.v2.2-draft2.sh (fork design, Dbug 2026-12-16).
# STATUS: DRAFT ONLY - NOT LOCKED, LOCAL ONLY. (Historical v2.2
# header below; Windows proven RUN21 2026-12-28 for v2.4-draft1,
# v2.5-draft3 RUN22.2 passed; v2.5-draft5 RUN22.4 test pending.)
# Created 2026-12-16 from the tested initialize_ipo_regime.ps1 payloads
# plus the draft2 shell changes. Windows testing waits until Sunday
# 2026-12-20 (BUGBASE-PC1/PC2). Documentation hard-lock 2026-12-22.
# This file does NOT replace initialize_ipo_regime.ps1.
#
# THE FORK: scenario one (preferred) installs the sibling pair at the
# root (default <system-drive>\dbug + <system-drive>\.bughub): Orchestrator on the Bugworld
# year port (2026 now), unelevated UBI straight to canonical 2005.
# Scenario two (-NonRoot, or answer NO): chosen location, first folder
# default bugworld_project_0 (underscores exact, final character a
# digit; renameable anyway the user wishes). The installer creates,
# inside it on the user's machine: .bughub, dbug and flat sibling
# bugworld_project_1..9 (not nested inside each other), 2-10 instances
# (REDRAFT Dbug 2026-12-16: minimum TWO embedded, outer renameable,
# inner exactly bugworld_project_1 marker; whole-machine scan before
# install for top / port-leasing authority - see Invoke-MachineScan),
# 5000-series ports
# pair n UBI 5005+(n-1)*100, Orchestrator 5000+(n-1)*100+YY where YY
# is the Bugworld year ending (2026: 5026/5126; 2027: 5027/5127).
# DBPA strategy: occupied port bumps +10000, recorded in
# .bughub\config\port-binding.json. Transition table cached inline
# to microseconds until 2031; .bughub\config.json generated from it.
# Questions: root 4 (fork, username, ENV, INITIALIZE IPO REGIME);
# chosen location 7 (fork, username, ENV, location, project name,
# instances, confirmation). Options supplied are not asked; child
# tenancy runs ask nothing. Existence tests run before creating:
# root pair both present + stopped = offer start/repair/overwrite/
# delete-and-reinstall (see Resolve-Fork);
# one present = rebuild missing half; project folder present = stop.
# GUID_A/B/C per tenancy; GUID_AA completely secret, GUID_BA/GUID_CA
# public only, secret halves never printed (GUID_AB treated secret,
# still open). Username display-only, open characters, never in a path.
# OVERLAY: ..\orchestrator\*.v2.2-draft.js beside this script's
# folder are copied into each pair; without them the real v2.2
# portAllocator embedded in this script is used (no stub).
# HIERARCHY (Dbug 2026-12-16): a central hub manages port bindings.
# .bughub at the root (<system-drive>\.bughub) is the top / most senior dominant
# Orchestrator, the "number one boss". Otherwise the Orchestrator in
# bugworld_project_0 (or the renamed top folder) is most senior /
# dominant; flat sibling pairs are subsidiaries and defer directly to
# the dominant, which leases and releases ports (through bugbase.db).
# A renamed top folder is recognised by looking UP (a root .bughub or
# an ancestor pair above it) and DOWN (bugworld_project_1..9 flat inside it), never by its name alone.
# DESIGN DECISION - NOT CONFIRMED: declaring seniority at install
# time in the pair's config (config\bughub.json, config.json,
# src\config\defaults.json; leases themselves live in bugbase.db)
# is a Muse proposal, not a Dbug ruling. The hierarchy above is
# Dbug's; this declaration mechanism still needs his confirmation.
# CANONICAL SERVICES (root base 2000; scenario-two mirrors
# 5000-5040, 5100-5140, ... 5900-5940, same offsets): 2000/2010/2020
# emergency-reserved; 2001 tiangan-core, 2002 agent-dashboard,
# 2003 alias-monitor, 2004 unelevated-uci, 2005 unelevated-ubi,
# 2006 script-writer, 2007 peer-api, 2008 bugswitch-control,
# 2009 first-foundation, 2011 thea-blueprint, 2012 gaia-machine,
# 2013 operations-report, 2014 encoder-model, 2015 secret-moon,
# 2016 bbc-book-editor, 2017 multiplayer-api, 2018
# bank-account-manager, 2019 second-foundation, 2021 dsa_1,
# 2022 dsa_2, 2023 dsa_3, 2024 elevated-uci, 2025 elevated-ubi,
# 2026 bughub-orchestrator (year port). CANDIDATE names (Love's
# candidate list, RUN22.2): flagged as candidates, not locked.
# Name changes: theia-blueprint -> thea-blueprint (Love
# 2026-12-27 spelling check), DSA1/dsa1 -> dsa_1, UCI/UBI ->
# unelevated-uci/-ubi, 2022-2025 added.
# This installer declares the map in config; it does not start the
# services (developing them is a connector step, spec v2.2 draft).
# OPEN: seniority declaration (above), deferral protocol details,
# root cell leasing, GUID_AB, DBPA read-back,
# emergency 0-ending ports. OPEN-V22-5 (node type, CORRECTION Dbug
# 2026-12-16 voice): not every GUID_BA is superid. Uppercase present
# => superid; all-digits GUID_BA (very unlikely) => id; every other
# character mix is UNDEFINED in the pre-foundation documentation so
# far and no type is invented for it (the earlier "no uppercase +
# numeral => openid" rule was invented and is removed). DRAFT
# DEFAULT, FLAGGED FOR DBUG'S RULING before the 2026-12-22 hard-lock:
# stop before creating this tenancy. Trade-off: no-uppercase GUID_BA
# is about (37/63)^11 = 0.29% (~3 in 1,000 installs; all-digits
# ~1.6e-9), so stopping hits roughly 3 in 1,000 installs and can stop
# a later child tenancy after earlier pairs exist; silently
# regenerating would never stop but conditions the GUID distribution
# on its first 11 characters. Framing (Dbug, 2026-12-16): muse.ai
# users install Bugworld in their own Muse VM; the UBI MCP server
# sits behind its own memory wall, services do not. Windows risks:
# execution policy, admin
# rights for C:\ root, long paths in nested PTS, process/PID and
# port checks, Node/Python on PATH. Windows proven RUN21
# 2026-12-28 (v2.4-draft1); v2.5-draft3 passed RUN22.2; v2.5-draft5 awaits RUN22.4.
# ==============================================================================
<#
.SYNOPSIS
    BUGWORLD 2026 - IPO Regime Initialization for Windows (v2, PowerShell).

.DESCRIPTION
    Windows port of initialize_ipo_regime.sh (bash, v2, 4,131 lines).
    Sets up one tenancy: folders, fresh secret codes, a control service
    (the orchestrator) on port 2026, and your server (UNELEVATED_UBI,
    the PTS server) on port 5005, under the sibling pair you choose
    (usually <system-drive>\dbug and <system-drive>\.bughub - see INSTALL LOCATION below).
    Six steps, in the same order as the bash installer.

    STATUS: RUN 8 SUCCEEDED 2026-12-09 - all six steps, "DONE - YOUR
    TENANCY IS READY", control service on 2026 and server on 5005, both
    running. The icacls snag from RUN 7 is fixed in this file. Run it
    only when Douglas says so.

    RUN 1 (BUGBASE-PC3, 2026-12-09 09:02 GMT) FAILED at Step 3: Node
    refused initialize-bugbase.json with "Bad escaped character in JSON
    at position 24" - Windows backslashes in the paths had been written
    raw into the JSON. Fixed 2026-12-09: every path interpolated into a
    generated JSON file now uses its backslash-doubled form (see the
    JSON ESCAPING note below the path definitions). The manifest and
    config.js already doubled theirs; the six generated JSON files did
    not. A second, smaller finding from RUN 1: icacls exited 87 on every
    restricted file and folder, so nothing was locked down (files were
    still written, with default permissions). The cause was not known
    then; Set-RestrictedAcl was changed to keep icacls's own error text
    in the warning instead of throwing it away.

    RUN 3 (BUGBASE-PC3, 2026-12-09 09:38 GMT) got past Step 3 - the
    database was created, 13 tables, bootstrap lease seeded - and then
    found three more things. (RUN 2 was the old, pre-fix file run by
    mistake, and failed at Step 3 the same way RUN 1 did.) First, the
    icacls reason finally appeared: "Invalid parameter (OI)(CI)(F)" -
    the permission itself must not sit inside parentheses; icacls wants
    user:(OI)(CI)F for a folder and user:F for a file. Fixed. Second,
    Step 4's npm install took 4 minutes on a 6.9 GB machine for zero
    dependencies - that was the "hanging" cursor: slow, not stuck.
    Third, starting the control service failed because Start-Process
    refuses to send output and errors to the SAME file; errors now go
    to their own file (orchestrator-error.log, ubi-server-error.log).
    Also fixed in the same pass: the YES and INITIALIZE IPO REGIME
    answers are now trimmed of stray spaces before comparing (RUN 3
    refused " INITIALIZE IPO REGIME" for one leading space; the bash
    installer's `read` strips spaces the same way). The same trim was
    applied to the delete script's DELETE IPO REGIME answer.

    RUN 7 (BUGBASE-PC3, 2026-12-09 13:22 GMT) SUCCEEDED - the first
    full Windows run. (RUN 5 and RUN 6 ran the old files by mistake;
    RUN 7 used the fixed file, hash 7AF61703..., GUIDs bcv-QW9QFnp /
    lUQ4ttNv-7J.) All six steps completed, "DONE - YOUR TENANCY IS
    READY", control service answering on 2026 and server answering on
    5005. The Start-Process fix from RUN 3 held. One snag remained:
    icacls STILL failed, with new words - folders: Invalid parameter
    "(OI)(CI)F", files: Invalid parameter "". The RUN 3 permission
    form was right for icacls, but wrong for PowerShell: in
    "$env:USERNAME:(OI)(CI)F" PowerShell reads the colon as part of
    the variable reference, so the name comes out empty and icacls
    receives only "(OI)(CI)F" (or "" for files). Fixed 2026-12-09 in
    Set-RestrictedAcl: use "$($env:USERNAME):(OI)(CI)F" and
    "$($env:USERNAME):F" - the $() ends the variable before the colon.

    RUN 8 (BUGBASE-PC3, 2026-12-09) SUCCEEDED - all six steps, "DONE -
    YOUR TENANCY IS READY", control service answering on 2026 and server
    answering on 5005. Tenancy GUIDs dZQ3RZsSQ7t / 6BOSlIEcUP7. The
    icacls fix from RUN 7 held. Announced in Slack 2026-12-09 21:26 GMT.

    INSTALL LOCATION (Douglas, 2026-12-10): the pair does not have to
    live at the root of C:. If -DbugRoot / -BugHubRoot are given, they
    are used as-is (the two folders must sit side by side in one folder,
    named dbug and .bughub). If they are not given, this script ASKS:
    press Enter to use the usual place (<system-drive>\dbug + <system-drive>\.bughub), or type
    another folder to hold the pair. If the chosen place is not the
    root, the script warns in plain words that <system-drive>\dbug and <system-drive>\.bughub
    will be left completely untouched, and asks for YES before anything
    is made. The pair names are fixed - only the folder that holds them
    moves. The ports do not move with the folders: the control service
    still binds 2026 and the server still binds 5005, so if something
    is already answering on 2026 (probably the root pair's control
    service), this script stops before making anything and says so.
    The Tauri wrapper passes -DbugRoot / -BugHubRoot explicitly (the
    root pair), so the question is skipped there; a location choice
    inside the wrapper's own window is still open, not built yet.

    WHAT IS THE SAME AS THE BASH INSTALLER:
    - The embedded Node.js orchestrator files and the embedded Python
      server.py are reused VERBATIM - Node and Python run on Windows too,
      so those blocks needed no translating at all. Only the shell wrapper
      (folders, codes, JSON, process startup, health checks, logging)
      became PowerShell.
    - Same six steps, same checks, same file layout, same ports:
      orchestrator 2026, server 5005 in the IPO phase (2005 only later,
      after the connection is made and confirmed, per Douglas's ruling
      2026-12-09 07:02 GMT).
    - Same GUID rules: fresh 128-bit codes every run, GUID_BA/GUID_CA the
      first 11 characters of GUID_B/C, base name must hold an uppercase
      letter or a numeral (SPAS-30 DERIVED rule, S-02/S-03).
    - Same safety rules: never overwrites an existing file; refuses
      safely (asks first) when the control folder is missing; nothing is
      deleted.

    WHAT IS DIFFERENT ON WINDOWS (see BUILD-NOTES.md for the full list):
    - The IPO marker is ONE file only (content {}, valid empty JSON),
      at sessions\<GUID_CA>\<ENV>\config\ata_state.json, per Douglas's
      ruling 2026-12-09 07:32 GMT. The bash installer still makes both
      copies; this script follows the new rule.
    - The server is the UNELEVATED_UBI / PTS server (Douglas's rulings
      2026-12-09 07:22-07:23 GMT: ELEVATED_UBI has an APTS, UNELEVATED_UBI
      has a PTS).
    - Unix permissions (chmod 600/700) have no direct Windows equivalent:
      restricted files and folders are locked to the current user with
      icacls where possible; if that fails the script warns and carries on.
    - 'exit' is never used: fatal stops use 'throw', which ends the script
      without closing the terminal if the script was pasted line by line.
    - The vault file bugworld_session_vault.json is excluded from the
      secret-file search (launcher v2.2 fix).
    - Open questions from the bash header (OPEN-00 to OPEN-25) are NOT
      repeated here - see the bash original for the full list.

    RUN IT with PowerShell 7 (recommended, as a file):
        pwsh -File .\initialize_ipo_regime.ps1
    Or with options:
        pwsh -File .\initialize_ipo_regime.ps1 -UserName douglas
#>

[CmdletBinding()]
param(
    [switch]$Root,
    [string]$RootParent = "$env:SystemDrive\",
    [switch]$NonRoot,
    [string]$Location = '',
    [string]$ProjectName = 'bugworld_project_0',
    [int]$Instances = 2,
    [string]$Environment = '',
    [string]$UserName = '',
    [string]$ProtocolVersion = '2026',
    [string]$DbugRoot = "$env:SystemDrive\dbug",
    [string]$BugHubRoot = "$env:SystemDrive\.bughub",
    [string]$NowUtc = '',
    [int]$PairIndex = 0,
    [string]$Seniority = '',
    # Hierarchy declaration (Muse proposal, NOT confirmed - see header).
    # Supplied by the scenario-two parent per pair; computed from the
    # install location (look up / look down) when not supplied.
    [string]$HierarchyRole = '',
    [int]$SeniorityRank = 0,
    [string]$DefersTo = '',
    [string]$DominantBugHub = '',
    [switch]$SubsidiariesExpected,
    [int]$OrchestratorPort = 0,
    [int]$UbiPort = 0,
    [switch]$ChildTenancy,
    [switch]$QuietTenancy,
    [switch]$AllowOutsideHome,
    [switch]$Confirmed,
    [switch]$NoOpen,
    [string]$ExistingRootAction = '',
    [switch]$MachineScan,
    [string[]]$ScanRoot = @(),
    [switch]$Help
)
$Script:BoundParameters = $PSBoundParameters

$ErrorActionPreference = 'Stop'

# ============================================================================
# Fixed roots and constants (bash: R-01)
# ============================================================================
$Script:Fsc62Plus = 'abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-'
# Capture caller-supplied ports BEFORE the defaults below: $Script:X
# and the param $X are the same script-scope variable, so assigning
# the default would otherwise erase a passed -OrchestratorPort /
# -UbiPort (sibling project pairs must keep their 5000-series ports). The
# hierarchy params are likewise left untouched here for that reason.
$Script:RequestedOrchestratorPort = $OrchestratorPort
$Script:RequestedUbiPort = $UbiPort
$Script:OrchestratorPort = 2026
$Script:UbiPort = 2005
$Script:ProtocolVersionDefault = '2026'
$Script:BugworldYear = 2026
$Script:OrchYearEnding = 26
$Script:TransitionInstant = ''
$Script:NextTransition = ''
$Script:ForkMode = ''
$Script:ProjectRoot = ''
$Script:ProjectRootPreExistedEmpty = $false
$Script:AlreadyInstalled = $false
$Script:OverwriteGenerated = $false
$Script:ExistingRootStartFailed = $false
$Script:ProjectParentDone = $false
$Script:ServiceBasePort = 2000
# Canonical service map (Dbug 2026-12-16), root allocations. Scenario
# two mirrors the same offsets on 5000-5040 ... 5900-5940. 2000, 2010
# and 2020 are emergency-reserved (no service). The Orchestrator entry
# is the Bugworld year port: 2026 now, 2027 after the transition; its
# mirrored port follows the year ending, not a fixed offset.
# CANDIDATE names (Love's candidate list, RUN22.2; thea not theia
# per Love 2026-12-27 spelling check, dsa_1 not dsa1/DSA1).
$Script:CanonicalServices = [ordered]@{
    2001 = 'tiangan-core';       2002 = 'agent-dashboard'
    2003 = 'alias-monitor';      2004 = 'unelevated-uci'
    2005 = 'unelevated-ubi';     2006 = 'script-writer'
    2007 = 'peer-api';           2008 = 'bugswitch-control'
    2009 = 'first-foundation';   2011 = 'thea-blueprint'
    2012 = 'gaia-machine';       2013 = 'operations-report'
    2014 = 'encoder-model';      2015 = 'secret-moon'
    2016 = 'bbc-book-editor';    2017 = 'multiplayer-api'
    2018 = 'bank-account-manager'; 2019 = 'second-foundation'
    2021 = 'dsa_1';              2022 = 'dsa_2'
    2023 = 'dsa_3';              2024 = 'elevated-uci'
    2025 = 'elevated-ubi'
}
$Script:EmergencyPorts = @(2000, 2010, 2020)
$Script:EnvironmentGiven = $Script:BoundParameters.ContainsKey('Environment')
$Script:ProtocolVersionGiven = $Script:BoundParameters.ContainsKey('ProtocolVersion')
$Script:ProjectNameGiven = $Script:BoundParameters.ContainsKey('ProjectName')
$Script:InstancesGiven = $Script:BoundParameters.ContainsKey('Instances')

# ============================================================================
# Logging helpers (bash: log_section / log_info / log_ok / log_warn / log_fatal)
# A fatal stop uses 'throw': it ends the script, and it does NOT close the
# terminal if the script was pasted into the console line by line.
# ============================================================================
function Write-Section {
    param([string]$Title)
    Write-Host ''
    Write-Host $Title -ForegroundColor Cyan
}

function Write-Info {
    param([string]$Message)
    [Console]::WriteLine("INFO $Message")
}

function Write-Ok {
    param([string]$Message)
    [Console]::WriteLine("OK $Message")
}

function Write-Warn {
    param([string]$Message)
    [Console]::WriteLine("WARN $Message")
}

function Write-Fatal {
    param([string]$Message)
    # Expected refusal: one clean STOPPED line + exit 1, no stack trace.
    # Child instance runs report exit 1 to the project parent.
    Write-Host "STOPPED: $Message" -ForegroundColor Red
    exit 1
}


# ============================================================================
# RUN22.2 (v2.5-draft3) module bootstrap + .NET SHA-256.
# ROOT CAUSE of the RUN22/RUN22.1 prebuilt failure on BUGBASE-PC1
# (2026-12-28): the wrapper-extracted handler.bin/orchestrator.bin were
# present and intact (wrapper re-hashed them on disk), but this script's
# PowerShell host (powershell.exe -NoProfile launched by the wrapper)
# could not resolve Get-FileHash: "The term 'Get-FileHash' is not
# recognized as the name of a cmdlet..." - module autoload failing in
# that host, while interactive pwsh hashed fine. NOT antivirus.
# Fix, two layers:
#  1. Hashing no longer uses any cmdlet: Get-Sha256Hex below is pure
#     .NET (System.Security.Cryptography.SHA256 over a FileStream).
#  2. The modules whose cmdlets this script needs later
#     (Microsoft.PowerShell.Utility: ConvertTo/From-Json,
#     Invoke-RestMethod/WebRequest, Select-String, Add-Type;
#     Microsoft.PowerShell.Management: process/path cmdlets;
#     NetTCPIP: Get-NetTCPConnection; CimCmdlets: Get-CimInstance)
#     are imported explicitly, by name then by $PSHOME path, so a
#     broken autoload/PSModulePath cannot ambush a later critical
#     path. Import failure is non-fatal here: existing guards
#     (netstat fallback, SilentlyContinue CIM probes) still apply,
#     and prebuilt verification no longer depends on any module.
# ============================================================================
function Import-BugworldModules {
    foreach ($moduleName in @('Microsoft.PowerShell.Utility', 'Microsoft.PowerShell.Management', 'NetTCPIP', 'CimCmdlets')) {
        try {
            Import-Module -Name $moduleName -ErrorAction Stop -DisableNameChecking
            continue
        } catch { }
        try {
            $manifest = Join-Path $PSHOME (Join-Path 'Modules' (Join-Path $moduleName "$moduleName.psd1"))
            if (Test-Path -LiteralPath $manifest -PathType Leaf) {
                Import-Module -Name $manifest -ErrorAction Stop -DisableNameChecking
            }
        } catch { }
    }
}
Import-BugworldModules

function Get-Sha256Hex {
    # SHA-256 of a file as lowercase hex, .NET only - no cmdlet, no
    # module autoload (RUN22.2 root-cause fix; see above). Throws on
    # any IO error so callers keep their specific diagnostics.
    param([string]$Path)
    $stream = $null
    $sha = $null
    try {
        $stream = [System.IO.File]::OpenRead($Path)
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $hashBytes = $sha.ComputeHash($stream)
        return ([System.BitConverter]::ToString($hashBytes)).Replace('-', '').ToLowerInvariant()
    } finally {
        if ($null -ne $sha) { $sha.Dispose() }
        if ($null -ne $stream) { $stream.Dispose() }
    }
}

# ============================================================================
# RUN22.2 prebuilt binaries (v2.5-draft3). Wrapper contract:
#   BUGWORLD_PREBUILT_HANDLER=<path>
#   BUGWORLD_PREBUILT_HANDLER_SHA256=<hex>
#   BUGWORLD_PREBUILT_ORCHESTRATOR=<path>
#   BUGWORLD_PREBUILT_ORCHESTRATOR_SHA256=<hex>
#   BUGWORLD_PREBUILT_GENERATOR=<path>          (bugworld-generator.bin)
#   BUGWORLD_PREBUILT_GENERATOR_SHA256=<hex>
#   BUGWORLD_GENERATOR_SOURCE=<path>            (bugworld-generator.go)
# A prebuilt binary is used ONLY after its .NET SHA-256 (Get-Sha256Hex) matches
# the supplied hash. On any mismatch / missing file / missing or
# malformed hash: warn once and fall back (compile from source if
# Go is present, else materialise-only Grade 0.1). An unverified
# binary is NEVER copied into place or run. Verified prebuilt is
# copied beside its source (go\handler.exe,
# .bughub\go\orchestrator.exe). Priority at each build site:
# existing binary in place > verified prebuilt > compile from
# source > materialise-only; on OverwriteGenerated the verified
# prebuilt replaces the binary in place.
# ============================================================================
$Script:PrebuiltHandlerWarned = $false
$Script:PrebuiltOrchestratorWarned = $false
$Script:PrebuiltGeneratorWarned = $false
function Get-PrebuiltSpec {
    param([string]$Kind)
    if ($Kind -eq 'handler') {
        return @{ Path = $env:BUGWORLD_PREBUILT_HANDLER; Sha256 = $env:BUGWORLD_PREBUILT_HANDLER_SHA256 }
    }
    if ($Kind -eq 'orchestrator') {
        return @{ Path = $env:BUGWORLD_PREBUILT_ORCHESTRATOR; Sha256 = $env:BUGWORLD_PREBUILT_ORCHESTRATOR_SHA256 }
    }
    if ($Kind -eq 'generator') {
        return @{ Path = $env:BUGWORLD_PREBUILT_GENERATOR; Sha256 = $env:BUGWORLD_PREBUILT_GENERATOR_SHA256 }
    }
    return $null
}
function Test-PrebuiltBinary {
    # $true only if env path+hash present and SHA-256 matches.
    # Silent when no prebuilt supplied; warns once per kind when
    # one was supplied but cannot be verified, stating the SPECIFIC
    # reason (RUN22.2: the RUN22 lumped warning could not tell a
    # quarantined/missing file from a hash problem).
    param([string]$Kind)
    $spec = Get-PrebuiltSpec -Kind $Kind
    if ($null -eq $spec) { return $false }
    $path = "$($spec.Path)".Trim()
    $want = "$($spec.Sha256)".Trim().ToLowerInvariant() -replace '\s', ''
    if ([string]::IsNullOrWhiteSpace($path) -and [string]::IsNullOrWhiteSpace($want)) { return $false }
    $reason = $null
    if ([string]::IsNullOrWhiteSpace($path)) {
        $reason = 'no path supplied (BUGWORLD_PREBUILT_* env var empty)'
    } elseif ([string]::IsNullOrWhiteSpace($want)) {
        $reason = 'SHA-256 env var missing/empty'
    } elseif ($want -notmatch '^[0-9a-f]{64}$') {
        $reason = "SHA-256 env var malformed (length $($want.Length), expected 64 hex chars)"
    } elseif (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $reason = 'file missing at supplied path (removed/quarantined after extraction?)'
    } else {
        try {
            $got = Get-Sha256Hex -Path $path
            if ($got -eq $want) { return $true }
            $reason = "SHA-256 mismatch (got $got, want $want)"
        } catch {
            $reason = "SHA-256 hashing error: $($_.Exception.Message)"
        }
    }
    $fallback = if ($Kind -eq 'handler') { 'compiling from source if Go is present, else Grade 0.1 materialised only' } elseif ($Kind -eq 'generator') { 'compiling bugworld-generator.go from source if Go is present, else generation records cannot be journalled and this install cannot proceed journal-first' } else { 'compiling from source if Go is present, else the Go bootstrap cannot start' }
    if ($Kind -eq 'handler' -and -not $Script:PrebuiltHandlerWarned) {
        $Script:PrebuiltHandlerWarned = $true
        Write-Warn "Prebuilt handler supplied by the wrapper could NOT be verified: $reason (path '$path'). It will NOT be used or run; falling back to $fallback."
    }
    if ($Kind -eq 'orchestrator' -and -not $Script:PrebuiltOrchestratorWarned) {
        $Script:PrebuiltOrchestratorWarned = $true
        Write-Warn "Prebuilt orchestrator supplied by the wrapper could NOT be verified: $reason (path '$path'). It will NOT be used or run; falling back to $fallback."
    }
    if ($Kind -eq 'generator' -and -not $Script:PrebuiltGeneratorWarned) {
        $Script:PrebuiltGeneratorWarned = $true
        Write-Warn "Prebuilt bugworld-generator supplied by the wrapper could NOT be verified: $reason (path '$path'). It will NOT be used or run; falling back to $fallback."
    }
    return $false
}
function Test-PrebuiltBinariesEarly {
    # RUN22.2: verify ALL prebuilts (handler, orchestrator and, since
    # RUN22.4, bugworld-generator) immediately at script start,
    # before scan/questions/materialisation, so a file removed or
    # quarantined after extraction is caught (and named) at once
    # rather than minutes later. Silent when none supplied.
    foreach ($kind in @('handler','orchestrator','generator')) {
        $spec = Get-PrebuiltSpec -Kind $kind
        if ([string]::IsNullOrWhiteSpace("$($spec.Path)") -and [string]::IsNullOrWhiteSpace("$($spec.Sha256)")) { continue }
        if (Test-PrebuiltBinary -Kind $kind) {
            Write-Ok "Prebuilt $kind supplied by the wrapper verified at start (SHA-256 checked): $($spec.Path)"
        }
    }
}
function Install-PrebuiltBinary {
    # Re-verify, copy beside the source, verify the copy in place.
    param([string]$Kind, [string]$DestPath)
    if (-not (Test-PrebuiltBinary -Kind $Kind)) { return $false }
    $spec = Get-PrebuiltSpec -Kind $Kind
    $srcPath = "$($spec.Path)".Trim()
    $want = "$($spec.Sha256)".Trim().ToLowerInvariant() -replace '\s', ''
    try {
        $destDir = Split-Path -Parent $DestPath
        if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
        $srcFull = [System.IO.Path]::GetFullPath($srcPath)
        $destFull = [System.IO.Path]::GetFullPath($DestPath)
        if ($srcFull -ine $destFull) {
            Copy-Item -LiteralPath $srcPath -Destination $DestPath -Force -ErrorAction Stop
        }
        $got = Get-Sha256Hex -Path $DestPath
        if ($got -ne $want) {
            Write-Warn "Verified prebuilt $Kind copy at $DestPath failed its SHA-256 check after copying; it will NOT be used."
            return $false
        }
    } catch {
        Write-Warn "Verified prebuilt $Kind could not be copied to $DestPath ($($_.Exception.Message)); falling back."
        return $false
    }
    Write-Ok "Verified prebuilt $Kind installed beside its source (SHA-256 checked, no Go toolchain needed): $DestPath"
    return $true
}

# ============================================================================
# RUN22.4 bugworld-generator: the generation helper (Love's journal-first
# ruling). Wrapper contract: BUGWORLD_PREBUILT_GENERATOR (extracted as
# bugworld-generator.bin) + BUGWORLD_PREBUILT_GENERATOR_SHA256, verified
# at script start above, and BUGWORLD_GENERATOR_SOURCE (the extracted
# bugworld-generator.go). The verified .bin is copied to a temp .exe
# before it is run (Windows runs .exe, not .bin; the copy is hash-checked
# again in place). Without a verified prebuilt, the source is compiled
# with Go when both are present; otherwise the generator is unavailable
# and callers say so plainly - an unverified binary is NEVER run.
# Subcommands used here (bugworld-generator.go header is the contract):
#   machine-scan init
#   journal-append <journal> <kind> <config-json-file>
#   http-health <url> [timeout-seconds]
# ============================================================================
$Script:GeneratorExe = ''
$Script:GeneratorResolved = $false
function Resolve-GeneratorExecutable {
    if ($Script:GeneratorResolved) { return $Script:GeneratorExe }
    $Script:GeneratorResolved = $true
    $tempExe = Join-Path ([System.IO.Path]::GetTempPath()) "bugworld-generator-$PID.exe"
    if (Test-PrebuiltBinary -Kind 'generator') {
        if (Install-PrebuiltBinary -Kind 'generator' -DestPath $tempExe) {
            $Script:GeneratorExe = $tempExe
            return $Script:GeneratorExe
        }
    }
    $sourcePath = "$env:BUGWORLD_GENERATOR_SOURCE".Trim()
    if ($Script:GoCmd -and -not [string]::IsNullOrWhiteSpace($sourcePath) -and (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
        Write-Info "Compiling bugworld-generator from source $sourcePath (GOPROXY=off; standard library only)..."
        $savedProxy = $env:GOPROXY; $env:GOPROXY = 'off'
        try {
            & $Script:GoCmd build -trimpath -o $tempExe $sourcePath | Out-Host
            if (($LASTEXITCODE -eq 0) -and (Test-Path -LiteralPath $tempExe)) {
                $Script:GeneratorExe = $tempExe
                Write-Ok "bugworld-generator compiled from source: $tempExe"
                return $Script:GeneratorExe
            }
        } catch { } finally { $env:GOPROXY = $savedProxy }
        Write-Warn 'bugworld-generator could not be compiled from source.'
    }
    Write-Warn 'No verified prebuilt bugworld-generator was supplied and it could not be compiled from source (needs Go plus BUGWORLD_GENERATOR_SOURCE). Use the BUGWORLD Setup wrapper build, which embeds it verified beside its source. Machine scan will be skipped (flagged) and journal-first generation records cannot be written.'
    return ''
}
function Invoke-JournalAppend {
    # Journal-first database seeding: append one versioned entry to
    # .bughub\runtime\bugworld-journal.json via the generator.
    # $Payload is any object ConvertTo-Json can serialise; it is
    # written to a one-shot temp JSON file (never a command-line
    # argument, so quoting/encoding cannot mangle paths) and deleted
    # after a successful append. Returns $true only on success.
    param([string]$JournalPath, [string]$Kind, $Payload)
    $generatorExe = Resolve-GeneratorExecutable
    if ([string]::IsNullOrWhiteSpace($generatorExe)) {
        Write-Warn "Journal entry '$Kind' could NOT be recorded: no verified bugworld-generator is available."
        return $false
    }
    $journalDir = Split-Path -Parent $JournalPath
    if (-not (Test-Path -LiteralPath $journalDir)) { New-Item -ItemType Directory -Path $journalDir -Force | Out-Null }
    $payloadPath = Join-Path $journalDir "journal-append-$Kind-$PID.json"
    try {
        $payloadJson = $Payload | ConvertTo-Json -Depth 8
        [System.IO.File]::WriteAllText($payloadPath, $payloadJson, (New-Object System.Text.UTF8Encoding($false)))
        & $generatorExe journal-append $JournalPath $Kind $payloadPath | Out-Host
        if ($LASTEXITCODE -ne 0) {
            Write-Warn "Journal entry '$Kind' could NOT be recorded in $JournalPath (bugworld-generator journal-append failed; one-shot payload kept for diagnosis: $payloadPath)."
            return $false
        }
    } catch {
        Write-Warn "Journal entry '$Kind' could NOT be recorded in $JournalPath ($($_.Exception.Message))."
        return $false
    }
    Remove-Item -LiteralPath $payloadPath -Force -ErrorAction SilentlyContinue
    return $true
}

function Confirm-TypedPhrase {
    # RUN16 fix (2026-12-21): one typed confirmation per run, asked by
    # the parent only (child tenancies never re-ask). A mis-type is
    # not fatal on the spot: re-prompt, up to 3 attempts total, then
    # return $false so the caller stops truthfully. Confirmation
    # always precedes materialisation/deletion, so "nothing has been
    # changed/deleted" stays true. Write-Host/Read-Host only, so the
    # return value is exactly one boolean.
    param([string]$Phrase)
    for ($attempt = 1; $attempt -le 3; $attempt++) {
        Write-Host "    $Phrase"
        $answer = (Read-Host 'Type the words to go ahead').Trim()
        if ($answer -eq $Phrase) { return $true }
        if ($attempt -lt 3) {
            Write-Host "Those words did not match. Nothing has been changed yet. Please type exactly (attempt $($attempt + 1) of 3):" -ForegroundColor Yellow
        }
    }
    return $false
}

# ============================================================================
# DEPENDENCY CHECK - runs FIRST, before anything else is done (bash: DESIGN 5).
# Nothing is installed for you. If something is missing, the script stops
# here and says, in plain words, which thing it is and how to get it.
# ============================================================================
function Test-Dependency {
    param([string]$Command, [string]$What, [string]$How)
    if (Get-Command $Command -ErrorAction SilentlyContinue) { return $true }
    Write-Host ''
    Write-Host "This installer needs $Command, and it is not installed on this computer." -ForegroundColor Red
    Write-Host "What it is: $What"
    Write-Host "How to get it: $How"
    Write-Host 'Nothing has been changed. Please install it, then run this installer again.'
    return $false
}

Test-PrebuiltBinariesEarly

# RUN22.4 (Love's journal-first ruling): NO Python gate and NO git
# check. Generation (machine scan, database seeding records, session
# state, record-pts, hierarchy) runs through the verified
# bugworld-generator and a JSON journal; bugbase.db is created at the
# combined Python+Node toolchain handover (or during this install by
# import-journal.js when Node is usable and the JavaScript
# Orchestrator is selected). git belongs to the toolchain stage too.
# server.py is materialised only; its py_compile validation moves to
# first Python arrival at that stage.
$Script:SimulateNoPython = ($env:BUGWORLD_SIMULATE_NO_PYTHON -eq '1')
$Script:PythonForActivation = $true
if ($Script:SimulateNoPython) {
    Write-Info 'BUGWORLD_SIMULATE_NO_PYTHON=1: no Python is needed for generation or activation in this build (Go handlers run the services; server.py materialised only), so the simulation changes nothing.'
}
# v2.3 Go handler activation (parity with .sh): IPO services run as
# compiled Go handlers; BUGWORLD_GO_BIN may name the go command.
# Without Go, handler.go is materialised, nodes stay Grade 0.1, and
# the install still succeeds. Python is NOT needed to run services.
$Script:GoCmd = $env:BUGWORLD_GO_BIN
if ([string]::IsNullOrWhiteSpace($Script:GoCmd)) {
    $goFound = Get-Command 'go' -ErrorAction SilentlyContinue
    if ($goFound) { $Script:GoCmd = $goFound.Source }
}
if ($Script:GoCmd) {
    Write-Ok "Go found ($($Script:GoCmd)): IPO services will start as Go handlers, not server.py."
} elseif (Test-PrebuiltBinary -Kind 'handler') {
    Write-Ok 'No Go toolchain found, and none is needed: the wrapper supplied a verified prebuilt handler.exe (SHA-256 checked), which will be copied beside go\handler.go. IPO services will start as Go handlers (Grade 0.2 when verified running), not server.py. Python is NOT needed to run the services.'
} else {
    Write-Warn 'No Go toolchain found and no verified prebuilt handler.exe supplied: go\handler.go will be materialised beside mcp\server.py but the IPO services cannot start yet (Grade 0.1 materialised only). Install Go from https://go.dev/dl/ and run the installer again, or use an installer build that ships a verified prebuilt handler.exe. Python is NOT needed to run the services.'
}
# ===========================================================================
# v2.4 ORCHESTRATOR HANDLER SELECTION (parity with the .sh).
# The canonical Orchestrator is JavaScript (.bughub\src\main.js, Node
# >= 22.5, node:sqlite bugbase.db) and is always materialised. The Go
# bootstrap (.bughub\go\orchestrator.go -> go\orchestrator.exe) stands
# in on the SAME SPAS year port when JavaScript cannot: node main.js
# starts only when Node >= 22.5 AND node:sqlite actually works, proven
# by opening an in-memory database - the version number alone is NOT
# sufficient. BUGWORLD_SIMULATE_NO_NODE=1 forces the Go selection for
# the Orchestrator. Generation needs no Node (bugworld-generator,
# journal-first): with no usable Node the Go bootstrap stands in,
# database records stand in .bughub\runtime\bugworld-journal.json,
# and bugbase.db is created at the Python+Node toolchain handover.
# With usable Node and the JavaScript selection, import-journal.js
# creates/imports bugbase.db from that journal during this install.
# ===========================================================================
$Script:SimulateNoNode = ($env:BUGWORLD_SIMULATE_NO_NODE -eq '1')
$Script:OrchestratorHandler = 'go-bootstrap'
$Script:OrchestratorHandlerReason = 'not probed yet'
function Test-NodeSqliteWorks {
    # Probe, do not assume: open an in-memory database, write, read back.
    if (-not (Get-Command 'node' -ErrorAction SilentlyContinue)) { return $false }
    try {
        & node -e "const { DatabaseSync } = require('node:sqlite'); const db = new DatabaseSync(':memory:'); db.exec('CREATE TABLE bugworld_probe (x INTEGER)'); db.prepare('INSERT INTO bugworld_probe VALUES (?)').run(1); const row = db.prepare('SELECT x FROM bugworld_probe').get(); db.close(); if (!row || row.x !== 1) { process.exit(1); }" 2>$null | Out-Null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}
function Resolve-OrchestratorHandler {
    if ($Script:SimulateNoNode) {
        $Script:OrchestratorHandler = 'go-bootstrap'
        $Script:OrchestratorHandlerReason = 'BUGWORLD_SIMULATE_NO_NODE=1 forces the Go bootstrap Orchestrator'
        Write-Warn 'BUGWORLD_SIMULATE_NO_NODE=1: simulating no Node. The Go bootstrap (go\orchestrator.exe; verified prebuilt binary if supplied, else compiled from source if Go is present) will start where node main.js would have started, on the same SPAS year port. Generation needs no Node: database records go to the journal (.bughub\runtime\bugworld-journal.json) and bugbase.db is created at the Python+Node toolchain handover.'
        return
    }
    if (-not (Get-Command 'node' -ErrorAction SilentlyContinue)) {
        $Script:OrchestratorHandler = 'go-bootstrap'
        $Script:OrchestratorHandlerReason = 'Node.js is not installed'
        if (Test-PrebuiltBinary -Kind 'orchestrator') {
            Write-Warn 'Node.js was not found, so the JavaScript Orchestrator cannot start; the Go bootstrap Orchestrator will stand in on the same SPAS year port, using the wrapper''s verified prebuilt orchestrator.exe (SHA-256 checked, copied beside go\orchestrator.go; no Go toolchain needed). Generation needs no Node (journal-first); install Node.js 22.5 or newer from https://nodejs.org/en/download later, with Python, at the toolchain stage to hand over to the canonical JavaScript Orchestrator and create bugbase.db from the journal.'
        } elseif ($Script:GoCmd) {
            Write-Warn 'Node.js was not found, so the JavaScript Orchestrator cannot start; the Go bootstrap Orchestrator (go\orchestrator.exe, compiled from go\orchestrator.go) will stand in on the same SPAS year port. Generation needs no Node (journal-first); install Node.js 22.5 or newer from https://nodejs.org/en/download later, with Python, at the toolchain stage to hand over to the canonical JavaScript Orchestrator and create bugbase.db from the journal.'
        } else {
            Write-Warn 'Node.js was not found, and neither a Go toolchain nor a verified prebuilt orchestrator.exe is available: the Go bootstrap Orchestrator source (go\orchestrator.go) will be materialised but cannot start yet. Install Node.js 22.5 or newer from https://nodejs.org/en/download or Go from https://go.dev/dl/, or use an installer build that ships a verified prebuilt orchestrator.exe, then run the installer again. Generation needs no Node or Python (journal-first, bugworld-generator).'
        }
        return
    }
    $nodeVersionRaw = ''
    $nodeVersion = $null
    try {
        $nodeVersionRaw = (& node --version | Select-Object -First 1).Trim().TrimStart('v')
        $nodeVersion = [Version](($nodeVersionRaw -split '-')[0])
    } catch { $nodeVersion = $null }
    if (($null -eq $nodeVersion) -or ($nodeVersion -lt [Version]'22.5')) {
        $Script:OrchestratorHandler = 'go-bootstrap'
        $Script:OrchestratorHandlerReason = "Node.js version '$nodeVersionRaw' is older than 22.5"
        Write-Warn "Your Node.js is version $nodeVersionRaw, older than 22.5, so node main.js will NOT start; the Go bootstrap Orchestrator (go\orchestrator.exe; verified prebuilt binary if supplied, else compiled from source if Go is present) will stand in on the same SPAS year port. Update Node.js from https://nodejs.org/en/download, then run this installer again to hand over to the JavaScript Orchestrator."
        return
    }
    if (-not (Test-NodeSqliteWorks)) {
        $Script:OrchestratorHandler = 'go-bootstrap'
        $Script:OrchestratorHandlerReason = 'node:sqlite probe failed (in-memory database would not open)'
        Write-Warn 'Your Node.js reports version 22.5 or newer, but its built-in database piece (node:sqlite) does not actually work - the in-memory probe failed - so node main.js will NOT start; the Go bootstrap Orchestrator (go\orchestrator.exe; verified prebuilt binary if supplied, else compiled from source if Go is present) will stand in on the same SPAS year port. Reinstall Node.js 22.5 or newer from https://nodejs.org/en/download, then run this installer again to hand over.'
        return
    }
    $Script:OrchestratorHandler = 'js'
    $Script:OrchestratorHandlerReason = "Node.js $nodeVersionRaw with working node:sqlite (in-memory probe passed)"
    Write-Ok "Node.js $nodeVersionRaw found and node:sqlite works (in-memory probe passed): the canonical JavaScript Orchestrator (node main.js) will start."
}
Resolve-OrchestratorHandler
if ($Script:OrchestratorHandler -eq 'js') {
    if (-not (Test-Dependency 'npm' 'npm - the tool that installs the control service''s extra pieces. It normally comes with Node.js.' 'Install Node.js (see above) - npm comes with it.')) { throw 'npm is missing.' }
} else {
    Write-Info "Orchestrator handler selected: go-bootstrap ($($Script:OrchestratorHandlerReason)). npm install and the node main.js test run will be skipped; the Go bootstrap starts where node main.js would have started."
}
function ConvertTo-NormalizedBugHubRoot {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return '' }
    try { $full = [System.IO.Path]::GetFullPath($Path.Trim()) } catch { $full = $Path.Trim() }
    $full = $full.TrimEnd('\')
    if ($full -match '^[A-Za-z]:$') { $full += '\' }
    return $full
}
function Get-OrchestratorJournalState {
    # 'none' | 'own' | 'foreign' | 'unprovable'. A journal that does not
    # provably name THIS .bughub root is never treated as our own.
    param([string]$BugHubRoot)
    $journalPath = Join-Path $BugHubRoot 'runtime\orchestrator-journal.json'
    if (-not (Test-Path -LiteralPath $journalPath)) { return 'none' }
    try {
        $journal = Get-Content -LiteralPath $journalPath -Raw -ErrorAction Stop | ConvertFrom-Json
    } catch {
        Write-Warn "The Orchestrator journal $journalPath is damaged and cannot be read. It will NOT be imported or deleted; ask for help before touching it."
        return 'unprovable'
    }
    $journalRoot = "$($journal.bughub_root)"
    if ([string]::IsNullOrWhiteSpace($journalRoot)) {
        Write-Warn "The Orchestrator journal $journalPath does not name its .bughub root, so it is not provably this pair's journal. It will NOT be imported or deleted."
        return 'unprovable'
    }
    if ((ConvertTo-NormalizedBugHubRoot $journalRoot) -ine (ConvertTo-NormalizedBugHubRoot $BugHubRoot)) {
        Write-Warn "The Orchestrator journal $journalPath belongs to a different Bug World root ($journalRoot), not this one ($BugHubRoot). It will NOT be imported or deleted."
        return 'foreign'
    }
    return 'own'
}
function Invoke-OrchestratorJournalImport {
    # JavaScript selection only: hand this pair's journals over into
    # bugbase.db via runtime\import-journal.js, which CREATES the
    # database from the journal when it does not exist yet
    # (journal-first, RUN22.4). Two journals: the Go-bootstrap
    # Orchestrator journal (runtime\orchestrator-journal.json) and
    # the generation journal (runtime\bugworld-journal.json, written
    # by bugworld-generator journal-append). A foreign Orchestrator
    # journal is left exactly where it is and never imported; an
    # unprovable one stops the JavaScript start (fail closed). The
    # importer itself validates the generation journal's version and
    # identity and refuses a foreign/damaged one. Idempotent: safe to
    # run before the JavaScript start and again at completion, so
    # record-pts/grade0 entries appended after the start also land.
    param([string]$BugHubRoot)
    $state = Get-OrchestratorJournalState -BugHubRoot $BugHubRoot
    if ($state -eq 'unprovable') { return $false }
    $generationJournal = Join-Path $BugHubRoot 'runtime\bugworld-journal.json'
    $hasGenerationJournal = Test-Path -LiteralPath $generationJournal -PathType Leaf
    if (($state -eq 'none' -or $state -eq 'foreign') -and -not $hasGenerationJournal) { return $true }
    $importerPath = Join-Path $BugHubRoot 'runtime\import-journal.js'
    if (-not (Test-Path -LiteralPath $importerPath)) {
        Write-Warn "This pair has journal records to import but the importer $importerPath is missing. Choose Repair to materialise it; the JavaScript Orchestrator will not start over unimported journals."
        return $false
    }
    Write-Info "Importing this pair's journals into bugbase.db (creating it from the journal if needed): node $importerPath --bughub-root $BugHubRoot"
    & node $importerPath --bughub-root $BugHubRoot | Out-Host
    if ($LASTEXITCODE -ne 0) {
        Write-Warn 'The journal import failed (see above). The journals are left in place; nothing was imported from them on this attempt.'
        return $false
    }
    Write-Ok 'Journals imported into bugbase.db (idempotent).'
    return $true
}
function Build-OrchestratorGoBootstrap {
    # RUN22.2 priority: existing binary in place (unless
    # OverwriteGenerated) > verified prebuilt (copied beside the
    # source) > compile go\orchestrator.go from source to
    # go\orchestrator.exe, GOPROXY=off (standard library only,
    # nothing to fetch; source beside src\ for the user to inspect
    # and rebuild) > materialise-only. On OverwriteGenerated a
    # verified prebuilt replaces the binary in place.
    param([string]$BugHubRoot)
    $goRoot = Join-Path $BugHubRoot 'go'
    $sourcePath = Join-Path $goRoot 'orchestrator.go'
    $binPath = Join-Path $goRoot 'orchestrator.exe'
    if ((Test-Path -LiteralPath $binPath) -and -not $Script:OverwriteGenerated) {
        Write-Ok "Go bootstrap Orchestrator binary already present: $binPath"
        return $true
    }
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        Write-Warn "Cannot build the Go bootstrap Orchestrator: $sourcePath is missing. Choose Repair to materialise it."
        return (Test-Path -LiteralPath $binPath)
    }
    if (Install-PrebuiltBinary -Kind 'orchestrator' -DestPath $binPath) {
        return $true
    }
    if (-not $Script:GoCmd) {
        Write-Warn "No Go toolchain found and no verified prebuilt orchestrator.exe supplied: $sourcePath is materialised for inspection but not compiled to orchestrator.exe. Install Go from https://go.dev/dl/ and run the installer again, or use an installer build that ships a verified prebuilt orchestrator.exe."
        return (Test-Path -LiteralPath $binPath)
    }
    Write-Info 'Compiling the Go bootstrap Orchestrator from source (first compile can take a few minutes; no output while it works)...'
    $goCache = Join-Path $BugHubRoot 'runtime\go-cache'
    if (-not (Test-Path -LiteralPath $goCache)) { New-Item -ItemType Directory -Path $goCache -Force | Out-Null }
    $savedCache = $env:GOCACHE; $savedProxy = $env:GOPROXY
    $env:GOCACHE = $goCache; $env:GOPROXY = 'off'
    $buildOk = $false
    try {
        Push-Location $goRoot
        try {
            & $Script:GoCmd build -trimpath -o $binPath orchestrator.go | Out-Host
            $buildOk = ($LASTEXITCODE -eq 0)
        } finally { Pop-Location }
    } finally {
        $env:GOCACHE = $savedCache; $env:GOPROXY = $savedProxy
    }
    if ($buildOk -and (Test-Path -LiteralPath $binPath)) {
        Write-Ok "Go bootstrap Orchestrator compiled from source (GOPROXY=off): $binPath"
        return $true
    }
    if (Test-Path -LiteralPath $binPath) {
        Write-Warn "The Go bootstrap Orchestrator could not be recompiled from $sourcePath (it may be running and locked); the existing $binPath remains and will be used."
        return $true
    }
    Write-Warn "The Go bootstrap Orchestrator could not be compiled from $sourcePath and no orchestrator.exe exists."
    return $false
}
function Build-GeneratorBinary {
    # RUN22.4: install bugworld-generator.exe beside its source in
    # .bughub\go\ (source copied from BUGWORLD_GENERATOR_SOURCE, the
    # wrapper-extracted bugworld-generator.go), same priority as the
    # handler/orchestrator: existing binary in place (unless
    # OverwriteGenerated) > verified prebuilt > compile from source
    # if Go present > materialise-only (source beside where the
    # binary will go, flagged). The temp copy Resolve-Generator-
    # Executable runs during generation is separate; this installed
    # pair is what the toolchain stage and delete can inspect/use.
    param([string]$BugHubRoot)
    $goRoot = Join-Path $BugHubRoot 'go'
    $sourcePath = Join-Path $goRoot 'bugworld-generator.go'
    $binPath = Join-Path $goRoot 'bugworld-generator.exe'
    if (-not (Test-Path -LiteralPath $goRoot)) { New-Item -ItemType Directory -Path $goRoot -Force | Out-Null }
    $suppliedSource = "$env:BUGWORLD_GENERATOR_SOURCE".Trim()
    if (-not [string]::IsNullOrWhiteSpace($suppliedSource) -and (Test-Path -LiteralPath $suppliedSource -PathType Leaf)) {
        if ((-not (Test-Path -LiteralPath $sourcePath)) -or $Script:OverwriteGenerated) {
            try {
                Copy-Item -LiteralPath $suppliedSource -Destination $sourcePath -Force -ErrorAction Stop
                Write-Ok "bugworld-generator source installed beside its binary: $sourcePath"
            } catch {
                Write-Warn "bugworld-generator.go could not be copied to $sourcePath ($($_.Exception.Message)); flagged."
            }
        }
    } elseif (-not (Test-Path -LiteralPath $sourcePath)) {
        Write-Warn 'No bugworld-generator.go source was supplied (BUGWORLD_GENERATOR_SOURCE empty/missing), so the source cannot be installed beside the binary; flagged. The BUGWORLD Setup wrapper embeds it.'
    }
    if ((Test-Path -LiteralPath $binPath) -and -not $Script:OverwriteGenerated) {
        Write-Ok "bugworld-generator binary already present: $binPath"
        return $true
    }
    if (Install-PrebuiltBinary -Kind 'generator' -DestPath $binPath) {
        return $true
    }
    if (-not $Script:GoCmd) {
        Write-Warn "No Go toolchain found and no verified prebuilt bugworld-generator.exe supplied: $sourcePath is materialised for inspection but not compiled to bugworld-generator.exe. Install Go from https://go.dev/dl/ and run the installer again, or use an installer build that ships a verified prebuilt bugworld-generator.exe."
        return (Test-Path -LiteralPath $binPath)
    }
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        Write-Warn "Cannot compile bugworld-generator: $sourcePath is missing."
        return (Test-Path -LiteralPath $binPath)
    }
    Write-Info 'Compiling bugworld-generator from source (GOPROXY=off)...'
    $goCache = Join-Path $BugHubRoot 'runtime\go-cache'
    if (-not (Test-Path -LiteralPath $goCache)) { New-Item -ItemType Directory -Path $goCache -Force | Out-Null }
    $savedCache = $env:GOCACHE; $savedProxy = $env:GOPROXY
    $env:GOCACHE = $goCache; $env:GOPROXY = 'off'
    $buildOk = $false
    try {
        Push-Location $goRoot
        try {
            & $Script:GoCmd build -trimpath -o $binPath bugworld-generator.go | Out-Host
            $buildOk = ($LASTEXITCODE -eq 0)
        } finally { Pop-Location }
    } finally {
        $env:GOCACHE = $savedCache; $env:GOPROXY = $savedProxy
    }
    if ($buildOk -and (Test-Path -LiteralPath $binPath)) {
        Write-Ok "bugworld-generator compiled from source (GOPROXY=off): $binPath"
        return $true
    }
    Write-Warn "bugworld-generator could not be compiled from $sourcePath."
    return (Test-Path -LiteralPath $binPath)
}
function Start-OrchestratorProcess {
    # The one Orchestrator start, used wherever node main.js would have
    # started: handler 'js' runs node main.js (after importing this
    # pair's own journal), handler 'go-bootstrap' runs
    # go\orchestrator.exe --bughub-root <root>. Same SPAS year port,
    # same runtime\orchestrator.pid, same logs\orchestrator.log (errors
    # to orchestrator-error.log, the RUN 3 Start-Process rule).
    param([string]$BugHubRoot, [string]$LogsRoot, [string]$RuntimeRoot)
    New-Item -ItemType Directory -Force -Path $LogsRoot | Out-Null
    New-Item -ItemType Directory -Force -Path $RuntimeRoot | Out-Null
    $pidFile = Join-Path $RuntimeRoot 'orchestrator.pid'
    $logPath = Join-Path $LogsRoot 'orchestrator.log'
    $errorLogPath = Join-Path $LogsRoot 'orchestrator-error.log'
    $savedRoot = $env:BUGHUB_ROOT
    $env:BUGHUB_ROOT = $BugHubRoot
    $proc = $null
    try {
        if ($Script:OrchestratorHandler -eq 'js') {
            $mainJs = Join-Path $BugHubRoot 'src\main.js'
            if (-not (Test-Path -LiteralPath $mainJs)) {
                Write-Warn "Cannot start the JavaScript Orchestrator: $mainJs is missing. Choose Repair to create missing files."
                return $null
            }
            if (-not (Invoke-OrchestratorJournalImport -BugHubRoot $BugHubRoot)) {
                Write-Warn 'The JavaScript Orchestrator was NOT started, so no journal state is lost or mistaken for this pair''s own.'
                return $null
            }
            # RUN22.2 pid fix (RUN21: recorded pid was a launcher/shim,
            # listening pid differed): resolve node to its real
            # executable and start node.exe directly, never a
            # .cmd/.bat shim, so $proc.Id is the listening process.
            # Update-PidFileFromListener still reconciles after
            # health as a belt-and-braces check.
            $nodeExe = 'node'
            # RUN22.2: a Volta (or similar) node.exe shim spawns the
            # real node as a child, so the recorded pid was the shim
            # and the pid file needed correction. Ask node for its
            # own process.execPath and start that directly.
            try {
                $realNode = (& node -p 'process.execPath' 2>$null | Select-Object -First 1)
                if ($realNode -and (Test-Path -LiteralPath "$realNode".Trim() -PathType Leaf)) { $nodeExe = "$realNode".Trim() }
            } catch { }
            $nodeCommand = if ($nodeExe -eq 'node') { Get-Command 'node' -ErrorAction SilentlyContinue } else { $null }
            if ($nodeCommand -and $nodeCommand.Source) {
                $nodeExe = $nodeCommand.Source
                if ($nodeExe -match '\.(cmd|bat)$') {
                    $siblingExe = Join-Path (Split-Path -Parent $nodeExe) 'node.exe'
                    if (Test-Path -LiteralPath $siblingExe) { $nodeExe = $siblingExe }
                }
            }
            Write-Info "Starting the Orchestrator (handler=js): $nodeExe main.js in $(Join-Path $BugHubRoot 'src')"
            $proc = Start-Process -FilePath $nodeExe -ArgumentList 'main.js' -WorkingDirectory (Join-Path $BugHubRoot 'src') -RedirectStandardOutput $logPath -RedirectStandardError $errorLogPath -WindowStyle Hidden -PassThru
        } else {
            if (-not (Build-OrchestratorGoBootstrap -BugHubRoot $BugHubRoot)) {
                Write-Warn "Cannot start the Go bootstrap Orchestrator for $BugHubRoot : no go\orchestrator.exe could be built or found (handler selected because $($Script:OrchestratorHandlerReason)). Install Go from https://go.dev/dl/ or Node.js 22.5 or newer, then run the installer again."
                return $null
            }
            $binPath = Join-Path $BugHubRoot 'go\orchestrator.exe'
            Write-Info "Starting the Orchestrator (handler=go-bootstrap): $binPath --bughub-root $BugHubRoot"
            $proc = Start-Process -FilePath $binPath -ArgumentList @('--bughub-root', "`"$BugHubRoot`"") -WorkingDirectory (Join-Path $BugHubRoot 'go') -RedirectStandardOutput $logPath -RedirectStandardError $errorLogPath -WindowStyle Hidden -PassThru
        }
    } finally { $env:BUGHUB_ROOT = $savedRoot }
    [System.IO.File]::WriteAllText($pidFile, "$($proc.Id)", (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "Orchestrator started (handler=$($Script:OrchestratorHandler), pid $($proc.Id)); pid file $pidFile; log $logPath; errors $errorLogPath"
    return $proc
}

# ============================================================================
# Usage
# ============================================================================
function Show-Usage {
    Write-Host 'Usage: initialize_ipo_regime.v2.5-draft5.ps1'
    Write-Host '       [-Root [-RootParent <folder>] |'
    Write-Host '        -NonRoot [-Location <folder>] [-ProjectName <name>] [-Instances <2-10>]]'
    Write-Host '       [-Environment <name>] [-UserName <display name>]'
    Write-Host '       [-ProtocolVersion <version>] [-NowUtc <ISO instant>]'
    Write-Host ''
    Write-Host 'v2.5-draft5 RUN22.4 (pre-foundation, not locked; RUN22.2 v2.5-draft3 proven on Windows BUGBASE-PC1 2026-12-28, this purge-hardened build awaits its RUN22.4 test).'
    Write-Host "Scenario one: root pair (default $($Script:DefaultDbugRoot) + $($Script:DefaultBugHubRoot)), Orchestrator"
    Write-Host 'on the year port (2026), unelevated UBI canonical 2005.'
    Write-Host 'Scenario two: bugworld_project_0 (renameable) at a chosen location,'
    Write-Host 'flat bugworld_project_1..9 siblings inside it, 2-10 instances (minimum two embedded;'
    Write-Host 'outer renameable, inner exactly bugworld_project_1), 5000-series ports.'
    Write-Host 'Whole-machine scan runs before install (-MachineScan reports only;'
    Write-Host '-ScanRoot is a test hook).'
    Write-Host 'Questions (Enter = default): root asks 4, chosen location asks 7.'
    Write-Host 'At the fork, press Enter for scenario two (chosen location, recommended), or type ROOT for scenario one at the root. No other word is accepted.'
    Write-Host 'Grade 0 (pre-foundation, unelevated = not admin_role): UBI/UCI Grade 0 registered, 0.1 materialised, 0.2 verified running; Grades 1/2/3 admin_role only; services not graded.'
    Write-Host 'No Python, Node or git is needed to initialize (RUN22.4 journal-first): the verified bugworld-generator records database seeding in .bughub\runtime\bugworld-journal.json and bugbase.db is created at the Python+Node toolchain handover (or during this install by import-journal.js when Node is usable and the JavaScript Orchestrator is selected). server.py py_compile validation moves to that toolchain stage.'
    Write-Host 'Orchestrator: node main.js only when Node >= 22.5 AND node:sqlite actually works (in-memory probe); otherwise the Go bootstrap go\orchestrator.exe starts on the same SPAS year port.'
    Write-Host 'BUGWORLD_SIMULATE_NO_NODE=1 forces the Go bootstrap Orchestrator; generation needs no Node, database records stand in the journal until the toolchain handover.'
    Write-Host 'Core three (Orchestrator, unelevated UBI, unelevated UCI) auto-start by default yes.'
    Write-Host 'Hierarchy: root .bughub is the dominant number one boss; otherwise'
    Write-Host 'the top project folder Orchestrator is dominant, subsidiaries defer up.'
    Write-Host 'You must type INITIALIZE IPO REGIME.'
}

# -Help is handled here, after the dependency checks, exactly as the
# bash --help is handled after its dependency checks.
if ($Help) {
    Show-Usage
    return
}

# ============================================================================
# GUID generation - port of New-Fsc62Identifier (install_new_bugworld.ps1)
# and the bash new_fsc62_identifier. 16 crypto-random bytes (128-bit
# entropy), read as an unsigned little-endian integer (a zero byte is
# appended to force unsigned), converted to base 63 by repeated division:
# 22 digits, each digit indexing the FSC62+ alphabet [a-z, 0-9, A-Z, -].
# Exactly 22 digits are always emitted, even once the value reaches zero
# (digit 'a'). This method has NO uppercase guarantee and generation
# applies NO character-mix filter and NO regeneration (the old filter
# rested on the withdrawn invented openid rule; filtering would
# silently condition the GUID distribution). GUID_BA is classified
# after generation instead (OPEN-V22-5, see Get-NodeTypeForGuidBA).
# ============================================================================
function New-Fsc62Identifier {
    $alphabet = $Script:Fsc62Plus
    $bytes = New-Object byte[] 16
    # PS 5.1 / .NET Framework compatible (the static RNG fill method
    # is .NET Core only and failed PC1 RUN2 with MethodNotFound).
    $rng = [System.Security.Cryptography.RNGCryptoServiceProvider]::new()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    # Append a zero byte so the little-endian BigInteger is non-negative.
    $unsigned = $bytes + [byte]0
    # .NET Framework: System.Numerics must be loaded explicitly.
    try { Add-Type -AssemblyName System.Numerics -ErrorAction Stop } catch { }
    $value = [System.Numerics.BigInteger]::new($unsigned)
    $chars = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt 22; $i++) {
        $remainder = [System.Numerics.BigInteger]::Zero
        $value = [System.Numerics.BigInteger]::DivRem($value, 63, [ref]$remainder)
        [void]$chars.Append($alphabet[[int]$remainder])
    }
    return $chars.ToString()
}

function Test-Fsc62Identifier {
    param([string]$Identity, [int]$Length = 22)
    if ($Identity.Length -ne $Length) { return $false }
    if ($Identity -cmatch '[^a-zA-Z0-9-]') { return $false }
    return $true
}

# Get-NodeTypeForGuid: NEVER-BLOCK classification (OPEN-V22-5 closed by
# Dbug ruling 2026-12-19). Deterministic, identical to the .sh: uppercase
# present => superid; all digits => id; lowercase/dash with a digit =>
# openid; lowercase/dash only => alias. (agent = PARAM/admin-side type.)
# Always returns a type; classification never stops install.
function Get-NodeTypeForGuid {
    param([string]$BaseName)
    if ($BaseName -cmatch '[ABCDEFGHIJKLMNOPQRSTUVWXYZ]') { return 'superid' }
    if ($BaseName -cmatch '^[0123456789]+$') { return 'id' }
    if ($BaseName -cmatch '[0123456789]') { return 'openid' }
    return 'alias'
}
function Get-NodeTypeForGuidBA {
    param([string]$GuidBA)
    return Get-NodeTypeForGuid $GuidBA
}

# Tenancy GUIDs are minted ONLY for a tenancy run (scenario one, a
# child tenancy, or a standalone pair), never by the scenario-two
# parent: the parent used to mint a throwaway pair its children never
# used (Dbug forensic ruling 2026-12-21). Parent mode is only known
# after Resolve-Fork / Invoke-ProjectParent, so generation lives in
# Initialize-TenancyGuids, called once the parent path has returned;
# until then the GUID variables hold safe empty defaults and nothing
# in the parent path reads them.
$GuidA = ''
$GuidB = ''
$GuidC = ''
$GuidBA = ''
$GuidCA = ''
$UbiNodeType = ''
$UciNodeType = ''
$InstanceId = ''
function Initialize-TenancyGuids {
    $script:GuidA = New-Fsc62Identifier
    $script:GuidB = New-Fsc62Identifier
    $script:GuidC = New-Fsc62Identifier
    if (-not (Test-Fsc62Identifier $script:GuidA 22)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }
    if (-not (Test-Fsc62Identifier $script:GuidB 22)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }
    if (-not (Test-Fsc62Identifier $script:GuidC 22)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }

    $script:GuidBA = $script:GuidB.Substring(0, 11)
    $script:GuidCA = $script:GuidC.Substring(0, 11)
    if (-not (Test-Fsc62Identifier $script:GuidBA 11)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }
    if (-not (Test-Fsc62Identifier $script:GuidCA 11)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }

    # Classify BOTH unelevated nodes (Grade 0, Dbug 2026-12-19): UBI
    # from GUID_BA, UCI from GUID_CA, same never-block rules.
    # Unelevated = NOT admin_role; Grades 1/2/3 admin_role only.
    $script:UbiNodeType = Get-NodeTypeForGuid $script:GuidBA
    $script:UciNodeType = Get-NodeTypeForGuid $script:GuidCA
    Write-Info "Unelevated node types (never-block classification): UBI GUID_BA $script:GuidBA => $script:UbiNodeType; UCI GUID_CA $script:GuidCA => $script:UciNodeType. Both start at Grade 0 (registered) in the client bugbase."

    # Instance UUID for the machine database: the PRIMARY instance
    # row this installer records (for the 5005 bootstrap lease) and
    # the node_pts row (for the materialized PTS). Generated fresh on
    # every tenancy run; it is a plain UUID, not a GUID, and it is
    # not secret.
    $script:InstanceId = [System.Guid]::NewGuid().ToString()
}


# ============================================================================
# v2.2 FORK MACHINERY (port of draft2 .sh resolve_bugworld_year,
# dbpa_resolve, validate_install_roots, resolve_fork)
# ============================================================================
$Script:DefaultDbugRoot = "$env:SystemDrive\dbug"
$Script:DefaultBugHubRoot = "$env:SystemDrive\.bughub"
$Script:DbugRootGiven = $Script:BoundParameters.ContainsKey('DbugRoot')
$Script:BugHubRootGiven = $Script:BoundParameters.ContainsKey('BugHubRoot')

# Year transitions into 2027-2049 (Love ruling 2026-12-27): Chinese
# New Year new-moon instants, UTC Z, cached, microseconds six digits
# rounded to nearest millisecond (ending 000). Skyfield/JPL DE440s,
# geocentric apparent ecliptic longitude Moon=Sun; Beijing (UTC+8)
# date selects the CNY moon. 2027 canonical .253000 unchanged.
# Future Delta T is a model prediction: cached values are canonical
# by ruling, not a claim Earth rotation is predictable to 1 ms.
$Script:TransitionTable = @(
    @{ Year = 2027; Instant = '2027-02-06T15:56:07.253000Z' },
    @{ Year = 2028; Instant = '2028-01-26T15:12:31.045000Z' },
    @{ Year = 2029; Instant = '2029-02-13T10:31:31.676000Z' },
    @{ Year = 2030; Instant = '2030-02-02T16:07:31.715000Z' },
    @{ Year = 2031; Instant = '2031-01-23T04:31:01.022000Z' },
    @{ Year = 2032; Instant = '2032-02-11T06:24:16.961000Z' },
    @{ Year = 2033; Instant = '2033-01-30T21:59:53.627000Z' },
    @{ Year = 2034; Instant = '2034-02-18T23:10:17.101000Z' },
    @{ Year = 2035; Instant = '2035-02-08T08:22:10.336000Z' },
    @{ Year = 2036; Instant = '2036-01-28T10:17:14.046000Z' },
    @{ Year = 2037; Instant = '2037-02-15T04:54:07.542000Z' },
    @{ Year = 2038; Instant = '2038-02-04T05:52:13.618000Z' },
    @{ Year = 2039; Instant = '2039-01-24T13:36:09.847000Z' },
    @{ Year = 2040; Instant = '2040-02-12T14:24:29.635000Z' },
    @{ Year = 2041; Instant = '2041-02-01T05:42:57.800000Z' },
    @{ Year = 2042; Instant = '2042-01-21T20:42:09.382000Z' },
    @{ Year = 2043; Instant = '2043-02-09T21:07:47.320000Z' },
    @{ Year = 2044; Instant = '2044-01-30T04:04:35.382000Z' },
    @{ Year = 2045; Instant = '2045-02-16T23:51:13.407000Z' },
    @{ Year = 2046; Instant = '2046-02-05T23:09:48.109000Z' },
    @{ Year = 2047; Instant = '2047-01-26T01:43:52.012000Z' },
    @{ Year = 2048; Instant = '2048-02-14T00:31:36.946000Z' },
    @{ Year = 2049; Instant = '2049-02-02T13:15:56.345000Z' }
)

function Resolve-BugworldYear {
    $now = $NowUtc
    if ([string]::IsNullOrWhiteSpace($now)) {
        $now = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.ffffffZ')
    }
    $Script:BugworldYear = 2026
    $Script:TransitionInstant = ''
    $Script:NextTransition = ''
    foreach ($row in $Script:TransitionTable) {
        if (-not ($now -lt $row.Instant)) {
            $Script:BugworldYear = $row.Year
            $Script:TransitionInstant = $row.Instant
        } elseif ([string]::IsNullOrEmpty($Script:NextTransition)) {
            $Script:NextTransition = $row.Instant
        }
    }
    $Script:OrchYearEnding = $Script:BugworldYear - 2000
    $Script:ProtocolVersionDefault = "$($Script:BugworldYear)"
    if (-not $Script:ProtocolVersionGiven) { $script:ProtocolVersion = "$($Script:BugworldYear)" }
    $next = if ($Script:NextTransition) { $Script:NextTransition } else { 'beyond table' }
    Write-Info "Bugworld iteration check: now (UTC) $now; this is Bugworld $($Script:BugworldYear) (Orchestrator ending $($Script:OrchYearEnding)); next transition $next."
}

function Test-PortFree {
    param([int]$Port)
    $listener = $null
    try {
        $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
        $listener.Start()
        return $true
    } catch {
        return $false
    } finally {
        if ($null -ne $listener) { try { $listener.Stop() } catch { } }
    }
}

function Resolve-DbpaPort {
    param([int]$Port, [string]$Label)
    $resolved = $Port
    while (-not (Test-PortFree -Port $resolved)) {
        if ($resolved -gt 55535) {
            Write-Fatal "DBPA: no free port for $Label at or above $Port within the TCP range. Nothing has been changed."
        }
        Write-Warn "DBPA: port $resolved ($Label) is occupied; bumping by 10000 to $($resolved + 10000)."
        $resolved += 10000
    }
    return $resolved
}

function Test-IsUnderOrEqual {
    param([string]$Path, [string]$Folder)
    $p = $Path.TrimEnd('\')
    $f = $Folder.TrimEnd('\')
    if ($p -ieq $f) { return $true }
    return $p -ilike "$f\*"
}

function Test-InstallRoot {
    param([string]$Dbug, [string]$BugHub)
    if ([string]::IsNullOrWhiteSpace($Dbug) -or [string]::IsNullOrWhiteSpace($BugHub)) {
        Write-Fatal 'A folder path is empty, so nothing will be made.'
    }
    if (-not [System.IO.Path]::IsPathRooted($Dbug)) {
        Write-Fatal "The tenancy folder '$Dbug' is not a full path starting with a drive letter. Nothing has been changed."
    }
    if (-not [System.IO.Path]::IsPathRooted($BugHub)) {
        Write-Fatal "The control folder '$BugHub' is not a full path starting with a drive letter. Nothing has been changed."
    }
    if ((Split-Path -Leaf $Dbug) -ne 'dbug') {
        Write-Fatal "The tenancy folder must be named 'dbug' (you gave '$Dbug'). Nothing has been changed."
    }
    if ((Split-Path -Leaf $BugHub) -ne '.bughub') {
        Write-Fatal "The control folder must be named '.bughub' (you gave '$BugHub'). Nothing has been changed."
    }
    $parent = Split-Path -Parent $Dbug
    if ($parent -ne (Split-Path -Parent $BugHub)) {
        Write-Fatal 'The two folders must sit side by side in the same folder. Nothing has been changed.'
    }
    if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
        Write-Fatal "The folder '$parent' does not exist. Nothing has been changed."
    }
    foreach ($guard in @($env:SystemRoot, $env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) {
        if (Test-IsUnderOrEqual -Path $parent -Folder $guard) {
            Write-Fatal "The pair cannot live under '$guard'. Please choose another folder. Nothing has been changed."
        }
    }
    if ((Test-IsUnderOrEqual -Path $Dbug -Folder $Script:DefaultDbugRoot) -and ($Dbug -ine $Script:DefaultDbugRoot)) {
        Write-Fatal "The tenancy folder '$Dbug' sits inside the root pair's folder $($Script:DefaultDbugRoot). Nothing has been changed."
    }
    if ((Test-IsUnderOrEqual -Path $BugHub -Folder $Script:DefaultBugHubRoot) -and ($BugHub -ine $Script:DefaultBugHubRoot)) {
        Write-Fatal "The control folder '$BugHub' sits inside the root pair's folder $($Script:DefaultBugHubRoot). Nothing has been changed."
    }
}

# ---------------------------------------------------------------------------
# HIERARCHY (Dbug 2026-12-16): central hub manages bindings; root
# .bughub is top/most senior dominant ("number one boss"); otherwise
# the bugworld_project_0 / renamed-top Orchestrator is dominant and
# flat sibling subsidiaries defer directly to the top folder; the dominant leases and
# releases. A renamed top folder is recognised by looking UP (root
# .bughub, or an ancestor pair) and DOWN (bugworld_project_1..9 flat inside it), not by name. DESIGN DECISION - NOT CONFIRMED: declaring
# this seniority at install time in config (leases in bugbase.db) is
# a Muse proposal awaiting Dbug's ruling; no deferral protocol is
# invented here beyond recording who defers to whom.
# ---------------------------------------------------------------------------
function Get-AncestorBugHub {
    param([string]$PairParent, [string]$OwnBugHub)
    $cursor = Split-Path -Parent $PairParent
    while (-not [string]::IsNullOrWhiteSpace($cursor)) {
        $candidate = Join-Path $cursor '.bughub'
        if (($candidate -ine $OwnBugHub) -and (Test-Path -LiteralPath $candidate -PathType Container)) {
            return $candidate
        }
        $next = Split-Path -Parent $cursor
        if ([string]::IsNullOrWhiteSpace($next) -or ($next -ieq $cursor)) { break }
        $cursor = $next
    }
    return ''
}

function Resolve-Hierarchy {
    $pairParent = Split-Path -Parent $script:BugHubRoot
    $lookDown = (Test-Path -LiteralPath (Join-Path $pairParent 'bugworld_project_1\.bughub') -PathType Container)
    $Script:SubsidiariesExpected = ($SubsidiariesExpected -or $lookDown)
    if ($PairIndex -gt 0) { $Script:ServiceBasePort = 5000 + ($PairIndex - 1) * 100 }
    elseif ($script:BugHubRoot -ieq $Script:DefaultBugHubRoot) { $Script:ServiceBasePort = 2000 }
    else { $Script:ServiceBasePort = 5000 }
    if (-not [string]::IsNullOrWhiteSpace($HierarchyRole)) {
        # Parent (scenario two) already resolved the chain.
        $Script:HierarchyRole = $HierarchyRole
        $Script:SeniorityRank = $SeniorityRank
        $Script:DefersTo = $DefersTo
        $Script:DominantBugHub = $DominantBugHub
        return
    }
    if (($Script:ForkMode -eq 'root') -or ($script:BugHubRoot -ieq $Script:DefaultBugHubRoot)) {
        # Scenario one: the root .bughub is the number one boss.
        $Script:HierarchyRole = 'dominant'
        $Script:SeniorityRank = 0
        $Script:DefersTo = ''
        $Script:DominantBugHub = $script:BugHubRoot
        return
    }
    $ancestor = Get-AncestorBugHub -PairParent $pairParent -OwnBugHub $script:BugHubRoot
    if (-not [string]::IsNullOrWhiteSpace($ancestor)) {
        $Script:HierarchyRole = 'subsidiary'
        $Script:DefersTo = $ancestor
        $Script:DominantBugHub = $ancestor
        $Script:SeniorityRank = if ($PairIndex -gt 0) { $PairIndex } else { 1 }
    } else {
        # No root pair and no ancestor pair above: this top folder
        # (bugworld_project_0 or renamed) holds the dominant.
        $Script:HierarchyRole = 'dominant'
        $Script:SeniorityRank = 0
        $Script:DefersTo = ''
        $Script:DominantBugHub = $script:BugHubRoot
    }
}

function Get-HierarchyJson {
    $defersToJson = if ([string]::IsNullOrWhiteSpace($Script:DefersTo)) { 'null' } else { '"' + $Script:DefersTo.Replace('\', '\\') + '"' }
    $dominantJson = $Script:DominantBugHub.Replace('\', '\\')
    $subsidiariesJson = if ($Script:SubsidiariesExpected) { 'true' } else { 'false' }
    return @"
{
      "role": "$($Script:HierarchyRole)",
      "seniority": "$(if ($Seniority) { $Seniority } else { 'root' })",
      "seniority_rank": $($Script:SeniorityRank),
      "dominant_bughub": "$dominantJson",
      "defers_to": $defersToJson,
      "subsidiaries_expected": $subsidiariesJson,
      "central_hub_manages_bindings": true,
      "dominant_leases_and_releases": true,
      "recognised_by": "look_up_and_look_down_not_folder_name",
      "seniority_declared_at_install": true,
      "dominance_reason": "$(if ($env:BUGWORLD_DOMINANCE_REASON) { $env:BUGWORLD_DOMINANCE_REASON } elseif ($Script:ScanAuthorityReason) { $Script:ScanAuthorityReason } elseif ($Script:HierarchyRole -eq 'dominant') { 'new-install' } else { 'ancestor' })",
      "seniority_declaration_status": "deterministic_dominance_douglas_2026-12-20"
    }
"@
}

function Get-CanonicalServicesJson {
    # Declared map only: this installer does not start these services.
    # RUN21 bug fix: $Script:CanonicalServices is an OrderedDictionary
    # with integer keys, and $dict[<int>] is POSITIONAL indexing, so
    # the old loop emitted empty service names (duplicate "" keys in
    # bughub.json). Enumerate entries and use Key/Value explicitly.
    $entries = @()
    foreach ($entry in $Script:CanonicalServices.GetEnumerator()) {
        $canonicalPort = [int]$entry.Key
        $mirroredPort = $Script:ServiceBasePort + ($canonicalPort - 2000)
        $entries += ('"' + $entry.Value + '": {"canonical_port": ' + $canonicalPort + ', "port": ' + $mirroredPort + '}')
    }
    $entries += ('"bughub-orchestrator": {"canonical_port": ' + $Script:BugworldYear + ', "port": ' + $Script:OrchestratorPort + '}')
    $emergency = @()
    foreach ($emergencyPort in $Script:EmergencyPorts) {
        $emergency += ($Script:ServiceBasePort + ($emergencyPort - 2000))
    }
    return ('{"service_base_port": ' + $Script:ServiceBasePort +
        ', "emergency_reserved_ports": [' + ($emergency -join ', ') +
        '], "services": {' + ($entries -join ', ') + '}}')
}

# ============================================================================
# WHOLE-MACHINE SCAN (Dbug, 2026-12-16; redraft stage 4; Windows
# run in RUN21 2026-12-28, truncated at its 30s bound — RUN22.2
# prunes cloud-sync/cache trees from the blind crawl, position
# checks unaffected, honest UNKNOWN preserved). Mirror of
# machine_scan in the .sh drafts:
# before install AND before delete, scan the machine for the top of
# the hierarchy / port-leasing authority. Verified root pair (at a
# scan root, i.e. a drive root by default) outranks; otherwise the
# verified scenario-two outer (ANY name - outer renameable, inner
# exactly bugworld_project_1, the marker; scenario two minimum TWO
# embedded instances 2-10). Verification by CONTENTS, never outer
# name; secret vault never read, .secrets never descended into.
# Bounded (30s / 200000 entries / depth 12; env BUGWORLD_SCAN_ROOTS
# ';'-separated, BUGWORLD_SCAN_MAX_SECONDS/ENTRIES/DEPTH), documented
# exclusions: Windows, Program Files, Program Files (x86),
# ProgramData, $Recycle.Bin, System Volume Information, Recovery,
# node_modules/.git/target/.cache/__pycache__/.secrets; symlinks /
# junctions not followed; permission errors counted and tolerated;
# truncation reported, never treated as proof of absence.
# ============================================================================
$Script:ScanTopKind = ''
$Script:ScanTopPath = ''
$Script:ScanAuthorityKind = ''
$Script:ScanAuthorityPath = ''
$Script:ScanAuthorityReason = ''
$Script:ScanCandidateDecisions = @()
$Script:ScanStaleCandidates = @()
$Script:StaleFolderDecisions = @()
$Script:ScanTruncated = $false
$Script:ScanError = ''
$Script:ScanShallowAuthentic = @()
function Invoke-MachineScan {
    if ($env:BUGWORLD_SCAN_DONE -eq '1') {
        Write-Info 'Machine scan: skipped in child run (parent scanned first).'
        return
    }
    Write-Section 'WHOLE-MACHINE SCAN - TOP OF HIERARCHY / PORT-LEASING AUTHORITY'
    # RUN22.4: the scan itself is bugworld-generator machine-scan
    # init (same env contract - BUGWORLD_SCAN_ROOTS ';'-separated on
    # Windows, BUGWORLD_SCAN_MAX_SECONDS/ENTRIES/DEPTH,
    # BUGWORLD_SYSTEM_ROOT, BUGWORLD_HOME_ROOT,
    # BUGWORLD_CONFIRM_EXISTING_TOP, BUGWORLD_SCAN_SIMULATE_ERROR -
    # and the same SCAN_* output lines the embedded Python printed,
    # so the parsing and verdict below are unchanged). No Python.
    $generatorExe = Resolve-GeneratorExecutable
    if ([string]::IsNullOrWhiteSpace($generatorExe)) {
        Write-Warn 'Machine scan skipped: no verified bugworld-generator available to run it (flagged).'
        $Script:ScanTopKind = 'unscanned'
        return
    }
    # Streamed (RUN4): scan progress/position lines appear live, not
    # only after the whole walk finishes.
    & $generatorExe machine-scan init | ForEach-Object {
        $line = $_
        Write-Host $line
        if ($line -like 'SCAN_TOP_KIND=*') { $Script:ScanTopKind = $line.Substring(14) }
        if ($line -like 'SCAN_TOP_PATH=*') { $Script:ScanTopPath = $line.Substring(14) }
        if ($line -like 'SCAN_AUTHORITY_KIND=*') { $Script:ScanAuthorityKind = $line.Substring(20) }
        if ($line -like 'SCAN_AUTHORITY_PATH=*') { $Script:ScanAuthorityPath = $line.Substring(20) }
        if ($line -like 'SCAN_AUTHORITY_REASON=*') { $Script:ScanAuthorityReason = $line.Substring(22) }
        if ($line -like 'SCAN_CANDIDATE_DECISION=*') { $Script:ScanCandidateDecisions += $line.Substring(24) }
        if ($line -like 'SCAN_STALE_CANDIDATE=*') { $Script:ScanStaleCandidates += $line.Substring(21) }
        if ($line -like 'SCAN_TRUNCATED=true*') { $Script:ScanTruncated = $true }
        if ($line -like 'SCAN_ERROR=*') { $e = $line.Substring(11); if ($e -ne 'none') { $Script:ScanError = $e } }
        if ($line -like 'SCAN_DEEP_ERROR=*') { $Script:ScanError = $line.Substring(16) }
        if ($line -match '^SCAN_POSITION=(\S+) (.+) authentic$') { $Script:ScanShallowAuthentic += "$($Matches[1]) $($Matches[2])" }
    }
    # RUN12/13: shallow root/home proof dominates deep crash/truncate.
    if ([string]::IsNullOrWhiteSpace($Script:ScanAuthorityPath)) {
        foreach ($want in @('root_pair', 'home_root')) {
            $hit = $Script:ScanShallowAuthentic | Where-Object { $_ -like "$want *" } | Select-Object -First 1
            if ($hit) {
                $Script:ScanAuthorityKind = $want
                $Script:ScanAuthorityPath = $hit.Substring($want.Length + 1)
                $Script:ScanAuthorityReason = if ($want -eq 'root_pair') { 'root-position' } else { 'home-root-position' }
                $Script:ScanTopKind = $want; $Script:ScanTopPath = $Script:ScanAuthorityPath
                break
            }
        }
    }
    if ([string]::IsNullOrWhiteSpace($Script:ScanTopKind)) {
        $Script:ScanTopKind = if ($Script:ScanError) { 'unknown_scan_error' } elseif ($Script:ScanTruncated) { 'unknown_truncated' } else { 'unknown_scan_error' }
        if (-not $Script:ScanError -and $Script:ScanTopKind -eq 'unknown_scan_error') { $Script:ScanError = 'scan produced no verdict' }
    }
    # Douglas ruling 2026-12-20: existence is not dominance. Only a
    # healthy running Orchestrator, or explicit user confirmation
    # (BUGWORLD_CONFIRM_EXISTING_TOP), makes an existing top the
    # port-leasing authority; stale folders are warnings only.
    if ($Script:ScanAuthorityReason -in @('root-position', 'home-root-position', 'healthy', 'user-confirmed')) {
        Write-Info "Scan verdict: existing top at $($Script:ScanAuthorityPath) ($($Script:ScanAuthorityKind), $($Script:ScanAuthorityReason)) is the port-leasing authority."
    } elseif ($Script:ScanAuthorityKind -eq 'ambiguous_healthy') {
        Write-Warn 'Scan verdict: multiple healthy scenario-two outers - authority ambiguous.'
    } elseif ($Script:ScanAuthorityReason -eq 'stale-only') {
        Write-Warn 'Scan verdict: stale Bug World folder(s) found but none holds root/home-root position, is running/healthy or user-confirmed - NOT given dominance; a new install stands as its own dominant.'
    } elseif ($Script:ScanTopKind -eq 'unknown_scan_error' -or ($Script:ScanError -and $Script:ScanTopKind -eq 'unknown_truncated')) {
        Write-Warn "Scan verdict: UNKNOWN - the deep scan stopped early ($($Script:ScanError)) and no shallow top was proven. This is not proof that no existing top exists; no dominance is claimed."
    } elseif ($Script:ScanTopKind -eq 'unknown_truncated') {
        Write-Warn 'Scan verdict: UNKNOWN beyond the scan bound (truncated) - not proof that no existing top exists; no dominance is claimed from the truncated crawl.'
    } elseif ($Script:ScanTopKind -eq 'none') {
        Write-Info 'Scan verdict: no existing top found (scan completed within its bound).'
    } else {
        Write-Warn "Scan verdict: UNKNOWN ($($Script:ScanTopKind)) - no dominance is claimed."
    }
    if (($Script:ScanTruncated -or $Script:ScanError) -and $Script:ScanAuthorityPath) {
        Write-Warn 'Note: the deep scan did not finish, so other installs beyond the shallow proof are UNKNOWN; the shallow top above still stands.'
    }
}

function Invoke-OfferDeleteStaleFolders {
    param([string]$Target)
    foreach ($line in $Script:ScanStaleCandidates) {
        $parts = $line -split '\|', 2
        if ($parts.Count -lt 2) { continue }
        $path = $parts[1]
        $targetFull = [System.IO.Path]::GetFullPath($Target).TrimEnd('\')
        $pathFull = [System.IO.Path]::GetFullPath($path).TrimEnd('\')
        if ($targetFull -ieq $pathFull -or $targetFull.StartsWith($pathFull + '\', [System.StringComparison]::OrdinalIgnoreCase) -or $pathFull.StartsWith($targetFull + '\', [System.StringComparison]::OrdinalIgnoreCase) -or ($Script:ScanAuthorityPath -and $pathFull -ieq [System.IO.Path]::GetFullPath($Script:ScanAuthorityPath).TrimEnd('\'))) {
            $Script:StaleFolderDecisions += "$path|kept|protected"; continue
        }
        $explicit = @($env:BUGWORLD_DELETE_STALE_TOPS -split ';' | Where-Object { $_ -and ([System.IO.Path]::GetFullPath($_).TrimEnd('\') -ieq $pathFull) }).Count -gt 0
        if (-not $explicit) {
            if (-not [Console]::IsInputRedirected -and $env:BUGWORLD_OFFER_DELETE_STALE -ne '0') {
                Write-Host "Stale Bug World folder found: $path"
                $answer = Read-Host 'Type DELETE STALE FOLDER to move it to Recycle Bin, or press Enter to keep it'
                if ($answer -ne 'DELETE STALE FOLDER') { $Script:StaleFolderDecisions += "$path|kept|default-keep"; continue }
            } else { $Script:StaleFolderDecisions += "$path|kept|default-keep"; continue }
        }
        try {
            Add-Type -AssemblyName Microsoft.VisualBasic
            [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($pathFull, 'OnlyErrorDialogs', 'SendToRecycleBin')
            Write-Ok "Stale folder moved to Recycle Bin (reversible): $path"
            $Script:StaleFolderDecisions += "$path|deleted|recycle-bin"
        } catch {
            Write-Warn "Could not recycle stale folder; kept: $path"
            $Script:StaleFolderDecisions += "$path|kept|recycle-failed"
        }
    }
    $env:BUGWORLD_STALE_FOLDER_DECISIONS = ($Script:StaleFolderDecisions -join "`n")
}

# ---------------------------------------------------------------------------
# EXISTING ROOT PAIR (RUN4, Douglas 2026-12-20): dbug + .bughub already
# at the root with services stopped must not exit 0 doing nothing.
# Interactive menu, safest default first:
#   [1] Start services (Enter default; changes no files except logs/pids)
#   [2] Repair (fresh tenancy codes; missing files created, existing
#       files preserved, then the normal install flow starts services)
#   [3] Overwrite (as repair, plus generated code/config/pages are
#       refreshed; .secrets and databases are never overwritten)
#   [4] Delete-and-reinstall (interactive only, explicit typed phrase;
#       never available non-interactively or by parameter/env)
#   [Q] Quit, change nothing
# Non-interactive runs default to start-services, or the action named
# by -ExistingRootAction / BUGWORLD_EXISTING_ROOT_ACTION
# (start|repair|overwrite only; delete is refused there).
# ---------------------------------------------------------------------------
function Test-HealthUrl {
    param([string]$Url)
    try {
        $null = Invoke-RestMethod -Uri $Url -UseBasicParsing -Method Get -TimeoutSec 2 -ErrorAction Stop
        return $true
    } catch { return $false }
}
# Pid files must tell the truth on Windows (RUN16 POST #1 forensic,
# Dbug ruling 2026-12-21): Start-Process can return a launcher/shim
# PID while a child process actually listens on the port, so the pid
# file disagreed with the port holder. After a server's health check
# passes, resolve the actual listening PID for its port and rewrite
# the pid file if it differs (logging the correction). Best effort
# only: this never fails the install. PS 5.1 compatible.
function Update-PidFileFromListener {
    param([string]$PidFile, [int]$Port, [string]$Label)
    try {
        $listenerPid = 0
        try {
            $connections = @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction Stop)
            foreach ($connection in $connections) {
                if ([int]$connection.OwningProcess -gt 0) { $listenerPid = [int]$connection.OwningProcess; break }
            }
        } catch { $listenerPid = 0 }
        if ($listenerPid -le 0) {
            # netstat fallback (Get-NetTCPConnection unavailable).
            try {
                foreach ($line in @(& netstat -ano -p TCP 2>$null)) {
                    if ($line -match ('^\s*TCP\s+\S+:' + $Port + '\s+\S+\s+LISTENING\s+(\d+)\s*$')) {
                        $listenerPid = [int]$Matches[1]
                        break
                    }
                }
            } catch { $listenerPid = 0 }
        }
        if ($listenerPid -le 0) { return }
        $recordedPid = 0
        if (Test-Path -LiteralPath $PidFile) {
            $recordedText = ([System.IO.File]::ReadAllText($PidFile)).Trim()
            if ($recordedText -match '^\d+$') { $recordedPid = [int]$recordedText }
        }
        if ($listenerPid -ne $recordedPid) {
            [System.IO.File]::WriteAllText($PidFile, "$listenerPid", (New-Object System.Text.UTF8Encoding($false)))
            Write-Info "Pid file corrected for $Label on port ${Port}: recorded PID $recordedPid, listening PID $listenerPid ($PidFile)."
        }
    } catch {
        Write-Warn "Pid file check for $Label on port $Port could not be completed ($PidFile); install unaffected. $($_.Exception.Message)"
    }
}
# ---------------------------------------------------------------------------
# Option B workspace-config relocation (Dbug ruling 2026-12-21): there is
# NO dbug\workspace\config directory. The authoritative runtime config
# (bugworld_runtime.json + bugworld-runtime.js mirror; JSON snake_case,
# JS hyphenated) and the PSP cascade resolvers
# (psp_cascade.py / psp-cascade.js) live together in
# dbug\workspace\sessions\<GUID_BA>\<ENV>\config - the GUID_BA (pair /
# Bugworld) session config, beside guid_ca.json / identity.json /
# services_manifest.json. Generated index/dashboard/tutorials pages
# bake that relative sessions path in at install time (pages are no
# longer generic across installs; whole-tree transplant still works).
# A reader that knows the pair/workspace but not GUID_BA (existing-root
# check, index writer in the scenario-two parent, link check, delete)
# scans sessions\*\*\config\bugworld_runtime.json (and the legacy
# pre-rename bugworld-runtime.json name, read-only), preferring an
# Orchestrator-port match, then the newest file (a repair writes a
# fresh session; older sessions may be stale). The pre-Option-B
# workspace\config\bugworld-runtime.json location is likewise a
# READ-ONLY legacy fallback for finding
# an old install's ports; the installer never creates it, and a
# repair/overwrite over an old-layout pair migrates it away (known
# installer files removed, folder removed once empty; unknown files
# are named and left, never silently deleted).
# ---------------------------------------------------------------------------
function Find-RuntimeConfigPath {
    param([string]$WorkspaceDir, [int]$OrchestratorPort = 0)
    $candidates = @()
    $sessionsDir = Join-Path $WorkspaceDir 'sessions'
    if (Test-Path -LiteralPath $sessionsDir) {
        $candidates = @(Get-ChildItem -LiteralPath $sessionsDir -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            Get-ChildItem -LiteralPath $_.FullName -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                # New name first; bugworld-runtime.json is the legacy
                # pre-rename name, recognised read-only for old installs.
                foreach ($runtimeName in @('bugworld_runtime.json', 'bugworld-runtime.json')) {
                    $candidate = Join-Path $_.FullName "config\$runtimeName"
                    if (Test-Path -LiteralPath $candidate) { Get-Item -LiteralPath $candidate }
                }
            }
        })
    }
    if ($candidates.Count -gt 0) {
        if ($OrchestratorPort -gt 0) {
            foreach ($candidate in $candidates) {
                try {
                    $data = Get-Content -LiteralPath $candidate.FullName -Raw | ConvertFrom-Json
                    if ($data.ports -and [int]$data.ports.orchestrator -eq $OrchestratorPort) { return $candidate.FullName }
                } catch { }
            }
        }
        return ($candidates | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
    }
    # Legacy pre-Option-B location + pre-rename name (read-only).
    $legacy = Join-Path $WorkspaceDir 'config\bugworld-runtime.json'
    if (Test-Path -LiteralPath $legacy) { return $legacy }
    return $null
}
function Remove-LegacyWorkspaceConfig {
    param([string]$WorkspaceDir)
    $legacyDir = Join-Path $WorkspaceDir 'config'
    if (-not (Test-Path -LiteralPath $legacyDir)) { return }
    foreach ($known in @('bugworld_runtime.json', 'bugworld-runtime.json', 'bugworld-runtime.js', 'psp_cascade.py', 'psp-cascade.js')) {
        $knownPath = Join-Path $legacyDir $known
        if (Test-Path -LiteralPath $knownPath) { Remove-Item -LiteralPath $knownPath -Force -ErrorAction SilentlyContinue }
    }
    $pycache = Join-Path $legacyDir '__pycache__'
    if (Test-Path -LiteralPath $pycache) { Remove-Item -LiteralPath $pycache -Recurse -Force -ErrorAction SilentlyContinue }
    $remaining = @(Get-ChildItem -LiteralPath $legacyDir -Force -ErrorAction SilentlyContinue)
    if ($remaining.Count -eq 0) {
        Remove-Item -LiteralPath $legacyDir -Force -ErrorAction SilentlyContinue
        if (-not (Test-Path -LiteralPath $legacyDir)) {
            Write-Ok "Option B migration: legacy dbug\workspace\config removed; runtime config now lives in sessions\<GUID_BA>\<ENV>\config."
        }
    } else {
        Write-Warn "Option B migration: legacy dbug\workspace\config still holds unknown file(s) and was left in place (nothing unknown is deleted): $(($remaining | ForEach-Object { $_.Name }) -join ', '). The authoritative runtime config is in sessions\<GUID_BA>\<ENV>\config; remove the legacy folder by hand once you have checked those files."
    }
}
function Get-ExistingRootInfo {
    param([string]$RootParent)
    $info = [ordered]@{
        OrchestratorPort = [int]$Script:BugworldYear; UbiPort = 2005; UciPort = 2004
        UbiPts = ''; UciPts = ''; GuidBA = ''; GuidCA = ''
    }
    $runtimePath = Find-RuntimeConfigPath -WorkspaceDir (Join-Path $RootParent 'dbug\workspace')
    if ($runtimePath -and (Test-Path -LiteralPath $runtimePath)) {
        try {
            $runtime = Get-Content -LiteralPath $runtimePath -Raw | ConvertFrom-Json
            if ($runtime.ports) {
                if ($runtime.ports.orchestrator) { $info.OrchestratorPort = [int]$runtime.ports.orchestrator }
                if ($runtime.ports.unelevated_ubi) { $info.UbiPort = [int]$runtime.ports.unelevated_ubi }
                if ($runtime.ports.unelevated_uci) { $info.UciPort = [int]$runtime.ports.unelevated_uci }
            }
            if ($runtime.guid_ba) { $info.GuidBA = [string]$runtime.guid_ba }
            if ($runtime.guid_ca) { $info.GuidCA = [string]$runtime.guid_ca }
            if ($runtime.nodes) {
                if ($runtime.nodes.unelevated_ubi -and $runtime.nodes.unelevated_ubi.pts_relative) {
                    $info.UbiPts = Join-Path $RootParent ($runtime.nodes.unelevated_ubi.pts_relative -replace '/', '\')
                }
                if ($runtime.nodes.unelevated_uci -and $runtime.nodes.unelevated_uci.pts_relative) {
                    $info.UciPts = Join-Path $RootParent ($runtime.nodes.unelevated_uci.pts_relative -replace '/', '\')
                }
            }
        } catch { Write-Warn "Existing runtime config could not be read ($runtimePath); using canonical root ports 2026/2005/2004." }
    }
    if ([string]::IsNullOrWhiteSpace($info.UbiPts) -or [string]::IsNullOrWhiteSpace($info.UciPts)) {
        $sessionsRoot = Join-Path $RootParent 'dbug\workspace\sessions'
        if (Test-Path -LiteralPath $sessionsRoot) {
            Get-ChildItem -LiteralPath $sessionsRoot -Recurse -Filter 'services_manifest.json' -ErrorAction SilentlyContinue | ForEach-Object {
                try {
                    $manifest = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
                    foreach ($srv in @($manifest.running_servers)) {
                        if ($srv.node -eq 'UBI' -and $srv.pts_path -and [string]::IsNullOrWhiteSpace($info.UbiPts)) { $info.UbiPts = if ([System.IO.Path]::IsPathRooted([string]$srv.pts_path)) { [string]$srv.pts_path } else { Join-Path $RootParent ([string]$srv.pts_path -replace '/', '\') } }
                        if ($srv.node -eq 'UCI' -and $srv.pts_path -and [string]::IsNullOrWhiteSpace($info.UciPts)) { $info.UciPts = if ([System.IO.Path]::IsPathRooted([string]$srv.pts_path)) { [string]$srv.pts_path } else { Join-Path $RootParent ([string]$srv.pts_path -replace '/', '\') } }
                    }
                } catch { }
            }
        }
    }
    return $info
}
function Invoke-StartExistingRootServices {
    param([string]$RootParent, $Info)
    $bugHubRoot = Join-Path $RootParent '.bughub'
    $logsRoot = Join-Path $bugHubRoot 'logs'
    $runtimeRoot = Join-Path $bugHubRoot 'runtime'
    New-Item -ItemType Directory -Force -Path $logsRoot | Out-Null
    New-Item -ItemType Directory -Force -Path $runtimeRoot | Out-Null
    $allOk = $true
    # Orchestrator first (boss), then UBI, then UCI.
    $orchUrl = "http://127.0.0.1:$($Info.OrchestratorPort)/bughub/v1/health"
    if (Test-HealthUrl $orchUrl) {
        Write-Ok "Orchestrator already answers on $($Info.OrchestratorPort)."
    } else {
        # v2.4: the selected handler starts here, exactly where
        # node main.js used to start - js after importing this pair's
        # own journal, go-bootstrap otherwise (same pid/log files).
        $proc = Start-OrchestratorProcess -BugHubRoot $bugHubRoot -LogsRoot $logsRoot -RuntimeRoot $runtimeRoot
        if ($null -eq $proc) {
            $allOk = $false
        } else {
            $started = $false
            for ($attempt = 1; $attempt -le 30; $attempt++) {
                if (Test-HealthUrl $orchUrl) { $started = $true; break }
                Start-Sleep -Seconds 1
            }
            if ($started) {
                Write-Ok "Orchestrator started and answers on $($Info.OrchestratorPort) (pid $($proc.Id))."
                Update-PidFileFromListener -PidFile (Join-Path $runtimeRoot 'orchestrator.pid') -Port ([int]$Info.OrchestratorPort) -Label 'Orchestrator'
            }
            else { Write-Warn "Orchestrator did not answer on $($Info.OrchestratorPort) within 30 seconds; see $logsRoot\orchestrator-error.log."; $allOk = $false }
        }
    }
    foreach ($node in @(
        @{ Label = 'UBI'; Role = 'UBI'; Port = [int]$Info.UbiPort; Pts = $Info.UbiPts; EnvName = 'BUGWORLD_UBI_PORT'; PidName = 'ubi-server.pid'; LogName = 'ubi-server.log' },
        @{ Label = 'UCI'; Role = 'UCI'; Port = [int]$Info.UciPort; Pts = $Info.UciPts; EnvName = 'BUGWORLD_UCI_PORT'; PidName = 'uci-server.pid'; LogName = 'uci-server.log' }
    )) {
        if (Test-HealthUrl "http://127.0.0.1:$($node.Port)/health") {
            Write-Ok "Unelevated $($node.Label) already answers HTTP /health on $($node.Port)."
            continue
        }
        if ([string]::IsNullOrWhiteSpace($node.Pts) -or -not (Test-Path -LiteralPath $node.Pts)) {
            Write-Warn "Cannot start unelevated $($node.Label): its server.py was not found from the runtime config/manifest. Choose Repair to materialise it."
            $allOk = $false
            continue
        }
        $goBinPath = Join-Path (Split-Path -Parent (Split-Path -Parent $node.Pts)) 'go\handler.exe'
        if (-not (Test-Path -LiteralPath $goBinPath)) {
            Write-Warn "Cannot start unelevated $($node.Label): its Go handler ($goBinPath) was not found. Choose Repair to materialise and build it. (server.py is not started in the IPO phase.)"
            $allOk = $false
            continue
        }
        $logPath = Join-Path $logsRoot $node.LogName
        $errorLogPath = Join-Path $logsRoot ($node.LogName -replace '\.log$', '-error.log')
        $savedEnv = @{}
        foreach ($envName in @($node.EnvName, 'BUGWORLD_ORCHESTRATOR_PORT', 'GUID_BA', 'GUID_CA', 'BUGWORLD_HEARTBEAT_SECONDS', 'BUGWORLD_NODE_ROLE')) { $savedEnv[$envName] = [Environment]::GetEnvironmentVariable($envName) }
        [Environment]::SetEnvironmentVariable($node.EnvName, "$($node.Port)")
        $env:BUGWORLD_NODE_ROLE = $node.Role
        $env:BUGWORLD_ORCHESTRATOR_PORT = "$($Info.OrchestratorPort)"
        if ($Info.GuidBA) { $env:GUID_BA = $Info.GuidBA }
        if ($Info.GuidCA) { $env:GUID_CA = $Info.GuidCA }
        if ([string]::IsNullOrWhiteSpace($env:BUGWORLD_HEARTBEAT_SECONDS)) { $env:BUGWORLD_HEARTBEAT_SECONDS = '15' }
        try {
            $proc = Start-Process -FilePath $goBinPath -RedirectStandardOutput $logPath -RedirectStandardError $errorLogPath -WindowStyle Hidden -PassThru
        } finally {
            foreach ($envName in $savedEnv.Keys) { [Environment]::SetEnvironmentVariable($envName, $savedEnv[$envName]) }
        }
        [System.IO.File]::WriteAllText((Join-Path $runtimeRoot $node.PidName), "$($proc.Id)", (New-Object System.Text.UTF8Encoding($false)))
        $boundPort = ''
        for ($attempt = 1; $attempt -le 30; $attempt++) {
            if (Test-Path -LiteralPath $logPath) {
                $match = Select-String -LiteralPath $logPath -Pattern 'listening on 127.0.0.1:([0-9]+)' | Select-Object -First 1
                if ($match) { $boundPort = $match.Matches.Groups[1].Value; break }
            }
            Start-Sleep -Seconds 1
        }
        if ([string]::IsNullOrWhiteSpace($boundPort)) { $boundPort = "$($node.Port)" }
        $started = $false
        for ($attempt = 1; $attempt -le 30; $attempt++) {
            if (Test-HealthUrl "http://127.0.0.1:$boundPort/health") { $started = $true; break }
            Start-Sleep -Seconds 1
        }
        if ($started) {
            Write-Ok "Unelevated $($node.Label) started and answers HTTP /health on bound port $boundPort (pid $($proc.Id))."
            Update-PidFileFromListener -PidFile (Join-Path $runtimeRoot $node.PidName) -Port ([int]$boundPort) -Label "unelevated $($node.Label)"
        }
        else { Write-Warn "Unelevated $($node.Label) did not answer HTTP /health on bound port $boundPort within 30 seconds; see $logPath and $errorLogPath. (An older framed-TCP-only server.py cannot answer /health; choose Repair or Overwrite.)"; $allOk = $false }
    }
    return $allOk
}
function Resolve-ExistingRootPair {
    param([string]$RootParent)
    $info = Get-ExistingRootInfo -RootParent $RootParent
    $orchOk = Test-HealthUrl "http://127.0.0.1:$($info.OrchestratorPort)/bughub/v1/health"
    $ubiOk = Test-HealthUrl "http://127.0.0.1:$($info.UbiPort)/health"
    $uciOk = Test-HealthUrl "http://127.0.0.1:$($info.UciPort)/health"
    Write-Info "Existing root pair health: Orchestrator $($info.OrchestratorPort) $(if ($orchOk) { 'answering' } else { 'not answering' }); unelevated UBI $($info.UbiPort) $(if ($ubiOk) { 'answering' } else { 'not answering' }); unelevated UCI $($info.UciPort) $(if ($uciOk) { 'answering' } else { 'not answering' })."
    if ($orchOk -and $ubiOk -and $uciOk) {
        Write-Ok 'All three root services are already running. Nothing will be changed.'
        return 'done'
    }
    $forcedAction = ''
    if (-not [string]::IsNullOrWhiteSpace($ExistingRootAction)) { $forcedAction = $ExistingRootAction.Trim().ToLower() }
    elseif (-not [string]::IsNullOrWhiteSpace($env:BUGWORLD_EXISTING_ROOT_ACTION)) { $forcedAction = $env:BUGWORLD_EXISTING_ROOT_ACTION.Trim().ToLower() }
    if ($forcedAction -and $forcedAction -notin @('start', 'repair', 'overwrite')) {
        Write-Fatal "Existing-root action '$forcedAction' is not allowed by parameter/environment (start, repair or overwrite only; delete-and-reinstall is interactive typed-phrase only). Nothing has been changed."
    }
    $interactive = (-not [Console]::IsInputRedirected) -and ($env:BUGWORLD_NONINTERACTIVE -ne '1')
    while ($true) {
        $action = $forcedAction
        if ([string]::IsNullOrWhiteSpace($action)) {
            if (-not $interactive) {
                $action = 'start'
                Write-Info 'Non-interactive run: defaulting to the safest option, start services (delete is never offered non-interactively).'
            } else {
                Write-Section 'EXISTING ROOT PAIR - WHAT WOULD YOU LIKE TO DO?'
                Write-Host '  [1] Start services (safest; Enter default - changes no files except logs/pid files)'
                Write-Host '  [2] Repair (fresh tenancy codes; missing files created, existing files preserved)'
                Write-Host '  [3] Overwrite (as repair, plus generated code/config/pages refreshed; secrets and databases preserved)'
                Write-Host '  [4] Delete-and-reinstall (deletes dbug and .bughub at the root; typed phrase required)'
                Write-Host '  [Q] Quit, change nothing'
                $choice = (Read-Host 'Choice (press Enter for 1, start services)').Trim()
                switch ($choice) {
                    '' { $action = 'start' }
                    '1' { $action = 'start' }
                    '2' { $action = 'repair' }
                    '3' { $action = 'overwrite' }
                    '4' { $action = 'delete' }
                    { $_ -in @('Q', 'q') } { $action = 'quit' }
                    default { Write-Warn 'Please choose 1, 2, 3, 4 or Q.'; continue }
                }
            }
        }
        if ($action -eq 'quit') {
            Write-Info 'Nothing has been changed.'
            return 'done'
        }
        if ($action -eq 'start') {
            if (Invoke-StartExistingRootServices -RootParent $RootParent -Info $info) {
                Write-Ok 'Existing root services are running. Nothing else has been changed.'
                return 'done'
            }
            Write-Warn 'Start services did not bring all three services up.'
            if ($interactive -and [string]::IsNullOrWhiteSpace($forcedAction)) { continue }
            $Script:ExistingRootStartFailed = $true
            return 'done'
        }
        # repair / overwrite / delete need the services stopped, so the
        # install flow binds the canonical ports itself.
        $orchOk = Test-HealthUrl "http://127.0.0.1:$($info.OrchestratorPort)/bughub/v1/health"
        $ubiOk = Test-HealthUrl "http://127.0.0.1:$($info.UbiPort)/health"
        $uciOk = Test-HealthUrl "http://127.0.0.1:$($info.UciPort)/health"
        if ($orchOk -or $ubiOk -or $uciOk) {
            Write-Warn 'Some root services are answering. Stop them first (installer menu [2] Delete stops recorded services, or stop the pid files under .bughub\runtime), then run Install again for repair/overwrite/delete-and-reinstall.'
            if ($interactive -and [string]::IsNullOrWhiteSpace($forcedAction)) { continue }
            Write-Fatal 'Refusing repair/overwrite/delete while root services are answering. Nothing has been changed.'
        }
        if ($action -eq 'repair') {
            Write-Ok 'Repair chosen: existing files will be preserved, missing files created, fresh tenancy codes generated.'
            return 'proceed'
        }
        if ($action -eq 'overwrite') {
            $Script:OverwriteGenerated = $true
            Write-Ok 'Overwrite chosen: generated code/config/pages will be refreshed; .secrets and databases will not be overwritten.'
            return 'proceed'
        }
        if ($action -eq 'delete') {
            if (-not $interactive) { Write-Fatal 'Delete-and-reinstall is interactive only. Nothing has been changed.' }
            $dbugPath = Join-Path $RootParent 'dbug'
            $bugHubPath = Join-Path $RootParent '.bughub'
            Write-Warn "This will permanently delete exactly these two folders and everything in them:"
            Write-Host "    $dbugPath"
            Write-Host "    $bugHubPath"
            $phrase = (Read-Host 'Type DELETE ROOT PAIR AND REINSTALL to delete and reinstall, or press Enter to go back').Trim()
            if ($phrase -ne 'DELETE ROOT PAIR AND REINSTALL') {
                Write-Info 'Typed phrase did not match; nothing has been deleted.'
                $forcedAction = ''
                continue
            }
            Remove-Item -LiteralPath $dbugPath -Recurse -Force
            Remove-Item -LiteralPath $bugHubPath -Recurse -Force
            if ((Test-Path -LiteralPath $dbugPath) -or (Test-Path -LiteralPath $bugHubPath)) {
                Write-Fatal 'The root pair folders could not be fully deleted. Stop and look before reinstalling.'
            }
            Write-Ok 'Root pair deleted. A fresh scenario-one install will now proceed.'
            return 'proceed'
        }
    }
}

function Resolve-Fork {
    Resolve-BugworldYear
    if (-not $ChildTenancy) {
        if ($ScanRoot.Count -gt 0) { $env:BUGWORLD_SCAN_ROOTS = ($ScanRoot -join ';') }
        Invoke-MachineScan
        if ($MachineScan) {
            Write-Ok 'Machine scan complete. Nothing has been changed.'
            $Script:AlreadyInstalled = $true
            return
        }
    }
    if ($ChildTenancy -or $Script:DbugRootGiven -or $Script:BugHubRootGiven) {
        # Internal per-pair run, or explicit roots (wrapper compatibility):
        # roots and (usually) ports were given by the caller. Ask nothing
        # about location.
        $Script:ForkMode = 'child'
        if ($Script:DbugRootGiven -xor $Script:BugHubRootGiven) {
            if ($Script:DbugRootGiven) {
                $script:BugHubRoot = Join-Path (Split-Path -Parent $script:DbugRoot) '.bughub'
            } else {
                $script:DbugRoot = Join-Path (Split-Path -Parent $script:BugHubRoot) 'dbug'
            }
        }
        Test-InstallRoot -Dbug $script:DbugRoot -BugHub $script:BugHubRoot
        if ($Script:RequestedOrchestratorPort -gt 0) { $Script:OrchestratorPort = $Script:RequestedOrchestratorPort }
        elseif (($script:DbugRoot -ieq $Script:DefaultDbugRoot)) { $Script:OrchestratorPort = $Script:BugworldYear }
        else { $Script:OrchestratorPort = 5000 + $Script:OrchYearEnding }
        if ($Script:RequestedUbiPort -gt 0) { $Script:UbiPort = $Script:RequestedUbiPort }
        elseif (($script:DbugRoot -ieq $Script:DefaultDbugRoot)) { $Script:UbiPort = 2005 }
        else { $Script:UbiPort = 5005 }
        if (-not $ChildTenancy -and -not $QuietTenancy) {
            $Script:OrchestratorPort = Resolve-DbpaPort -Port $Script:OrchestratorPort -Label 'Bughub Orchestrator'
            $Script:UbiPort = Resolve-DbpaPort -Port $Script:UbiPort -Label 'unelevated UBI'
        }
        if ([string]::IsNullOrWhiteSpace($script:Seniority)) {
            $script:Seniority = if ($PairIndex -gt 0) { "pair_$PairIndex" } else { 'root' }
        }
        Resolve-Hierarchy
        return
    }
    if ($Root -and $NonRoot) { Write-Fatal 'Give -Root or -NonRoot, not both. Nothing has been changed.' }
    if ($Root) { $Script:ForkMode = 'root' }
    elseif ($NonRoot) { $Script:ForkMode = 'non-root' }
    else {
        Write-Section 'THE FORK - WHERE WILL BUGWORLD LIVE?'
        Write-Info 'Scenario one (preferred): install the sibling pair (.bughub + dbug) at the root of this machine.'
        Write-Info "  Orchestrator on $($Script:BugworldYear), unelevated UBI straight to canonical 2005."
        Write-Info 'Scenario two: you cannot, or do not wish to, install at the root.'
        Write-Info '  bugworld_project_0 (renameable) at a location you choose, 2-10 flat sibling instances (minimum two), 5000-series ports.'
        # B03 (RUN8/RUN9): Enter meant yes-to-scenario-two while YES
        # meant scenario one. YES/Y/NO are gone: Enter = scenario two
        # (listed first, recommended), ROOT = scenario one, and any
        # other input re-prompts instead of silently mapping anywhere.
        while ([string]::IsNullOrWhiteSpace($Script:ForkMode)) {
            Write-Info 'Press Enter for scenario two (chosen location, recommended), or type ROOT for scenario one at the root.'
            $answer = (Read-Host 'Scenario two at a chosen location? Press Enter to accept, or type ROOT for scenario one').Trim()
            if ($answer -eq '') { $Script:ForkMode = 'non-root' }
            elseif ($answer -ieq 'ROOT') { $Script:ForkMode = 'root' }
            else {
                Write-Host "Sorry, '$answer' is not one of the two choices, so nothing has been chosen yet." -ForegroundColor Yellow
                Write-Host '  Press Enter = scenario two (chosen location, recommended)'
                Write-Host '  Type ROOT   = scenario one (root pair, explicit choice only)'
            }
        }
    }
    if ($Script:ForkMode -eq 'root') {
        $rootParent = $RootParent.TrimEnd('\')
        if ($rootParent -match '^[A-Za-z]:$') { $rootParent += '\' }
        if ([string]::IsNullOrWhiteSpace($rootParent)) { $rootParent = "$env:SystemDrive\" }
        $script:RootParent = $rootParent
        $script:DbugRoot = Join-Path $rootParent 'dbug'
        $script:BugHubRoot = Join-Path $rootParent '.bughub'
        Test-InstallRoot -Dbug $script:DbugRoot -BugHub $script:BugHubRoot
        # Script test: does the pair already exist at the root?
        if ((Test-Path -LiteralPath $script:DbugRoot) -and (Test-Path -LiteralPath $script:BugHubRoot)) {
            Write-Section 'ALREADY INSTALLED AT THE ROOT'
            Write-Info "dbug and .bughub already exist at $rootParent - scenario one is already in place."
            $existingOutcome = Resolve-ExistingRootPair -RootParent $rootParent
            if ($existingOutcome -eq 'done') {
                $Script:AlreadyInstalled = $true
                return
            }
            Write-Info 'Continuing with the scenario-one install flow at the root.'
        } elseif ((Test-Path -LiteralPath $script:DbugRoot) -or (Test-Path -LiteralPath $script:BugHubRoot)) {
            Write-Warn "Only half of the root pair exists at $rootParent; the missing half will be rebuilt."
        }
        $Script:OrchestratorPort = Resolve-DbpaPort -Port $Script:BugworldYear -Label 'Bughub Orchestrator'
        $Script:UbiPort = Resolve-DbpaPort -Port 2005 -Label 'unelevated UBI'
        if ([string]::IsNullOrWhiteSpace($script:Seniority)) { $script:Seniority = 'root' }
        Resolve-Hierarchy
        Write-Info "Scenario one: root pair at $rootParent, Orchestrator $($Script:OrchestratorPort), unelevated UBI $($Script:UbiPort)."
        Write-Info 'Hierarchy: this root .bughub is the top / most senior dominant Orchestrator (the number one boss); subsidiaries defer to it and it leases/releases ports.'
    }
    # Non-root questions are asked after username and ENV, so the order
    # is: fork, username, ENV, location, project name, count, phrase.
}
Resolve-Fork
if ($Script:ExistingRootStartFailed) { throw 'Existing root services could not all be started. Nothing else was changed; run Install interactively and choose Repair or Overwrite, or check the logs under .bughub\logs.' }
if ($Script:AlreadyInstalled) { return }

# ---------------------------------------------------------------------------
# Resolve user_name - port of Resolve-UserName (initialize_ipo_regime.ps1).
# Prompted if not supplied. Display-only, open characters (v2.2).
# The name is taken exactly as typed (trimmed only) - never polluted by
# prompt text. That is the RUN4 glitch: on the VM the installer once
# recorded the whole prompt as the user name. Passing -UserName avoids
# the prompt entirely.
# ---------------------------------------------------------------------------
function Resolve-UserName {
    # v2.2: DISPLAY-ONLY. Open characters (upper/lower case, spaces,
    # punctuation - e.g. "Douglas Dixon Westbury"); never used in a
    # path; not part of the encoding systems, not a node name. Only
    # empty names, control characters and >256 chars are refused.
    param([string]$Requested)
    if ([string]::IsNullOrWhiteSpace($Requested)) {
        $default = $env:USERNAME
        if ([string]::IsNullOrWhiteSpace($default)) { $default = 'user' }
        Write-Section 'YOUR USERNAME'
        Write-Info 'Your username is simply the name this system will use to address you.'
        Write-Info 'Use upper or lower case and spaces if you like - for example: Douglas Dixon Westbury'
        $Requested = Read-Host "Type your username (press Enter to use $default)"
        if ([string]::IsNullOrWhiteSpace($Requested)) { $Requested = $default }
    }
    $Requested = $Requested.Trim()
    if ([string]::IsNullOrWhiteSpace($Requested)) {
        Write-Fatal 'That username is empty. Please run the installer again and type a name.'
    }
    if ($Requested -match '[\x00-\x1F\x7F]') {
        Write-Fatal 'That username contains control characters, which cannot be displayed safely. Please run the installer again and type a name without them.'
    }
    if ($Requested.Length -gt 256) {
        Write-Fatal 'That username is longer than 256 characters. Please run the installer again with a shorter name.'
    }
    return $Requested
}
$UserName = Resolve-UserName $UserName
function ConvertTo-JsonStringContent {
    param([string]$Value)
    $json = ConvertTo-Json -InputObject $Value -Compress
    return $json.Substring(1, $json.Length - 2)
}
$UserNameJson = ConvertTo-JsonStringContent $UserName
$DisplayName = $UserName
$DbugDisplayName = "dbug_$UserName"
$AdminDisplayName = "admin_$UserName"
$DbugDisplayNameJson = ConvertTo-JsonStringContent $DbugDisplayName
$AdminDisplayNameJson = ConvertTo-JsonStringContent $AdminDisplayName
$PairIndexJson = if ($PairIndex -gt 0) { "$PairIndex" } else { 'null' }
# ---------------------------------------------------------------------------
# Resolve ENV (bash: R-03): any FSC62++ characters, non-empty, any length.
# ---------------------------------------------------------------------------
if (-not $Script:EnvironmentGiven -and -not $QuietTenancy) {
    Write-Host ''
    Write-Host 'ENVIRONMENT (ENV)'
    Write-Host "The ENV names this tenancy's environment. The usual value is 0."
    $Environment = (Read-Host 'Type the ENV (press Enter to use 0)').Trim()
}
if ([string]::IsNullOrWhiteSpace($Environment)) { $Environment = '0' }
$Environment = $Environment -replace '\s', ''
if (($Environment -eq '') -or ($Environment -cmatch '[^a-zA-Z0-9_-]')) {
    Write-Fatal "The environment name '$Environment' is not allowed. It may only use letters (a-z, A-Z), numbers (0-9), a dash (-) or an underscore (_). The usual value is 0. Please run the installer again with a name that fits, or leave it out to use 0."
}



# ============================================================================
# SCENARIO TWO QUESTIONS + PARENT ORCHESTRATION (fork design)
# Order: fork, username, ENV, location, project name, count, phrase.
# ============================================================================
# B04/B05/B06 (RUN8/RUN9): validate name + location + resolved target
# AT PROMPT TIME, before WHAT WILL HAPPEN and before the confirmation
# phrase, creating nothing. Invalid answers re-prompt; flag-supplied
# invalid values fail loudly in non-interactive runs (flags never bypass
# validation). bugworld_project_0 is the canonical top name and stays
# allowed; bugworld_project_1..9 are reserved subsidiary names.
function Get-ProjectNameProblem {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { return 'The project name is empty.' }
    if ($Name -ne $Name.Trim() -or $Name.StartsWith('.') -or $Name.EndsWith('.')) {
        return "The project name '$Name' starts or ends with a space or a dot, which Windows folder names cannot safely do."
    }
    if ($Name -match '[\\/:*?"<>|]' -or $Name -in @('.', '..')) {
        return "The project name '$Name' contains a path separator or a character Windows forbids in folder names."
    }
    if ($Name -in @('dbug', '.bughub', 'workspace', 'sessions', '.secrets')) {
        return "The project name '$Name' is reserved: every project already contains a folder with that name inside it, so the project itself cannot use it. Try bugworld_project_0 or any other name you wish."
    }
    if ($Name -imatch '^bugworld_project_[1-9][0-9]*$') {
        return "The project name '$Name' is reserved for subsidiary instances inside a project (bugworld_project_1 to bugworld_project_9). The top project folder is bugworld_project_0, or any other name you wish."
    }
    $deviceBase = ($Name -split '\.')[0]
    if ($deviceBase -in @('CON', 'PRN', 'AUX', 'NUL', 'COM1', 'COM2', 'COM3', 'COM4', 'COM5', 'COM6', 'COM7', 'COM8', 'COM9', 'LPT1', 'LPT2', 'LPT3', 'LPT4', 'LPT5', 'LPT6', 'LPT7', 'LPT8', 'LPT9')) {
        return "The project name '$Name' is a reserved Windows device name and cannot be a folder."
    }
    return ''
}

function Get-ProjectTargetProblem {
    param([string]$Location, [string]$Name, [int]$InstanceCount)
    $nameProblem = Get-ProjectNameProblem -Name $Name
    if (-not [string]::IsNullOrWhiteSpace($nameProblem)) {
        return [ordered]@{ field = 'name'; message = $nameProblem }
    }
    if ([string]::IsNullOrWhiteSpace($Location) -or -not [System.IO.Path]::IsPathRooted($Location)) {
        return [ordered]@{ field = 'location'; message = "The location '$Location' is not a full path starting with a drive letter." }
    }
    if (-not (Test-Path -LiteralPath $Location -PathType Container)) {
        return [ordered]@{ field = 'location'; message = "The folder '$Location' does not exist. The chosen location is the parent folder the project will live inside, and it must already exist." }
    }
    $locationLeaf = Split-Path -Leaf $Location.TrimEnd('\')
    if ($locationLeaf -in @('dbug', '.bughub')) {
        return [ordered]@{ field = 'location'; message = "The location '$Location' is inside a Bugworld pair folder ($locationLeaf). A project cannot live inside another pair." }
    }
    if ($locationLeaf -imatch '^bugworld_project_[1-9][0-9]*$') {
        return [ordered]@{ field = 'location'; message = "The location '$Location' is a reserved subsidiary folder name. Choose the parent folder the project will live inside instead." }
    }
    foreach ($guard in @($env:SystemRoot, $env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) {
        if (Test-IsUnderOrEqual -Path $Location -Folder $guard) {
            return [ordered]@{ field = 'location'; message = "The location '$Location' is under '$guard', where Bugworld must not install. Choose a folder of your own." }
        }
    }
    # Inside an existing pair/project? Walk up: a folder holding both
    # dbug and .bughub is a pair parent. Drive root and home root are
    # position pairs a scenario-two project may legitimately sit under
    # (as their subsidiary), so those two are exempt.
    $cursor = $Location.TrimEnd('\')
    if ($cursor -match '^[A-Za-z]:$') { $cursor += '\' }
    while (-not [string]::IsNullOrWhiteSpace($cursor)) {
        $isDriveRoot = ($cursor -match '^[A-Za-z]:\\$')
        $isHomeRoot = (-not [string]::IsNullOrWhiteSpace($env:USERPROFILE)) -and ($cursor.TrimEnd('\') -ieq $env:USERPROFILE.TrimEnd('\'))
        if (-not $isDriveRoot -and -not $isHomeRoot) {
            $cursorLeaf = Split-Path -Leaf $cursor.TrimEnd('\')
            if ($cursorLeaf -in @('dbug', '.bughub')) {
                return [ordered]@{ field = 'location'; message = "The location '$Location' is inside a Bugworld pair folder ($cursor). A project cannot live inside another pair." }
            }
            if ((Test-Path -LiteralPath (Join-Path $cursor 'dbug') -PathType Container) -and (Test-Path -LiteralPath (Join-Path $cursor '.bughub') -PathType Container)) {
                return [ordered]@{ field = 'location'; message = "The location '$Location' is inside the existing Bugworld pair/project at $cursor. A new project cannot be nested inside an existing one; choose a parent folder outside it." }
            }
        }
        if ($isDriveRoot) { break }
        $parentCursor = Split-Path -Parent $cursor
        if ([string]::IsNullOrWhiteSpace($parentCursor) -or $parentCursor -ieq $cursor) { break }
        $cursor = $parentCursor
    }
    $projectRoot = Join-Path $Location $Name
    if (Test-Path -LiteralPath $projectRoot -PathType Leaf) {
        return [ordered]@{ field = 'name'; message = "$projectRoot already exists as a file, so it cannot be the project folder." }
    }
    if (Test-Path -LiteralPath $projectRoot -PathType Container) {
        $existing = @(Get-ChildItem -LiteralPath $projectRoot -Force -ErrorAction SilentlyContinue)
        if ($existing.Count -gt 0) {
            return [ordered]@{ field = 'name'; message = "$projectRoot already exists and is not empty. This installer will not merge into or overwrite an existing folder; choose another project name or location, or delete that project first." }
        }
    }
    if ($InstanceCount -ne 0) {
        if ($InstanceCount -lt 2 -or $InstanceCount -gt 10) {
            return [ordered]@{ field = 'instances'; message = "Instance count must be between 2 and 10 (you gave '$InstanceCount'). Scenario two needs a minimum of TWO embedded instances: the outer folder (renameable) plus exactly bugworld_project_1 inside it, the marker the machine scan verifies by contents." }
        }
        # Pre-validate every instance before instance 1 is created (B11):
        # no subsidiary folder or pair child may already exist.
        for ($level = 1; $level -lt $InstanceCount; $level++) {
            $subsidiary = Join-Path $projectRoot "bugworld_project_$level"
            if (Test-Path -LiteralPath $subsidiary) {
                return [ordered]@{ field = 'name'; message = "Subsidiary folder $subsidiary already exists, so instance $($level + 1) cannot be created cleanly. Choose another project name or location." }
            }
        }
    }
    return $null
}

function Resolve-ProjectQuestions {
    if ($Script:ForkMode -ne 'non-root') { return }
    $locationGiven = $Script:BoundParameters.ContainsKey('Location') -and -not [string]::IsNullOrWhiteSpace($script:Location)
    $nameGiven = $Script:ProjectNameGiven
    $instancesGiven = $Script:InstancesGiven
    $needLocation = -not $locationGiven
    $needName = -not $nameGiven
    $needInstances = -not $instancesGiven
    $nestingDecided = $false
    while ($true) {
        if ($needLocation) {
            $defaultLocation = $env:USERPROFILE
            if ([string]::IsNullOrWhiteSpace($defaultLocation)) { $defaultLocation = "$env:SystemDrive\" }
            Write-Section 'CHOSEN LOCATION'
            Write-Host 'The chosen location is the PARENT folder: the project folder will be created INSIDE it.'
            $answer = (Read-Host "Which folder shall the project live inside? Press Enter for $defaultLocation, or type a folder").Trim()
            $script:Location = if ([string]::IsNullOrWhiteSpace($answer)) { $defaultLocation } else { $answer }
            $needLocation = $false
        }
        if ($script:Location -match '^[A-Za-z]:$') { $script:Location += '\' }
        if ($needName) {
            $answer = (Read-Host 'Name of the project folder? Press Enter for bugworld_project_0, or type any name you wish').Trim()
            $script:ProjectName = if ([string]::IsNullOrWhiteSpace($answer)) { 'bugworld_project_0' } else { $answer }
            $needName = $false
        }
        # B06 nesting warning (RUN9): chosen location basename equals the
        # project name, so the result would nest X\X. Offer to use the
        # chosen location AS the project folder (the Enter default).
        if (-not $nestingDecided) {
            $locationLeaf = Split-Path -Leaf $script:Location.TrimEnd('\')
            if (-not [string]::IsNullOrWhiteSpace($locationLeaf) -and $locationLeaf -ieq $script:ProjectName) {
                $nestedPath = Join-Path $script:Location $script:ProjectName
                Write-Host '' -ForegroundColor Yellow
                Write-Host "Careful: the folder you chose already ends with the project name, so the project would nest inside itself:" -ForegroundColor Yellow
                Write-Host "  $nestedPath" -ForegroundColor Yellow
                if ($Confirmed -or [Console]::IsInputRedirected) {
                    Write-Warn "Non-interactive run: keeping the nested path exactly as given: $nestedPath"
                    $nestingDecided = $true
                } else {
                    Write-Host "Press Enter to use $($script:Location) itself as the project folder (recommended),"
                    Write-Host "type N to keep the nested $nestedPath, or R to re-enter location and name."
                    $nestAnswer = (Read-Host 'Enter = use as project folder, N = nest, R = re-enter').Trim()
                    if ($nestAnswer -eq '') {
                        $parentOfLocation = Split-Path -Parent $script:Location.TrimEnd('\')
                        if ([string]::IsNullOrWhiteSpace($parentOfLocation)) { $parentOfLocation = "$env:SystemDrive\" }
                        if ($parentOfLocation -match '^[A-Za-z]:$') { $parentOfLocation += '\' }
                        $script:Location = $parentOfLocation
                        $locationGiven = $false
                        $nestingDecided = $true
                        Write-Host "Project folder will be: $(Join-Path $script:Location $script:ProjectName)"
                    } elseif ($nestAnswer -in @('N', 'n')) {
                        $nestingDecided = $true
                        Write-Host "Keeping the nested project folder: $nestedPath"
                    } elseif ($nestAnswer -in @('R', 'r')) {
                        $script:Location = ''
                        $needLocation = $true
                        $needName = $true
                        $locationGiven = $false
                        $nameGiven = $false
                        continue
                    } else {
                        Write-Host "Please press Enter, or type N or R. Nothing has been created yet." -ForegroundColor Yellow
                        continue
                    }
                }
            } else {
                $nestingDecided = $true
            }
        }
        # Validate name + location + target BEFORE asking the count and
        # long before the confirmation phrase. Nothing is created here.
        $problem = Get-ProjectTargetProblem -Location $script:Location -Name $script:ProjectName -InstanceCount 0
        if ($null -ne $problem) {
            if (($locationGiven -or $nameGiven) -and ($Confirmed -or [Console]::IsInputRedirected)) {
                Write-Fatal "$($problem.message) Nothing has been changed."
            }
            Write-Host $problem.message -ForegroundColor Yellow
            Write-Host 'Nothing has been created. Please choose again.' -ForegroundColor Yellow
            if ($problem.field -eq 'location') { $needLocation = $true; $locationGiven = $false }
            else { $needName = $true; $nameGiven = $false }
            $nestingDecided = $false
            continue
        }
        Write-Host "Project folder will be: $(Join-Path $script:Location $script:ProjectName)"
        if ($needInstances) {
            $answer = (Read-Host 'How many Bugworld instances (2-10, minimum two embedded)? Press Enter for 2').Trim()
            if ([string]::IsNullOrWhiteSpace($answer)) {
                $script:Instances = 2
                $needInstances = $false
            } else {
                $parsed = 0
                if ([int]::TryParse($answer, [ref]$parsed)) {
                    $script:Instances = $parsed
                    $needInstances = $false
                } else {
                    Write-Host "Instance count must be a whole number between 2 and 10 (you gave '$answer'). Nothing has been created." -ForegroundColor Yellow
                    continue
                }
            }
        }
        $problem = Get-ProjectTargetProblem -Location $script:Location -Name $script:ProjectName -InstanceCount $script:Instances
        if ($null -ne $problem) {
            if (($locationGiven -or $nameGiven -or $instancesGiven) -and ($Confirmed -or [Console]::IsInputRedirected)) {
                Write-Fatal "$($problem.message) Nothing has been changed."
            }
            Write-Host $problem.message -ForegroundColor Yellow
            Write-Host 'Nothing has been created. Please choose again.' -ForegroundColor Yellow
            if ($problem.field -eq 'location') { $needLocation = $true; $locationGiven = $false; $nestingDecided = $false }
            elseif ($problem.field -eq 'instances') { $needInstances = $true; $instancesGiven = $false }
            else { $needName = $true; $nameGiven = $false; $nestingDecided = $false }
            continue
        }
        break
    }
    $Script:ProjectRoot = Join-Path $script:Location $script:ProjectName
    $Script:ProjectRootPreExistedEmpty = (Test-Path -LiteralPath $Script:ProjectRoot -PathType Container)
    if ($Script:ProjectRootPreExistedEmpty) {
        Write-Host "Note: $($Script:ProjectRoot) already exists as an empty folder; it will be used as the project folder and left in place if this run fails before creating anything inside it."
    }
    Write-Host "Validated project folder: $($Script:ProjectRoot) ($($script:Instances) instance(s), flat layout, nothing created yet)."
}


# Dashboard browser opening (Douglas, 2026-12-18): best effort only.
# -NoOpen (or BUGWORLD_NO_OPEN=1) skips; failures never fail install.
function Open-DashboardPages {
    param([string[]]$Pages)
    if ($NoOpen -or $env:BUGWORLD_NO_OPEN -eq '1') {
        Write-Info 'Dashboard: browser opening skipped (-NoOpen).'
        return
    }
    foreach ($page in $Pages) {
        try {
            Start-Process -FilePath $page | Out-Null
            Write-Ok "Index page opened in default browser: $page"
        } catch {
            Write-Warn "Dashboard: could not open $page in the default browser (install unaffected). $($_.Exception.Message)"
        }
    }
}


# Runtime index page (Douglas, 2026-12-18; location ruled by Dbug
# 2026-12-19): third page built by the installer at runtime listing
# every active dashboard. Both scenarios: index at
# dbug\workspace\index.html next to dashboard.html in EVERY pair
# (memory-wall rule, Dbug forensic ruling 2026-12-21: the file set
# outside sessions\{GUID_BA}/{GUID_CA} is identical across projects;
# scenario two lists 2 up to 10, links relative up and across from
# the self pair). Mirrors write_index_page in the shell.
# Tutorials placeholder (Douglas, 2026-12-19): mirrors
# write_tutorials_page in the shell. dbug\workspace\tutorials.html beside
# index.html/dashboard.html in EVERY instance; index/dashboard link to it.

# PSP runtime config + cascade resolvers (Dbug 2026-12-19; Option B
# relocation 2026-12-21; .sh parity). Writes
# dbug\workspace\sessions\<GUID_BA>\<ENV>\config\bugworld_runtime.json
# (+ bugworld-runtime.js mirror) with ONLY public/runtime values and
# relative paths,
# plus the generic psp_cascade.py / psp-cascade.js resolvers beside it
# (their home is the runtime config folder, so they find it from their
# own location). No dbug\workspace\config is created; an old-layout
# one is migrated away. Preserves instances list.
function Get-RelativePts {
    param([string]$BaseName, [string]$NodeType, [string]$EnvName)
    # Wall always GUID_BA (Dbug 2026-12-21); breakup is base_name's.
    $code = if ($BaseName.Length % 2 -eq 1) { $BaseName + '-' } else { $BaseName }
    $parts = @('dbug', $NodeType, $GuidBA, $EnvName) + ($code.ToCharArray() | ForEach-Object { [string]$_ }) + @($code.Substring($code.Length - 2), 'mcp', 'server.py')
    return ($parts -join '/')
}
# Relative path from one directory to a target path, forward
# slashes (PSP: resolvable when the whole tree moves together).
# Returns $null when no relative path exists (different drive or
# different UNC share); callers keep the absolute path as recorded.
# PS 5.1 compatible (no [System.IO.Path]::GetRelativePath).
function Get-RelativePathForwardSlash {
    param([string]$FromDir, [string]$ToPath)
    try {
        $fromFull = [System.IO.Path]::GetFullPath($FromDir)
        $toFull = [System.IO.Path]::GetFullPath($ToPath)
        $fromParts = @($fromFull.TrimEnd('\') -split '\\' | Where-Object { $_ -ne '' })
        $toParts = @($toFull.TrimEnd('\') -split '\\' | Where-Object { $_ -ne '' })
        if ($fromParts.Count -eq 0 -or $toParts.Count -eq 0) { return $null }
        if ($fromParts[0] -ine $toParts[0]) { return $null }
        if ($fromFull.StartsWith('\\') -and ($fromParts.Count -lt 2 -or $toParts.Count -lt 2 -or $fromParts[1] -ine $toParts[1])) { return $null }
        $common = 0
        while ($common -lt $fromParts.Count -and $common -lt $toParts.Count -and $fromParts[$common] -ieq $toParts[$common]) { $common++ }
        $relParts = @()
        for ($i = $common; $i -lt $fromParts.Count; $i++) { $relParts += '..' }
        for ($i = $common; $i -lt $toParts.Count; $i++) { $relParts += $toParts[$i] }
        if ($relParts.Count -eq 0) { return '.' }
        return ($relParts -join '/')
    } catch { return $null }
}
function Write-RuntimeConfig {
    param([string]$Name, [string]$SiblingName, [string]$SiblingHref)
    $cfgDir = Join-Path $WorkspaceRoot "sessions\$GuidBA\$Environment\config"
    New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
    $cfgPath = Join-Path $cfgDir 'bugworld_runtime.json'
    $uciPort = [int]$Script:UbiPort - 1
    $cfg = [ordered]@{
        schema_version = 1
        psp = 'Portable Services Principle of Bugworld: services/pages read this runtime config or derive values by the PSP cascade; nothing installation-specific is hard-coded in them.'
        name = $Name; role = $Script:HierarchyRole
        siblingName = $SiblingName; siblingHref = $SiblingHref
        guid_ba = $GuidBA; guid_ca = $GuidCA; env = $Environment
        bugworld_year = [int]$Script:BugworldYear
        github_org = "bugworld$($Script:BugworldYear)"
        fork_mode = $Script:ForkMode
        pair_index = $(if ($PairIndex -gt 0) { $PairIndex } else { $null })
        ports = [ordered]@{ orchestrator = [int]$Script:OrchestratorPort; unelevated_ubi = [int]$Script:UbiPort; unelevated_uci = $uciPort; dominant_orchestrator = [int]$Script:OrchestratorPort }
        orchestratorPort = [int]$Script:OrchestratorPort; ubiPort = [int]$Script:UbiPort; uciPort = $uciPort
        dominantOrchestratorPort = [int]$Script:OrchestratorPort
        nodes = [ordered]@{
            unelevated_ubi = [ordered]@{ role = 'UNELEVATED_UBI'; base_name = $GuidBA; type = $UbiNodeType; port = [int]$Script:UbiPort; canonical_port = 2005; port_ending = 5; pts_relative = (Get-RelativePts $GuidBA $UbiNodeType $Environment) }
            unelevated_uci = [ordered]@{ role = 'UNELEVATED_UCI'; base_name = $GuidCA; type = $UciNodeType; port = $uciPort; canonical_port = 2004; port_ending = 4; pts_relative = (Get-RelativePts $GuidCA $UciNodeType $Environment) }
        }
        relative_paths = [ordered]@{
            workspace = 'dbug/workspace'; config_dir = "dbug/workspace/sessions/$GuidBA/$Environment/config"
            runtime_config = "dbug/workspace/sessions/$GuidBA/$Environment/config/bugworld_runtime.json"
            secrets_file = 'dbug/workspace/.secrets/bugworld_session_vault.json'
            bugworld_session_config = "dbug/workspace/sessions/$GuidBA/$Environment/config"
            client_session_config = "dbug/workspace/sessions/$GuidCA/$Environment/config"
            client_ata_state = "dbug/workspace/sessions/$GuidCA/$Environment/config/ata_state.json"
            tutorials_manifest = 'dbug/workspace/tutorials/tutorials_manifest.json'
        }
    }
    # Preserve the instances list from this session's config, from a
    # legacy pre-rename bugworld-runtime.json in the same folder, or
    # from a pre-Option-B workspace\config copy when migrating an old
    # pair (both legacy names read-only).
    $preserveFrom = $cfgPath
    if (-not (Test-Path -LiteralPath $preserveFrom)) {
        $legacyCfg = Join-Path $cfgDir 'bugworld-runtime.json'
        if (Test-Path -LiteralPath $legacyCfg) { $preserveFrom = $legacyCfg }
    }
    if (-not (Test-Path -LiteralPath $preserveFrom)) {
        $legacyCfg = Join-Path $WorkspaceRoot 'config\bugworld-runtime.json'
        if (Test-Path -LiteralPath $legacyCfg) { $preserveFrom = $legacyCfg }
    }
    if (Test-Path -LiteralPath $preserveFrom) {
        try {
            $old = Get-Content -LiteralPath $preserveFrom -Raw | ConvertFrom-Json
            if ($old.instances) { $cfg['instances'] = $old.instances }
        } catch { }
    }
    $json = $cfg | ConvertTo-Json -Depth 6
    [System.IO.File]::WriteAllText($cfgPath, $json, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $cfgDir 'bugworld-runtime.js'), "window.BUGWORLD_RUNTIME = $json;`n", (New-Object System.Text.UTF8Encoding($false)))
    # Migration: a legacy pre-rename bugworld-runtime.json in this
    # folder is superseded by bugworld_runtime.json just written.
    $legacyRuntimeJson = Join-Path $cfgDir 'bugworld-runtime.json'
    if (Test-Path -LiteralPath $legacyRuntimeJson) { Remove-Item -LiteralPath $legacyRuntimeJson -Force -ErrorAction SilentlyContinue }
    $pspPy = @'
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
     ata_state.json existence there ({} = pre-foundation);
  5. Bugworld year / ports / node types from the runtime config
     dbug/workspace/sessions/<GUID_BA>/<ENV>/config/
     bugworld_runtime.json (Option B, Dbug 2026-12-21: no
     dbug/workspace/config directory; this resolver lives beside
     the runtime config), falling back to .bughub/config.json /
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
    The pre-Option-B workspace/config location is a read-only legacy
    fallback so old installs remain readable/deletable."""
    if beside:
        # bugworld-runtime.json is the legacy pre-rename name
        # (read-only fallback for old installs).
        for _name in ("bugworld_runtime.json",
                      "bugworld-runtime.json"):
            data = _read_json(os.path.join(beside, _name))
            if isinstance(data, dict) and data:
                return data
    cands = []
    # Legacy pre-rename name included read-only for old installs.
    for _name in ("bugworld_runtime.json",
                  "bugworld-runtime.json"):
        for path in glob.glob(os.path.join(
                workspace, "sessions", "*", "*", "config", _name)):
            data = _read_json(path)
            if isinstance(data, dict) and data:
                cands.append((path, data))
    if cands:
        if own_base:
            for path, data in cands:
                if own_base in (data.get("guid_ba"), data.get("guid_ca")) \
                        and (not own_env
                             or str(data.get("env")) == str(own_env)):
                    return data
        cands.sort(key=lambda item: os.path.getmtime(item[0]))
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
'@
    $pspJs = @'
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
  // newest file (a repair writes a fresh session). The pre-Option-B
  // workspace/config location is a read-only legacy fallback.
  hint = hint || {};
  if (hint.beside) {
    // bugworld-runtime.json is the legacy pre-rename name (read-only).
    const beside = readJson(path.join(hint.beside, 'bugworld_runtime.json'))
      || readJson(path.join(hint.beside, 'bugworld-runtime.json'));
    if (beside) return beside;
  }
  const sessions = path.join(workspace, 'sessions');
  const cands = [];
  if (fs.existsSync(sessions)) {
    for (const b of fs.readdirSync(sessions)) {
      const bDir = path.join(sessions, b);
      let envs = [];
      try { if (!fs.statSync(bDir).isDirectory()) continue; envs = fs.readdirSync(bDir); } catch (e) { continue; }
      for (const e of envs) {
        // Legacy pre-rename name included read-only for old installs.
        for (const name of ['bugworld_runtime.json', 'bugworld-runtime.json']) {
          const p = path.join(bDir, e, 'config', name);
          const data = readJson(p);
          if (data) { let m = 0; try { m = fs.statSync(p).mtimeMs; } catch (err) {} cands.push({ p, data, m }); }
        }
      }
    }
  }
  if (cands.length) {
    for (const c of cands) {
      if (hint.base && (c.data.guid_ba === hint.base || c.data.guid_ca === hint.base)
          && (!hint.env || String(c.data.env) === String(hint.env))) return c.data;
      if (hint.orchPort && c.data.ports && Number(c.data.ports.orchestrator) === Number(hint.orchPort)) return c.data;
    }
    cands.sort((a, b) => a.m - b.m);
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
'@
    [System.IO.File]::WriteAllText((Join-Path $cfgDir 'psp_cascade.py'), $pspPy, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $cfgDir 'psp-cascade.js'), $pspJs, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "PSP runtime config + cascade resolvers: $cfgPath (+ .js mirror, psp_cascade.py, psp-cascade.js)"
    Remove-LegacyWorkspaceConfig -WorkspaceDir $WorkspaceRoot
}

function Write-TutorialsPage {
    param([string]$TutorialsPath, [string]$IndexHref = 'index.html')
    $wsDir = Split-Path -Parent $TutorialsPath
    $tutDir = Join-Path $wsDir 'tutorials'
    New-Item -ItemType Directory -Force -Path $tutDir | Out-Null
    # Canonical tutorial list, initially empty (Douglas, 2026-12-19):
    # workspace\tutorials\ beside sessions\. tutorials.html reads this
    # manifest, so adding tutorials never touches index/dashboard/
    # tutorials pages. file:// fetch of JSON is blocked by browsers, so a
    # generated .js mirror is loaded by script tag as fallback; JSON stays
    # canonical and is fetched when served over http(s). Mirrors shell.
    $manifest = @'
{
  "version": 1,
  "tutorials": []
}
'@
    $manifestJs = @'
window.BUGWORLD_TUTORIALS_MANIFEST = {
  "version": 1,
  "tutorials": []
};
'@
    [System.IO.File]::WriteAllText((Join-Path $tutDir 'tutorials_manifest.json'), $manifest, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $tutDir 'tutorials-manifest.js'), $manifestJs, (New-Object System.Text.UTF8Encoding($false)))
    $page = @'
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
<p><strong>If a server is not running:</strong> that is fine &mdash; you
are not stuck and nothing is broken. Your install still succeeds, this
page and the dashboard still open, and a node whose server is not
running sits safely at <strong>Grade 0.1</strong>. In this IPO phase
the unelevated UBI/UCI services run as <strong>Go handlers</strong>
(a verified prebuilt handler.exe beside <code>go/handler.go</code>,
or one compiled from that source if Go is installed);
<code>server.py</code> is materialised only and Python is not needed
to run the services. If neither Go nor a verified prebuilt handler
was available, install Go or use a Setup build that ships verified
prebuilt binaries, then run Setup again; once a server answers its
health check it is Grade 0.2. No Python and no Node are needed to
install: database records stand in a journal
(<code>.bughub/runtime/bugworld-journal.json</code>) and
<code>bugbase.db</code> is created later, when Python and Node
arrive together at the toolchain stage and the journal is imported
&mdash; Grade 0 does not require the database.</p>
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
<h3>Next steps: from Grade 0.1 to Grade 0.2</h3>
<p>Your dashboard shows each node's grade and whether its server is
running. In this IPO phase a node moves from Grade 0.1 to Grade 0.2
when its <strong>Go handler</strong> is running and answering its
health check &mdash; not by starting <code>server.py</code> by hand
(that file is materialised for conformity and the later transition).
The simplest next step is to run Setup again with Go installed, or
with a Setup build that ships a verified prebuilt handler.exe;
Setup supplies the handler beside <code>go/handler.go</code> and
starts it for you. Then refresh the dashboard: a server that answers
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
page (PSP &mdash; Portable Services Principle; Option B: the relative
sessions path to the runtime config is baked in at install time, the
values are not): the page reads the runtime config when it opens, and
each snippet below reads the same runtime config when you run it, so
after a Chinese New Year transition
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
'@
    # PSP + Option B (2026-12-21): no year/port substituted into this
    # page; it reads the runtime config at open/run time. The relative
    # sessions path to that config (this pair's GUID_BA/ENV, known at
    # generation time) and the RELATIVE index href (B07 triangle) are
    # baked in: beside this page in every pair (index.html lives in
    # every workspace, memory-wall rule 2026-12-21).
    if ([string]::IsNullOrWhiteSpace($GuidBA) -or [string]::IsNullOrWhiteSpace($Environment)) {
        Write-Fatal 'Tutorials page cannot be built: GUID_BA/ENV are not known, so the Option B sessions runtime-config path cannot be baked in. Nothing else was changed by this step.'
    }
    $runtimeRelDir = "sessions/$GuidBA/$Environment/config"
    $page = $page.Replace('__BUGWORLD_RUNTIME_JSON__', "$runtimeRelDir/bugworld_runtime.json")
    $page = $page.Replace('__BUGWORLD_RUNTIME_JS__', "$runtimeRelDir/bugworld-runtime.js")
    $page = $page.Replace('__BUGWORLD_INDEX_HREF__', $IndexHref)
    [System.IO.File]::WriteAllText($TutorialsPath, $page, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "Tutorials page (Option B sessions runtime path baked in; year/org from runtime config at runtime) + empty manifest: $TutorialsPath ; $tutDir\tutorials_manifest.json (beside sessions/)"
}

function Write-IndexPage {
    param([string]$IndexPath, [array]$Instances, [int]$SelfPairIndex = 1)
    # PSP + Option B + memory-wall rule (Dbug forensic ruling
    # 2026-12-21): index.html is written into EVERY pair's
    # dbug\workspace (the file set outside sessions\{GUID_BA} and
    # sessions\{GUID_CA} is identical across projects), not only the
    # top pair's. The instance list is runtime config, not page
    # content: it is merged into THIS workspace's own runtime config
    # under sessions\<GUID_BA>\<ENV>\config (the scenario-two parent
    # does not know a pair's GUID_BA, so the config is found by
    # scanning this workspace's sessions, preferring the SELF pair's
    # Orchestrator port), dashboard/tutorials hrefs are rewritten
    # relative to the self pair's workspace, and that relative
    # sessions path is baked into index.html.
    # dbug\workspace\config is never created; a pre-Option-B copy
    # found there, or a legacy pre-rename bugworld-runtime.json, is
    # migrated to bugworld_runtime.json in its sessions home.
    $wsDir = Split-Path -Parent $IndexPath
    $selfOrch = 0
    if ($SelfPairIndex -ge 1 -and $SelfPairIndex -le $Instances.Count -and $Instances[$SelfPairIndex - 1].orchestrator_port) { $selfOrch = [int]$Instances[$SelfPairIndex - 1].orchestrator_port }
    elseif ($Instances.Count -gt 0 -and $Instances[0].orchestrator_port) { $selfOrch = [int]$Instances[0].orchestrator_port }
    $cfgPath = Find-RuntimeConfigPath -WorkspaceDir $wsDir -OrchestratorPort $selfOrch
    if (-not $cfgPath) {
        Write-Fatal "Index page cannot be built: no runtime config found under $wsDir\sessions\<GUID_BA>\<ENV>\config (Option B). The install remains in place; delete it and retry."
    }
    $cfg = [ordered]@{}
    try {
        $old = Get-Content -LiteralPath $cfgPath -Raw | ConvertFrom-Json
        foreach ($prop in $old.PSObject.Properties) { $cfg[$prop.Name] = $prop.Value }
    } catch { }
    $legacyDir = Join-Path $wsDir 'config'
    $legacyRuntimePath = ''
    if ($cfgPath.StartsWith($legacyDir)) {
        if (-not $cfg['guid_ba'] -or $null -eq $cfg['env'] -or '' -eq [string]$cfg['env']) {
            Write-Fatal "Index page cannot migrate the pre-Option-B runtime config at $cfgPath : it carries no guid_ba/env, so its sessions home is unknown. Nothing was changed by this step."
        }
        $cfgDir = Join-Path $wsDir "sessions\$($cfg['guid_ba'])\$($cfg['env'])\config"
        New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
        $cfgPath = Join-Path $cfgDir 'bugworld_runtime.json'
        if (-not $cfg['relative_paths']) { $cfg['relative_paths'] = [ordered]@{} }
        $cfg['relative_paths'].config_dir = "dbug/workspace/sessions/$($cfg['guid_ba'])/$($cfg['env'])/config"
        $cfg['relative_paths'].runtime_config = "dbug/workspace/sessions/$($cfg['guid_ba'])/$($cfg['env'])/config/bugworld_runtime.json"
    } elseif ((Split-Path -Leaf $cfgPath) -eq 'bugworld-runtime.json') {
        # Legacy pre-rename name in its sessions home: migrate to
        # bugworld_runtime.json; the old-name file is removed below,
        # after the new one is written.
        $legacyRuntimePath = $cfgPath
        $cfgPath = Join-Path (Split-Path -Parent $cfgPath) 'bugworld_runtime.json'
    }
    if ($cfg['relative_paths'] -and $cfg['relative_paths'].runtime_config) {
        $cfg['relative_paths'].runtime_config = ([string]$cfg['relative_paths'].runtime_config).Replace('bugworld-runtime.json', 'bugworld_runtime.json')
    }
    $cfgDir = Split-Path -Parent $cfgPath
    # Dashboard/tutorials hrefs relative to the SELF pair's workspace
    # (flat layout: pair 1 at <root>\dbug\workspace, pair k>1 at
    # <root>\bugworld_project_{k-1}\dbug\workspace). Each instance is
    # cloned so the caller's list stays reusable for the next pair.
    $selfInstances = @()
    foreach ($instance in $Instances) {
        $entry = [ordered]@{}
        foreach ($key in $instance.Keys) { $entry[$key] = $instance[$key] }
        $targetPair = 1
        if ($entry['pair_index']) { $targetPair = [int]$entry['pair_index'] }
        if ($targetPair -eq $SelfPairIndex) {
            $entry['dashboard_href'] = 'dashboard.html'
            $entry['tutorials_href'] = 'tutorials.html'
        } elseif ($SelfPairIndex -le 1) {
            $entry['dashboard_href'] = "../../bugworld_project_$($targetPair - 1)/dbug/workspace/dashboard.html"
            $entry['tutorials_href'] = "../../bugworld_project_$($targetPair - 1)/dbug/workspace/tutorials.html"
        } elseif ($targetPair -le 1) {
            $entry['dashboard_href'] = '../../../dbug/workspace/dashboard.html'
            $entry['tutorials_href'] = '../../../dbug/workspace/tutorials.html'
        } else {
            $entry['dashboard_href'] = "../../../bugworld_project_$($targetPair - 1)/dbug/workspace/dashboard.html"
            $entry['tutorials_href'] = "../../../bugworld_project_$($targetPair - 1)/dbug/workspace/tutorials.html"
        }
        $selfInstances += $entry
    }
    $cfg['instances'] = $selfInstances
    $json = $cfg | ConvertTo-Json -Depth 6
    [System.IO.File]::WriteAllText($cfgPath, $json, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $cfgDir 'bugworld-runtime.js'), "window.BUGWORLD_RUNTIME = $json;`n", (New-Object System.Text.UTF8Encoding($false)))
    if ($legacyRuntimePath -and (Test-Path -LiteralPath $legacyRuntimePath)) { Remove-Item -LiteralPath $legacyRuntimePath -Force -ErrorAction SilentlyContinue }
    Remove-LegacyWorkspaceConfig -WorkspaceDir $wsDir
    # The JS mirror name is explicit: bugworld_runtime.json
    # (snake_case) mirrors to bugworld-runtime.js (hyphenated); it is
    # never derived by merely swapping the extension.
    $runtimeRelJs = ($cfgPath.Substring($wsDir.Length).TrimStart('\') -replace '\\', '/') -replace 'bugworld[_-]runtime\.json$', 'bugworld-runtime.js'
    $page = @'
<!DOCTYPE html>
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
    +"<p><a href=\\""+esc(i.dashboard_href)+"\\">Open dashboard</a>"+(i.tutorials_href?" &middot; <a href=\\""+esc(i.tutorials_href)+"\\">Tutorials</a>":"")+"</p></section>";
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
'@
    $page = $page.Replace('__BUGWORLD_RUNTIME_JS__', $runtimeRelJs)
    [System.IO.File]::WriteAllText($IndexPath, $page, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "Index page built: $IndexPath ($($Instances.Count) dashboard(s) in runtime config $cfgPath; Option B path $runtimeRelJs baked in)"
}


function Assert-RelativePageLinks {
    param([string[]]$WorkspaceDirs, [string[]]$IndexHrefs = @())
    # B07 build-time link check (parity: check_page_links in the .sh):
    # every relative STATIC href/src in the index/dashboard/tutorials
    # triangle (and every *_href/siblingHref recorded in the runtime
    # config) must resolve to a file that exists, relative to the page
    # itself - so a renamed/nested/transplanted project keeps working
    # and a wrong link is loud, never a silent 404.
    # $IndexHrefs is parallel to $WorkspaceDirs: 'index.html' for
    # every pair (index beside dashboard/tutorials in every
    # workspace, memory-wall rule 2026-12-21). Missing
    # index/dashboard/tutorials is a failure, never silently skipped.
    # Only static markup attributes are validated: <script> blocks are
    # stripped first, so JS string concatenation / template fragments
    # such as href="'+CFG.siblingHref+'" are never mistaken for links
    # (their runtime values are checked via the runtime config below).
    # ALL workspaces are checked and every failure reported before
    # this fails the install (exit 1, like the .sh).
    $checked = 0
    $broken = @()
    for ($w = 0; $w -lt $WorkspaceDirs.Count; $w++) {
        $wsDir = $WorkspaceDirs[$w]
        $indexHref = 'index.html'
        if ($w -lt $IndexHrefs.Count -and -not [string]::IsNullOrWhiteSpace($IndexHrefs[$w])) { $indexHref = $IndexHrefs[$w] }
        $localIndex = ($indexHref -eq 'index.html')
        $triangle = @{
            'index.html' = @('dashboard.html', 'tutorials.html')
            'dashboard.html' = @($indexHref, 'tutorials.html')
            'tutorials.html' = @($indexHref, 'dashboard.html')
        }
        $pageNames = @('dashboard.html', 'tutorials.html')
        if ($localIndex) { $pageNames = @('index.html') + $pageNames }
        foreach ($pageName in $pageNames) {
            $pagePath = Join-Path $wsDir $pageName
            if (-not (Test-Path -LiteralPath $pagePath)) {
                $broken += "$pagePath : missing"
                continue
            }
            $html = [System.IO.File]::ReadAllText($pagePath)
            # Static markup only: drop script BODIES but keep the
            # opening tag, so a baked <script src="sessions/...">
            # (Option B) is link-checked like any other static src.
            $static = [regex]::Replace($html, '(?is)(<script\b[^>]*>).*?</script\s*>', '$1')
            foreach ($need in $triangle[$pageName]) {
                if (($static -notlike "*href=`"$need`"*") -and ($static -notlike "*href='$need'*")) {
                    $broken += "$pagePath : triangle link to $need missing"
                }
            }
            foreach ($match in [regex]::Matches($static, "(?:href|src)\s*=\s*""([^""]*)""|(?:href|src)\s*=\s*'([^']*)'")) {
                $href = $match.Groups[1].Value
                if ([string]::IsNullOrEmpty($href)) { $href = $match.Groups[2].Value }
                if ([string]::IsNullOrWhiteSpace($href)) { continue }
                if ($href -match '^(https?:|mailto:|data:|#|javascript:)') { continue }
                # Defence in depth: JS concatenation/template fragment.
                if ($href.Contains("'") -or $href.Contains('${') -or $href.Contains('{{')) { continue }
                if ($href -match '^(/|file:|[A-Za-z]:[\\/])') {
                    $broken += "$pagePath -> $href (absolute href; PSP: sibling pages are relative)"
                    continue
                }
                $hrefPath = (($href -split '#')[0] -split '\?')[0]
                if ([string]::IsNullOrWhiteSpace($hrefPath)) { continue }
                $checked++
                $resolved = [System.IO.Path]::GetFullPath((Join-Path $wsDir $hrefPath.Replace('/', '\')))
                if (-not (Test-Path -LiteralPath $resolved)) {
                    $broken += "$pagePath -> $href (missing: $resolved)"
                }
            }
        }
        $cfgPath = Find-RuntimeConfigPath -WorkspaceDir $wsDir
        if ($cfgPath -and (Test-Path -LiteralPath $cfgPath)) {
            $cfgText = [System.IO.File]::ReadAllText($cfgPath)
            foreach ($match in [regex]::Matches($cfgText, '"(?:dashboard_href|tutorials_href|siblingHref)"\s*:\s*"([^"]*)"')) {
                $href = $match.Groups[1].Value
                if ([string]::IsNullOrWhiteSpace($href)) { continue }
                if ($href -match '^(https?:|mailto:|data:|#|javascript:)') { continue }
                if ($href -match '^(/|file:|[A-Za-z]:[\\/])') {
                    $broken += "$cfgPath -> $href (absolute href; PSP: sibling pages are relative)"
                    continue
                }
                $checked++
                $resolved = [System.IO.Path]::GetFullPath((Join-Path $wsDir $href.Replace('/', '\')))
                if (-not (Test-Path -LiteralPath $resolved)) {
                    $broken += "$cfgPath -> $href (missing: $resolved)"
                }
            }
        }
    }
    if ($broken.Count -gt 0) {
        Write-Warn "Page link check FAILED: $($broken.Count) relative link(s) do not resolve:"
        foreach ($entry in $broken) { Write-Host "  LINK CHECK FAILED: $entry" -ForegroundColor Red }
        Write-Fatal 'Page link check failed (see LINK CHECK FAILED lines above). The install remains in place; delete it with delete_ipo_regime.ps1 and retry.'
    }
    Write-Ok "Page link check: $checked static relative index/dashboard/tutorials link(s) verified on disk in $($WorkspaceDirs.Count) workspace(s)."
}

# ---------------------------------------------------------------------------
# Scoped Bugworld port purge (Dbug approved 2026-12-20, after RUN7;
# RUN22.4 / v2.5-draft5 hardening, Love ruling 2026-12-28).
# Scans ONLY Bugworld ports (2004/2005/2026 and 5004/5005/5026 ..
# 5904/5905/5926); acts only on ports this operation needs, so other
# Bugworld installs are reported, never killed. Holder identified by
# PID/name/path/command line/health. Provably ours (command line/path
# inside a Bugworld install, or health signature) is tree-stopped,
# graceful then force. Foreign holder needs typed phrase
# PURGE FOREIGN PROCESS <pid>; PID <= 4 never touched.
# BUGWORLD_PURGE_PORTS overrides scan/act list (test hook).
#
# Hardening: needed ports are probed and reported first, one
# timestamped line per needed port (checking / holder / action /
# finished-free), then the wider canonical scan reports progress port
# by port instead of scanning 33 ports silently. Every phase is named
# (port probe, process identification, health probe, waiting for user
# input, stopping a process, verifying ports free), long waits
# heartbeat, and the whole purge has an overall deadline
# (BUGWORLD_PURGE_TIMEOUT_SECONDS, default 120;
# BUGWORLD_PURGE_HEARTBEAT_SECONDS, default 5;
# BUGWORLD_PURGE_PROBE_TIMEOUT_SECONDS, default 10, caps the netstat
# PID lookup). Existing inner bounds kept: health 2s per path,
# graceful stop wait 5s, verify wait 10s. Listener endpoints come
# from .NET IPGlobalProperties (no module dependency); holder PIDs
# come from a time-bounded netstat run, with per-port
# Get-NetTCPConnection only as a logged fallback. A single OS cmdlet
# call (Get-CimInstance / fallback Get-NetTCPConnection) cannot be
# preempted from inside the script, so each is logged before and
# after with elapsed time and the deadline is enforced immediately
# after it returns. On any bound or refusal it stops in plain words
# naming phase, port, holder if known, and the safe next step. A
# foreign holder is never purged silently.
# PS 5.1 compatible, pure ASCII.
# ---------------------------------------------------------------------------
$Script:PurgeStart = $null
$Script:PurgeDeadline = $null
$Script:PurgeTimeoutSeconds = 120
$Script:PurgeHeartbeatSeconds = 5
$Script:PurgeProbeTimeoutSeconds = 10
$Script:PurgeLastHeartbeat = $null
$Script:PurgeClassCache = @{}
$Script:PurgeHolders = @()
function Write-PurgeLog {
    param([string]$Phase, [string]$Message)
    Write-Host "[$(Get-Date -Format 'yyyy-MM-ddTHH:mm:sszzz')] purge phase=$Phase`: $Message"
}
function Write-PurgeStop {
    param([string]$Phase, [string]$Port, [string]$Holder, [string]$Reason, [string]$NextStep)
    Write-Host "[$(Get-Date -Format 'yyyy-MM-ddTHH:mm:sszzz')] STOPPED: phase=$Phase; port=$Port; holder=$Holder; $Reason Safe next step: $NextStep No foreign holder was purged silently." -ForegroundColor Red
}
function Get-PurgeElapsedSeconds {
    if ($null -eq $Script:PurgeStart) { return 0 }
    return [int][Math]::Floor(((Get-Date) - $Script:PurgeStart).TotalSeconds)
}
function Get-PurgeRemainingSeconds {
    if ($null -eq $Script:PurgeDeadline) { return $Script:PurgeTimeoutSeconds }
    return [int][Math]::Ceiling(($Script:PurgeDeadline - (Get-Date)).TotalSeconds)
}
function Test-PurgeDeadlineExceeded {
    param([string]$Phase, [string]$Port, [string]$Holder)
    if ($null -ne $Script:PurgeDeadline -and (Get-Date) -ge $Script:PurgeDeadline) {
        Write-PurgeStop -Phase $Phase -Port $Port -Holder $Holder `
            -Reason "the overall port-purge deadline of $($Script:PurgeTimeoutSeconds)s was reached after $(Get-PurgeElapsedSeconds)s, so the purge stopped instead of waiting silently." `
            -NextStep "check the holder named above (if any), stop it yourself only if you recognise it, then rerun; or rerun with BUGWORLD_PURGE_TIMEOUT_SECONDS set higher if the machine is simply slow."
        return $true
    }
    return $false
}
function Write-PurgeHeartbeat {
    param([string]$Phase, [string]$Port, [string]$Holder, [string]$Message)
    $now = Get-Date
    if ($null -eq $Script:PurgeLastHeartbeat -or ($now - $Script:PurgeLastHeartbeat).TotalSeconds -ge $Script:PurgeHeartbeatSeconds) {
        $Script:PurgeLastHeartbeat = $now
        Write-PurgeLog -Phase $Phase -Message "heartbeat after $(Get-PurgeElapsedSeconds)s (deadline $($Script:PurgeTimeoutSeconds)s); port=$Port; holder=$Holder; $Message"
    }
}
function Get-BugworldCanonicalPorts {
    if (-not [string]::IsNullOrWhiteSpace($env:BUGWORLD_PURGE_PORTS)) {
        return @($env:BUGWORLD_PURGE_PORTS -split '[, ]+' | Where-Object { $_ -match '^\d+$' } | ForEach-Object { [int]$_ })
    }
    $ports = @(2004, 2005, 2026)
    foreach ($basePort in @(5000,5100,5200,5300,5400,5500,5600,5700,5800,5900)) {
        $ports += @(($basePort + 4), ($basePort + 5), ($basePort + 26))
    }
    return $ports
}
function Get-PurgeNetstatPids {
    # Time-bounded netstat run: map "address:port" -> pid for LISTENING
    # sockets. Returns $null when netstat cannot answer in time.
    $timeoutSeconds = [Math]::Min($Script:PurgeProbeTimeoutSeconds, [Math]::Max(1, (Get-PurgeRemainingSeconds)))
    $tmpOut = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "bugworld-purge-netstat-$PID.txt")
    $tmpErr = "$tmpOut.err"
    Write-PurgeLog -Phase 'port probe' -Message "identifying holder PIDs with netstat -ano -p TCP (bounded wait ${timeoutSeconds}s)."
    $proc = $null
    try {
        $proc = Start-Process -FilePath 'netstat' -ArgumentList @('-ano', '-p', 'TCP') `
            -RedirectStandardOutput $tmpOut -RedirectStandardError $tmpErr `
            -WindowStyle Hidden -PassThru -ErrorAction Stop
        if (-not $proc.WaitForExit($timeoutSeconds * 1000)) {
            try { $proc.Kill() } catch { }
            Write-PurgeLog -Phase 'port probe' -Message "netstat did not finish within ${timeoutSeconds}s and was stopped; falling back to per-port Get-NetTCPConnection for occupied ports only."
            return $null
        }
        $map = @{}
        foreach ($line in @(Get-Content -LiteralPath $tmpOut -ErrorAction SilentlyContinue)) {
            if ($line -notmatch 'LISTENING') { continue }
            $fields = @($line.Trim() -split '\s+')
            if ($fields.Count -lt 5) { continue }
            $local = $fields[1]
            $ownerPid = 0
            if ([int]::TryParse($fields[$fields.Count - 1], [ref]$ownerPid)) {
                $map[$local] = $ownerPid
            }
        }
        Write-PurgeLog -Phase 'port probe' -Message "netstat finished; $($map.Count) listening socket(s) mapped to PIDs."
        return $map
    } catch {
        Write-PurgeLog -Phase 'port probe' -Message "netstat could not run ($($_.Exception.Message)); falling back to per-port Get-NetTCPConnection for occupied ports only."
        return $null
    } finally {
        Remove-Item -LiteralPath $tmpOut, $tmpErr -Force -ErrorAction SilentlyContinue
    }
}
function Get-PurgeListeners {
    # Probes the given ports; sets $Script:PurgeHolders to holder
    # records (port/address/pid). Returns $true probed, $false on
    # deadline or probe error (STOPPED already printed). An unknown
    # port state is never treated as free.
    param([int[]]$Ports, [string]$Label)
    $Script:PurgeHolders = @()
    $endpoints = $null
    $probeStart = Get-Date
    Write-PurgeLog -Phase 'port probe' -Message "$Label probe: reading listening TCP endpoints from .NET IPGlobalProperties (no module dependency)."
    try {
        $endpoints = @([System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners())
        Write-PurgeLog -Phase 'port probe' -Message "$Label probe: endpoint list read in $([int]((Get-Date) - $probeStart).TotalMilliseconds)ms; $($endpoints.Count) listening endpoint(s) on this machine."
    } catch {
        Write-PurgeLog -Phase 'port probe' -Message "$Label probe: .NET endpoint list failed ($($_.Exception.Message)); falling back to Get-NetTCPConnection per port, each logged."
        $endpoints = $null
    }
    if (Test-PurgeDeadlineExceeded -Phase 'port probe' -Port "$($Ports[0])" -Holder 'unknown') { return $false }
    $matched = @()
    if ($null -ne $endpoints) {
        foreach ($port in $Ports) {
            foreach ($endpoint in $endpoints) {
                if ($endpoint.Port -eq $port) {
                    $matched += [ordered]@{ port = $port; address = "$($endpoint.Address)"; pid = 0 }
                }
            }
        }
        if ($matched.Count -gt 0) {
            $pidMap = Get-PurgeNetstatPids
            if (Test-PurgeDeadlineExceeded -Phase 'port probe' -Port "$($matched[0].port)" -Holder 'unknown') { return $false }
            foreach ($holder in $matched) {
                $key = "$($holder.address):$($holder.port)"
                if ($holder.address -eq '::1') { $key = "[::1]:$($holder.port)" }
                if ($null -ne $pidMap -and $pidMap.ContainsKey($key)) {
                    $holder.pid = [int]$pidMap[$key]
                } else {
                    # Logged fallback for this occupied port only.
                    Write-PurgeLog -Phase 'port probe' -Message "port $($holder.port): PID not in netstat map; asking Get-NetTCPConnection for this port only."
                    $callStart = Get-Date
                    foreach ($connection in @(Get-NetTCPConnection -LocalPort $holder.port -State Listen -ErrorAction SilentlyContinue)) {
                        if ("$($connection.LocalAddress)" -eq $holder.address) {
                            $holder.pid = [int]$connection.OwningProcess
                        }
                    }
                    Write-PurgeLog -Phase 'port probe' -Message "port $($holder.port): Get-NetTCPConnection returned in $([int]((Get-Date) - $callStart).TotalMilliseconds)ms; holder PID $($holder.pid)."
                    if (Test-PurgeDeadlineExceeded -Phase 'port probe' -Port "$($holder.port)" -Holder "PID $($holder.pid)") { return $false }
                }
            }
        }
    } else {
        $index = 0
        foreach ($port in $Ports) {
            $index++
            Write-PurgeLog -Phase 'port probe' -Message "$Label probe: checking port $port ($index of $($Ports.Count)) with Get-NetTCPConnection."
            $callStart = Get-Date
            foreach ($connection in @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)) {
                $matched += [ordered]@{ port = $port; address = "$($connection.LocalAddress)"; pid = [int]$connection.OwningProcess }
            }
            Write-PurgeLog -Phase 'port probe' -Message "$Label probe: port $port checked in $([int]((Get-Date) - $callStart).TotalMilliseconds)ms."
            if (Test-PurgeDeadlineExceeded -Phase 'port probe' -Port "$port" -Holder 'unknown') { return $false }
        }
    }
    $Script:PurgeHolders = @($matched)
    return $true
}
function Get-PurgeProcessInfo {
    param([int]$ProcessId, [int]$Port)
    $name = ''; $commandLine = ''; $exePath = ''
    Write-PurgeLog -Phase 'process identification' -Message "port $Port holder PID $ProcessId`: asking CIM for name, executable path and command line."
    $callStart = Get-Date
    try {
        $cim = Get-CimInstance Win32_Process -Filter "ProcessId = $ProcessId" -ErrorAction SilentlyContinue
        if ($null -ne $cim) { $name = "$($cim.Name)"; $commandLine = "$($cim.CommandLine)"; $exePath = "$($cim.ExecutablePath)" }
    } catch { }
    Write-PurgeLog -Phase 'process identification' -Message "port $Port holder PID $ProcessId`: CIM answered in $([int]((Get-Date) - $callStart).TotalMilliseconds)ms; process '$name', exe '$exePath', command line: $commandLine"
    if ([string]::IsNullOrWhiteSpace($name)) {
        $proc = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
        if ($null -ne $proc) { $name = $proc.ProcessName; try { $exePath = $proc.Path } catch { } }
        Write-PurgeLog -Phase 'process identification' -Message "port $Port holder PID $ProcessId`: CIM name empty; Get-Process fallback name '$name', exe '$exePath'."
    }
    return [ordered]@{ pid = $ProcessId; name = $name; command_line = $commandLine; exe_path = $exePath }
}
function Test-PurgeHealthSignature {
    param([int]$Port, [int]$ProcessId)
    $timeoutSeconds = [Math]::Min(2, [Math]::Max(1, (Get-PurgeRemainingSeconds)))
    Write-PurgeLog -Phase 'health probe' -Message "port $Port holder PID $ProcessId`: path does not prove Bugworld; probing http://127.0.0.1:$Port/bughub/v1/health then /health (${timeoutSeconds}s bound per path)."
    foreach ($path in @('/bughub/v1/health', '/health')) {
        try {
            $health = Invoke-RestMethod -Uri "http://127.0.0.1:$Port$path" -TimeoutSec $timeoutSeconds -UseBasicParsing -ErrorAction Stop
        } catch {
            Write-PurgeLog -Phase 'health probe' -Message "port $Port holder PID $ProcessId`: $path did not answer as Bugworld health ($($_.Exception.Message))."
            continue
        }
        $service = "$($health.service)"
        if ($service -eq 'bughub-orchestrator' -and -not [string]::IsNullOrWhiteSpace("$($health.bughub_root)")) {
            Write-PurgeLog -Phase 'health probe' -Message "port $Port holder PID $ProcessId`: Bugworld health signature matched (bughub-orchestrator, root $($health.bughub_root))."
            return $true
        }
        if ($service -like 'activate-*-node' -and "$($health.pid)" -eq "$ProcessId") {
            Write-PurgeLog -Phase 'health probe' -Message "port $Port holder PID $ProcessId`: Bugworld health signature matched ($service, pid $ProcessId)."
            return $true
        }
        Write-PurgeLog -Phase 'health probe' -Message "port $Port holder PID $ProcessId`: $path answered but service '$service' is not a Bugworld signature for this PID."
    }
    Write-PurgeLog -Phase 'health probe' -Message "port $Port holder PID $ProcessId`: no Bugworld health signature; treating as foreign unless you confirm by typed phrase."
    return $false
}
function Get-PurgeClassification {
    # Returns ordered ours/proof/info, or $null on deadline.
    param([int]$ProcessId, [int]$Port, [string]$Address)
    $key = "${ProcessId}:$Port"
    if ($Script:PurgeClassCache.ContainsKey($key)) {
        $cached = $Script:PurgeClassCache[$key]
        Write-PurgeLog -Phase 'process identification' -Message "port $Port holder PID $ProcessId`: classification reused ($(if ($cached.ours) { 'provably Bugworld' } else { 'not provably Bugworld' }))."
        return $cached
    }
    Write-PurgeLog -Phase 'process identification' -Message "port $Port`: identifying holder PID $ProcessId listening on ${Address}:$Port."
    $info = Get-PurgeProcessInfo -ProcessId $ProcessId -Port $Port
    if (Test-PurgeDeadlineExceeded -Phase 'process identification' -Port "$Port" -Holder "PID $ProcessId") { return $null }
    $ours = $false; $proof = 'no Bugworld path or health signature'
    if (($info.command_line -match '[\\/]\.bughub[\\/]|[\\/]dbug[\\/]|bugworld_project') -or
        ($info.exe_path -match '[\\/]\.bughub[\\/]|[\\/]dbug[\\/]|bugworld_project')) {
        $ours = $true; $proof = 'command line/path inside a Bugworld install'
        Write-PurgeLog -Phase 'process identification' -Message "port $Port holder PID $ProcessId`: provably Bugworld ($proof); no health probe needed."
    } elseif (Test-PurgeHealthSignature -Port $Port -ProcessId $ProcessId) {
        $ours = $true; $proof = 'Bugworld health signature'
    }
    if (Test-PurgeDeadlineExceeded -Phase 'health probe' -Port "$Port" -Holder "PID $ProcessId") { return $null }
    $result = [ordered]@{ ours = $ours; proof = $proof; info = $info }
    $Script:PurgeClassCache[$key] = $result
    return $result
}
function Read-PurgePhrase {
    # Returns the typed line, or $null when the deadline stopped the
    # wait (STOPPED already printed). Empty string means refusal.
    param([int]$ProcessId, [int]$Port)
    Write-PurgeLog -Phase 'waiting for user input' -Message "port $Port holder PID $ProcessId is FOREIGN. It will NOT be stopped unless you type exactly: PURGE FOREIGN PROCESS $ProcessId"
    Write-PurgeLog -Phase 'waiting for user input' -Message "type the words and press Enter, or press Enter alone to stop safely. Waiting up to the purge deadline ($($Script:PurgeTimeoutSeconds)s overall; $(Get-PurgeRemainingSeconds)s left); heartbeat every $($Script:PurgeHeartbeatSeconds)s."
    if ([Console]::IsInputRedirected) {
        $phrase = (Read-Host 'Type the words, or press Enter to stop safely').Trim()
        if (Test-PurgeDeadlineExceeded -Phase 'waiting for user input' -Port "$Port" -Holder "PID $ProcessId") { return $null }
        return $phrase
    }
    Write-Host 'Type the words, or press Enter to stop safely: ' -NoNewline
    $builder = New-Object System.Text.StringBuilder
    while ($true) {
        if ([Console]::KeyAvailable) {
            $key = [Console]::ReadKey($true)
            if ($key.Key -eq [ConsoleKey]::Enter) {
                Write-Host ''
                return $builder.ToString().Trim()
            } elseif ($key.Key -eq [ConsoleKey]::Backspace) {
                if ($builder.Length -gt 0) {
                    [void]$builder.Remove($builder.Length - 1, 1)
                    Write-Host "`b `b" -NoNewline
                }
            } elseif (-not [char]::IsControl($key.KeyChar)) {
                [void]$builder.Append($key.KeyChar)
                Write-Host $key.KeyChar -NoNewline
            }
        } else {
            Start-Sleep -Milliseconds 200
        }
        if (Test-PurgeDeadlineExceeded -Phase 'waiting for user input' -Port "$Port" -Holder "PID $ProcessId") {
            Write-Host ''
            return $null
        }
        Write-PurgeHeartbeat -Phase 'waiting for user input' -Port "$Port" -Holder "PID $ProcessId" `
            -Message 'still waiting for you to type the foreign-holder phrase or press Enter to stop safely.'
    }
}
function Stop-PurgeProcessTree {
    # Returns 'stopped', 'failed' or 'deadline'.
    param([int]$ProcessId, [int]$Port)
    Write-PurgeLog -Phase 'process identification' -Message "port $Port`: identifying descendants of holder PID $ProcessId before stopping its tree (CIM process list)."
    $callStart = Get-Date
    $all = @()
    try { $all = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue) } catch { }
    Write-PurgeLog -Phase 'process identification' -Message "port $Port holder PID $ProcessId`: CIM process list answered in $([int]((Get-Date) - $callStart).TotalMilliseconds)ms; $($all.Count) process(es) listed."
    if (Test-PurgeDeadlineExceeded -Phase 'process identification' -Port "$Port" -Holder "PID $ProcessId") { return 'deadline' }
    $tree = @($ProcessId); $frontier = @($ProcessId)
    while ($frontier.Count -gt 0) {
        $next = @()
        foreach ($proc in $all) {
            if (($frontier -contains [int]$proc.ParentProcessId) -and ($tree -notcontains [int]$proc.ProcessId) -and ([int]$proc.ProcessId -gt 4)) {
                $tree += [int]$proc.ProcessId; $next += [int]$proc.ProcessId
            }
        }
        $frontier = $next
    }
    Write-PurgeLog -Phase 'stopping a process' -Message "port $Port`: stopping process tree: $($tree -join ', ') (graceful first, 5s bound, then force)."
    for ($i = $tree.Count - 1; $i -ge 0; $i--) { Stop-Process -Id $tree[$i] -ErrorAction SilentlyContinue }
    $waited = 0
    while ((Get-Process -Id $ProcessId -ErrorAction SilentlyContinue) -and ($waited -lt 5)) {
        if (Test-PurgeDeadlineExceeded -Phase 'stopping a process' -Port "$Port" -Holder "PID $ProcessId") { return 'deadline' }
        Write-PurgeHeartbeat -Phase 'stopping a process' -Port "$Port" -Holder "PID $ProcessId" `
            -Message "waiting for the holder to stop gracefully (${waited}s of 5s)."
        Start-Sleep -Seconds 1; $waited++
    }
    foreach ($treePid in $tree) {
        if (Get-Process -Id $treePid -ErrorAction SilentlyContinue) {
            Write-PurgeLog -Phase 'stopping a process' -Message "port $Port`: holder tree PID $treePid still alive after graceful wait; forcing stop."
            Stop-Process -Id $treePid -Force -ErrorAction SilentlyContinue
        }
    }
    if (Get-Process -Id $ProcessId -ErrorAction SilentlyContinue) {
        Write-PurgeHeartbeat -Phase 'stopping a process' -Port "$Port" -Holder "PID $ProcessId" -Message 'waiting 1s after forced stop.'
        Start-Sleep -Seconds 1
    }
    if (Get-Process -Id $ProcessId -ErrorAction SilentlyContinue) {
        Write-PurgeLog -Phase 'stopping a process' -Message "port $Port`: holder PID $ProcessId is still alive after graceful + forced stop."
        return 'failed'
    }
    Write-PurgeLog -Phase 'stopping a process' -Message "port $Port`: holder PID $ProcessId stopped."
    return 'stopped'
}
function Invoke-BugworldPortPurge {
    param([int[]]$NeededPorts)
    $timeoutValue = 120; $heartbeatValue = 5; $probeValue = 10
    if (-not [string]::IsNullOrWhiteSpace($env:BUGWORLD_PURGE_TIMEOUT_SECONDS)) {
        if (-not [int]::TryParse($env:BUGWORLD_PURGE_TIMEOUT_SECONDS, [ref]$timeoutValue) -or $timeoutValue -lt 1) {
            $Script:PurgeStart = Get-Date; $Script:PurgeDeadline = $Script:PurgeStart
            Write-PurgeStop -Phase 'configuration' -Port 'unknown' -Holder 'unknown' `
                -Reason "BUGWORLD_PURGE_TIMEOUT_SECONDS='$($env:BUGWORLD_PURGE_TIMEOUT_SECONDS)' is not a positive whole number of seconds." `
                -NextStep 'unset it for the 120s default or set a positive whole number, then rerun.'
            return $false
        }
    }
    if ([int]::TryParse($env:BUGWORLD_PURGE_HEARTBEAT_SECONDS, [ref]$heartbeatValue) -and $heartbeatValue -ge 1) {
        $Script:PurgeHeartbeatSeconds = $heartbeatValue
    } else { $Script:PurgeHeartbeatSeconds = 5 }
    if ([int]::TryParse($env:BUGWORLD_PURGE_PROBE_TIMEOUT_SECONDS, [ref]$probeValue) -and $probeValue -ge 1) {
        $Script:PurgeProbeTimeoutSeconds = $probeValue
    } else { $Script:PurgeProbeTimeoutSeconds = 10 }
    $Script:PurgeTimeoutSeconds = $timeoutValue
    $Script:PurgeStart = Get-Date
    $Script:PurgeDeadline = $Script:PurgeStart.AddSeconds($timeoutValue)
    $Script:PurgeLastHeartbeat = $Script:PurgeStart
    $Script:PurgeClassCache = @{}
    $canonicalPorts = @(Get-BugworldCanonicalPorts)
    if (-not [string]::IsNullOrWhiteSpace($env:BUGWORLD_PURGE_PORTS)) { $NeededPorts = $canonicalPorts }
    $widerPorts = @($canonicalPorts | Where-Object { $NeededPorts -notcontains $_ })
    Write-PurgeLog -Phase 'port probe' -Message "scoped Bugworld port purge started; deadline ${timeoutValue}s, heartbeat $($Script:PurgeHeartbeatSeconds)s. Acting only on ports this operation needs: $($NeededPorts -join ' ')"
    # Needed ports first, one checking line per port.
    foreach ($port in $NeededPorts) {
        Write-PurgeLog -Phase 'port probe' -Message "port $port`: checking who holds it."
    }
    if (-not (Get-PurgeListeners -Ports $NeededPorts -Label 'needed-port')) { return $false }
    $holders = @($Script:PurgeHolders)
    foreach ($port in $NeededPorts) {
        $portHolders = @($holders | Where-Object { $_.port -eq $port })
        if ($portHolders.Count -eq 0) {
            Write-PurgeLog -Phase 'port probe' -Message "port $port`: no holder found; free on loopback so far."
        } else {
            foreach ($holder in $portHolders) {
                Write-PurgeLog -Phase 'port probe' -Message "port $port`: holder PID $($holder.pid) listening on $($holder.address):$port."
            }
        }
    }
    if (Test-PurgeDeadlineExceeded -Phase 'port probe' -Port 'unknown' -Holder 'unknown') { return $false }
    # Wider canonical scan with per-port progress; other installs are
    # reported, never killed.
    $widerHolders = @()
    if ($widerPorts.Count -gt 0) {
        Write-PurgeLog -Phase 'port probe' -Message "wider Bugworld scan: checking $($widerPorts.Count) other canonical port(s) for reporting only (never acted on): $($widerPorts -join ' ')"
        $widerStart = Get-PurgeElapsedSeconds
        $index = 0
        foreach ($port in $widerPorts) {
            $index++
            Write-PurgeLog -Phase 'port probe' -Message "wider Bugworld scan: port $port ($index of $($widerPorts.Count)): checking."
            if (Test-PurgeDeadlineExceeded -Phase 'port probe' -Port "$port" -Holder 'unknown') { return $false }
        }
        if (-not (Get-PurgeListeners -Ports $widerPorts -Label 'wider-scan')) { return $false }
        $widerHolders = @($Script:PurgeHolders)
        Write-PurgeLog -Phase 'port probe' -Message "wider Bugworld scan finished in $((Get-PurgeElapsedSeconds) - $widerStart)s; holder line(s) on other ports: $($widerHolders.Count)."
        foreach ($holder in $widerHolders) {
            Write-PurgeLog -Phase 'port probe' -Message "info: port $($holder.port) holder PID $($holder.pid) on $($holder.address):$($holder.port) is not needed by this operation; left alone."
        }
    }
    # Pass 1: confirm every foreign holder BEFORE stopping anything.
    $confirmedForeign = @()
    foreach ($holder in $holders) {
        if ($holder.address -notin @('127.0.0.1', '::1')) { continue }
        if ($holder.pid -le 4 -or $holder.pid -eq $PID) { continue }
        $classification = Get-PurgeClassification -ProcessId $holder.pid -Port $holder.port -Address $holder.address
        if ($null -eq $classification) { return $false }
        if (-not $classification.ours) {
            $phrase = Read-PurgePhrase -ProcessId $holder.pid -Port $holder.port
            if ($null -eq $phrase) { return $false }
            if ($phrase -ne "PURGE FOREIGN PROCESS $($holder.pid)") {
                Write-PurgeStop -Phase 'waiting for user input' -Port "$($holder.port)" -Holder "PID $($holder.pid)" `
                    -Reason 'the foreign holder was not confirmed by the exact typed phrase, so it was not purged and no holders were stopped.' `
                    -NextStep "stop that process yourself if you recognise it, or rerun and type PURGE FOREIGN PROCESS $($holder.pid) exactly."
                return $false
            }
            Write-PurgeLog -Phase 'waiting for user input' -Message "port $($holder.port) holder PID $($holder.pid): foreign-holder purge confirmed by typed phrase."
            $confirmedForeign += $holder.pid
        }
    }
    # Pass 2: act on needed-port holders only.
    $purged = @()
    foreach ($holder in $holders) {
        if ($holder.address -notin @('127.0.0.1', '::1')) {
            Write-PurgeLog -Phase 'port probe' -Message "port $($holder.port): non-loopback listener $($holder.address):$($holder.port) PID $($holder.pid); action: not touched."
            continue
        }
        if ($holder.pid -le 0) {
            Write-PurgeStop -Phase 'process identification' -Port "$($holder.port)" -Holder 'unknown (PID could not be identified)' `
                -Reason 'the port is held by a process whose PID could not be identified, so it cannot be proven Bugworld or safely purged.' `
                -NextStep "identify it with Get-NetTCPConnection -LocalPort $($holder.port) -State Listen, stop it yourself only if you recognise it, then rerun."
            return $false
        }
        if ($holder.pid -le 4 -or $holder.pid -eq $PID) {
            Write-PurgeStop -Phase 'process identification' -Port "$($holder.port)" -Holder "PID $($holder.pid)" `
                -Reason 'the holder is protected (PID <= 4 or this script) and is never purged.' `
                -NextStep 'choose different ports or stop the owning service through its own controls, then rerun.'
            return $false
        }
        $classification = Get-PurgeClassification -ProcessId $holder.pid -Port $holder.port -Address $holder.address
        if ($null -eq $classification) { return $false }
        if ($classification.ours) {
            Write-PurgeLog -Phase 'stopping a process' -Message "port $($holder.port) holder PID $($holder.pid): provably Bugworld ($($classification.proof)); action: purging."
        } elseif ($confirmedForeign -contains $holder.pid) {
            Write-PurgeLog -Phase 'stopping a process' -Message "port $($holder.port) holder PID $($holder.pid): foreign holder confirmed by typed phrase in pass 1; action: purging."
        } else {
            Write-PurgeStop -Phase 'waiting for user input' -Port "$($holder.port)" -Holder "PID $($holder.pid)" `
                -Reason 'the foreign holder was not confirmed by typed phrase, so it was not purged.' `
                -NextStep "rerun and type PURGE FOREIGN PROCESS $($holder.pid) exactly, or stop it yourself if you recognise it."
            return $false
        }
        $stopResult = Stop-PurgeProcessTree -ProcessId $holder.pid -Port $holder.port
        if ($stopResult -eq 'deadline') { return $false }
        if ($stopResult -ne 'stopped') {
            Write-PurgeStop -Phase 'stopping a process' -Port "$($holder.port)" -Holder "PID $($holder.pid)" `
                -Reason 'the holder would not stop within the graceful (5s) + forced stop bounds.' `
                -NextStep "check whether PID $($holder.pid) is stuck or owned by another user, stop it through its own controls, then rerun."
            return $false
        }
        $purged += "$($holder.port)/PID$($holder.pid)"
        Write-PurgeLog -Phase 'stopping a process' -Message "port $($holder.port) holder PID $($holder.pid): action finished; verifying the port is free next."
    }
    # Verify needed ports free (10s bound, heartbeat, deadline-capped).
    Write-PurgeLog -Phase 'verifying ports free' -Message "checking needed port(s) are free on loopback: $($NeededPorts -join ' ') (10s bound)."
    $waited = 0; $attempt = 0; $still = @()
    while ($true) {
        $attempt++
        if (-not (Get-PurgeListeners -Ports $NeededPorts -Label 'verify')) { return $false }
        $still = @($Script:PurgeHolders | Where-Object { $_.address -in @('127.0.0.1', '::1') } |
            ForEach-Object { "$($_.port)/PID$($_.pid)" })
        if ($still.Count -eq 0) {
            Write-PurgeLog -Phase 'verifying ports free' -Message "attempt $attempt`: needed port(s) are free on loopback."
            break
        }
        if ($waited -ge 10) {
            Write-PurgeStop -Phase 'verifying ports free' -Port ($still -join ' ') -Holder 'see port/PID list' `
                -Reason "Bugworld port(s) still busy after the 10s verify wait: $($still -join ' ')." `
                -NextStep 'identify the remaining holder(s), stop them only if you recognise them, then rerun.'
            return $false
        }
        Write-PurgeHeartbeat -Phase 'verifying ports free' -Port ($still -join ' ') -Holder 'see port/PID list' `
            -Message "still busy: $($still -join ' '); waiting (${waited}s of 10s)."
        if (Test-PurgeDeadlineExceeded -Phase 'verifying ports free' -Port ($still -join ' ') -Holder 'see port/PID list') { return $false }
        Start-Sleep -Seconds 1; $waited++
    }
    foreach ($port in $NeededPorts) {
        Write-PurgeLog -Phase 'verifying ports free' -Message "port $port`: finished; free on loopback."
    }
    Write-PurgeLog -Phase 'verifying ports free' -Message "purge verified in $(Get-PurgeElapsedSeconds)s: needed Bugworld ports are free on loopback.$(if ($purged.Count -gt 0) { ' Purged: ' + ($purged -join ' ') })"
    return $true
}

function Invoke-ProjectParent {
    if ($Script:ForkMode -ne 'non-root') { return }
    # Hierarchy: look UP from the (possibly renamed) top folder. A root
    # .bughub (<system-drive>\.bughub) or any ancestor pair above it outranks this
    # project; otherwise the top folder's Orchestrator is dominant.
    # Looking INSIDE, bugworld_project_1..9 flat inside marks subsidiaries.
    if ($Script:ScanAuthorityKind -eq 'ambiguous_healthy') {
        Write-Fatal 'Machine scan found multiple healthy scenario-two outers and no healthy root pair, so the port-leasing authority is ambiguous. Nothing has been changed; confirm one with BUGWORLD_CONFIRM_EXISTING_TOP=<path> or tidy up first.'
    }
    $aboveBugHub = Get-AncestorBugHub -PairParent $Script:ProjectRoot -OwnBugHub (Join-Path $Script:ProjectRoot '.bughub')
    # Root/home-root position outranks an ancestor outer elsewhere.
    if ($Script:ScanAuthorityReason -in @('root-position', 'home-root-position') -and -not [string]::IsNullOrWhiteSpace($Script:ScanAuthorityPath) -and ($Script:ScanAuthorityPath -ine $Script:ProjectRoot)) {
        $aboveBugHub = Join-Path $Script:ScanAuthorityPath '.bughub'
        Write-Info "Machine scan: position dominant at $($Script:ScanAuthorityPath) ($($Script:ScanAuthorityReason)) outranks any ancestor; this project will be its subsidiary."
    } elseif ([string]::IsNullOrWhiteSpace($aboveBugHub) -and -not [string]::IsNullOrWhiteSpace($Script:ScanAuthorityPath) -and ($Script:ScanAuthorityPath -ine $Script:ProjectRoot)) {
        $aboveBugHub = Join-Path $Script:ScanAuthorityPath '.bughub'
        Write-Info "Machine scan: existing top at $($Script:ScanAuthorityPath) ($($Script:ScanAuthorityKind), $($Script:ScanAuthorityReason)) is the port-leasing authority; this project will be its subsidiary."
    } elseif ([string]::IsNullOrWhiteSpace($aboveBugHub) -and $Script:ScanAuthorityReason -eq 'stale-only') {
        Write-Warn 'Machine scan found stale Bug World folder(s) (see warnings above); none holds root/home-root position, is running/healthy or user-confirmed, so none is given dominance - this project stands as its own dominant.'
    }
    $topIsDominant = [string]::IsNullOrWhiteSpace($aboveBugHub)
    $dominantBugHub = if ($topIsDominant) { Join-Path $Script:ProjectRoot '.bughub' } else { $aboveBugHub }
    $rankOffset = if ($topIsDominant) { 0 } else { 1 }
    Write-Section 'WHAT WILL HAPPEN - PLEASE READ THIS FIRST'
    Write-Info "Scenario two: $($script:Instances) instance(s) under $($Script:ProjectRoot)"
    Write-Info "Flat layout: $($script:ProjectName) holds .bughub, dbug and bugworld_project_1 .. bugworld_project_$($script:Instances - 1) side by side (not nested)."
    Write-Info 'Each bugworld_project_N folder holds its own .bughub/dbug pair.'
    Write-Info "Ports: pair n unelevated UBI 5005+(n-1)*100, Orchestrator 5000+(n-1)*100+$($Script:OrchYearEnding) (Bugworld $($Script:BugworldYear) ending); DBPA bump +10000 if occupied."
    Write-Info "Username: $UserName (display only). ENV: $Environment. Bugworld $($Script:BugworldYear)."
    if ($topIsDominant) {
        Write-Info "Hierarchy: no root .bughub above, so the Orchestrator in $($script:ProjectName) is the most senior / dominant; sibling project pairs are subsidiaries deferring directly to it, and it leases/releases ports."
    } else {
        Write-Info "Hierarchy: $aboveBugHub sits above this project and is more senior; every pair here is a subsidiary deferring to the dominant, which leases/releases ports."
    }
    Write-Info 'Seniority is declared in each pair''s config at install (Muse proposal, not yet confirmed by Dbug).'
    Write-Host ''
    Write-Host 'If you are happy with the plan above, type exactly this and press Enter:'
    if (-not (Confirm-TypedPhrase -Phrase 'INITIALIZE IPO REGIME')) {
        # Truthful (B05): validation created nothing and the stale-folder
        # offer has not run yet, so this claim is verified by construction.
        Write-Fatal 'Those words did not match after 3 attempts, so nothing has been changed. If you meant to go ahead, run the installer again and type exactly: INITIALIZE IPO REGIME'
    }
    # Only now, after the typed confirmation, may anything change.
    $purgePorts = @()
    for ($lvl = 0; $lvl -lt $script:Instances; $lvl++) {
        $purgePorts += @((5004 + $lvl * 100), (5005 + $lvl * 100), (5000 + $lvl * 100 + $Script:OrchYearEnding))
    }
    if (-not (Invoke-BugworldPortPurge -NeededPorts $purgePorts)) {
        Write-Fatal 'Scoped Bugworld port purge did not clear the ports this install needs. No install was started.'
    }
    Invoke-OfferDeleteStaleFolders -Target $Script:ProjectRoot
    $hostExe = (Get-Process -Id $PID).Path
    if ([string]::IsNullOrWhiteSpace($hostExe)) { $hostExe = 'pwsh' }
    if ([string]::IsNullOrWhiteSpace($PSCommandPath)) {
        Write-Fatal 'This script must be run as a file (pwsh -File ...) so it can invoke itself per instance. Nothing has been changed.'
    }
    $parent = $Script:ProjectRoot
    $previousParent = ''
    $allRunningServers = @()
    $manifestParents = @()
    $indexInstances = @()
    $hierarchyPairs = @()
    for ($level = 0; $level -lt $script:Instances; $level++) {
        $pair = $level + 1
        $ubiRequested = 5005 + $level * 100
        $uciRequested = 5004 + $level * 100
        $orchRequested = 5000 + $level * 100 + $Script:OrchYearEnding
        $ubi = Resolve-DbpaPort -Port $ubiRequested -Label "pair $pair unelevated UBI"
        # Child derives unelevated UCI as UbiPort - 1 (ending 04), so
        # the bound UCI port recorded below is $ubi - 1, exactly as
        # the index/manifest records already assume.
        $uci = $ubi - 1
        $orch = Resolve-DbpaPort -Port $orchRequested -Label "pair $pair Orchestrator"
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
        Write-Section "Instance $pair of $($script:Instances): $parent (UBI $ubi, Orchestrator $orch)"
        $nowArg = if ([string]::IsNullOrWhiteSpace($NowUtc)) { (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') } else { $NowUtc }
        $hierarchyRole = if (($level -eq 0) -and $topIsDominant) { 'dominant' } else { 'subsidiary' }
        $defersTo = if ($level -eq 0) { $aboveBugHub } else { Join-Path $Script:ProjectRoot '.bughub' }
        $seniorityRank = $level + $rankOffset
        # RUN5 fix (PC1 2026-12-20): Windows PowerShell 5.1 drops
        # empty-string arguments when invoking a native process, so
        # '-DefersTo', '' collapsed to a bare -DefersTo and the child
        # died with "Missing an argument for parameter 'DefersTo'"
        # (scenario two, dominant top pair defers to nobody). Optional
        # string parameters are therefore appended ONLY when non-empty;
        # the child defaults them to '' itself. Same guard for every
        # other optional string value below.
        $childArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath,
            '-ChildTenancy', '-AllowOutsideHome', '-Confirmed',
            '-DbugRoot', (Join-Path $parent 'dbug'),
            '-BugHubRoot', (Join-Path $parent '.bughub'),
            '-PairIndex', "$pair", '-Seniority', "pair_$pair",
            '-HierarchyRole', $hierarchyRole, '-SeniorityRank', "$seniorityRank",
            '-UbiPort', "$ubi", '-OrchestratorPort', "$orch",
            '-ProtocolVersion', $ProtocolVersion, '-NowUtc', $nowArg)
        if (-not [string]::IsNullOrWhiteSpace($defersTo)) { $childArgs += @('-DefersTo', $defersTo) }
        if (-not [string]::IsNullOrWhiteSpace($dominantBugHub)) { $childArgs += @('-DominantBugHub', $dominantBugHub) }
        if (-not [string]::IsNullOrWhiteSpace($Environment)) { $childArgs += @('-Environment', $Environment) }
        if (-not [string]::IsNullOrWhiteSpace($UserName)) { $childArgs += @('-UserName', $UserName) }
        if (-not [string]::IsNullOrWhiteSpace($script:ProjectName)) { $childArgs += @('-ProjectName', $script:ProjectName) }
        if ($level -lt ($script:Instances - 1)) { $childArgs += '-SubsidiariesExpected' }
        $env:BUGWORLD_SCAN_DONE = '1'
        $env:BUGWORLD_DOMINANCE_REASON = if ($Script:ScanAuthorityReason) { $Script:ScanAuthorityReason } elseif ($topIsDominant) { 'new-install' } else { 'ancestor' }
        & $hostExe @childArgs
        $env:BUGWORLD_SCAN_DONE = ''
        if ($LASTEXITCODE -ne 0) {
            $childExit = $LASTEXITCODE
            $remaining = @()
            if (Test-Path -LiteralPath $Script:ProjectRoot) {
                $remaining = @(Get-ChildItem -LiteralPath $Script:ProjectRoot -Force -ErrorAction SilentlyContinue)
            }
            if ($remaining.Count -eq 0) {
                if ($Script:ProjectRootPreExistedEmpty) {
                    Write-Fatal "Instance $pair could not be created (exit $childExit). The project folder $($Script:ProjectRoot) was an empty folder before this run and is still empty; nothing else was created."
                }
                if (Test-Path -LiteralPath $Script:ProjectRoot) {
                    Remove-Item -LiteralPath $Script:ProjectRoot -Force -ErrorAction SilentlyContinue
                }
                if (Test-Path -LiteralPath $Script:ProjectRoot) {
                    Write-Fatal "Instance $pair could not be created (exit $childExit). The empty project folder $($Script:ProjectRoot) created by this run could not be removed; please remove it by hand. Nothing else was created."
                }
                Write-Fatal "Instance $pair could not be created (exit $childExit). The empty project folder created by this run was removed again; nothing remains."
            }
            Write-Host "What remains under $($Script:ProjectRoot):" -ForegroundColor Yellow
            foreach ($entry in $remaining) { Write-Host "  $($entry.FullName)" -ForegroundColor Yellow }
            Write-Fatal "Instance $pair could not be created (exit $childExit). Earlier/partial instances above are left exactly as they are (not silently rolled back); remove the whole project with: delete_ipo_regime.ps1 -Project $($Script:ProjectRoot) - then retry."
        }
        $defersToOrNull = $null
        if (-not [string]::IsNullOrWhiteSpace($defersTo)) { $defersToOrNull = $defersTo }
        # Port-binding parity with the .sh parent: UCI requested/
        # bound/bump fields included (supervise reads
        # unelevated_uci_bound from port-binding.json). The hierarchy
        # block below is kept as-is.
        $binding = [ordered]@{
            pair_index = $pair
            unelevated_ubi_requested = $ubiRequested
            unelevated_ubi_bound = $ubi
            unelevated_uci_requested = $uciRequested
            unelevated_uci_bound = $uci
            orchestrator_requested = $orchRequested
            orchestrator_bound = $orch
            dbpa_bumps = [ordered]@{
                ubi = [int](($ubi - $ubiRequested) / 10000)
                uci = [int](($uci - $uciRequested) / 10000)
                orchestrator = [int](($orch - $orchRequested) / 10000)
            }
            hierarchy = [ordered]@{
                role = $hierarchyRole
                seniority_rank = $seniorityRank
                defers_to = $defersToOrNull
                dominant_bughub = $dominantBugHub
                dominance_reason = if ($Script:ScanAuthorityReason) { $Script:ScanAuthorityReason } elseif ($topIsDominant) { 'new-install' } else { 'ancestor' }
                scan_candidate_decisions = $Script:ScanCandidateDecisions
                stale_folder_decisions = $Script:StaleFolderDecisions
                seniority_declaration_status = 'deterministic_dominance_douglas_2026-12-20'
            }
        }
        $bindingPath = Join-Path $parent '.bughub\config\port-binding.json'
        [System.IO.File]::WriteAllText($bindingPath, ($binding | ConvertTo-Json -Depth 4), (New-Object System.Text.UTF8Encoding($false)))
        $hierarchyPairs += [ordered]@{
            pair_index = $pair
            role = $hierarchyRole
            seniority_rank = $seniorityRank
            pair_parent = $parent
            bughub_root = (Join-Path $parent '.bughub')
            unelevated_ubi_port = $ubi
            unelevated_uci_port = $uci
            orchestrator_port = $orch
            parent_bughub_root = $defersToOrNull
        }
        $projectLabel = if ($pair -eq 1) { $script:ProjectName } else { "bugworld_project_$($pair - 1)" }
        $indexInstances += [ordered]@{ name=$projectLabel; role=$hierarchyRole; pair_index=$pair; orchestrator_port=$orch; ubi_port=$ubi; uci_port=($ubi - 1); dashboard_href=$(if ($pair -eq 1) { 'dashboard.html' } else { "../../bugworld_project_$($pair - 1)/dbug/workspace/dashboard.html" }); tutorials_href=$(if ($pair -eq 1) { 'tutorials.html' } else { "../../bugworld_project_$($pair - 1)/dbug/workspace/tutorials.html" }) }
        $manifestParents += $parent
        foreach ($srv in @(
            @('bughub-orchestrator','ORCHESTRATOR',$orch,$null,'/bughub/v1/health'),
            @('activate-uci-node','UCI',($ubi - 1),2004,'/health'),
            @('activate-ubi-node','UBI',$ubi,2005,'/health'))) {
            $allRunningServers += [ordered]@{ name=$srv[0]; instance=$projectLabel; project=$projectLabel; pair_index=$pair; role=$hierarchyRole; node=$srv[1]; elevation='unelevated'; port=[int]$srv[2]; canonical_port=$srv[3]; status='activated/running'; timestamp=''; checked_at=''; health_url="http://127.0.0.1:$($srv[2])$($srv[4])" }
        }
        $previousParent = $parent
        $parent = Join-Path $Script:ProjectRoot "bugworld_project_$pair"
    }
    # Hierarchy manifest BEHIND THE BUGWORLD FORK in EVERY pair
    # (Dbug ruling 2026-12-21 15:22 GMT): the whole declared chain
    # plus a "self" object for that pair, written to
    # sessions\<GUID_BA>\<ENV>\config\hierarchy.json - NOT to
    # .bughub\config\hierarchy.json any more (that old location is a
    # legacy fallback marker for delete/scan only). Purpose: from
    # inside every Bugworld you must be able to know its position in
    # the hierarchy - whether it sits underneath the dominant bughub,
    # and where the dominant bughub Orchestrator service is in the
    # filesystem at large. Saved in the Bugworld fork it survives a
    # reset of the client; the client bugbase and client-fork config
    # are lost on client reset, Bugworld-fork config survives. Each
    # copy therefore carries self.role / self.seniority_rank /
    # self.underneath_dominant_bughub, the dominant identity
    # (dominant_bughub_root + dominant_orchestrator_port), and
    # dominant_bughub_root_relative_to_this_file (relative from this
    # hierarchy.json's own directory, forward slashes, resolvable
    # per PSP when the whole tree moves together) beside the
    # absolute dominant_bughub_root as recorded at install - the
    # absolute path answers "where in the filesystem at large" when
    # the dominant is external, but goes stale on transplant, while
    # the relative path survives whole-tree moves but not separation
    # from an external dominant. If the dominant is an external
    # pair, its own manifest is NOT rewritten here; its declared
    # Orchestrator port is read from its bughub.json when readable,
    # else recorded as null.
    $topRole = if ($topIsDominant) { 'dominant' } else { 'subsidiary' }
    $dominantOrchestratorPort = $null
    if ($topIsDominant) {
        if ($hierarchyPairs.Count -gt 0) { $dominantOrchestratorPort = [int]$hierarchyPairs[0].orchestrator_port }
    } else {
        try {
            $declaredCfg = Get-Content -LiteralPath (Join-Path $dominantBugHub 'config\bughub.json') -Raw -ErrorAction Stop | ConvertFrom-Json
            if ($declaredCfg.control.listen_port) { $dominantOrchestratorPort = [int]$declaredCfg.control.listen_port }
        } catch { $dominantOrchestratorPort = $null }
    }
    $hierarchyManifest = [ordered]@{
        design_status = 'deterministic_dominance_douglas_2026-12-20'
        dominance_reason = if ($Script:ScanAuthorityReason -and ($Script:ScanAuthorityReason -notin @('stale-only', 'none'))) { $Script:ScanAuthorityReason } elseif ($topRole -eq 'subsidiary') { 'ancestor' } else { 'new-install' }
        scan_candidate_decisions = $Script:ScanCandidateDecisions
        stale_folder_decisions = $Script:StaleFolderDecisions
        central_hub = 'dominant leases/releases ports; subsidiaries defer directly to the dominant'
        dominant_bughub_root = $dominantBugHub
        dominant_orchestrator_port = $dominantOrchestratorPort
        project_root = $Script:ProjectRoot
        top_folder_name = $script:ProjectName
        top_role = $topRole
        pairs = $hierarchyPairs
    }
    foreach ($hierarchyPair in $hierarchyPairs) {
        $pairManifest = [ordered]@{}
        foreach ($key in $hierarchyManifest.Keys) { $pairManifest[$key] = $hierarchyManifest[$key] }
        $pairManifest['self'] = [ordered]@{
            pair_index = $hierarchyPair.pair_index
            role = $hierarchyPair.role
            seniority_rank = $hierarchyPair.seniority_rank
            pair_parent = $hierarchyPair.pair_parent
            # True for subsidiaries; false only for the dominant
            # itself. With an external dominant every pair here is
            # underneath it, which the root comparison gives directly.
            underneath_dominant_bughub = ($hierarchyPair.bughub_root -ine $dominantBugHub)
        }
        $pairManifest['dominant_bughub_root_relative_to_this_file'] = $null
        # The parent does not know the pair's GUID_BA: the BA config
        # dir is the sessions\<GUID_BA>\<ENV>\config holding
        # identity.json (the CA config holds client_profile.json
        # instead, which distinguishes them). $Environment is the
        # ENV every child tenancy was given.
        $sessionsDir = Join-Path $hierarchyPair.pair_parent 'dbug\workspace\sessions'
        $identityFiles = @()
        if (Test-Path -LiteralPath $sessionsDir) {
            $identityFiles = @(Get-ChildItem -LiteralPath $sessionsDir -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                $candidate = Join-Path $_.FullName "$Environment\config\identity.json"
                if (Test-Path -LiteralPath $candidate) { Get-Item -LiteralPath $candidate }
            })
        }
        if ($identityFiles.Count -eq 0) {
            Write-Warn "Hierarchy manifest: no BA session config (sessions\<GUID_BA>\$Environment\config\identity.json) found under $($hierarchyPair.pair_parent); hierarchy.json not written for pair $($hierarchyPair.pair_index)."
            continue
        }
        $baConfigDir = Split-Path -Parent (($identityFiles | Sort-Object LastWriteTime | Select-Object -Last 1).FullName)
        $pairManifest['dominant_bughub_root_relative_to_this_file'] = Get-RelativePathForwardSlash -FromDir $baConfigDir -ToPath $dominantBugHub
        $hierarchyPath = Join-Path $baConfigDir 'hierarchy.json'
        [System.IO.File]::WriteAllText($hierarchyPath, ($pairManifest | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
        Write-Ok "Hierarchy manifest (pair $($hierarchyPair.pair_index), $($hierarchyPair.role)): $hierarchyPath (dominant: $dominantBugHub)"
    }
    # Supervisor check finalise (Douglas 2026-12-18): health-probe all
    # running servers, stamp timestamp + activated/running status, and
    # record the full set (six for two instances) in EVERY instance
    # services_manifest.json. Canonical services stay empty; supervisor
    # starts none by default.
    Write-Section 'Supervisor check: recording all running servers in services_manifest.json'
    $finalNow = (Get-Date).ToUniversalTime().ToString('o')
    foreach ($srv in $allRunningServers) {
        $srv.timestamp = $finalNow; $srv.checked_at = $finalNow
        try { $resp = Invoke-WebRequest -Uri $srv.health_url -TimeoutSec 3 -UseBasicParsing; if ($resp.StatusCode -ne 200) { $srv.status = 'not_responding' } }
        catch { $srv.status = 'not_responding' }
        if ($srv.node -in @('UCI','UBI')) { $srv['grade'] = if ($srv.status -eq 'activated/running') { '0.2' } else { '0.1' } } else { $srv['graded'] = $false }
        Write-Info "running server: $($srv.project) $($srv.node):$($srv.port) $($srv.status) at $finalNow"
    }
    foreach ($mp in $manifestParents) {
        Get-ChildItem -Path (Join-Path $mp 'dbug\workspace\sessions') -Recurse -Filter 'services_manifest.json' -ErrorAction SilentlyContinue | ForEach-Object {
            $m = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
            $m | Add-Member -NotePropertyName running_servers -NotePropertyValue $allRunningServers -Force
            $m | Add-Member -NotePropertyName running_servers_recorded_at -NotePropertyValue $finalNow -Force
            $m | Add-Member -NotePropertyName running_servers_scope -NotePropertyValue 'all instances (six servers for two instances)' -Force
            $m | Add-Member -NotePropertyName supervisor_default_start_canonical_services -NotePropertyValue $false -Force
            if (-not $m.PSObject.Properties['canonical_services']) { $m | Add-Member -NotePropertyName canonical_services -NotePropertyValue @() }
            [System.IO.File]::WriteAllText($_.FullName, ($m | ConvertTo-Json -Depth 8), (New-Object System.Text.UTF8Encoding($false)))
            Write-Ok "services_manifest.json running servers recorded ($($allRunningServers.Count)): $($_.FullName)"
        }
    }
    Write-Ok 'services_manifest.json CHECKED: all running servers recorded with timestamp and activated/running status; canonical services empty, supervisor starts none by default'
    # Index in EVERY pair's dbug\workspace\ next to dashboard.html
    # (memory-wall rule, Dbug forensic ruling 2026-12-21). Each index
    # merges the instance list into that workspace's own runtime
    # config, hrefs relative to its self pair. Only the top pair's
    # index page opens.
    $indexPath = Join-Path $Script:ProjectRoot 'dbug\workspace\index.html'
    for ($i = 0; $i -lt $manifestParents.Count; $i++) {
        Write-IndexPage -IndexPath (Join-Path $manifestParents[$i] 'dbug\workspace\index.html') -Instances $indexInstances -SelfPairIndex ($i + 1)
    }
    # Check EVERY instance workspace; every pair's index href is the
    # local 'index.html'.
    $allWorkspaces = @($manifestParents | ForEach-Object { Join-Path $_ 'dbug\workspace' })
    $allIndexHrefs = @()
    for ($i = 0; $i -lt $allWorkspaces.Count; $i++) {
        $allIndexHrefs += 'index.html'
    }
    Assert-RelativePageLinks -WorkspaceDirs $allWorkspaces -IndexHrefs $allIndexHrefs
    Open-DashboardPages -Pages @($indexPath)
    Write-Section 'DONE - YOUR BUGWORLD PROJECT IS READY'
    Write-Ok "$($script:Instances) instance(s) created under $($Script:ProjectRoot), each a separate tenancy. Core three auto-start by default yes (Orchestrator not graded; UBI/UCI Grade 0.2 verified running or Grade 0.1 not running without Go or a verified prebuilt handler). "
    Write-Ok "Delete with: delete_ipo_regime.ps1 -Project $($Script:ProjectRoot)"
    $Script:ProjectParentDone = $true
}
Resolve-ProjectQuestions
Invoke-ProjectParent
if ($Script:ProjectParentDone) { return }
# Tenancy run (not the scenario-two parent): mint this tenancy's
# GUID pair now - see Initialize-TenancyGuids above.
Initialize-TenancyGuids

# ---------------------------------------------------------------------------
# Timestamps (bash: ISO-8601 'o' format and yyMMdd_HHmmss_ffffff, UTC; JSON snake_case underscores, Dbug 2026-12-21)
# ---------------------------------------------------------------------------
$TimestampIso = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.ffffffZ')
$TimestampFile = (Get-Date).ToUniversalTime().ToString('yyMMdd_HHmmss_ffffff')
$MachineName = $env:COMPUTERNAME

# Install location was resolved by Resolve-Fork above (v2.2 fork).

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
$WorkspaceRoot = Join-Path $DbugRoot 'workspace'
$SecretsRoot = Join-Path $WorkspaceRoot '.secrets'
$SecretsArchiveRoot = Join-Path $SecretsRoot '.archive'
$SessionsRoot = Join-Path $WorkspaceRoot 'sessions'

$BugworldSessionRoot = Join-Path $SessionsRoot $GuidBA
$BugworldEnvRoot = Join-Path $BugworldSessionRoot $Environment
$BugworldConfigRoot = Join-Path $BugworldEnvRoot 'config'
$BugworldDbRoot = Join-Path $BugworldEnvRoot 'db'
$BugworldLogsRoot = Join-Path $BugworldEnvRoot 'logs'

$ClientSessionRoot = Join-Path $SessionsRoot $GuidCA
$ClientEnvRoot = Join-Path $ClientSessionRoot $Environment
$ClientConfigRoot = Join-Path $ClientEnvRoot 'config'
$ClientDbRoot = Join-Path $ClientEnvRoot 'db'
$ClientLogsRoot = Join-Path $ClientEnvRoot 'logs'

$BugHubConfigRoot = Join-Path $BugHubRoot 'config'
$BugHubDbRoot = Join-Path $BugHubRoot 'db'
$BugHubLogsRoot = Join-Path $BugHubRoot 'logs'
$BugHubRuntimeRoot = Join-Path $BugHubRoot 'runtime'
$BugHubArchiveRoot = Join-Path $BugHubRoot '.archive'
$BugHubArchiveDownloadsRoot = Join-Path $BugHubArchiveRoot 'downloads'
$BugHubSrcRoot = Join-Path $BugHubRoot 'src'
$BugHubSrcRoutesRoot = Join-Path $BugHubSrcRoot 'routes'
$BugHubSrcArchiveRoot = Join-Path $BugHubSrcRoot '.archive'
$BugHubGoRoot = Join-Path $BugHubRoot 'go'

$MasterVaultPath = Join-Path $SecretsRoot 'bugworld_session_vault.json'
$PublicRecordPath = Join-Path $SecretsRoot "bugworld_session_$TimestampFile.json"
$JournalPath = Join-Path $SecretsArchiveRoot "ipo_regime_journal_$TimestampFile.json"
$GuidCaPointerPath = Join-Path $BugworldConfigRoot 'guid_ca.json'
$IpoValidatorCaPath = Join-Path $ClientConfigRoot 'ata_state.json'
$ClientProfilePath = Join-Path $ClientConfigRoot 'client_profile.json'
$IdentityPath = Join-Path $BugworldConfigRoot 'identity.json'

$BugHubConfigPath = Join-Path $BugHubConfigRoot 'bughub.json'
$BugHubDbPath = Join-Path $BugHubDbRoot 'bugbase.db'
$SessionDbPath = Join-Path $BugworldDbRoot 'bugbase.db'
# Client bugbase (Grade 0 home, Dbug 2026-12-19): unelevated node rows +
# grade live here, NOT in a BUGWORLD/admin bugbase (pre-foundation).
$ClientDbPath = Join-Path $ClientDbRoot 'bugbase.db'
$SchemaPath = Join-Path $BugHubRuntimeRoot 'bugbase-schema.sql'
$InitializerPath = Join-Path $BugHubRuntimeRoot 'initialize-bugbase.js'
$InitializerConfigPath = Join-Path $BugHubRuntimeRoot 'initialize-bugbase.json'
$SeedScriptPath = Join-Path $BugHubRuntimeRoot 'seed-ipo-bootstrap-lease.js'
$SeedConfigPath = Join-Path $BugHubRuntimeRoot 'seed-ipo-bootstrap-lease.json'
$RecordPtsScriptPath = Join-Path $BugHubRuntimeRoot 'record-pts.js'
$RecordPtsConfigPath = Join-Path $BugHubRuntimeRoot 'record-pts.json'

# ---------------------------------------------------------------------------
# JSON ESCAPING (RUN 1 fix, 2026-12-09).
#   A backslash inside JSON starts an escape, so a Windows path written
#   raw into a JSON file is invalid: "<system-drive>\.bughub" contains "\.", which
#   is not a valid escape, and Node's JSON.parse fails with "Bad escaped
#   character in JSON". The bash installer never meets this because its
#   paths use forward slashes. The manifest and config.js already
#   doubled their backslashes; the six generated JSON files below did
#   not, and the first one Node read (initialize-bugbase.json) stopped
#   RUN 1 at Step 3. Every path interpolated into a JSON here-string
#   below therefore uses its doubled form (same .Replace('\', '\\')
#   idiom the manifest already uses). $PtsPath is built later, in
#   Step 5, so $PtsPathJson is defined there, beside it.
# ---------------------------------------------------------------------------
$DbugRootJson = $DbugRoot.Replace('\', '\\')
$BugHubRootJson = $BugHubRoot.Replace('\', '\\')
$BugHubDbPathJson = $BugHubDbPath.Replace('\', '\\')
$SchemaPathJson = $SchemaPath.Replace('\', '\\')
$WorkspaceRootJson = $WorkspaceRoot.Replace('\', '\\')

# ---------------------------------------------------------------------------
# File helpers - never overwrite an existing file (bash: New-TextFile).
# Restricted files/folders: bash chmod 600/700. Windows has no chmod, so
# the nearest equivalent is used instead: inheritance is removed and only
# the current user is granted full control (icacls). If that fails, the
# script warns and carries on with default permissions - the file is
# still written. See BUILD-NOTES.md.
# ---------------------------------------------------------------------------
function Set-RestrictedAcl {
    param([string]$Path, [switch]$Directory)
    try {
        # Keep icacls's own output (2>&1) instead of throwing it away:
        # on BUGBASE-PC3 RUN 1 icacls exited 87 on every restricted file
        # and folder, and because stderr was discarded nobody could see
        # why. The warning below now carries icacls's own words.
        # RUN 3 fix (2026-12-09): the permission itself must NOT sit
        # inside parentheses. icacls wants user:(OI)(CI)F for a folder
        # and user:F for a file; the old (OI)(CI)(F) and (F) made icacls
        # refuse with "Invalid parameter". That was the whole of the
        # exit-87 mystery from RUN 1.
        # RUN 7 fix (2026-12-09): the RUN 3 form STILL failed, with new
        # words - folders: Invalid parameter "(OI)(CI)F", files:
        # Invalid parameter "". Root cause is PowerShell, not icacls:
        # in "$env:USERNAME:(OI)(CI)F" PowerShell reads the colon after
        # USERNAME as part of the variable reference, so the name comes
        # out empty / truncated and icacls receives only "(OI)(CI)F"
        # (or an empty string for files). The $() subexpression ends
        # the variable reference before the colon, so icacls receives
        # e.g. "dbugx:(OI)(CI)F" whole. Do NOT write $env:USERNAME:
        # again here - always use $($env:USERNAME):.
        if ($Directory) {
            $icaclsOut = & icacls $Path /inheritance:r /grant:r "$($env:USERNAME):(OI)(CI)F" 2>&1
        } else {
            $icaclsOut = & icacls $Path /inheritance:r /grant:r "$($env:USERNAME):F" 2>&1
        }
        if ($LASTEXITCODE -ne 0) { throw "icacls exited $LASTEXITCODE. icacls said: $icaclsOut" }
    }
    catch {
        Write-Warn "Could not lock down permissions on $Path ($($_.Exception.Message)). The file was still written with default permissions."
    }
}

function New-Directory {
    param([string]$Path, [switch]$Restricted)
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
        Write-Ok "Created directory: $Path"
    } else {
        Write-Info "Directory already exists: $Path"
    }
    if ($Restricted) { Set-RestrictedAcl -Path $Path -Directory }
}

function Write-NewFile {
    # Write-NewFile -Path <path> -Content <text> [-Restricted]
    # Content is written exactly, UTF-8 without a byte-order mark, and
    # only if the file does not already exist.
    param([string]$Path, [string]$Content, [switch]$Restricted)
    $parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    if (Test-Path -LiteralPath $Path) {
        # Explicit overwrite choice (existing root pair menu [3]):
        # refresh generated code/config/pages, never secrets/databases.
        if ($Script:OverwriteGenerated -and $Path -notmatch '\\.secrets\\' -and $Path -notmatch '\\db\\[^\\]*\.db$') {
            [System.IO.File]::WriteAllText($Path, $Content, (New-Object System.Text.UTF8Encoding($false)))
            if ($Restricted) { Set-RestrictedAcl -Path $Path }
            Write-Ok "Overwritten (explicit overwrite choice): $Path"
            return
        }
        Write-Warn "File already exists and was not overwritten: $Path"
        return
    }
    [System.IO.File]::WriteAllText($Path, $Content, (New-Object System.Text.UTF8Encoding($false)))
    if ($Restricted) { Set-RestrictedAcl -Path $Path }
    Write-Ok "Created file: $Path"
}

function Write-TextFile {
    # Like Write-NewFile, but always writes (used for configs that hold
    # this run's codes and must never reuse an old copy).
    param([string]$Path, [string]$Content, [switch]$Restricted)
    $parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Content, (New-Object System.Text.UTF8Encoding($false)))
    if ($Restricted) { Set-RestrictedAcl -Path $Path }
}

# ---------------------------------------------------------------------------
# GRADE 0 RECORDER (Dbug 2026-12-19, parity with .sh grade0_record).
# Record-Grade0 -Node UBI|UCI -Grade '0'|'0.1'|'0.2' -Evidence <text>
# records the unelevated node row for the CLIENT bugbase (authoritative)
# mirrored to pair .bughub bugbase node_pts. Journal-first (RUN22.4):
# appended to .bughub\runtime\bugworld-journal.json via
# bugworld-generator; import-journal.js upserts both databases when
# Node is usable / at the toolchain handover (migration ALTERs there
# add grade columns to an older node_pts). Uses $PtsPath / $UciPtsPath
# set in Step 5.
# ---------------------------------------------------------------------------
function Record-Grade0 {
    param([string]$Node, [string]$Grade, [string]$Evidence)
    if ($Node -eq 'UBI') { $base = $GuidBA; $type = $UbiNodeType; $pts = $PtsPath; $role = 'UNELEVATED_UBI' }
    else { $base = $GuidCA; $type = $UciNodeType; $pts = $UciPtsPath; $role = 'UNELEVATED_UCI' }
    New-Item -ItemType Directory -Force -Path $BugHubRuntimeRoot | Out-Null
    # Journal-first (RUN22.4): the grade0 node_pts record that used to
    # be written by an embedded node:sqlite helper into the client
    # bugbase (mirrored to the pair bugbase) is appended to
    # .bughub\runtime\bugworld-journal.json instead. import-journal.js
    # upserts it into both databases when Node is usable / at the
    # Python+Node toolchain handover; until then the journal is the
    # Grade 0 record. Same kind+ptsPath identity replaces, so the
    # latest grade (0 -> 0.1 -> 0.2) is the one that stands.
    $payload = [ordered]@{
        clientDatabasePath = $ClientDbPath
        pairDatabasePath = $BugHubDbPath
        instanceId = $InstanceId
        node = $Node
        role = $role
        nodeBaseName = $base
        nodeClassification = $type
        ptsPath = $pts
        grade = $Grade
        gradeEvidence = $Evidence
        rootPath = $DbugRoot
    }
    $journalPath = Join-Path $BugHubRuntimeRoot 'bugworld-journal.json'
    if (-not (Invoke-JournalAppend -JournalPath $journalPath -Kind 'grade0' -Payload $payload)) {
        Write-Fatal "Grade 0 recording failed for $role grade $Grade (journal entry could not be written)."
    }
    Write-Ok "OK Grade 0 recorded: $role grade $Grade ($Evidence) journal=$journalPath"
}

# ---------------------------------------------------------------------------
# Recovery journal - port of New-RecoveryJournal / Save-RecoveryJournal
# (initialize_ipo_regime.ps1). Written before mutation (in_progress) and
# rewritten at the end (completed).
# ---------------------------------------------------------------------------
function Write-Journal {
    param(
        [string]$Status,
        [bool]$BugHubCreated = $false,
        [bool]$OrchestratorStarted = $false,
        [bool]$UbiPts = $false,
        [bool]$UbiServer = $false
    )
    $completedAt = ''
    if ($Status -eq 'completed') {
        $now = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.ffffffZ')
        $completedAt = ", `"completed_at`": `"$now`""
    }
    $existing = if ($Script:ExistingBugHubDetected) { 'true' } else { 'false' }
    $bughubCreated = if ($BugHubCreated) { 'true' } else { 'false' }
    $orchestratorStarted = if ($OrchestratorStarted) { 'true' } else { 'false' }
    $ubiPts = if ($UbiPts) { 'true' } else { 'false' }
    $ubiServer = if ($UbiServer) { 'true' } else { 'false' }
    $journal = @"
{
  "schema_version": 1,
  "operation": "initialize_ipo_regime",
  "status": "$Status"$completedAt,
  "started_at": "$TimestampIso",
  "machine_name": "$MachineName",
  "dbug_root": "$DbugRootJson",
  "environment": "$Environment",
  "bugworld_year": $($Script:BugworldYear),
  "safety_lock": true,
  "bug_switch": true,
  "protocol_version": "$ProtocolVersion",
  "client_user_name": "$UserNameJson",
  "fork_mode": "$($Script:ForkMode)", "pair_index": $PairIndexJson, "orchestrator_port": $($Script:OrchestratorPort), "ubi_port": $($Script:UbiPort),
  "quiet_tenancy": $(if ($QuietTenancy) { 'true' } else { 'false' }),
  "guid_ba": "$GuidBA",
  "guid_ca": "$GuidCA",
  "bughub_root": "$BugHubRootJson",
  "existing_bughub_detected": $existing,
  "services_installed": true,
  "peer_mode_enabled": false,
  "bughub_created": $bughubCreated,
  "orchestrator_started": $orchestratorStarted,
  "ubi_pts_materialized": $ubiPts,
  "ubi_server_started": $ubiServer,
  "canonical_bugbase_created": $(if ($Script:OrchestratorHandler -eq 'js') { 'true' } else { 'false' }),
  "steps_completed": []
}
"@
    Write-TextFile -Path $JournalPath -Content $journal -Restricted
}

# ===========================================================================
# MAIN FLOW
# ===========================================================================
Write-Section 'BUGWORLD 2026 - SETTING UP YOUR TENANCY'
Write-Info 'This installer sets up your own tenancy: your folders, your secret codes, a control service, and your server. Six steps, in order.'

# ---------------------------------------------------------------------------
# STEP 1 - HIERARCHY CHECK (bash: R-07 step 1, R-08 sibling-pair rule)
#   If the chosen control folder does not exist, HALT and OFFER
#   reinstatement of the pair. On YES, proceed. On anything else, stop
#   without creating anything. If it exists, detect the control-plane
#   markers and report that it will not be modified. An existing
#   tenancy folder does not stop the installer (bash: R-10 scaffold
#   rule) - files that are already there are never overwritten.
# ---------------------------------------------------------------------------
$Script:ExistingBugHubDetected = $false
$BugHubCreated = $false
Write-Section 'Step 1 of 6 - Checking the main control folder'
if (-not (Test-Path -LiteralPath $BugHubRoot)) {
    Write-Section 'The main control folder is missing'
    Write-Warn "There is no main control folder yet at: $BugHubRoot"
    Write-Warn "Without it there is no main control service (the 'biggest brother') to keep tenancies in order, and their port numbers could clash."
    Write-Host 'There is no main control folder yet, so there is nothing keeping tenancies in order.'
    # .Trim(): a stray space before or after the answer (easy to type
    # by accident) must not count as a "no" - the bash installer's
    # `read` strips surrounding spaces the same way. RUN 3 caught this:
    # " INITIALIZE IPO REGIME" was refused for one leading space.
    $reinstateAnswer = 'YES'
    Write-Info 'It will be made now, together with your tenancy folders (the confirmation phrase below covers this).'
    if ($reinstateAnswer -ne 'YES') {
        Write-Warn 'Understood - nothing has been changed.'
        Write-Warn 'If you change your mind, run the installer again and answer YES.'
        return
    }
    Write-Ok 'Reinstatement accepted. The primary pair will be created.'
    $BugHubCreated = $true
} else {
    $Script:ExistingBugHubDetected = $true
    Write-Section 'The main control folder already exists'
    Write-Warn "A main control folder already exists at: $BugHubRoot"
    $configMarker = Join-Path $BugHubConfigRoot 'bughub.json'
    $databaseMarker = Join-Path $BugHubDbRoot 'bugbase.db'
    $serviceMarker = Join-Path $BugHubRoot 'services'
    if ((Test-Path -LiteralPath $configMarker) -or (Test-Path -LiteralPath $databaseMarker) -or (Test-Path -LiteralPath $serviceMarker)) {
        Write-Info 'It looks like a control folder.'
    } else {
        Write-Warn 'It does not look like a control folder I recognise.'
    }
    Write-Host ''
    Write-Host 'This script will not overwrite any file that is already there.'
    Write-Host 'Only missing folders and files will be created.'
    Write-Host ''
    Write-Host 'Your tenancy can still be set up safely.'
}

if (Test-Path -LiteralPath $DbugRoot) {
    Write-Section 'Your tenancy folder already exists'
    Write-Info "Your tenancy folder already exists at: $DbugRoot"
    Write-Info 'Your tenancy will be set up inside it. Files that are already there will not be overwritten.'
}
Write-Ok "Done: the main control folder is sorted. Next: your tenancy's folders and secret codes."

# ---------------------------------------------------------------------------
# INITIALIZATION PLAN (printed before the confirmation phrase, as in the .ps1)
# ---------------------------------------------------------------------------
Write-Section 'WHAT WILL HAPPEN - PLEASE READ THIS FIRST'
Write-Info "Your tenancy's folders will live under: $DbugRoot"
Write-Info "The control service's folders will live under: $BugHubRoot"
Write-Info "Working files: $WorkspaceRoot"
Write-Info "Secret codes (locked away): $SecretsRoot"
Write-Info "Session folders: $SessionsRoot"
Write-Info "Environment: $Environment (your tenancy's environment name; 0 is the usual one)"
Write-Info "Rules version (protocol version): $ProtocolVersion"
Write-Info "Your user name: $UserName"
Write-Info "Your tenancy's public code (GUID_BA - the public code that names your tenancy's folders): $GuidBA"
Write-Info "Your public client code (GUID_CA - the public code that names your client folders): $GuidCA"
Write-Info "Your display name: $DisplayName (unelevated: $DbugDisplayName; elevated: $AdminDisplayName)"
if (-not $ChildTenancy) { Invoke-OfferDeleteStaleFolders -Target (Split-Path -Parent $script:BugHubRoot) }
Write-Info "Fork mode: $($Script:ForkMode). Pair index: $(if ($PairIndex -gt 0) { $PairIndex } else { 'root' }). Seniority: $(if ($Seniority) { $Seniority } else { 'root' })."
Write-Info "Hierarchy: role $($Script:HierarchyRole), seniority rank $($Script:SeniorityRank), dominant $($Script:DominantBugHub)$(if ($Script:DefersTo) { ", defers up to $($Script:DefersTo)" } else { ' (defers to nobody)' }). The dominant leases/releases ports; seniority declared in config at install (Muse proposal, unconfirmed)."
Write-Info "Canonical services base $($Script:ServiceBasePort) (emergency $($Script:ServiceBasePort), $($Script:ServiceBasePort + 10), $($Script:ServiceBasePort + 20) reserved); map declared in config, services not started by this installer."
Write-Info "Control service (the orchestrator - the program that keeps tenancies in order): http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health"
Write-Info "Your server (UNELEVATED_UBI - the program that will answer for your tenancy): port $($Script:UbiPort) (DBPA-resolved)"
if ($Script:ExistingBugHubDetected) {
    Write-Info 'Main control folder: already there; its files will not be changed.'
} else {
    Write-Info 'Main control folder: not there yet; it will be created by this script.'
}
Write-Host ''
Write-Host 'What this script will do, in order:'
Write-Host '  1. Make your tenancy''s folders and secret codes.'
Write-Host "  2. Install and start the control service (the orchestrator) on port $($Script:OrchestratorPort)."
Write-Host "  3. Build your servers path (the PTS) and start your server on port $($Script:UbiPort)."
Write-Host 'It will not switch on peer mode, and it will not overwrite any file that already exists.'
Write-Host ''

# RUN16 fix: exactly one typed confirmation per install run. The
# scenario-two parent already asked it and passes -Confirmed to each
# child tenancy; a child must never re-ask (shell parity: CONFIRMED
# suppresses the prompt). Only a standalone/root run asks here.
if (-not $Confirmed -and -not $ChildTenancy) {
    Write-Host ''
    Write-Host 'One last check before anything is made. If you are happy with the plan above, type exactly this and press Enter:'
    Write-Host 'Anything else stops the script safely and changes nothing.'
    if (-not (Confirm-TypedPhrase -Phrase 'INITIALIZE IPO REGIME')) {
        Write-Fatal 'Those words did not match after 3 attempts, so nothing has been changed. If you meant to go ahead, run the installer again and type exactly: INITIALIZE IPO REGIME'
    }
}
if (-not $ChildTenancy) {
    $purgePorts = @()
    foreach ($candidatePort in @(([int]$Script:UbiPort - 1), $Script:UbiPort, $Script:OrchestratorPort)) {
        if ($candidatePort -gt 0) { $purgePorts += [int]$candidatePort }
    }
    if ($purgePorts.Count -eq 0) { $purgePorts = @(2004, 2005, 2026) }
    if (-not (Invoke-BugworldPortPurge -NeededPorts $purgePorts)) {
        Write-Fatal 'Scoped Bugworld port purge did not clear the ports this install needs. Nothing has been changed.'
    }
}

# ---------------------------------------------------------------------------
# STEP 2 - MATERIALIZE dbug/workspace (bash: R-07 step 2; scaffold layout)
#   sessions/{GUID_BA}/{ENV}/config : guid_ca.json, identity.json
#   sessions/{GUID_BA}/{ENV}/db     : bugbase.db (see OPEN-02)
#   sessions/{GUID_BA}/{ENV}/logs   : (empty)
#   sessions/{GUID_CA}/{ENV}/config : ata_state.json, client_profile.json
#   sessions/{GUID_CA}/{ENV}/db     : (empty)
#   sessions/{GUID_CA}/{ENV}/logs   : (empty)
#   workspace/.secrets/             : bugworld_session_vault.json (A-06),
#                                     bugworld_session_<YYMMDD_HHMMSS_ffffff>.json
#   workspace/.secrets/.archive/    : ipo_regime_journal_<YYMMDD_HHMMSS_ffffff>.json
#   NOTE: no channel/ tree is created (A-07, OPEN-05).
#   DIFFERENCE FROM BASH (Douglas's ruling 2026-12-09 07:32 GMT): the
#   IPO marker is ONE file only (content {}), at the GUID_CA config. The bash
#   installer writes it in BOTH session configs; this script does not
#   create the GUID_BA copy at all.
# ---------------------------------------------------------------------------
Write-Section "Step 2 of 6 - Making your tenancy's folders"
New-Directory $DbugRoot
New-Directory $WorkspaceRoot
New-Directory $SecretsRoot -Restricted
New-Directory $SecretsArchiveRoot -Restricted
New-Directory $SessionsRoot
New-Directory $BugworldSessionRoot
New-Directory $BugworldEnvRoot
New-Directory $BugworldConfigRoot
New-Directory $BugworldDbRoot
New-Directory $BugworldLogsRoot
New-Directory $ClientSessionRoot
New-Directory $ClientEnvRoot
New-Directory $ClientConfigRoot
New-Directory $ClientDbRoot
New-Directory $ClientLogsRoot

# Dashboard (Douglas, 2026-12-18): embedded copy of
# dbug/workspace/dashboard.html (15847 bytes), materialised into
# EVERY instance; per-project config injected so each page shows
# ONLY its own three servers (modular design, Douglas 2026-12-18).
Write-Section 'Writing the dashboard page (dbug/workspace/dashboard.html)'
$DashboardPath = Join-Path $WorkspaceRoot 'dashboard.html'
$DashboardB64 = @'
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
'@
[System.IO.File]::WriteAllBytes($DashboardPath, [Convert]::FromBase64String(($DashboardB64 -replace '\s','')))

# Per-project dashboard (PSP + Option B): values to runtime config;
# the relative sessions path to it is baked into the page.
$DashName = Split-Path -Leaf (Split-Path -Parent $DbugRoot)
# B07 relative triangle: index.html lives in EVERY pair's workspace
# (memory-wall rule, Dbug forensic ruling 2026-12-21), so every
# dashboard/tutorials page links beside itself. All hrefs relative
# (PSP).
$IndexHref = 'index.html'
if ($PairIndex -eq 1) { $DashSibling = 'bugworld_project_1'; $DashHref = '../../bugworld_project_1/dbug/workspace/dashboard.html' }
elseif ($PairIndex -gt 1) { $DashSibling = $script:ProjectName; $DashHref = '../../../dbug/workspace/dashboard.html' }
else { $DashSibling = ''; $DashHref = '' }
Write-RuntimeConfig -Name $DashName -SiblingName $DashSibling -SiblingHref $DashHref
$DashHtml = [System.IO.File]::ReadAllText($DashboardPath)
$runtimeCfgJs = "(function(){var r=window.BUGWORLD_RUNTIME||{};return {name:r.name||'Bugworld',role:r.role||'',orchestratorPort:r.orchestratorPort||0,ubiPort:r.ubiPort||0,uciPort:r.uciPort||0,dominantOrchestratorPort:r.dominantOrchestratorPort||r.orchestratorPort||0,siblingName:r.siblingName||'',siblingHref:r.siblingHref||''};})()"
$DashHtml = [regex]::Replace($DashHtml, '/\*BUGWORLD_CONFIG_START\*/.*?/\*BUGWORLD_CONFIG_END\*/', $runtimeCfgJs.Replace('$', '$$'), 'Singleline')
$runtimeRelJs = "sessions/$GuidBA/$Environment/config/bugworld-runtime.js"
$DashHtml = $DashHtml.Replace('config/bugworld-runtime.js', $runtimeRelJs)
if ($DashHtml -notmatch [regex]::Escape($runtimeRelJs)) {
    $DashHtml = $DashHtml.Replace("<script>`n'use strict';", "<script src=`"$runtimeRelJs`"></script>`n<script>`n'use strict';")
}
$DashHtml = $DashHtml.Replace('.bughub orchestrator, canonical (scenario two: 5026 dominant / 5126 subsidiary)', '.bughub orchestrator, canonical year port (scenario two: 50<yy> dominant / 51<yy> subsidiary, yy = Bugworld year ending)')
$DashHtml = $DashHtml.Replace('Is the dominant Bughub Orchestrator running on port 5026?', 'Is the dominant Bughub Orchestrator running on its runtime-config port?')
$dashNav = ''
if ($DashHtml -notmatch 'href="[^"]*index\.html"') { $dashNav += '<a href="' + $IndexHref + '">BUGWORLD Index</a>' }
if ($DashHtml -notmatch 'href="tutorials\.html"') { if ($dashNav) { $dashNav += ' &middot; ' }; $dashNav += '<a href="tutorials.html">BUGWORLD Tutorials</a>' }
if ($dashNav) { $DashHtml = $DashHtml.Replace('</body>', '<p style="margin:1rem 0">' + $dashNav + '</p></body>') }
# Grade 0 panel (Dbug 2026-12-19, parity with .sh): per unelevated node
# grade + running/not running probed live; Orchestrator service not graded.
if ($DashHtml -notmatch 'grade0-panel') {
    $gradePanel = '<section id="grade0-panel" style="margin:1rem 0;padding:1rem;border:1px solid #30363d;border-radius:10px">' +
      '<h2>Grade 0 &mdash; unelevated nodes (pre-foundation, not admin_role)</h2>' +
      '<p>Grade 0 = registered in the client bugbase; Grade 0.1 = materialised (server.py written at its PTS) but not running; Grade 0.2 = registered + materialised + activated (server verified running). Grades 1/2/3 are admin_role only. Services are not graded.</p>' +
      '<p>UNELEVATED_UBI: <strong id="grade0-ubi">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>' +
      '<p>UNELEVATED_UCI: <strong id="grade0-uci">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>' +
      '<p>Orchestrator service (not graded): <strong id="grade0-orch">checking&hellip;</strong></p>' +
      '<p>If a server is not running (for example no Go toolchain or verified prebuilt handler was available yet), the node stays safely at Grade 0.1. See <a href="tutorials.html">BUGWORLD Tutorials</a> &mdash; Grade 0 / not running / opening a terminal &mdash; for next steps.</p>' +
      '<script>(function(){' +
      'async function probe(port,path){if(!port)return false;try{var r=await fetch("http://127.0.0.1:"+port+path);return r.ok;}catch(e){try{await fetch("http://127.0.0.1:"+port+path,{mode:"no-cors"});return true;}catch(e2){return false;}}}' +
      'async function node(id,port){var el=document.getElementById(id);if(!el)return;el.textContent=(await probe(port,"/health"))?"Grade 0.2 \u2014 running (activated, health verified)":"Grade 0.1 \u2014 not running (materialised; see tutorials.html)";}' +
      'async function svc(id,port){var el=document.getElementById(id);if(!el)return;el.textContent=(await probe(port,"/bughub/v1/health"))?"running":"not running";}' +
      'var R=window.BUGWORLD_RUNTIME||{};' +
      'function refresh(){node("grade0-ubi",R.ubiPort||(R.ports&&R.ports.unelevated_ubi));node("grade0-uci",R.uciPort||(R.ports&&R.ports.unelevated_uci));svc("grade0-orch",R.orchestratorPort||(R.ports&&R.ports.orchestrator)||R.dominantOrchestratorPort||(R.instances&&R.instances[0]&&R.instances[0].orchestrator_port));}' +
      'refresh();setInterval(refresh,5000);})();</script></section>'
    $DashHtml = $DashHtml.Replace('</body>', $gradePanel + '</body>')
}
[System.IO.File]::WriteAllText($DashboardPath, $DashHtml)
Write-Ok "Dashboard: ports/name/role from $runtimeRelJs at runtime (Option B sessions path baked in)"
Write-Ok "Dashboard written (per-project): $DashboardPath"
Write-TutorialsPage -TutorialsPath (Join-Path $WorkspaceRoot 'tutorials.html') -IndexHref $IndexHref

Write-Section 'Writing the safety journal (a note of what this run did, so it can be undone if needed)'
New-Item -ItemType Directory -Path (Split-Path -Parent $JournalPath) -Force | Out-Null
Write-Journal -Status 'in_progress' -BugHubCreated $BugHubCreated
Write-Ok "Safety journal written: $JournalPath"

Write-Section 'Making the locked vault for your secret codes, and the public record (which holds only your public tenancy code)'
# Master vault, schema v3 (Dbug 2026-12-21 evening: explicit
# bugworld_year plus safety_lock/bug_switch Booleans, both true;
# protocol_version retained for compatibility; no GUID_D/E/F yet).
$VaultJson = @"
{
  "schema_version": 3,
  "created_at": "$TimestampIso",
  "GUID_A": "$GuidA",
  "GUID_B": "$GuidB",
  "GUID_C": "$GuidC",
  "GUID_BA": "$GuidBA",
  "GUID_CA": "$GuidCA",
  "environment": "$Environment",
  "bugworld_year": $($Script:BugworldYear),
  "safety_lock": true,
  "bug_switch": true,
  "protocol_version": "$ProtocolVersion",
  "client_user_name": "$UserNameJson",
  "client_profile_schema_version": 1,
  "peer_mode_enabled": false
}
"@
Write-NewFile -Path $MasterVaultPath -Content $VaultJson -Restricted

# Dated public record, schema v1 (port of initialize_ipo_regime.ps1).
$PublicJson = @"
{
  "schema_version": 1,
  "created_at": "$TimestampIso",
  "GUID_BA": "$GuidBA",
  "environment": "$Environment",
  "protocol_version": "$ProtocolVersion",
  "peer_mode_enabled": false
}
"@
Write-NewFile -Path $PublicRecordPath -Content $PublicJson

Write-Section "Making your tenancy's session folders"
# GUID_CA pointer, schema v1 (port of initialize_ipo_regime.ps1).
$GuidCaJson = @"
{
  "schema_version": 1,
  "GUID_CA": "$GuidCA",
  "created_at": "$TimestampIso"
}
"@
Write-NewFile -Path $GuidCaPointerPath -Content $GuidCaJson

# Peer-channel identity, schema v2 (port of initialize_ipo_regime.ps1).
# Placed in the BA session config per the scaffold (A-07, OPEN-05).
# listen_port is the real (DBPA-resolved) unelevated UBI port;
# peer_mode_enabled false: peer mode is disabled. dbug_root is
# RELATIVE (PSP, Dbug forensic ruling 2026-12-21): identity.json sits
# in dbug\workspace\sessions\{GUID_BA}\{ENV}\config, so five levels
# up (config, {ENV}, {GUID_BA}, sessions, workspace) is dbug itself.
# No script reads identity dbug_root; the safety journal's dbug_root
# is a separate record and is unchanged.
$IdentityJson = @"
{
  "schema_version": 2,
  "machine_name": "$MachineName",
  "guid_ba": "$GuidBA",
  "guid_ca": "$GuidCA",
  "environment": "$Environment",
  "protocol_version": "$ProtocolVersion",
  "dbug_root": "../../../../..",
  "listen_host": "127.0.0.1",
  "listen_port": $($Script:UbiPort),
  "peer_mode_enabled": false,
  "created_at": "$TimestampIso",
  "updated_at": "$TimestampIso"
}
"@
Write-NewFile -Path $IdentityPath -Content $IdentityJson

Write-Section 'Making your profile and the checklist'
# Client profile, schema v1 (port of initialize_ipo_regime.ps1).
$ProfileJson = @"
{
  "schema_version": 1,
  "created_at": "$TimestampIso",
  "user_name": "$UserNameJson",
  "display_name": "$UserNameJson",
  "dbug_display_name": "$DbugDisplayNameJson",
  "admin_display_name": "$AdminDisplayNameJson",
  "theme": "dark",
  "preferences": {
    "notifications": true
  }
}
"@
Write-NewFile -Path $ClientProfilePath -Content $ProfileJson

# IPO marker: ONE file only, at the GUID_CA config, per Douglas's
# ruling 2026-12-09 07:32 GMT: its mere existence tells us we are in
# the IPO regime phase; it is deleted later when we make the
# transition. Content is {} (valid empty JSON object, Dbug forensic
# ruling 2026-12-21 - no longer zero bytes; readers test existence
# only). The GUID_BA copy the bash installer writes is NOT created
# here.
Write-NewFile -Path $IpoValidatorCaPath -Content '{}'
Write-Ok "Done: your tenancy's folders, secret codes and profile are made. Next: the control service's folders and files."

# ---------------------------------------------------------------------------
# STEP 3 - MATERIALIZE .bughub (bash: R-07 step 3; scaffold layout + A-04/A-05)
#   config/bughub.json (year_port 2026 under orchestrator)
#   .archive/downloads/ (immutable provenance, SPAS-13)
#   db/bugbase.db (A-04; created with the initialize_bughub.ps1 schema)
#   logs/, runtime/ (A-05)
#   runtime/bugbase-schema.sql, runtime/initialize-bugbase.js,
#   runtime/initialize-bugbase.json, runtime/seed-ipo-bootstrap-lease.js,
#   runtime/record-pts.js, src/service.manifest.json, src/package.json,
#   src/config.js, src/database.js, src/logger.js,
#   src/portAllocator.js, src/routes/*.js, src/serviceFactory.js, src/main.js
#   v2.4: go/orchestrator.go beside src/ (compiled GOPROXY=off to
#   go/orchestrator.exe) and runtime/import-journal.js.
#   NOTE: the scaffold says src/main.ts (OPEN-03); this draft writes
#   JavaScript main.js and does not invent a TypeScript rewrite.
#   All embedded files below are reused VERBATIM from the bash installer.
# ---------------------------------------------------------------------------
Write-Section "Step 3 of 6 - Making the control service's folders"
New-Directory $BugHubRoot
New-Directory $BugHubConfigRoot
New-Directory $BugHubDbRoot
New-Directory $BugHubLogsRoot
New-Directory $BugHubRuntimeRoot
New-Directory $BugHubArchiveRoot
New-Directory $BugHubArchiveDownloadsRoot
New-Directory $BugHubSrcRoot
New-Directory $BugHubSrcRoutesRoot
New-Directory $BugHubSrcArchiveRoot
New-Directory $BugHubGoRoot

Write-Section "Writing the control service's settings"
# config/bughub.json - v2 shape: the live v1 layout (orchestrator block
# with year_port and rollover, primary_bugworld block) plus the fields
# the ported orchestrator's config.js requires. year_port sits under
# orchestrator. The rollover instant is the real one from the live file
# (2027-02-06T00:00:00Z). port_doctrine records the settled anchors
# (UCI 2004, UBI 2005). schema_version stays 1. Hierarchy + canonical
# services are declared here at install (seniority declaration is a
# Muse proposal, NOT confirmed - see header); leases live in
# db\bugbase.db and are managed by the dominant Orchestrator.
$HierarchyJson = Get-HierarchyJson
$CanonicalServicesJson = Get-CanonicalServicesJson
$BugHubJson = @"
{
  "schema_version": 1,
  "machine_name": "$MachineName",
  "orchestrator": {
    "year_port": $($Script:BugworldYear),
    "rollover": {
      "new_year_port": $($Script:BugworldYear + 1),
      "iso_instant": "$(if ($Script:NextTransition) { $Script:NextTransition } else { $Script:TransitionInstant })",
      "prior_year_port": $($Script:BugworldYear), "fork_mode": "$($Script:ForkMode)",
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
    "listen_port": $($Script:OrchestratorPort),
    "api_prefix": "/bughub/v1"
  },
  "port_doctrine": {
    "fork_mode": "$($Script:ForkMode)",
    "pair_index": $PairIndexJson,
    "seniority": "$(if ($Seniority) { $Seniority } else { 'root' })",
    "orchestrator_port": $($Script:OrchestratorPort),
    "unelevated_ubi_port": $($Script:UbiPort),
    "dbpa_bump": 10000, "bugworld_year": $($Script:BugworldYear), "orchestrator_year_ending": $($Script:OrchYearEnding),
    "cells": {"direction": "downward", "max_cells": 5, "tens_digits": [9,8,7,6,5], "zero_port_reserved": true},
    "secondary_lease_range_start": null,
    "secondary_lease_range_end": null,
    "unpromoted_uci_port": 2004,
    "unpromoted_ubi_port": 2005,
    "hierarchy": $HierarchyJson,
    "canonical_services": $CanonicalServicesJson
  },
  "primary_bugworld": {
    "uniqueness_check": true,
    "root": "$DbugRootJson",
    "authenticity_check": true
  }
}
"@
Write-NewFile -Path $BugHubConfigPath -Content $BugHubJson

# .bughub\config.json generated from the inline transition table.
$ConfigJson = @"
{
  "bugworld_year": $($Script:BugworldYear),
  "orchestrator_ending": $($Script:OrchYearEnding),
  "transition_instant": "$($Script:TransitionInstant)",
  "next_transition": "$($Script:NextTransition)",
  "fork_mode": "$($Script:ForkMode)",
  "pair_index": $PairIndexJson,
  "orchestrator_port": $($Script:OrchestratorPort),
  "unelevated_ubi_port": $($Script:UbiPort),
  "hierarchy": $HierarchyJson,
  "canonical_services": $CanonicalServicesJson
}
"@
Write-TextFile -Path (Join-Path $BugHubRoot 'config.json') -Content $ConfigJson

Write-Section "Writing the control service's database plan"
# Bugbase schema - port of New-BughubSchemaFile (initialize_bughub.ps1),
# with the v2 corrections: bugworld_instances follows the live database
# shape (OPEN-12, fixed), port_allocations carries block_id, and the
# UCI anchor in the machine registry insert is 2004, the settled
# post-swap value (OPEN-10; the .ps1 wrote the pre-swap 2002).
$SchemaSql = @'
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
'@
Write-NewFile -Path $SchemaPath -Content $SchemaSql

$InitializerJs = @'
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
'@
Write-NewFile -Path $InitializerPath -Content $InitializerJs

# initialize-bugbase.json - written fresh on every run (it holds this
# run's paths, and an old copy must never be reused).
$InitializerJson = @"
{
  "databasePath": "$BugHubDbPathJson",
  "schemaPath": "$SchemaPathJson",
  "machineName": "$MachineName",
  "bughubRoot": "$BugHubRootJson"
}
"@
# Write-TextFile, not Write-NewFile: the comment above this block says
# this config is written fresh on every run and an old copy must never
# be reused - the old Write-NewFile call contradicted that and would
# have kept a stale (in RUN 1, invalid) file.
Write-TextFile -Path $InitializerConfigPath -Content $InitializerJson

Write-Section 'Writing the bootstrap-lease seeder and the PTS recorder'
# runtime/seed-ipo-bootstrap-lease.js - NEW in v2 (OPEN-14, Douglas's
# ruling 2026-12-07 ~21:22 GMT; v2 working draft "UBI on the leased
# 5005"). Records the prior lease agreement for the UBI bootstrap port
# (5005) in the machine database: the PRIMARY instance row, one block
# row for cell 5000-5009 (mode ipo_bootstrap), one allocation row for
# port 5005, and one lifecycle_events row. Idempotent: if port 5005
# already holds an active lease, it leaves it alone.
$SeedJs = @'
'use strict';

// seed-ipo-bootstrap-lease.js - NEW in v2.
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
'@
Write-TextFile -Path $SeedScriptPath -Content $SeedJs

# runtime/record-pts.js - NEW in v2 (OPEN-15, partial). Records the
# materialized PTS in node_pts.
$RecordPtsJs = @'
'use strict';
// record-pts.js - records an unelevated node's PTS + Grade 0 state in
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
'@
Write-TextFile -Path $RecordPtsScriptPath -Content $RecordPtsJs

Write-Section "Recording the control service's database setup (journal-first)"
# RUN22.4 journal-first: no node:sqlite seeding here. The database
# creation record is appended to .bughub\runtime\bugworld-journal.json
# via bugworld-generator; bugbase.db itself is created at the combined
# Python+Node toolchain handover, or during this install by
# import-journal.js when Node is usable and the JavaScript
# Orchestrator is selected (Step 4). The initializer script/config are
# still materialised above for the toolchain stage to inspect/use.
$BugworldJournalPath = Join-Path $BugHubRuntimeRoot 'bugworld-journal.json'
$initializerPayload = Get-Content -LiteralPath $InitializerConfigPath -Raw | ConvertFrom-Json
if (-not (Invoke-JournalAppend -JournalPath $BugworldJournalPath -Kind 'initializer' -Payload $initializerPayload)) {
    Write-Fatal "The control service's database setup could not be recorded in the journal. Please look at the lines just above this message, then run the installer again. If it fails a second time, stop and ask for help - do not delete anything by hand."
}
if (Test-Path -LiteralPath $BugHubDbPath) {
    Write-Warn "Database already exists: $BugHubDbPath (journal records will be imported into it idempotently when Node is usable / at the toolchain handover)"
} elseif ($Script:OrchestratorHandler -eq 'js') {
    Write-Ok "Machine database will be created from the journal by import-journal.js before the JavaScript Orchestrator starts: $BugHubDbPath"
} else {
    Write-Ok "Machine database not created yet (journal-first): records stand in $BugworldJournalPath and bugbase.db is created at the Python+Node toolchain handover."
}
# One-shot helper input cleanup (2026-12-21): initialize-bugbase.json
# holds absolute paths and is only an input to the helper above, so
# it is deleted once that step has succeeded (or was not needed). On
# failure Write-Fatal exits first and the file remains for diagnosis;
# a retry rewrites it fresh. Same rule for the seed/record-pts
# inputs below. delete-in-progress.json is NOT one-shot installer
# input: it is the delete marker supervise honours, semantics
# unchanged.
Remove-Item -LiteralPath $InitializerConfigPath -Force -ErrorAction SilentlyContinue

Write-Section "Recording the bootstrap leases for UBI port $($Script:UbiPort) and UCI port $($Script:UbiPort - 1) (canonical 2004)"
# The prior lease agreement for the UBI bootstrap port, hard-coded into
# the machine database from the beginning (Douglas's ruling 2026-12-07
# ~21:22 GMT; v2 working draft: "UBI on the leased 5005"). The seed
# config is written fresh on every run: it holds this run's GUID_BA /
# GUID_CA, and an old copy must never be reused.
$SeedJson = @"
{
  "databasePath": "$BugHubDbPathJson",
  "instanceId": "$InstanceId",
  "instanceName": "PRIMARY",
  "rootPath": "$DbugRootJson",
  "workspaceRoot": "$WorkspaceRootJson",
  "guidBa": "$GuidBA",
  "guidCa": "$GuidCA",
  "protocolVersion": "$ProtocolVersion",
  "ubiPort": $($Script:UbiPort),
  "uciPort": $($Script:UbiPort - 1),
  "pairIndex": $PairIndexJson,
  "forkMode": "$($Script:ForkMode)"
}
"@
Write-TextFile -Path $SeedConfigPath -Content $SeedJson -Restricted
$seedPayload = Get-Content -LiteralPath $SeedConfigPath -Raw | ConvertFrom-Json
if (-not (Invoke-JournalAppend -JournalPath $BugworldJournalPath -Kind 'seed' -Payload $seedPayload)) {
    Write-Fatal "The bootstrap lease for port $($Script:UbiPort) could not be recorded in the journal. Please look at the lines just above this message, then run the installer again. If it fails a second time, stop and ask for help."
}
Remove-Item -LiteralPath $SeedConfigPath -Force -ErrorAction SilentlyContinue
Write-Ok "Bootstrap leases recorded in the journal for UBI port $($Script:UbiPort) and UCI port $($Script:UbiPort - 1) (one-shot seed input deleted; imported into bugbase.db when Node is usable / at the toolchain handover)."

# Hierarchy declaration + canonical services map, journal-first
# (design decision, NOT confirmed - see header): the pair's
# role/rank/dominant/parent plus the canonical services map mirrored
# to this pair's hundred-block, appended to the generation journal
# for import-journal.js (hierarchy_declaration +
# canonical_service_ports + orchestrator_hierarchy) at handover.
$hierarchyPayload = [ordered]@{
    databasePath = $BugHubDbPath
    bughubRoot = $BugHubRoot
    hierarchy = ($HierarchyJson | ConvertFrom-Json)
    canonicalServices = ($CanonicalServicesJson | ConvertFrom-Json)
    forkMode = $Script:ForkMode
    pairIndex = $PairIndex
    seniority = $(if ($Seniority) { $Seniority } else { 'root' })
    dominantOrchestratorPort = $(if ($Script:DominantBugHub -ieq $BugHubRoot) { [int]$Script:OrchestratorPort } else { $null })
}
if (-not (Invoke-JournalAppend -JournalPath $BugworldJournalPath -Kind 'hierarchy' -Payload $hierarchyPayload)) {
    Write-Fatal "The hierarchy declaration could not be recorded in the journal. Please look at the lines just above this message, then run the installer again."
}
Write-Ok "Hierarchy declaration recorded in the journal: role $($Script:HierarchyRole) rank $($Script:SeniorityRank) dominant $($Script:DominantBugHub)"

# Session bugbase.db (scaffold: BA session db/ holds bugbase.db; OPEN-02).
# Journal-first (RUN22.4): creation (same schema, WITHOUT a
# machine_registry row - a session database, not a machine database)
# and the bugworld_state singleton are journal records, imported by
# import-journal.js when Node is usable / at the toolchain handover.
# Its intended contents are PENDING LOCK.
$sessionPayload = [ordered]@{
    databasePath = $SessionDbPath
    schemaPath = $SchemaPath
}
if (-not (Invoke-JournalAppend -JournalPath $BugworldJournalPath -Kind 'session-schema' -Payload $sessionPayload)) {
    Write-Fatal "Your tenancy's session database setup could not be recorded in the journal. Please run the installer again. If it fails a second time, stop and ask for help - do not delete anything by hand."
}
if (Test-Path -LiteralPath $SessionDbPath) {
    Write-Warn "Session database already exists: $SessionDbPath (journal record imports idempotently)"
} else {
    Write-Ok "Session database recorded in the journal (created at import/handover): $SessionDbPath"
}
# Bugworld-fork state (Dbug 2026-12-21 evening): year + safety lock +
# bug switch live on the Bugworld side, so a client reset cannot lose
# them. Idempotent singleton row; initialize records both switches on.
$statePayload = [ordered]@{
    databasePath = $SessionDbPath
    bugworldYear = [int]$Script:BugworldYear
    safetyLock = $true
    bugSwitch = $true
}
if (-not (Invoke-JournalAppend -JournalPath $BugworldJournalPath -Kind 'session-state' -Payload $statePayload)) {
    Write-Fatal "Bugworld state could not be recorded in the journal."
}
Write-Ok "Bugworld state recorded in the journal (year $($Script:BugworldYear), safety_lock on, bug_switch on): $SessionDbPath"

Write-Section "Writing the control service's description file"
# service.manifest.json - port of build_bughub_orchestrator.ps1, adapted:
# listen_port 19001 -> 2026 (A-01); entry "src/main.js" -> "main.js"
# because the manifest sits in src/ in this layout (A-02).
# WINDOWS PATH FIX (one of only two deviations from verbatim reuse): the
# bash manifest hardcodes the database path as <old-home>/.bughub/db/
# bugbase.db (bash C-05). On Windows that path does not exist, so it is
# replaced here with this run's real path (backslashes doubled, as JSON
# requires). Everything else in the file is verbatim.
$ManifestJson = @'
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
'@
# PSP: manifest stays generic (no port/absolute path written into it).
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'service.manifest.json') -Content $ManifestJson

Write-Section "Writing the control service's package list"
$PackageJson = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'package.json') -Content $PackageJson

# defaults.json removed (Dbug 2026-12-21 evening): it was a stale
# duplicate; only allocation_modes was read, now derived in config.js
# from portAllocator constants. Remove a stale copy left by an
# old-layout install, and src/config only if it is then empty.
$StaleDefaultsPath = Join-Path $BugHubSrcRoot 'config\defaults.json'
if (Test-Path -LiteralPath $StaleDefaultsPath) {
    Remove-Item -LiteralPath $StaleDefaultsPath -Force
    Write-Ok 'Stale src/config/defaults.json removed (allocation_modes now derived from portAllocator constants).'
}
$StaleSrcConfigRoot = Join-Path $BugHubSrcRoot 'config'
if ((Test-Path -LiteralPath $StaleSrcConfigRoot) -and -not (Get-ChildItem -LiteralPath $StaleSrcConfigRoot -Force)) {
    Remove-Item -LiteralPath $StaleSrcConfigRoot -Force
}

Write-Section "Writing the control service's settings reader"
# WINDOWS PATH FIX (the second of only two deviations from verbatim
# reuse): config.js falls back to '<old-home>/.bughub' when the
# BUGHUB_ROOT environment variable is not set. That fallback is replaced
# here with this run's real root (backslashes doubled, as JavaScript
# requires inside a single-quoted string). The installer also sets
# $env:BUGHUB_ROOT before starting the orchestrator, so the fallback
# should never trigger in the installer's own run. Everything else in
# the file is verbatim.
$ConfigJs = @'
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
  // newest file (a repair writes a fresh session). The pre-Option-B
  // workspace/config location is a read-only legacy fallback.
  hint = hint || {};
  if (hint.beside) {
    // bugworld-runtime.json is the legacy pre-rename name (read-only).
    const beside = readJsonFile(path.join(hint.beside, 'bugworld_runtime.json'))
      || readJsonFile(path.join(hint.beside, 'bugworld-runtime.json'));
    if (beside) return beside;
  }
  const sessions = path.join(workspace, 'sessions');
  const cands = [];
  if (fs.existsSync(sessions)) {
    for (const b of fs.readdirSync(sessions)) {
      const bDir = path.join(sessions, b);
      let envs = [];
      try { if (!fs.statSync(bDir).isDirectory()) continue; envs = fs.readdirSync(bDir); } catch (e) { continue; }
      for (const e of envs) {
        // Legacy pre-rename name included read-only for old installs.
        for (const name of ['bugworld_runtime.json', 'bugworld-runtime.json']) {
          const p = path.join(bDir, e, 'config', name);
          const data = readJsonFile(p);
          if (data) { let m = 0; try { m = fs.statSync(p).mtimeMs; } catch (err) {} cands.push({ p, data, m }); }
        }
      }
    }
  }
  if (cands.length) {
    for (const c of cands) {
      if (hint.base && (c.data.guid_ba === hint.base || c.data.guid_ca === hint.base)
          && (!hint.env || String(c.data.env) === String(hint.env))) return c.data;
      if (hint.orchPort && c.data.ports && Number(c.data.ports.orchestrator) === Number(hint.orchPort)) return c.data;
    }
    cands.sort((a, b) => a.m - b.m);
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
'@
# PSP: no absolute path written into config.js; it derives its root.
Write-TextFile -Path (Join-Path $BugHubSrcRoot 'config.js') -Content $ConfigJs

Write-Section "Writing the control service's database file"
$DatabaseJs = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'database.js') -Content $DatabaseJs

Write-Section "Writing the control service's log writer"
$LoggerJs = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'logger.js') -Content $LoggerJs

Write-Section "Writing the control service's port-handling file"
$AllocatorJs = @'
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
 * CANDIDATE names (Love's candidate list, RUN22.2): theia-blueprint
 * -> thea-blueprint (Love 2026-12-27 spelling check), dsa1 ->
 * dsa_1, uci/ubi -> unelevated-uci/-ubi, 2022-2025 added
 * (dsa_2, dsa_3, elevated-uci, elevated-ubi). Ports/offsets of
 * existing entries unchanged; emergency 2000/2010/2020 unchanged.
 */
const CANONICAL_SERVICES = [
    { name: 'emergency-reserve-2000', root_port: 2000, emergency_reserve: true },
    { name: 'tiangan-core', root_port: 2001 },
    { name: 'agent-dashboard', root_port: 2002 },
    { name: 'alias-monitor', root_port: 2003 },
    { name: 'unelevated-uci', root_port: 2004 },
    { name: 'unelevated-ubi', root_port: 2005 },
    { name: 'script-writer', root_port: 2006 },
    { name: 'peer-api', root_port: 2007 },
    { name: 'bugswitch-control', root_port: 2008 },
    { name: 'first-foundation', root_port: 2009 },
    { name: 'emergency-reserve-2010', root_port: 2010, emergency_reserve: true },
    { name: 'thea-blueprint', root_port: 2011 },
    { name: 'gaia-machine', root_port: 2012 },
    { name: 'operations-report', root_port: 2013 },
    { name: 'encoder-model', root_port: 2014 },
    { name: 'secret-moon', root_port: 2015 },
    { name: 'bbc-book-editor', root_port: 2016 },
    { name: 'multiplayer-api', root_port: 2017 },
    { name: 'bank-account-manager', root_port: 2018 },
    { name: 'second-foundation', root_port: 2019 },
    { name: 'emergency-reserve-2020', root_port: 2020, emergency_reserve: true },
    { name: 'dsa_1', root_port: 2021 },
    { name: 'dsa_2', root_port: 2022 },
    { name: 'dsa_3', root_port: 2023 },
    { name: 'elevated-uci', root_port: 2024 },
    { name: 'elevated-ubi', root_port: 2025 },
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
'@
Write-TextFile -Path (Join-Path $BugHubSrcRoot 'portAllocator.js') -Content $AllocatorJs

Write-Section "Writing the control service's health-check page"
$HealthJs = @'
'use strict';

function registerHealthRoutes(router, config, startedAt) {
    router.get(`${config.apiPrefix}/health`, () => {
        return {
            status: 200,
            body: {
                status: 'ok',
                service: config.serviceName,
                handler: 'js',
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoutesRoot 'healthRoutes.js') -Content $HealthJs

Write-Section "Writing the control service's machine pages"
$MachineJs = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoutesRoot 'machineRoutes.js') -Content $MachineJs

Write-Section "Writing the control service's booking pages"
$ReservationJs = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoutesRoot 'reservationRoutes.js') -Content $ReservationJs

Write-Section "Writing the control service's tenancy pages"
$InstanceJs = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoutesRoot 'instanceRoutes.js') -Content $InstanceJs

Write-Section "Writing the control service's port-lease pages"
$LeaseJs = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoutesRoot 'leaseRoutes.js') -Content $LeaseJs

Write-Section "Writing the control service's starter file"
$FactoryJs = @'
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
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'serviceFactory.js') -Content $FactoryJs

Write-Section "Writing the control service's main file"
$MainJs = @'
'use strict';

const { createService } = require('./serviceFactory');

const service = createService();

service.start();
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'main.js') -Content $MainJs

Write-Section "Writing the Go bootstrap Orchestrator (source beside src\)"
# v2.4: go\orchestrator.go sits beside src\ for the user to inspect
# and build from source rather than receive unintelligible binary code;
# it is compiled here with GOPROXY=off to go\orchestrator.exe (a
# missing Go toolchain only warns - the JavaScript Orchestrator may
# still be the selected handler). runtime\import-journal.js is the
# handover importer run before a JavaScript start when this pair's own
# journal exists.
$OrchestratorGoSource = @'
// orchestrator.go — the Bug World .bughub Orchestrator, Go bootstrap.
//
// Why this file exists (Love's ruling, 2026-12-27): the canonical
// Orchestrator is JavaScript (.bughub/src/main.js, Node >= 22.5,
// node:sqlite bugbase.db) and is always materialised. But a brand-new
// user in the IPO (Initial Probationary Onboarding) phase may not have
// Node installed yet, just as they may not have Python for the node
// servers. So during IPO this small Go program stands in for the
// Orchestrator on the SAME SPAS (standard port allocation schema) year
// port — 2026 in Bug World 2026 — speaking the same health and
// heartbeat contracts. The lesson is the same one level up: services
// bind the port SPAS gives them, whoever is running them.
//
// Later, when the user installs the Node toolchain, they stop this Go
// bootstrap, import its journal into bugbase.db
// (runtime/import-journal.js), and start the JavaScript Orchestrator on
// the same port. Exactly one Orchestrator binds the year port at a time.
//
// Source-first: this file is meant to be read. It uses only the Go
// standard library, so it builds offline with nothing to fetch:
//
//	go build -o orchestrator orchestrator.go
//
// Go's standard library has no SQLite driver, so instead of bugbase.db
// this bootstrap keeps its state in a versioned JSON journal
// (.bughub/runtime/orchestrator-journal.json), written atomically
// (write a temp file, then rename over the old one, so a crash cannot
// leave a half-written journal). The journal is NOT a second leasing
// authority: port allocation beyond the canonical SPAS ports stays with
// the JavaScript Orchestrator, and this bootstrap says so in plain
// words if asked (fail closed, never guess).
//
// Configuration comes from the same file the JavaScript Orchestrator
// reads: .bughub/config/bughub.json (control.listen_host,
// control.listen_port, control.api_prefix, machine_name,
// orchestrator.year_port). The .bughub root is taken from --bughub-root
// or the BUGHUB_ROOT environment variable, exactly as src/config.js
// does. For sandbox tests only, BUGHUB_BOOTSTRAP_PORT may override the
// listen port (the SPAS year port is still reported in /health).
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"sort"
	"strconv"
	"sync"
	"syscall"
	"time"
)

// journalVersion is the on-disk journal format version. The importer
// refuses a journal whose version it does not understand.
const journalVersion = 1

// heartbeat timing, matching the JavaScript Orchestrator: nodes beat
// every 15s, stale after 45s, offline after 60s.
const (
	heartbeatIntervalSeconds = 15
	staleAfterSeconds        = 45
	offlineAfterSeconds      = 60
)

// ---- configuration (.bughub/config/bughub.json, shared with the JS) ----

type machineConfig struct {
	SchemaVersion int    `json:"schema_version"`
	MachineName   string `json:"machine_name"`
	Orchestrator  struct {
		YearPort int `json:"year_port"`
	} `json:"orchestrator"`
	Control struct {
		ListenHost string `json:"listen_host"`
		ListenPort int    `json:"listen_port"`
		APIPrefix  string `json:"api_prefix"`
	} `json:"control"`
	PortDoctrine struct {
		BugworldYear int    `json:"bugworld_year"`
		Scenario     string `json:"scenario"`
		ForkMode     string `json:"fork_mode"`
	} `json:"port_doctrine"`
}

type config struct {
	bughubRoot string
	journal    string
	ownerFile  string
	machine    machineConfig
	listenHost string
	listenPort int // actual port bound (SPAS year port, or sandbox override)
	yearPort   int // SPAS year port from config, always reported
	apiPrefix  string
	startedAt  time.Time
}

// ---- journal state (versioned JSON, atomic writes) ----

// heartbeatRow mirrors one mcp_server_heartbeats row in bugbase.db, so
// the importer can copy it across field for field.
type heartbeatRow struct {
	ServerKey        string `json:"server_key"`
	Service          string `json:"service"`
	Node             string `json:"node"`
	Elevation        string `json:"elevation"`
	Port             int    `json:"port"`
	CanonicalPort    int    `json:"canonical_port"`
	PortEnding       int    `json:"port_ending"`
	InstanceID       string `json:"instance_id"`
	GUIDBA           string `json:"guid_ba"`
	GUIDCA           string `json:"guid_ca"`
	ProcessID        int    `json:"process_id"`
	Status           string `json:"status"`
	Health           string `json:"health"`
	Event            string `json:"event"`
	StartedAt        string `json:"started_at"`
	FirstSeenAt      string `json:"first_seen_at"`
	LastSeenAt       string `json:"last_seen_at"`
	LastStatusChange string `json:"last_status_change"`
	HeartbeatCount   int    `json:"heartbeat_count"`
}

// instanceRow mirrors the bugworld_instances fields the IPO phase needs.
type instanceRow struct {
	InstanceID      string `json:"instance_id"`
	InstanceName    string `json:"instance_name"`
	RootPath        string `json:"root_path"`
	WorkspaceRoot   string `json:"workspace_root"`
	GUIDBA          string `json:"guid_ba"`
	GUIDCA          string `json:"guid_ca"`
	Env             string `json:"env"`
	Scenario        string `json:"scenario"`
	BugworldYear    int    `json:"bugworld_year"`
	ProtocolVersion string `json:"protocol_version"`
	IsPrimary       bool   `json:"is_primary"`
	Status          string `json:"status"`
	Health          string `json:"health"`
	RegisteredAt    string `json:"registered_at"`
	LastHeartbeatAt string `json:"last_heartbeat_at"`
	UpdatedAt       string `json:"updated_at"`
}

type journal struct {
	Version    int                      `json:"journal_version"`
	Handler    string                   `json:"handler"`
	BughubRoot string                   `json:"bughub_root"`
	YearPort   int                      `json:"year_port"`
	Instance   *instanceRow             `json:"instance"`
	Heartbeats map[string]*heartbeatRow `json:"heartbeats"`
	UpdatedAt  string                   `json:"updated_at"`
}

// store guards the journal: every change is saved to disk before the
// HTTP reply is sent, so a reply never claims more than the disk knows.
type store struct {
	mu   sync.Mutex
	cfg  *config
	data *journal
}

func nowISO() string {
	return time.Now().UTC().Format("2006-01-02T15:04:05.000Z")
}

func loadJournal(cfg *config) (*journal, error) {
	raw, err := os.ReadFile(cfg.journal)
	if os.IsNotExist(err) {
		return &journal{
			Version: journalVersion, Handler: "go-bootstrap",
			BughubRoot: cfg.bughubRoot, YearPort: cfg.yearPort,
			Heartbeats: map[string]*heartbeatRow{},
		}, nil
	}
	if err != nil {
		return nil, err
	}
	var j journal
	if err := json.Unmarshal(raw, &j); err != nil {
		return nil, fmt.Errorf("the Orchestrator journal %s is damaged and cannot be read (%v). Nothing has been changed; ask for help before deleting it", cfg.journal, err)
	}
	if j.Version != journalVersion {
		return nil, fmt.Errorf("the Orchestrator journal %s is version %d and this bootstrap understands version %d. Nothing has been changed", cfg.journal, j.Version, journalVersion)
	}
	// Identity lock: a journal written for a different .bughub root must
	// never be adopted silently — that would be the wrong Bug World.
	if j.BughubRoot != "" && j.BughubRoot != cfg.bughubRoot {
		return nil, fmt.Errorf("the Orchestrator journal belongs to a different Bug World root (%s), not this one (%s). Refusing to start; nothing has been changed", j.BughubRoot, cfg.bughubRoot)
	}
	if j.Heartbeats == nil {
		j.Heartbeats = map[string]*heartbeatRow{}
	}
	return &j, nil
}

// save writes the journal atomically: temp file in the same folder,
// fsync, then rename over the old journal.
func (s *store) save() error {
	s.data.UpdatedAt = nowISO()
	raw, err := json.MarshalIndent(s.data, "", "  ")
	if err != nil {
		return err
	}
	dir := filepath.Dir(s.cfg.journal)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".orchestrator-journal-*.tmp")
	if err != nil {
		return err
	}
	tmpName := tmp.Name()
	if _, err := tmp.Write(append(raw, '\n')); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		return err
	}
	if err := tmp.Sync(); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		return err
	}
	if err := tmp.Close(); err != nil {
		os.Remove(tmpName)
		return err
	}
	return os.Rename(tmpName, s.cfg.journal)
}

// ---- small helpers ----

func writeJSON(w http.ResponseWriter, status int, body interface{}) {
	raw, _ := json.Marshal(body)
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	w.Write(raw)
}

func plainError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]interface{}{"error": message})
}

func readBody(r *http.Request) (map[string]interface{}, error) {
	raw, err := io.ReadAll(io.LimitReader(r.Body, 1<<20))
	if err != nil {
		return nil, err
	}
	if len(raw) == 0 {
		return map[string]interface{}{}, nil
	}
	var body map[string]interface{}
	if err := json.Unmarshal(raw, &body); err != nil {
		return nil, err
	}
	return body, nil
}

func str(body map[string]interface{}, key string) string {
	if v, ok := body[key].(string); ok {
		return v
	}
	return ""
}

func num(body map[string]interface{}, key string) int {
	if v, ok := body[key].(float64); ok {
		return int(v)
	}
	return 0
}

// effectiveStatus matches the JavaScript registry: online <=45s,
// stale <=60s, offline after that.
func effectiveStatus(lastSeenAt string, now time.Time) string {
	seen, err := time.Parse("2006-01-02T15:04:05.000Z", lastSeenAt)
	if err != nil {
		return "offline"
	}
	age := now.Sub(seen).Seconds()
	if age <= staleAfterSeconds {
		return "online"
	}
	if age <= offlineAfterSeconds {
		return "stale"
	}
	return "offline"
}

// ---- HTTP handlers (same contracts as the JavaScript Orchestrator) ----

type server struct {
	cfg   *config
	store *store
}

func (s *server) health(w http.ResponseWriter, r *http.Request) {
	s.store.mu.Lock()
	inst := s.store.data.Instance
	heartbeats := len(s.store.data.Heartbeats)
	s.store.mu.Unlock()
	var instance interface{}
	if inst != nil {
		instance = map[string]interface{}{
			"instance_id": inst.InstanceID, "instance_name": inst.InstanceName,
			"guid_ba": inst.GUIDBA, "env": inst.Env, "scenario": inst.Scenario,
			"root_path": inst.RootPath,
		}
	}
	// Same fields as src/routes/healthRoutes.js, plus honest disclosure
	// of who is standing in: handler, year/port, instance (dbugm's
	// condition), so nobody mistakes the bootstrap for the canonical JS.
	writeJSON(w, 200, map[string]interface{}{
		"status":          "ok",
		"service":         "bughub-orchestrator",
		"handler":         "go-bootstrap",
		"scope":           "machine",
		"machine_name":    s.cfg.machine.MachineName,
		"bughub_root":     s.cfg.bughubRoot,
		"schema_version":  1,
		"listen_host":     s.cfg.listenHost,
		"listen_port":     s.cfg.listenPort,
		"year_port":       s.cfg.yearPort,
		"bugworld_year":   s.cfg.machine.PortDoctrine.BugworldYear,
		"instance":        instance,
		"heartbeats":      heartbeats,
		"journal_version": journalVersion,
		"ipo_precedence":  "go-bootstrap",
		"uptime":          int(time.Since(s.cfg.startedAt).Seconds()),
		"timestamp":       nowISO(),
	})
}

func (s *server) machine(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, 200, map[string]interface{}{
		"machine_name":    s.cfg.machine.MachineName,
		"bughub_root":     s.cfg.bughubRoot,
		"database_path":   filepath.Join(s.cfg.bughubRoot, "db", "bugbase.db"),
		"database_driver": "json-journal (go-bootstrap; bugbase.db arrives with the JavaScript Orchestrator)",
		"listen_host":     s.cfg.listenHost,
		"listen_port":     s.cfg.listenPort,
		"api_prefix":      s.cfg.apiPrefix,
		"handler":         "go-bootstrap",
		"schema_version":  1,
	})
}

func (s *server) heartbeat(w http.ResponseWriter, r *http.Request) {
	body, err := readBody(r)
	if err != nil {
		plainError(w, 400, "the heartbeat was not readable JSON; nothing was recorded")
		return
	}
	node, port := str(body, "node"), num(body, "port")
	if node == "" || port == 0 {
		// Same refusal as the JavaScript Orchestrator.
		plainError(w, 400, "node and port are required")
		return
	}
	serverKey := str(body, "server_key")
	if serverKey == "" {
		serverKey = fmt.Sprintf("%s:%d", node, port)
	}
	now := nowISO()

	s.store.mu.Lock()
	defer s.store.mu.Unlock()
	// Identity check: once an instance is registered, a heartbeat naming
	// a different GUID_BA belongs to a different Bug World — refuse it
	// in plain words rather than mixing registries.
	if inst := s.store.data.Instance; inst != nil && inst.GUIDBA != "" {
		if g := str(body, "guid_ba"); g != "" && g != inst.GUIDBA {
			plainError(w, 409, "this heartbeat names a different Bug World instance (guid_ba) from the one registered with this Orchestrator. Refusing it; nothing was recorded")
			return
		}
	}
	row, existed := s.store.data.Heartbeats[serverKey]
	if !existed {
		row = &heartbeatRow{ServerKey: serverKey, FirstSeenAt: now, LastStatusChange: now}
		s.store.data.Heartbeats[serverKey] = row
	} else if row.Status != "online" {
		row.LastStatusChange = now
	}
	row.Service = str(body, "service")
	row.Node = node
	row.Elevation = str(body, "elevation")
	if row.Elevation == "" {
		row.Elevation = "unelevated"
	}
	row.Port = port
	row.CanonicalPort = num(body, "canonical_port")
	row.PortEnding = num(body, "port_ending")
	row.InstanceID = str(body, "instance_id")
	row.GUIDBA = str(body, "guid_ba")
	row.GUIDCA = str(body, "guid_ca")
	row.ProcessID = num(body, "pid")
	row.Status = "online"
	row.Health = str(body, "health")
	if row.Health == "" {
		row.Health = "ok"
	}
	row.Event = str(body, "event")
	if row.Event == "" {
		row.Event = "heartbeat"
	}
	row.StartedAt = str(body, "started_at")
	row.LastSeenAt = now
	row.HeartbeatCount++
	if inst := s.store.data.Instance; inst != nil && row.InstanceID != "" && row.InstanceID == inst.InstanceID {
		inst.LastHeartbeatAt = now
		inst.Health = "ok"
		inst.UpdatedAt = now
	}
	if err := s.store.save(); err != nil {
		plainError(w, 500, "the heartbeat could not be written to the journal: "+err.Error())
		return
	}
	// Same reply shape as the JavaScript Orchestrator, plus handler.
	writeJSON(w, 200, map[string]interface{}{
		"status": "ok", "boss": "bughub-orchestrator", "handler": "go-bootstrap",
		"server_key": serverKey, "last_seen_at": row.LastSeenAt,
		"heartbeat_count": row.HeartbeatCount,
	})
}

func (s *server) listServers(w http.ResponseWriter, r *http.Request) {
	s.store.mu.Lock()
	rows := make([]*heartbeatRow, 0, len(s.store.data.Heartbeats))
	for _, row := range s.store.data.Heartbeats {
		rows = append(rows, row)
	}
	s.store.mu.Unlock()
	sort.Slice(rows, func(i, j int) bool { return rows[i].Port < rows[j].Port })
	now := time.Now().UTC()
	out := make([]map[string]interface{}, 0, len(rows))
	for _, row := range rows {
		raw, _ := json.Marshal(row)
		var m map[string]interface{}
		json.Unmarshal(raw, &m)
		m["effective_status"] = effectiveStatus(row.LastSeenAt, now)
		seen, _ := time.Parse("2006-01-02T15:04:05.000Z", row.LastSeenAt)
		m["last_seen_age_seconds"] = int(now.Sub(seen).Seconds())
		out = append(out, m)
	}
	writeJSON(w, 200, map[string]interface{}{
		"status": "ok", "count": len(out), "handler": "go-bootstrap",
		"heartbeat_interval_seconds": heartbeatIntervalSeconds,
		"stale_after_seconds":        staleAfterSeconds,
		"offline_after_seconds":      offlineAfterSeconds,
		"mcp_servers":                out,
	})
}

func (s *server) registerInstance(w http.ResponseWriter, r *http.Request) {
	body, err := readBody(r)
	if err != nil {
		plainError(w, 400, "the registration was not readable JSON; nothing was recorded")
		return
	}
	name, rootPath := str(body, "instance_name"), str(body, "root_path")
	if name == "" || rootPath == "" {
		plainError(w, 400, "instance_name and root_path are required")
		return
	}
	if primary, _ := body["is_primary"].(bool); primary {
		plainError(w, 403, "PRIMARY BUGWORLD instances are not eligible for .bughub port leasing")
		return
	}
	if _, err := os.Stat(rootPath); err != nil {
		plainError(w, 400, "root_path does not exist: "+rootPath)
		return
	}
	now := nowISO()
	s.store.mu.Lock()
	defer s.store.mu.Unlock()
	existing := s.store.data.Instance
	// Identity lock: one bootstrap, one Bug World instance. A second,
	// different instance (different root or GUID_BA) is refused, not
	// merged — the journal must never become a second authority.
	if existing != nil {
		sameRoot := existing.RootPath == rootPath
		sameGUID := existing.GUIDBA == "" || str(body, "guid_ba") == "" || existing.GUIDBA == str(body, "guid_ba")
		if !sameRoot || !sameGUID {
			plainError(w, 409, "a different Bug World instance is already registered with this Orchestrator. Refusing the new registration; nothing was recorded. Stop this Orchestrator and check which Bug World owns this port")
			return
		}
	}
	inst := existing
	reconciled := existing != nil
	if inst == nil {
		inst = &instanceRow{RegisteredAt: now}
		s.store.data.Instance = inst
	}
	if id := str(body, "instance_id"); id != "" {
		inst.InstanceID = id
	}
	if inst.InstanceID == "" {
		inst.InstanceID = fmt.Sprintf("go-bootstrap-%d", time.Now().Unix())
	}
	inst.InstanceName = name
	inst.RootPath = rootPath
	inst.WorkspaceRoot = str(body, "workspace_root")
	inst.GUIDBA = str(body, "guid_ba")
	inst.GUIDCA = str(body, "guid_ca")
	inst.Env = str(body, "env")
	inst.Scenario = str(body, "scenario")
	inst.BugworldYear = s.cfg.machine.PortDoctrine.BugworldYear
	inst.ProtocolVersion = str(body, "protocol_version")
	inst.Status = "registered"
	inst.Health = "unknown"
	inst.UpdatedAt = now
	if inst.LastHeartbeatAt == "" {
		inst.LastHeartbeatAt = now
	}
	if err := s.store.save(); err != nil {
		plainError(w, 500, "the registration could not be written to the journal: "+err.Error())
		return
	}
	status := 201
	if reconciled {
		status = 200
	}
	writeJSON(w, status, map[string]interface{}{
		"instance_id": inst.InstanceID, "instance_name": inst.InstanceName,
		"root_path": inst.RootPath, "workspace_root": inst.WorkspaceRoot,
		"guid_ba": inst.GUIDBA, "guid_ca": inst.GUIDCA,
		"protocol_version": inst.ProtocolVersion, "is_primary": false,
		"status": "registered", "health": "unknown",
		"registered_at": inst.RegisteredAt, "reconciled": reconciled,
		"handler": "go-bootstrap",
	})
}

func (s *server) instanceHeartbeat(w http.ResponseWriter, r *http.Request, instanceID string) {
	body, err := readBody(r)
	if err != nil {
		plainError(w, 400, "the heartbeat was not readable JSON; nothing was recorded")
		return
	}
	health := str(body, "health")
	if health == "" {
		health = "ok"
	}
	if health != "ok" && health != "degraded" && health != "unhealthy" {
		plainError(w, 400, "health must be one of: ok, degraded, unhealthy")
		return
	}
	s.store.mu.Lock()
	defer s.store.mu.Unlock()
	inst := s.store.data.Instance
	if inst == nil || inst.InstanceID != instanceID {
		plainError(w, 404, "BUGWORLD instance not found: "+instanceID)
		return
	}
	now := nowISO()
	inst.LastHeartbeatAt = now
	inst.Health = health
	inst.UpdatedAt = now
	if err := s.store.save(); err != nil {
		plainError(w, 500, "the heartbeat could not be written to the journal: "+err.Error())
		return
	}
	writeJSON(w, 200, map[string]interface{}{
		"status": "ok", "instance_id": instanceID, "health": health,
		"last_heartbeat_at": now, "handler": "go-bootstrap",
	})
}

// portLeasesFailClosed: allocation beyond the canonical SPAS ports is
// the JavaScript Orchestrator's authority. The bootstrap refuses in
// plain words instead of inventing leases (fail closed).
func (s *server) portLeasesFailClosed(w http.ResponseWriter, r *http.Request) {
	plainError(w, 501, "port leasing is not available from the Go bootstrap Orchestrator. In the IPO phase services use their canonical SPAS ports only; install the Node toolchain and hand over to the JavaScript Orchestrator for port leases. Nothing was allocated")
}

func (s *server) routes() http.Handler {
	mux := http.NewServeMux()
	p := s.cfg.apiPrefix
	mux.HandleFunc("GET "+p+"/health", s.health)
	mux.HandleFunc("GET "+p+"/machine", s.machine)
	mux.HandleFunc("POST "+p+"/mcp-servers/heartbeat", s.heartbeat)
	mux.HandleFunc("GET "+p+"/mcp-servers", s.listServers)
	mux.HandleFunc("POST "+p+"/instances/register", s.registerInstance)
	mux.HandleFunc("POST "+p+"/instances/{id}/heartbeat", func(w http.ResponseWriter, r *http.Request) {
		s.instanceHeartbeat(w, r, r.PathValue("id"))
	})
	mux.HandleFunc(p+"/port-leases", s.portLeasesFailClosed)
	mux.HandleFunc(p+"/port-leases/", s.portLeasesFailClosed)
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		plainError(w, 404, "Endpoint not found")
	})
	// CORS, same as serviceFactory.js: the dashboard polls health from
	// the browser.
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type")
		if r.Method == http.MethodOptions {
			w.WriteHeader(204)
			return
		}
		mux.ServeHTTP(w, r)
	})
}

// ---- startup: config, foreign-holder refusal, ownership proof ----

func loadConfig(root string) (*config, error) {
	if root == "" {
		root = os.Getenv("BUGHUB_ROOT")
	}
	if root == "" {
		return nil, fmt.Errorf("no .bughub root given. Start me with --bughub-root /path/to/.bughub or set BUGHUB_ROOT, the same way the JavaScript Orchestrator is started")
	}
	abs, err := filepath.Abs(root)
	if err != nil {
		return nil, err
	}
	configPath := filepath.Join(abs, "config", "bughub.json")
	raw, err := os.ReadFile(configPath)
	if err != nil {
		return nil, fmt.Errorf("BUGHUB machine configuration not found: %s. Nothing has been started", configPath)
	}
	var machine machineConfig
	if err := json.Unmarshal(raw, &machine); err != nil {
		return nil, fmt.Errorf("the configuration %s is damaged and cannot be read (%v). Nothing has been started", configPath, err)
	}
	cfg := &config{
		bughubRoot: abs,
		journal:    filepath.Join(abs, "runtime", "orchestrator-journal.json"),
		ownerFile:  filepath.Join(abs, "runtime", "orchestrator-owner.json"),
		machine:    machine,
		listenHost: machine.Control.ListenHost,
		listenPort: machine.Control.ListenPort,
		yearPort:   machine.Orchestrator.YearPort,
		apiPrefix:  machine.Control.APIPrefix,
		startedAt:  time.Now(),
	}
	if cfg.listenHost == "" {
		cfg.listenHost = "127.0.0.1"
	}
	if cfg.apiPrefix == "" {
		cfg.apiPrefix = "/bughub/v1"
	}
	if cfg.yearPort == 0 {
		cfg.yearPort = cfg.listenPort
	}
	// Sandbox-only port override (tests run beside a live Bug World).
	// /health still reports the true SPAS year port.
	if v := os.Getenv("BUGHUB_BOOTSTRAP_PORT"); v != "" {
		port, err := strconv.Atoi(v)
		if err != nil || port < 1 || port > 65535 {
			return nil, fmt.Errorf("BUGHUB_BOOTSTRAP_PORT %q is not a valid port. Nothing has been started", v)
		}
		cfg.listenPort = port
	}
	return cfg, nil
}

// probeHolder asks whoever already holds our port who they are, so we
// can refuse a foreign holder (or a duplicate of ourselves) in plain
// words instead of crashing on bind. Returns nil if the port is free.
func probeHolder(cfg *config) error {
	addr := net.JoinHostPort(cfg.listenHost, strconv.Itoa(cfg.listenPort))
	conn, err := net.DialTimeout("tcp", addr, 400*time.Millisecond)
	if err != nil {
		return nil // nobody there: the port is ours to bind
	}
	conn.Close()
	client := &http.Client{Timeout: 2 * time.Second}
	resp, err := client.Get("http://" + addr + cfg.apiPrefix + "/health")
	if err != nil {
		return fmt.Errorf("port %d is already held by something that does not answer as a Bug World Orchestrator. Refusing to start; nothing has been changed. Stop whatever holds port %d, or check for another Bug World", cfg.listenPort, cfg.listenPort)
	}
	defer resp.Body.Close()
	var health map[string]interface{}
	json.NewDecoder(io.LimitReader(resp.Body, 1<<20)).Decode(&health)
	holderRoot, _ := health["bughub_root"].(string)
	holder, _ := health["handler"].(string)
	if holder == "" {
		holder = "js"
	}
	if holderRoot == cfg.bughubRoot {
		return fmt.Errorf("an Orchestrator for this Bug World is already running on port %d (handler=%s). Exactly one Orchestrator binds the year port, so this bootstrap will not start a second one", cfg.listenPort, holder)
	}
	return fmt.Errorf("port %d is already held by a different Bug World's Orchestrator (root %s, handler=%s). Refusing to start; nothing has been changed", cfg.listenPort, holderRoot, holder)
}

// writeOwnerFile records ownership proof for stop/delete scripts:
// who bound the year port, for which root, since when.
func writeOwnerFile(cfg *config) error {
	owner := map[string]interface{}{
		"handler": "go-bootstrap", "pid": os.Getpid(),
		"bughub_root": cfg.bughubRoot, "listen_host": cfg.listenHost,
		"listen_port": cfg.listenPort, "year_port": cfg.yearPort,
		"started_at": nowISO(),
	}
	raw, _ := json.MarshalIndent(owner, "", "  ")
	if err := os.MkdirAll(filepath.Dir(cfg.ownerFile), 0o755); err != nil {
		return err
	}
	return os.WriteFile(cfg.ownerFile, append(raw, '\n'), 0o644)
}

func logLine(message string, fields map[string]interface{}) {
	entry := map[string]interface{}{
		"timestamp": nowISO(), "level": "info", "message": message,
	}
	for k, v := range fields {
		entry[k] = v
	}
	raw, _ := json.Marshal(entry)
	fmt.Println(string(raw))
}

func main() {
	rootFlag := flag.String("bughub-root", "", "path to the .bughub folder (or set BUGHUB_ROOT)")
	flag.Parse()

	cfg, err := loadConfig(*rootFlag)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot start:", err)
		os.Exit(1)
	}
	data, err := loadJournal(cfg)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot start:", err)
		os.Exit(1)
	}
	if err := probeHolder(cfg); err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot start:", err)
		os.Exit(1)
	}
	srv := &server{cfg: cfg, store: &store{cfg: cfg, data: data}}
	httpServer := &http.Server{
		Addr:    net.JoinHostPort(cfg.listenHost, strconv.Itoa(cfg.listenPort)),
		Handler: srv.routes(),
	}
	listener, err := net.Listen("tcp", httpServer.Addr)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Go bootstrap Orchestrator cannot start: port %d could not be bound (%v). Nothing has been changed\n", cfg.listenPort, err)
		os.Exit(1)
	}
	if err := writeOwnerFile(cfg); err != nil {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator cannot write its ownership file:", err)
		os.Exit(1)
	}
	logLine("BUGHUB orchestrator listening (go-bootstrap)", map[string]interface{}{
		"listen_host": cfg.listenHost, "listen_port": cfg.listenPort,
		"year_port": cfg.yearPort, "bughub_root": cfg.bughubRoot,
		"health_path": cfg.apiPrefix + "/health",
	})

	// Graceful stop on SIGTERM/SIGINT: finish the journal, remove the
	// ownership file, free the year port for the JavaScript handover.
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGTERM, syscall.SIGINT)
	go func() {
		<-stop
		logLine("BUGHUB orchestrator stopping (go-bootstrap)", map[string]interface{}{
			"listen_port": cfg.listenPort,
		})
		httpServer.Close()
	}()
	if err := httpServer.Serve(listener); err != nil && err != http.ErrServerClosed {
		fmt.Fprintln(os.Stderr, "Go bootstrap Orchestrator stopped with an error:", err)
		os.Exit(1)
	}
	os.Remove(cfg.ownerFile)
	logLine("BUGHUB orchestrator stopped (go-bootstrap); year port free", map[string]interface{}{
		"listen_port": cfg.listenPort,
	})
}
'@
Write-NewFile -Path (Join-Path $BugHubGoRoot 'orchestrator.go') -Content ($OrchestratorGoSource + "`n")
$ImportJournalJs = @'
'use strict';
/*
 * import-journal.js — journal-first handover into bugbase.db.
 *
 * Love's rulings (2026-12-27/28), staged path: a new user needs no
 * Python, no Node and no Go to initialize IPO. The Go bootstrap
 * Orchestrator holds the SPAS year port and keeps its state in a
 * versioned JSON journal (.bughub/runtime/orchestrator-journal.json),
 * and bugworld-generator records every database-seeding step in the
 * generation journal (.bughub/runtime/bugworld-journal.json),
 * because Go's standard library has no SQLite. bugbase.db is
 * created at the combined Python+Node toolchain handover, not
 * required at Grade 0. When Node is usable (toolchain stage, or
 * during initialize when the JavaScript Orchestrator is selected),
 * this script:
 *
 *   node import-journal.js --bughub-root /path/to/.bughub
 *
 * creates .bughub/db/bugbase.db if it does not exist yet (schema
 * from runtime/bugbase-schema.sql) and imports, idempotently:
 *   - generation journal entries: initializer (machine
 *     registry), seed (instance + bootstrap
 *     leases), hierarchy (hierarchy_declaration +
 *     canonical_service_ports + orchestrator_hierarchy),
 *     record-pts and grade0 (node_pts in the pair bugbase, grade0
 *     also mirrored to the client bugbase), session-schema and
 *     session-state (the session bugbase.db);
 *   - the Go-bootstrap Orchestrator journal: instance registration
 *     and heartbeat registry, plus exactly one synthesised
 *     handover transition event.
 * Running it twice changes nothing the second time. A journal that
 * belongs to a different .bughub root, is damaged, or is a version
 * this importer does not understand is refused in plain words and
 * nothing is written from it. Unknown generation entry kinds are
 * reported and skipped, never silently dropped.
 *
 * Source-first: plain Node >= 22.5, node:sqlite only, no dependencies.
 */
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const { DatabaseSync } = require('node:sqlite');

const JOURNAL_VERSION = 1;

function fail(message) {
  console.error('Journal import cannot run: ' + message + '. Nothing has been changed.');
  process.exit(1);
}

function parseArgs(argv) {
  const args = { bughubRoot: process.env.BUGHUB_ROOT || '', journal: '', bugworldJournal: '', database: '' };
  for (let i = 2; i < argv.length; i++) {
    if (argv[i] === '--bughub-root') args.bughubRoot = argv[++i] || '';
    else if (argv[i] === '--journal') args.journal = argv[++i] || '';
    else if (argv[i] === '--bugworld-journal') args.bugworldJournal = argv[++i] || '';
    else if (argv[i] === '--database') args.database = argv[++i] || '';
    else fail('unknown option ' + argv[i] + ' (expected --bughub-root, --journal, --bugworld-journal or --database)');
  }
  if (!args.bughubRoot) {
    fail('no .bughub root given. Run me with --bughub-root /path/to/.bughub or set BUGHUB_ROOT');
  }
  args.bughubRoot = path.resolve(args.bughubRoot);
  if (!args.journal) args.journal = path.join(args.bughubRoot, 'runtime', 'orchestrator-journal.json');
  if (!args.bugworldJournal) args.bugworldJournal = path.join(args.bughubRoot, 'runtime', 'bugworld-journal.json');
  if (!args.database) args.database = path.join(args.bughubRoot, 'db', 'bugbase.db');
  return args;
}

function readJournal(file, label) {
  if (!fs.existsSync(file)) return null;
  let journal;
  try {
    journal = JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch (error) {
    fail('the ' + label + ' journal ' + file + ' is damaged and cannot be read (' + error.message + ')');
  }
  if (journal.journal_version !== JOURNAL_VERSION) {
    fail('the ' + label + ' journal is version ' + journal.journal_version + ' and this importer understands version ' + JOURNAL_VERSION);
  }
  return journal;
}

function tableExists(database, tableName) {
  return Boolean(database.prepare(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?").get(tableName));
}

function ensureColumn(database, tableName, columnName, columnDefinition) {
  const columns = database.prepare('PRAGMA table_info(' + tableName + ')').all().map(r => r.name);
  if (columns.length && !columns.includes(columnName)) {
    database.exec('ALTER TABLE ' + tableName + ' ADD COLUMN ' + columnName + ' ' + columnDefinition);
  }
}

function ensureNodePts(database) {
  database.exec(`CREATE TABLE IF NOT EXISTS node_pts (
    pts_id TEXT PRIMARY KEY, instance_id TEXT NOT NULL, node_base_name TEXT NOT NULL,
    node_classification TEXT NOT NULL, pts_type TEXT NOT NULL CHECK (pts_type IN ('UCI','UBI','OTHER')),
    pts_path TEXT NOT NULL UNIQUE, materialization_state TEXT NOT NULL DEFAULT 'not_materialized',
    materialized_at TEXT, grade TEXT NOT NULL DEFAULT '0', node_role TEXT,
    elevation TEXT NOT NULL DEFAULT 'unelevated', grade_checked_at TEXT, grade_evidence TEXT,
    created_at TEXT NOT NULL, updated_at TEXT NOT NULL)`);
  for (const [name, def] of [['grade', "TEXT NOT NULL DEFAULT '0'"], ['node_role', 'TEXT'],
      ['elevation', "TEXT NOT NULL DEFAULT 'unelevated'"], ['grade_checked_at', 'TEXT'], ['grade_evidence', 'TEXT']]) {
    ensureColumn(database, 'node_pts', name, def);
  }
}

function resolveInstanceId(database, instanceId, rootPath) {
  try {
    if (!tableExists(database, 'bugworld_instances')) return instanceId;
    if (database.prepare('SELECT instance_id FROM bugworld_instances WHERE instance_id = ?').get(instanceId)) return instanceId;
    if (rootPath) {
      const byRoot = database.prepare('SELECT instance_id FROM bugworld_instances WHERE root_path = ?').get(rootPath);
      if (byRoot) return byRoot.instance_id;
    }
    const any = database.prepare('SELECT instance_id FROM bugworld_instances ORDER BY created_at LIMIT 1').get();
    if (any) return any.instance_id;
  } catch (e) { /* fall through to the journalled id */ }
  return instanceId;
}

function upsertNodePts(database, entry, now) {
  const grade = String(entry.grade === undefined || entry.grade === null ? '0.1' : entry.grade);
  if (!['0', '0.1', '0.2'].includes(grade)) {
    fail('a journal node record has grade ' + grade + '; Grade 0 family only (0, 0.1, 0.2)');
  }
  const matState = grade === '0' ? 'not_materialized' : 'materialized';
  ensureNodePts(database);
  const existing = database.prepare('SELECT pts_id FROM node_pts WHERE pts_path = ?').get(entry.ptsPath);
  if (existing) {
    database.prepare(`UPDATE node_pts SET grade = ?, node_role = ?, elevation = 'unelevated',
      materialization_state = ?,
      materialized_at = CASE WHEN ? = 'materialized' THEN COALESCE(materialized_at, ?) ELSE materialized_at END,
      grade_checked_at = ?, grade_evidence = ?, updated_at = ? WHERE pts_path = ?`)
      .run(grade, entry.nodeRole || entry.role || null, matState, matState, now, now,
        entry.gradeEvidence || null, now, entry.ptsPath);
  } else {
    database.prepare(`INSERT INTO node_pts (pts_id, instance_id, node_base_name, node_classification,
        pts_type, pts_path, materialization_state, materialized_at, grade, node_role,
        elevation, grade_checked_at, grade_evidence, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'unelevated', ?, ?, ?, ?)`)
      .run(crypto.randomUUID(),
        resolveInstanceId(database, entry.instanceId, entry.rootPath),
        entry.nodeBaseName, entry.nodeClassification, entry.ptsType || entry.node || 'UBI',
        entry.ptsPath, matState, matState === 'materialized' ? now : null, grade,
        entry.nodeRole || entry.role || null, now, entry.gradeEvidence || null, now, now);
  }
}

function applySeedLease(database, config, now) {
  for (const key of ['instanceId', 'instanceName', 'rootPath', 'workspaceRoot', 'guidBa', 'guidCa', 'protocolVersion']) {
    if (!config[key]) fail('a seed-ipo-bootstrap-lease journal entry is missing ' + key);
  }
  ensureColumn(database, 'port_allocations', 'block_id', 'TEXT');
  ensureColumn(database, 'bugworld_instances', 'guid_ba', 'TEXT');
  ensureColumn(database, 'bugworld_instances', 'guid_ca', 'TEXT');
  ensureColumn(database, 'bugworld_instances', 'workspace_root', 'TEXT');
  ensureColumn(database, 'bugworld_instances', 'protocol_version', 'TEXT');
  ensureColumn(database, 'bugworld_instances', 'health', "TEXT DEFAULT 'unknown'");
  ensureColumn(database, 'bugworld_instances', 'registered_at', 'TEXT');
  ensureColumn(database, 'bugworld_instances', 'last_heartbeat_at', 'TEXT');
  ensureColumn(database, 'bugworld_instances', 'deregistered_at', 'TEXT');
  const seedPorts = [
    { port: Number(config.ubiPort), service: 'ubi-bootstrap', label: 'UBI' },
    { port: Number(config.uciPort || (Number(config.ubiPort) - 1)), service: 'uci-bootstrap', label: 'UCI' }
  ].filter((entry, index, all) => entry.port > 0 && all.findIndex(e => e.port === entry.port) === index);
  const existingByPort = new Map();
  for (const entry of seedPorts) {
    const row = database.prepare(
      "SELECT allocation_id, block_id FROM port_allocations WHERE port = ? AND lease_state = 'active'").get(entry.port);
    if (row) existingByPort.set(entry.port, row);
  }
  const missingPorts = seedPorts.filter(entry => !existingByPort.has(entry.port));
  database.prepare(`INSERT OR IGNORE INTO bugworld_instances (
      instance_id, instance_name, root_path, workspace_root, guid_ba, guid_ca,
      protocol_version, is_primary, status, health, created_at, updated_at,
      registered_at, last_heartbeat_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, 0, 'registered', 'unknown', ?, ?, ?, ?)`)
    .run(config.instanceId, config.instanceName, config.rootPath, config.workspaceRoot,
      config.guidBa, config.guidCa, config.protocolVersion, now, now, now, now);
  if (!missingPorts.length) return 0;
  const instanceRow = database.prepare('SELECT instance_id FROM bugworld_instances WHERE root_path = ?').get(config.rootPath);
  const instanceId = instanceRow.instance_id;
  let blockId = null;
  for (const row of existingByPort.values()) { if (row.block_id) { blockId = row.block_id; break; } }
  const reuseBlock = Boolean(blockId);
  if (!blockId) blockId = crypto.randomUUID();
  if (!reuseBlock) {
    const cellStart = Math.floor(seedPorts[0].port / 10) * 10;
    database.prepare(`INSERT INTO port_allocation_blocks (
        block_id, instance_id, start_port, end_port, service_count,
        allocation_mode, lease_state, allocated_at)
      VALUES (?, ?, ?, ?, ?, 'ipo_bootstrap', 'active', ?)`)
      .run(blockId, instanceId, cellStart, cellStart + 9, seedPorts.length, now);
  }
  for (const entry of missingPorts) {
    database.prepare(`INSERT INTO port_allocations (
        allocation_id, instance_id, service_name, port, protocol,
        allocation_mode, lease_state, allocated_at, block_id)
      VALUES (?, ?, ?, ?, 'tcp', 'ipo_bootstrap', 'active', ?, ?)`)
      .run(crypto.randomUUID(), instanceId, entry.service, entry.port, now, blockId);
  }
  database.prepare(`INSERT INTO lifecycle_events (
      event_id, instance_id, event_type, event_status, payload_json, created_at)
    VALUES (?, ?, 'ipo_bootstrap_lease_seeded', 'recorded', ?, ?)`)
    .run(crypto.randomUUID(), instanceId,
      JSON.stringify({ block_id: blockId, ports: missingPorts.map(e => e.port),
        ubi_port: seedPorts[0].port, uci_port: seedPorts.length > 1 ? seedPorts[1].port : null,
        pair_index: config.pairIndex === undefined ? null : config.pairIndex,
        fork_mode: config.forkMode || null, allocation_mode: 'ipo_bootstrap',
        source: 'bugworld-journal' }), now);
  return missingPorts.length;
}

function applyHierarchy(database, payload, now) {
  const h = payload.hierarchy || {};
  const c = payload.canonicalServices || {};
  database.exec(`CREATE TABLE IF NOT EXISTS hierarchy_declaration (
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
    CREATE TABLE IF NOT EXISTS orchestrator_hierarchy (
      bughub_root TEXT PRIMARY KEY, pair_folder TEXT, role TEXT,
      dominant_kind TEXT, depth INTEGER, pair_index INTEGER,
      parent_bughub_root TEXT, dominant_bughub_root TEXT,
      declared_seniority TEXT, verification TEXT, mismatch_json TEXT,
      updated_at TEXT NOT NULL);`);
  database.prepare('INSERT OR REPLACE INTO hierarchy_declaration VALUES (1, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)')
    .run(h.design_status || h.seniority_declaration_status || 'declared_at_install',
      h.role || 'dominant', Number(h.seniority_rank || 0),
      (h.central_hub_manages_bindings || h.central_hub) ? 1 : 0,
      h.dominant_bughub || h.dominant_bughub_root || null,
      payload.dominantOrchestratorPort !== undefined && payload.dominantOrchestratorPort !== null
        ? payload.dominantOrchestratorPort
        : (h.dominant_orchestrator_port === undefined ? null : h.dominant_orchestrator_port),
      h.defers_to || h.parent_bughub_root || null,
      h.parent_orchestrator_port === undefined ? null : h.parent_orchestrator_port,
      h.project_root || null, h.top_folder_name || null,
      h.total_instances === undefined ? null : h.total_instances,
      payload.forkMode || null,
      payload.pairIndex === undefined || payload.pairIndex === null ? null : Number(payload.pairIndex),
      payload.seniority || 'root', now);
  const base = Number(c.service_base_port || c.base || 2000);
  const emergency = new Set((c.emergency_reserved_ports || []).map(Number));
  if (Array.isArray(c.services)) {
    // Shell shape: [{offset, port, name, emergency_reserved}]
    for (const svc of c.services) {
      const port = Number(svc.port);
      if (!port) continue;
      database.prepare('INSERT OR REPLACE INTO canonical_service_ports VALUES (?, ?, ?, ?, ?)')
        .run(Number(svc.offset === undefined ? port - base : svc.offset), port, svc.name,
          svc.emergency_reserved ? 1 : 0, base);
    }
  } else {
    const services = c.services || {};
    for (const name of Object.keys(services)) {
      const port = Number(services[name].port);
      if (!port) continue;
      database.prepare('INSERT OR REPLACE INTO canonical_service_ports VALUES (?, ?, ?, ?, ?)')
        .run(port - base, port, name, emergency.has(port) ? 1 : 0, base);
    }
  }
  for (const port of emergency) {
    database.prepare('INSERT OR REPLACE INTO canonical_service_ports VALUES (?, ?, ?, 1, ?)')
      .run(port - base, port, 'emergency-reserved', base);
  }
  if (payload.bughubRoot) {
    database.prepare(`INSERT INTO orchestrator_hierarchy (
        bughub_root, pair_folder, role, dominant_kind, depth, pair_index,
        parent_bughub_root, dominant_bughub_root, declared_seniority,
        verification, mismatch_json, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'declared_at_install_journal', NULL, ?)
      ON CONFLICT(bughub_root) DO UPDATE SET
        role = excluded.role, pair_index = excluded.pair_index,
        parent_bughub_root = excluded.parent_bughub_root,
        dominant_bughub_root = excluded.dominant_bughub_root,
        declared_seniority = excluded.declared_seniority,
        verification = excluded.verification, updated_at = excluded.updated_at`)
      .run(payload.bughubRoot, path.dirname(payload.bughubRoot), h.role || null, null, null,
        payload.pairIndex === undefined || payload.pairIndex === null ? null : Number(payload.pairIndex),
        h.defers_to || h.parent_bughub_root || null, h.dominant_bughub || h.dominant_bughub_root || null, payload.seniority || 'root', now);
  }
}

function applySessionEntry(entry, now) {
  const payload = entry.payload || {};
  if (!payload.databasePath) fail('a ' + entry.kind + ' journal entry has no databasePath');
  fs.mkdirSync(path.dirname(payload.databasePath), { recursive: true });
  const existed = fs.existsSync(payload.databasePath);
  const database = new DatabaseSync(payload.databasePath);
  try {
    database.exec('PRAGMA journal_mode = WAL;');
    database.exec('PRAGMA foreign_keys = ON;');
    if (entry.kind === 'session-schema' || entry.kind === 'session-database') {
      if (!existed) {
        if (!payload.schemaPath || !fs.existsSync(payload.schemaPath)) {
          fail('the session database schema was not found: ' + payload.schemaPath);
        }
        database.exec(fs.readFileSync(payload.schemaPath, 'utf8'));
      }
    } else if (entry.kind === 'session-state' || entry.kind === 'bugworld-state') {
      database.exec(`CREATE TABLE IF NOT EXISTS bugworld_state (
        id INTEGER PRIMARY KEY CHECK (id = 1), bugworld_year INTEGER NOT NULL,
        safety_lock INTEGER NOT NULL CHECK (safety_lock IN (0,1)),
        bug_switch INTEGER NOT NULL CHECK (bug_switch IN (0,1)),
        recorded_at TEXT NOT NULL)`);
      for (const [name, def] of [['bugworld_year', 'INTEGER NOT NULL DEFAULT 2026'],
          ['safety_lock', 'INTEGER NOT NULL DEFAULT 1'],
          ['bug_switch', 'INTEGER NOT NULL DEFAULT 1'],
          ['recorded_at', "TEXT NOT NULL DEFAULT ''"]]) {
        ensureColumn(database, 'bugworld_state', name, def);
      }
      database.prepare('INSERT OR REPLACE INTO bugworld_state (id, bugworld_year, safety_lock, bug_switch, recorded_at) VALUES (1, ?, ?, ?, ?)')
        .run(Number(payload.bugworldYear), payload.safetyLock ? 1 : 0, payload.bugSwitch ? 1 : 0, now);
    }
  } finally {
    database.close();
  }
}

function main() {
  const args = parseArgs(process.argv);
  const orchJournal = readJournal(args.journal, 'Orchestrator');
  const bwJournal = readJournal(args.bugworldJournal, 'generation');
  if (!orchJournal && !bwJournal) {
    fail('no journal was found: neither ' + args.journal + ' nor ' + args.bugworldJournal + ' exists');
  }
  if (orchJournal && orchJournal.bughub_root &&
      path.resolve(orchJournal.bughub_root) !== args.bughubRoot) {
    fail('the Orchestrator journal belongs to a different Bug World root (' +
      orchJournal.bughub_root + '), not this one (' + args.bughubRoot + ')');
  }
  if (bwJournal && bwJournal.kind && bwJournal.kind !== 'bugworld-generation') {
    fail('the generation journal kind is ' + bwJournal.kind + ', not bugworld-generation');
  }
  const entries = bwJournal && Array.isArray(bwJournal.entries) ? bwJournal.entries : [];
  const initEntry = entries.find(e => e.kind === 'initializer' || e.kind === 'initialize-bugbase');

  // Create bugbase.db from the journal when it does not exist yet:
  // this is the toolchain handover creating the database, exactly as
  // journal-first intends. An existing database is imported into
  // idempotently and never overwritten.
  fs.mkdirSync(path.dirname(args.database), { recursive: true });
  const database = new DatabaseSync(args.database);
  database.exec('PRAGMA journal_mode = WAL;');
  database.exec('PRAGMA foreign_keys = ON;');
  if (!tableExists(database, 'machine_registry')) {
    const schemaPath = (initEntry && initEntry.payload && initEntry.payload.schemaPath) ||
      path.join(args.bughubRoot, 'runtime', 'bugbase-schema.sql');
    if (!fs.existsSync(schemaPath)) {
      database.close();
      fail('the database schema was not found: ' + schemaPath + ' (needed to create ' + args.database + ' from the journal)');
    }
    database.exec(fs.readFileSync(schemaPath, 'utf8'));
  }

  const now = new Date().toISOString();
  let instanceImported = 0;
  let heartbeatsImported = 0;
  let generationApplied = 0;
  const unknownKinds = [];
  const sessionEntries = [];
  const clientGradeEntries = [];

  database.exec('BEGIN');
  try {
    // Machine registry from the initialize-bugbase entry, once.
    if (initEntry && initEntry.payload) {
      const cfg = initEntry.payload;
      const count = database.prepare('SELECT COUNT(*) AS count FROM machine_registry').get().count;
      if (!count) {
        database.prepare(`INSERT INTO machine_registry (machine_id, machine_name, bughub_root, database_path,
            first_foundation_start, first_foundation_end, second_foundation_start, second_foundation_end,
            machine_control_start, machine_control_end, unpromoted_uci_port, unpromoted_ubi_port,
            bughub_control_port, schema_version, created_at, updated_at)
          VALUES (lower(hex(randomblob(16))), ?, ?, ?, 2001, 2009, 2011, 2019, 2020, 2029, 2004, 2005, 2026, 1, ?, ?)`)
          .run(cfg.machineName, cfg.bughubRoot, cfg.databasePath || args.database, now, now);
      }
      generationApplied++;
    }

    for (const entry of entries) {
      const payload = entry.payload || {};
      switch (entry.kind) {
        case 'initializer':
        case 'initialize-bugbase':
          break; // handled above
        case 'seed':
        case 'seed-ipo-bootstrap-lease':
          applySeedLease(database, payload, now);
          generationApplied++;
          break;
        case 'hierarchy':
        case 'hierarchy-declaration':
          applyHierarchy(database, payload, now);
          generationApplied++;
          break;
        case 'record-pts':
          upsertNodePts(database, payload, now);
          generationApplied++;
          break;
        case 'grade0':
        case 'grade0-node-pts':
          upsertNodePts(database, payload, now);
          if (payload.clientDatabasePath) clientGradeEntries.push(payload);
          generationApplied++;
          break;
        case 'session-schema':
        case 'session-database':
        case 'session-state':
        case 'bugworld-state':
          sessionEntries.push(entry);
          generationApplied++;
          break;
        case 'client-records':
        case 'manifest-check':
        case 'node-status':
        case 'safety-lock':
        case 'services-manifest-record':
          // Client-side records with no pair-DB table of their own:
          // kept verbatim in generation_records, idempotent by a
          // deterministic key, never silently dropped.
          database.exec(`CREATE TABLE IF NOT EXISTS generation_records (
            record_key TEXT PRIMARY KEY, kind TEXT NOT NULL,
            payload_json TEXT NOT NULL, recorded_at TEXT NOT NULL)`);
          database.prepare(`INSERT OR REPLACE INTO generation_records
            (record_key, kind, payload_json, recorded_at) VALUES (?, ?, ?, ?)`)
            .run(entry.kind + ':' + JSON.stringify(payload), entry.kind,
              JSON.stringify(payload), entry.recorded_at || now);
          generationApplied++;
          break;
        default:
          unknownKinds.push(entry.kind);
      }
    }

    if (orchJournal) {
      // Same tables the JavaScript Orchestrator creates in instanceRoutes.js.
      database.prepare(`CREATE TABLE IF NOT EXISTS mcp_server_heartbeats (
          server_key TEXT PRIMARY KEY, service TEXT, node TEXT, elevation TEXT,
          port INTEGER, canonical_port INTEGER, port_ending INTEGER,
          instance_id TEXT, guid_ba TEXT, guid_ca TEXT, process_id INTEGER,
          status TEXT, health TEXT, event TEXT, started_at TEXT,
          first_seen_at TEXT, last_seen_at TEXT, last_status_change TEXT,
          heartbeat_count INTEGER NOT NULL DEFAULT 0)`).run();
      database.prepare(`CREATE TABLE IF NOT EXISTS mcp_server_events (
          id INTEGER PRIMARY KEY AUTOINCREMENT, server_key TEXT NOT NULL,
          from_status TEXT, to_status TEXT NOT NULL, at TEXT NOT NULL)`).run();
      const inst = orchJournal.instance;
      if (inst && inst.instance_id) {
        const existing = database.prepare(
          'SELECT instance_id FROM bugworld_instances WHERE instance_id = ? OR root_path = ? LIMIT 1'
        ).get(inst.instance_id, inst.root_path);
        if (existing) {
          database.prepare(`UPDATE bugworld_instances SET
              instance_name = ?, root_path = ?, workspace_root = ?,
              guid_ba = ?, guid_ca = ?, protocol_version = ?,
              status = 'registered', health = COALESCE(?, health),
              updated_at = ?, registered_at = COALESCE(registered_at, ?),
              last_heartbeat_at = COALESCE(?, last_heartbeat_at),
              deregistered_at = NULL
            WHERE instance_id = ?`).run(
            inst.instance_name, inst.root_path, inst.workspace_root || null,
            inst.guid_ba || null, inst.guid_ca || null,
            inst.protocol_version || null, inst.health || null, now,
            inst.registered_at || now, inst.last_heartbeat_at || null,
            existing.instance_id);
        } else {
          database.prepare(`INSERT INTO bugworld_instances (
              instance_id, instance_name, root_path, workspace_root,
              guid_ba, guid_ca, protocol_version, is_primary, status,
              health, created_at, updated_at, registered_at, last_heartbeat_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, 0, 'registered', ?, ?, ?, ?, ?)`).run(
            inst.instance_id, inst.instance_name, inst.root_path,
            inst.workspace_root || null, inst.guid_ba || null,
            inst.guid_ca || null, inst.protocol_version || null,
            inst.health || 'unknown', inst.registered_at || now, now,
            inst.registered_at || now, inst.last_heartbeat_at || now);
        }
        instanceImported = 1;
      }
      const upsert = database.prepare(`INSERT INTO mcp_server_heartbeats (
          server_key, service, node, elevation, port, canonical_port,
          port_ending, instance_id, guid_ba, guid_ca, process_id, status,
          health, event, started_at, first_seen_at, last_seen_at,
          last_status_change, heartbeat_count)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(server_key) DO UPDATE SET
          service = excluded.service, node = excluded.node,
          elevation = excluded.elevation, port = excluded.port,
          canonical_port = excluded.canonical_port,
          port_ending = excluded.port_ending,
          instance_id = excluded.instance_id, guid_ba = excluded.guid_ba,
          guid_ca = excluded.guid_ca, process_id = excluded.process_id,
          status = excluded.status, health = excluded.health,
          event = excluded.event, started_at = excluded.started_at,
          first_seen_at = MIN(first_seen_at, excluded.first_seen_at),
          last_seen_at = MAX(last_seen_at, excluded.last_seen_at),
          last_status_change = excluded.last_status_change,
          heartbeat_count = MAX(heartbeat_count, excluded.heartbeat_count)`);
      for (const row of Object.values(orchJournal.heartbeats || {})) {
        upsert.run(
          row.server_key, row.service || null, row.node,
          row.elevation || 'unelevated', row.port,
          row.canonical_port || null, row.port_ending || null,
          row.instance_id || null, row.guid_ba || null, row.guid_ca || null,
          row.process_id || null, row.status || 'online',
          row.health || 'ok', row.event || 'heartbeat',
          row.started_at || null, row.first_seen_at, row.last_seen_at,
          row.last_status_change, row.heartbeat_count || 0);
        heartbeatsImported++;
      }
      // Handover transition event, synthesised exactly once.
      const handoverKey = 'orchestrator-handover:' + args.bughubRoot;
      const handoverExisting = database.prepare(
        'SELECT id FROM mcp_server_events WHERE server_key = ? AND to_status = ? LIMIT 1'
      ).get(handoverKey, 'handover_go_bootstrap_to_js');
      if (!handoverExisting) {
        database.prepare(
          'INSERT INTO mcp_server_events (server_key, from_status, to_status, at) VALUES (?, ?, ?, ?)'
        ).run(handoverKey, 'go-bootstrap', 'handover_go_bootstrap_to_js', now);
      }
    }
    // Exactly one synthesised handover event per root, whichever
    // journal(s) were imported (Love ruling 2026-12-27).
    database.exec(`CREATE TABLE IF NOT EXISTS mcp_server_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT, server_key TEXT NOT NULL,
        from_status TEXT, to_status TEXT NOT NULL, at TEXT NOT NULL)`);
    const handoverKey2 = 'orchestrator-handover:' + args.bughubRoot;
    const handoverExisting2 = database.prepare(
      'SELECT id FROM mcp_server_events WHERE server_key = ? AND to_status = ? LIMIT 1'
    ).get(handoverKey2, 'handover_go_bootstrap_to_js');
    if (!handoverExisting2) {
      database.prepare(
        'INSERT INTO mcp_server_events (server_key, from_status, to_status, at) VALUES (?, ?, ?, ?)'
      ).run(handoverKey2, 'go-bootstrap', 'handover_go_bootstrap_to_js', now);
    }
    database.exec('COMMIT');
  } catch (error) {
    database.exec('ROLLBACK');
    database.close();
    fail('the import failed and was rolled back (' + error.message + ')');
  }

  // Session + client databases are separate files; each entry is
  // idempotent, so a failure here is fixed by running the import again.
  for (const entry of sessionEntries) applySessionEntry(entry, now);
  const clientDbs = new Map();
  for (const payload of clientGradeEntries) {
    if (!clientDbs.has(payload.clientDatabasePath)) {
      fs.mkdirSync(path.dirname(payload.clientDatabasePath), { recursive: true });
      const clientDb = new DatabaseSync(payload.clientDatabasePath);
      clientDb.exec('PRAGMA journal_mode = WAL;');
      clientDbs.set(payload.clientDatabasePath, clientDb);
    }
    upsertNodePts(clientDbs.get(payload.clientDatabasePath), payload, now);
  }
  for (const clientDb of clientDbs.values()) clientDb.close();

  let heartbeatRows = 0;
  if (tableExists(database, 'mcp_server_heartbeats')) {
    heartbeatRows = database.prepare(
      'SELECT COUNT(*) AS count FROM mcp_server_heartbeats').get().count;
  }
  database.close();
  if (unknownKinds.length) {
    console.log('WARN unknown generation journal entry kind(s) skipped (not imported): ' +
      Array.from(new Set(unknownKinds)).join(', '));
  }
  console.log(JSON.stringify({
    status: 'ok', imported_instance: instanceImported,
    imported_heartbeats: heartbeatsImported,
    heartbeat_rows_in_bugbase: heartbeatRows,
    generation_entries_applied: generationApplied,
    unknown_entry_kinds: Array.from(new Set(unknownKinds)),
    journal: orchJournal ? args.journal : null,
    bugworld_journal: bwJournal ? args.bugworldJournal : null,
    database: args.database,
    note: 'idempotent: running again changes nothing; bugbase.db created from the journal if it did not exist'
  }));
}

main();
'@
Write-NewFile -Path (Join-Path $BugHubRuntimeRoot 'import-journal.js') -Content ($ImportJournalJs + "`n")
$OrchestratorGoReady = Build-OrchestratorGoBootstrap -BugHubRoot $BugHubRoot
if (-not $OrchestratorGoReady) {
    Write-Warn 'The Go bootstrap Orchestrator is materialised as source only (no orchestrator.exe yet). That only matters if the Go handler is selected; see the handler selection message above.'
}
# RUN22.4: bugworld-generator.exe beside bugworld-generator.go in
# .bughub\go\ (verified prebuilt, or compiled from source).
$GeneratorReady = Build-GeneratorBinary -BugHubRoot $BugHubRoot
if (-not $GeneratorReady) {
    Write-Warn 'bugworld-generator is materialised as source only (no bugworld-generator.exe yet in .bughub\go). Generation in this run used the verified temp copy; install Go or use a build shipping the verified prebuilt to have it in place.'
}


# ---------------------------------------------------------------------------
# OVERLAY portAllocator v2.2 drafts: downward five cells, zero-reserve,
# DBPA recording, leases through bugbase.db. Copied from
# ..\orchestrator\ when present; otherwise the REAL v2.2 allocator
# embedded above (byte-identical to orchestrator/portAllocator.v2.2-
# draft.js, RUN4 2026-12-20) is used - no stub, standalone-safe.
# ---------------------------------------------------------------------------
$OrchDraftDir = $null
if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    $OrchDraftDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'orchestrator'
}
if ($OrchDraftDir -and (Test-Path -LiteralPath (Join-Path $OrchDraftDir 'portAllocator.v2.2-draft.js'))) {
    $allocatorPath = Join-Path $BugHubSrcRoot 'portAllocator.js'
    Copy-Item -LiteralPath (Join-Path $OrchDraftDir 'portAllocator.v2.2-draft.js') -Destination $allocatorPath -Force
    $allocatorText = [System.IO.File]::ReadAllText($allocatorPath)
    $allocatorBase = 5000 + $Script:OrchYearEnding
    $allocatorText = $allocatorText -replace 'const ORCHESTRATOR_BASE_PORT = \d+;( // derived:[^\r\n]*)?', "const ORCHESTRATOR_BASE_PORT = $allocatorBase; // derived: 5000 + Bugworld year ending"
    [System.IO.File]::WriteAllText($allocatorPath, $allocatorText, (New-Object System.Text.UTF8Encoding($false)))
    foreach ($pair in @(
        @('database.v2.2-draft.js', (Join-Path $BugHubSrcRoot 'database.js')),
        @('serviceFactory.v2.2-draft.js', (Join-Path $BugHubSrcRoot 'serviceFactory.js')),
        @('leaseRoutes.v2.2-draft.js', (Join-Path $BugHubSrcRoutesRoot 'leaseRoutes.js'))
    )) {
        $srcFile = Join-Path $OrchDraftDir $pair[0]
        if (Test-Path -LiteralPath $srcFile) { Copy-Item -LiteralPath $srcFile -Destination $pair[1] -Force }
    }
    Write-Ok 'portAllocator v2.2 draft overlay applied (downward cells, bugbase.db leases).'
} else {
    $allocatorPath = Join-Path $BugHubSrcRoot 'portAllocator.js'
    if (Test-Path -LiteralPath $allocatorPath) {
        $allocatorText = [System.IO.File]::ReadAllText($allocatorPath)
        $allocatorBase = 5000 + $Script:OrchYearEnding
        $allocatorText = $allocatorText -replace 'const ORCHESTRATOR_BASE_PORT = \d+;( // derived:[^\r\n]*)?', "const ORCHESTRATOR_BASE_PORT = $allocatorBase; // derived: 5000 + Bugworld year ending"
        [System.IO.File]::WriteAllText($allocatorPath, $allocatorText, (New-Object System.Text.UTF8Encoding($false)))
    }
    Write-Ok 'portAllocator: real v2.2 allocator embedded in this script used (five lease cells (endings 50-99), bugbase.db leases); no overlay beside script needed.'
}

# ---------------------------------------------------------------------------
# STEP 4 - INSTALL, DRY-RUN, START ORCHESTRATOR, VERIFY HEALTH (bash: R-07 step 4)
#   Per the .ps1 build script's "Next controlled validation": npm install,
#   then node src/main.js --dry-run. In the scaffold layout the service
#   root is .bughub/src/, so the commands run there as "node main.js"
#   (A-02). The orchestrator must bind port 2026 (R-04).
#   The orchestrator inherits $env:BUGHUB_ROOT from this script, so
#   config.js finds its settings (see the Step 3 path fix).
# ---------------------------------------------------------------------------
$OrchestratorPidFile = Join-Path $BugHubRuntimeRoot 'orchestrator.pid'
$OrchestratorLog = Join-Path $BugHubLogsRoot 'orchestrator.log'
$OrchestratorErrorLog = Join-Path $BugHubLogsRoot 'orchestrator-error.log'
$OrchestratorStarted = $false
if ($QuietTenancy) {
    Write-Section 'Step 4 of 6 - Quiet tenancy: control service NOT started'
} else {
if ($Script:OrchestratorHandler -ne 'js') {
    Write-Section "Step 4 of 6 - Go bootstrap Orchestrator (handler=go-bootstrap)"
    Write-Info "npm install and the node main.js test run are skipped: $($Script:OrchestratorHandlerReason). The Go bootstrap starts where node main.js would have started, on the same SPAS year port $($Script:OrchestratorPort), with the same runtime\orchestrator.pid and logs\orchestrator.log."
    Write-Info 'Journal-first: database records stand in runtime\bugworld-journal.json; bugbase.db is created at the combined Python+Node toolchain handover by runtime\import-journal.js. Nothing is lost and no database is needed at Grade 0.'
    $env:BUGHUB_ROOT = $BugHubRoot
} else {
Write-Section "Step 4 of 6 - Creating/importing bugbase.db from the journal (Node usable, JavaScript Orchestrator selected)"
$env:BUGHUB_ROOT = $BugHubRoot
if (-not (Invoke-OrchestratorJournalImport -BugHubRoot $BugHubRoot)) {
    Write-Fatal 'The journal import into bugbase.db failed, so the JavaScript Orchestrator was not started over unimported journals. The journals are left in place; see the lines above, then run the installer again.'
}
Write-Section "Step 4 of 6 - Installing the control service's extra pieces"
$env:BUGHUB_ROOT = $BugHubRoot
$packageJsonPath = Join-Path $BugHubSrcRoot 'package.json'
$hasDependencies = $false
if (Test-Path -LiteralPath $packageJsonPath) {
    try {
        $packageJson = Get-Content -LiteralPath $packageJsonPath -Raw | ConvertFrom-Json
        foreach ($section in @('dependencies', 'devDependencies')) {
            $deps = $packageJson.$section
            if ($deps -and @($deps.PSObject.Properties).Count -gt 0) { $hasDependencies = $true }
        }
    } catch { $hasDependencies = $true }
}
if (-not $hasDependencies) {
    Write-Ok 'Extra pieces: package.json declares no dependencies, so npm install is skipped entirely (nothing to fetch, no audit/fund noise).'
} else {
    Push-Location $BugHubSrcRoot
    try {
        & npm install --no-audit --no-fund
        if ($LASTEXITCODE -ne 0) { Write-Fatal "The control service's extra pieces could not be installed. Please check that this computer is connected to the internet, then run the installer again. If it fails a second time, stop and ask for help." }
    } finally {
        Pop-Location
    }
    Write-Ok 'Extra pieces installed (npm install --no-audit --no-fund).'
}

Write-Section 'Test-running the control service without starting it'
Push-Location $BugHubSrcRoot
try {
    & node main.js --dry-run
    if ($LASTEXITCODE -ne 0) { Write-Fatal 'The control service would not start in its test run. The details are in the lines just above. Please stop and ask for help - do not try to start it by hand.' }
} finally {
    Pop-Location
}
Write-Ok 'The test run passed - the control service starts cleanly.'
}

Write-Section ('Starting the control service (handler=' + $Script:OrchestratorHandler + ')')
# RUN 3 fix (2026-12-09): Start-Process refuses to send normal output
# and errors to the SAME file, so errors go to their own file (inside
# Start-OrchestratorProcess). v2.4: the selected handler starts here -
# node main.js (after importing this pair's own journal) or the Go
# bootstrap go\orchestrator.exe - same pid file, same logs.
$OrchestratorProcess = Start-OrchestratorProcess -BugHubRoot $BugHubRoot -LogsRoot $BugHubLogsRoot -RuntimeRoot $BugHubRuntimeRoot
if ($null -eq $OrchestratorProcess) {
    Write-Fatal "The control service (handler=$($Script:OrchestratorHandler)) could not be started. See the messages above and the logs at $OrchestratorLog and $OrchestratorErrorLog. Nothing else was started; fix the cause (install Node.js 22.5 or newer, or Go) and run the installer again."
}
Write-Ok "The control service is running (handler=$($Script:OrchestratorHandler); its process number is in $OrchestratorPidFile; its log is at $OrchestratorLog, errors at $OrchestratorErrorLog)"

Write-Section 'Checking the control service answers'
for ($attempt = 1; $attempt -le 30; $attempt++) {
    try {
        $null = Invoke-RestMethod -Uri "http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health" -UseBasicParsing -Method Get -TimeoutSec 5 -ErrorAction Stop
        $OrchestratorStarted = $true
        break
    } catch {
        Start-Sleep -Seconds 1
    }
}
if (-not $OrchestratorStarted) {
    Write-Fatal "The control service started but did not answer within 30 seconds. Its logs are at $OrchestratorLog and $OrchestratorErrorLog - please look at the last lines of those files. If you cannot see the problem, stop and ask for help."
}
Write-Ok "The control service answers: http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health"
Update-PidFileFromListener -PidFile $OrchestratorPidFile -Port ([int]$Script:OrchestratorPort) -Label 'Orchestrator'
Write-Info "Next: building your server's path."

}

# ---------------------------------------------------------------------------
# STEP 5 - MATERIALIZE THE UBI PTS (bash: R-07 step 5)
#   Memory wall ends at {ENV} (R-06). code_name = base_name when even,
#   base_name + "-" when odd (OCCR, USER-RULED, S-01). One directory per
#   code_name character; derived pair = last two characters combined;
#   then mcp/server.py. The bash installer computes this with embedded
#   Python (EOF_PTS); here the same rules are computed in PowerShell.
#   node_type (corrected Dbug 2026-12-16, OPEN-V22-5): $UbiNodeType was
#   classified from GUID_BA at generation time by Get-NodeTypeForGuidBA
#   (uppercase present => superid; all digits => id; other mixes
#   stopped the installer before anything was created), so the type
#   directory below and the node_pts classification always agree.
# ---------------------------------------------------------------------------
Write-Section "Step 5 of 6 - Building your servers' paths (the PTS for unelevated UBI and unelevated UCI)"
# Deterministic PTS for BOTH unelevated nodes (Grade 0, Dbug 2026-12-19;
# memory-wall correction 2026-12-21 21:09-21:13 GMT):
# dbug\<type>\{GUID_BA}\<ENV>\<base code_name char-dirs>\<derived_pair>\
# mcp\server.py. Wall ALWAYS GUID_BA/ENV; UBI base GUID_BA, UCI base
# GUID_CA (never the wall; sole exception workspace/sessions fork).
# OCCR counts base_name (11 odd -> append '-', code_name 12, derived
# pair last base char + '-'). OCCR/ZTTD as in the .sh.
function Build-PtsPath {
    param([string]$BaseName, [string]$NodeType)
    if ($BaseName.Length % 2 -eq 1) { $codeName = $BaseName + '-' } else { $codeName = $BaseName }
    $path = $DbugRoot
    $path = Join-Path $path $NodeType
    $path = Join-Path $path $GuidBA
    $path = Join-Path $path $Environment
    foreach ($ch in $codeName.ToCharArray()) { $path = Join-Path $path $ch }
    $path = Join-Path $path $codeName.Substring($codeName.Length - 2, 2)
    $path = Join-Path $path 'mcp'
    $path = Join-Path $path 'server.py'
    New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force | Out-Null
    return $path
}
$PtsPath = Build-PtsPath -BaseName $GuidBA -NodeType $UbiNodeType
$UciPtsPath = Build-PtsPath -BaseName $GuidCA -NodeType $UciNodeType
$PtsDir = Split-Path -Parent $PtsPath
Write-Ok "Unelevated UBI PTS ($UbiNodeType): $PtsPath"
Write-Ok "Unelevated UCI PTS ($UciNodeType): $UciPtsPath"
$PtsPathJson = $PtsPath.Replace('\', '\\')
$UciPtsPathJson = $UciPtsPath.Replace('\', '\\')
# Grade 0 = registered, both rows in client bugbase mirrored to pair.
$RecordPtsJson = @"
{
  "databasePath": "$BugHubDbPathJson",
  "instanceId": "$InstanceId",
  "rootPath": "$DbugRootJson",
  "nodeBaseName": "$GuidBA",
  "nodeClassification": "$UbiNodeType",
  "ptsPath": "$PtsPathJson",
  "ptsType": "UBI",
  "nodeRole": "UNELEVATED_UBI",
  "grade": "0",
  "gradeEvidence": "registered: unelevated node row created in client bugbase (Grade 0)"
}
"@
Write-TextFile -Path $RecordPtsConfigPath -Content $RecordPtsJson -Restricted
$recordPtsPayload = Get-Content -LiteralPath $RecordPtsConfigPath -Raw | ConvertFrom-Json
if (-not (Invoke-JournalAppend -JournalPath (Join-Path $BugHubRuntimeRoot 'bugworld-journal.json') -Kind 'record-pts' -Payload $recordPtsPayload)) { Write-Fatal 'Your UBI server''s path could not be recorded in the journal. Please look at the lines just above this message, then run the installer again.' }
Remove-Item -LiteralPath $RecordPtsConfigPath -Force -ErrorAction SilentlyContinue
$RecordPtsUciConfigPath = Join-Path $BugHubRuntimeRoot 'record-pts-uci.json'
$RecordPtsUciJson = @"
{
  "databasePath": "$BugHubDbPathJson",
  "instanceId": "$InstanceId",
  "rootPath": "$DbugRootJson",
  "nodeBaseName": "$GuidCA",
  "nodeClassification": "$UciNodeType",
  "ptsPath": "$UciPtsPathJson",
  "ptsType": "UCI",
  "nodeRole": "UNELEVATED_UCI",
  "grade": "0",
  "gradeEvidence": "registered: unelevated node row created in client bugbase (Grade 0)"
}
"@
Write-TextFile -Path $RecordPtsUciConfigPath -Content $RecordPtsUciJson -Restricted
$recordPtsUciPayload = Get-Content -LiteralPath $RecordPtsUciConfigPath -Raw | ConvertFrom-Json
if (-not (Invoke-JournalAppend -JournalPath (Join-Path $BugHubRuntimeRoot 'bugworld-journal.json') -Kind 'record-pts' -Payload $recordPtsUciPayload)) { Write-Fatal 'Your UCI server''s path could not be recorded in the journal. Please look at the lines just above this message, then run the installer again.' }
Remove-Item -LiteralPath $RecordPtsUciConfigPath -Force -ErrorAction SilentlyContinue
Record-Grade0 -Node 'UBI' -Grade '0' -Evidence 'registered: unelevated node row created in client bugbase (Grade 0)'
Record-Grade0 -Node 'UCI' -Grade '0' -Evidence 'registered: unelevated node row created in client bugbase (Grade 0)'
Write-Ok "Grade 0 registered: UNELEVATED_UBI and UNELEVATED_UCI records in the journal (client bugbase $ClientDbPath is created/imported when Node is usable / at the toolchain handover)"
Write-Info 'Next: writing your servers'' files (Grade 0.1 materialised), then activation (Grade 0.2) with the Go handler (verified prebuilt handler.exe, or compiled from source if Go is present; server.py materialised only). Without Go or a verified prebuilt handler the nodes stay Grade 0.1.'

# ---------------------------------------------------------------------------
# STEP 6 - WRITE server.py, START IT ON 5005, VERIFY (bash: R-07 step 6)
#   server.py is the real protocol server (OPEN-01, settled 2026-12-07
#   from the dsa_1 file): DUAL protocol on one port (RUN4 fix
#   2026-12-20, ported verbatim from the .sh): legacy framed TCP (one
#   JSON message per connection, 4-byte big-endian length prefix) AND
#   HTTP GET /health + POST /mcp, with boss heartbeat. The previous
#   .ps1 embed was framed-TCP only, so the UCI HTTP /health check
#   could never pass. It
#   binds 127.0.0.1:5005 first, falling back to 2020, then 2010, then
#   2000 (v2 working draft, PENDING LOCK, 2026-12-08); 2005 is the final
#   anchor, kept separate. It answers {"status": "ok", "port": <bound
#   port>}, or {"status": "ata_complete", "port": <bound port>} for
#   FORCE_ATA_CLI. This is NOT standard MCP JSON-RPC. No other actions
#   are invented. The file below is byte-identical to the .sh embed
#   (UBI and UCI copies byte-identical to each other, Grade 0 + PSP).
# ---------------------------------------------------------------------------
Write-Section "Step 6 of 6 - Writing your server's file"
$ServerPyPath = $PtsPath
$ServerPy = @'
#!/usr/bin/env python3
"""UNELEVATED_UBI server.

Adapted from the real dsa_1 node server.py
(uploaded by Douglas 2026-12-07; no install path is baked in - PSP).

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
    The pre-Option-B workspace/config location is a read-only legacy
    fallback so old installs remain readable/deletable."""
    if beside:
        # bugworld-runtime.json is the legacy pre-rename name
        # (read-only fallback for old installs).
        for _name in ("bugworld_runtime.json",
                      "bugworld-runtime.json"):
            data = _psp_read_json(os.path.join(beside, _name))
            if isinstance(data, dict) and data:
                return data
    cands = []
    # Legacy pre-rename name included read-only for old installs.
    for _name in ("bugworld_runtime.json",
                  "bugworld-runtime.json"):
        for path in glob.glob(os.path.join(
                workspace, "sessions", "*", "*", "config", _name)):
            data = _psp_read_json(path)
            if isinstance(data, dict) and data:
                cands.append((path, data))
    if cands:
        if own_base:
            for path, data in cands:
                if own_base in (data.get("guid_ba"), data.get("guid_ca")) \
                        and (not own_env
                             or str(data.get("env")) == str(own_env)):
                    return data
        cands.sort(key=lambda item: os.path.getmtime(item[0]))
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
'@
# PSP: no port written into server.py; it derives it by cascade.
Write-NewFile -Path $ServerPyPath -Content $ServerPy
# py_compile validation moves to the combined Python+Node toolchain
# stage (first Python arrival validates the materialised server.py
# files); no Python is needed or used here, and server.py is not
# started in the IPO phase - the Go handler runs the service.
Write-Info 'UBI server.py materialised (not syntax-checked here: py_compile validation happens at the Python+Node toolchain stage).'
Write-Ok "Unelevated UBI server.py materialised: $ServerPyPath"

# Unelevated UCI PTS materialisation (Grade 0, Dbug 2026-12-19): adapted
# from UBI server.py identity/port, written at deterministic UCI PTS.
$UciPort = [int]$Script:UbiPort - 1
$UciServerPyPath = $UciPtsPath
# PSP: byte-identical copy; role/port/identity derived at runtime
# from its own memory-wall segment + cascade.
$uciServerPy = [System.IO.File]::ReadAllText($ServerPyPath)
Write-NewFile -Path $UciServerPyPath -Content $uciServerPy
Write-Info 'UCI server.py materialised (py_compile validation at the Python+Node toolchain stage, as for UBI).'
Write-Ok "Unelevated UCI server.py materialised at its PTS: $UciServerPyPath (unelevated, ending 04, canonical 2004)"

# v2.3 HYBRID PAIR (Love ruling 2026-12-27): beside every
# mcp\server.py sits go\handler.go (lowercase mcp and go), byte-
# identical for UBI/UCI, standard library only. IPO phase starts
# the compiled go\handler.exe; server.py is materialised only.
$UbiGoHandlerPath = Join-Path (Split-Path -Parent (Split-Path -Parent $ServerPyPath)) 'go\handler.go'
$UciGoHandlerPath = Join-Path (Split-Path -Parent (Split-Path -Parent $UciServerPyPath)) 'go\handler.go'
$UbiGoHandlerBin = Join-Path (Split-Path -Parent $UbiGoHandlerPath) 'handler.exe'
$UciGoHandlerBin = Join-Path (Split-Path -Parent $UciGoHandlerPath) 'handler.exe'
$GoHandlerSource = @'
// handler.go — Bug World IPO regime Go handler (v2.3 draft1, 2026-12-27).
//
// Love's ruling 2026-12-27: in the IPO (Initial Probationary
// Onboarding) phase the service is NOT started with mcp/server.py,
// because a new user may not have Python installed. The sibling
// go/handler.go beside mcp/server.py is the server that runs in IPO.
// server.py is still materialised for conformity and for the later
// pre-foundation -> first foundation transition, when MCP precedence
// is expected to return on Windows/Linux/macOS (Android: Go always).
//
// Same contracts as server.py, standard library only, no modules to
// fetch: legacy framed TCP (4-byte big-endian length + JSON, one
// message per connection, FORCE_ATA_CLI -> ata_complete), HTTP
// GET /health and / identity, POST /mcp JSON-RPC initialize/ping,
// CORS/OPTIONS, boss registration ping + heartbeat to the
// Orchestrator POST /bughub/v1/mcp-servers/heartbeat. Role, ports and
// boss address come from the environment the installer sets
// (BUGWORLD_NODE_ROLE, BUGWORLD_UBI_PORT / BUGWORLD_UCI_PORT,
// BUGWORLD_ORCHESTRATOR_PORT / BUGWORLD_ORCHESTRATOR_URL,
// BUGWORLD_INSTANCE_ID, GUID_BA, GUID_CA, BUGWORLD_HEARTBEAT_SECONDS),
// falling back to the generic bootstrap ports by role ending
// (UBI 5005, UCI 5004, then 2020, 2010, 2000; canonical anchors
// 2005/2004 are never bound). Nothing installation-specific is baked
// in (PSP), so this file is byte-identical for UBI and UCI.
//
// Known draft limitation: unlike server.py this handler does not
// write mcp_activations rows in bugbase.db (Go standard library has
// no SQLite driver and no module may be fetched cold-start). The
// installer records Grade 0.2 after health verification and the boss
// heartbeat records liveness in the Orchestrator, as before.
package main

import (
	"bufio"
	"bytes"
	"encoding/binary"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"strings"
	"syscall"
	"time"
)

var (
	role      = envOr("BUGWORLD_NODE_ROLE", "UBI")
	startedAt = time.Now().UTC().Format("2006-01-02T15:04:05.000Z")
	boundPort int
)

func envOr(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func bootstrapPorts() []int {
	override := os.Getenv("BUGWORLD_PORT")
	if override == "" {
		if role == "UCI" {
			override = os.Getenv("BUGWORLD_UCI_PORT")
		} else {
			override = os.Getenv("BUGWORLD_UBI_PORT")
		}
	}
	if override != "" {
		if p, err := strconv.Atoi(override); err == nil {
			return []int{p}
		}
	}
	if role == "UCI" {
		return []int{5004, 2020, 2010, 2000}
	}
	return []int{5005, 2020, 2010, 2000}
}

func identity() map[string]interface{} {
	canonical, ending := 2005, 5
	if role == "UCI" {
		canonical, ending = 2004, 4
	}
	return map[string]interface{}{
		"status": "ok", "service": "activate-" + strings.ToLower(role) + "-node",
		"node": role, "elevation": "unelevated", "mode": "activate",
		"phase": "pre-foundation", "host": "127.0.0.1", "port": boundPort,
		"canonical_port": canonical, "port_ending": ending,
		"port_ending_label": fmt.Sprintf("%02d", ending),
		"pid":               os.Getpid(), "started_at": startedAt,
		"instance_id": os.Getenv("BUGWORLD_INSTANCE_ID"),
		"guid_ba":     os.Getenv("GUID_BA"), "guid_ca": os.Getenv("GUID_CA"),
		"handler": "go", "ipo_precedence": "go",
		"mcp_server_py": "materialised_not_started_in_ipo",
	}
}

func bossURL() string {
	if u := os.Getenv("BUGWORLD_ORCHESTRATOR_URL"); u != "" {
		return strings.TrimRight(u, "/")
	}
	if p := os.Getenv("BUGWORLD_ORCHESTRATOR_PORT"); p != "" {
		return "http://127.0.0.1:" + p
	}
	return ""
}

func pingBoss(event string) {
	base := bossURL()
	if base == "" {
		return
	}
	payload := identity()
	payload["event"] = event
	payload["health"] = "ok"
	payload["server_key"] = fmt.Sprintf("%s:%d", role, boundPort)
	body, _ := json.Marshal(payload)
	client := &http.Client{Timeout: 3 * time.Second}
	resp, err := client.Post(base+"/bughub/v1/mcp-servers/heartbeat",
		"application/json", bytes.NewReader(body))
	if err != nil {
		fmt.Printf("boss %s failed: %v\n", event, err)
		return
	}
	io.Copy(io.Discard, resp.Body)
	resp.Body.Close()
	fmt.Printf("boss %s ok -> %s\n", event, base)
}

func bossLoop() {
	interval := 15.0
	if v, err := strconv.ParseFloat(os.Getenv("BUGWORLD_HEARTBEAT_SECONDS"), 64); err == nil && v > 0 {
		interval = v
	}
	pingBoss("register")
	for {
		time.Sleep(time.Duration(interval * float64(time.Second)))
		pingBoss("heartbeat")
	}
}

const corsHeaders = "Access-Control-Allow-Origin: *\r\n" +
	"Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n" +
	"Access-Control-Allow-Headers: Content-Type\r\n"

func sendHTTP(conn net.Conn, code int, obj interface{}) {
	body, _ := json.Marshal(obj)
	fmt.Fprintf(conn, "HTTP/1.1 %d OK\r\nContent-Type: application/json\r\n"+
		"Content-Length: %d\r\n%sConnection: close\r\n\r\n%s",
		code, len(body), corsHeaders, body)
}

func handleHTTP(conn net.Conn, reader *bufio.Reader) {
	line, err := reader.ReadString('\n')
	if err != nil {
		return
	}
	parts := strings.Fields(line)
	method, path := "", "/"
	if len(parts) > 0 {
		method = parts[0]
	}
	if len(parts) > 1 {
		path = strings.Split(parts[1], "?")[0]
	}
	length := 0
	for {
		h, err := reader.ReadString('\n')
		if err != nil || h == "\r\n" || h == "\n" {
			break
		}
		if strings.HasPrefix(strings.ToLower(h), "content-length:") {
			length, _ = strconv.Atoi(strings.TrimSpace(h[len("content-length:"):]))
		}
	}
	body := make([]byte, length)
	if length > 0 {
		io.ReadFull(reader, body)
	}
	switch {
	case method == "OPTIONS":
		fmt.Fprintf(conn, "HTTP/1.1 204 No Content\r\n%sContent-Length: 0\r\nConnection: close\r\n\r\n", corsHeaders)
	case (method == "GET" || method == "HEAD") && (path == "/health" || path == "/"):
		sendHTTP(conn, 200, identity())
	case method == "POST" && path == "/mcp":
		var msg map[string]interface{}
		json.Unmarshal(body, &msg)
		id := msg["id"]
		switch msg["method"] {
		case "initialize":
			sendHTTP(conn, 200, map[string]interface{}{
				"jsonrpc": "2.0", "id": id, "result": map[string]interface{}{
					"protocolVersion": "pre-foundation-stub",
					"serverInfo": map[string]interface{}{
						"name": "activate-" + strings.ToLower(role) + "-node", "version": "0.1.0"},
					"capabilities": map[string]interface{}{}, "bugworld": identity()}})
		case "ping":
			sendHTTP(conn, 200, map[string]interface{}{
				"jsonrpc": "2.0", "id": id, "result": identity()})
		default:
			sendHTTP(conn, 200, map[string]interface{}{
				"jsonrpc": "2.0", "id": id, "error": map[string]interface{}{
					"code": -32601, "message": "Method not found (pre-foundation stub)"}})
		}
	default:
		sendHTTP(conn, 404, map[string]interface{}{
			"status": "not_found", "service": "activate-" + strings.ToLower(role) + "-node", "path": path})
	}
}

func handleFramed(conn net.Conn, reader *bufio.Reader) {
	header := make([]byte, 4)
	if _, err := io.ReadFull(reader, header); err != nil {
		return
	}
	length := binary.BigEndian.Uint32(header)
	if length > 1048576 {
		return
	}
	body := make([]byte, length)
	if _, err := io.ReadFull(reader, body); err != nil {
		return
	}
	var request map[string]interface{}
	json.Unmarshal(body, &request)
	status := "ok"
	if request["action"] == "FORCE_ATA_CLI" {
		status = "ata_complete"
	}
	reply, _ := json.Marshal(map[string]interface{}{"status": status, "port": boundPort})
	var out bytes.Buffer
	binary.Write(&out, binary.BigEndian, uint32(len(reply)))
	out.Write(reply)
	conn.Write(out.Bytes())
}

func handle(conn net.Conn) {
	defer conn.Close()
	conn.SetDeadline(time.Now().Add(10 * time.Second))
	reader := bufio.NewReader(conn)
	peek, err := reader.Peek(4)
	if err != nil {
		return // empty connection: close, keep serving (server.py parity)
	}
	head := string(peek)
	if strings.HasPrefix(head, "GET ") || strings.HasPrefix(head, "POST") ||
		strings.HasPrefix(head, "OPTI") || strings.HasPrefix(head, "HEAD") {
		handleHTTP(conn, reader)
		return
	}
	handleFramed(conn, reader)
}

func main() {
	var listener net.Listener
	for _, port := range bootstrapPorts() {
		l, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", port))
		if err == nil {
			listener, boundPort = l, port
			break
		}
	}
	if listener == nil {
		fmt.Printf("UNELEVATED_%s could not bind any bootstrap port %v\n", role, bootstrapPorts())
		os.Exit(1)
	}
	go bossLoop()
	signals := make(chan os.Signal, 1)
	signal.Notify(signals, syscall.SIGTERM, syscall.SIGINT)
	go func() {
		<-signals
		fmt.Printf("UNELEVATED_%s Go handler stopping gracefully on port %d\n", role, boundPort)
		listener.Close()
		os.Exit(0)
	}()
	// The installer reads the bound port from this exact line.
	fmt.Printf("UNELEVATED_%s listening on 127.0.0.1:%d\n", role, boundPort)
	for {
		conn, err := listener.Accept()
		if err != nil {
			return
		}
		go handle(conn)
	}
}
'@
Write-NewFile -Path $UbiGoHandlerPath -Content $GoHandlerSource
Write-NewFile -Path $UciGoHandlerPath -Content $GoHandlerSource
Write-Ok "Go handler materialised beside mcp\server.py: $UbiGoHandlerPath"
Write-Ok "Go handler materialised beside mcp\server.py: $UciGoHandlerPath"
function Build-GoHandler {
    param([string]$SourcePath, [string]$BinPath)
    # RUN22.2 priority: existing binary in place (unless
    # OverwriteGenerated) > verified prebuilt (copied beside the
    # source) > compile from source if Go present >
    # materialise-only Grade 0.1. On OverwriteGenerated a verified
    # prebuilt replaces the binary in place.
    if ((Test-Path -LiteralPath $BinPath) -and -not $Script:OverwriteGenerated) {
        Write-Ok "Go handler binary already present: $BinPath"; return $true
    }
    if (Install-PrebuiltBinary -Kind 'handler' -DestPath $BinPath) {
        return $true
    }
    if (-not $Script:GoCmd) {
        Write-Warn "No Go toolchain and no verified prebuilt handler.exe supplied: handler source materialised at $SourcePath but not compiled; node stays Grade 0.1 (materialised only) until Go is installed or a verified prebuilt handler.exe is supplied."
        return $false
    }
    Write-Info 'Compiling the Go handler from source (first compile can take a few minutes; no output while it works)...'
    $goCache = Join-Path $BugHubRuntimeRoot 'go-cache'
    if (-not (Test-Path -LiteralPath $goCache)) { New-Item -ItemType Directory -Path $goCache -Force | Out-Null }
    $savedCache = $env:GOCACHE; $savedProxy = $env:GOPROXY
    $env:GOCACHE = $goCache; $env:GOPROXY = 'off'
    try {
        Push-Location (Split-Path -Parent $SourcePath)
        & $Script:GoCmd build -trimpath -o $BinPath handler.go
        $buildOk = ($LASTEXITCODE -eq 0)
    } finally {
        Pop-Location
        $env:GOCACHE = $savedCache; $env:GOPROXY = $savedProxy
    }
    if ($buildOk -and (Test-Path -LiteralPath $BinPath)) {
        Write-Ok "Go handler compiled: $BinPath"; return $true
    }
    Write-Warn "Go handler could not be compiled from $SourcePath; node stays Grade 0.1."
    return $false
}
$UbiGoReady = Build-GoHandler -SourcePath $UbiGoHandlerPath -BinPath $UbiGoHandlerBin
$UciGoReady = Build-GoHandler -SourcePath $UciGoHandlerPath -BinPath $UciGoHandlerBin
Record-Grade0 -Node 'UBI' -Grade '0.1' -Evidence "materialised: mcp\server.py at PTS $PtsPath and go\handler.go beside it (Grade 0.1)"
Record-Grade0 -Node 'UCI' -Grade '0.1' -Evidence "materialised: mcp\server.py at PTS $UciPtsPath and go\handler.go beside it (Grade 0.1)"
Write-Ok 'Grade 0.1 materialised: UNELEVATED_UBI and UNELEVATED_UCI'
$UbiGrade = '0.1'
$UciGrade = '0.1'
$UbiStarted = $false
$UciStarted = $false

$UbiPidFile = Join-Path $BugHubRuntimeRoot 'ubi-server.pid'
$UbiBoundPort = ''
if ($QuietTenancy) {
    Write-Section 'Quiet tenancy: UBI server NOT started, no port bound; node stays Grade 0.1 materialised'
    Record-Grade0 -Node 'UBI' -Grade '0.1' -Evidence 'materialised, not activated: quiet tenancy, server not started (Grade 0.1)'
} elseif (-not $UbiGoReady) {
    Write-Section 'No Go handler binary: unelevated UBI server NOT started'
    Write-Warn "UNELEVATED_UBI stays at Grade 0.1 (registered + materialised, not running). In the IPO phase the Go handler runs the service, not server.py, so Python is not needed; install Go from https://go.dev/dl/ and run the installer again, or use a build shipping prebuilt handler.exe binaries. This does not fail the install."
    Record-Grade0 -Node 'UBI' -Grade '0.1' -Evidence 'materialised, not activated: Go handler not compiled (no toolchain/prebuilt binary), server not running (Grade 0.1)'
} else {
Write-Section 'Starting your server (Go handler, IPO precedence - server.py not started)'
$UbiLog = Join-Path $BugworldLogsRoot 'ubi-server.log'
# RUN 3 fix (2026-12-09): same Start-Process rule as the control
# service above - errors go to their own file, not the same one as
# normal output.
$UbiErrorLog = Join-Path $BugworldLogsRoot 'ubi-server-error.log'
# Env parity with the .sh launch (RUN4): boss heartbeat + identity.
$savedEnv = @{}
foreach ($envName in @('BUGWORLD_ORCHESTRATOR_PORT','BUGWORLD_INSTANCE_ID','GUID_BA','GUID_CA','BUGWORLD_HEARTBEAT_SECONDS','BUGWORLD_UBI_PORT','BUGWORLD_NODE_ROLE')) { $savedEnv[$envName] = [Environment]::GetEnvironmentVariable($envName) }
$env:BUGWORLD_ORCHESTRATOR_PORT = "$($Script:OrchestratorPort)"
$env:BUGWORLD_INSTANCE_ID = $InstanceId
$env:GUID_BA = $GuidBA
$env:GUID_CA = $GuidCA
if ([string]::IsNullOrWhiteSpace($env:BUGWORLD_HEARTBEAT_SECONDS)) { $env:BUGWORLD_HEARTBEAT_SECONDS = '15' }
$env:BUGWORLD_UBI_PORT = "$($Script:UbiPort)"
$env:BUGWORLD_NODE_ROLE = 'UBI'
try {
    $UbiProcess = Start-Process -FilePath $UbiGoHandlerBin -RedirectStandardOutput $UbiLog -RedirectStandardError $UbiErrorLog -WindowStyle Hidden -PassThru
} finally {
    foreach ($envName in $savedEnv.Keys) { [Environment]::SetEnvironmentVariable($envName, $savedEnv[$envName]) }
}
[System.IO.File]::WriteAllText($UbiPidFile, "$($UbiProcess.Id)", (New-Object System.Text.UTF8Encoding($false)))
Write-Ok "Your server is running (its process number is in $UbiPidFile; its log is at $UbiLog, errors at $UbiErrorLog)"

Write-Section 'Checking your server answers and the control service answers'
# RUN22.4: the UBI probe is bugworld-generator http-health (no
# Python framed-protocol probe script). The Go handler's HTTP
# /health is the activation evidence; the legacy framed protocol
# remains served by the handler and is not probed here.
# Which port did the server actually bind? It tries 5005 first, then
# 2020, 2010, 2000 (v2 working draft, PENDING LOCK). Read the port from
# the line it prints when it starts listening.
for ($attempt = 1; $attempt -le 30; $attempt++) {
    if (Test-Path -LiteralPath $UbiLog) {
        $match = Select-String -LiteralPath $UbiLog -Pattern 'listening on 127.0.0.1:([0-9]+)' | Select-Object -First 1
        if ($match) {
            $UbiBoundPort = $match.Matches.Groups[1].Value
            break
        }
    }
    Start-Sleep -Seconds 1
}
if ([string]::IsNullOrWhiteSpace($UbiBoundPort)) {
    Write-Fatal "Your server started but did not say which port it is on. Its logs are at $UbiLog and $UbiErrorLog - please look at the last lines of those files. If you cannot see the problem, stop and ask for help."
}
if ($UbiBoundPort -ne "$($Script:UbiPort)") {
    Write-Warn "Your server bound port $UbiBoundPort instead of $($Script:UbiPort)."
}
$UbiStarted = $false
$generatorExe = Resolve-GeneratorExecutable
for ($attempt = 1; $attempt -le 30; $attempt++) {
    if (-not [string]::IsNullOrWhiteSpace($generatorExe)) {
        & $generatorExe http-health "http://127.0.0.1:$UbiBoundPort/health" 5 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) { $UbiStarted = $true; break }
    } else {
        # No verified generator: native PowerShell health probe.
        try {
            $null = Invoke-RestMethod -Uri "http://127.0.0.1:$UbiBoundPort/health" -UseBasicParsing -Method Get -TimeoutSec 5 -ErrorAction Stop
            $UbiStarted = $true; break
        } catch { }
    }
    Start-Sleep -Seconds 1
}
if (-not $UbiStarted) {
    Write-Fatal "Your server started but did not answer within 30 seconds. Its logs are at $UbiLog and $UbiErrorLog - please look at the last lines of those files. If you cannot see the problem, stop and ask for help."
}
Write-Ok "Your server answers on port $UbiBoundPort (HTTP /health via bugworld-generator http-health)"
try {
    $null = Invoke-RestMethod -Uri "http://127.0.0.1:$UbiBoundPort/health" -UseBasicParsing -Method Get -TimeoutSec 5 -ErrorAction Stop
    Write-Ok "Unelevated UBI HTTP health answers: http://127.0.0.1:$UbiBoundPort/health (Go handler, dual-protocol; server.py materialised only)"
} catch {
    Write-Fatal "Your server answered the legacy framed protocol but not HTTP /health on port $UbiBoundPort. Its logs are at $UbiLog and $UbiErrorLog."
}
try {
    $null = Invoke-RestMethod -Uri "http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health" -UseBasicParsing -Method Get -TimeoutSec 5 -ErrorAction Stop
} catch {
    Write-Fatal "Your server is running, but the control service cannot be reached. The control service may have stopped. Please check its logs at $OrchestratorLog and $OrchestratorErrorLog, then run the installer again. If it fails again, stop and ask for help."
}
Write-Ok "The control service answers at $($Script:OrchestratorPort)"
Update-PidFileFromListener -PidFile $UbiPidFile -Port ([int]$UbiBoundPort) -Label 'unelevated UBI'
$UbiGrade = '0.2'
Record-Grade0 -Node 'UBI' -Grade '0.2' -Evidence "activated: server verified running, health http://127.0.0.1:$UbiBoundPort/health (Grade 0.2)"
Write-Ok "Grade 0.2 activated: UNELEVATED_UBI verified running on port $UbiBoundPort"
}

# ---------------------------------------------------------------------------
# COMPLETION
# ---------------------------------------------------------------------------

# --- Stage (2026-12-18): unelevated UCI + manifest + safety lock ----------
# Grade 0: manifest/grade records are written even when quiet or no
# Python (Grade 0.1 not running); UCI activation uses its PTS server.py.
if ($true) {
    $UciPidFile = Join-Path $BugHubRoot 'runtime\uci-server.pid'
    # Legacy UCI stub removal (Dbug 2026-12-21): the pre-Option-B
    # installer materialised a fallback Node stub
    # (.bughub\runtime\uci\uci-server.js here,
    # .bughub\runtime\activate-uci-node.js in the .sh) that was never
    # the PTS server and never ran - activation always uses the UCI
    # PTS server.py. It is no longer materialised; a copy left by an
    # old-layout install is removed on repair/overwrite (the PTS is
    # materialised by this run, so nothing needs the stub).
    foreach ($legacyStub in @('runtime\uci\uci-server.js', 'runtime\activate-uci-node.js')) {
        $legacyStubPath = Join-Path $BugHubRoot $legacyStub
        if (Test-Path -LiteralPath $legacyStubPath) {
            Remove-Item -LiteralPath $legacyStubPath -Force -ErrorAction SilentlyContinue
            Write-Ok "Legacy UCI Node stub removed (not the PTS server): $legacyStubPath"
        }
    }
    $legacyUciDir = Join-Path $BugHubRoot 'runtime\uci'
    if ((Test-Path -LiteralPath $legacyUciDir) -and (@(Get-ChildItem -LiteralPath $legacyUciDir -Force -ErrorAction SilentlyContinue).Count -eq 0)) {
        Remove-Item -LiteralPath $legacyUciDir -Force -ErrorAction SilentlyContinue
    }
    Write-Info "Unelevated UCI PTS server.py (Grade 0.1 materialised): $UciPtsPath"
    if ($QuietTenancy) {
        Write-Section 'Quiet tenancy: UCI server NOT started, no port bound; node stays Grade 0.1 materialised'
        Record-Grade0 -Node 'UCI' -Grade '0.1' -Evidence 'materialised, not activated: quiet tenancy, server not started (Grade 0.1)'
    } elseif (-not $UciGoReady) {
        Write-Section 'No Go handler binary: unelevated UCI server NOT started'
        Write-Warn "UNELEVATED_UCI stays at Grade 0.1 (registered + materialised, not running). In the IPO phase the Go handler runs the service, not server.py, so Python is not needed; install Go from https://go.dev/dl/ and run the installer again, or use a build shipping prebuilt handler.exe binaries. This does not fail the install."
        Record-Grade0 -Node 'UCI' -Grade '0.1' -Evidence 'materialised, not activated: Go handler not compiled (no toolchain/prebuilt binary), server not running (Grade 0.1)'
    } else {
        $UciLog = Join-Path $ClientLogsRoot 'uci-server.log'
        $UciErrorLog = Join-Path $ClientLogsRoot 'uci-server-error.log'
        # Env parity with the .sh UCI launch (RUN4): BUGWORLD_UCI_PORT,
        # boss Orchestrator port, instance id, GUIDs, heartbeat.
        $savedUciEnv = @{}
        foreach ($envName in @('BUGWORLD_UCI_PORT','BUGWORLD_ORCHESTRATOR_PORT','BUGWORLD_INSTANCE_ID','GUID_BA','GUID_CA','BUGWORLD_HEARTBEAT_SECONDS','BUGWORLD_NODE_ROLE')) { $savedUciEnv[$envName] = [Environment]::GetEnvironmentVariable($envName) }
        $env:BUGWORLD_UCI_PORT = "$UciPort"
        $env:BUGWORLD_NODE_ROLE = 'UCI'
        $env:BUGWORLD_ORCHESTRATOR_PORT = "$($Script:OrchestratorPort)"
        $env:BUGWORLD_INSTANCE_ID = $InstanceId
        $env:GUID_BA = $GuidBA
        $env:GUID_CA = $GuidCA
        if ([string]::IsNullOrWhiteSpace($env:BUGWORLD_HEARTBEAT_SECONDS)) { $env:BUGWORLD_HEARTBEAT_SECONDS = '15' }
        try {
            $uciProc = Start-Process -FilePath $UciGoHandlerBin -RedirectStandardOutput $UciLog -RedirectStandardError $UciErrorLog -PassThru -WindowStyle Hidden
        } finally {
            foreach ($envName in $savedUciEnv.Keys) { [Environment]::SetEnvironmentVariable($envName, $savedUciEnv[$envName]) }
        }
        # Pid file: UTF-8 without BOM, like every other pid file (RUN4;
        # Set-Content encoding varies by PowerShell edition).
        [System.IO.File]::WriteAllText($UciPidFile, "$($uciProc.Id)", (New-Object System.Text.UTF8Encoding($false)))
        # Bound-port log reading (RUN4, parity with UBI): the port the
        # server actually bound, from its listening line, is the port
        # health-checked and recorded - not merely the requested port.
        $UciBoundPort = ''
        for ($attempt = 1; $attempt -le 30; $attempt++) {
            if (Test-Path -LiteralPath $UciLog) {
                $match = Select-String -LiteralPath $UciLog -Pattern 'listening on 127.0.0.1:([0-9]+)' | Select-Object -First 1
                if ($match) { $UciBoundPort = $match.Matches.Groups[1].Value; break }
            }
            Start-Sleep -Seconds 1
        }
        if ([string]::IsNullOrWhiteSpace($UciBoundPort)) {
            Write-Fatal "The unelevated UCI server started but did not say which port it is on (node remains Grade 0.1). Its logs are at $UciLog and $UciErrorLog."
        }
        if ($UciBoundPort -ne "$UciPort") {
            Write-Warn "Unelevated UCI bound port $UciBoundPort instead of requested $UciPort; health check and records use the bound port."
            $UciPort = [int]$UciBoundPort
        }
        for ($attempt = 1; $attempt -le 30; $attempt++) {
            try {
                $null = Invoke-RestMethod -Uri "http://127.0.0.1:$UciPort/health" -UseBasicParsing -Method Get -TimeoutSec 2 -ErrorAction Stop
                $UciStarted = $true
                break
            } catch { Start-Sleep -Seconds 1 }
        }
        if (-not $UciStarted) { Write-Fatal "The unelevated UCI server did not answer HTTP /health on bound port $UciPort within 30 seconds (node remains Grade 0.1). Its logs are at $UciLog and $UciErrorLog." }
        Write-Ok "Unelevated UCI activated on 127.0.0.1:$UciPort (pid $($uciProc.Id)); boss heartbeat 15s to Orchestrator $($Script:OrchestratorPort)"
        Update-PidFileFromListener -PidFile $UciPidFile -Port ([int]$UciPort) -Label 'unelevated UCI'
        $UciGrade = '0.2'
        Record-Grade0 -Node 'UCI' -Grade '0.2' -Evidence "activated: server verified running, health http://127.0.0.1:$UciPort/health (Grade 0.2)"
        Write-Ok "Grade 0.2 activated: UNELEVATED_UCI verified running on port $UciPort"
    }

    # services_manifest.json CREATE then CHECK (Bug World branch of sessions)
    $ManifestPath = Join-Path $DbugRoot "workspace\sessions\$GuidBA\0\config\services_manifest.json"
    New-Item -ItemType Directory -Force -Path (Split-Path $ManifestPath) | Out-Null
    # Douglas ruling 2026-12-18: record running servers with timestamp
    # + activated/running status. Child records its own three
    # (Orchestrator + unelevated UCI/UBI; no admin roles pre-foundation);
    # scenario-two parent finalises every manifest with ALL running
    # servers (six for two instances), health-probed.
    $manifestNow = (Get-Date).ToUniversalTime().ToString('o')
    $manifestProject = Split-Path (Split-Path $DbugRoot -Parent) -Leaf
    $orchStatus = if ($OrchestratorStarted) { 'activated/running' } elseif ($QuietTenancy) { 'not_started_quiet_tenancy' } else { 'not_responding' }
    $uciStatus = if ($UciStarted) { 'activated/running' } elseif ($QuietTenancy) { 'not_started_quiet_tenancy' } else { 'not_running_grade_0.1' }
    $ubiStatus = if ($UbiStarted) { 'activated/running' } elseif ($QuietTenancy) { 'not_started_quiet_tenancy' } else { 'not_running_grade_0.1' }
    $ubiManifestPort = if ($UbiBoundPort) { [int]$UbiBoundPort } else { [int]$Script:UbiPort }
    $runningServers = @(
        [ordered]@{ name='bughub-orchestrator'; instance=$manifestProject; project=$manifestProject; pair_index=$PairIndex; role=$Script:HierarchyRole; node='ORCHESTRATOR'; handler=$Script:OrchestratorHandler; elevation='unelevated'; port=[int]$Script:OrchestratorPort; status=$orchStatus; graded=$false; timestamp=$manifestNow; checked_at=$manifestNow; health_url="http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health" },
        [ordered]@{ name='activate-uci-node'; instance=$manifestProject; project=$manifestProject; pair_index=$PairIndex; role=$Script:HierarchyRole; node='UCI'; elevation='unelevated'; port=[int]$UciPort; canonical_port=2004; status=$uciStatus; grade=$UciGrade; pts_path=$UciPtsPath; timestamp=$manifestNow; checked_at=$manifestNow; health_url="http://127.0.0.1:$UciPort/health" },
        [ordered]@{ name='activate-ubi-node'; instance=$manifestProject; project=$manifestProject; pair_index=$PairIndex; role=$Script:HierarchyRole; node='UBI'; elevation='unelevated'; port=$ubiManifestPort; canonical_port=2005; status=$ubiStatus; grade=$UbiGrade; pts_path=$PtsPath; timestamp=$manifestNow; checked_at=$manifestNow; health_url="http://127.0.0.1:$ubiManifestPort/health" }
    )
    $manifest = [ordered]@{
        phase = 'pre-foundation'
        recorded_at = $manifestNow
        running_servers = $runningServers
        available_services = @('activate-uci-node','activate-ubi-node')
        canonical_services = @()
        supervisor_default_start_canonical_services = $false
        core_auto_start_default = $true
        grade0 = [ordered]@{ UBI = $UbiGrade; UCI = $UciGrade; note = 'Grade 0 registered, 0.1 materialised, 0.2 activated+verified running; unelevated = not admin_role; Grades 1/2/3 admin_role only; services not graded. Core three auto-start default yes; canonical/optional default no.' }
        safety_lock = [ordered]@{ enabled = $true; reserved = '5000-5999'; note = 'Bug World processes only; 10 canonical projects x 100 ports' }
        five_cells = [ordered]@{ cells = @('90-99','80-89','70-79','60-69','50-59'); zero_ending = 'emergency only'; usable_per_instance = 45 }
    }
    [System.IO.File]::WriteAllText($ManifestPath, ($manifest | ConvertTo-Json -Depth 5), (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "services_manifest.json CREATED: $ManifestPath (Bug World branch of sessions, inside config)"
    Write-Info 'Supervisor check: reading services_manifest.json'
    $checked = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
    Write-Info "Manifest check: canonical services known: $($checked.canonical_services.Count); starting: none (default: no)"
    Write-Info "Manifest check: running servers recorded: $($checked.running_servers.Count)"
    Write-Ok 'services_manifest.json CHECKED: supervisor starts no canonical services by default'
}

# Journal-first completion: when Node is usable and the JavaScript
# Orchestrator is selected, import the journals again so the
# record-pts/grade0 entries appended after Step 4 also land in
# bugbase.db (idempotent). Otherwise the journal alone stands until
# the Python+Node toolchain handover creates the database.
if ($Script:OrchestratorHandler -eq 'js') {
    if (-not (Invoke-OrchestratorJournalImport -BugHubRoot $BugHubRoot)) {
        Write-Fatal 'The final journal import into bugbase.db failed. Your services are as started above and the journals are left in place in runtime\; see the lines above, then run the installer again to import them.'
    }
} else {
    Write-Info "Journal-first: database records stand in $(Join-Path $BugHubRuntimeRoot 'bugworld-journal.json'); bugbase.db will be created from them at the combined Python+Node toolchain handover (runtime\import-journal.js). Grade 0 does not require the database."
}
if ($QuietTenancy) {
    Write-Journal -Status 'completed' -BugHubCreated $BugHubCreated -OrchestratorStarted $false -UbiPts $true -UbiServer $false
} else {
    Write-Journal -Status 'completed' -BugHubCreated $BugHubCreated -OrchestratorStarted $true -UbiPts $true -UbiServer $true
}
Write-Ok "Safety journal finished: $JournalPath"

if ($QuietTenancy) {
    Write-Section 'DONE - YOUR QUIET TENANCY IS READY'
    Write-Ok 'What you have now: a separate quiet tenancy with its own secret codes (locked away) and folders. No services were started and no ports were bound.'
} elseif (-not $UbiGoReady -or -not $UciGoReady) {
    Write-Section 'DONE - YOUR TENANCY IS READY (Grade 0.1: servers materialised, not running)'
    Write-Ok "Install succeeded, but without Go or a verified prebuilt handler.exe the unelevated UBI/UCI Go handlers could not be supplied, so the nodes are Grade 0.1 and NOT running (server.py materialised only; Python is not needed to run the services). Orchestrator service (not graded) on port $($Script:OrchestratorPort). Install Go from https://go.dev/dl/ or use a build shipping verified prebuilt binaries, then run the installer again. Open index.html/dashboard.html and tutorials.html for next steps."
} else {
    Write-Section 'DONE - YOUR TENANCY IS READY'
    Write-Ok "What you have now: your own tenancy, with its own secret codes (locked away), its own folders, a control service on port $($Script:OrchestratorPort), unelevated UBI Grade $UbiGrade on port $UbiBoundPort and unelevated UCI Grade $UciGrade on port $UciPort."
}
Write-Ok "Dashboard: $DashboardPath"
if (-not $ChildTenancy -and -not $QuietTenancy) {
    $indexDir = Split-Path -Parent $DbugRoot
    # Scenario one / standalone (Dbug ruling 2026-12-19): index at
    # dbug\workspace\index.html, opened in the default browser unless
    # -NoOpen; dashboard link is relative (dashboard.html).
    $indexPath = Join-Path $WorkspaceRoot 'index.html'
    Write-IndexPage -IndexPath $indexPath -Instances @([ordered]@{ name=(Split-Path -Leaf $indexDir); role=$Script:HierarchyRole; pair_index=1; orchestrator_port=$Script:OrchestratorPort; ubi_port=$(if ($UbiBoundPort) { [int]$UbiBoundPort } else { [int]$Script:UbiPort }); uci_port=$UciPort; dashboard_href='dashboard.html'; tutorials_href='tutorials.html' })
    Assert-RelativePageLinks -WorkspaceDirs @($WorkspaceRoot)
    Open-DashboardPages -Pages @($indexPath)
}
Write-Ok "Tenancy folders: $DbugRoot"
Write-Ok "Control service folders: $BugHubRoot"
Write-Ok "Your tenancy's public code (GUID_BA): $GuidBA"
Write-Ok "Your public client code (GUID_CA): $GuidCA"
Write-Ok "Your user name: $UserName"
Write-Ok "Environment: $Environment"
Write-Ok "Rules version: $ProtocolVersion"
if ($QuietTenancy) {
    Write-Ok "Control service: not started (quiet tenancy). Server file: $PtsPath (not started)."
} else {
    Write-Ok "Control service (not graded, handler=$($Script:OrchestratorHandler)): http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health (its process number is in $OrchestratorPidFile; log $OrchestratorLog)"
    Write-Ok "Unelevated UBI: Grade $UbiGrade, Go handler $UbiGoHandlerBin (port $($Script:UbiPort)); server.py materialised at $PtsPath"
    Write-Ok "Unelevated UCI: Grade $UciGrade, Go handler $UciGoHandlerBin (port $UciPort); server.py materialised at $UciPtsPath"
    Write-Ok "Client bugbase (Grade 0 rows; created/imported from the journal when Node is usable / at the toolchain handover): $ClientDbPath"
}
Write-Ok "Master vault (your secret codes, locked): $MasterVaultPath"
Write-Ok "Your profile: $ClientProfilePath"
Write-Ok "Checklist: $IpoValidatorCaPath"
Write-Ok "Control service database (journal-first; created at import/toolchain handover if not already present): $BugHubDbPath"
Write-Ok "Tenancy database (journal-first, as above): $SessionDbPath"
Write-Ok "Generation journal: $(Join-Path $BugHubRuntimeRoot 'bugworld-journal.json')"
Write-Ok "bugworld-generator: $(Join-Path $BugHubGoRoot 'bugworld-generator.exe') beside $(Join-Path $BugHubGoRoot 'bugworld-generator.go')"
Write-Ok 'Peer mode: off'
if (-not $QuietTenancy) {
    Write-Host ''
    Write-Host 'To stop the three programs when you are done:'
    Write-Host "  Stop-Process -Id (Get-Content $UbiPidFile)   (stops your server, UNELEVATED_UBI)"
    Write-Host "  Stop-Process -Id (Get-Content $UciPidFile)   (stops the unelevated UCI server)"
    Write-Host "  Stop-Process -Id (Get-Content $OrchestratorPidFile)   (stops the control service)"
}
Write-Host ''
Write-Host 'initialize_ipo_regime v2.5-draft5 RUN22.4 (pre-foundation; v2.4-draft1 proven on BUGBASE-PC1 RUN21 2026-12-28, this purge-hardened build awaits its RUN22.4 test). Bugs are free !!!'
