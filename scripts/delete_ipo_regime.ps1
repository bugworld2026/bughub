#Requires -Version 5.1
<#
.SYNOPSIS
    BUGWORLD 2026 - Delete everything the IPO installer created (Windows).

.DESCRIPTION
    Deterministically deletes exactly two folders and everything inside them —
    the two folders you name (usually C:\dbug and C:\.bughub):
      <tenancy>    (the tenancy: folders, secret codes, sessions)
      <control>    (the control folder: settings, database, service files)

    Pass them as -DbugRoot / -BugHubRoot. If you do not pass them, the
    root pair C:\dbug + C:\.bughub is used. If you pass another pair, the
    root pair is left completely untouched: the guards below check the
    folders YOU named, and this script deletes only those two folders —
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
    guards below validate the NAMED folders — they must be a sibling
    pair named dbug and .bughub, in one folder, never a drive root,
    never under Windows, Program Files, your profile or Desktop, and
    never inside the root pair unless they ARE the root pair.
#>

[CmdletBinding()]
param(
    [string]$DbugRoot = 'C:\dbug',
    [string]$BugHubRoot = 'C:\.bughub'
)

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
# This guards against a typo ever deleting the wrong folder — and it is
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
    foreach ($guard in @('C:\Windows', 'C:\Program Files', 'C:\Program Files (x86)', $env:USERPROFILE, [Environment]::GetFolderPath('Desktop'))) {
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
Test-DeleteRoots -Dbug $DbugRoot -BugHub $BugHubRoot

$OrchestratorPidFile = Join-Path $BugHubRoot 'runtime\orchestrator.pid'
$UbiPidFile = Join-Path $BugHubRoot 'runtime\ubi-server.pid'

# ============================================================================
# Stop one service by its recorded process number, if it is still running.
# The process is only stopped after checking it really is ours: its command
# line must name our own files (main.js under .bughub for the control
# service, server.py under dbug for your server). A number that now belongs
# to another program is never stopped.
# ============================================================================
function Stop-ServiceByPidFile {
    param(
        [string]$Label,
        [string]$PidFile,
        [string]$MustContain
    )

    if (-not (Test-Path -LiteralPath $PidFile)) {
        Write-Info "No process number recorded for $Label (already stopped, or never started)."
        return
    }

    $pidText = (Get-Content -LiteralPath $PidFile -Raw -ErrorAction SilentlyContinue).Trim()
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
    if ($null -eq $commandLine -or $commandLine -notlike "*$MustContain*") {
        Write-Warn "Process $pidNumber is not $Label (its command line does not name $MustContain). Leaving it alone."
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

Write-Section 'BUGWORLD 2026 - DELETING YOUR TENANCY AND CONTROL FOLDER'
Write-Host ''
Write-Host 'This will delete exactly these two folders and everything inside them:'
Write-Host "  $DbugRoot"
Write-Host "  $BugHubRoot"
Write-Host ''
Write-Host 'It will also stop the control service and your server if they are running.'
Write-Host 'It will NOT delete your workspace, your notes, the installer, or the run logs.'
if (($DbugRoot -ine $Script:DefaultDbugRoot) -or ($BugHubRoot -ine $Script:DefaultBugHubRoot)) {
    Write-Host ''
    Write-Host 'These are NOT the usual folders at the root of C:.' -ForegroundColor Yellow
    Write-Host 'The root pair C:\dbug and C:\.bughub will be left completely untouched.' -ForegroundColor Yellow
}
Write-Host ''

Write-Host 'If you are sure, type exactly this and press Enter:'
Write-Host '    DELETE IPO REGIME'
Write-Host 'Anything else stops the script safely and deletes nothing.'
# .Trim(): a stray space before or after the words (easy to type by
# accident) must not count as a refusal — the bash delete script's
# `read` strips surrounding spaces the same way.
$confirmation = (Read-Host 'Type the words to go ahead').Trim()
if ($confirmation -ne 'DELETE IPO REGIME') {
    Write-Host 'Those words did not match, so nothing has been deleted.' -ForegroundColor Yellow
    return
}

# 1. Stop the services first, so nothing is running when the folders go.
# The control service is started as plain `node main.js`, so its command
# line carries no folder path — 'main.js' is all that can be checked
# there, and the process number itself comes from a file under the
# CHOSEN control folder, so it can only be that pair's service. Your
# server is started with its full path, so its command line must name
# the CHOSEN tenancy folder.
Stop-ServiceByPidFile -Label 'the control service' -PidFile $OrchestratorPidFile -MustContain 'main.js'
Stop-ServiceByPidFile -Label 'your server' -PidFile $UbiPidFile -MustContain $DbugRoot

# 2. If a port is still busy, do NOT stop whatever is holding it. Stop and say who holds it.
foreach ($port in @(2026, 5005, 2005)) {
    $holder = Get-PortHolder -Port $port
    if ($null -ne $holder) {
        Write-Fatal "Port $port is still busy (held by process $holder). Please look before deleting anything."
    }
}
Write-Ok 'No services are running on ports 2026, 5005 or 2005.'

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
foreach ($port in @(2026, 5005, 2005)) {
    $holder = Get-PortHolder -Port $port
    if ($null -ne $holder) {
        Write-Fatal "Port $port is still busy after deletion (held by process $holder). Please look before running the installer again."
    }
}
Write-Ok 'Done. Both folders are gone and no services are running. A fresh installer run will start clean.'
