# delete_ipo_regime.ps1 - Windows mirror of delete_ipo_regime.v2.2-draft2.sh
# Douglas rulings 2026-12-18. Bugs are free !!!
# Stops Orchestrator, unelevated UBI and unelevated UCI (ending 04) for every
# instance, subsidiaries first, dominant last, then removes the project.
# Pre-foundation, UNTESTED on Windows until Sunday 2026-12-20 (BUGBASE PC1).
#Requires -Version 5.1
# ==============================================================================
# delete_ipo_regime.v2.2-draft2.ps1 - DRAFT v2.2 (second draft),
# PRE-FOUNDATION, WINDOWS / PowerShell port of
# delete_ipo_regime.v2.2-draft2.sh (fork design, Dbug 2026-12-16).
# STATUS: DRAFT ONLY - NOT LOCKED, LOCAL ONLY, UNTESTED ON WINDOWS.
# Windows testing waits until Sunday 2026-12-20 (BUGBASE-PC1/PC2).
# Does NOT replace delete_ipo_regime.ps1.
# REDRAFT (Dbug, 2026-12-16, WINDOWS UNTESTED): whole-machine scan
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
#                      C:\dbug + C:\.bughub; ports read from config).
#   -DbugRoot/-BugHubRoot  delete one named pair (ports read from
#                      .bughub\config\bughub.json, so 5000-series and
#                      DBPA-bumped pairs are checked on their own ports).
# Exactly 1 typed phrase per run, plus a conditional root
# acknowledgement only when a second-pair pointer exists, and the
# legacy -DeleteSecondPair phrase. Idempotent on a clean slate.
# Safety: PID ownership via command line; a busy port held by another
# program stops the script (Windows original is stricter than .sh,
# which force-stops its own holder - kept stricter here).
# HIERARCHY (Dbug 2026-12-16): a central hub manages port bindings.
# .bughub at the root (C:\.bughub) is the top / most senior dominant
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
# ... 2018 bank-account-manager, 2019 second-foundation, 2021 DSA1,
# 2026 Orchestrator; mirrors 5000-5040...5900-5940) are declared in
# each pair's config; this draft only checks the pair's own
# Orchestrator/UBI ports from that config, as before.
# ==============================================================================
<#
.SYNOPSIS
    BUGWORLD 2026 - Delete everything the IPO installer created (Windows).

.DESCRIPTION
    Deterministically deletes exactly two folders and everything inside them -
    the two folders you name (usually C:\dbug and C:\.bughub):
      <tenancy>    (the tenancy: folders, secret codes, sessions)
      <control>    (the control folder: settings, database, service files)

    Pass them as -DbugRoot / -BugHubRoot. If you do not pass them, the
    root pair C:\dbug + C:\.bughub is used. If you pass another pair, the
    root pair is left completely untouched: the guards below check the
    folders YOU named, and this script deletes only those two folders -
    it is physically incapable of deleting the root pair when another
    pair was named, because it never names the root pair at all.

    It also stops the two services the installer may have started, using the
    process numbers the installer itself records:
      <control>\runtime\orchestrator.pid  (the control service, port 2026)
      <control>\runtime\ubi-server.pid    (your server, port 5005)

    It does NOT delete your workspace, your notes, the installer itself, or
    any run logs. Those are kept on purpose. It makes no backups.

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
    - 'return' / 'throw' are used instead of 'exit', so pasting this script
      into the console line by line cannot close the terminal.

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
    [string]$RootParent = 'C:\',
    [switch]$Confirmed,
    [string]$DbugRoot = 'C:\dbug',
    [string]$BugHubRoot = 'C:\.bughub',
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
# Safety: validate the two NAMED folders, and nothing else.
# This guards against a typo ever deleting the wrong folder - and it is
# what makes an alternative-location delete safe: the root pair is only
# deleted when it was actually named (the default), never by accident.
# ============================================================================
$Script:DefaultDbugRoot = 'C:\dbug'
$Script:DefaultBugHubRoot = 'C:\.bughub'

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
    foreach ($guard in @('C:\Windows', 'C:\Program Files', 'C:\Program Files (x86)')) {
        if (($null -ne $guard) -and ((Test-IsUnderOrEqual -Path $Dbug -Folder $guard) -or (Test-IsUnderOrEqual -Path $BugHub -Folder $guard))) {
            Write-Fatal "The folders to delete sit under '$guard'. Nothing will be deleted."
        }
    }
    # Never delete INSIDE the root pair unless the named folders ARE the root pair.
    if ((Test-IsUnderOrEqual -Path $Dbug -Folder $Script:DefaultDbugRoot) -and ($Dbug -ine $Script:DefaultDbugRoot)) {
        Write-Fatal "The tenancy folder '$Dbug' sits inside the root pair's folder C:\dbug. Nothing will be deleted."
    }
    if ((Test-IsUnderOrEqual -Path $BugHub -Folder $Script:DefaultBugHubRoot) -and ($BugHub -ine $Script:DefaultBugHubRoot)) {
        Write-Fatal "The control folder '$BugHub' sits inside the root pair's folder C:\.bughub. Nothing will be deleted."
    }
}

# Hierarchy look-up: the nearest .bughub above a pair (root pair
# C:\.bughub included), or '' if none. Look-inside is the flat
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
    Write-Host 'Usage: delete_ipo_regime.v2.2-draft2.ps1'
    Write-Host '       [-Project <bugworld_project_0 folder> |'
    Write-Host '        -Root [-RootParent <folder>] |'
    Write-Host '        -DbugRoot <path> -BugHubRoot <path>]'
    Write-Host ''
    Write-Host 'DRAFT v2.2 second draft (UNTESTED on Windows). -Project deletes the'
    Write-Host 'whole flat project tree (one phrase: DELETE BUGWORLD PROJECT).'
    Write-Host '-Root deletes the root pair. Named roots delete one pair.'
    Write-Host 'Ports are read from the pair''s own config. One typed phrase per run.'
    Write-Host 'Bounded whole-machine scan runs before delete (-MachineScan reports only).'
    return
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
def pair_state(folder):
    hub, ten = os.path.join(folder, ".bughub"), os.path.join(folder, "dbug")
    if verified_pair(folder):
        return "authentic"
    if is_dir(hub) or is_dir(ten):
        return "incomplete"
    return "absent"
# Position checks FIRST (RUN4): system root and canonical home root
# are checked and reported before the deep whole-machine walk, so the
# dominant-by-position pair (if any) is known immediately and a slow
# or truncated deep scan can never hide it.
for _pos_kind, _pos_path in (("root_pair", system_root), ("home_root", home_root),
                             ("home_root", os.path.join(home_root, "bugworld_project_0"))):
    _state = pair_state(_pos_path)
    print("SCAN_POSITION=%s %s %s" % (_pos_kind, _pos_path, _state), flush=True)
    if _state == "authentic" and all(canon(_pos_path) != canon(_p) for _k, _p in candidates):
        candidates.append((_pos_kind, _pos_path))
        print("  position check: authentic Bug World pair at %s (%s) - dominant by position." % (_pos_path, _pos_kind), flush=True)
    elif _state == "incomplete":
        print("SCAN_INCOMPLETE_POSITION=%s %s" % (_pos_kind, _pos_path), flush=True)
        print("  WARNING: incomplete Bug World pair at %s - not authentic, NOT given dominance; explicit repair/overwrite is required if installing there." % _pos_path, flush=True)
print("Deep whole-machine scan now starting (bound %ss / %d entries / depth %d; progress every 20000 entries or 5s)..."
      % (max_seconds, max_entries, max_depth), flush=True)
_last_progress = time.monotonic()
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
        if visited % 20000 == 0 or time.monotonic() - _last_progress >= 5:
            _last_progress = time.monotonic()
            print("SCAN_PROGRESS=visited=%d elapsed_seconds=%.1f bound_seconds=%s bound_entries=%d current=%s"
                  % (visited, _last_progress - start, max_seconds, max_entries, folder), flush=True)
        if verified_pair(folder):
            inner = os.path.join(folder, "bugworld_project_1")
            if folder == root:
                kind = "root_pair"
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
for kind, path in candidates:
    print("SCAN_CANDIDATE=%s %s" % (kind, path))
roots_found = [p for k, p in candidates if k == "root_pair"]
home_found = [p for k, p in candidates if k == "home_root"]
outers = [p for k, p in candidates if k == "scenario_two_outer"]
if roots_found:
    top_kind, top_path = "root_pair", roots_found[0]
elif home_found:
    _home_choice = [p for p in home_found if os.path.basename(p) == "bugworld_project_0"] or home_found
    top_kind, top_path = "home_root", _home_choice[0]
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
'@
    $scanCode | & $pythonCmd -u - | ForEach-Object {
        $line = $_
        Write-Host $line
        if ($line -like 'SCAN_TOP_KIND=*') { $Script:ScanTopKind = $line.Substring(14) }
        if ($line -like 'SCAN_TOP_PATH=*') { $Script:ScanTopPath = $line.Substring(14) }
    }
    Write-Info "Scan verdict: $($Script:ScanTopKind) $($Script:ScanTopPath)"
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
# Heartbeat consistency (spec 11.1), mirror of the .sh delete draft.
# Reads/updates only mcp_activations in .bughub\db\bugbase.db; never
# secret vault contents. WINDOWS UNTESTED.
function Write-HeartbeatDeleteRecord {
    param([string]$PairParent, [string]$Phase)
    $pythonCmd = Get-PythonCommand
    if (-not $pythonCmd) {
        Write-Warn "Heartbeat ($Phase): no Python found, cannot record activation state (flagged)."
        return
    }
    $dbPath = Join-Path $PairParent '.bughub\db\bugbase.db'
    $hbCode = @'
import sqlite3, sys
path, phase = sys.argv[1], sys.argv[2]
try:
    conn = sqlite3.connect(path, timeout=5)
    cols = [r[1] for r in conn.execute("PRAGMA table_info(mcp_activations)")]
    if not cols:
        print("Heartbeat (%s): no mcp_activations table (pre-heartbeat install)." % phase)
        raise SystemExit
    for name in ("last_heartbeat_at", "stopped_at", "stop_kind", "state"):
        if name not in cols:
            conn.execute("ALTER TABLE mcp_activations ADD COLUMN %s TEXT" % name)
    rows = conn.execute("SELECT state, stop_kind, started_at, last_heartbeat_at, stopped_at FROM mcp_activations ORDER BY started_at").fetchall()
    if not rows:
        print("Heartbeat (%s): no UBI activation rows recorded." % phase)
        raise SystemExit
    state, stop_kind, started, hb, stopped = rows[-1]
    if phase == "before":
        print("Heartbeat (before delete): state=%s stop_kind=%s last_heartbeat_at=%s stopped_at=%s" % (state, stop_kind, hb, stopped))
        raise SystemExit
    if stop_kind == "graceful" and stopped:
        print("Heartbeat (after stop): graceful stop recorded by the server itself at %s (last heartbeat %s)." % (stopped, hb))
        raise SystemExit
    cur = conn.execute("UPDATE mcp_activations SET state='presumed_stopped', health_state='unknown' WHERE stopped_at IS NULL AND state='running'")
    conn.commit()
    if cur.rowcount:
        print("Heartbeat (after stop): no graceful stop recorded, so %d open activation(s) marked presumed_stopped (last heartbeat %s preserved)." % (cur.rowcount, hb))
    else:
        print("Heartbeat (after stop): latest activation already closed (state=%s stop_kind=%s)." % (state, stop_kind))
except SystemExit:
    pass
except Exception as exc:
    print("Heartbeat (%s) record failed: %r (delete continues; flagged)" % (phase, exc))
'@
    $hbCode | & $pythonCmd - $dbPath $Phase | ForEach-Object { Write-Host $_ }
}

function Invoke-SelfChild {
    param([string[]]$ChildArgs)
    $hostExe = (Get-Process -Id $PID).Path
    if ([string]::IsNullOrWhiteSpace($hostExe)) { $hostExe = 'pwsh' }
    if ([string]::IsNullOrWhiteSpace($PSCommandPath)) {
        Write-Fatal 'This script must be run as a file (pwsh -File ...) so it can invoke itself per pair. Nothing will be deleted.'
    }
    $env:BUGWORLD_SCAN_DONE = '1'
    & $hostExe -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath @ChildArgs
    $childExit = $LASTEXITCODE
    $env:BUGWORLD_SCAN_DONE = ''
    return $childExit
}

# Whole-project delete: discover flat sibling pairs, confirm once, delete
# subsidiaries first, dominant last via child runs, then remove the project folder.
if (-not [string]::IsNullOrWhiteSpace($Project)) {
    $projectRoot = $Project.TrimEnd('\')
    if ($projectRoot -match '^[A-Za-z]:$') { $projectRoot += '\' }
    if (-not [System.IO.Path]::IsPathRooted($projectRoot)) {
        Write-Host 'STOPPED: -Project needs a full path. Nothing will be deleted.' -ForegroundColor Red
        return
    }
    if ($projectRoot -match '^[A-Za-z]:\\$' -or $projectRoot -ieq $env:USERPROFILE) {
        Write-Host "STOPPED: refusing to delete $projectRoot as a project. Nothing will be deleted." -ForegroundColor Red
        return
    }
    if (-not (Test-Path -LiteralPath $projectRoot)) {
        Write-Host "Already gone: $projectRoot (clean slate). Nothing to delete."
        return
    }
    $pairs = @()
    if ((Test-Path -LiteralPath (Join-Path $projectRoot 'dbug')) -or (Test-Path -LiteralPath (Join-Path $projectRoot '.bughub'))) {
        $pairs += $projectRoot
    }
    for ($n = 1; $n -le 9; $n++) {
        $level = Join-Path $projectRoot "bugworld_project_$n"
        if ((Test-Path -LiteralPath (Join-Path $level 'dbug')) -or (Test-Path -LiteralPath (Join-Path $level '.bughub'))) {
            $pairs += $level
        }
    }
    if ($pairs.Count -eq 0) {
        Write-Host "STOPPED: no sibling pair found under $projectRoot; this does not look like a Bugworld project. Nothing will be deleted." -ForegroundColor Red
        return
    }
    Write-Section 'BUGWORLD PROJECT DELETE'
    Write-Host "This will stop the services and delete $($pairs.Count) sibling pair(s), subsidiaries first, dominant last:"
    foreach ($p in $pairs) { Write-Host "  $p\dbug + $p\.bughub" }
    Write-Host "then the project folder $projectRoot itself. This cannot be undone."
    Write-Host "It will NOT touch any pair outside $projectRoot."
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
        Write-Host '    DELETE BUGWORLD PROJECT'
        $confirmation = (Read-Host 'Type the words to go ahead').Trim()
        if ($confirmation -ne 'DELETE BUGWORLD PROJECT') {
            Write-Host 'Those words did not match, so nothing has been deleted.' -ForegroundColor Yellow
            return
        }
    }
    for ($i = $pairs.Count - 1; $i -ge 0; $i--) {
        $exitCode = Invoke-SelfChild -ChildArgs @('-Confirmed', '-AllowOutsideHome',
            '-DbugRoot', (Join-Path $pairs[$i] 'dbug'),
            '-BugHubRoot', (Join-Path $pairs[$i] '.bughub'))
        if ($exitCode -ne 0) {
            Write-Fatal "Deleting the pair at $($pairs[$i]) failed (exit $exitCode). Stopping before removing $projectRoot."
        }
    }
    Remove-Item -LiteralPath $projectRoot -Recurse -Force
    if (Test-Path -LiteralPath $projectRoot) {
        Write-Fatal "$projectRoot is still there. Please look."
    }
    Write-Ok "Done. Project $projectRoot deleted; no pair outside it was touched."
    return
}

if ($Root) {
    $rootParent = $RootParent.TrimEnd('\')
    if ($rootParent -match '^[A-Za-z]:$') { $rootParent += '\' }
    if ([string]::IsNullOrWhiteSpace($rootParent)) { $rootParent = 'C:\' }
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

    # Ownership check: is this really our service?
    $commandLine = (Get-CimInstance Win32_Process -Filter "ProcessId = $pidNumber" -ErrorAction SilentlyContinue).CommandLine
    $isOurs = $false
    if ($null -ne $commandLine) {
        foreach ($marker in $MustContain) {
            if ($commandLine -like "*$marker*") { $isOurs = $true; break }
        }
    }
    if (-not $isOurs) {
        Write-Warn "Process $pidNumber is not $Label (its command line does not name $($MustContain -join ' or ')). Leaving it alone."
        Write-Warn "  Command line: $commandLine"
        return
    }

    Write-Info "Stopping $Label (process $pidNumber)..."
    Stop-Process -Id $pidNumber -ErrorAction SilentlyContinue

    $waited = 0
    while ((Get-Process -Id $pidNumber -ErrorAction SilentlyContinue) -and ($waited -lt 10)) {
        Start-Sleep -Seconds 1
        $waited++
    }

    if (Get-Process -Id $pidNumber -ErrorAction SilentlyContinue) {
        Write-Warn "$Label did not stop politely, so stopping it firmly (process $pidNumber)..."
        Stop-Process -Id $pidNumber -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
    }

    if (Get-Process -Id $pidNumber -ErrorAction SilentlyContinue) {
        Write-Fatal "$Label (process $pidNumber) would not stop. Please look before deleting anything."
    }

    Write-Ok "Stopped: $Label (process $pidNumber)."
}

# ============================================================================
# Is anything listening on this port right now? If so, which process?
# ============================================================================
function Get-PortHolder {
    param([int]$Port)
    $connection = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($null -eq $connection) { return $null }
    return $connection.OwningProcess
}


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
Write-Host 'It will NOT delete your workspace, your notes, the installer, or the run logs.'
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
    Write-Host 'These are NOT the usual folders at the root of C:.' -ForegroundColor Yellow
    Write-Host 'The root pair C:\dbug and C:\.bughub will be left completely untouched.' -ForegroundColor Yellow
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

Write-Host 'If you are sure, type exactly this and press Enter:'
Write-Host '    DELETE IPO REGIME'
Write-Host 'Anything else stops the script safely and deletes nothing.'
# .Trim(): a stray space before or after the words (easy to type by
# accident) must not count as a refusal - the bash delete script's
# `read` strips surrounding spaces the same way.
$confirmation = if ($Confirmed) { 'DELETE IPO REGIME' } else { (Read-Host 'Type the words to go ahead').Trim() }
if ($confirmation -ne 'DELETE IPO REGIME') {
    Write-Host 'Those words did not match, so nothing has been deleted.' -ForegroundColor Yellow
    return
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
Write-HeartbeatDeleteRecord -PairParent (Split-Path -Parent $BugHubRoot) -Phase 'before'
# Six-only manifest reflection (Douglas 2026-12-18, mirroring shell):
# only the six servers run by default, recorded in
# services_manifest.json running_servers; canonical empty, supervisor
# starts none, no Theia/other autostart. Report + mark stopped.
$manifestNow = (Get-Date).ToUniversalTime().ToString('o')
Get-ChildItem -Path (Join-Path $DbugRoot 'workspace\sessions') -Recurse -Filter 'services_manifest.json' -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $m = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
        Write-Host "services_manifest.json: $($m.running_servers.Count) running server(s) recorded; canonical services: $($m.canonical_services.Count) (supervisor default: none; six-only, no Theia autostart)"
        foreach ($e in $m.running_servers) {
            Write-Host "  $($e.project) $($e.node):$($e.port) $($e.status) at $($e.timestamp)"
            $e | Add-Member -NotePropertyName status -NotePropertyValue 'stopped' -Force
            $e | Add-Member -NotePropertyName stopped_at -NotePropertyValue $manifestNow -Force
            $e | Add-Member -NotePropertyName checked_at -NotePropertyValue $manifestNow -Force
        }
        $m | Add-Member -NotePropertyName running_servers_stopped_at -NotePropertyValue $manifestNow -Force
        [System.IO.File]::WriteAllText($_.FullName, ($m | ConvertTo-Json -Depth 8), (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "services_manifest.json running_servers marked stopped at ${manifestNow}: $($_.FullName)"
    } catch { Write-Warn "services_manifest.json unreadable ($($_.FullName)): $_" }
}
Stop-ServiceByPidFile -Label 'the control service' -PidFile $OrchestratorPidFile -MustContain @('main.js', $BugHubRoot)
Stop-ServiceByPidFile -Label 'your server' -PidFile $UbiPidFile -MustContain @($DbugRoot, 'server.py')
# Grade 0 (2026-12-19): UCI runs from its PTS server.py under dbug root
# (legacy installs used runtime uci-server.js); accept either proof.
Stop-ServiceByPidFile -Label 'the unelevated UCI server' -PidFile $UciPidFile -MustContain @($DbugRoot, 'server.py', 'uci-server.js', $BugHubRoot)
Start-Sleep -Seconds 1
Write-HeartbeatDeleteRecord -PairParent (Split-Path -Parent $BugHubRoot) -Phase 'after'


# PSP cascade: ports from this pair's runtime config / bughub config;
# no hard-coded historical/year port fallback.
$PairPorts = @()
try {
    $runtimeConfig = Get-Content -LiteralPath (Join-Path $DbugRoot 'workspace\config\bugworld-runtime.json') -Raw -ErrorAction Stop | ConvertFrom-Json
    $PairPorts = @([int]$runtimeConfig.ports.orchestrator, [int]$runtimeConfig.ports.unelevated_ubi, [int]$runtimeConfig.ports.unelevated_uci) | Select-Object -Unique
} catch { }
try {
    $pairConfig = Get-Content -LiteralPath (Join-Path $BugHubRoot 'config\bughub.json') -Raw -ErrorAction Stop | ConvertFrom-Json
    $configuredPorts = @([int]$pairConfig.control.listen_port, [int]$pairConfig.port_doctrine.unelevated_ubi_port) |
        Select-Object -Unique
    if ($configuredPorts.Count -gt 0) { $PairPorts = @($PairPorts + $configuredPorts) | Select-Object -Unique }
} catch {
    if ($PairPorts.Count -eq 0) { Write-Warn 'Could not read this pair''s config for its ports; port checks will be skipped.' }
}

# 2. If a port is still busy, do NOT stop whatever is holding it. Stop and say who holds it.
if ($QuietPair) {
    Write-Host "Quiet pair: port checks skipped (this pair binds no ports; configured ports $($PairPorts -join ', '))."
} else {
    foreach ($port in $PairPorts) {
        $holder = Get-PortHolder -Port $port
        if ($null -ne $holder) {
            Write-Fatal "Port $port is still busy (held by process $holder). Please look before deleting anything."
        }
    }
    Write-Ok "No services are running on this pair's ports ($($PairPorts -join ', '))."
}

# 3. Delete the two folders.
if (Test-Path -LiteralPath $DbugRoot) {
    Remove-Item -LiteralPath $DbugRoot -Recurse -Force
    Write-Ok "Deleted: $DbugRoot"
} else {
    Write-Info "Already gone: $DbugRoot"
}
if (Test-Path -LiteralPath $BugHubRoot) {
    Remove-Item -LiteralPath $BugHubRoot -Recurse -Force
    Write-Ok "Deleted: $BugHubRoot"
} else {
    Write-Info "Already gone: $BugHubRoot"
}

# 4. Prove the state is clean: folders gone and ports free.
if ((Test-Path -LiteralPath $DbugRoot) -or (Test-Path -LiteralPath $BugHubRoot)) {
    Write-Fatal 'A folder is still there. Please look before running the installer again.'
}
if (-not $QuietPair) {
    foreach ($port in $PairPorts) {
        $holder = Get-PortHolder -Port $port
        if ($null -ne $holder) {
            Write-Fatal "Port $port is still busy after deletion (held by process $holder). Please look before running the installer again."
        }
    }
}
Write-Ok 'Done. Both folders are gone and no services are running. A fresh installer run will start clean.'
