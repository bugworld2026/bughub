# =============================================================================
# initialize_ipo_regime.ps1 - Windows mirror of initialize_ipo_regime.v2.2-draft2.sh
# Douglas rulings 2026-12-18. Bugs are free !!!
# PSP - Portable Services Principle of Bugworld (Dbug ruling
# 2026-12-19 17:45-17:49 GMT; parity with the .sh): the memory wall
# <type>/<GUID_BA>/<ENV>/ is installation-specific, so nothing
# installation-specific (GUID_BA, GUID_CA, ENV, Bugworld year,
# absolute paths, memory-wall segments, this pair's ports) is
# hard-coded in generated service files or pages, including the
# .bughub Orchestrator files, index/dashboard/tutorials.html and
# tutorials_manifest.json. Values come from the runtime config
# dbug\workspace\config\bugworld-runtime.json (+ .js mirror for
# file:// pages; public/runtime values only) or the PSP cascade:
# secrets-file presence (existence only) -> sessions\<GUID_BA>\
# <ENV>\config\guid_ca.json -> sessions\<GUID_CA>\<ENV>\config ->
# ata_state.json existence; yielding GUID_BA, ENV, GUID_CA, year.
# Generic resolvers: dbug\workspace\config\psp_cascade.py and
# psp-cascade.js; server.py and Orchestrator src\config.js embed
# the cascade. Config-class files hold values; code/pages do not.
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
# BUGWORLD_SIMULATE_NO_PYTHON=1 simulates no Python for ACTIVATION only:
# nodes stay Grade 0.1, not started, installer still succeeds; Node
# Orchestrator may run. HONEST LIMITATION: installer generation still
# uses Python in places, so truly no Python stops at dependency check
# with explanation before changes. PTS deterministic BOTH UBI GUID_BA
# and UCI GUID_CA: dbug\<type>\<base>\<ENV>\<char-dirs>\<derived>\mcp\
# server.py. Classification NEVER blocks (OPEN-V22-5 closed): uppercase
# superid; all digits id; lowercase/dash+digit openid; lowercase/dash
# alias; agent is PARAM/admin-side. Enter defaults: this .ps1 scenario
# ONE on Enter; .sh scenario two. Core three auto-start default yes;
# optional/canonical services default no.
# Pre-foundation, UNTESTED on Windows until Sunday 2026-12-20 (BUGBASE PC1,
# Windows 11). Scenario one = sibling pair .bughub+dbug at root (dominant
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
# STATUS: DRAFT ONLY - NOT LOCKED, LOCAL ONLY, UNTESTED ON WINDOWS.
# Created 2026-12-16 from the tested initialize_ipo_regime.ps1 payloads
# plus the draft2 shell changes. Windows testing waits until Sunday
# 2026-12-20 (BUGBASE-PC1/PC2). Documentation hard-lock 2026-12-22.
# This file does NOT replace initialize_ipo_regime.ps1.
#
# THE FORK: scenario one (preferred) installs the sibling pair at the
# root (default C:\dbug + C:\.bughub): Orchestrator on the Bugworld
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
# root pair both present = report + health-check + change nothing;
# one present = rebuild missing half; project folder present = stop.
# GUID_A/B/C per tenancy; GUID_AA completely secret, GUID_BA/GUID_CA
# public only, secret halves never printed (GUID_AB treated secret,
# still open). Username display-only, open characters, never in a path.
# OVERLAY: ..\orchestrator\*.v2.2-draft.js beside this script's
# folder are copied into each pair; without them the embedded older
# allocator remains - STUB fallback for standalone use, flagged.
# HIERARCHY (Dbug 2026-12-16): a central hub manages port bindings.
# .bughub at the root (C:\.bughub) is the top / most senior dominant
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
# 2003 alias-monitor, 2004 UCI, 2005 UBI, 2006 script-writer,
# 2007 peer-api, 2008 bug-switch-control, 2009 first-foundation,
# 2011 theia-blueprint, 2012 gaia-machine, 2013 operations-report,
# 2014 encoder-model, 2015 secret-moon, 2016 bbc-book-editor,
# 2017 multiplayer-api, 2018 bank-account-manager (settled),
# 2019 second-foundation, 2021 DSA1, 2026 Orchestrator (year port).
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
# port checks, Node/Python on PATH. UNTESTED - see header of delete.
# ==============================================================================
<#
.SYNOPSIS
    BUGWORLD 2026 - IPO Regime Initialization for Windows (v2, PowerShell).

.DESCRIPTION
    Windows port of initialize_ipo_regime.sh (bash, v2, 4,131 lines).
    Sets up one tenancy: folders, fresh secret codes, a control service
    (the orchestrator) on port 2026, and your server (UNELEVATED_UBI,
    the PTS server) on port 5005, under the sibling pair you choose
    (usually C:\dbug and C:\.bughub - see INSTALL LOCATION below).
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
    press Enter to use the usual place (C:\dbug + C:\.bughub), or type
    another folder to hold the pair. If the chosen place is not the
    root, the script warns in plain words that C:\dbug and C:\.bughub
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
    - The IPO marker is ONE empty file only, at
      sessions\<GUID_CA>\<ENV>\config\ata_state.json, per Douglas's ruling
      2026-12-09 07:32 GMT. The bash installer still makes both copies;
      this script follows the new rule.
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
        pwsh -File C:\dbug\workspace\tools\ps1\initialize_ipo_regime.ps1
    Or with options:
        pwsh -File C:\dbug\workspace\tools\ps1\initialize_ipo_regime.ps1 -UserName douglas
#>

[CmdletBinding()]
param(
    [switch]$Root,
    [string]$RootParent = 'C:\',
    [switch]$NonRoot,
    [string]$Location = '',
    [string]$ProjectName = 'bugworld_project_0',
    [int]$Instances = 2,
    [string]$Environment = '',
    [string]$UserName = '',
    [string]$ProtocolVersion = '2026',
    [string]$DbugRoot = 'C:\dbug',
    [string]$BugHubRoot = 'C:\.bughub',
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
$Script:AlreadyInstalled = $false
$Script:ProjectParentDone = $false
$Script:ServiceBasePort = 2000
# Canonical service map (Dbug 2026-12-16), root allocations. Scenario
# two mirrors the same offsets on 5000-5040 ... 5900-5940. 2000, 2010
# and 2020 are emergency-reserved (no service). The Orchestrator entry
# is the Bugworld year port: 2026 now, 2027 after the transition; its
# mirrored port follows the year ending, not a fixed offset.
$Script:CanonicalServices = [ordered]@{
    2001 = 'tiangan-core';       2002 = 'agent-dashboard'
    2003 = 'alias-monitor';      2004 = 'UCI'
    2005 = 'UBI';                2006 = 'script-writer'
    2007 = 'peer-api';           2008 = 'bug-switch-control'
    2009 = 'first-foundation';   2011 = 'theia-blueprint'
    2012 = 'gaia-machine';       2013 = 'operations-report'
    2014 = 'encoder-model';      2015 = 'secret-moon'
    2016 = 'bbc-book-editor';    2017 = 'multiplayer-api'
    2018 = 'bank-account-manager'; 2019 = 'second-foundation'
    2021 = 'DSA1'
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
    Write-Host "INFO $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "OK $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "WARN $Message" -ForegroundColor Yellow
}

function Write-Fatal {
    param([string]$Message)
    Write-Host "STOPPED: $Message" -ForegroundColor Red
    throw $Message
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

# Python: try 'python' first (that is what worked on BUGBASE-PC2), then
# 'python3', then the 'py' launcher. The first one found is used everywhere.
$Script:PythonCmd = $null
foreach ($candidate in @('python', 'python3', 'py')) {
    if (Get-Command $candidate -ErrorAction SilentlyContinue) { $Script:PythonCmd = $candidate; break }
}
# Grade 0 / no-Python (Dbug 2026-12-19): simulate flag degrades the
# ACTIVATION phase only (Grade 0.1, not started, install still succeeds).
$Script:SimulateNoPython = ($env:BUGWORLD_SIMULATE_NO_PYTHON -eq '1')
$Script:PythonForActivation = (-not $Script:SimulateNoPython)
if ($Script:SimulateNoPython) {
    Write-Warn 'BUGWORLD_SIMULATE_NO_PYTHON=1: simulating no Python for the activation phase. Unelevated UBI/UCI will be registered and materialised at Grade 0.1 and NOT started; this install can still succeed. See tutorials.html (Grade 0 / no Python).'
}
if (-not $Script:PythonCmd -and -not $Script:SimulateNoPython) {
    Write-Host ''
    Write-Host 'Python 3 was not found on this computer.' -ForegroundColor Red
    Write-Host 'What that means in Bugworld terms: without Python your unelevated UBI and UCI servers cannot run yet, so they would stay at Grade 0.1 (registered and materialised, not activated/running). Grade 0.2 needs the servers verified running. The dashboard and tutorials.html explain this and the copy-paste steps to install Python and start the servers.'
    Write-Host 'Honest limitation of this draft: the installer generation phase itself still uses Python in places, so it cannot finish generating an install on a machine with truly no Python yet. Nothing has been changed.'
    Write-Host 'How to get it: download it from https://www.python.org/downloads/ (tick "Add Python to PATH" during setup), open a fresh pwsh window, then run this installer again. Latest PowerShell: https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows'
    throw 'Python 3 is missing.'
}
if (-not (Test-Dependency 'node' 'Node.js - the program that runs the control service. You need version 22.5 or newer.' 'Download it from https://nodejs.org/en/download - pick the version for your computer (22.5 or newer).')) { throw 'Node.js is missing.' }
if (-not (Test-Dependency 'npm' 'npm - the tool that installs the control service''s extra pieces. It normally comes with Node.js.' 'Install Node.js (see above) - npm comes with it.')) { throw 'npm is missing.' }
if (-not (Test-Dependency 'git' 'Git - the tool for getting code from the internet.' 'Download it from https://git-scm.com/downloads')) { throw 'Git is missing.' }

# Node >= 22.5 is required for the built-in node:sqlite module.
$NodeVersionRaw = (node --version).TrimStart('v')
$NodeVersion = [Version]$NodeVersionRaw
if ($NodeVersion -lt [Version]'22.5') {
    Write-Host ''
    Write-Host "Your Node.js is version $NodeVersionRaw, but this installer needs version 22.5 or newer." -ForegroundColor Red
    Write-Host 'Please update Node.js from https://nodejs.org/en/download, then run this installer again. Nothing has been changed.'
    throw 'Node.js is too old.'
}
& node -e "require('node:sqlite')" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host ''
    Write-Host 'Your Node.js does not include its built-in database piece (node:sqlite), which the control service needs.' -ForegroundColor Red
    Write-Host 'Please install Node.js version 22.5 or newer from https://nodejs.org/en/download, then run this installer again. Nothing has been changed.'
    throw 'node:sqlite is missing.'
}

# ============================================================================
# Usage
# ============================================================================
function Show-Usage {
    Write-Host 'Usage: initialize_ipo_regime.v2.2-draft2.ps1'
    Write-Host '       [-Root [-RootParent <folder>] |'
    Write-Host '        -NonRoot [-Location <folder>] [-ProjectName <name>] [-Instances <2-10>]]'
    Write-Host '       [-Environment <name>] [-UserName <display name>]'
    Write-Host '       [-ProtocolVersion <version>] [-NowUtc <ISO instant>]'
    Write-Host ''
    Write-Host 'DRAFT v2.2 second draft (pre-foundation, not locked, UNTESTED on Windows).'
    Write-Host 'Scenario one: root pair (default C:\dbug + C:\.bughub), Orchestrator'
    Write-Host 'on the year port (2026), unelevated UBI canonical 2005.'
    Write-Host 'Scenario two: bugworld_project_0 (renameable) at a chosen location,'
    Write-Host 'flat bugworld_project_1..9 siblings inside it, 2-10 instances (minimum two embedded;'
    Write-Host 'outer renameable, inner exactly bugworld_project_1), 5000-series ports.'
    Write-Host 'Whole-machine scan runs before install (-MachineScan reports only;'
    Write-Host '-ScanRoot is a test hook). WINDOWS UNTESTED.'
    Write-Host 'Questions (Enter = default): root asks 4, chosen location asks 7.'
    Write-Host 'Enter at the fork defaults to scenario ONE in this .ps1 (the .sh defaults to scenario two); type NO for a chosen location.'
    Write-Host 'Grade 0 (pre-foundation, unelevated = not admin_role): UBI/UCI Grade 0 registered, 0.1 materialised, 0.2 verified running; Grades 1/2/3 admin_role only; services not graded.'
    Write-Host 'BUGWORLD_SIMULATE_NO_PYTHON=1 simulates no Python for activation: Grade 0.1, servers not started, installer still succeeds.'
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
    # PS 5.1 / .NET Framework compatible (static RandomNumberGenerator.Fill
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

$GuidA = New-Fsc62Identifier
$GuidB = New-Fsc62Identifier
$GuidC = New-Fsc62Identifier
if (-not (Test-Fsc62Identifier $GuidA 22)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }
if (-not (Test-Fsc62Identifier $GuidB 22)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }
if (-not (Test-Fsc62Identifier $GuidC 22)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }

$GuidBA = $GuidB.Substring(0, 11)
$GuidCA = $GuidC.Substring(0, 11)
if (-not (Test-Fsc62Identifier $GuidBA 11)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }
if (-not (Test-Fsc62Identifier $GuidCA 11)) { Write-Fatal 'A secret code I just made failed its own safety check. Please run the installer again. If it happens again, stop and ask for help.' }

# Classify BOTH unelevated nodes (Grade 0, Dbug 2026-12-19): UBI from
# GUID_BA, UCI from GUID_CA, same never-block rules. Unelevated = NOT
# admin_role; Grades 1/2/3 admin_role only.
$UbiNodeType = Get-NodeTypeForGuid $GuidBA
$UciNodeType = Get-NodeTypeForGuid $GuidCA
Write-Info "Unelevated node types (never-block classification): UBI GUID_BA $GuidBA => $UbiNodeType; UCI GUID_CA $GuidCA => $UciNodeType. Both start at Grade 0 (registered) in the client bugbase."

# Instance UUID for the machine database: the PRIMARY instance row this
# installer records (for the 5005 bootstrap lease) and the node_pts row
# (for the materialized PTS). Generated fresh on every run; it is a
# plain UUID, not a GUID, and it is not secret.
$InstanceId = [System.Guid]::NewGuid().ToString()


# ============================================================================
# v2.2 FORK MACHINERY (port of draft2 .sh resolve_bugworld_year,
# dbpa_resolve, validate_install_roots, resolve_fork)
# ============================================================================
$Script:DefaultDbugRoot = 'C:\dbug'
$Script:DefaultBugHubRoot = 'C:\.bughub'
$Script:DbugRootGiven = $Script:BoundParameters.ContainsKey('DbugRoot')
$Script:BugHubRootGiven = $Script:BoundParameters.ContainsKey('BugHubRoot')

# Transition table cached inline to microseconds (Dbug, 2026-12-16):
# Lunar New Year new-moon instants, Skyfield/JPL DE440s. 2027 value is
# Dbug's canonical instant (recomputed ...07.253406Z, 202 microseconds
# later - delta-T model difference). Script stays the same across
# years; config.json is generated from this table.
$Script:TransitionTable = @(
    @{ Year = 2027; Instant = '2027-02-06T15:56:07.253204Z' },
    @{ Year = 2028; Instant = '2028-01-26T15:12:31.044744Z' },
    @{ Year = 2029; Instant = '2029-02-13T10:31:31.675719Z' },
    @{ Year = 2030; Instant = '2030-02-02T16:07:31.715394Z' },
    @{ Year = 2031; Instant = '2031-01-23T04:31:01.021972Z' },
    @{ Year = 2032; Instant = '2032-02-11T06:24:16.960850Z' }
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
    foreach ($guard in @('C:\Windows', 'C:\Program Files', 'C:\Program Files (x86)')) {
        if (Test-IsUnderOrEqual -Path $parent -Folder $guard) {
            Write-Fatal "The pair cannot live under '$guard'. Please choose another folder. Nothing has been changed."
        }
    }
    if ((Test-IsUnderOrEqual -Path $Dbug -Folder $Script:DefaultDbugRoot) -and ($Dbug -ine $Script:DefaultDbugRoot)) {
        Write-Fatal "The tenancy folder '$Dbug' sits inside the root pair's folder C:\dbug. Nothing has been changed."
    }
    if ((Test-IsUnderOrEqual -Path $BugHub -Folder $Script:DefaultBugHubRoot) -and ($BugHub -ine $Script:DefaultBugHubRoot)) {
        Write-Fatal "The control folder '$BugHub' sits inside the root pair's folder C:\.bughub. Nothing has been changed."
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
        $Script:SeniorityRank = 1
        $Script:DefersTo = ''
        $Script:DominantBugHub = $script:BugHubRoot
        return
    }
    $ancestor = Get-AncestorBugHub -PairParent $pairParent -OwnBugHub $script:BugHubRoot
    if (-not [string]::IsNullOrWhiteSpace($ancestor)) {
        $Script:HierarchyRole = 'subsidiary'
        $Script:DefersTo = $ancestor
        $Script:DominantBugHub = $ancestor
        $Script:SeniorityRank = if ($PairIndex -gt 0) { $PairIndex + 1 } else { 2 }
    } else {
        # No root pair and no ancestor pair above: this top folder
        # (bugworld_project_0 or renamed) holds the dominant.
        $Script:HierarchyRole = 'dominant'
        $Script:SeniorityRank = 1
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
    $entries = @()
    foreach ($canonicalPort in $Script:CanonicalServices.Keys) {
        $mirroredPort = $Script:ServiceBasePort + ([int]$canonicalPort - 2000)
        $entries += ('"' + $Script:CanonicalServices[$canonicalPort] + '": {"canonical_port": ' + $canonicalPort + ', "port": ' + $mirroredPort + '}')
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
# WHOLE-MACHINE SCAN (Dbug, 2026-12-16; redraft stage 4, WINDOWS
# UNTESTED - no pwsh on the build VM; test on BUGBASE-PC1/PC2 from
# Sunday 2026-12-20). Mirror of machine_scan in the .sh drafts:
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
function Get-PythonCommand {
    foreach ($candidate in @('python', 'python3', 'py')) {
        if (Get-Command $candidate -ErrorAction SilentlyContinue) { return $candidate }
    }
    return $null
}
function Invoke-MachineScan {
    if ($env:BUGWORLD_SCAN_DONE -eq '1') {
        Write-Info 'Machine scan: skipped in child run (parent scanned first).'
        return
    }
    Write-Section 'WHOLE-MACHINE SCAN - TOP OF HIERARCHY / PORT-LEASING AUTHORITY'
    $pythonCmd = Get-PythonCommand
    if (-not $pythonCmd) {
        Write-Warn 'Machine scan skipped: no Python found to run it (flagged).'
        $Script:ScanTopKind = 'unscanned'
        return
    }
    $scanCode = @'
import os, string, sys, time
raw = os.environ.get("BUGWORLD_SCAN_ROOTS", "")
roots = [r for r in raw.split(";") if r]
if not roots:
    roots = [d + ":\\" for d in string.ascii_uppercase
             if os.path.isdir(d + ":\\")] or [os.path.abspath(os.sep)]
max_seconds = float(os.environ.get("BUGWORLD_SCAN_MAX_SECONDS", "30"))
max_entries = int(os.environ.get("BUGWORLD_SCAN_MAX_ENTRIES", "200000"))
max_depth = int(os.environ.get("BUGWORLD_SCAN_MAX_DEPTH", "12"))
excluded_names = {"node_modules", ".git", "target", ".cache",
                  "__pycache__", ".secrets", "windows",
                  "program files", "program files (x86)",
                  "programdata", "$recycle.bin",
                  "system volume information", "recovery"}
node_types = ("agent", "alias", "id", "openid", "superid")
start = time.monotonic()
visited = perm_errors = excluded = 0
truncated = False
candidates = []
def is_dir(p):
    try:
        return os.path.isdir(p) and not os.path.islink(p)
    except OSError:
        return False
def verified_pair(folder):
    hub = os.path.join(folder, ".bughub")
    ten = os.path.join(folder, "dbug")
    if not (is_dir(hub) and is_dir(ten)):
        return False
    hub_ok = any(os.path.exists(os.path.join(hub, m)) for m in
                 ("config/bughub.json", "config.json", "db/bugbase.db",
                  "src/main.js"))
    ten_ok = is_dir(os.path.join(ten, "workspace")) or any(
        is_dir(os.path.join(ten, t)) for t in node_types)
    return hub_ok and ten_ok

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
for root in roots:
    root = os.path.abspath(root)
    print("Machine scan root: %s (bound %ss / %d entries / depth %d)"
          % (root, max_seconds, max_entries, max_depth))
    stack = [(root, 0, False)]
    while stack:
        if visited >= max_entries or time.monotonic() - start > max_seconds:
            truncated = True
            break
        folder, depth, suppressed = stack.pop()
        visited += 1
        if verified_pair(folder):
            inner = os.path.join(folder, "bugworld_project_1")
            if is_system_root(folder):
                kind = "root_pair"
            elif is_home_canonical(folder):
                kind = "home_root"
            elif is_dir(inner) and verified_pair(inner):
                kind = "scenario_two_outer"
            else:
                kind = "legacy_single_pair"
            if not suppressed:
                candidates.append((kind, folder))
            if kind != "root_pair":
                suppressed = True
        if depth >= max_depth:
            continue
        try:
            with os.scandir(folder) as it:
                entries = list(it)
        except OSError:
            perm_errors += 1
            continue
        for entry in entries:
            try:
                if entry.is_symlink() or not entry.is_dir(follow_symlinks=False):
                    continue
            except OSError:
                perm_errors += 1
                continue
            if entry.name.lower() in excluded_names or entry.name in (".bughub", "dbug"):
                excluded += 1
                continue
            stack.append((os.path.join(folder, entry.name), depth + 1, suppressed))
seen, uniq = set(), []
for kind, path in candidates:
    if path not in seen:
        seen.add(path); uniq.append((kind, path))
candidates = uniq

# Explicit position checks (also when scan roots are bounded/simulated).
for _pos_kind, _pos_path in (("root_pair", system_root), ("home_root", home_root),
                             ("home_root", os.path.join(home_root, "bugworld_project_0"))):
    _state = pair_state(_pos_path)
    if _state == "authentic" and all(canon(_pos_path) != canon(_p) for _k, _p in candidates):
        candidates.append((_pos_kind, _pos_path))
    elif _state == "incomplete":
        print("SCAN_INCOMPLETE_POSITION=%s %s" % (_pos_kind, _pos_path))
        print("  WARNING: incomplete Bug World pair at %s - not authentic, NOT given dominance; explicit repair/overwrite is required if installing there." % _pos_path)
candidates.sort(key=lambda kp: (canon(kp[1]), kp[0]))
for kind, path in candidates:
    print("SCAN_CANDIDATE=%s %s" % (kind, path))
roots_found = [p for k, p in candidates if k == "root_pair"]
home_found = [p for k, p in candidates if k == "home_root"]
outers = [p for k, p in candidates if k == "scenario_two_outer"]
if roots_found:
    top_kind, top_path = "root_pair", roots_found[0]
elif home_found:
    top_kind, top_path = "home_root", home_found[0]
elif len(outers) == 1:
    top_kind, top_path = "scenario_two_outer", outers[0]
elif len(outers) > 1:
    top_kind, top_path = "ambiguous_multiple", ""
else:
    top_kind, top_path = "none", ""
print("SCAN_STATS=visited=%d permission_errors=%d excluded=%d truncated=%s elapsed_seconds=%.2f"
      % (visited, perm_errors, excluded,
         "true" if truncated else "false", time.monotonic() - start))
if truncated:
    print("  WARNING: scan hit its bound and was truncated; a top outside the bound may exist undiscovered.")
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
'@
    $scanOut = $scanCode | & $pythonCmd -
    foreach ($line in $scanOut) {
        Write-Host $line
        if ($line -like 'SCAN_TOP_KIND=*') { $Script:ScanTopKind = $line.Substring(14) }
        if ($line -like 'SCAN_TOP_PATH=*') { $Script:ScanTopPath = $line.Substring(14) }
        if ($line -like 'SCAN_AUTHORITY_KIND=*') { $Script:ScanAuthorityKind = $line.Substring(20) }
        if ($line -like 'SCAN_AUTHORITY_PATH=*') { $Script:ScanAuthorityPath = $line.Substring(20) }
        if ($line -like 'SCAN_AUTHORITY_REASON=*') { $Script:ScanAuthorityReason = $line.Substring(22) }
        if ($line -like 'SCAN_CANDIDATE_DECISION=*') { $Script:ScanCandidateDecisions += $line.Substring(24) }
        if ($line -like 'SCAN_STALE_CANDIDATE=*') { $Script:ScanStaleCandidates += $line.Substring(21) }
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
    } else {
        Write-Info 'Scan verdict: no existing top found within the scan bound.'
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
        $answer = (Read-Host 'Install at the root (scenario one, the .ps1 Enter default)? Press Enter for yes, or type NO for scenario two at a chosen location').Trim()
        if ($answer -eq '' -or $answer -in @('YES','yes','Y','y')) { $Script:ForkMode = 'root' }
        elseif ($answer -in @('NO','no','N','n')) { $Script:ForkMode = 'non-root' }
        else { Write-Fatal 'Please answer Enter (scenario one, root) or NO (scenario two, chosen location). Nothing has been changed.' }
    }
    if ($Script:ForkMode -eq 'root') {
        $rootParent = $RootParent.TrimEnd('\')
        if ($rootParent -match '^[A-Za-z]:$') { $rootParent += '\' }
        if ([string]::IsNullOrWhiteSpace($rootParent)) { $rootParent = 'C:\' }
        $script:RootParent = $rootParent
        $script:DbugRoot = Join-Path $rootParent 'dbug'
        $script:BugHubRoot = Join-Path $rootParent '.bughub'
        Test-InstallRoot -Dbug $script:DbugRoot -BugHub $script:BugHubRoot
        # Script test: does the pair already exist at the root?
        if ((Test-Path -LiteralPath $script:DbugRoot) -and (Test-Path -LiteralPath $script:BugHubRoot)) {
            Write-Section 'ALREADY INSTALLED AT THE ROOT'
            Write-Info "dbug and .bughub already exist at $rootParent - scenario one is already in place."
            Write-Info 'Nothing will be changed. Health check:'
            try {
                $null = Invoke-RestMethod -Uri "http://127.0.0.1:$($Script:BugworldYear)/bughub/v1/health" -UseBasicParsing -Method Get -TimeoutSec 5 -ErrorAction Stop
                Write-Ok "Orchestrator answers on $($Script:BugworldYear)."
            } catch {
                Write-Warn "Orchestrator does not answer on $($Script:BugworldYear) (services may be stopped)."
            }
            $Script:AlreadyInstalled = $true
            return
        }
        if ((Test-Path -LiteralPath $script:DbugRoot) -or (Test-Path -LiteralPath $script:BugHubRoot)) {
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
$DbugDisplayName = "dbug ($UserName)"
$AdminDisplayName = "admin ($UserName)"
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
function Resolve-ProjectQuestions {
    if ($Script:ForkMode -ne 'non-root') { return }
    if ([string]::IsNullOrWhiteSpace($script:Location)) {
        $defaultLocation = $env:USERPROFILE
        if ([string]::IsNullOrWhiteSpace($defaultLocation)) { $defaultLocation = 'C:\' }
        Write-Section 'CHOSEN LOCATION'
        $answer = (Read-Host "Where shall bugworld_project_0 live? Press Enter for $defaultLocation, or type a folder").Trim()
        $script:Location = if ([string]::IsNullOrWhiteSpace($answer)) { $defaultLocation } else { $answer }
    }
    if ($script:Location -match '^[A-Za-z]:$') { $script:Location += '\' }
    if (-not [System.IO.Path]::IsPathRooted($script:Location)) {
        Write-Fatal "The location '$($script:Location)' is not a full path starting with a drive letter. Nothing has been changed."
    }
    if (-not (Test-Path -LiteralPath $script:Location -PathType Container)) {
        Write-Fatal "The folder '$($script:Location)' does not exist. Nothing has been changed."
    }
    if (-not $Script:ProjectNameGiven) {
        $answer = (Read-Host 'Name of the project folder? Press Enter for bugworld_project_0, or type any name you wish').Trim()
        $script:ProjectName = if ([string]::IsNullOrWhiteSpace($answer)) { 'bugworld_project_0' } else { $answer }
    }
    if ([string]::IsNullOrWhiteSpace($script:ProjectName) -or $script:ProjectName -match '[\\/:*?"<>|]' -or $script:ProjectName -in @('.','..')) {
        Write-Fatal 'That project name cannot be used as a folder name. Nothing has been changed.'
    }
    if (-not $Script:InstancesGiven) {
        $answer = (Read-Host 'How many Bugworld instances (2-10, minimum two embedded)? Press Enter for 2').Trim()
        if ([string]::IsNullOrWhiteSpace($answer)) { $script:Instances = 2 }
        else {
            $parsed = 0
            if (-not [int]::TryParse($answer, [ref]$parsed)) {
                Write-Fatal "Instance count must be between 2 and 10 (you gave '$answer'). Nothing has been changed."
            }
            $script:Instances = $parsed
        }
    }
    if ($script:Instances -eq 1) {
        Write-Fatal 'Scenario two needs a minimum of TWO embedded instances (2-10): the outer folder (renameable) plus exactly bugworld_project_1 inside it, which is the marker the machine scan verifies by contents. One instance is refused. Nothing has been changed.'
    }
    if ($script:Instances -lt 2 -or $script:Instances -gt 10) {
        Write-Fatal "Instance count must be between 2 and 10 (you gave '$($script:Instances)'). Nothing has been changed."
    }
    $Script:ProjectRoot = Join-Path $script:Location $script:ProjectName
    if (Test-Path -LiteralPath $Script:ProjectRoot) {
        Write-Fatal "$($Script:ProjectRoot) already exists. This draft will not merge into or overwrite an existing project. Nothing has been changed."
    }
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
            Write-Ok "Dashboard page opened in default browser: $page"
        } catch {
            Write-Warn "Dashboard: could not open $page in the default browser (install unaffected). $($_.Exception.Message)"
        }
    }
}


# Runtime index page (Douglas, 2026-12-18; location ruled by Dbug
# 2026-12-19): third page built by the installer at runtime listing
# every active dashboard. Both scenarios: index at
# dbug\workspace\index.html next to dashboard.html (scenario one at the
# root: C:\dbug\workspace\index.html; scenario two in the top pair's
# dbug\workspace\, listing 2 up to 10, subsidiary links relative up and
# across). Mirrors write_index_page in the shell.
# Tutorials placeholder (Douglas, 2026-12-19): mirrors
# write_tutorials_page in the shell. dbug\workspace\tutorials.html beside
# index.html/dashboard.html in EVERY instance; index/dashboard link to it.

# PSP runtime config + cascade resolvers (Dbug 2026-12-19; .sh parity).
# Writes dbug\workspace\config\bugworld-runtime.json (+ .js mirror)
# with ONLY public/runtime values and relative paths, plus the generic
# psp_cascade.py / psp-cascade.js resolvers. Preserves instances list.
function Get-RelativePts {
    param([string]$BaseName, [string]$NodeType, [string]$EnvName)
    $code = if ($BaseName.Length % 2 -eq 1) { $BaseName + '-' } else { $BaseName }
    $parts = @('dbug', $NodeType, $BaseName, $EnvName) + ($code.ToCharArray() | ForEach-Object { [string]$_ }) + @($code.Substring($code.Length - 2), 'mcp', 'server.py')
    return ($parts -join '/')
}
function Write-RuntimeConfig {
    param([string]$Name, [string]$SiblingName, [string]$SiblingHref)
    $cfgDir = Join-Path $WorkspaceRoot 'config'
    New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
    $cfgPath = Join-Path $cfgDir 'bugworld-runtime.json'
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
            workspace = 'dbug/workspace'; config_dir = 'dbug/workspace/config'
            runtime_config = 'dbug/workspace/config/bugworld-runtime.json'
            secrets_file = 'dbug/workspace/.secrets/bugworld_session_vault.json'
            bugworld_session_config = "dbug/workspace/sessions/$GuidBA/$Environment/config"
            client_session_config = "dbug/workspace/sessions/$GuidCA/$Environment/config"
            client_ata_state = "dbug/workspace/sessions/$GuidCA/$Environment/config/ata_state.json"
            tutorials_manifest = 'dbug/workspace/tutorials/tutorials_manifest.json'
        }
    }
    if (Test-Path -LiteralPath $cfgPath) {
        try {
            $old = Get-Content -LiteralPath $cfgPath -Raw | ConvertFrom-Json
            if ($old.instances) { $cfg['instances'] = $old.instances }
        } catch { }
    }
    $json = $cfg | ConvertTo-Json -Depth 6
    [System.IO.File]::WriteAllText($cfgPath, $json, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $cfgDir 'bugworld-runtime.js'), "window.BUGWORLD_RUNTIME = $json;`n", (New-Object System.Text.UTF8Encoding($false)))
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
     ata_state.json existence there (empty = pre-foundation);
  5. Bugworld year / ports / node types from the runtime config
     dbug/workspace/config/bugworld-runtime.json, falling back to
     .bughub/config.json / .bughub/config/bughub.json for the year.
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


def _rel_pts(base, ntype, env):
    code = base + "-" if len(base) % 2 == 1 else base
    return "/".join(["dbug", ntype, base, env] + list(code) +
                    [code[-2:], "mcp", "server.py"])


def resolve(start=None):
    start = start or os.path.dirname(os.path.abspath(__file__))
    pair = find_pair_root(start)
    if not pair:
        raise SystemExit("PSP cascade: no Bugworld pair root above %s" % start)
    workspace = os.path.join(pair, "dbug", "workspace")
    secrets = os.path.join(workspace, ".secrets",
                           "bugworld_session_vault.json")
    secrets_present = os.path.isfile(secrets)  # presence only, never read
    runtime = _read_json(os.path.join(
        workspace, "config", "bugworld-runtime.json")) or {}
    # Cascade step 3: Bugworld config guid_ca.json under sessions/.
    ba = env = ca = None
    for pointer in sorted(glob.glob(os.path.join(
            workspace, "sessions", "*", "*", "config", "guid_ca.json"))):
        data = _read_json(pointer) or {}
        if data.get("GUID_CA"):
            parts = pointer.split(os.sep)
            ba, env, ca = parts[-4], parts[-3], data["GUID_CA"]
            break
    if not ca:  # fall back to runtime config public values
        ba = runtime.get("guid_ba"); ca = runtime.get("guid_ca")
        env = runtime.get("env")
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
        if not rel and ntype:
            rel = _rel_pts(base, ntype, env)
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
function relPts(base, type, env) {
  const code = base.length % 2 === 1 ? base + '-' : base;
  return ['dbug', type, base, env].concat(code.split(''), [code.slice(-2), 'mcp', 'server.py']).join('/');
}
function resolveCascade(start) {
  const pair = findPairRoot(start || __dirname);
  if (!pair) throw new Error('PSP cascade: no Bugworld pair root above ' + (start || __dirname));
  const workspace = path.join(pair, 'dbug', 'workspace');
  const secretsPresent = fs.existsSync(path.join(workspace, '.secrets', 'bugworld_session_vault.json'));
  const runtime = readJson(path.join(workspace, 'config', 'bugworld-runtime.json')) || {};
  let ba = null, env = null, ca = null;
  const sessions = path.join(workspace, 'sessions');
  if (fs.existsSync(sessions)) {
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
    const rel = node.pts_relative || (node.type ? relPts(base, node.type, env) : null);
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
}

function Write-TutorialsPage {
    param([string]$TutorialsPath)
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
    [System.IO.File]::WriteAllText((Join-Path $tutDir 'tutorials_manifest.js'), $manifestJs, (New-Object System.Text.UTF8Encoding($false)))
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
<pre>python3 /path/to/your/dbug/&lt;type&gt;/&lt;base_name&gt;/&lt;ENV&gt;/&hellip;/mcp/server.py</pre>
<p>Windows PowerShell (<code>pwsh</code>) example:</p>
<pre>python C:\path\to\your\dbug\&lt;type&gt;\&lt;base_name&gt;\&lt;ENV&gt;\&hellip;\mcp\server.py</pre>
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
(<code>dbug/workspace/config/bugworld-runtime.json</code>) &mdash;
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
<pre>$cfg=Get-Content config/bugworld-runtime.json -Raw | ConvertFrom-Json
$bugworldYear=$cfg.bugworld_year  # from your runtime config, never hard-coded
$org=&quot;bugworld$bugworldYear&quot;
$base=&quot;https://raw.githubusercontent.com/$org/dbug/main/workspace/tutorials&quot;
New-Item -ItemType Directory -Force tutorials | Out-Null
$m=Invoke-RestMethod &quot;$base/tutorials_manifest.json&quot;
$m | ConvertTo-Json -Depth 5 | Set-Content tutorials/tutorials_manifest.json
&quot;window.BUGWORLD_TUTORIALS_MANIFEST = $($m | ConvertTo-Json -Depth 5);&quot; | Set-Content tutorials/tutorials_manifest.js
$m.tutorials | ForEach-Object { Invoke-WebRequest &quot;$base/$($_.href -replace &#x27;^tutorials/&#x27;,&#x27;&#x27;)&quot; -OutFile $_.href }
&#x27;Done - refresh tutorials.html&#x27;</pre>
<h3>Linux &mdash; shell</h3>
<pre>python3 - &lt;&lt;&#x27;PY&#x27;
import json, urllib.request, pathlib
cfg=json.load(open(&#x27;config/bugworld-runtime.json&#x27;))
bugworld_year=cfg[&#x27;bugworld_year&#x27;]  # from your runtime config, never hard-coded
org=f&#x27;bugworld{bugworld_year}&#x27;
base=f&#x27;https://raw.githubusercontent.com/{org}/dbug/main/workspace/tutorials&#x27;
pathlib.Path(&#x27;tutorials&#x27;).mkdir(exist_ok=True)
m=json.load(urllib.request.urlopen(base+&#x27;/tutorials_manifest.json&#x27;))
pathlib.Path(&#x27;tutorials/tutorials_manifest.json&#x27;).write_text(json.dumps(m,indent=2))
pathlib.Path(&#x27;tutorials/tutorials_manifest.js&#x27;).write_text(&#x27;window.BUGWORLD_TUTORIALS_MANIFEST = &#x27;+json.dumps(m,indent=2)+&#x27;;&#x27;)
for t in m[&#x27;tutorials&#x27;]:
    data=urllib.request.urlopen(base+&#x27;/&#x27;+t[&#x27;href&#x27;].removeprefix(&#x27;tutorials/&#x27;)).read()
    pathlib.Path(t[&#x27;href&#x27;]).write_bytes(data)
print(&#x27;Done - refresh tutorials.html&#x27;)
PY</pre>
</section>
<section class="card"><h2>Tutorials</h2>
<p><input id="q" type="search" placeholder="Search tutorials&hellip;" aria-label="Search tutorials"></p>
<div id="list"><p>Loading tutorial list&hellip;</p></div></section>
<p><a href="index.html">BUGWORLD Index</a> &middot;
<a href="dashboard.html">Dashboard</a></p>
<footer>BUGWORLD &middot; DBUG without the e &middot; Bugs are free !!!</footer>
<script src="config/bugworld-runtime.js"></script>
<script src="tutorials/tutorials_manifest.js"></script>
<script>
// Canonical list: tutorials/tutorials_manifest.json (edit that; regenerate
// the .js mirror). Browsers block fetch() of local files under file://, so
// under file:// this page uses the .js mirror loaded above; served over
// http(s) it fetches the canonical JSON. Adding tutorials therefore never
// requires touching index.html, dashboard.html or this page.
// PSP: year/org derived at runtime from config/bugworld-runtime.js.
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
    # PSP: no year/GUID/ENV substituted into this page; it reads the
    # runtime config at open/run time (see .sh parity note).
    [System.IO.File]::WriteAllText($TutorialsPath, $page, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "Tutorials page (PSP generic; year/org from runtime config at runtime) + empty manifest: $TutorialsPath ; $tutDir\tutorials_manifest.json (beside sessions/)"
}

function Write-IndexPage {
    param([string]$IndexPath, [array]$Instances)
    # PSP: instance list is runtime config, not page content.
    $cfgDir = Join-Path (Split-Path -Parent $IndexPath) 'config'
    New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
    $cfgPath = Join-Path $cfgDir 'bugworld-runtime.json'
    $cfg = [ordered]@{}
    if (Test-Path -LiteralPath $cfgPath) {
        try {
            $old = Get-Content -LiteralPath $cfgPath -Raw | ConvertFrom-Json
            foreach ($prop in $old.PSObject.Properties) { $cfg[$prop.Name] = $prop.Value }
        } catch { }
    }
    $cfg['instances'] = $Instances
    $json = $cfg | ConvertTo-Json -Depth 6
    [System.IO.File]::WriteAllText($cfgPath, $json, (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText((Join-Path $cfgDir 'bugworld-runtime.js'), "window.BUGWORLD_RUNTIME = $json;`n", (New-Object System.Text.UTF8Encoding($false)))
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
<p><span id="count">?</span> active dashboard page(s). Each dashboard shows only its own project&#8217;s three servers.</p>
<p><a href="tutorials.html">BUGWORLD Tutorials</a> &mdash; start the tutorial course here.</p>
<div id="cards"><p>Loading from runtime config&hellip;</p></div>
<footer>BUGWORLD &middot; DBUG without the e &middot; Bugs are free !!!</footer>
<script src="config/bugworld-runtime.js"></script>
<script>
// PSP: instances/ports come from config/bugworld-runtime.js at runtime;
// nothing installation-specific is embedded in this page.
const INSTANCES = (window.BUGWORLD_RUNTIME && window.BUGWORLD_RUNTIME.instances) || [];
function esc(s){return String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/"/g,"&quot;");}
document.getElementById("count").textContent = INSTANCES.length;
document.getElementById("cards").innerHTML = INSTANCES.map(function(i){
  return "<section class=\\"card\\" data-orch=\\""+i.orchestrator_port+"\\" data-ubi=\\""+i.ubi_port+"\\" data-uci=\\""+i.uci_port+"\\">"
    +"<h2>"+esc(i.name)+" <span class=\\"role\\">"+esc(String(i.role).toUpperCase())+"</span></h2>"
    +"<p>Orchestrator "+i.orchestrator_port+" &middot; UBI "+i.ubi_port+" &middot; UCI "+i.uci_port+"</p>"
    +"<p class=\\"status\\">Checking servers&hellip;</p>"
    +"<p><a href=\\""+esc(i.dashboard_href)+"\\">Open dashboard</a></p></section>";
}).join("") || "<p>No instances in runtime config yet.</p>";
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
    [System.IO.File]::WriteAllText($IndexPath, $page, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "Index page (PSP generic) built: $IndexPath ($($Instances.Count) dashboard(s) in runtime config)"
}

function Invoke-ProjectParent {
    if ($Script:ForkMode -ne 'non-root') { return }
    # Hierarchy: look UP from the (possibly renamed) top folder. A root
    # .bughub (C:\.bughub) or any ancestor pair above it outranks this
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
    Invoke-OfferDeleteStaleFolders -Target $Script:ProjectRoot
    Write-Host ''
    Write-Host 'If you are happy with the plan above, type exactly this and press Enter:'
    Write-Host '    INITIALIZE IPO REGIME'
    $confirmation = (Read-Host 'Type the words to go ahead').Trim()
    if ($confirmation -ne 'INITIALIZE IPO REGIME') {
        Write-Fatal 'Those words did not match, so nothing has been changed.'
    }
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
    for ($level = 0; $level -lt $script:Instances; $level++) {
        $pair = $level + 1
        $ubiRequested = 5005 + $level * 100
        $orchRequested = 5000 + $level * 100 + $Script:OrchYearEnding
        $ubi = Resolve-DbpaPort -Port $ubiRequested -Label "pair $pair unelevated UBI"
        $orch = Resolve-DbpaPort -Port $orchRequested -Label "pair $pair Orchestrator"
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
        Write-Section "Instance $pair of $($script:Instances): $parent (UBI $ubi, Orchestrator $orch)"
        $nowArg = if ([string]::IsNullOrWhiteSpace($NowUtc)) { (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') } else { $NowUtc }
        $hierarchyRole = if (($level -eq 0) -and $topIsDominant) { 'dominant' } else { 'subsidiary' }
        $defersTo = if ($level -eq 0) { $aboveBugHub } else { Join-Path $Script:ProjectRoot '.bughub' }
        $seniorityRank = $pair + $rankOffset
        $childArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath,
            '-ChildTenancy', '-AllowOutsideHome', '-Confirmed',
            '-DbugRoot', (Join-Path $parent 'dbug'),
            '-BugHubRoot', (Join-Path $parent '.bughub'),
            '-PairIndex', "$pair", '-Seniority', "pair_$pair",
            '-HierarchyRole', $hierarchyRole, '-SeniorityRank', "$seniorityRank",
            '-DefersTo', $defersTo, '-DominantBugHub', $dominantBugHub,
            '-UbiPort', "$ubi", '-OrchestratorPort', "$orch",
            '-Environment', $Environment, '-UserName', $UserName,
            '-ProtocolVersion', $ProtocolVersion, '-NowUtc', $nowArg)
        if ($level -lt ($script:Instances - 1)) { $childArgs += '-SubsidiariesExpected' }
        $env:BUGWORLD_SCAN_DONE = '1'
        $env:BUGWORLD_DOMINANCE_REASON = if ($Script:ScanAuthorityReason) { $Script:ScanAuthorityReason } elseif ($topIsDominant) { 'new-install' } else { 'ancestor' }
        & $hostExe @childArgs
        $env:BUGWORLD_SCAN_DONE = ''
        if ($LASTEXITCODE -ne 0) {
            Write-Fatal "Instance $pair could not be created (exit $LASTEXITCODE). Earlier instances are left as they are; remove the project with the delete draft before retrying."
        }
        $defersToOrNull = $null
        if (-not [string]::IsNullOrWhiteSpace($defersTo)) { $defersToOrNull = $defersTo }
        $binding = [ordered]@{
            pair_index = $pair
            unelevated_ubi_requested = $ubiRequested
            unelevated_ubi_bound = $ubi
            orchestrator_requested = $orchRequested
            orchestrator_bound = $orch
            dbpa_bumps = [ordered]@{
                ubi = [int](($ubi - $ubiRequested) / 10000)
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
        $projectLabel = if ($pair -eq 1) { $script:ProjectName } else { "bugworld_project_$($pair - 1)" }
        $indexInstances += [ordered]@{ name=$projectLabel; role=$hierarchyRole; pair_index=$pair; orchestrator_port=$orch; ubi_port=$ubi; uci_port=($ubi - 1); dashboard_href=$(if ($pair -eq 1) { 'dashboard.html' } else { "../../bugworld_project_$($pair - 1)/dbug/workspace/dashboard.html" }) }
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
    # Index in the top pair's dbug\workspace\ next to dashboard.html
    # (Dbug ruling 2026-12-19). Only the index page opens.
    $indexPath = Join-Path $Script:ProjectRoot 'dbug\workspace\index.html'
    Write-IndexPage -IndexPath $indexPath -Instances $indexInstances
    Open-DashboardPages -Pages @($indexPath)
    Write-Section 'DONE - YOUR BUGWORLD PROJECT IS READY'
    Write-Ok "$($script:Instances) instance(s) created under $($Script:ProjectRoot), each a separate tenancy. Core three auto-start by default yes (Orchestrator not graded; UBI/UCI Grade 0.2 verified running or Grade 0.1 not running without Python). "
    Write-Ok "Delete with: delete_ipo_regime.v2.2-draft2.ps1 -Project $($Script:ProjectRoot)"
    $Script:ProjectParentDone = $true
}
Resolve-ProjectQuestions
Invoke-ProjectParent
if ($Script:ProjectParentDone) { return }

# ---------------------------------------------------------------------------
# Timestamps (bash: ISO-8601 'o' format and yyMMdd-HHmmss-ffffff, UTC)
# ---------------------------------------------------------------------------
$TimestampIso = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.ffffffZ')
$TimestampFile = (Get-Date).ToUniversalTime().ToString('yyMMdd-HHmmss-ffffff')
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
$BugHubSrcConfigRoot = Join-Path $BugHubSrcRoot 'config'
$BugHubSrcRoutesRoot = Join-Path $BugHubSrcRoot 'routes'
$BugHubSrcArchiveRoot = Join-Path $BugHubSrcRoot '.archive'

$MasterVaultPath = Join-Path $SecretsRoot 'bugworld_session_vault.json'
$PublicRecordPath = Join-Path $SecretsRoot "bugworld_session_$TimestampFile.json"
$JournalPath = Join-Path $SecretsArchiveRoot "ipo-regime-journal-$TimestampFile.json"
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
#   raw into a JSON file is invalid: "C:\.bughub" contains "\.", which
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
# upserts the unelevated node row in the CLIENT bugbase (authoritative)
# mirrored to pair .bughub bugbase node_pts. Node sqlite, so recording
# does not itself need Python. Migration ALTERs add grade columns to an
# older node_pts. Uses $PtsPath / $UciPtsPath set in Step 5.
# ---------------------------------------------------------------------------
function Record-Grade0 {
    param([string]$Node, [string]$Grade, [string]$Evidence)
    if ($Node -eq 'UBI') { $base = $GuidBA; $type = $UbiNodeType; $pts = $PtsPath; $role = 'UNELEVATED_UBI' }
    else { $base = $GuidCA; $type = $UciNodeType; $pts = $UciPtsPath; $role = 'UNELEVATED_UCI' }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $ClientDbPath) | Out-Null
    New-Item -ItemType Directory -Force -Path $BugHubRuntimeRoot | Out-Null
    $gradeJsPath = Join-Path $BugHubRuntimeRoot 'grade0-record.js'
    $gradeJs = @'
const { DatabaseSync } = require('node:sqlite');
const fs = require('node:fs'); const crypto = require('node:crypto');
const [clientDb, pairDb, instanceId, node, role, base, type, pts, grade, evidence] = process.argv.slice(2);
if (!['0','0.1','0.2'].includes(grade)) { console.error('FATAL Grade 0 family only (0, 0.1, 0.2); got '+grade); process.exit(1); }
const mat = grade === '0' ? 'not_materialized' : 'materialized';
const now = new Date().toISOString();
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
    .run(crypto.randomUUID(),instanceId,base,type,node,pts,mat,mat==='materialized'?now:null,grade,role,'unelevated',now,evidence,now,now);
  db.close(); return true;
}
upsert(clientDb, true);
let mirrored = false;
try { if (fs.existsSync(pairDb)) mirrored = upsert(pairDb, false); } catch (e) { console.log('WARN Grade 0 mirror to pair bugbase failed: '+e.message); }
console.log(`OK Grade 0 recorded: ${role} grade ${grade} (${evidence}) client=${clientDb}${mirrored?' mirrored=pair-bugbase':''}`);
'@
    [System.IO.File]::WriteAllText($gradeJsPath, $gradeJs, (New-Object System.Text.UTF8Encoding($false)))
    & node $gradeJsPath $ClientDbPath $BugHubDbPath $InstanceId $Node $role $base $type $pts $Grade $Evidence
    if ($LASTEXITCODE -ne 0) { Write-Fatal "Grade 0 recording failed for $role grade $Grade." }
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
  "canonical_bugbase_created": true,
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

Write-Host ''
Write-Host 'One last check before anything is made. If you are happy with the plan above, type exactly this and press Enter:'
Write-Host '    INITIALIZE IPO REGIME'
Write-Host 'Anything else stops the script safely and changes nothing.'
$confirmation = (Read-Host 'Type the words to go ahead').Trim()
if ($confirmation -ne 'INITIALIZE IPO REGIME') {
    Write-Fatal 'Those words did not match, so nothing has been changed. If you meant to go ahead, run the installer again and type exactly: INITIALIZE IPO REGIME'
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
#                                     bugworld_session_<timestamp>.json
#   workspace/.secrets/.archive/    : ipo-regime-journal-<timestamp>.json
#   NOTE: no channel/ tree is created (A-07, OPEN-05).
#   DIFFERENCE FROM BASH (Douglas's ruling 2026-12-09 07:32 GMT): the
#   IPO marker is ONE empty file only, at the GUID_CA config. The bash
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
RWxlbWVudEJ5SWQoJ2ludGVydmFsJykudmFsdWUpOwo8L3NjcmlwdD4KPC9ib2R5Pgo8L2h0bWw+
Cg==
'@
[System.IO.File]::WriteAllBytes($DashboardPath, [Convert]::FromBase64String(($DashboardB64 -replace '\s','')))

# Per-project dashboard (PSP): values to runtime config; page generic.
$DashName = Split-Path -Leaf (Split-Path -Parent $DbugRoot)
if ($PairIndex -eq 1) { $DashSibling = 'bugworld_project_1'; $DashHref = '../../bugworld_project_1/dbug/workspace/dashboard.html' }
elseif ($PairIndex -gt 1) { $DashSibling = $script:ProjectName; $DashHref = '../../dbug/workspace/dashboard.html' }
else { $DashSibling = ''; $DashHref = '' }
Write-RuntimeConfig -Name $DashName -SiblingName $DashSibling -SiblingHref $DashHref
$DashHtml = [System.IO.File]::ReadAllText($DashboardPath)
$runtimeCfgJs = "(function(){var r=window.BUGWORLD_RUNTIME||{};return {name:r.name||'Bugworld',role:r.role||'',orchestratorPort:r.orchestratorPort||0,ubiPort:r.ubiPort||0,uciPort:r.uciPort||0,dominantOrchestratorPort:r.dominantOrchestratorPort||r.orchestratorPort||0,siblingName:r.siblingName||'',siblingHref:r.siblingHref||''};})()"
$DashHtml = [regex]::Replace($DashHtml, '/\*BUGWORLD_CONFIG_START\*/.*?/\*BUGWORLD_CONFIG_END\*/', $runtimeCfgJs.Replace('$', '$$'), 'Singleline')
if ($DashHtml -notmatch 'config/bugworld-runtime\.js') {
    $DashHtml = $DashHtml.Replace("<script>`n'use strict';", "<script src=`"config/bugworld-runtime.js`"></script>`n<script>`n'use strict';")
}
$DashHtml = $DashHtml.Replace('.bughub orchestrator, canonical (scenario two: 5026 dominant / 5126 subsidiary)', '.bughub orchestrator, canonical year port (scenario two: 50<yy> dominant / 51<yy> subsidiary, yy = Bugworld year ending)')
$DashHtml = $DashHtml.Replace('Is the dominant Bughub Orchestrator running on port 5026?', 'Is the dominant Bughub Orchestrator running on its runtime-config port?')
if ($DashHtml -notmatch 'tutorials\.html') { $DashHtml = $DashHtml.Replace('</body>', '<p style="margin:1rem 0"><a href="tutorials.html">BUGWORLD Tutorials</a></p></body>') }
# Grade 0 panel (Dbug 2026-12-19, parity with .sh): per unelevated node
# grade + running/not running probed live; Orchestrator service not graded.
if ($DashHtml -notmatch 'grade0-panel') {
    $gradePanel = '<section id="grade0-panel" style="margin:1rem 0;padding:1rem;border:1px solid #30363d;border-radius:10px">' +
      '<h2>Grade 0 &mdash; unelevated nodes (pre-foundation, not admin_role)</h2>' +
      '<p>Grade 0 = registered in the client bugbase; Grade 0.1 = materialised (server.py written at its PTS) but not running; Grade 0.2 = registered + materialised + activated (server verified running). Grades 1/2/3 are admin_role only. Services are not graded.</p>' +
      '<p>UNELEVATED_UBI: <strong id="grade0-ubi">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>' +
      '<p>UNELEVATED_UCI: <strong id="grade0-uci">Grade 0.1 &mdash; not running (checking&hellip;)</strong></p>' +
      '<p>Orchestrator service (not graded): <strong id="grade0-orch">checking&hellip;</strong></p>' +
      '<p>If a server is not running (for example Python is not installed yet), the node stays safely at Grade 0.1. See <a href="tutorials.html">BUGWORLD Tutorials</a> &mdash; Grade 0 / no Python / opening a terminal &mdash; for copy-paste next steps.</p>' +
      '<script>(function(){' +
      'async function probe(port,path){try{var r=await fetch("http://127.0.0.1:"+port+path);return r.ok;}catch(e){return false;}}' +
      'async function node(id,port){var el=document.getElementById(id);if(!el)return;el.textContent=(await probe(port,"/health"))?"Grade 0.2 \u2014 running (activated, health verified)":"Grade 0.1 \u2014 not running (materialised; see tutorials.html)";}' +
      'async function svc(id,port){var el=document.getElementById(id);if(!el)return;el.textContent=(await probe(port,"/bughub/v1/health"))?"running":"not running";}' +
      'var R=window.BUGWORLD_RUNTIME||{};' +
      'function refresh(){node("grade0-ubi",R.ubiPort);node("grade0-uci",R.uciPort);svc("grade0-orch",R.orchestratorPort);}' +
      'refresh();setInterval(refresh,5000);})();</script></section>'
    $DashHtml = $DashHtml.Replace('</body>', $gradePanel + '</body>')
}
[System.IO.File]::WriteAllText($DashboardPath, $DashHtml)
Write-Ok "Dashboard PSP-generic: ports/name/role from config/bugworld-runtime.js at runtime"
Write-Ok "Dashboard written (per-project): $DashboardPath"
Write-TutorialsPage -TutorialsPath (Join-Path $WorkspaceRoot 'tutorials.html')

Write-Section 'Writing the safety journal (a note of what this run did, so it can be undone if needed)'
New-Item -ItemType Directory -Path (Split-Path -Parent $JournalPath) -Force | Out-Null
Write-Journal -Status 'in_progress' -BugHubCreated $BugHubCreated
Write-Ok "Safety journal written: $JournalPath"

Write-Section 'Making the locked vault for your secret codes, and the public record (which holds only your public tenancy code)'
# Master vault, schema v2 (port of initialize_ipo_regime.ps1; filename A-06).
$VaultJson = @"
{
  "schema_version": 2,
  "created_at": "$TimestampIso",
  "GUID_A": "$GuidA",
  "GUID_B": "$GuidB",
  "GUID_C": "$GuidC",
  "GUID_BA": "$GuidBA",
  "GUID_CA": "$GuidCA",
  "environment": "$Environment",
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
# listen_port 0 and peer_mode_enabled false: peer mode is disabled.
# (Douglas's ruling 2026-12-09 07:25 GMT: listen_port 0 means nothing.)
$IdentityJson = @"
{
  "schema_version": 2,
  "machine_name": "$MachineName",
  "guid_ba": "$GuidBA",
  "guid_ca": "$GuidCA",
  "environment": "$Environment",
  "protocol_version": "$ProtocolVersion",
  "dbug_root": "$DbugRootJson",
  "listen_host": "127.0.0.1",
  "listen_port": 0,
  "peer_mode_enabled": false,
  "created_at": "$TimestampIso",
  "updated_at": "$TimestampIso"
}
"@
Write-NewFile -Path $IdentityPath -Content $IdentityJson

Write-Section 'Making your profile and the empty checklist'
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

# Empty IPO marker (port of initialize_ipo_regime.ps1: empty content).
# ONE file only, at the GUID_CA config, per Douglas's ruling 2026-12-09
# 07:32 GMT: its mere existence tells us we are in the IPO regime
# phase; it is deleted later when we make the transition. The GUID_BA
# copy the bash installer writes is NOT created here.
Write-NewFile -Path $IpoValidatorCaPath -Content ''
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
#   src/config/defaults.json, src/config.js, src/database.js, src/logger.js,
#   src/portAllocator.js, src/routes/*.js, src/serviceFactory.js, src/main.js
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
New-Directory $BugHubSrcConfigRoot
New-Directory $BugHubSrcRoutesRoot
New-Directory $BugHubSrcArchiveRoot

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
    "cells": {"direction": "downward", "max_cells": 6, "tens_digits": [9,8,7,6,5,4], "zero_port_reserved": true},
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

const existing = database.prepare(`
    SELECT allocation_id, block_id
    FROM port_allocations
    WHERE port = ?
      AND lease_state = 'active'
`).get(config.ubiPort);

if (existing) {
    console.log('WARN Port ' + config.ubiPort + ' already has an active lease (block ' + existing.block_id + '); leaving it alone.');
    database.close();
    process.exit(0);
}

const now = new Date().toISOString();
const blockId = crypto.randomUUID();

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
        config.instanceId,
        config.instanceName,
        config.rootPath,
        config.workspaceRoot,
        config.guidBa,
        config.guidCa,
        config.protocolVersion,
        now, now, now, now
    );

    // Reuse the existing row if this root path was already registered
    // (a re-run, or a database from an earlier install).
    const instanceRow = database.prepare(`
        SELECT instance_id
        FROM bugworld_instances
        WHERE root_path = ?
    `).get(config.rootPath);

    const instanceId = instanceRow.instance_id;

    database.prepare(`
        INSERT INTO port_allocation_blocks (
            block_id, instance_id, start_port, end_port,
            service_count, allocation_mode, lease_state, allocated_at
        ) VALUES (?, ?, ?, ?, 1, 'ipo_bootstrap', 'active', ?)
    `).run(blockId, instanceId, Math.floor(config.ubiPort/10)*10, Math.floor(config.ubiPort/10)*10+9, now);

    database.prepare(`
        INSERT INTO port_allocations (
            allocation_id, instance_id, service_name, port, protocol,
            allocation_mode, lease_state, allocated_at, block_id
        ) VALUES (?, ?, 'ubi-bootstrap', ?, 'tcp', 'ipo_bootstrap', 'active', ?, ?)
    `).run(crypto.randomUUID(), instanceId, config.ubiPort, now, blockId);

    database.prepare(`
        INSERT INTO lifecycle_events (
            event_id, instance_id, event_type, event_status, payload_json, created_at
        ) VALUES (?, ?, 'ipo_bootstrap_lease_seeded', 'recorded', ?, ?)
    `).run(
        crypto.randomUUID(),
        instanceId,
        JSON.stringify({ block_id: blockId, port: config.ubiPort, pair_index: config.pairIndex, fork_mode: config.forkMode, allocation_mode: 'ipo_bootstrap' }),
        now
    );

    database.exec('COMMIT');
}
catch (error) {
    database.exec('ROLLBACK');
    fail(error.message);
}

ok('IPO bootstrap lease seeded for port ' + config.ubiPort + ' (block ' + blockId + ').');
info('Port ' + config.ubiPort + ' is held for the UBI server.');
database.close();
'@
Write-NewFile -Path $SeedScriptPath -Content $SeedJs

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
    .run(crypto.randomUUID(), config.instanceId, config.nodeBaseName, config.nodeClassification,
      ptsType, config.ptsPath, matState, matState==='materialized'?now:null, grade,
      config.nodeRole||null, 'unelevated', now, config.gradeEvidence||null, now, now);
  console.log(`OK PTS recorded: ${ptsType} grade ${grade} ${config.ptsPath}`);
}
db.close();
'@
Write-NewFile -Path $RecordPtsScriptPath -Content $RecordPtsJs

Write-Section "Setting up the control service's database"
if (-not (Test-Path -LiteralPath $BugHubDbPath)) {
    & node $InitializerPath $InitializerConfigPath
    if ($LASTEXITCODE -ne 0) { Write-Fatal "The control service's database could not be set up. Please look at the lines just above this message, then run the installer again. If it fails a second time, stop and ask for help - do not delete anything by hand." }
    if (-not (Test-Path -LiteralPath $BugHubDbPath)) { Write-Fatal "The control service's database file was expected at $BugHubDbPath but is not there. Please run the installer again. If it fails a second time, stop and ask for help - do not delete anything by hand." }
    Write-Ok "Machine database: $BugHubDbPath"
} else {
    Write-Warn "Database already exists: $BugHubDbPath"
}

Write-Section "Recording the bootstrap lease for port $($Script:UbiPort)"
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
  "pairIndex": $PairIndexJson,
  "forkMode": "$($Script:ForkMode)"
}
"@
Write-TextFile -Path $SeedConfigPath -Content $SeedJson -Restricted
& node $SeedScriptPath $SeedConfigPath
if ($LASTEXITCODE -ne 0) { Write-Fatal "The bootstrap lease for port $($Script:UbiPort) could not be recorded. Please look at the lines just above this message, then run the installer again. If it fails a second time, stop and ask for help." }
Write-Ok "Bootstrap lease recorded for port $($Script:UbiPort)."

# Session bugbase.db (scaffold: BA session db/ holds bugbase.db; OPEN-02).
# Created with the same schema, WITHOUT a machine_registry row: this is a
# session database, not a machine database. Its intended contents are
# PENDING LOCK.
if (-not (Test-Path -LiteralPath $SessionDbPath)) {
    $SessionDbJs = "const {DatabaseSync}=require('node:sqlite');const fs=require('node:fs');const db=new DatabaseSync(process.argv[1]);db.exec(fs.readFileSync(process.argv[2],'utf8'));db.close();"
    & node -e $SessionDbJs $SessionDbPath $SchemaPath
    if ($LASTEXITCODE -ne 0) { Write-Fatal "Your tenancy's database could not be set up at $SessionDbPath. Please run the installer again. If it fails a second time, stop and ask for help - do not delete anything by hand." }
    Write-Ok "Session database: $SessionDbPath"
} else {
    Write-Warn "Session database already exists: $SessionDbPath"
}

Write-Section "Writing the control service's description file"
# service.manifest.json - port of build_bughub_orchestrator.ps1, adapted:
# listen_port 19001 -> 2026 (A-01); entry "src/main.js" -> "main.js"
# because the manifest sits in src/ in this layout (A-02).
# WINDOWS PATH FIX (one of only two deviations from verbatim reuse): the
# bash manifest hardcodes the database path as /home/hatch/.bughub/db/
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
  "listen_port_source": "PSP cascade/runtime config: .bughub/config/bughub.json control.listen_port (dbug/workspace/config/bugworld-runtime.json ports.orchestrator)",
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

Write-Section "Writing the control service's default settings"
$DefaultsJson = @'
{
  "listen_host": "127.0.0.1",
  "listen_port": null,
  "listen_port_source": "PSP cascade/runtime config: .bughub/config/bughub.json control.listen_port",
  "api_prefix": "/bughub/v1",
  "secondary_lease_range_start": null,
  "secondary_lease_range_end": null,
  "allocation_modes": { "6x9": 54 },
  "max_cells_per_instance": 6,
  "cell_tens_digits_downward": [9,8,7,6,5,4],
  "usable_ports_per_cell": 9
}
'@
Write-NewFile -Path (Join-Path $BugHubSrcConfigRoot 'defaults.json') -Content $DefaultsJson
# PSP defaults are generic; rewritten fresh so no stale port survives.
Write-TextFile -Path (Join-Path $BugHubSrcConfigRoot 'defaults.json') -Content $DefaultsJson

Write-Section "Writing the control service's settings reader"
# WINDOWS PATH FIX (the second of only two deviations from verbatim
# reuse): config.js falls back to '/home/hatch/.bughub' when the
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
// (../dbug/workspace/config/bugworld-runtime.json) cross-checked by
// cascade: secrets-file presence (existence only) ->
// sessions/<GUID_BA>/<ENV>/config/guid_ca.json ->
// sessions/<GUID_CA>/<ENV>/config/ata_state.json existence. A copy
// transplanted into another Bugworld resolves that Bugworld's values.
function pspCascade(bughubRoot) {
    const pairRoot = path.dirname(bughubRoot);
    const workspace = path.join(pairRoot, 'dbug', 'workspace');
    const secretsPresent = fs.existsSync(path.join(
        workspace, '.secrets', 'bugworld_session_vault.json'));
    const runtime = readJsonFile(path.join(
        workspace, 'config', 'bugworld-runtime.json')) || {};
    let guidBa = null, env = null, guidCa = null;
    const sessions = path.join(workspace, 'sessions');
    if (fs.existsSync(sessions)) {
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

    const serviceRoot = path.join(bughubRoot, 'src');
    const defaultsPath = path.join(serviceRoot, 'config', 'defaults.json');
    const serviceDefaults = readJsonFile(defaultsPath) || {};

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
        allocationModes: serviceDefaults.allocation_modes || {},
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
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'config.js') -Content $ConfigJs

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

const crypto = require('node:crypto');
const http = require('node:http');

const CELL_SIZE = 10;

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

    ensureAllocationSchema();

    function getAllocationMode(serviceCount) {
        if (serviceCount <= 10) {
            return '100x10';
        }

        if (serviceCount <= 100) {
            return '10x100';
        }

        if (serviceCount <= 1000) {
            return '1x1000';
        }

        return null;
    }

    function isPortAvailable(port) {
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

    async function isCellBindable(cellStart) {
        const cellEnd = cellStart + CELL_SIZE - 1;
        const conflicts = [];

        for (let port = cellStart; port <= cellEnd; port++) {
            const available = await isPortAvailable(port);

            if (!available) {
                conflicts.push(getPortConflict(port));
            }
        }

        return {
            bindable: conflicts.length === 0,
            conflicts
        };
    }

    function isCellDatabaseAvailable(cellStart) {
        const cellEnd = cellStart + CELL_SIZE - 1;

        const activeCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM port_allocations
            WHERE port BETWEEN ? AND ?
              AND lease_state = 'active'
        `).get(cellStart, cellEnd).count;

        return activeCount === 0;
    }

    async function allocateCells(serviceCount) {
        const poolStart = config.secondaryLeaseRangeStart;
        const poolEnd = config.secondaryLeaseRangeEnd;

        const cellsRequired = Math.ceil(serviceCount / CELL_SIZE);
        const selectedCells = [];
        const rejectedCells = [];

        for (
            let cellStart = poolStart;
            cellStart + CELL_SIZE - 1 <= poolEnd;
            cellStart += CELL_SIZE
        ) {
            if (selectedCells.length >= cellsRequired) {
                break;
            }

            if (!isCellDatabaseAvailable(cellStart)) {
                rejectedCells.push({
                    cell_start: cellStart,
                    cell_end: cellStart + CELL_SIZE - 1,
                    reason: 'active_bughub_lease'
                });

                continue;
            }

            const bindCheck = await isCellBindable(cellStart);

            if (!bindCheck.bindable) {
                rejectedCells.push({
                    cell_start: cellStart,
                    cell_end: cellStart + CELL_SIZE - 1,
                    reason: 'external_or_bind_conflict',
                    conflicts: bindCheck.conflicts
                });

                continue;
            }

            selectedCells.push({
                cell_start: cellStart,
                cell_end: cellStart + CELL_SIZE - 1
            });
        }

        return {
            selectedCells,
            rejectedCells,
            cellsRequired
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
            ORDER BY port ASC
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
                allocation_strategy: 'cellular_non_contiguous',
                cell_size: CELL_SIZE,
                leases: blocks.map(block => ({
                    ...block,
                    allocation_count: getLeaseAllocations(block.block_id).length
                }))
            }
        };
    }

    function getLease(blockId) {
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
                    cell_end: cellEnd
                };

                cells.push(currentCell);
            }
        }

        return {
            status: 200,
            body: {
                ...block,
                allocation_strategy: 'cellular_non_contiguous',
                cell_size: CELL_SIZE,
                cells,
                allocation_count: allocations.length,
                allocations
            }
        };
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
                workaround: conflict.workaround
            });
        }

        const verificationCompletedAt = new Date().toISOString();
        const verificationState = conflictCount === 0
            ? 'verified'
            : 'degraded';

        logger.warn('Cellular port lease verification completed', {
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
                allocation_strategy: 'cellular_non_contiguous',
                cell_size: CELL_SIZE,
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

    async function requestLease(instanceId, serviceCount, contiguous = false) {
        if (!instanceId) {
            return {
                status: 400,
                body: {
                    error: 'instance_id is required'
                }
            };
        }

        if (!Number.isInteger(serviceCount) || serviceCount < 1 || serviceCount > 1000) {
            return {
                status: 400,
                body: {
                    error: 'service_count must be an integer between 1 and 1000'
                }
            };
        }

        const instance = database.prepare(`
            SELECT instance_id
            FROM bugworld_instances
            WHERE instance_id = ?
        `).get(instanceId);

        if (!instance) {
            return {
                status: 404,
                body: {
                    error: `BUGWORLD instance not found: ${instanceId}`
                }
            };
        }

        const allocationMode = getAllocationMode(serviceCount);

        if (!allocationMode) {
            return {
                status: 400,
                body: {
                    error: `service_count ${serviceCount} exceeds the supported maximum of 1000`
                }
            };
        }

        if (contiguous === true) {
            return {
                status: 400,
                body: {
                    error: 'Contiguous allocation is not supported by the cellular allocator',
                    policy: 'BUGHUB uses non-contiguous 10-port cells so isolated external listeners do not invalidate large leases.',
                    workaround: 'Submit the request without contiguous=true.'
                }
            };
        }

        const allocation = await allocateCells(serviceCount);

        if (allocation.selectedCells.length < allocation.cellsRequired) {
            logger.warn('Cellular port allocation incomplete', {
                instance_id: instanceId,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_selected: allocation.selectedCells.length,
                rejected_cells: allocation.rejectedCells
            });

            return {
                status: 409,
                body: {
                    error: 'Insufficient bindable port cells available',
                    requested_service_count: serviceCount,
                    cells_required: allocation.cellsRequired,
                    cells_available: allocation.selectedCells.length,
                    cell_size: CELL_SIZE,
                    allocation_strategy: 'cellular_non_contiguous',
                    port_range: {
                        start: config.secondaryLeaseRangeStart,
                        end: config.secondaryLeaseRangeEnd
                    },
                    rejected_cells: allocation.rejectedCells,
                    policy: 'BUGHUB does not terminate unrelated processes automatically.',
                    workaround: 'Release inactive BUGHUB leases, resolve external conflicts through their owning service lifecycle procedure, or request fewer services.'
                }
            };
        }

        const blockId = crypto.randomUUID();
        const now = new Date().toISOString();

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
                    allocated_at
                )
                VALUES (?, ?, ?, ?, ?, ?, 'active', ?)
            `).run(
                blockId,
                instanceId,
                allocation.selectedCells[0].cell_start,
                allocation.selectedCells[allocation.selectedCells.length - 1].cell_end,
                serviceCount,
                allocationMode,
                now
            );

            const allocations = [];
            let serviceIndex = 0;

            for (const selectedCell of allocation.selectedCells) {
                for (
                    let port = selectedCell.cell_start;
                    port <= selectedCell.cell_end && serviceIndex < serviceCount;
                    port++
                ) {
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
                                block_id = ?
                            WHERE allocation_id = ?
                        `).run(
                            instanceId,
                            serviceName,
                            allocationMode,
                            now,
                            blockId,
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
                                block_id
                            )
                            VALUES (?, ?, ?, ?, 'tcp', ?, 'active', ?, ?)
                        `).run(
                            allocationId,
                            instanceId,
                            serviceName,
                            port,
                            allocationMode,
                            now,
                            blockId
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

            database.exec('COMMIT');

            logger.info('Cellular port lease allocated', {
                instance_id: instanceId,
                block_id: blockId,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_selected: allocation.selectedCells.length,
                allocation_strategy: 'cellular_non_contiguous'
            });

            return {
                status: 201,
                body: {
                    block_id: blockId,
                    instance_id: instanceId,
                    allocation_mode: allocationMode,
                    allocation_strategy: 'cellular_non_contiguous',
                    cell_size: CELL_SIZE,
                    service_count: serviceCount,
                    cells_required: allocation.cellsRequired,
                    cells: allocation.selectedCells,
                    allocations
                }
            };
        }
        catch (error) {
            database.exec('ROLLBACK');
            logger.error('Cellular port lease failed', {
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

    function releaseLease(blockId) {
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

            database.exec('COMMIT');

            logger.info('Cellular port lease released', {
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
                    allocation_strategy: 'cellular_non_contiguous',
                    message: 'BUGHUB lease records were released. The allocator does not terminate or close processes directly.',
                    note: 'If an unrelated process still holds a port, it must be stopped through its own controlled lifecycle procedure before that port can be leased again.'
                }
            };
        }
        catch (error) {
            database.exec('ROLLBACK');
            logger.error('Cellular port release failed', {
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

    return {
        listLeases,
        getLease,
        requestLease,
        verifyLease,
        releaseLease
    };
}

module.exports = {
    createPortAllocator
};
'@
Write-NewFile -Path (Join-Path $BugHubSrcRoot 'portAllocator.js') -Content $AllocatorJs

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


# ---------------------------------------------------------------------------
# OVERLAY portAllocator v2.2 drafts: downward six cells, zero-reserve,
# DBPA recording, leases through bugbase.db. Copied from
# ..\orchestrator\ when present; otherwise embedded older allocator
# remains - STUB fallback for standalone use, flagged in the warning.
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
    $allocatorText = $allocatorText -replace 'const ORCHESTRATOR_BASE_PORT = \d+;', "const ORCHESTRATOR_BASE_PORT = $allocatorBase; // derived: 5000 + Bugworld year ending"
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
    Write-Warn 'portAllocator v2.2 drafts not found beside this script; embedded older allocator kept (STUB for standalone use).'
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
Write-Section "Step 4 of 6 - Installing the control service's extra pieces"
$env:BUGHUB_ROOT = $BugHubRoot
Push-Location $BugHubSrcRoot
try {
    & npm install
    if ($LASTEXITCODE -ne 0) { Write-Fatal "The control service's extra pieces could not be installed. Please check that this computer is connected to the internet, then run the installer again. If it fails a second time, stop and ask for help." }
} finally {
    Pop-Location
}
Write-Ok 'Extra pieces installed (none were needed, so this was quick).'

Write-Section 'Test-running the control service without starting it'
Push-Location $BugHubSrcRoot
try {
    & node main.js --dry-run
    if ($LASTEXITCODE -ne 0) { Write-Fatal 'The control service would not start in its test run. The details are in the lines just above. Please stop and ask for help - do not try to start it by hand.' }
} finally {
    Pop-Location
}
Write-Ok 'The test run passed - the control service starts cleanly.'

Write-Section 'Starting the control service'
# RUN 3 fix (2026-12-09): Start-Process refuses to send normal output
# and errors to the SAME file ("RedirectStandardOutput and
# RedirectStandardError are same"), so errors go to their own file.
# The bash installer sends both to one file (>> log 2>&1); PowerShell
# will not allow that.
$OrchestratorProcess = Start-Process -FilePath 'node' -ArgumentList 'main.js' -WorkingDirectory $BugHubSrcRoot -RedirectStandardOutput $OrchestratorLog -RedirectStandardError $OrchestratorErrorLog -WindowStyle Hidden -PassThru
[System.IO.File]::WriteAllText($OrchestratorPidFile, "$($OrchestratorProcess.Id)", (New-Object System.Text.UTF8Encoding($false)))
Write-Ok "The control service is running (its process number is in $OrchestratorPidFile; its log is at $OrchestratorLog, errors at $OrchestratorErrorLog)"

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
# Deterministic PTS for BOTH unelevated nodes (Grade 0, Dbug 2026-12-19):
# dbug\<type>\<base_name>\<ENV>\<char-dirs>\<derived_pair>\mcp\server.py
# UBI from GUID_BA, UCI from GUID_CA. OCCR/ZTTD as in the .sh.
function Build-PtsPath {
    param([string]$BaseName, [string]$NodeType)
    if ($BaseName.Length % 2 -eq 1) { $codeName = $BaseName + '-' } else { $codeName = $BaseName }
    $path = $DbugRoot
    $path = Join-Path $path $NodeType
    $path = Join-Path $path $BaseName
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
& node $RecordPtsScriptPath $RecordPtsConfigPath
if ($LASTEXITCODE -ne 0) { Write-Fatal 'Your UBI server''s path could not be recorded. Please look at the lines just above this message, then run the installer again.' }
$RecordPtsUciConfigPath = Join-Path $BugHubRuntimeRoot 'record-pts-uci.json'
$RecordPtsUciJson = @"
{
  "databasePath": "$BugHubDbPathJson",
  "instanceId": "$InstanceId",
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
& node $RecordPtsScriptPath $RecordPtsUciConfigPath
if ($LASTEXITCODE -ne 0) { Write-Fatal 'Your UCI server''s path could not be recorded. Please look at the lines just above this message, then run the installer again.' }
Record-Grade0 -Node 'UBI' -Grade '0' -Evidence 'registered: unelevated node row created in client bugbase (Grade 0)'
Record-Grade0 -Node 'UCI' -Grade '0' -Evidence 'registered: unelevated node row created in client bugbase (Grade 0)'
Write-Ok "Grade 0 registered: UNELEVATED_UBI and UNELEVATED_UCI rows in client bugbase $ClientDbPath"
Write-Info 'Next: writing your servers'' files (Grade 0.1 materialised), then activation (Grade 0.2) if Python is available.'

# ---------------------------------------------------------------------------
# STEP 6 - WRITE server.py, START IT ON 5005, VERIFY (bash: R-07 step 6)
#   server.py is the real protocol server (OPEN-01, settled 2026-12-07
#   from the dsa_1 file): raw TCP, one JSON message per connection with
#   a 4-byte big-endian length prefix, replies framed the same way. It
#   binds 127.0.0.1:5005 first, falling back to 2020, then 2010, then
#   2000 (v2 working draft, PENDING LOCK, 2026-12-08); 2005 is the final
#   anchor, kept separate. It answers {"status": "ok", "port": <bound
#   port>}, or {"status": "ata_complete", "port": <bound port>} for
#   FORCE_ATA_CLI. This is NOT standard MCP JSON-RPC. No other actions
#   are invented. The file below is reused VERBATIM from the bash
#   installer.
# ---------------------------------------------------------------------------
Write-Section "Step 6 of 6 - Writing your server's file"
$ServerPyPath = $PtsPath
$ServerPy = @'
#!/usr/bin/env python3
"""UNELEVATED_UBI server.

Adapted from the real server.py at
C:\\dbug\\team\\8nrFLQ2s1Yp\\0\\000000\\dsa_1\\mcp\\server.py
(the dsa_1 node server, uploaded by Douglas 2026-12-07).

PROTOCOL (in plain words): this is NOT standard MCP JSON-RPC. It is a
plain TCP server. Each message is a JSON object with a 4-byte big-endian
length in front of it, and each reply is sent back the same way (a
4-byte length, then JSON). One connection carries one message; the
server answers and closes the connection.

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
tcp://127.0.0.1:<port>; this raw-TCP server has no HTTP health
endpoint and none is invented.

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
import json
import os
import signal
import socket
import sqlite3
import threading
import uuid
from datetime import datetime, timezone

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
# dbug/workspace/config/bugworld-runtime.json. Its own role (UBI vs
# UCI) comes from its own memory-wall segment <type>/<base>/<ENV>:
# base == GUID_BA -> UBI, base == GUID_CA -> UCI. Transplanted into
# another Bugworld, it binds that Bugworld's port for its node.
def _psp_read_json(path):
    try:
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    except Exception:
        return None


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
    runtime = _psp_read_json(os.path.join(
        workspace, "config", "bugworld-runtime.json")) or {}
    ba = env = ca = None
    sessions = os.path.join(workspace, "sessions")
    if os.path.isdir(sessions):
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
    # Own memory-wall segment: .../dbug/<type>/<base>/<ENV>/.../mcp/
    parts = here.split(os.sep)
    own_base = own_type = own_env = None
    if "dbug" in parts:
        i = len(parts) - 1 - parts[::-1].index("dbug")
        if len(parts) > i + 3:
            own_type, own_base, own_env = parts[i + 1], parts[i + 2], parts[i + 3]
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
                     "tcp://%s:%d" % (LISTEN_HOST, self.port),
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
    server, port = bind_first_available()
    if server is None:
        print("UNELEVATED_%s could not bind any bootstrap port %s" % (NODE_ROLE, BOOTSTRAP_PORTS), flush=True)
        raise SystemExit(1)
    server.listen(5)
    server.settimeout(0.5)
    recorder = ActivationRecorder(port)
    recorder.activate()
    stopping = threading.Event()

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
                try:
                    length = int.from_bytes(data[:4], "big")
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
if ($Script:PythonForActivation) {
    & $Script:PythonCmd -m py_compile $ServerPyPath
    if ($LASTEXITCODE -ne 0) { Write-Fatal "Your server's file could not be checked ($ServerPyPath). This is a fault in the installer itself, not in anything you did. Please stop and tell us - do not edit the file by hand." }
} else {
    Write-Warn 'Python unavailable for activation (simulated): UBI server.py materialised but not syntax-checked or started; node stays Grade 0.1.'
}
Write-Ok "Unelevated UBI server.py materialised: $ServerPyPath"

# Unelevated UCI PTS materialisation (Grade 0, Dbug 2026-12-19): adapted
# from UBI server.py identity/port, written at deterministic UCI PTS.
$UciPort = [int]$Script:UbiPort - 1
$UciServerPyPath = $UciPtsPath
# PSP: byte-identical copy; role/port/identity derived at runtime
# from its own memory-wall segment + cascade.
$uciServerPy = [System.IO.File]::ReadAllText($ServerPyPath)
Write-NewFile -Path $UciServerPyPath -Content $uciServerPy
if ($Script:PythonForActivation) {
    & $Script:PythonCmd -m py_compile $UciServerPyPath
    if ($LASTEXITCODE -ne 0) { Write-Fatal "The UCI server file could not be checked ($UciServerPyPath). This is a fault in the installer itself." }
} else {
    Write-Warn 'Python unavailable for activation (simulated): UCI server.py materialised but not syntax-checked or started; node stays Grade 0.1.'
}
Write-Ok "Unelevated UCI server.py materialised at its PTS: $UciServerPyPath (unelevated, ending 04, canonical 2004)"
Record-Grade0 -Node 'UBI' -Grade '0.1' -Evidence "materialised: server.py written at PTS $PtsPath (Grade 0.1)"
Record-Grade0 -Node 'UCI' -Grade '0.1' -Evidence "materialised: server.py written at PTS $UciPtsPath (Grade 0.1)"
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
} elseif (-not $Script:PythonForActivation) {
    Write-Section 'No Python for activation: unelevated UBI server NOT started'
    Write-Warn "UNELEVATED_UBI stays at Grade 0.1 (registered + materialised, not running). This is expected without Python and does not fail the install. Open tutorials.html (Grade 0 / no Python) for copy-paste steps; the dashboard shows the server not running with its grade."
    Record-Grade0 -Node 'UBI' -Grade '0.1' -Evidence 'materialised, not activated: Python unavailable/simulated for activation, server not running (Grade 0.1)'
} else {
Write-Section 'Starting your server'
$UbiLog = Join-Path $BugworldLogsRoot 'ubi-server.log'
# RUN 3 fix (2026-12-09): same Start-Process rule as the control
# service above - errors go to their own file, not the same one as
# normal output.
$UbiErrorLog = Join-Path $BugworldLogsRoot 'ubi-server-error.log'
$UbiProcess = Start-Process -FilePath $Script:PythonCmd -ArgumentList '-u', $ServerPyPath -RedirectStandardOutput $UbiLog -RedirectStandardError $UbiErrorLog -WindowStyle Hidden -PassThru
[System.IO.File]::WriteAllText($UbiPidFile, "$($UbiProcess.Id)", (New-Object System.Text.UTF8Encoding($false)))
Write-Ok "Your server is running (its process number is in $UbiPidFile; its log is at $UbiLog, errors at $UbiErrorLog)"

Write-Section 'Checking your server answers and the control service answers'
$UbiProbePath = Join-Path ([System.IO.Path]::GetTempPath()) "ubi-probe-$TimestampFile.py"
$UbiProbe = @'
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
'@
[System.IO.File]::WriteAllText($UbiProbePath, $UbiProbe, (New-Object System.Text.UTF8Encoding($false)))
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
for ($attempt = 1; $attempt -le 30; $attempt++) {
    & $Script:PythonCmd $UbiProbePath $UbiBoundPort 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $UbiStarted = $true
        break
    }
    Start-Sleep -Seconds 1
}
Remove-Item -LiteralPath $UbiProbePath -Force -ErrorAction SilentlyContinue
if (-not $UbiStarted) {
    Write-Fatal "Your server started but did not answer within 30 seconds. Its logs are at $UbiLog and $UbiErrorLog - please look at the last lines of those files. If you cannot see the problem, stop and ask for help."
}
Write-Ok "Your server answers on port $UbiBoundPort"
try {
    $null = Invoke-RestMethod -Uri "http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health" -UseBasicParsing -Method Get -TimeoutSec 5 -ErrorAction Stop
} catch {
    Write-Fatal "Your server is running, but the control service cannot be reached. The control service may have stopped. Please check its logs at $OrchestratorLog and $OrchestratorErrorLog, then run the installer again. If it fails again, stop and ask for help."
}
Write-Ok "The control service answers at $($Script:OrchestratorPort)"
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
    $UciDir = Join-Path $BugHubRoot 'runtime\uci'
    New-Item -ItemType Directory -Force -Path $UciDir | Out-Null
    $UciServerPath = Join-Path $UciDir 'uci-server.js'
    $UciPidFile = Join-Path $BugHubRoot 'runtime\uci-server.pid'
    $uciJs = @"
const http=require('http');
const port=$UciPort, boss=$($Script:OrchestratorPort);
function beat(event){const body=JSON.stringify({server_key:'UCI:'+port,service:'activate-uci-node',node:'UCI',elevation:'unelevated',port:port,canonical_port:2004,port_ending:4,process_id:process.pid,status:'online',health:'ok',event:event,started_at:new Date().toISOString()});
 const req=http.request({host:'127.0.0.1',port:boss,path:'/bughub/v1/mcp-servers/heartbeat',method:'POST',headers:{'Content-Type':'application/json','Content-Length':Buffer.byteLength(body)}},res=>res.resume());
 req.on('error',()=>{});req.end(body);}
const server=http.createServer((req,res)=>{
 res.setHeader('Access-Control-Allow-Origin','*');
 res.setHeader('Access-Control-Allow-Methods','GET,POST,OPTIONS');
 res.setHeader('Access-Control-Allow-Headers','Content-Type');
 if(req.method==='OPTIONS'){res.writeHead(204);return res.end();}
 if(req.url==='/health'){res.writeHead(200,{'Content-Type':'application/json'});
  return res.end(JSON.stringify({status:'ok',service:'activate-uci-node',node:'UCI',elevation:'unelevated',mode:'activate',phase:'pre-foundation',host:'127.0.0.1',port:port,canonical_port:2004,port_ending:4,port_ending_label:'04',pid:process.pid}));}
 if(req.url==='/mcp'&&req.method==='POST'){let d='';req.on('data',c=>d+=c);req.on('end',()=>{
  let id=null;try{id=JSON.parse(d).id}catch(e){}
  res.writeHead(200,{'Content-Type':'application/json'});
  res.end(JSON.stringify({jsonrpc:'2.0',id:id,result:{status:'ok',node:'UCI',elevation:'unelevated'}}));});return;}
 res.writeHead(404,{'Content-Type':'application/json'});res.end('{"status":"not_found"}');});
server.listen(port,'127.0.0.1',()=>{beat('register');setInterval(()=>beat('heartbeat'),15000);});
"@
    [System.IO.File]::WriteAllText($UciServerPath, $uciJs, (New-Object System.Text.UTF8Encoding($false)))
    Write-Ok "Legacy UCI Node stub materialised (fallback only, not the PTS server): $UciServerPath"
    Write-Info "Unelevated UCI PTS server.py (Grade 0.1 materialised): $UciPtsPath"
    if ($QuietTenancy) {
        Write-Section 'Quiet tenancy: UCI server NOT started, no port bound; node stays Grade 0.1 materialised'
        Record-Grade0 -Node 'UCI' -Grade '0.1' -Evidence 'materialised, not activated: quiet tenancy, server not started (Grade 0.1)'
    } elseif (-not $Script:PythonForActivation) {
        Write-Section 'No Python for activation: unelevated UCI server NOT started'
        Write-Warn "UNELEVATED_UCI stays at Grade 0.1 (registered + materialised, not running). This is expected without Python and does not fail the install. Open tutorials.html (Grade 0 / no Python) for copy-paste steps; the dashboard shows the server not running with its grade."
        Record-Grade0 -Node 'UCI' -Grade '0.1' -Evidence 'materialised, not activated: Python unavailable/simulated for activation, server not running (Grade 0.1)'
    } else {
        $UciLog = Join-Path $ClientLogsRoot 'uci-server.log'
        $UciErrorLog = Join-Path $ClientLogsRoot 'uci-server-error.log'
        $uciProc = Start-Process -FilePath $Script:PythonCmd -ArgumentList '-u', $UciPtsPath -RedirectStandardOutput $UciLog -RedirectStandardError $UciErrorLog -PassThru -WindowStyle Hidden
        Set-Content -LiteralPath $UciPidFile -Value $uciProc.Id
        for ($attempt = 1; $attempt -le 30; $attempt++) {
            try {
                $null = Invoke-RestMethod -Uri "http://127.0.0.1:$UciPort/health" -UseBasicParsing -Method Get -TimeoutSec 2 -ErrorAction Stop
                $UciStarted = $true
                break
            } catch { Start-Sleep -Seconds 1 }
        }
        if (-not $UciStarted) { Write-Fatal "The unelevated UCI server did not answer on port $UciPort within 30 seconds (node remains Grade 0.1). Its logs are at $UciLog and $UciErrorLog." }
        Write-Ok "Unelevated UCI activated on 127.0.0.1:$UciPort (pid $($uciProc.Id)); boss heartbeat 15s to Orchestrator $($Script:OrchestratorPort)"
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
    $uciStatus = if ($UciStarted) { 'activated/running' } elseif ($QuietTenancy) { 'not_started_quiet_tenancy' } else { 'not_running_grade_0.1_no_python' }
    $ubiStatus = if ($UbiStarted) { 'activated/running' } elseif ($QuietTenancy) { 'not_started_quiet_tenancy' } else { 'not_running_grade_0.1_no_python' }
    $ubiManifestPort = if ($UbiBoundPort) { [int]$UbiBoundPort } else { [int]$Script:UbiPort }
    $runningServers = @(
        [ordered]@{ name='bughub-orchestrator'; instance=$manifestProject; project=$manifestProject; pair_index=$PairIndex; role=$Script:HierarchyRole; node='ORCHESTRATOR'; elevation='unelevated'; port=[int]$Script:OrchestratorPort; status=$orchStatus; graded=$false; timestamp=$manifestNow; checked_at=$manifestNow; health_url="http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health" },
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

if ($QuietTenancy) {
    Write-Journal -Status 'completed' -BugHubCreated $BugHubCreated -OrchestratorStarted $false -UbiPts $true -UbiServer $false
} else {
    Write-Journal -Status 'completed' -BugHubCreated $BugHubCreated -OrchestratorStarted $true -UbiPts $true -UbiServer $true
}
Write-Ok "Safety journal finished: $JournalPath"

if ($QuietTenancy) {
    Write-Section 'DONE - YOUR QUIET TENANCY IS READY'
    Write-Ok 'What you have now: a separate quiet tenancy with its own secret codes (locked away) and folders. No services were started and no ports were bound.'
} elseif (-not $Script:PythonForActivation) {
    Write-Section 'DONE - YOUR TENANCY IS READY (Grade 0.1: servers materialised, not running)'
    Write-Ok "Install succeeded without Python for activation: unelevated UBI and UCI are Grade 0.1 and NOT running; Orchestrator service (not graded) on port $($Script:OrchestratorPort). Open index.html/dashboard.html and tutorials.html for next steps."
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
    Write-IndexPage -IndexPath $indexPath -Instances @([ordered]@{ name=(Split-Path -Leaf $indexDir); role=$Script:HierarchyRole; pair_index=1; orchestrator_port=$Script:OrchestratorPort; ubi_port=$(if ($UbiBoundPort) { [int]$UbiBoundPort } else { [int]$Script:UbiPort }); uci_port=$UciPort; dashboard_href='dashboard.html' })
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
    Write-Ok "Control service (not graded): http://127.0.0.1:$($Script:OrchestratorPort)/bughub/v1/health (its process number is in $OrchestratorPidFile)"
    Write-Ok "Unelevated UBI: Grade $UbiGrade, server.py at $PtsPath (port $($Script:UbiPort))"
    Write-Ok "Unelevated UCI: Grade $UciGrade, server.py at $UciPtsPath (port $UciPort)"
    Write-Ok "Client bugbase (Grade 0 rows): $ClientDbPath"
}
Write-Ok "Master vault (your secret codes, locked): $MasterVaultPath"
Write-Ok "Your profile: $ClientProfilePath"
Write-Ok "Checklist: $IpoValidatorCaPath"
Write-Ok "Control service database: $BugHubDbPath"
Write-Ok "Tenancy database: $SessionDbPath"
Write-Ok 'Peer mode: off'
if (-not $QuietTenancy) {
    Write-Host ''
    Write-Host 'To stop the two programs when you are done:'
    Write-Host "  Stop-Process -Id (Get-Content $UbiPidFile)   (stops your server)"
    Write-Host "  Stop-Process -Id (Get-Content $OrchestratorPidFile)   (stops the control service)"
}
Write-Host ''
Write-Host 'initialize_ipo_regime.ps1 (pre-foundation, UNTESTED on Windows until 2026-12-20 BUGBASE PC1). Bugs are free !!!'
