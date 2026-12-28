# delete_ipo_regime.v2.5-draft5.ps1 - Windows mirror of delete_ipo_regime.v2.5-draft5.sh
# RUN22.4 (v2.5-draft5, Love's journal-first ruling 2026-12-28): no
# Python. The whole-machine scan is bugworld-generator machine-scan
# delete and the heartbeat record is bugworld-generator
# heartbeat-delete <bugbase.db> <before|after> (journal/no-op success
# when the DB is absent on a journal-first install; a present legacy
# DB is journalled beside and reported plainly, never updated without
# SQLite). The generator arrives wrapper-embedded like the handler/
# orchestrator: BUGWORLD_PREBUILT_GENERATOR (extracted .bin) +
# BUGWORLD_PREBUILT_GENERATOR_SHA256, SHA-256 verified (.NET) at
# script start and copied to a temp .exe before it is run, plus
# BUGWORLD_GENERATOR_SOURCE for the compile-from-source fallback.
# An unverified binary is never run; without a verified generator
# the scan/heartbeat degrade flagged, exactly as no-Python did.
# v2.5-draft3 RUN22.2: handler.exe/orchestrator.exe may have been
# supplied prebuilt (verified, copied beside source) rather than
# compiled on this machine; stopping is unchanged - same pid files
# and owner/command-line proof (cmdline names this pair's dbug or
# .bughub tree), so prebuilt-started processes stop the same way.
# No behaviour widening. RUN21 proved v2.4-draft1 delete on
# BUGBASE-PC1 2026-12-28; RUN22.2 (v2.5-draft3) passed on BUGBASE-PC1 2026-12-28; this v2.5-draft5 build hardens the port purge and awaits its RUN22.4 test.
# v2.4 symmetry (Love ruling 2026-12-27, staged Go-bootstrap
# Orchestrator): the Orchestrator may be the JavaScript handler
# (node src\main.js) or the Go bootstrap (go\orchestrator.exe beside
# src\, source go\orchestrator.go, runtime\import-journal.js). It is
# stopped through runtime\orchestrator-owner.json PLUS the
# runtime\orchestrator.pid ownership proof: the owner file's
# bughub_root must match THIS .bughub and its pid must match the pid
# file (or be provably ours by command line) before that pid is
# stopped; a foreign owner pid is never stopped on its say-so. After
# the stop and the port proof, this pair's own
# runtime\orchestrator-journal.json and runtime\orchestrator-owner.json
# are removed explicitly; a foreign journal (root mismatch, missing
# root, or damaged - never mistaken for our own) is NEVER deleted: it
# is moved outside the pair tree to a sibling preserved file and
# reported, and a whole-project delete moves preserved files outside
# the project tree before removing it. v2.3 symmetry unchanged: IPO
# services are Go handlers stopped through ubi-server.pid /
# uci-server.pid, then removed with the whole dbug/.bughub trees.
# Deletion scope NOT widened beyond the preserved-file move.
# Douglas rulings 2026-12-18. Bugs are free !!!
# Stops Orchestrator, unelevated UBI and unelevated UCI (ending 04) for every
# instance, subsidiaries first, dominant last, then removes the project.
# Pre-foundation. RUN7-9 proven on BUGBASE-PC1 2026-12-20 for the old
# build; Windows delete proven in RUN21 (2026-12-28, v2.4-draft1).
#Requires -Version 5.1
# ==============================================================================
# delete_ipo_regime.v2.2-draft2.ps1 - DRAFT v2.2 (second draft),
# PRE-FOUNDATION, WINDOWS / PowerShell port of
# delete_ipo_regime.v2.2-draft2.sh (fork design, Dbug 2026-12-16).
# STATUS: DRAFT ONLY - NOT LOCKED, LOCAL ONLY. (Historical v2.2
# header; Windows proven RUN21 2026-12-28 for v2.4-draft1.)
# Windows testing waits until Sunday 2026-12-20 (BUGBASE-PC1/PC2).
# Does NOT replace delete_ipo_regime.ps1.
# REDRAFT (Dbug, 2026-12-16): whole-machine scan
# BEFORE delete for top / port-leasing authority (root pair outranks;
# else verified scenario-two outer, contents + exactly
# bugworld_project_1 marker; minimum two embedded instances; bounded,
# documented exclusions). Heartbeat consistency: report unelevated
# UBI activation/heartbeat before stopping, then record graceful
# stop or mark presumed_stopped in bugbase.db + log before removal.
#   -Project <folder>  delete a whole bugworld_project_0 tree (flat sibling projects inside)
#                      (all pairs, deepest first; one typed phrase
#                      DELETE BUGWORLD PROJECT). Renamed first folder OK.
#   -Root [-RootParent <folder>]  delete the root pair (default
#                      <system-drive>\dbug + <system-drive>\.bughub; ports read from config).
#   -DbugRoot/-BugHubRoot  delete one named pair (ports read from
#                      .bughub\config\bughub.json, so 5000-series and
#                      DBPA-bumped pairs are checked on their own ports).
# Exactly 1 typed phrase per run, plus a conditional root
# acknowledgement only when a second-pair pointer exists, and the
# legacy -DeleteSecondPair phrase. Idempotent on a clean slate.
# Safety (B01/B02 rewrite 2026-12-20): PID ownership via command line +
# process-tree stop; only 127.0.0.1 listeners block delete, with retry;
# a holder is force-stopped only when its command line names this pair's
# folders (provably ours, shell pid_is_ours parity); an unknown holder is
# identified by PID + name + command line + address and never killed.
# No explicit target = discovery scan + picker, never a silent root-pair
# assumption; removal and all ports are verified, leftovers named.
# HIERARCHY (Dbug 2026-12-16): a central hub manages port bindings.
# .bughub at the root (<system-drive>\.bughub) is the top / most senior dominant
# Orchestrator, the "number one boss"; otherwise the Orchestrator in
# bugworld_project_0 (or the renamed top folder) is dominant, flat sibling
# pairs are subsidiaries deferring directly to the top folder, and the dominant
# leases and releases ports (through bugbase.db). A renamed top
# folder is recognised by looking UP (root .bughub / ancestor pair)
# and DOWN (bugworld_project_1..9 flat inside), not by name. This
# draft therefore deletes deepest pair first (subsidiaries before
# the dominant) and warns when the dominant itself is being deleted
# while subsidiaries or a root pair remain. It does NOT notify a
# surviving dominant or release leases in its bugbase.db - that
# protocol is OPEN. Seniority declared in config at install is a
# Muse proposal, NOT confirmed (see initialize draft header).
# Canonical services (2000/2010/2020 emergency; 2001 tiangan-core
# ... 2018 bank-account-manager, 2019 second-foundation, 2021 dsa_1
# (candidate names, RUN22.2; thea-blueprint not theia, dsa_2/dsa_3,
# elevated-uci/-ubi at 2022-2025),
# 2026 Orchestrator; mirrors 5000-5040...5900-5940) are declared in
# each pair's config; this draft only checks the pair's own
# Orchestrator/UBI ports from that config, as before.
# ==============================================================================
<#
.SYNOPSIS
    BUGWORLD 2026 - Delete everything the IPO installer created (Windows).

.DESCRIPTION
    Deterministically deletes exactly two folders and everything inside them -
    the two folders you name (usually <system-drive>\dbug and <system-drive>\.bughub):
      <tenancy>    (the tenancy: folders, secret codes, sessions)
      <control>    (the control folder: settings, database, service files)

    Pass them as -DbugRoot / -BugHubRoot. If you do not pass them, the
    root pair <system-drive>\dbug + <system-drive>\.bughub is used. If you pass another pair, the
    root pair is left completely untouched: the guards below check the
    folders YOU named, and this script deletes only those two folders -
    it is physically incapable of deleting the root pair when another
    pair was named, because it never names the root pair at all.

    It also stops the two services the installer may have started, using the
    process numbers the installer itself records:
      <control>\runtime\orchestrator.pid  (the control service, port 2026)
      <control>\runtime\ubi-server.pid    (your server, port 5005)

    It deletes the WHOLE project tree, INCLUDING dbug\workspace inside
    it (your notes and sessions in there go too - copy anything you want
    to keep out first). Files OUTSIDE the project folder - the installer
    itself, run logs kept elsewhere - are untouched. It makes no backups.

    To go ahead you must type exactly: DELETE IPO REGIME
    Anything else stops the script safely and deletes nothing.

    SAFETY (from admin-p's review of the bash delete script):
    - A recorded process number is only stopped after checking it really is
      our service (its command line must name our own files). A reused
      number belonging to another program is never stopped.
    - If a port is still busy after our services stop, this script does NOT
      stop whatever is holding it. It stops and tells you which process
      holds the port, so you can look before deleting anything. (The bash
      script force-stops the holder; this one does not.)
    - Expected refusals print one clean STOPPED line and exit 1 (no
      stack trace); run this as a file, not pasted line by line.

    WHERE TO KEEP THIS FILE: keep it OUTSIDE the two folders it deletes,
    for example on the Desktop next to the installer. If it lived inside
    the tenancy folder it deletes, deleting that folder would delete the
    script itself mid-run.

    INSTALL LOCATION (Douglas, 2026-12-10): the folders to delete are the
    ones named by -DbugRoot / -BugHubRoot (default the root pair). The
    guards below validate the NAMED folders - they must be a sibling
    pair named dbug and .bughub, in one folder, never a drive root,
    never under Windows, Program Files, your profile or Desktop, and
    never inside the root pair unless they ARE the root pair.
#>

[CmdletBinding()]
param(
    [string]$Project = '',
    [switch]$Root,
    [string]$RootParent = "$env:SystemDrive\",
    [switch]$Confirmed,
    [string]$DbugRoot = "$env:SystemDrive\dbug",
    [string]$BugHubRoot = "$env:SystemDrive\.bughub",
    [string]$SecondPairParent = '',
    [switch]$DeleteSecondPair,
    [switch]$SecondPairOnly,
    [switch]$QuietPair,
    [switch]$AllowOutsideHome,
    [switch]$MachineScan,
    [string[]]$ScanRoot = @(),
    [switch]$Help
)
$Script:BoundParameters = $PSBoundParameters

$ErrorActionPreference = 'Stop'
# RUN22.2 (v2.5-draft3): explicit module bootstrap. On BUGBASE-PC1
# (2026-12-28) the wrapper-launched powershell.exe -NoProfile host
# could not resolve Get-FileHash (module autoload failure), which is
# why RUN22/RUN22.1 prebuilts were refused; initialize now hashes via
# .NET. This delete script hashes nothing, but it does use
# ConvertTo/From-Json, Invoke-RestMethod (Utility),
# Get-NetTCPConnection (NetTCPIP) and Get-CimInstance (CimCmdlets),
# so import those modules explicitly (name, then $PSHOME path)
# instead of trusting autoload. Failure is non-fatal: existing
# guards (SilentlyContinue probes) still apply.
foreach ($bugworldModule in @('Microsoft.PowerShell.Utility', 'Microsoft.PowerShell.Management', 'NetTCPIP', 'CimCmdlets')) {
    try { Import-Module -Name $bugworldModule -ErrorAction Stop -DisableNameChecking; continue } catch { }
    try {
        $bugworldManifest = Join-Path $PSHOME (Join-Path 'Modules' (Join-Path $bugworldModule "$bugworldModule.psd1"))
        if (Test-Path -LiteralPath $bugworldManifest -PathType Leaf) {
            Import-Module -Name $bugworldManifest -ErrorAction Stop -DisableNameChecking
        }
    } catch { }
}

# ============================================================================
# RUN22.4 bugworld-generator verification (.NET SHA-256 only, no
# cmdlet hashing - same module-autoload root cause as initialize).
# ============================================================================
function Get-Sha256Hex {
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
$Script:GeneratorWarned = $false
function Test-PrebuiltGenerator {
    # $true only if env path+hash present and SHA-256 matches.
    # Silent when none supplied; warns once with the specific reason.
    $path = "$env:BUGWORLD_PREBUILT_GENERATOR".Trim()
    $want = "$env:BUGWORLD_PREBUILT_GENERATOR_SHA256".Trim().ToLowerInvariant() -replace '\s', ''
    if ([string]::IsNullOrWhiteSpace($path) -and [string]::IsNullOrWhiteSpace($want)) { return $false }
    $reason = $null
    if ([string]::IsNullOrWhiteSpace($path)) {
        $reason = 'no path supplied (BUGWORLD_PREBUILT_GENERATOR empty)'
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
    if (-not $Script:GeneratorWarned) {
        $Script:GeneratorWarned = $true
        [Console]::WriteLine("WARN Prebuilt bugworld-generator supplied by the wrapper could NOT be verified: $reason (path '$path'). It will NOT be used or run.")
    }
    return $false
}
$Script:GeneratorExe = ''
$Script:GeneratorResolved = $false
function Resolve-GeneratorExecutable {
    # Verified prebuilt .bin copied to a temp .exe (hash re-checked
    # in place; Windows runs .exe, not .bin), else compile
    # BUGWORLD_GENERATOR_SOURCE with Go when both are present, else
    # unavailable (callers degrade flagged). Never run unverified.
    if ($Script:GeneratorResolved) { return $Script:GeneratorExe }
    $Script:GeneratorResolved = $true
    $tempExe = Join-Path ([System.IO.Path]::GetTempPath()) "bugworld-generator-$PID.exe"
    if (Test-PrebuiltGenerator) {
        try {
            Copy-Item -LiteralPath "$env:BUGWORLD_PREBUILT_GENERATOR".Trim() -Destination $tempExe -Force -ErrorAction Stop
            $want = "$env:BUGWORLD_PREBUILT_GENERATOR_SHA256".Trim().ToLowerInvariant() -replace '\s', ''
            if ((Get-Sha256Hex -Path $tempExe) -eq $want) {
                $Script:GeneratorExe = $tempExe
                return $Script:GeneratorExe
            }
            [Console]::WriteLine('WARN Verified bugworld-generator copy failed its SHA-256 check after copying; it will NOT be used.')
        } catch {
            [Console]::WriteLine("WARN Verified bugworld-generator could not be copied to $tempExe ($($_.Exception.Message)).")
        }
    }
    $goCmd = $env:BUGWORLD_GO_BIN
    if ([string]::IsNullOrWhiteSpace($goCmd)) {
        $goFound = Get-Command 'go' -ErrorAction SilentlyContinue
        if ($goFound) { $goCmd = $goFound.Source }
    }
    $sourcePath = "$env:BUGWORLD_GENERATOR_SOURCE".Trim()
    if ($goCmd -and -not [string]::IsNullOrWhiteSpace($sourcePath) -and (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
        $savedProxy = $env:GOPROXY; $env:GOPROXY = 'off'
        try {
            & $goCmd build -trimpath -o $tempExe $sourcePath | Out-Host
            if (($LASTEXITCODE -eq 0) -and (Test-Path -LiteralPath $tempExe)) {
                $Script:GeneratorExe = $tempExe
                return $Script:GeneratorExe
            }
        } catch { } finally { $env:GOPROXY = $savedProxy }
    }
    return ''
}
# Verify at script start, before scan/questions/deletion, so a file
# removed or quarantined after extraction is caught and named at once.
if (-not [string]::IsNullOrWhiteSpace("$env:BUGWORLD_PREBUILT_GENERATOR") -or -not [string]::IsNullOrWhiteSpace("$env:BUGWORLD_PREBUILT_GENERATOR_SHA256")) {
    if (Test-PrebuiltGenerator) {
        [Console]::WriteLine("OK Prebuilt bugworld-generator supplied by the wrapper verified at start (SHA-256 checked): $env:BUGWORLD_PREBUILT_GENERATOR")
    }
}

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
    # B01 (RUN7): an expected refusal is a clean STOPPED line + exit 1,
    # never a raw throw stack trace. The installer wrapper provides
    # Enter-to-close. Child runs report exit 1 to their parent.
    Write-Host "STOPPED: $Message" -ForegroundColor Red
    exit 1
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

function Test-EmptyBugworldWrapper {
    # RUN16 PREP #2 (2026-12-21): provably-empty leftover wrapper -
    # a bugworld_project_0..9 folder whose entire contents are only
    # empty bugworld_project_N subfolders (or nothing at all). Any
    # file, reparse point (symlink/junction) or other-named folder
    # anywhere inside disqualifies it; errors fail closed. A folder
    # merely named bugworld_project_0 holding user files is therefore
    # never removed by the empty-wrapper path.
    param([string]$Path, [int]$Depth = 0)
    if ($Depth -gt 12) { return $false }
    if ((Split-Path -Leaf $Path) -notmatch '^bugworld_project_[0-9]$') { return $false }
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($null -eq $item -or -not $item.PSIsContainer) { return $false }
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { return $false }
    try {
        $children = @(Get-ChildItem -LiteralPath $Path -Force -ErrorAction Stop)
    } catch {
        return $false
    }
    foreach ($child in $children) {
        if (-not $child.PSIsContainer) { return $false }
        if ($child.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { return $false }
        if ($child.Name -notmatch '^bugworld_project_[0-9]$') { return $false }
        if (-not (Test-EmptyBugworldWrapper -Path $child.FullName -Depth ($Depth + 1))) { return $false }
    }
    return $true
}

# ============================================================================
# Safety: validate the two NAMED folders, and nothing else.
# This guards against a typo ever deleting the wrong folder - and it is
# what makes an alternative-location delete safe: the root pair is only
# deleted when it was actually named (the default), never by accident.
# ============================================================================
$Script:DefaultDbugRoot = "$env:SystemDrive\dbug"
$Script:DefaultBugHubRoot = "$env:SystemDrive\.bughub"

function Test-IsUnderOrEqual {
    param([string]$Path, [string]$Folder)
    $p = $Path.TrimEnd('\')
    $f = $Folder.TrimEnd('\')
    if ($p -ieq $f) { return $true }
    return $p -ilike "$f\*"
}

function Test-DeleteRoots {
    param([string]$Dbug, [string]$BugHub)
    if ([string]::IsNullOrWhiteSpace($Dbug) -or [string]::IsNullOrWhiteSpace($BugHub)) {
        Write-Fatal 'A folder path is empty, so nothing will be deleted.'
    }
    if (-not [System.IO.Path]::IsPathRooted($Dbug)) {
        Write-Fatal "The tenancy folder '$Dbug' is not a full path starting with a drive letter. Nothing will be deleted."
    }
    if (-not [System.IO.Path]::IsPathRooted($BugHub)) {
        Write-Fatal "The control folder '$BugHub' is not a full path starting with a drive letter. Nothing will be deleted."
    }
    if ((Split-Path -Leaf $Dbug) -ne 'dbug') {
        Write-Fatal "The tenancy folder must be named 'dbug' (you gave '$Dbug'). Nothing will be deleted."
    }
    if ((Split-Path -Leaf $BugHub) -ne '.bughub') {
        Write-Fatal "The control folder must be named '.bughub' (you gave '$BugHub'). Nothing will be deleted."
    }
    $parent = Split-Path -Parent $Dbug
    if ($parent -ne (Split-Path -Parent $BugHub)) {
        Write-Fatal 'The two folders must sit side by side in the same folder. Nothing will be deleted.'
    }
    # Never delete a drive root, Windows, Program Files, or your own folders.
    foreach ($guard in @($env:SystemRoot, $env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) {
        if (($null -ne $guard) -and ((Test-IsUnderOrEqual -Path $Dbug -Folder $guard) -or (Test-IsUnderOrEqual -Path $BugHub -Folder $guard))) {
            Write-Fatal "The folders to delete sit under '$guard'. Nothing will be deleted."
        }
    }
    # Never delete INSIDE the root pair unless the named folders ARE the root pair.
    if ((Test-IsUnderOrEqual -Path $Dbug -Folder $Script:DefaultDbugRoot) -and ($Dbug -ine $Script:DefaultDbugRoot)) {
        Write-Fatal "The tenancy folder '$Dbug' sits inside the root pair's folder $($Script:DefaultDbugRoot). Nothing will be deleted."
    }
    if ((Test-IsUnderOrEqual -Path $BugHub -Folder $Script:DefaultBugHubRoot) -and ($BugHub -ine $Script:DefaultBugHubRoot)) {
        Write-Fatal "The control folder '$BugHub' sits inside the root pair's folder $($Script:DefaultBugHubRoot). Nothing will be deleted."
    }
}

# Hierarchy look-up: the nearest .bughub above a pair (root pair
# <system-drive>\.bughub included), or '' if none. Look-inside is the flat
# bugworld_project_1 pair inside a top folder. Together they
# recognise a renamed top folder without trusting its name.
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

function Write-HierarchyNote {
    param([string]$PairParent, [string]$OwnBugHub)
    if ($OwnBugHub -ieq $Script:DefaultBugHubRoot) {
        Write-Host 'Hierarchy: this is the root .bughub - the top / most senior dominant Orchestrator (the number one boss).' -ForegroundColor Yellow
        Write-Host 'Subsidiaries defer to it and it leases/releases their ports; deleting it removes the central hub for any pairs that remain.' -ForegroundColor Yellow
        return
    }
    $above = Get-AncestorBugHub -PairParent $PairParent -OwnBugHub $OwnBugHub
    $below = Join-Path $PairParent 'bugworld_project_1\.bughub'
    if (-not [string]::IsNullOrWhiteSpace($above)) {
        Write-Host "Hierarchy: this pair is a subsidiary; it defers up to $above, and the dominant leases/releases ports."
        Write-Host 'This draft does not notify the surviving dominant or release leases in its bugbase.db (protocol OPEN).'
    } elseif (Test-Path -LiteralPath $below -PathType Container) {
        Write-Host 'Hierarchy: no pair above and bugworld_project_1..9 flat inside, so this top folder holds the dominant Orchestrator.' -ForegroundColor Yellow
        Write-Host 'Deleting it while subsidiaries remain removes their central hub; delete the whole project (deepest first) instead where possible.' -ForegroundColor Yellow
    } else {
        Write-Host 'Hierarchy: no pair above or below; this pair is its own dominant Orchestrator.'
    }
}

if ($Help) {
    Write-Host 'Usage: delete_ipo_regime.v2.5-draft5.ps1'
    Write-Host '       [-Project <bugworld_project_0 folder> |'
    Write-Host '        -Root [-RootParent <folder>] |'
    Write-Host '        -DbugRoot <path> -BugHubRoot <path>]'
    Write-Host ''
    Write-Host 'v2.5-draft5 RUN22.4 (v2.4-draft1 delete proven on Windows RUN21 2026-12-28). -Project deletes the'
    Write-Host 'whole flat project tree (one phrase: DELETE BUGWORLD PROJECT).'
    Write-Host '-Root deletes the root pair. Named roots delete one pair.'
    Write-Host 'Ports are read from the pair''s own config. One typed phrase per run.'
    Write-Host 'Bounded whole-machine scan runs before delete (-MachineScan reports only).'
    Write-Host 'An empty leftover bugworld_project_0..9 wrapper (only empty'
    Write-Host 'bugworld_project_N folders inside) is recognised and can be'
    Write-Host 'removed under DELETE BUGWORLD PROJECT; any file inside disqualifies it.'
    return
}

# ============================================================================
# WHOLE-MACHINE SCAN (Dbug, 2026-12-16; redraft stage 4; Windows
# run in RUN21 2026-12-28). Mirror of machine_scan in the .sh drafts:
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
$Script:ScanCandidates = @()
$Script:ScanIncomplete = @()
$Script:ScanEmptyWrappers = @()
$Script:ScanTruncated = $false
$Script:ScanError = ''
$Script:ScanShallowAuthentic = @()
$Script:ScanDone = $false
function Invoke-MachineScan {
    if ($Script:ScanDone) { return }
    if ($env:BUGWORLD_SCAN_DONE -eq '1') {
        Write-Info 'Machine scan: skipped in child run (parent scanned first).'
        return
    }
    Write-Section 'WHOLE-MACHINE SCAN - TOP OF HIERARCHY / PORT-LEASING AUTHORITY'
    # RUN22.4: bugworld-generator machine-scan delete (same env
    # contract - BUGWORLD_SCAN_ROOTS ';'-separated on Windows,
    # BUGWORLD_SCAN_MAX_SECONDS/ENTRIES/DEPTH, BUGWORLD_SYSTEM_ROOT,
    # BUGWORLD_HOME_ROOT, BUGWORLD_SCAN_SIMULATE_ERROR - and the same
    # SCAN_* output lines the embedded Python printed, so the parsing
    # and verdict below are unchanged). No Python.
    $generatorExe = Resolve-GeneratorExecutable
    if ([string]::IsNullOrWhiteSpace($generatorExe)) {
        Write-Warn 'Machine scan skipped: no verified bugworld-generator available to run it (flagged).'
        $Script:ScanTopKind = 'unscanned'
        return
    }
    & $generatorExe machine-scan delete | ForEach-Object {
        $line = $_
        Write-Host $line
        if ($line -like 'SCAN_TOP_KIND=*') { $Script:ScanTopKind = $line.Substring(14) }
        if ($line -like 'SCAN_TOP_PATH=*') { $Script:ScanTopPath = $line.Substring(14) }
        if ($line -like 'SCAN_CANDIDATE=*') { $Script:ScanCandidates += $line.Substring(15) }
        if ($line -like 'SCAN_INCOMPLETE_POSITION=*') { $Script:ScanIncomplete += $line.Substring(25) }
        if ($line -like 'SCAN_EMPTY_WRAPPER=*') { $Script:ScanEmptyWrappers += $line.Substring(19) }
        if ($line -like 'SCAN_STATS=*truncated=true*') { $Script:ScanTruncated = $true }
        if ($line -like 'SCAN_TRUNCATED=true*') { $Script:ScanTruncated = $true }
        if ($line -like 'SCAN_ERROR=*') { $e = $line.Substring(11); if ($e -ne 'none') { $Script:ScanError = $e } }
        if ($line -like 'SCAN_DEEP_ERROR=*') { $Script:ScanError = $line.Substring(16) }
        if ($line -match '^SCAN_POSITION=(\S+) (.+) authentic$') { $Script:ScanShallowAuthentic += "$($Matches[1]) $($Matches[2])" }
    }
    # RUN12/13: shallow authentic proof dominates a deep-scan crash
    # or truncation. Reconstruct candidates/top from position checks
    # even if the scan process died before SCAN_CANDIDATE lines.
    foreach ($entry in $Script:ScanShallowAuthentic) {
        $sp = $entry.IndexOf(' '); $k = $entry.Substring(0, $sp); $pth = $entry.Substring($sp + 1)
        if ($k -notin @('root_pair', 'home_root')) {
            $k = if (Test-Path -LiteralPath (Join-Path $pth 'bugworld_project_1') -PathType Container) { 'scenario_two_outer' } else { 'legacy_single_pair' }
        }
        if (-not ($Script:ScanCandidates | Where-Object { $_ -like "* $pth" })) { $Script:ScanCandidates += "$k $pth" }
    }
    if ([string]::IsNullOrWhiteSpace($Script:ScanTopKind)) {
        $rootEntry = $Script:ScanCandidates | Where-Object { $_ -like 'root_pair *' } | Select-Object -First 1
        $homeEntry = $Script:ScanCandidates | Where-Object { $_ -like 'home_root *' } | Select-Object -First 1
        if ($rootEntry) { $Script:ScanTopKind = 'root_pair'; $Script:ScanTopPath = $rootEntry.Substring(10) }
        elseif ($homeEntry) { $Script:ScanTopKind = 'home_root'; $Script:ScanTopPath = $homeEntry.Substring(10) }
        elseif ($Script:ScanError) { $Script:ScanTopKind = 'unknown_scan_error' }
        elseif ($Script:ScanTruncated) { $Script:ScanTopKind = 'unknown_truncated' }
        else { $Script:ScanTopKind = 'unknown_scan_error'; $Script:ScanError = 'scan produced no verdict' }
    }
    $Script:ScanDone = $true
    # Verdict is never blank and never contradicts shallow proof.
    if ($Script:ScanTopKind -in @('root_pair', 'home_root', 'scenario_two_outer', 'legacy_single_pair')) {
        Write-Info "Scan verdict: $($Script:ScanTopKind) at $($Script:ScanTopPath) is an authentic install found by the shallow position checks.$(if ($Script:ScanTruncated -or $Script:ScanError) { ' The deep scan did not finish, so other installs beyond it are UNKNOWN, but this install is proven and can be acted on.' })"
    } elseif ($Script:ScanTopKind -eq 'ambiguous_multiple') {
        Write-Warn 'Scan verdict: multiple scenario-two outers, no root pair - authority ambiguous.'
    } elseif ($Script:ScanTopKind -eq 'unknown_scan_error' -or ($Script:ScanError -and $Script:ScanTopKind -eq 'unknown_truncated')) {
        Write-Warn "Scan verdict: UNKNOWN - the deep scan stopped early ($($Script:ScanError)) and no shallow install was proven. This is not proof that no Bugworld install exists."
    } elseif ($Script:ScanTopKind -eq 'unknown_truncated') {
        Write-Warn 'Scan verdict: UNKNOWN beyond the scan bound (truncated) - this is not proof that no Bugworld top exists. Position-check results above stand on their own basis.'
    } elseif ($Script:ScanTopKind -eq 'none') {
        Write-Info 'Scan verdict: no existing top found (scan completed within its bound).'
    } else {
        Write-Warn "Scan verdict: UNKNOWN ($($Script:ScanTopKind)) - no dominance is claimed."
    }
}

function Write-ScanExtentNote {
    param([string]$Target)
    if ($env:BUGWORLD_SCAN_DONE -eq '1') {
        Write-Host "Delete extent: child run under the parent delete, which scanned first; only $Target will be touched by this run."
    } elseif ([string]::IsNullOrWhiteSpace($Script:ScanTopPath)) {
        Write-Host "Delete extent: no scanned top to compare with; only $Target will be touched."
    } elseif ($Target.TrimEnd('\') -ieq $Script:ScanTopPath.TrimEnd('\')) {
        Write-Host "Delete extent: $Target IS the scanned top / port-leasing authority. Deleting it removes that authority (no succession protocol yet - flagged)." -ForegroundColor Yellow
    } else {
        Write-Host "Delete extent: $Target is separate from / under the scanned top $($Script:ScanTopPath), which will NOT be touched (leases/manifest may be stale - flagged)."
    }
}

function Invoke-EmptyWrapperDelete {
    # RUN16 PREP #2: remove one provably-empty leftover wrapper, and
    # only that folder, after the usual typed confirmation. Emptiness
    # is re-verified immediately before removal, folders are removed
    # deepest-first without -Recurse, and removal is verified gone.
    param([string]$WrapperPath)
    Write-Section 'EMPTY LEFTOVER BUGWORLD WRAPPER'
    Write-Host "$WrapperPath is an empty leftover Bugworld wrapper."
    Write-Host 'It holds no dbug/.bughub pair, no servers and no files - only empty bugworld_project_N folders:'
    $subFolders = @(Get-ChildItem -LiteralPath $WrapperPath -Recurse -Force -ErrorAction SilentlyContinue |
        Sort-Object FullName)
    if ($subFolders.Count -eq 0) {
        Write-Host '  (completely empty)'
    } else {
        foreach ($sub in $subFolders) { Write-Host "  $($sub.FullName)" }
    }
    Write-Host 'It is not a top / port-leasing authority and holds no ports.'
    Write-Host 'Removing it deletes only those empty folders. Nothing outside it will be touched.'
    if ($ScanRoot.Count -gt 0) { $env:BUGWORLD_SCAN_ROOTS = ($ScanRoot -join ';') }
    Invoke-MachineScan
    Write-ScanExtentNote -Target $WrapperPath
    if ($MachineScan) {
        Write-Ok 'Machine scan complete. Nothing has been deleted.'
        return
    }
    if (-not $Confirmed) {
        Write-Host 'If you are sure, type exactly this and press Enter:'
        if (-not (Confirm-TypedPhrase -Phrase 'DELETE BUGWORLD PROJECT')) {
            Write-Host 'Those words did not match after 3 attempts, so nothing has been deleted.' -ForegroundColor Yellow
            return
        }
    }
    if (-not (Test-EmptyBugworldWrapper -Path $WrapperPath)) {
        Write-Fatal "$WrapperPath is no longer a provably empty leftover wrapper (something was added, or it cannot be read), so nothing has been deleted. Inspect it and remove it by hand only if you are sure."
    }
    try {
        $deepestFirst = @(Get-ChildItem -LiteralPath $WrapperPath -Recurse -Force -ErrorAction Stop |
            Sort-Object { $_.FullName.Length } -Descending)
        foreach ($folder in $deepestFirst) {
            Remove-Item -LiteralPath $folder.FullName -Force -ErrorAction Stop
        }
        Remove-Item -LiteralPath $WrapperPath -Force -ErrorAction Stop
    } catch {
        Write-Fatal "Removing the empty wrapper $WrapperPath failed ($($_.Exception.Message)). It has NOT been verified gone; inspect what remains and retry exactly: delete_ipo_regime.ps1 -Project $WrapperPath"
    }
    if (Test-Path -LiteralPath $WrapperPath) {
        Write-Fatal "Empty wrapper $WrapperPath is still there after removal, so it has NOT been verified gone. Inspect what remains before retrying."
    }
    Write-Ok "Done. Empty leftover wrapper $WrapperPath deleted and verified gone; no pair, server or file was inside it, and nothing outside it was touched."
}
# Heartbeat consistency (spec 11.1), mirror of the .sh delete draft.
# RUN22.4: bugworld-generator heartbeat-delete <bugbase.db>
# <before|after> - journal/no-op success when the DB is absent
# (journal-first installs, where bugbase.db is created only at the
# Python+Node toolchain handover); a present legacy DB cannot be
# updated without SQLite, so the record is journalled beside it and
# reported plainly. No Python, no sqlite here. Never secret vault
# contents. Degrades flagged without a verified generator, exactly
# as no-Python did; delete continues either way.
function Write-HeartbeatDeleteRecord {
    param([string]$PairParent, [string]$Phase)
    $generatorExe = Resolve-GeneratorExecutable
    if ([string]::IsNullOrWhiteSpace($generatorExe)) {
        Write-Warn "Heartbeat ($Phase): no verified bugworld-generator available, cannot record activation state (flagged; delete continues)."
        return
    }
    $dbPath = Join-Path $PairParent '.bughub\db\bugbase.db'
    & $generatorExe heartbeat-delete $dbPath $Phase | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) {
        Write-Warn "Heartbeat ($Phase) record failed (bugworld-generator heartbeat-delete exited $LASTEXITCODE; delete continues, flagged)."
    }
}

function Invoke-SelfChild {
    param([string[]]$ChildArgs)
    $hostExe = (Get-Process -Id $PID).Path
    if ([string]::IsNullOrWhiteSpace($hostExe)) { $hostExe = 'pwsh' }
    if ([string]::IsNullOrWhiteSpace($PSCommandPath)) {
        Write-Fatal 'This script must be run as a file (pwsh -File ...) so it can invoke itself per pair. Nothing will be deleted.'
    }
    $env:BUGWORLD_SCAN_DONE = '1'
    # RUN16 fix: pipe the child to Out-Host so its stdout cannot flow
    # into this function's output stream. Without it the caller got
    # an array of every output line plus the exit code, and a
    # successful child delete was misread as failure (exit 1, project
    # wrapper left behind). Return exactly one integer.
    & $hostExe -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath @ChildArgs | Out-Host
    $childExit = $LASTEXITCODE
    $env:BUGWORLD_SCAN_DONE = ''
    return $childExit
}


# ============================================================================
# B01/B02 helpers (RUN7 + post-RUN9 delete). Port holders are identified
# by PID + name + command line + local address; only loopback listeners
# block; a holder is force-stopped only when its command line names this
# pair's own folders (provably ours). Unknown holders are never killed.
# ============================================================================
function Test-AuthenticPair {
    param([string]$PairParent)
    $hub = Join-Path $PairParent '.bughub'
    $ten = Join-Path $PairParent 'dbug'
    if (-not (Test-Path -LiteralPath $hub -PathType Container)) { return $false }
    if (-not (Test-Path -LiteralPath $ten -PathType Container)) { return $false }
    $hubOk = $false
    # config\hierarchy.json is the OLD hierarchy location (legacy
    # fallback marker); new installs keep hierarchy.json behind the
    # Bugworld fork in sessions\<GUID_BA>\<ENV>\config (checked below).
    foreach ($marker in @('config\bughub.json', 'config.json', 'db\bugbase.db', 'src\main.js', 'config\hierarchy.json')) {
        if (Test-Path -LiteralPath (Join-Path $hub $marker)) { $hubOk = $true; break }
    }
    if (-not $hubOk) { return $false }
    if (Test-Path -LiteralPath (Join-Path $ten 'workspace') -PathType Container) { return $true }
    # New hierarchy location (Dbug ruling 2026-12-21): any
    # sessions\*\*\config\hierarchy.json under this pair.
    $sessionsDir = Join-Path $ten 'workspace\sessions'
    if (Test-Path -LiteralPath $sessionsDir -PathType Container) {
        $hierarchyMarker = @(Get-ChildItem -LiteralPath $sessionsDir -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            Get-ChildItem -LiteralPath $_.FullName -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                $candidate = Join-Path $_.FullName 'config\hierarchy.json'
                if (Test-Path -LiteralPath $candidate) { $candidate }
            }
        })
        if ($hierarchyMarker.Count -gt 0) { return $true }
    }
    foreach ($nodeType in @('agent', 'alias', 'id', 'openid', 'superid')) {
        if (Test-Path -LiteralPath (Join-Path $ten $nodeType) -PathType Container) { return $true }
    }
    return $false
}

# Option B (Dbug ruling 2026-12-21): the authoritative runtime config
# lives at dbug\workspace\sessions\<GUID_BA>\<ENV>\config\
# bugworld_runtime.json (JSON snake_case; bugworld-runtime.js mirror
# stays hyphenated); there is no dbug\workspace\config in new
# installs. Delete must still remove old installs (PC1 and live pairs
# made by older builds), so the legacy pre-rename
# bugworld-runtime.json name and the old workspace\config location
# are read-only fallbacks here. Selection among sessions:
# Orchestrator-port match against .bughub\config\bughub.json first,
# then newest (a repair writes a fresh session). Parity with
# Find-RuntimeConfigPath in initialize_ipo_regime.ps1 / the .sh pair.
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

function Get-PairPorts {
    param([string]$PairParent)
    $ports = @()
    $orchestratorPort = 0
    try {
        $pairConfig = Get-Content -LiteralPath (Join-Path $PairParent '.bughub\config\bughub.json') -Raw -ErrorAction Stop | ConvertFrom-Json
        $orchestratorPort = [int]$pairConfig.control.listen_port
        $ports += @($orchestratorPort, [int]$pairConfig.port_doctrine.unelevated_ubi_port)
    } catch { }
    try {
        $runtimePath = Find-RuntimeConfigPath -WorkspaceDir (Join-Path $PairParent 'dbug\workspace') -OrchestratorPort $orchestratorPort
        if ($runtimePath) {
            $runtimeConfig = Get-Content -LiteralPath $runtimePath -Raw -ErrorAction Stop | ConvertFrom-Json
            $ports += @([int]$runtimeConfig.ports.orchestrator, [int]$runtimeConfig.ports.unelevated_ubi, [int]$runtimeConfig.ports.unelevated_uci)
        }
    } catch { }
    return @($ports | Where-Object { $_ -gt 0 } | Select-Object -Unique)
}

function Get-ProcessInfo {
    param([int]$ProcessId)
    $name = ''
    $commandLine = ''
    try {
        $cim = Get-CimInstance Win32_Process -Filter "ProcessId = $ProcessId" -ErrorAction SilentlyContinue
        if ($null -ne $cim) { $name = "$($cim.Name)"; $commandLine = "$($cim.CommandLine)" }
    } catch { }
    if ([string]::IsNullOrWhiteSpace($name)) {
        $proc = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
        if ($null -ne $proc) { $name = $proc.ProcessName }
    }
    return [ordered]@{ pid = $ProcessId; name = $name; command_line = $commandLine }
}

function Test-CommandLineIsOurs {
    param([string]$CommandLine, [string[]]$PairFolders)
    if ([string]::IsNullOrWhiteSpace($CommandLine)) { return $false }
    foreach ($folder in $PairFolders) {
        if (-not [string]::IsNullOrWhiteSpace($folder) -and $CommandLine -like "*$folder*") { return $true }
    }
    return $false
}

function Stop-ProcessTree {
    param([int]$ProcessId, [string]$Label)
    # Snapshot descendants first (children die with/after the parent, so
    # the tree must be known before anything is stopped). B01: a child
    # holding the socket must not survive its recorded parent.
    $all = @()
    try { $all = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue) } catch { }
    $tree = @($ProcessId)
    $frontier = @($ProcessId)
    while ($frontier.Count -gt 0) {
        $next = @()
        foreach ($proc in $all) {
            if (($frontier -contains [int]$proc.ParentProcessId) -and ($tree -notcontains [int]$proc.ProcessId)) {
                $tree += [int]$proc.ProcessId
                $next += [int]$proc.ProcessId
            }
        }
        $frontier = $next
    }
    if ($tree.Count -gt 1) {
        Write-Info "Stopping $Label process tree: $($tree -join ', ') (children first)."
    }
    # Children first, recorded parent last.
    for ($i = $tree.Count - 1; $i -ge 0; $i--) {
        Stop-Process -Id $tree[$i] -ErrorAction SilentlyContinue
    }
    $waited = 0
    while ((Get-Process -Id $ProcessId -ErrorAction SilentlyContinue) -and ($waited -lt 10)) {
        Start-Sleep -Seconds 1
        $waited++
    }
    foreach ($treePid in $tree) {
        if (Get-Process -Id $treePid -ErrorAction SilentlyContinue) {
            Stop-Process -Id $treePid -Force -ErrorAction SilentlyContinue
        }
    }
    Start-Sleep -Seconds 1
}

function Get-PortHolders {
    param([int]$Port)
    $holders = @()
    $connections = @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
    foreach ($connection in $connections) {
        $info = Get-ProcessInfo -ProcessId ([int]$connection.OwningProcess)
        $holders += [ordered]@{
            port = $Port
            address = "$($connection.LocalAddress)"
            pid = [int]$connection.OwningProcess
            name = $info.name
            command_line = $info.command_line
            loopback = ("$($connection.LocalAddress)" -in @('127.0.0.1', '::1'))
        }
    }
    return $holders
}

function Write-PortHolderReport {
    param([array]$Holders)
    foreach ($holder in $Holders) {
        Write-Host "  Port $($holder.port) held on $($holder.address):$($holder.port) by process $($holder.pid) ($($holder.name))" -ForegroundColor Red
        Write-Host "    Command line: $($holder.command_line)"
        Write-Host "    Identify it yourself with: Get-NetTCPConnection -LocalPort $($holder.port) -State Listen"
    }
}

function Wait-PortsFree {
    param([int[]]$Ports, [string[]]$PairFolders, [string]$Phase)
    # Returns the list of loopback holders still blocking after retry.
    # Non-loopback listeners are reported as information, never blockers
    # (B01 bound-address filter). Provably-ours loopback holders are
    # tree-stopped; unknown holders are waited on, never killed.
    if ($Ports.Count -eq 0) { return @() }
    $reportedForeign = @{}
    $blocking = @()
    for ($attempt = 0; $attempt -le 10; $attempt++) {
        $blocking = @()
        foreach ($port in $Ports) {
            foreach ($holder in @(Get-PortHolders -Port $port)) {
                if (-not $holder.loopback) {
                    $key = "$port/$($holder.pid)/$($holder.address)"
                    if (-not $reportedForeign.ContainsKey($key)) {
                        $reportedForeign[$key] = $true
                        Write-Info "Port $port also has a non-loopback listener on $($holder.address):$port by process $($holder.pid) ($($holder.name)); our services bind 127.0.0.1, so this is information only and does not block delete."
                    }
                    continue
                }
                if (Test-CommandLineIsOurs -CommandLine $holder.command_line -PairFolders $PairFolders) {
                    Write-Warn "Port $port is held on $($holder.address):$port by process $($holder.pid) ($($holder.name)), whose command line names this pair's folders, so it is provably ours; stopping its process tree."
                    Write-Host "  Command line: $($holder.command_line)"
                    Stop-ProcessTree -ProcessId $holder.pid -Label "port $port holder"
                } else {
                    $blocking += $holder
                }
            }
        }
        if ($blocking.Count -eq 0) {
            # Re-check once: stopping an ours-holder above may have freed
            # the port inside this same pass.
            $stillBlocking = @()
            foreach ($port in $Ports) {
                foreach ($holder in @(Get-PortHolders -Port $port)) {
                    if ($holder.loopback) { $stillBlocking += $holder }
                }
            }
            if ($stillBlocking.Count -eq 0) { return @() }
            $blocking = @($stillBlocking | Where-Object { -not (Test-CommandLineIsOurs -CommandLine $_.command_line -PairFolders $PairFolders) })
            if ($blocking.Count -eq 0) { $blocking = $stillBlocking }
        }
        if ($attempt -lt 10) {
            Write-Info "Waiting for this pair's loopback ports to free ($Phase, retry $($attempt + 1) of 10)..."
            Start-Sleep -Seconds 1
        }
    }
    return $blocking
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

# ============================================================================
# B02 discovery (post-RUN9 delete left a nested project entirely behind):
# with no explicit target, delete must FIND candidate projects/pairs by
# scan - root pair, home pair, nested or renamed scenario-two projects -
# and never silently assume the root pair. One authentic candidate is
# selected and shown; several are listed for the user to pick; none is a
# loud nothing-found. An incomplete pair never shadows an authentic
# project, and is labelled incomplete if offered.
# ============================================================================
$Script:ExplicitTarget = $false
foreach ($targetParam in @('Project', 'Root', 'DbugRoot', 'BugHubRoot', 'SecondPairParent', 'DeleteSecondPair', 'SecondPairOnly')) {
    if ($Script:BoundParameters.ContainsKey($targetParam)) { $Script:ExplicitTarget = $true }
}
if (-not $Script:ExplicitTarget -and $env:BUGWORLD_SCAN_DONE -ne '1') {
    if ($ScanRoot.Count -gt 0) { $env:BUGWORLD_SCAN_ROOTS = ($ScanRoot -join ';') }
    Invoke-MachineScan
    if ($MachineScan) {
        Write-Ok 'Machine scan complete. Nothing has been deleted.'
        return
    }
    $found = @()
    $seenPaths = @{}
    foreach ($entry in $Script:ScanCandidates) {
        $splitAt = $entry.IndexOf(' ')
        if ($splitAt -lt 1) { continue }
        $kind = $entry.Substring(0, $splitAt)
        $path = $entry.Substring($splitAt + 1).Trim()
        $key = $path.TrimEnd('\').ToLowerInvariant()
        if ($seenPaths.ContainsKey($key)) { continue }
        $seenPaths[$key] = $true
        $isProject = ($kind -eq 'scenario_two_outer') -or (Test-Path -LiteralPath (Join-Path $path 'bugworld_project_1') -PathType Container)
        if ($kind -eq 'root_pair') { $isProject = $false }
        $found += [ordered]@{ kind = $kind; path = $path; authentic = $true; project = $isProject }
    }
    foreach ($entry in $Script:ScanIncomplete) {
        $splitAt = $entry.IndexOf(' ')
        if ($splitAt -lt 1) { continue }
        $kind = $entry.Substring(0, $splitAt)
        $path = $entry.Substring($splitAt + 1).Trim()
        $key = $path.TrimEnd('\').ToLowerInvariant()
        if ($seenPaths.ContainsKey($key)) { continue }
        $seenPaths[$key] = $true
        $found += [ordered]@{ kind = $kind; path = $path; authentic = $false; project = $false }
    }
    if ($Script:ScanTruncated) {
        Write-Warn 'The scan was truncated, so this candidate list may be incomplete: a project beyond the scan bound is UNKNOWN. Naming -Project <folder> exactly always works.'
    }
    $authenticFound = @($found | Where-Object { $_.authentic })
    $incompleteFound = @($found | Where-Object { -not $_.authentic })
    # RUN16 PREP #2: empty leftover wrappers are reported, never
    # treated as installs/tops. If a real (or incomplete) install
    # exists, delete targets it exactly as before and wrappers are
    # NOT removed alongside; only when nothing else was found is a
    # wrapper offered for removal, under its own confirmation.
    $emptyWrappers = @()
    foreach ($wrapperPath in $Script:ScanEmptyWrappers) {
        $wrapperKey = $wrapperPath.TrimEnd('\').ToLowerInvariant()
        $insideFound = $false
        foreach ($item in $found) {
            $itemKey = $item.path.TrimEnd('\').ToLowerInvariant()
            if ($wrapperKey -eq $itemKey -or $wrapperKey.StartsWith($itemKey + '\')) { $insideFound = $true }
        }
        $alreadyListed = $false
        foreach ($listed in $emptyWrappers) {
            if ($listed.TrimEnd('\').ToLowerInvariant() -eq $wrapperKey) { $alreadyListed = $true }
        }
        if (-not $insideFound -and -not $alreadyListed) { $emptyWrappers += $wrapperPath }
    }
    if (($authenticFound.Count -gt 0 -or $incompleteFound.Count -gt 0) -and $emptyWrappers.Count -gt 0) {
        foreach ($wrapperPath in $emptyWrappers) {
            Write-Host "Note: an EMPTY leftover Bugworld wrapper also exists at $wrapperPath (no pair, no servers, no files). It is not an install and will NOT be touched by this run; remove it separately with: delete_ipo_regime.ps1 -Project $wrapperPath" -ForegroundColor Yellow
        }
    }
    if ($authenticFound.Count -eq 0 -and $incompleteFound.Count -eq 0 -and $emptyWrappers.Count -gt 0) {
        if ($Script:ScanTruncated -or $Script:ScanError) {
            Write-Warn 'The deep scan did not finish, so a real install beyond the scan bound is UNKNOWN; the empty wrapper below is proven empty by the shallow checks and can still be removed on its own.'
        }
        Write-Host 'Found no Bugworld install, but empty leftover Bugworld wrapper(s) exist (no pair, no servers, no files):'
        foreach ($wrapperPath in $emptyWrappers) { Write-Host "  $wrapperPath" }
        $chosenWrapper = $null
        if ($emptyWrappers.Count -eq 1) {
            $chosenWrapper = $emptyWrappers[0]
        } else {
            if ($Confirmed -or [Console]::IsInputRedirected) {
                Write-Fatal 'More than one empty leftover wrapper was found and no target was named, so nothing has been deleted. Name one exactly with -Project <folder>.'
            }
            Write-Section 'WHICH EMPTY LEFTOVER WRAPPER SHOULD BE REMOVED?'
            for ($i = 0; $i -lt $emptyWrappers.Count; $i++) {
                Write-Host "  [$($i + 1)] $($emptyWrappers[$i]) - empty leftover wrapper"
            }
            Write-Host '  [Q] Quit, delete nothing'
            while ($null -eq $chosenWrapper) {
                $choice = (Read-Host 'Type the number to remove, or Q to quit').Trim()
                if ($choice -in @('Q', 'q')) {
                    Write-Host 'Nothing has been deleted.'
                    return
                }
                $choiceNumber = 0
                if ([int]::TryParse($choice, [ref]$choiceNumber) -and $choiceNumber -ge 1 -and $choiceNumber -le $emptyWrappers.Count) {
                    $chosenWrapper = $emptyWrappers[$choiceNumber - 1]
                } else {
                    Write-Host "Please type a number from 1 to $($emptyWrappers.Count), or Q to quit. Nothing has been deleted yet."
                }
            }
        }
        Invoke-EmptyWrapperDelete -WrapperPath $chosenWrapper
        return
    }
    if ($authenticFound.Count -eq 0 -and $incompleteFound.Count -eq 0) {
        if ($Script:ScanError) {
            Write-Fatal "The scan stopped early ($($Script:ScanError)) and no shallow install was proven, so whether an install exists is UNKNOWN. Nothing has been deleted. Name it exactly with -Project <folder> or -Root if you know where it is."
        }
        if ($Script:ScanTruncated) {
            Write-Fatal 'No Bugworld project or pair was found within the scan bound, and the scan was truncated, so a project beyond the bound is UNKNOWN. Nothing has been deleted. Name it exactly with -Project <folder> or -Root if you know where it is.'
        }
        Write-Fatal 'No Bugworld project or pair was found on this machine. Nothing has been deleted. If you know where it is, name it exactly with -Project <folder> or -Root.'
    }
    $selected = $null
    if ($authenticFound.Count -eq 1) {
        $selected = $authenticFound[0]
        Write-Host "Found one Bugworld install: $($selected.path) ($($selected.kind)$(if ($selected.project) { ', whole project' } else { ', single pair' }))."
        foreach ($incomplete in $incompleteFound) {
            Write-Host "Note: an INCOMPLETE pair also exists at $($incomplete.path); it is not authentic, does not shadow the install above, and will NOT be touched by this run." -ForegroundColor Yellow
        }
    } else {
        Write-Section 'WHICH BUGWORLD INSTALL SHOULD BE DELETED?'
        for ($i = 0; $i -lt $found.Count; $i++) {
            $item = $found[$i]
            $label = if (-not $item.authentic) { 'INCOMPLETE pair (not authentic)' } elseif ($item.project) { 'whole project' } else { 'single pair' }
            Write-Host "  [$($i + 1)] $($item.path) - $label ($($item.kind))"
        }
        Write-Host '  [Q] Quit, delete nothing'
        if ($Confirmed -or [Console]::IsInputRedirected) {
            Write-Fatal 'More than one candidate (or only an incomplete pair) was found and no target was named, so nothing has been deleted. Name the exact target with -Project <folder> or -Root.'
        }
        while ($null -eq $selected) {
            $choice = (Read-Host 'Type the number to delete, or Q to quit').Trim()
            if ($choice -in @('Q', 'q')) {
                Write-Host 'Nothing has been deleted.'
                return
            }
            $choiceNumber = 0
            if ([int]::TryParse($choice, [ref]$choiceNumber) -and $choiceNumber -ge 1 -and $choiceNumber -le $found.Count) {
                $selected = $found[$choiceNumber - 1]
            } else {
                Write-Host "Please type a number from 1 to $($found.Count), or Q to quit. Nothing has been deleted yet."
            }
        }
    }
    if (-not $selected.authentic) {
        Write-Host "You selected the INCOMPLETE pair at $($selected.path): only its dbug and .bughub folders (whichever exist) will be removed; it is not an authentic install and no project tree will be touched." -ForegroundColor Yellow
    }
    if ($selected.project) {
        $Project = $selected.path
    } else {
        $DbugRoot = Join-Path $selected.path 'dbug'
        $BugHubRoot = Join-Path $selected.path '.bughub'
        $AllowOutsideHome = $true
    }
}

# Whole-project delete: discover flat sibling pairs, confirm once, delete
# subsidiaries first, dominant last via child runs, then remove the project
# folder and VERIFY removal + all ports free (B02: a silent no-op delete
# is forbidden; leftovers are named and the exit is non-zero).
if (-not [string]::IsNullOrWhiteSpace($Project)) {
    $projectRoot = $Project.TrimEnd('\')
    if ($projectRoot -match '^[A-Za-z]:$') { $projectRoot += '\' }
    if (-not [System.IO.Path]::IsPathRooted($projectRoot)) {
        Write-Fatal '-Project needs a full path. Nothing will be deleted.'
    }
    if ($projectRoot -match '^[A-Za-z]:\\$' -or $projectRoot -ieq $env:USERPROFILE) {
        Write-Fatal "Refusing to delete $projectRoot as a project. Nothing will be deleted."
    }
    if (-not (Test-Path -LiteralPath $projectRoot)) {
        Write-Host "Already gone: $projectRoot (clean slate). Nothing to delete."
        return
    }
    $pairs = @()
    $pairLabels = @()
    if ((Test-Path -LiteralPath (Join-Path $projectRoot 'dbug')) -or (Test-Path -LiteralPath (Join-Path $projectRoot '.bughub'))) {
        $pairs += $projectRoot
        $pairLabels += $(if (Test-AuthenticPair -PairParent $projectRoot) { 'authentic' } else { 'incomplete/partial' })
    }
    for ($n = 1; $n -le 9; $n++) {
        $level = Join-Path $projectRoot "bugworld_project_$n"
        if ((Test-Path -LiteralPath (Join-Path $level 'dbug')) -or (Test-Path -LiteralPath (Join-Path $level '.bughub'))) {
            $pairs += $level
            $pairLabels += $(if (Test-AuthenticPair -PairParent $level) { 'authentic' } else { 'incomplete/partial' })
        }
    }
    $nestedOuter = Join-Path $projectRoot 'bugworld_project_0'
    if ($pairs.Count -eq 0 -and ((Test-Path -LiteralPath (Join-Path $nestedOuter 'dbug')) -or (Test-Path -LiteralPath (Join-Path $nestedOuter '.bughub')))) {
        Write-Host "NOTE: nested leftover layout: the real project outer is $nestedOuter inside wrapper $projectRoot; both will be removed."
        $pairs += $nestedOuter
        $pairLabels += $(if (Test-AuthenticPair -PairParent $nestedOuter) { 'authentic' } else { 'incomplete/partial' })
        for ($n = 1; $n -le 9; $n++) {
            $level = Join-Path $nestedOuter "bugworld_project_$n"
            if ((Test-Path -LiteralPath (Join-Path $level 'dbug')) -or (Test-Path -LiteralPath (Join-Path $level '.bughub'))) {
                $pairs += $level
                $pairLabels += $(if (Test-AuthenticPair -PairParent $level) { 'authentic' } else { 'incomplete/partial' })
            }
        }
    }
    if ($pairs.Count -eq 0) {
        if (Test-EmptyBugworldWrapper -Path $projectRoot) {
            Invoke-EmptyWrapperDelete -WrapperPath $projectRoot
            return
        }
        if ((Split-Path -Leaf $projectRoot) -match '^bugworld_project_[0-9]$') {
            Write-Fatal "$projectRoot is named like a Bugworld project folder but is NOT an empty leftover wrapper: it contains files or other folders, so nothing will be deleted. A folder holding user files is never removed by the empty-wrapper path; inspect it and remove it by hand only if you are sure."
        }
        Write-Fatal "No sibling pair (dbug + .bughub) found under $projectRoot; this does not look like a Bugworld project. Nothing will be deleted."
    }
    # -Project is honoured exactly, but validated before anything stops:
    # the top pair must be authentic, or a recognisable partial install
    # (pair folders plus an authentic subsidiary, journal or manifest).
    $topAuthentic = Test-AuthenticPair -PairParent $projectRoot
    if (-not $topAuthentic) {
        $anyAuthentic = $false
        foreach ($pairPath in $pairs) { if (Test-AuthenticPair -PairParent $pairPath) { $anyAuthentic = $true } }
        $journalOrManifest = Get-ChildItem -LiteralPath $projectRoot -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -like '*journal*.json' -or $_.Name -eq 'services_manifest.json' } |
            Select-Object -First 1
        $topFolders = (Test-Path -LiteralPath (Join-Path $projectRoot 'dbug') -PathType Container) -and (Test-Path -LiteralPath (Join-Path $projectRoot '.bughub') -PathType Container)
        if (-not (($topFolders -or (Test-AuthenticPair -PairParent $nestedOuter)) -and ($anyAuthentic -or $null -ne $journalOrManifest))) {
            Write-Fatal "$projectRoot is not an authentic Bugworld project (top pair is incomplete and no authentic subsidiary, journal or manifest was found). Nothing will be deleted. If this is a leftover empty or partial folder, inspect it and remove it by hand."
        }
        Write-Warn "$projectRoot is a partial/incomplete project; deleting the whole tree as named, including the partial top pair."
    }
    $allProjectPorts = @()
    $allPairFolders = @()
    foreach ($pairPath in $pairs) {
        $allProjectPorts += @(Get-PairPorts -PairParent $pairPath)
        $allPairFolders += @((Join-Path $pairPath 'dbug'), (Join-Path $pairPath '.bughub'))
    }
    $allProjectPorts = @($allProjectPorts | Select-Object -Unique)
    Write-Section 'BUGWORLD PROJECT DELETE'
    Write-Host "This will stop the services (3 per instance, $($pairs.Count) instance(s)) and delete $($pairs.Count) sibling pair(s), subsidiaries first, dominant last:"
    for ($i = 0; $i -lt $pairs.Count; $i++) { Write-Host "  $($pairs[$i])\dbug + $($pairs[$i])\.bughub ($($pairLabels[$i]))" }
    Write-Host "then the project folder $projectRoot itself. This cannot be undone."
    Write-Host "It will NOT touch any pair outside $projectRoot."
    if ($allProjectPorts.Count -gt 0) { Write-Host "Ports that will be checked free afterwards: $($allProjectPorts -join ', ')" }
    if ($ScanRoot.Count -gt 0) { $env:BUGWORLD_SCAN_ROOTS = ($ScanRoot -join ';') }
    Invoke-MachineScan
    Write-ScanExtentNote -Target $projectRoot
    if ($MachineScan) {
        Write-Ok 'Machine scan complete. Nothing has been deleted.'
        return
    }
    Write-HierarchyNote -PairParent $projectRoot -OwnBugHub (Join-Path $projectRoot '.bughub')
    Write-Host 'Order is subsidiaries first: they are removed before the dominant that leases/releases their ports.'
    if (-not $Confirmed) {
        Write-Host 'If you are sure, type exactly this and press Enter:'
        if (-not (Confirm-TypedPhrase -Phrase 'DELETE BUGWORLD PROJECT')) {
            Write-Host 'Those words did not match after 3 attempts, so nothing has been deleted.' -ForegroundColor Yellow
            return
        }
    }
    $deletedPairs = @()
    for ($i = $pairs.Count - 1; $i -ge 0; $i--) {
        $exitCode = Invoke-SelfChild -ChildArgs @('-Confirmed', '-AllowOutsideHome',
            '-DbugRoot', (Join-Path $pairs[$i] 'dbug'),
            '-BugHubRoot', (Join-Path $pairs[$i] '.bughub'))
        if ($exitCode -ne 0) {
            $remainingPairs = @($pairs | Where-Object { $deletedPairs -notcontains $_ })
            Write-Host "Pairs already deleted: $(if ($deletedPairs.Count) { $deletedPairs -join '; ' } else { 'none' })" -ForegroundColor Yellow
            Write-Host "Pairs still present: $($remainingPairs -join '; ')" -ForegroundColor Yellow
            Write-Fatal "Deleting the pair at $($pairs[$i]) failed (exit $exitCode). The project folder $projectRoot has NOT been removed. Fix the cause above, then retry exactly: delete_ipo_regime.ps1 -Project $projectRoot"
        }
        $deletedPairs += $pairs[$i]
    }
    $leftovers = @()
    foreach ($pairPath in $pairs) {
        foreach ($leaf in @('dbug', '.bughub')) {
            $candidate = Join-Path $pairPath $leaf
            if (Test-Path -LiteralPath $candidate) { $leftovers += $candidate }
        }
    }
    # v2.4: a foreign Orchestrator journal/owner preserved by a pair
    # delete sits beside that pair, still inside this project tree.
    # Move every such preserved file outside the project tree (sibling
    # of the project folder) and report it BEFORE the recursive
    # removal below, so it is never deleted by this run.
    $projectParent = Split-Path -Parent $projectRoot
    @(Get-ChildItem -LiteralPath $projectRoot -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^orchestrator-(journal|owner)\.preserved-.*\.json$' }) |
        ForEach-Object {
            $preservedSource = $_.FullName
            $preservedDestination = Join-Path $projectParent $_.Name
            $preservedCounter = 1
            while (Test-Path -LiteralPath $preservedDestination) {
                $preservedDestination = Join-Path $projectParent ($_.BaseName + "-$preservedCounter" + $_.Extension)
                $preservedCounter++
            }
            try {
                Move-Item -LiteralPath $preservedSource -Destination $preservedDestination -ErrorAction Stop
            } catch {
                Write-Fatal "A preserved foreign Orchestrator file at $preservedSource could not be moved outside the project tree to $preservedDestination ($($_.Exception.Message)). It has NOT been deleted and the project folder has NOT been removed. Move it by hand, then retry exactly: delete_ipo_regime.ps1 -Project $projectRoot"
            }
            Write-Warn "PRESERVED, never deleted: $preservedSource was moved outside the project tree to $preservedDestination before the project folder was removed."
        }
    Remove-Item -LiteralPath $projectRoot -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $projectRoot) {
        $leftovers += $projectRoot
        Get-ChildItem -LiteralPath $projectRoot -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 50 | ForEach-Object { $leftovers += $_.FullName }
    }
    $blockingHolders = @(Wait-PortsFree -Ports $allProjectPorts -PairFolders $allPairFolders -Phase 'after project deletion')
    if ($leftovers.Count -gt 0) {
        Write-Host 'LEFTOVERS - these paths are still there:' -ForegroundColor Red
        foreach ($leftover in ($leftovers | Select-Object -Unique)) { Write-Host "  $leftover" -ForegroundColor Red }
        if ($blockingHolders.Count -gt 0) { Write-PortHolderReport -Holders $blockingHolders }
        Write-Fatal "Project $projectRoot was NOT fully deleted (see leftovers above; a file may be open or locked). Close anything using it, then retry exactly: delete_ipo_regime.ps1 -Project $projectRoot"
    }
    if ($blockingHolders.Count -gt 0) {
        Write-Host 'The project folders are gone, but these loopback ports are still held by processes that are not provably ours, so they were NOT killed:' -ForegroundColor Red
        Write-PortHolderReport -Holders $blockingHolders
        Write-Fatal 'Project folders deleted, but a port above is still busy. Identify the holder from the report before reinstalling.'
    }
    $wrapper = Split-Path -Parent $projectRoot
    if ((Split-Path -Leaf $wrapper) -eq (Split-Path -Leaf $projectRoot) -and (Test-Path -LiteralPath $wrapper)) {
        try { Remove-Item -LiteralPath $wrapper -ErrorAction Stop; Write-Ok "Empty nested wrapper removed and verified gone: $wrapper" }
        catch { Write-Warn "Wrapper $wrapper still holds other files and was left untouched." }
    }
    Write-Ok "Done. Project $projectRoot deleted and verified gone; ports checked free on 127.0.0.1: $($allProjectPorts -join ', '); no pair outside it was touched."
    return
}

if ($Root) {
    $rootParent = $RootParent.TrimEnd('\')
    if ($rootParent -match '^[A-Za-z]:$') { $rootParent += '\' }
    if ([string]::IsNullOrWhiteSpace($rootParent)) { $rootParent = "$env:SystemDrive\" }
    $DbugRoot = Join-Path $rootParent 'dbug'
    $BugHubRoot = Join-Path $rootParent '.bughub'
    $AllowOutsideHome = $true
}

if ($SecondPairOnly) {
    if ([string]::IsNullOrWhiteSpace($SecondPairParent)) {
        Write-Host 'STOPPED: -SecondPairOnly needs -SecondPairParent <folder>. Nothing will be deleted.' -ForegroundColor Red
        return
    }
    $secondParent = $SecondPairParent.TrimEnd('\')
    $DbugRoot = Join-Path $secondParent 'dbug'
    $BugHubRoot = Join-Path $secondParent '.bughub'
    $QuietPair = $true
    $AllowOutsideHome = $true
}

Test-DeleteRoots -Dbug $DbugRoot -BugHub $BugHubRoot

$OrchestratorPidFile = Join-Path $BugHubRoot 'runtime\orchestrator.pid'
$OrchestratorOwnerFile = Join-Path $BugHubRoot 'runtime\orchestrator-owner.json'
$OrchestratorJournalFile = Join-Path $BugHubRoot 'runtime\orchestrator-journal.json'
$UbiPidFile = Join-Path $BugHubRoot 'runtime\ubi-server.pid'
$UciPidFile = Join-Path $BugHubRoot 'runtime\uci-server.pid'

# ============================================================================
# Stop one service by its recorded process number, if it is still running.
# The process is only stopped after checking it really is ours: its command
# line must name our own files (main.js under .bughub for the control
# service, server.py under dbug for your server - matched on the dbug
# root, never on the node-type directory, which is superid only when
# GUID_BA has an uppercase letter, id when all digits, undefined
# otherwise; correction Dbug 2026-12-16, OPEN-V22-5). A number that
# now belongs
# to another program is never stopped.
# ============================================================================
# ============================================================================
# v2.4 ORCHESTRATOR OWNER + JOURNAL HANDLING (parity with the .sh).
# The Go bootstrap writes runtime\orchestrator-owner.json (handler, pid,
# bughub_root, ports, started_at) and runtime\orchestrator-journal.json
# (journal_version, bughub_root, instance, heartbeats). Stopping uses
# owner file + pid file together; cleanup removes only what provably
# belongs to THIS .bughub and preserves everything else outside the tree.
# ============================================================================
function ConvertTo-NormalizedBugHubRoot {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return '' }
    try { $full = [System.IO.Path]::GetFullPath($Path.Trim()) } catch { $full = $Path.Trim() }
    $full = $full.TrimEnd('\')
    if ($full -match '^[A-Za-z]:$') { $full += '\' }
    return $full
}
function Read-OrchestratorJsonFile {
    # Returns @{ exists; data } - data is $null when missing or damaged.
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return @{ exists = $false; data = $null } }
    try {
        $data = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop | ConvertFrom-Json
        return @{ exists = $true; data = $data }
    } catch {
        Write-Warn "Could not read $Path ($($_.Exception.Message)). It is not provably this pair's own and will be preserved, never deleted."
        return @{ exists = $true; data = $null }
    }
}
function Get-RecordedPid {
    param([string]$PidFile)
    if (-not (Test-Path -LiteralPath $PidFile)) { return 0 }
    $pidText = (Get-Content -LiteralPath $PidFile -Raw -ErrorAction SilentlyContinue).Trim().Trim([char]0xFEFF).Trim()
    $pidNumber = 0
    if ([int]::TryParse($pidText, [ref]$pidNumber)) { return $pidNumber }
    return 0
}
function Test-ProcessIsOurOrchestrator {
    # Provably ours: the command line names THIS .bughub root (the Go
    # bootstrap is started with --bughub-root <root>; the JavaScript
    # handler's plain 'node main.js' is proved by the pid file instead).
    param([int]$ProcessId, [string]$BugHubRoot)
    $info = Get-ProcessInfo -ProcessId $ProcessId
    if ([string]::IsNullOrWhiteSpace($info.command_line)) { return $false }
    return ($info.command_line -like "*$BugHubRoot*")
}
function Stop-VerifiedOrchestratorPid {
    param([int]$ProcessId, [string]$Proof)
    $process = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
    if ($null -eq $process) {
        Write-Info "The control service is already stopped (process $ProcessId is not running; $Proof)."
        return
    }
    $info = Get-ProcessInfo -ProcessId $ProcessId
    Write-Info "Stopping the control service (process $ProcessId, $($info.name); $Proof) and its whole process tree..."
    Stop-ProcessTree -ProcessId $ProcessId -Label 'the control service'
    if (Get-Process -Id $ProcessId -ErrorAction SilentlyContinue) {
        Write-Fatal "The control service (process $ProcessId) would not stop. Please look before deleting anything."
    }
    Write-Ok "Stopped: the control service (process $ProcessId)."
}
function Stop-OrchestratorByOwnerAndPidFile {
    param([string]$BugHubRoot, [string]$PidFile, [string]$OwnerFile)
    $pidFilePid = Get-RecordedPid -PidFile $PidFile
    $owner = Read-OrchestratorJsonFile -Path $OwnerFile
    $ownerPid = 0
    $ownerRoot = ''
    $ownerIsOurs = $false
    if ($owner.exists -and $null -ne $owner.data) {
        $ownerRoot = "$($owner.data.bughub_root)"
        $parsedOwnerPid = 0
        if ([int]::TryParse("$($owner.data.pid)", [ref]$parsedOwnerPid)) { $ownerPid = $parsedOwnerPid }
        $ownerIsOurs = ((ConvertTo-NormalizedBugHubRoot $ownerRoot) -ieq (ConvertTo-NormalizedBugHubRoot $BugHubRoot))
        if (-not $ownerIsOurs) {
            Write-Warn "The Orchestrator owner file $OwnerFile belongs to a different Bug World root ('$ownerRoot'), not this one ($BugHubRoot). Its recorded pid $ownerPid will NOT be stopped on the owner file's say-so, and the owner file itself will be preserved outside the tree, never deleted."
        }
    } elseif ($owner.exists) {
        Write-Warn "The Orchestrator owner file $OwnerFile is damaged or unreadable, so it proves nothing. No pid will be stopped on its say-so, and it will be preserved outside the tree, never deleted."
    }
    if ($ownerIsOurs -and $ownerPid -gt 0) {
        if ($pidFilePid -gt 0 -and $ownerPid -eq $pidFilePid) {
            Stop-VerifiedOrchestratorPid -ProcessId $ownerPid -Proof "owner file root matches this .bughub and owner pid matches $PidFile"
            return
        }
        if ($pidFilePid -le 0) {
            if (Test-ProcessIsOurOrchestrator -ProcessId $ownerPid -BugHubRoot $BugHubRoot) {
                Stop-VerifiedOrchestratorPid -ProcessId $ownerPid -Proof 'owner file root matches this .bughub and the command line names this root (no pid file recorded)'
                return
            }
            if (-not (Get-Process -Id $ownerPid -ErrorAction SilentlyContinue)) {
                Write-Info "The control service is already stopped (owner pid $ownerPid is not running, and no pid file is recorded)."
                return
            }
            Write-Warn "Owner pid $ownerPid is running but its command line does not name this .bughub root and no pid file corroborates it. Leaving it alone; it will not be killed. The port proof below will say if this pair's port is still held."
            return
        }
        # Owner root is ours but the pids disagree: stop the owner pid
        # only if it is provably ours, then still handle the pid file.
        Write-Warn "Orchestrator owner pid $ownerPid does not match the pid file pid $pidFilePid ($PidFile). Each is checked on its own proof; neither is stopped on the other's say-so."
        if (Test-ProcessIsOurOrchestrator -ProcessId $ownerPid -BugHubRoot $BugHubRoot) {
            Stop-VerifiedOrchestratorPid -ProcessId $ownerPid -Proof 'owner file root matches this .bughub and the command line names this root'
        } elseif (Get-Process -Id $ownerPid -ErrorAction SilentlyContinue) {
            Write-Warn "Owner pid $ownerPid is running but is not provably this pair's Orchestrator. Leaving it alone; it will not be killed."
        }
    }
    if ((-not $ownerIsOurs) -and $ownerPid -gt 0 -and $pidFilePid -eq $ownerPid) {
        Write-Warn "The pid file $PidFile names pid $pidFilePid, which is the foreign owner file's pid. It will NOT be stopped. The port proof below will say if this pair's port is still held."
        return
    }
    # JavaScript handler (no owner file), or pid file still to handle:
    # the recorded pid under this pair's .bughub plus a command line
    # naming our files is the proof, exactly as before, now including
    # the Go bootstrap binary name.
    Stop-ServiceByPidFile -Label 'the control service' -PidFile $PidFile -MustContain @('main.js', $BugHubRoot, 'orchestrator.exe')
}
function Move-ToPreservedSiblingFile {
    # Move a foreign/unprovable journal or owner file OUTSIDE the pair
    # tree to a sibling preserved file. Never deletes it; if the move
    # cannot be done, the delete stops before any folder is removed.
    param([string]$SourcePath, [string]$PairParent, [string]$BaseName)
    $stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
    $destination = Join-Path $PairParent "$BaseName.preserved-$stamp-$PID.json"
    $counter = 1
    while (Test-Path -LiteralPath $destination) {
        $destination = Join-Path $PairParent "$BaseName.preserved-$stamp-$PID-$counter.json"
        $counter++
    }
    try {
        Move-Item -LiteralPath $SourcePath -Destination $destination -ErrorAction Stop
    } catch {
        Write-Fatal "A foreign Orchestrator file at $SourcePath could not be moved outside the tree to $destination ($($_.Exception.Message)). It has NOT been deleted and no folders have been removed. Move it by hand, then run this delete again."
    }
    if ((-not (Test-Path -LiteralPath $destination)) -or (Test-Path -LiteralPath $SourcePath)) {
        Write-Fatal "Preserving $SourcePath to $destination could not be verified. No folders have been removed; look before deleting anything."
    }
    Write-Warn "PRESERVED, never deleted: $SourcePath belongs to another Bug World root (or does not provably belong to this one), so it was moved outside the pair tree to the sibling preserved file $destination . It is not this pair's journal/owner and must not be mistaken for one."
    return $destination
}
function Invoke-OrchestratorJournalOwnerCleanup {
    # After the stop and the port proof, before any folder is removed:
    # own journal/owner are removed explicitly; foreign or unprovable
    # ones are preserved outside the tree and reported.
    param([string]$BugHubRoot, [string]$PairParent)
    foreach ($item in @(
        @{ Path = (Join-Path $BugHubRoot 'runtime\orchestrator-journal.json'); BaseName = 'orchestrator-journal'; Label = 'journal' },
        @{ Path = (Join-Path $BugHubRoot 'runtime\orchestrator-owner.json'); BaseName = 'orchestrator-owner'; Label = 'owner file' }
    )) {
        if (-not (Test-Path -LiteralPath $item.Path)) {
            Write-Info "No Orchestrator $($item.Label) at $($item.Path) (JavaScript handler, or already handed over/cleaned)."
            continue
        }
        $record = Read-OrchestratorJsonFile -Path $item.Path
        $recordRoot = ''
        if ($null -ne $record.data) { $recordRoot = "$($record.data.bughub_root)" }
        $isOurs = (-not [string]::IsNullOrWhiteSpace($recordRoot)) -and ((ConvertTo-NormalizedBugHubRoot $recordRoot) -ieq (ConvertTo-NormalizedBugHubRoot $BugHubRoot))
        if ($isOurs) {
            Remove-Item -LiteralPath $item.Path -Force -ErrorAction SilentlyContinue
            if (Test-Path -LiteralPath $item.Path) {
                Write-Fatal "This pair's own Orchestrator $($item.Label) at $($item.Path) could not be removed after the stop. No folders have been removed; look before deleting anything."
            }
            Write-Ok "Removed this pair's own Orchestrator $($item.Label) after the stop: $($item.Path)"
        } else {
            if ([string]::IsNullOrWhiteSpace($recordRoot)) {
                Write-Warn "The Orchestrator $($item.Label) at $($item.Path) does not provably name this .bughub root, so it is not treated as this pair's own."
            } else {
                Write-Warn "The Orchestrator $($item.Label) at $($item.Path) belongs to a different Bug World root ($recordRoot), not this one ($BugHubRoot)."
            }
            $null = Move-ToPreservedSiblingFile -SourcePath $item.Path -PairParent $PairParent -BaseName $item.BaseName
        }
    }
}
function Stop-ServiceByPidFile {
    param(
        [string]$Label,
        [string]$PidFile,
        [string[]]$MustContain
    )

    if (-not (Test-Path -LiteralPath $PidFile)) {
        Write-Info "No process number recorded for $Label (already stopped, or never started)."
        return
    }

    $pidText = (Get-Content -LiteralPath $PidFile -Raw -ErrorAction SilentlyContinue).Trim().Trim([char]0xFEFF).Trim()  # tolerate a BOM in older pid files (RUN4)
    if ([string]::IsNullOrWhiteSpace($pidText)) {
        Write-Info "No process number recorded for $Label."
        return
    }

    $pidNumber = 0
    if (-not [int]::TryParse($pidText, [ref]$pidNumber)) {
        Write-Warn "Process number for $Label is not a number ('$pidText'). Leaving it alone."
        return
    }

    $process = Get-Process -Id $pidNumber -ErrorAction SilentlyContinue
    if ($null -eq $process) {
        Write-Info "$Label is already stopped (process $pidNumber is not running)."
        return
    }

    # Ownership check: is this really our service? The recorded pid file
    # under this pair's .bughub plus a matching command line is the proof;
    # the Orchestrator runs as plain 'node main.js' with no folder path.
    $processInfo = Get-ProcessInfo -ProcessId $pidNumber
    $commandLine = $processInfo.command_line
    $isOurs = $false
    if ($null -ne $commandLine) {
        foreach ($marker in $MustContain) {
            if ($commandLine -like "*$marker*") { $isOurs = $true; break }
        }
    }
    if (-not $isOurs) {
        Write-Warn "Process $pidNumber ($($processInfo.name)) is not $Label (its command line does not name $($MustContain -join ' or ')). Leaving it alone; it will not be killed."
        Write-Warn "  Command line: $commandLine"
        return
    }

    Write-Info "Stopping $Label (process $pidNumber, $($processInfo.name)) and its whole process tree..."
    Stop-ProcessTree -ProcessId $pidNumber -Label $Label

    if (Get-Process -Id $pidNumber -ErrorAction SilentlyContinue) {
        Write-Fatal "$Label (process $pidNumber) would not stop. Please look before deleting anything."
    }

    Write-Ok "Stopped: $Label (process $pidNumber)."
}

# Port-holder identification lives in Get-PortHolders / Wait-PortsFree
# above (B01): loopback filter, retry, PID + name + command line, and
# force-stop only when provably ours. The old first-listener-any-address
# Get-PortHolder (RUN7 process 400) is gone.


# --- Optional second pair (v2.2 legacy pointer) ----------------------------
$PointerFile = Join-Path $BugHubRoot 'config\second-pair-pointer.json'
$PointerSecondParent = ''
if (-not $SecondPairOnly -and (Test-Path -LiteralPath $PointerFile)) {
    try {
        $pointerData = Get-Content -LiteralPath $PointerFile -Raw | ConvertFrom-Json
        if ($pointerData.second_pair_parent) { $PointerSecondParent = "$($pointerData.second_pair_parent)" }
    } catch {
        Write-Warn "Could not read the second-pair pointer at $PointerFile."
    }
}
if ($DeleteSecondPair -and -not $SecondPairOnly) {
    if ([string]::IsNullOrWhiteSpace($SecondPairParent)) { $SecondPairParent = $PointerSecondParent }
    if ([string]::IsNullOrWhiteSpace($SecondPairParent)) {
        Write-Host 'STOPPED: -DeleteSecondPair was given, but no second pair location is known' -ForegroundColor Red
        Write-Host "(no -SecondPairParent and no pointer file at $PointerFile). Nothing will be deleted." -ForegroundColor Red
        return
    }
    $secondParent = $SecondPairParent.TrimEnd('\')
    Write-Section 'OPTIONAL SECOND PAIR'
    Write-Host 'You asked to delete the second sibling pair as well:'
    Write-Host "  $secondParent\dbug"
    Write-Host "  $secondParent\.bughub"
    Write-Host 'It is a separate tenancy. This cannot be undone.'
    Write-Host 'If you are sure, type exactly this and press Enter:'
    Write-Host '    DELETE SECOND PAIR'
    Write-Host 'Anything else stops the script safely and deletes nothing.'
    $secondConfirmation = (Read-Host 'Type the words to go ahead').Trim()
    if ($secondConfirmation -ne 'DELETE SECOND PAIR') {
        Write-Host 'Those words did not match, so nothing has been deleted.' -ForegroundColor Yellow
        return
    }
    Write-Host 'Deleting the second pair first (you will be asked for DELETE IPO REGIME)...'
    $exitCode = Invoke-SelfChild -ChildArgs @('-QuietPair', '-AllowOutsideHome',
        '-DbugRoot', (Join-Path $secondParent 'dbug'),
        '-BugHubRoot', (Join-Path $secondParent '.bughub'))
    if ($exitCode -ne 0) {
        Write-Fatal "Deleting the second pair failed (exit $exitCode). The root pair has not been touched."
    }
    Write-Ok 'Second pair deleted. Now the root pair.'
}

Write-Section 'BUGWORLD 2026 - DELETING YOUR TENANCY AND CONTROL FOLDER'
Write-Host ''
Write-Host 'This will delete exactly these two folders and everything inside them:'
Write-Host "  $DbugRoot"
Write-Host "  $BugHubRoot"
Write-Host ''
Write-Host 'It will also stop the control service and your server if they are running.'
Write-Host 'This deletes the whole project tree INCLUDING dbug\workspace inside it (notes and sessions in there go too).'
Write-Host 'Files outside the project folder - the installer, run logs kept elsewhere - are untouched.'
if (-not $Confirmed) {
    if ($ScanRoot.Count -gt 0) { $env:BUGWORLD_SCAN_ROOTS = ($ScanRoot -join ';') }
Invoke-MachineScan
Write-ScanExtentNote -Target (Split-Path -Parent $BugHubRoot)
if ($MachineScan) {
    Write-Ok 'Machine scan complete. Nothing has been deleted.'
    return
}
Write-HierarchyNote -PairParent (Split-Path -Parent $BugHubRoot) -OwnBugHub $BugHubRoot
}
if (($DbugRoot -ine $Script:DefaultDbugRoot) -or ($BugHubRoot -ine $Script:DefaultBugHubRoot)) {
    Write-Host ''
    Write-Host 'These are NOT the usual folders at the system-drive root.' -ForegroundColor Yellow
    Write-Host "The root pair $($Script:DefaultDbugRoot) and $($Script:DefaultBugHubRoot) will be left completely untouched." -ForegroundColor Yellow
}
Write-Host ''

if (-not $SecondPairOnly -and -not $DeleteSecondPair -and -not [string]::IsNullOrWhiteSpace($PointerSecondParent)) {
    Write-Host ''
    Write-Host 'WARNING - SECOND PAIR POINTER' -ForegroundColor Yellow
    Write-Host 'The root pair holds the pointer to your second sibling pair at:'
    Write-Host "  $PointerSecondParent"
    Write-Host 'Deleting the root pair is possible, but it is NOT RECOMMENDED and'
    Write-Host 'non-standard: the pointer will be lost and the second pair''s'
    Write-Host 'location may then be unknown. The second pair itself will NOT be'
    Write-Host 'deleted by this run.'
    Write-Host 'To delete the root pair anyway, type exactly this and press Enter:'
    Write-Host '    DELETE ROOT PAIR ANYWAY'
    Write-Host 'Anything else stops the script safely and deletes nothing.'
    $rootAck = (Read-Host 'Type the words to go ahead').Trim()
    if ($rootAck -ne 'DELETE ROOT PAIR ANYWAY') {
        Write-Host 'Those words did not match, so nothing has been deleted.' -ForegroundColor Yellow
        return
    }
    Write-Host ''
}

# RUN16 parity: a confirmed child delete (project wrapper already
# asked DELETE BUGWORLD PROJECT) never re-asks and does not even
# print the phrase. A standalone delete asks once, with re-prompt.
if (-not $Confirmed) {
    Write-Host 'If you are sure, type exactly this and press Enter:'
    Write-Host 'Anything else stops the script safely and deletes nothing.'
    if (-not (Confirm-TypedPhrase -Phrase 'DELETE IPO REGIME')) {
        Write-Host 'Those words did not match after 3 attempts, so nothing has been deleted.' -ForegroundColor Yellow
        return
    }
}

# Optional archive step - OFF unless $env:ARCHIVE = '1'. Logs and
# session config only, NEVER the .secrets vault. (Shell parity;
# Douglas must rule before this is ever switched on.)
if ($env:ARCHIVE -eq '1') {
    $stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
    $archiveDest = Join-Path $env:USERPROFILE "workspace\tools\ps1\archive-$stamp"
    New-Item -ItemType Directory -Path $archiveDest -Force | Out-Null
    $logsSource = Join-Path $BugHubRoot 'logs'
    if (Test-Path -LiteralPath $logsSource) {
        Copy-Item -LiteralPath $logsSource -Destination (Join-Path $archiveDest 'bughub-logs') -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host "Archived logs to $archiveDest (secrets vault NOT copied)."
}

# 1. Stop the services first, so nothing is running when the folders go.
# The control service is started as plain `node main.js`, so its command
# line carries no folder path - 'main.js' is all that can be checked
# there, and the process number itself comes from a file under the
# CHOSEN control folder, so it can only be that pair's service. Your
# server is started with its full path, so its command line must name
# the CHOSEN tenancy folder.
# Ports are read BEFORE anything stops or is removed (PSP cascade: this
# pair's runtime config / bughub config; no hard-coded port fallback).
$PairParent = Split-Path -Parent $BugHubRoot
$PairPorts = @(Get-PairPorts -PairParent $PairParent)
if ($PairPorts.Count -eq 0 -and -not $QuietPair) {
    Write-Warn 'Could not read this pair''s config for its ports; port checks will be skipped (flagged).'
}
# B12 delete tombstone: supervise must not resurrect this pair mid-delete.
# Written before stopping; removed again if delete aborts, so a restart
# or a retry is never silently blocked by a stale marker.
$DeleteMarker = Join-Path $BugHubRoot 'runtime\delete-in-progress.json'
if (Test-Path -LiteralPath $BugHubRoot -PathType Container) {
    try {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $DeleteMarker) | Out-Null
        $markerJson = [ordered]@{ delete_in_progress = $true; pair_parent = $PairParent; started_at = (Get-Date).ToUniversalTime().ToString('o') } | ConvertTo-Json
        [System.IO.File]::WriteAllText($DeleteMarker, $markerJson, (New-Object System.Text.UTF8Encoding($false)))
        Write-Info "Delete marker written (supervise must not restart this pair during delete): $DeleteMarker"
    } catch { Write-Warn "Could not write the delete marker at $DeleteMarker (flagged; delete continues)." }
}
if (-not $QuietPair -and $PairPorts.Count -gt 0) {
    if (-not (Invoke-BugworldPortPurge -NeededPorts $PairPorts)) {
        Write-Fatal 'Scoped Bugworld port purge did not clear this pair''s ports. Nothing has been deleted.'
    }
}
Write-HeartbeatDeleteRecord -PairParent $PairParent -Phase 'before'
# Six-only manifest reflection (Douglas 2026-12-18): report what the
# manifest records now; marking it stopped happens only AFTER the port
# check passes (B12 - RUN7 marked it stopped before a delete that then
# failed, claiming a cleaner state than reality).
Get-ChildItem -Path (Join-Path $DbugRoot 'workspace\sessions') -Recurse -Filter 'services_manifest.json' -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $m = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
        Write-Host "services_manifest.json: $($m.running_servers.Count) running server(s) recorded; canonical services: $($m.canonical_services.Count) (supervisor default: none; six-only, no Theia autostart)"
        foreach ($e in $m.running_servers) {
            Write-Host "  $($e.project) $($e.node):$($e.port) $($e.status) at $($e.timestamp)"
        }
    } catch { Write-Warn "services_manifest.json unreadable ($($_.FullName)): $_" }
}
Stop-OrchestratorByOwnerAndPidFile -BugHubRoot $BugHubRoot -PidFile $OrchestratorPidFile -OwnerFile $OrchestratorOwnerFile
Stop-ServiceByPidFile -Label 'your server' -PidFile $UbiPidFile -MustContain @($DbugRoot, 'server.py')
# Grade 0 (2026-12-19): UCI runs as its Go handler (prebuilt or
# compiled) under the dbug root, server.py materialised only
# (legacy installs used runtime uci-server.js); the command line
# naming the dbug root is the ownership proof, unchanged for
# prebuilt-started processes.
Stop-ServiceByPidFile -Label 'the unelevated UCI server' -PidFile $UciPidFile -MustContain @($DbugRoot, 'server.py', 'uci-server.js', $BugHubRoot)
Start-Sleep -Seconds 1

# 2. Port proof with retry (B01): only 127.0.0.1 listeners block; a
# provably-ours holder is tree-stopped; an unknown holder is identified
# (PID + name + command line + address) and NEVER killed.
if ($QuietPair) {
    Write-Host "Quiet pair: port checks skipped (this pair binds no ports; configured ports $($PairPorts -join ', '))."
} else {
    $blockingHolders = @(Wait-PortsFree -Ports $PairPorts -PairFolders @($DbugRoot, $BugHubRoot) -Phase 'after stopping services')
    if ($blockingHolders.Count -gt 0) {
        Write-Host 'These loopback ports are still held by processes that are not provably ours, so they were NOT killed and nothing has been deleted:' -ForegroundColor Red
        Write-PortHolderReport -Holders $blockingHolders
        Remove-Item -LiteralPath $DeleteMarker -Force -ErrorAction SilentlyContinue
        Write-Host 'State now: this pair''s recorded services have been stopped, but its folders remain exactly where they were, and the delete marker has been removed.' -ForegroundColor Yellow
        Write-Host 'Next step: identify the holder from the report above (do not kill it blindly), then either retry this delete, or restart the pair with the installer/supervise if you want it back.'
        Write-Fatal 'A loopback port above is still busy (holder identified above). Nothing has been deleted.'
    }
    Write-Ok "No services are running on this pair's loopback ports ($($PairPorts -join ', '))."
}
# v2.4: services stopped and ports proved free - now the Orchestrator
# journal/owner are handled explicitly, before any folder is removed.
# Own files are removed; foreign files are preserved outside the tree
# and reported, never deleted and never mistaken for this pair's own.
Invoke-OrchestratorJournalOwnerCleanup -BugHubRoot $BugHubRoot -PairParent $PairParent
Write-HeartbeatDeleteRecord -PairParent $PairParent -Phase 'after'
# Port check passed: now the manifest may honestly be marked stopped.
$manifestNow = (Get-Date).ToUniversalTime().ToString('o')
Get-ChildItem -Path (Join-Path $DbugRoot 'workspace\sessions') -Recurse -Filter 'services_manifest.json' -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $m = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
        foreach ($e in $m.running_servers) {
            $e | Add-Member -NotePropertyName status -NotePropertyValue 'stopped' -Force
            $e | Add-Member -NotePropertyName stopped_at -NotePropertyValue $manifestNow -Force
            $e | Add-Member -NotePropertyName checked_at -NotePropertyValue $manifestNow -Force
        }
        $m | Add-Member -NotePropertyName running_servers_stopped_at -NotePropertyValue $manifestNow -Force
        [System.IO.File]::WriteAllText($_.FullName, ($m | ConvertTo-Json -Depth 8), (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "services_manifest.json running_servers marked stopped at ${manifestNow}: $($_.FullName)"
    } catch { Write-Warn "services_manifest.json unreadable ($($_.FullName)): $_" }
}

# 3. Delete the two folders, then verify - leftovers are named (B02).
foreach ($folderToDelete in @($DbugRoot, $BugHubRoot)) {
    if (Test-Path -LiteralPath $folderToDelete) {
        Remove-Item -LiteralPath $folderToDelete -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path -LiteralPath $folderToDelete) {
            Write-Warn "Still there after removal attempt: $folderToDelete"
        } else {
            Write-Ok "Deleted: $folderToDelete"
        }
    } else {
        Write-Info "Already gone: $folderToDelete"
    }
}

# 4. Prove the state is clean: folders gone and loopback ports free,
# with the same holder identification as before deletion (B01.6).
$leftovers = @()
foreach ($folderToDelete in @($DbugRoot, $BugHubRoot)) {
    if (Test-Path -LiteralPath $folderToDelete) {
        $leftovers += $folderToDelete
        Get-ChildItem -LiteralPath $folderToDelete -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 50 | ForEach-Object { $leftovers += $_.FullName }
    }
}
$blockingHolders = @()
if (-not $QuietPair) {
    $blockingHolders = @(Wait-PortsFree -Ports $PairPorts -PairFolders @($DbugRoot, $BugHubRoot) -Phase 'after deletion')
}
if ($leftovers.Count -gt 0) {
    Write-Host 'LEFTOVERS - these paths are still there:' -ForegroundColor Red
    foreach ($leftover in ($leftovers | Select-Object -Unique)) { Write-Host "  $leftover" -ForegroundColor Red }
    if ($blockingHolders.Count -gt 0) { Write-PortHolderReport -Holders $blockingHolders }
    Write-Fatal 'This pair was NOT fully deleted (see leftovers above; a file may be open or locked). Close anything using it, then run this delete again.'
}
if ($blockingHolders.Count -gt 0) {
    Write-Host 'Both folders are gone, but these loopback ports are still held by processes that are not provably ours, so they were NOT killed:' -ForegroundColor Red
    Write-PortHolderReport -Holders $blockingHolders
    Write-Fatal 'Folders deleted, but a port above is still busy. Identify the holder from the report before running the installer again.'
}
Write-Ok 'Done. Both folders are gone, verified, and no services are running on this pair''s loopback ports. A fresh installer run will start clean.'
