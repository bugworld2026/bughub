#!/usr/bin/env bash
# ==============================================================================
# delete_ipo_regime.v2.2-draft2.sh — DRAFT v2.2 (second draft), PRE-FOUNDATION
# ==============================================================================
# Matching delete for initialize_ipo_regime.v2.2-draft2.sh (fork design,
# Dbug 2026-12-16). LOCAL DRAFT ONLY; originals untouched.
# REDRAFT (Dbug, 2026-12-16): whole-machine scan BEFORE delete for the
# top of the hierarchy / port-leasing authority (root pair outranks;
# else verified scenario-two outer, contents + exactly
# bugworld_project_1 marker; bounded, documented exclusions — see
# machine_scan). Scenario two minimum two embedded instances.
# Heartbeat consistency: before stopping a pair, report its unelevated
# UBI activation/heartbeat state from bugbase.db (never the secret
# vault); after stopping, record graceful stop if the server recorded
# it, otherwise mark presumed_stopped (last heartbeat preserved,
# certainty never claimed) in bugbase.db and in this log before the
# folders are removed.
#   --project <folder>  delete a whole bugworld_project_0 tree (flat sibling projects inside)
#                       (all pairs, deepest first; one typed phrase
#                       DELETE BUGWORLD PROJECT). Renamed first folder OK.
#   --root [--root-parent <folder>]  delete the root pair (2026/2005 era;
#                       ports read from config). Root deletion warning if
#                       a project pointer is present.
#   --dbug-root/--bughub-root  delete one named pair (ports read from
#                       .bughub/config/bughub.json, so 5000-series and
#                       DBPA-bumped pairs are checked on their own ports).
# Questions: exactly 1 typed phrase per run (plus a conditional root
# acknowledgement only when a pointer exists). Idempotent on clean slate.
#
# HIERARCHY (Dbug, 2026-12-16): one central hub manages port bindings;
# root .bughub = most senior dominant, otherwise the top project
# folder Orchestrator is dominant, subsidiaries defer up, dominant
# leases/releases ports. Delete order is deepest subsidiary first,
# dominant last. --hierarchy-check reports the declared/observed
# hierarchy and deletes nothing. FLAGGED: no protocol yet to notify an
# external dominant or update its manifest when a subsidiary project
# is deleted, nor to release leases held in a dominant's bugbase.db
# for pairs outside the deleted tree — this script warns instead.
#
# SIX-ONLY (Douglas ruling 2026-12-18): only the six servers run by
# default (Orchestrator + unelevated UCI + unelevated UBI per
# instance, pinging their bosses), recorded in services_manifest.json
# running_servers with timestamp/activated-running status; canonical
# services empty, supervisor starts none, nothing else autostarts on
# VM restart (explicitly not Theia). This delete script reflects
# that: it reports the manifest running_servers, stops exactly those
# servers, marks them stopped in the manifest before folder removal,
# and disables any supervise units for this pair so nothing
# autostarts after deletion.
# ==============================================================================
# ==============================================================================
# delete_ipo_regime.v2.2-draft.sh — DRAFT v2.2, PRE-FOUNDATION
# ==============================================================================
# STATUS: DRAFT ONLY — NOT LOCKED. Version 2.2 is scoped to Bugworld 2026;
# documentation hard-lock is planned for 2026-12-22 (Dbug, 2026-12-16).
# Matching delete script for initialize_ipo_regime.v2.2-draft.sh. As Dbug
# expected, it is little different from the tested delete script: the same
# exact-path guards, PID ownership checks, port checks and confirmation
# phrase, extended only for the optional second sibling pair.
#
# SECOND PAIR SAFETY:
#   * The second pair is NEVER deleted by accident. It is deleted only with
#     --delete-second-pair (plus its own typed phrase DELETE SECOND PAIR,
#     then the usual DELETE IPO REGIME in the child run), or on its own
#     with --second-pair-only --second-pair-parent <folder>.
#   * Its location comes from --second-pair-parent, or from the root pair's
#     pointer file (.bughub/config/second-pair-pointer.json — OPEN-V22-2
#     draft default in the installer).
#   * Deleting the ROOT pair while a pointer exists is possible but NOT
#     RECOMMENDED / non-standard (the chosen location may then be unknown),
#     so this script warns in plain words and requires the extra typed
#     acknowledgement: DELETE ROOT PAIR ANYWAY
#   * A quiet second pair binds no ports, so its child delete run skips the
#     port-busy checks (--quiet-pair, internal) but still stops only PIDs
#     proven to belong to that pair.
# Idempotent on a clean slate, as before: already-gone folders are reported
# and the run still succeeds (confirmation phrase still required).
# ==============================================================================
# delete_ipo_regime.sh — deterministically delete everything the IPO installer created.
# LIVE 2026-12-10, approved by Douglas. Promoted from delete_ipo_regime_safe_DRAFT.sh
# (drafted 2026-12-09 by admin-m from admin-p's review of the old live script).
# At promotion the exact-path guards were restored and the ss/netstat tool check
# was added; the header now claims only what the script actually does.
# Differences from the old live script:
#   1. PID check: before killing, confirm /proc/$pid/cmdline or cwd belongs
#      to our tenancy (see pid_is_ours). A stale PID file after a reboot must
#      NEVER kill an unrelated process. If it does not match, skip it.
#   2. No blanket fuser -k: a busy port is listed (ss -ltnp) and the script
#      stops with "look before deleting", unless the holder passes
#      pid_is_ours — only then is it killed.
#   3. _confirmation="" before read, so set -u cannot trip on end-of-input.
#   4. port_busy captures ss output into a variable first (no pipefail/SIGPIPE).
#   5. Wording: "workspace outside dbug" — $HOME/workspace is kept;
#      $HOME/dbug/workspace (sessions, profile, identity) IS deleted.
#   6. Optional archive step (OFF by default, --archive flag only):
#      copies .bughub/logs and each session's config into its OWN
#      subfolder under workspace/tools/sh/archive-... — logs and config
#      only, NEVER the .secrets vault. If any copy fails, stop before
#      deleting. NOTE: this conflicts with the standing rule "do not
#      make backups except the script itself and the logs" — Douglas must
#      rule on it before this step is ever switched on.
#   7. port_holder_pid failure cannot kill the script silently:
#      its result is read with "|| true", so an invisible holder prints
#      the STOPPED message instead of exiting without explanation.
#   8. Tool check at the top: stop if neither ss nor netstat exists,
#      so port_busy can never report a port as free for lack of a tool.
#   9. The cwd match includes the folder itself ($HOME/dbug and
#      $HOME/.bughub), not only things inside them. (--dry-run and
#      the /proc exe check were described in the draft header but are NOT
#      in this file, so they are not claimed here.)
# INSTALL LOCATION (Douglas, 2026-12-10): the folders to delete are the
# ones named by --dbug-root / --bughub-root (defaults the usual pair).
# The guards below validate the NAMED folders — a sibling pair named
# dbug and .bughub under $HOME, never inside the usual pair unless
# they ARE the usual pair. A delete of another pair leaves the usual
# pair completely untouched: this script deletes only the two folders
# it was given, and never names the usual pair at all. The process check
# (pid_is_ours) now uses the NAMED folders too, not the usual ones.
# Deletes exactly two folders and everything inside them (the ones named):
#   <tenancy>      (the tenancy — usually $HOME/dbug)
#   <control>      (the control folder — usually $HOME/.bughub)
# It does NOT delete the workspace outside dbug (the workspace folder
# beside the tenancy, usually $HOME/workspace), your notes, the
# installer, or the run logs in workspace/tools/sh/.
set -euo pipefail

DBUG_ROOT="$HOME/dbug"
BUGHUB_ROOT="$HOME/.bughub"
SECOND_PAIR_PARENT=""
DELETE_SECOND_PAIR=false
SECOND_PAIR_ONLY=false
QUIET_PAIR=false
ALLOW_OUTSIDE_HOME=false
PROJECT_ROOT=""
ROOT_MODE=false
ROOT_PARENT="/"
CONFIRMED=false
HIERARCHY_CHECK=false
MACHINE_SCAN_ONLY=false
SCAN_TOP_KIND=""
SCAN_TOP_PATH=""
SCAN_TRUNCATED=false
SCAN_ERROR=""
SCAN_CANDIDATES=""
SCAN_INCOMPLETE=""
SCAN_EMPTY_WRAPPERS=""
TARGET_GIVEN=false
DISCOVERY_DONE=false

usage() {
    cat <<'EOF_USAGE'
Usage: delete_ipo_regime.v2.2-draft2.sh
       [--project <bugworld_project_0 folder> |
        --root [--root-parent <folder>] |
        --dbug-root <path> --bughub-root <path>]

DRAFT v2.2 second draft. --project deletes the whole flat project
tree (one phrase: DELETE BUGWORLD PROJECT). --root deletes the root
pair. Named roots delete one pair. Ports are read from the pair's own
config. Exactly one typed phrase per run. A bounded whole-machine
scan runs before any delete (root pair outranks; else verified
scenario-two outer by contents + bugworld_project_1 marker) and
reports the top / port-leasing authority and the delete extent.
--machine-scan reports the scan only. An empty leftover
bugworld_project_0..9 wrapper (only empty bugworld_project_N folders
inside) is recognised and can be removed under DELETE BUGWORLD
PROJECT; any file inside disqualifies it. --hierarchy-check (with
--project, --root or named roots) reports the dominant/subsidiary
hierarchy and deletes nothing.
EOF_USAGE
}

while [ $# -gt 0 ]; do
    case "$1" in
        --project)     PROJECT_ROOT="$2"; TARGET_GIVEN=true; shift 2 ;;
        --root)        ROOT_MODE=true; TARGET_GIVEN=true; shift ;;
        --root-parent) ROOT_PARENT="$2"; ROOT_MODE=true; TARGET_GIVEN=true; shift 2 ;;
        --confirmed)   CONFIRMED=true; shift ;;
        --hierarchy-check) HIERARCHY_CHECK=true; shift ;;
        --machine-scan) MACHINE_SCAN_ONLY=true; shift ;;
        --scan-root) BUGWORLD_SCAN_ROOTS="${BUGWORLD_SCAN_ROOTS:+$BUGWORLD_SCAN_ROOTS:}$2"; export BUGWORLD_SCAN_ROOTS; shift 2 ;;
        --dbug-root)   DBUG_ROOT="$2"; ALLOW_OUTSIDE_HOME=true; TARGET_GIVEN=true; shift 2 ;;
        --bughub-root) BUGHUB_ROOT="$2"; TARGET_GIVEN=true; shift 2 ;;
        --second-pair-parent) SECOND_PAIR_PARENT="$2"; TARGET_GIVEN=true; shift 2 ;;
        --delete-second-pair) DELETE_SECOND_PAIR=true; shift ;;
        --second-pair-only) SECOND_PAIR_ONLY=true; DELETE_SECOND_PAIR=true; shift ;;
        --quiet-pair) QUIET_PAIR=true; shift ;;
        --allow-outside-home) ALLOW_OUTSIDE_HOME=true; shift ;;
        --help|-h)     usage; exit 0 ;;
        *)             echo "STOPPED: I don't recognise the option '$1'. The options are --project, --root, --root-parent, --dbug-root and --bughub-root, or --help. Nothing will be deleted."; exit 1 ;;
    esac
done

if [ "$ROOT_MODE" = "true" ]; then
    ROOT_PARENT="${ROOT_PARENT%/}"; [ -n "$ROOT_PARENT" ] || ROOT_PARENT="/"
    if [ "$ROOT_PARENT" = "/" ]; then DBUG_ROOT="/dbug"; BUGHUB_ROOT="/.bughub";
    else DBUG_ROOT="$ROOT_PARENT/dbug"; BUGHUB_ROOT="$ROOT_PARENT/.bughub"; fi
    ALLOW_OUTSIDE_HOME=true
fi

# --- Hierarchy helpers (structural, name-independent) -------------------
pair_at() { [ -d "$1/.bughub" ] || [ -d "$1/dbug" ]; }
# Option B (Dbug ruling 2026-12-21): the authoritative runtime config
# lives at dbug/workspace/sessions/<GUID_BA>/<ENV>/config/
# bugworld_runtime.json (JSON snake_case / JS hyphens naming ruling
# 2026-12-21); there is no dbug/workspace/config in new installs.
# Delete must still remove old installs (PC1 and live pairs made by
# the old build), so the pre-rename bugworld-runtime.json name and
# the old workspace/config location are read-only fallbacks here.
# Selection among sessions:
# Orchestrator-port match against .bughub/config/bughub.json first,
# then newest (a repair writes a fresh session). Parity with
# find_runtime_config in initialize_ipo_regime.v2.2-draft2.sh / .ps1.
find_runtime_config() {
    # find_runtime_config <workspace> -> path or empty
    python3 - "$1" <<'EOF_FIND_RUNTIME'
import glob, json, os, sys
ws = sys.argv[1]
pair = os.path.dirname(os.path.dirname(ws))
orch = 0
try:
    orch = int(json.load(open(os.path.join(
        pair, ".bughub/config/bughub.json")))["control"]["listen_port"])
except Exception:
    pass
cands = []
# New name first; pre-rename bugworld-runtime.json = legacy fallback.
for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
    for path in glob.glob(os.path.join(ws, "sessions", "*", "*", "config",
                                       _name)):
        try:
            cands.append((path, json.load(open(path, encoding="utf-8"))))
        except Exception:
            pass
if cands:
    cands.sort(key=lambda item: os.path.getmtime(item[0]))
    if orch:
        for path, data in reversed(cands):  # newest port match wins
            if int((data.get("ports") or {}).get("orchestrator") or 0) == orch:
                print(path); raise SystemExit
    print(cands[-1][0]); raise SystemExit
# Legacy pre-Option-B location + pre-rename name (read-only).
legacy = os.path.join(ws, "config", "bugworld-runtime.json")
if os.path.isfile(legacy):
    print(legacy)
EOF_FIND_RUNTIME
}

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

# RUN16 PREP #2 (2026-12-21): provably-empty leftover wrapper - a
# bugworld_project_0..9 folder whose entire contents are only empty
# bugworld_project_N subfolders (or nothing at all). Any file,
# symlink or other-named folder anywhere inside disqualifies it;
# errors fail closed. A folder merely named bugworld_project_0
# holding user files is therefore never removed by this path.
is_empty_bugworld_wrapper() {
    python3 - "$1" <<'EOF_EMPTY_WRAPPER'
import os, sys
def is_project_leaf(name):
    return (name.startswith("bugworld_project_")
            and len(name) == len("bugworld_project_") + 1
            and name[-1].isdigit())
def is_empty(folder, depth=0):
    if depth > 12 or not is_project_leaf(os.path.basename(folder)):
        return False
    if os.path.islink(folder) or not os.path.isdir(folder):
        return False
    try:
        with os.scandir(folder) as it:
            for entry in it:
                if entry.is_symlink() or not entry.is_dir(follow_symlinks=False):
                    return False
                if not is_project_leaf(entry.name):
                    return False
                if not is_empty(os.path.join(folder, entry.name), depth + 1):
                    return False
    except OSError:
        return False
    return True
sys.exit(0 if is_empty(sys.argv[1]) else 1)
EOF_EMPTY_WRAPPER
}

# Remove one provably-empty leftover wrapper, and only that folder,
# after the usual typed confirmation. Emptiness is re-verified
# immediately before removal; folders go deepest-first via rmdir
# (never rm -rf), and removal is verified gone.
delete_empty_wrapper() {
    local _root="$1"
    echo ""
    echo "EMPTY LEFTOVER BUGWORLD WRAPPER"
    echo "$_root is an empty leftover Bugworld wrapper."
    echo "It holds no dbug/.bughub pair, no servers and no files - only empty bugworld_project_N folders:"
    local _subs
    _subs="$(find "$_root" -mindepth 1 -type d 2>/dev/null | sort)"
    if [ -z "$_subs" ]; then
        echo "  (completely empty)"
    else
        printf '%s\n' "$_subs" | while read -r _sub; do echo "  $_sub"; done
    fi
    echo "It is not a top / port-leasing authority and holds no ports."
    echo "Removing it deletes only those empty folders. Nothing outside it will be touched."
    run_machine_scan
    scan_extent_note "$_root"
    if [ "$MACHINE_SCAN_ONLY" = "true" ]; then
        echo "Machine scan complete. Nothing has been deleted."
        return 0
    fi
    if [ "$HIERARCHY_CHECK" = "true" ]; then
        echo "Hierarchy check complete. Nothing has been deleted."
        return 0
    fi
    if [ "$CONFIRMED" != "true" ]; then
        printf 'If you are sure, type exactly this and press Enter:\n'
        if ! confirm_typed_phrase "DELETE BUGWORLD PROJECT"; then
            echo "Those words did not match after 3 attempts, so nothing has been deleted."
            exit 1
        fi
    fi
    if ! is_empty_bugworld_wrapper "$_root"; then
        echo "STOPPED: $_root is no longer a provably empty leftover wrapper (something was added, or it cannot be read), so nothing has been deleted. Inspect it and remove it by hand only if you are sure."
        exit 1
    fi
    if ! find "$_root" -depth -type d -exec rmdir -- {} + 2>/dev/null; then
        if [ -e "$_root" ]; then
            echo "STOPPED: removing the empty wrapper $_root failed; it has NOT been verified gone. Inspect what remains and retry exactly: delete_ipo_regime.v2.2-draft2.sh --project $_root"
            exit 1
        fi
    fi
    if [ -e "$_root" ]; then
        echo "STOPPED: empty wrapper $_root is still there after removal, so it has NOT been verified gone. Inspect what remains before retrying."
        exit 1
    fi
    echo "Done. Empty leftover wrapper $_root deleted and verified gone; no pair, server or file was inside it, and nothing outside it was touched."
    return 0
}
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
list_subsidiaries() {
    local _top="$1" _n=1
    while [ "$_n" -le 9 ]; do
        if pair_at "$_top/bugworld_project_$_n"; then
            printf '%s\n' "$_top/bugworld_project_$_n"
        fi
        _n=$((_n + 1))
    done
}
# Declared hierarchy of the pair in folder $1, from its bughub.json.
declared_hierarchy() {
    python3 - "$1/.bughub/config/bughub.json" <<'EOF_DECLHIER' 2>/dev/null || true
import json, sys
try:
    h = json.load(open(sys.argv[1])).get("hierarchy") or {}
    print("%s rank=%s dominant=%s" % (h.get("role", "?"), h.get("seniority_rank", "?"),
                                      h.get("dominant_bughub_root", "?")))
except Exception:
    print("not declared (pre-hierarchy install)")
EOF_DECLHIER
}
hierarchy_report() {
    local _own_parent="${1%/}" _above _subs
    if [ "$_own_parent" = "/" ]; then _above=""; else _above="$(find_senior_above "$(dirname "$_own_parent")")"; fi
    _subs="$(list_subsidiaries "$_own_parent")"
    echo "Hierarchy for pair at $_own_parent: declared $(declared_hierarchy "$_own_parent")"
    if [ -n "$_above" ]; then
        echo "  look-up: senior pair above at $_above — the dominant central hub is above; this pair is a subsidiary."
    else
        echo "  look-up: no senior pair above — this pair is the most senior dominant (central hub)."
    fi
    if [ -n "$_subs" ]; then
        echo "  look-down: subsidiary pair(s) flat inside:"
        printf '%s\n' "$_subs" | while read -r _sub; do echo "    $_sub"; done
    else
        echo "  look-down: no flat subsidiary pairs inside."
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
# B09: browser/editor cache trees (RUN7). Blind crawl only; position
# checks and explicit --project paths are never excluded.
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
    """Return candidate kind for folder, or None. Contents, not name.
    B02: a nested/renamed scenario-two outer is never mislabelled
    root_pair merely for sitting at a scan root."""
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
# RUN16 PREP #2 (2026-12-21): an empty leftover Bugworld wrapper is a
# bugworld_project_0..9 folder at a shallow position whose ENTIRE
# contents are only empty bugworld_project_N subfolders (or nothing).
# It holds no pair, no servers and no files, so it is NOT a candidate
# and never a top / port-leasing authority; it is reported separately
# (SCAN_EMPTY_WRAPPER) so delete can offer to remove it under the
# usual typed confirmation. Any file, symlink or other-named folder
# anywhere inside disqualifies it (fail closed, nothing removed).
empty_wrappers = []
def _is_project_leaf(name):
    return (name.startswith("bugworld_project_")
            and len(name) == len("bugworld_project_") + 1
            and name[-1].isdigit())
def is_empty_wrapper(folder, _depth=0):
    if _depth > 12 or not _is_project_leaf(os.path.basename(folder)):
        return False
    if not is_dir(folder):
        return False
    try:
        with os.scandir(folder) as _it:
            for _entry in _it:
                if _entry.is_symlink() or not _entry.is_dir(follow_symlinks=False):
                    return False
                if not _is_project_leaf(_entry.name):
                    return False
                if not is_empty_wrapper(os.path.join(folder, _entry.name), _depth + 1):
                    return False
    except OSError:
        return False
    return True
def _record_empty_wrapper(_path):
    if not is_empty_wrapper(_path):
        return
    _c = canon(_path)
    for _existing in empty_wrappers:
        _ec = canon(_existing)
        if _c == _ec or _c.startswith(_ec + os.sep):
            return
    empty_wrappers.append(_path)
    print("SCAN_EMPTY_WRAPPER=%s" % _path, flush=True)
    print("  position check: empty leftover Bugworld wrapper at %s (only empty bugworld_project_N folders inside; no pair, no servers, no files) - not a top / port-leasing authority." % _path, flush=True)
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
        _record_empty_wrapper(_proj)
        _nested = os.path.join(_proj, "bugworld_project_%d" % _i)
        _shallow_checked += 1
        _record_position("shallow_nested", _nested, _always=False)
        _record_empty_wrapper(_nested)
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
    _home_choice = [p for p in home_found if os.path.basename(p) == "bugworld_project_0"] or home_found
    top_kind, top_path = "home_root", _home_choice[0]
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
EOF_MACHINE_SCAN
}

run_machine_scan() {
    if [ "${BUGWORLD_SCAN_DONE:-}" = "1" ]; then
        echo "Machine scan: skipped in child delete run (parent scanned before delete)."
        return 0
    fi
    echo ""
    echo "WHOLE-MACHINE SCAN - TOP OF HIERARCHY / PORT-LEASING AUTHORITY (before delete)"
    local _scan_out
    local _scan_file
    _scan_file="$(mktemp)"
    machine_scan | tee "$_scan_file"
    _scan_out="$(cat "$_scan_file")"
    rm -f "$_scan_file"  # output already streamed live by tee (RUN4)
    SCAN_TOP_KIND="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_TOP_KIND=//p' | tail -1)"
    SCAN_TOP_PATH="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_TOP_PATH=//p' | tail -1)"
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
    SCAN_CANDIDATES="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_CANDIDATE=//p')"
    SCAN_INCOMPLETE="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_INCOMPLETE_POSITION=//p')"
    SCAN_EMPTY_WRAPPERS="$(printf '%s\n' "$_scan_out" | sed -n 's/^SCAN_EMPTY_WRAPPER=//p')"
    case "$SCAN_TOP_KIND" in
        root_pair) echo "Scan verdict: root pair at $SCAN_TOP_PATH is the top / port-leasing authority (root position)." ;;
        home_root) echo "Scan verdict: home-root pair/project at $SCAN_TOP_PATH is the top / port-leasing authority (home-root position)." ;;
        scenario_two_outer) echo "Scan verdict: scenario-two outer at $SCAN_TOP_PATH is the top / port-leasing authority." ;;
        ambiguous_multiple) echo "WARNING: scan verdict: multiple scenario-two outers, no root pair — authority ambiguous; deleting one top will not settle it." ;;
        legacy_single_pair) echo "Scan verdict: authentic legacy single pair at $SCAN_TOP_PATH found by the shallow position checks." ;;
        unknown_scan_error) echo "WARNING: scan verdict: UNKNOWN - the deep scan stopped early ($SCAN_ERROR) and no shallow install was proven. This is not proof that no install exists. Give --project <folder> to delete a known project." ;;
        unknown_truncated) if [ -n "$SCAN_ERROR" ]; then echo "WARNING: scan verdict: UNKNOWN - the deep scan stopped early ($SCAN_ERROR) and no shallow install was proven. This is not proof that no install exists. Give --project <folder> to delete a known project."; else echo "WARNING: scan verdict: UNKNOWN beyond the scan bound (truncated) - not proof that no install exists. Give --project <folder> to delete a known project."; fi ;;
        none) echo "Scan verdict: no existing top found (scan completed within its bound)." ;;
        *) echo "WARNING: scan verdict: UNKNOWN ($SCAN_TOP_KIND) - no dominance is claimed." ;;
    esac
}

# Report how the delete target $1 relates to the scanned top.
scan_extent_note() {
    local _target="${1%/}"
    if [ "${BUGWORLD_SCAN_DONE:-}" = "1" ]; then
        echo "Delete extent: child run under the parent delete, which scanned first; only $_target will be touched by this run."
    elif [ -z "$SCAN_TOP_PATH" ]; then
        echo "Delete extent: no scanned top to compare with; only $_target will be touched."
    elif [ "$_target" = "$SCAN_TOP_PATH" ]; then
        echo "Delete extent: $_target IS the scanned top / port-leasing authority. Deleting it removes that authority; any surviving installs will need a new top (no succession protocol yet — flagged)."
    else
        case "$_target" in
            "$SCAN_TOP_PATH"/*) echo "Delete extent: $_target sits under the scanned top $SCAN_TOP_PATH, which will NOT be touched (its leases/manifest for this target will be stale — flagged)." ;;
            *) case "$SCAN_TOP_PATH" in "$_target"/*) echo "Delete extent: scanned top $SCAN_TOP_PATH sits inside target wrapper $_target (nested leftover); deleting the target removes both." ;; *) echo "Delete extent: $_target is separate from the scanned top $SCAN_TOP_PATH, which will NOT be touched." ;; esac ;;
        esac
    fi
}

# Heartbeat consistency (spec section 11.1). $1 = pair parent folder,
# $2 = before|after. Reads/updates only mcp_activations in
# .bughub/db/bugbase.db; never reads secret vault contents. Before:
# report the latest activation state and heartbeat age. After the
# services have been stopped: if the server recorded its own graceful
# stop, record that here; otherwise mark any still-open activation
# presumed_stopped (stopped_at stays NULL, last heartbeat preserved)
# and record that — certainty is never claimed for an ungraceful end.
heartbeat_delete_record() {
    local _pair="$1" _phase="$2"
    python3 - "$_pair/.bughub/db/bugbase.db" "$_phase" <<'EOF_HBDELETE' || true
import sqlite3, sys, datetime
path, phase = sys.argv[1], sys.argv[2]
try:
    conn = sqlite3.connect(path, timeout=5)
    cols = [r[1] for r in conn.execute("PRAGMA table_info(mcp_activations)")]
    if not cols:
        print("Heartbeat (%s): no mcp_activations table in %s (pre-heartbeat install)." % (phase, path))
        raise SystemExit
    for name in ("last_heartbeat_at", "stopped_at", "stop_kind", "state"):
        if name not in cols:
            conn.execute("ALTER TABLE mcp_activations ADD COLUMN %s TEXT" % name)
    rows = conn.execute(
        "SELECT state, stop_kind, started_at, last_heartbeat_at, stopped_at"
        " FROM mcp_activations ORDER BY started_at").fetchall()
    if not rows:
        print("Heartbeat (%s): no UBI activation rows recorded." % phase)
        raise SystemExit
    state, stop_kind, started, hb, stopped = rows[-1]
    if phase == "before":
        print("Heartbeat (before delete): latest UBI activation state=%s "
              "stop_kind=%s started_at=%s last_heartbeat_at=%s stopped_at=%s"
              % (state, stop_kind, started, hb, stopped))
        raise SystemExit
    # after: services stopped by this script
    if stop_kind == "graceful" and stopped:
        print("Heartbeat (after stop): graceful stop recorded by the "
              "server itself at %s (last heartbeat %s)." % (stopped, hb))
        raise SystemExit
    cur = conn.execute(
        "UPDATE mcp_activations SET state='presumed_stopped',"
        " health_state='unknown'"
        " WHERE stopped_at IS NULL AND state='running'")
    conn.commit()
    if cur.rowcount:
        print("Heartbeat (after stop): no graceful stop was recorded, so "
              "%d open activation(s) marked presumed_stopped "
              "(last heartbeat %s preserved; certainty not claimed)."
              % (cur.rowcount, hb))
    else:
        print("Heartbeat (after stop): latest activation already closed "
              "(state=%s stop_kind=%s stopped_at=%s last_heartbeat_at=%s)."
              % (state, stop_kind, stopped, hb))
    conn.close()
except SystemExit:
    pass
except Exception as exc:
    print("Heartbeat (%s) record failed for %s: %r (delete continues; "
          "flagged)" % (phase, path, exc))
EOF_HBDELETE
}


# ---------------------------------------------------------------------------
# B01 (RUN7, 2026-12-20): port-busy handling.
# - Only listeners on the pair's bound loopback address (127.0.0.1 /
#   ::1) can block deletion. A listener on another address (0.0.0.0,
#   LAN, *) is reported as information, never a blocker, never killed.
# - Holders are always identified: PID + process name + command line
#   + local address:port. Never PID-only.
# - Recorded services are stopped as a whole process tree (a child
#   holding the socket must not survive its parent).
# - After stopping, the port is polled with retry before it is
#   declared busy (closing sockets / TIME_WAIT).
# - A holder is force-killed ONLY if provably ours (cmdline/cwd names
#   this pair's folders, or it is a descendant of a provably-ours
#   recorded process). An unknown holder is never killed: clean
#   STOPPED line, exit 1, no stack trace, diagnostic command printed.
# ---------------------------------------------------------------------------
pid_is_ours_for() {
    # $1 pid  $2 dbug root (or project root)  $3 bughub root (may be "")
    local _pid="$1" _dbug="$2" _hub="${3:-}" _cmdline="" _cwd=""
    _cmdline="$(tr '\0' ' ' < "/proc/$_pid/cmdline" 2>/dev/null || true)"
    _cwd="$(readlink "/proc/$_pid/cwd" 2>/dev/null || true)"
    case "$_cmdline" in *"$_dbug/"*|"$_dbug"|*" $_dbug "*) return 0 ;; esac
    if [ -n "$_hub" ]; then
        case "$_cmdline" in *"$_hub/"*|"$_hub"|*" $_hub "*) return 0 ;; esac
    fi
    case "$_cwd" in "$_dbug"|"$_dbug"/*) return 0 ;; esac
    if [ -n "$_hub" ]; then
        case "$_cwd" in "$_hub"|"$_hub"/*) return 0 ;; esac
    fi
    return 1
}
pid_is_ours() {
    if pid_is_ours_for "$1" "$DBUG_ROOT" "$BUGHUB_ROOT"; then return 0; fi
    echo "  (PID $1 is not ours: cmdline '$(tr '\0' ' ' < "/proc/$1/cmdline" 2>/dev/null || true)', cwd '$(readlink "/proc/$1/cwd" 2>/dev/null || true)')"
    return 1
}
describe_holder() {
    # $1 pid  $2 address:port
    local _pid="$1" _addr="$2" _name="" _cmdline=""
    _name="$(cat "/proc/$_pid/comm" 2>/dev/null || ps -p "$_pid" -o comm= 2>/dev/null || echo unknown)"
    _cmdline="$(tr '\0' ' ' < "/proc/$_pid/cmdline" 2>/dev/null || true)"
    [ -n "$_cmdline" ] || _cmdline="(command line unavailable)"
    echo "  holder: PID $_pid, process '$_name', listening on $_addr, command line: $_cmdline"
}
port_listeners() {
    # $1 port -> lines "address|pid" for every LISTEN socket on it.
    python3 - "$1" <<'EOF_LISTENERS' 2>/dev/null || true
import re, subprocess, sys
port = sys.argv[1]
try:
    out = subprocess.run(["ss", "-ltnp"], capture_output=True, text=True, timeout=10).stdout
except Exception:
    out = ""
for line in out.splitlines()[1:]:
    fields = line.split()
    if len(fields) < 4:
        continue
    local = fields[3]
    if not local.endswith(":" + port):
        continue
    m = re.search(r"pid=(\d+)", line)
    print("%s|%s" % (local, m.group(1) if m else ""))
EOF_LISTENERS
}
loopback_holders() {
    # $1 port -> "address|pid" lines for loopback listeners only.
    local _line _addr
    port_listeners "$1" | while IFS='|' read -r _addr _pid; do
        case "$_addr" in
            127.0.0.1:*|\[::1\]:*) printf '%s|%s\n' "$_addr" "$_pid" ;;
        esac
    done
}
report_nonloopback_listeners() {
    local _addr _pid
    port_listeners "$1" | while IFS='|' read -r _addr _pid; do
        case "$_addr" in
            127.0.0.1:*|\[::1\]:*) ;;
            *) echo "  info: port $1 also has a non-loopback listener on $_addr (PID ${_pid:-unknown}); it is not on this pair's bound address 127.0.0.1, so it does not block deletion and will not be touched." ;;
        esac
    done
}
port_busy() { [ -n "$(loopback_holders "$1")" ]; }
port_holder_pid() { loopback_holders "$1" | sed -n '1s/.*|//p'; }
process_descendants() {
    python3 - "$1" <<'EOF_DESC' 2>/dev/null || true
import os, sys
root = int(sys.argv[1]); children = {}
for d in os.listdir("/proc"):
    if not d.isdigit():
        continue
    try:
        stat = open(f"/proc/{d}/stat").read()
        ppid = int(stat[stat.rindex(")") + 2:].split()[1])
    except Exception:
        continue
    children.setdefault(ppid, []).append(int(d))
order, stack = [], [root]
while stack:
    pid = stack.pop()
    for kid in children.get(pid, []):
        order.append(kid); stack.append(kid)
print(" ".join(str(p) for p in order))
EOF_DESC
}
stop_process_tree() {
    # $1 root pid (already proven ours)  $2 label
    local _pid="$1" _label="$2" _desc _p _waited=0
    _desc="$(process_descendants "$_pid")"
    if [ -n "$_desc" ]; then echo "Stopping $_label process tree (process $_pid, descendant(s): $_desc)..."; fi
    for _p in $_desc "$_pid"; do kill "$_p" 2>/dev/null || true; done
    while kill -0 "$_pid" 2>/dev/null && [ "$_waited" -lt 10 ]; do sleep 1; _waited=$((_waited + 1)); done
    for _p in $_desc "$_pid"; do
        if kill -0 "$_p" 2>/dev/null; then kill -9 "$_p" 2>/dev/null || true; fi
    done
    sleep 1
    if kill -0 "$_pid" 2>/dev/null; then
        echo "STOPPED: $_label (process $_pid) would not stop. Please look before deleting anything."
        return 1
    fi
    return 0
}
ensure_port_free() {
    # $1 port  $2 dbug/project root  $3 bughub root (may be "")
    # Returns 0 when no loopback listener remains; 1 (loud) otherwise.
    local _port="$1" _dbug="$2" _hub="${3:-}" _holders _addr _pid _waited=0
    local _max_wait="${BUGWORLD_PORT_WAIT_SECONDS:-30}"
    report_nonloopback_listeners "$_port"
    _holders="$(loopback_holders "$_port")"
    [ -n "$_holders" ] || return 0
    echo "Port $_port is still busy on loopback (127.0.0.1):"
    printf '%s\n' "$_holders" | while IFS='|' read -r _addr _pid; do
        [ -n "$_pid" ] && describe_holder "$_pid" "$_addr" || echo "  holder: PID unknown, listening on $_addr (process not visible to this user)"
    done
    # Kill only provably-ours holders, as a tree.
    local _killed_ours=false _unknown=false
    while IFS='|' read -r _addr _pid; do
        [ -n "$_pid" ] || { _unknown=true; continue; }
        if pid_is_ours_for "$_pid" "$_dbug" "$_hub"; then
            echo "That holder (PID $_pid) is provably ours, so stopping its process tree..."
            stop_process_tree "$_pid" "port $_port holder" || return 1
            _killed_ours=true
        else
            _unknown=true
        fi
    done <<< "$_holders"
    # Retry/recheck: closing sockets get time to clear. Unknown
    # holders get a short grace (they may be closing), ours the full
    # ceiling before the port is declared busy.
    local _limit=5
    [ "$_killed_ours" = "true" ] && _limit="$_max_wait"
    while [ -n "$(loopback_holders "$_port")" ] && [ "$_waited" -lt "$_limit" ]; do
        sleep 1; _waited=$((_waited + 1))
    done
    _holders="$(loopback_holders "$_port")"
    if [ -z "$_holders" ]; then
        echo "Port $_port is now free on loopback (after ${_waited}s retry)."
        report_nonloopback_listeners "$_port"
        return 0
    fi
    echo "STOPPED: Port $_port is still busy on loopback after ${_waited}s retry. Holder(s):"
    printf '%s\n' "$_holders" | while IFS='|' read -r _addr _pid; do
        [ -n "$_pid" ] && describe_holder "$_pid" "$_addr" || echo "  holder: PID unknown, listening on $_addr"
    done
    if [ "$_unknown" = "true" ]; then
        echo "That holder is not provably ours, so it was NOT killed. Nothing has been deleted in this step; the folders remain and the recorded services above are stopped."
        echo "To identify it yourself, run: ss -ltnp 'sport = :$_port'  (then check that PID's name/command line before stopping anything)."
        echo "Then either stop that process yourself and rerun delete, or restart this pair with the supervise script if you no longer want to delete."
    fi
    return 1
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

# ---------------------------------------------------------------------------
# B02 (post-RUN9, 2026-12-20): with no explicit target, DISCOVER
# candidate installs (root pair, home-root, nested/renamed
# scenario-two projects, incomplete position pairs) and let the user
# pick. The default extent is never silently the root/home pair when
# the only authentic install is a nested project, and "deleted
# nothing" is always a loud, explained, non-zero outcome.
# ---------------------------------------------------------------------------
if [ "$TARGET_GIVEN" != "true" ] && [ "$DELETE_SECOND_PAIR" != "true" ]; then
    run_machine_scan
    if [ "$MACHINE_SCAN_ONLY" = "true" ]; then
        echo "Machine scan complete. Nothing has been deleted."
        exit 0
    fi
    _cand_kinds=(); _cand_paths=(); _cand_labels=()
    while read -r _kind _path; do
        [ -n "${_path:-}" ] || continue
        _cand_kinds+=("$_kind"); _cand_paths+=("$_path")
        case "$_kind" in
            root_pair) _cand_labels+=("root pair (scenario one) at $_path - deletes $_path/dbug + $_path/.bughub") ;;
            home_root) _cand_labels+=("home-root pair/project at $_path") ;;
            scenario_two_outer) _cand_labels+=("scenario-two project at $_path - deletes the whole project tree") ;;
            *) _cand_labels+=("legacy single pair at $_path - deletes $_path/dbug + $_path/.bughub") ;;
        esac
    done <<< "$SCAN_CANDIDATES"
    _authentic_count="${#_cand_paths[@]}"
    while read -r _kind _path; do
        [ -n "${_path:-}" ] || continue
        _cand_kinds+=("incomplete"); _cand_paths+=("$_path")
        _cand_labels+=("INCOMPLETE pair at $_path (only half of dbug/.bughub, not authentic, no dominance) - deletes only the half that exists there")
    done <<< "$SCAN_INCOMPLETE"
    # RUN16 PREP #2: empty leftover wrappers are reported, never
    # treated as installs/tops. If a real (or incomplete) install
    # exists, delete targets it exactly as before and wrappers are
    # NOT removed alongside; only when nothing else was found is a
    # wrapper offered for removal, under its own confirmation.
    _wrapper_paths=()
    while read -r _wpath; do
        [ -n "${_wpath:-}" ] || continue
        _inside=false
        _i=0; while [ "$_i" -lt "${#_cand_paths[@]}" ]; do
            case "$_wpath" in "${_cand_paths[$_i]}"|"${_cand_paths[$_i]}"/*) _inside=true ;; esac
            _i=$((_i + 1))
        done
        _dup=false
        _i=0; while [ "$_i" -lt "${#_wrapper_paths[@]}" ]; do
            [ "${_wrapper_paths[$_i]}" = "$_wpath" ] && _dup=true
            _i=$((_i + 1))
        done
        if [ "$_inside" != "true" ] && [ "$_dup" != "true" ]; then _wrapper_paths+=("$_wpath"); fi
    done <<< "$SCAN_EMPTY_WRAPPERS"
    if [ "${#_cand_paths[@]}" -gt 0 ] && [ "${#_wrapper_paths[@]}" -gt 0 ]; then
        for _wpath in "${_wrapper_paths[@]}"; do
            echo "Note: an EMPTY leftover Bugworld wrapper also exists at $_wpath (no pair, no servers, no files). It is not an install and will NOT be touched by this run; remove it separately with: delete_ipo_regime.v2.2-draft2.sh --project $_wpath"
        done
    fi
    if [ "$HIERARCHY_CHECK" = "true" ]; then
        echo "Discovered candidate(s): ${#_cand_paths[@]}"
        _i=0; while [ "$_i" -lt "${#_cand_paths[@]}" ]; do echo "  $((_i + 1)). ${_cand_labels[$_i]}"; _i=$((_i + 1)); done
        for _wpath in "${_wrapper_paths[@]}"; do echo "  empty leftover wrapper (not an install/top): $_wpath"; done
        echo "Hierarchy check complete. Nothing has been deleted."
        exit 0
    fi
    if [ "${#_cand_paths[@]}" -eq 0 ] && [ "${#_wrapper_paths[@]}" -gt 0 ]; then
        if [ "$SCAN_TRUNCATED" = "true" ] || [ -n "$SCAN_ERROR" ]; then
            echo "Note: the deep scan did not finish, so a real install beyond the scan bound is UNKNOWN; the empty wrapper below is proven empty by the shallow checks and can still be removed on its own."
        fi
        echo "Found no Bugworld install, but empty leftover Bugworld wrapper(s) exist (no pair, no servers, no files):"
        for _wpath in "${_wrapper_paths[@]}"; do echo "  $_wpath"; done
        _chosen_wrapper=""
        if [ "${#_wrapper_paths[@]}" -eq 1 ]; then
            _chosen_wrapper="${_wrapper_paths[0]}"
        else
            echo "WHICH EMPTY LEFTOVER WRAPPER SHOULD BE REMOVED?"
            _i=0; while [ "$_i" -lt "${#_wrapper_paths[@]}" ]; do echo "  $((_i + 1)). ${_wrapper_paths[$_i]} - empty leftover wrapper"; _i=$((_i + 1)); done
            echo "  [Q] Quit, delete nothing"
            while [ -z "$_chosen_wrapper" ]; do
                printf 'Type the number to remove, or Q to quit: '
                if ! read -r _wchoice; then
                    echo "STOPPED: no choice was given. Nothing has been deleted."; exit 1
                fi
                case "$_wchoice" in
                    Q|q) echo "Nothing has been deleted."; exit 0 ;;
                    ''|*[!0-9]*) echo "Please type a number between 1 and ${#_wrapper_paths[@]}, or Q to quit. Nothing has been deleted yet." ;;
                    *) if [ "$_wchoice" -ge 1 ] && [ "$_wchoice" -le "${#_wrapper_paths[@]}" ]; then
                           _chosen_wrapper="${_wrapper_paths[$((_wchoice - 1))]}"
                       else
                           echo "Please type a number between 1 and ${#_wrapper_paths[@]}, or Q to quit. Nothing has been deleted yet."
                       fi ;;
                esac
            done
        fi
        if [ "$CONFIRMED" = "true" ]; then
            exec bash "$0" --confirmed --project "$_chosen_wrapper"
        else
            exec bash "$0" --project "$_chosen_wrapper"
        fi
    fi
    if [ "${#_cand_paths[@]}" -eq 0 ]; then
        if [ -n "$SCAN_ERROR" ]; then
            echo "STOPPED: the scan stopped early ($SCAN_ERROR) and no shallow install was proven, so whether an install exists is UNKNOWN. Nothing has been deleted. If you know the project folder, run: delete_ipo_regime.v2.2-draft2.sh --project <folder>"
        elif [ "$SCAN_TRUNCATED" = "true" ]; then
            echo "STOPPED: nothing was found within the scan bound and the scan was truncated, so whether an install exists beyond the bound is UNKNOWN. Nothing has been deleted. If you know the project folder, run: delete_ipo_regime.v2.2-draft2.sh --project <folder>"
        else
            echo "STOPPED: no Bugworld install was found anywhere the scan reached. Nothing has been deleted."
        fi
        exit 1
    fi
    if [ "$SCAN_TRUNCATED" = "true" ] || [ -n "$SCAN_ERROR" ]; then echo "Note: the deep scan did not finish, so this list may be incomplete; the install(s) below are proven by the shallow checks and can be acted on."; fi
    echo "DELETE - WHICH INSTALL?"
    _i=0; while [ "$_i" -lt "${#_cand_paths[@]}" ]; do echo "  $((_i + 1)). ${_cand_labels[$_i]}"; _i=$((_i + 1)); done
    _choice=""
    while :; do
        if [ "$_authentic_count" -eq 1 ]; then
            printf 'Type the number to delete, or press Enter for 1: '
        else
            printf 'Type the number to delete: '
        fi
        if ! read -r _choice; then
            echo "STOPPED: no choice was given. Nothing has been deleted."; exit 1
        fi
        if [ -z "$_choice" ] && [ "$_authentic_count" -eq 1 ]; then _choice=1; fi
        case "$_choice" in
            ''|*[!0-9]*) echo "Please type a number between 1 and ${#_cand_paths[@]}."; continue ;;
        esac
        if [ "$_choice" -ge 1 ] && [ "$_choice" -le "${#_cand_paths[@]}" ]; then break; fi
        echo "Please type a number between 1 and ${#_cand_paths[@]}."
    done
    _sel_kind="${_cand_kinds[$((_choice - 1))]}"
    _sel_path="${_cand_paths[$((_choice - 1))]}"
    echo "Selected: ${_cand_labels[$((_choice - 1))]}"
    echo "Any other candidate above will NOT be touched."
    case "$_sel_kind" in
        root_pair)
            if [ "$_sel_path" = "/" ]; then exec bash "$0" --root; else exec bash "$0" --root --root-parent "$_sel_path"; fi ;;
        scenario_two_outer)
            exec bash "$0" --project "$_sel_path" ;;
        home_root)
            if [ "$(basename "$_sel_path")" = "bugworld_project_0" ] || [ -n "$(list_subsidiaries "$_sel_path")" ]; then
                exec bash "$0" --project "$_sel_path"
            fi
            exec bash "$0" --allow-outside-home --dbug-root "$_sel_path/dbug" --bughub-root "$_sel_path/.bughub" ;;
        incomplete)
            echo "NOTE: this pair is INCOMPLETE. Only the existing half under $_sel_path will be removed; no authentic project there will be touched."
            exec bash "$0" --allow-outside-home --dbug-root "$_sel_path/dbug" --bughub-root "$_sel_path/.bughub" ;;
        *)
            if [ -n "$(list_subsidiaries "$_sel_path")" ]; then exec bash "$0" --project "$_sel_path"; fi
            exec bash "$0" --allow-outside-home --dbug-root "$_sel_path/dbug" --bughub-root "$_sel_path/.bughub" ;;
    esac
fi

# Whole-project delete: discover flat sibling pairs, confirm once, delete
# deepest pair first via child runs, then remove emptied project folders.
if [ -n "$PROJECT_ROOT" ]; then
    PROJECT_ROOT="${PROJECT_ROOT%/}"
    case "$PROJECT_ROOT" in /*) ;; *) echo "STOPPED: --project needs a full path. Nothing will be deleted."; exit 1 ;; esac
    if [ "$PROJECT_ROOT" = "/" ] || [ "$PROJECT_ROOT" = "$HOME" ]; then
        echo "STOPPED: refusing to delete $PROJECT_ROOT as a project. Nothing will be deleted."; exit 1
    fi
    if [ ! -e "$PROJECT_ROOT" ]; then
        echo "STOPPED: $PROJECT_ROOT does not exist, so nothing has been deleted. Check the path (install prints the exact --project path), or run delete with no options to discover installs."
        exit 1
    fi
    _pairs=()
    if [ -e "$PROJECT_ROOT/dbug" ] || [ -e "$PROJECT_ROOT/.bughub" ]; then _pairs+=("$PROJECT_ROOT"); fi
    _n=1
    while [ "$_n" -le 9 ]; do
        _level="$PROJECT_ROOT/bugworld_project_$_n"
        if [ -e "$_level/dbug" ] || [ -e "$_level/.bughub" ]; then _pairs+=("$_level"); fi
        _n=$((_n+1))
    done
    # RUN9 nested leftover: wrapper/bugworld_project_0 is the real
    # outer (its subsidiaries flat inside it). Deleting the wrapper
    # as --project removes inner pairs then the wrapper itself.
    _nested="$PROJECT_ROOT/bugworld_project_0"
    if [ "${#_pairs[@]}" -eq 0 ] && { [ -e "$_nested/dbug" ] || [ -e "$_nested/.bughub" ]; }; then
        echo "NOTE: nested leftover layout: the real project outer is $_nested inside wrapper $PROJECT_ROOT; both will be removed."
        _pairs+=("$_nested")
        _n=1
        while [ "$_n" -le 9 ]; do
            _level="$_nested/bugworld_project_$_n"
            if [ -e "$_level/dbug" ] || [ -e "$_level/.bughub" ]; then _pairs+=("$_level"); fi
            _n=$((_n+1))
        done
    fi
    if [ "${#_pairs[@]}" -eq 0 ]; then
        if is_empty_bugworld_wrapper "$PROJECT_ROOT"; then
            delete_empty_wrapper "$PROJECT_ROOT"
            exit 0
        fi
        case "$(basename "$PROJECT_ROOT")" in
            bugworld_project_[0-9])
                echo "STOPPED: $PROJECT_ROOT is named like a Bugworld project folder but is NOT an empty leftover wrapper: it contains files or other folders, so nothing will be deleted. A folder holding user files is never removed by the empty-wrapper path; inspect it and remove it by hand only if you are sure."
                exit 1 ;;
        esac
        echo "STOPPED: no sibling pair found under $PROJECT_ROOT; this does not look like a Bugworld project. Nothing will be deleted."
        exit 1
    fi
    # B02: --project is honoured exactly, validated before any
    # stop/delete. Authentic = top .bughub + dbug + a manifest/config
    # marker, or a top pair with flat subsidiary pairs (partial
    # installs stay deletable). A lone half-pair is refused loudly
    # with the exact named-roots alternative.
    _top_both=false; _marker=false
    if [ -d "$PROJECT_ROOT/dbug" ] && [ -d "$PROJECT_ROOT/.bughub" ]; then _top_both=true; fi
    # Hierarchy manifest: new location behind the Bugworld fork
    # (sessions/<GUID_BA>/<ENV>/config/hierarchy.json, Dbug ruling
    # 2026-12-21 15:22 GMT) OR the old .bughub/config/hierarchy.json
    # (legacy marker for old-layout installs) both count.
    if [ -f "$PROJECT_ROOT/.bughub/config/hierarchy.json" ] || [ -f "$PROJECT_ROOT/.bughub/config/bughub.json" ]; then _marker=true; fi
    for _m in "$PROJECT_ROOT"/dbug/workspace/sessions/*/*/config/hierarchy.json; do [ -f "$_m" ] && _marker=true; done
    for _m in "$PROJECT_ROOT"/dbug/workspace/sessions/*/0/config/services_manifest.json; do [ -f "$_m" ] && _marker=true; done
    if [ "$_top_both" != "true" ] && [ "${#_pairs[@]}" -lt 2 ] && [ ! -d "$PROJECT_ROOT/bugworld_project_0/dbug" ]; then
        echo "STOPPED: $PROJECT_ROOT holds only half of a pair (dbug present: $([ -e "$PROJECT_ROOT/dbug" ] && echo yes || echo no); .bughub present: $([ -e "$PROJECT_ROOT/.bughub" ] && echo yes || echo no)) and no subsidiary pairs, so it is not an authentic project. Nothing will be deleted."
        echo "If you really mean to remove that half, run: delete_ipo_regime.v2.2-draft2.sh --allow-outside-home --dbug-root $PROJECT_ROOT/dbug --bughub-root $PROJECT_ROOT/.bughub"
        exit 1
    fi
    if [ "$_top_both" = "true" ] && [ "$_marker" != "true" ] && [ "${#_pairs[@]}" -lt 2 ]; then
        echo "WARNING: $PROJECT_ROOT holds dbug + .bughub but no hierarchy/bughub/services manifest marker; it may be incomplete or foreign. The whole folder $PROJECT_ROOT would be deleted."
    fi
    # Ports of every pair (3 x instances), read before anything stops,
    # for the post-deletion free-port proof.
    _project_ports="$(python3 - "${_pairs[@]}" <<'EOF_PROJPORTS'
import glob, json, os, sys
def runtime_path(pair):
    # Option B sessions home, Orchestrator-port match then newest;
    # pre-Option-B workspace/config is a read-only legacy fallback.
    orch = 0
    try:
        orch = int(json.load(open(os.path.join(
            pair, ".bughub/config/bughub.json")))["control"]["listen_port"])
    except Exception:
        pass
    cands = []
    # New name first; pre-rename bugworld-runtime.json = legacy.
    for _name in ("bugworld_runtime.json", "bugworld-runtime.json"):
        for path in glob.glob(os.path.join(
                pair, "dbug/workspace/sessions", "*", "*", "config",
                _name)):
            try:
                cands.append((path, json.load(open(path))))
            except Exception:
                pass
    if cands:
        cands.sort(key=lambda item: os.path.getmtime(item[0]))
        for path, data in reversed(cands):  # newest port match wins
            if orch and int((data.get("ports") or {}).get("orchestrator") or 0) == orch:
                return path
        return cands[-1][0]
    # Legacy pre-Option-B location + pre-rename name (read-only).
    return os.path.join(pair, "dbug/workspace/config/bugworld-runtime.json")
ports = []
for pair in sys.argv[1:]:
    for rel, keys in ((runtime_path(pair), None),
                      (os.path.join(pair, ".bughub/config/port-binding.json"), None)):
        try:
            data = json.load(open(rel))
        except Exception:
            continue
        if "ports" in data:
            ports += [data["ports"]["orchestrator"], data["ports"]["unelevated_ubi"], data["ports"]["unelevated_uci"]]
        else:
            ports += [data.get("orchestrator_bound"), data.get("unelevated_ubi_bound"), data.get("unelevated_uci_bound")]
print(" ".join(str(p) for p in dict.fromkeys(x for x in ports if x)))
EOF_PROJPORTS
)"
    run_machine_scan
    scan_extent_note "$PROJECT_ROOT"
    if [ "$MACHINE_SCAN_ONLY" = "true" ]; then
        echo "Machine scan complete. Nothing has been deleted."
        exit 0
    fi
    hierarchy_report "$PROJECT_ROOT"
    if [ "$HIERARCHY_CHECK" = "true" ]; then
        echo "Hierarchy check complete. Nothing has been deleted."
        exit 0
    fi
    _senior_above="$(find_senior_above "$(dirname "$PROJECT_ROOT")")"
    if [ -n "$_senior_above" ]; then
        echo "NOTE: the dominant central hub at $_senior_above/.bughub is OUTSIDE this project and will NOT be touched."
        echo "Its hierarchy manifest/leases for this project will be stale afterwards (no notification protocol yet — flagged)."
    else
        echo "NOTE: this project's top Orchestrator is the dominant central hub; deleting subsidiaries first releases their leases before the dominant itself goes."
    fi
    echo "BUGWORLD PROJECT DELETE"
    echo "This will stop the services and delete ${#_pairs[@]} sibling pair(s), subsidiaries first, dominant last:"
    for _p in "${_pairs[@]}"; do echo "  $_p/dbug + $_p/.bughub"; done
    echo "then the project folder $PROJECT_ROOT itself. This cannot be undone."
    echo "It will NOT touch any pair outside $PROJECT_ROOT."
    if [ "$CONFIRMED" != "true" ]; then
        printf 'If you are sure, type exactly this and press Enter:\n'
        if ! confirm_typed_phrase "DELETE BUGWORLD PROJECT"; then
            echo "Those words did not match after 3 attempts, so nothing has been deleted."; exit 1
        fi
    fi
    for (( _i=${#_pairs[@]}-1; _i>=0; _i-- )); do
        if ! BUGWORLD_SCAN_DONE=1 bash "$0" --confirmed --allow-outside-home \
            --dbug-root "${_pairs[$_i]}/dbug" --bughub-root "${_pairs[$_i]}/.bughub"; then
            echo "STOPPED: deleting pair ${_pairs[$_i]} failed (see above). Leftover report:"
            for _p in "${_pairs[@]}"; do
                [ -e "$_p/dbug" ] && echo "  leftover: $_p/dbug"
                [ -e "$_p/.bughub" ] && echo "  leftover: $_p/.bughub"
            done
            [ -e "$PROJECT_ROOT" ] && echo "  leftover: $PROJECT_ROOT (project folder still present)"
            echo "Nothing outside $PROJECT_ROOT was touched. Fix the cause above, then rerun: delete_ipo_regime.v2.2-draft2.sh --project $PROJECT_ROOT"
            exit 1
        fi
    done
    rm -rf -- "$PROJECT_ROOT" || true
    # B02 verify removal: re-stat every removed path, re-check every
    # recorded port on loopback, name any leftover loudly.
    _leftovers=""
    [ -e "$PROJECT_ROOT" ] && _leftovers="$_leftovers $PROJECT_ROOT"
    for _p in "${_pairs[@]}"; do
        [ -e "$_p" ] && _leftovers="$_leftovers $_p"
        [ -e "$_p/dbug" ] && _leftovers="$_leftovers $_p/dbug"
        [ -e "$_p/.bughub" ] && _leftovers="$_leftovers $_p/.bughub"
    done
    if [ -n "$_leftovers" ]; then
        echo "STOPPED: delete did not remove everything. Leftover(s):$_leftovers"
        find "$PROJECT_ROOT" -maxdepth 2 2>/dev/null | head -50 | sed 's/^/  leftover: /' || true
        exit 1
    fi
    for _port in $_project_ports; do
        ensure_port_free "$_port" "$PROJECT_ROOT" "" || { echo "STOPPED: project folders are gone but port $_port is still held on loopback (holder identified above)."; exit 1; }
    done
    # RUN9 nested leftover: remove now-empty same-name wrapper too.
    _wrapper="$(dirname "$PROJECT_ROOT")"
    if [ "$(basename "$_wrapper")" = "$(basename "$PROJECT_ROOT")" ] && [ -d "$_wrapper" ]; then
        if rmdir "$_wrapper" 2>/dev/null; then echo "Empty nested wrapper removed and verified gone: $_wrapper"; else echo "Note: wrapper $_wrapper still holds other files and was left untouched."; fi
    fi
    echo "Done. Project $PROJECT_ROOT deleted and verified gone; ports (${_project_ports:-none recorded}) free on loopback; no pair outside it was touched."
    exit 0
fi

if [ "$SECOND_PAIR_ONLY" = "true" ]; then
    [ -n "$SECOND_PAIR_PARENT" ] || { echo "STOPPED: --second-pair-only needs --second-pair-parent <folder>. Nothing will be deleted."; exit 1; }
    SECOND_PAIR_PARENT="${SECOND_PAIR_PARENT%/}"
    DBUG_ROOT="$SECOND_PAIR_PARENT/dbug"
    BUGHUB_ROOT="$SECOND_PAIR_PARENT/.bughub"
    QUIET_PAIR=true
    ALLOW_OUTSIDE_HOME=true
fi
PARENT_DIR="$(dirname "$DBUG_ROOT")"
ORCHESTRATOR_PID_FILE="$BUGHUB_ROOT/runtime/orchestrator.pid"
UBI_PID_FILE="$BUGHUB_ROOT/runtime/ubi-server.pid"
UCI_PID_FILE="$BUGHUB_ROOT/runtime/uci-server.pid"

# Safety: validate the two NAMED folders, and nothing else.
# This guards against a typo ever deleting the wrong folder — and it is
# what makes an alternative-location delete safe: the usual pair is only
# deleted when it was actually named (the default), never by accident.
validate_delete_roots() {
    local _parent
    if [ -z "$DBUG_ROOT" ] || [ -z "$BUGHUB_ROOT" ]; then
        echo "STOPPED: a folder path is empty, so nothing will be deleted."
        exit 1
    fi
    case "$DBUG_ROOT" in /*) ;; *) echo "STOPPED: the tenancy folder '$DBUG_ROOT' is not a full path starting with /. Nothing will be deleted."; exit 1 ;; esac
    case "$BUGHUB_ROOT" in /*) ;; *) echo "STOPPED: the control folder '$BUGHUB_ROOT' is not a full path starting with /. Nothing will be deleted."; exit 1 ;; esac
    [ "$(basename "$DBUG_ROOT")" = "dbug" ] || { echo "STOPPED: the tenancy folder must be named 'dbug' (you gave '$DBUG_ROOT'). Nothing will be deleted."; exit 1; }
    [ "$(basename "$BUGHUB_ROOT")" = ".bughub" ] || { echo "STOPPED: the control folder must be named '.bughub' (you gave '$BUGHUB_ROOT'). Nothing will be deleted."; exit 1; }
    _parent="$(dirname "$DBUG_ROOT")"
    [ "$_parent" = "$(dirname "$BUGHUB_ROOT")" ] || { echo "STOPPED: the two folders must sit side by side in the same folder. Nothing will be deleted."; exit 1; }
    if [ "$ALLOW_OUTSIDE_HOME" != "true" ]; then
        case "$_parent" in
            $HOME|$HOME/*) ;;
            *) echo "STOPPED: the pair must live under $HOME (you gave '$_parent'). Nothing will be deleted."; exit 1 ;;
        esac
        case "$_parent" in
            $HOME/workspace|$HOME/workspace/*) echo "STOPPED: the pair cannot live inside $HOME/workspace. Nothing will be deleted."; exit 1 ;;
        esac
    fi
    if [ "$_parent" = "/" ] && [ "$ROOT_MODE" != "true" ]; then
        echo "STOPPED: the pair cannot live directly in / unless --root was given. Nothing will be deleted."; exit 1
    fi
    # Never delete INSIDE the usual pair unless the named folders ARE the usual pair.
    case "$DBUG_ROOT" in
        $HOME/dbug/*) echo "STOPPED: the tenancy folder '$DBUG_ROOT' sits inside the usual pair's folder $HOME/dbug. Nothing will be deleted."; exit 1 ;;
    esac
    case "$BUGHUB_ROOT" in
        $HOME/.bughub/*) echo "STOPPED: the control folder '$BUGHUB_ROOT' sits inside the usual pair's folder $HOME/.bughub. Nothing will be deleted."; exit 1 ;;
    esac
}
validate_delete_roots

# Tool check: port checks need ss or netstat. Without either, a port could
# be reported as free when it is not, so stop instead of deleting anything.
if ! command -v ss >/dev/null 2>&1 && ! command -v netstat >/dev/null 2>&1; then
    echo "STOPPED: neither 'ss' nor 'netstat' is available, so the ports cannot be checked. Nothing will be deleted."
    exit 1
fi

# --- Safe PID check (admin-m verified against the live RUN5 services) ---
# Live RUN5, checked 2026-12-09 06:50 GMT:
#   orchestrator PID 5889: cmdline "node main.js" (NO $HOME in it),
#     cwd $HOME/.bughub/src, exe /usr/bin/node
#   server PID 5923: cmdline "python3 -u $HOME/dbug/superid/.../server.py"
#     (that run's GUID_BA had an uppercase letter; per the 2026-12-16
#     correction the type directory is superid only then, id for an
#     all-digits GUID_BA, undefined otherwise — OPEN-V22-5). The check
#     below matches on the dbug root prefix, never on the type
#     directory, so server.py is found under whichever type directory
#     the install used.
#     cwd $HOME, exe /usr/bin/python3.12
# So cmdline alone is NOT enough for the orchestrator — its cwd is the
# proof. A process is ours only if its cmdline names our folders, or its
# working directory is inside $HOME/dbug or $HOME/.bughub.
# A reused PID after a reboot (e.g. PID 1, systemd, cwd /) fails this.
# pid_is_ours / port_busy / ensure_port_free are defined with the B01
# block above (loopback filter, holder identification, tree-kill,
# retry; kill only provably ours).
stop_by_pid_file() {
    local _label="$1" _pid_file="$2"
    if [ ! -f "$_pid_file" ]; then
        echo "No process number recorded for $_label (already stopped, or never started)."
        return 0
    fi
    local _pid
    _pid="$(tr -d '[:space:]' < "$_pid_file" | sed 's/^\xef\xbb\xbf//')"  # tolerate BOM (RUN4)
    if [ -z "$_pid" ]; then echo "No process number recorded for $_label."; return 0; fi
    case "$_pid" in ''|*[!0-9]*) echo "SKIPPING $_label: recorded process number '$_pid' is not a number. It will NOT be killed."; return 0 ;; esac
    if ! kill -0 "$_pid" 2>/dev/null; then
        echo "$_label is already stopped (process $_pid is not running)."
        return 0
    fi
    if ! pid_is_ours "$_pid"; then
        echo "SKIPPING $_label: PID $_pid does not belong to our tenancy (stale PID file?). It will NOT be killed."
        describe_holder "$_pid" "(recorded PID file, not a port holder)"
        return 0
    fi
    echo "Stopping $_label (process $_pid, whole process tree)..."
    stop_process_tree "$_pid" "$_label" || exit 1
    echo "Stopped: $_label (process $_pid)."
}

# --- Optional second pair (v2.2) -------------------------------------------
POINTER_FILE="$BUGHUB_ROOT/config/second-pair-pointer.json"
POINTER_SECOND_PARENT=""
if [ "$SECOND_PAIR_ONLY" != "true" ] && [ -f "$POINTER_FILE" ]; then
    POINTER_SECOND_PARENT="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("second_pair_parent",""))' "$POINTER_FILE" 2>/dev/null || true)"
fi
if [ "$DELETE_SECOND_PAIR" = "true" ] && [ "$SECOND_PAIR_ONLY" != "true" ]; then
    if [ -z "$SECOND_PAIR_PARENT" ]; then SECOND_PAIR_PARENT="$POINTER_SECOND_PARENT"; fi
    if [ -z "$SECOND_PAIR_PARENT" ]; then
        echo "STOPPED: --delete-second-pair was given, but no second pair location is known"
        echo "(no --second-pair-parent and no pointer file at $POINTER_FILE). Nothing will be deleted."
        exit 1
    fi
    SECOND_PAIR_PARENT="${SECOND_PAIR_PARENT%/}"
    echo "OPTIONAL SECOND PAIR"
    echo "You asked to delete the second sibling pair as well:"
    echo "  $SECOND_PAIR_PARENT/dbug"
    echo "  $SECOND_PAIR_PARENT/.bughub"
    echo "It is a separate tenancy. This cannot be undone."
    _second_confirmation=""
    printf 'If you are sure, type exactly this and press Enter:\n    DELETE SECOND PAIR\n'
    printf 'Anything else stops the script safely and deletes nothing.\n'
    printf 'Type the words to go ahead: '
    read -r _second_confirmation || true
    if [ "$_second_confirmation" != "DELETE SECOND PAIR" ]; then
        echo "Those words did not match, so nothing has been deleted."
        exit 1
    fi
    echo "Deleting the second pair first (you will be asked for DELETE IPO REGIME)..."
    bash "$0" --quiet-pair --allow-outside-home \
        --dbug-root "$SECOND_PAIR_PARENT/dbug" \
        --bughub-root "$SECOND_PAIR_PARENT/.bughub"
    echo "Second pair deleted. Now the root pair."
    echo ""
fi

run_machine_scan
scan_extent_note "$PARENT_DIR"
if [ "$MACHINE_SCAN_ONLY" = "true" ]; then
    echo "Machine scan complete. Nothing has been deleted."
    exit 0
fi
hierarchy_report "$PARENT_DIR"
if pair_at "$PARENT_DIR/bugworld_project_0"; then
    echo "  look-down: project at $PARENT_DIR/bugworld_project_0 sits below this pair and will NOT be deleted by this run."
    echo "  WARNING: if this pair is its dominant, deleting it leaves that project without its central hub (leases/manifest orphaned — flagged)."
fi
if [ "$HIERARCHY_CHECK" = "true" ]; then
    echo "Hierarchy check complete. Nothing has been deleted."
    exit 0
fi

if [ ! -e "$DBUG_ROOT" ] && [ ! -e "$BUGHUB_ROOT" ]; then
    echo "STOPPED: neither $DBUG_ROOT nor $BUGHUB_ROOT exists, so nothing has been deleted. Run delete with no options to discover installs, or check the path."
    exit 1
fi
if [ ! -e "$DBUG_ROOT" ] || [ ! -e "$BUGHUB_ROOT" ]; then
    echo "NOTE: this pair is INCOMPLETE (dbug present: $([ -e "$DBUG_ROOT" ] && echo yes || echo no); .bughub present: $([ -e "$BUGHUB_ROOT" ] && echo yes || echo no)). Only the half that exists will be removed."
fi
echo "BUGWORLD 2026 - DELETING YOUR TENANCY AND CONTROL FOLDER"
echo ""
echo "This will delete exactly these two folders and everything inside them:"
echo "  $DBUG_ROOT"
echo "  $BUGHUB_ROOT"
echo ""
echo "It will also stop the control service and your server if they are running."
echo "It WILL delete the whole pair above, INCLUDING $DBUG_ROOT/workspace"
echo "inside it (sessions, profile, identity and everything else in dbug"
echo "and .bughub). Files OUTSIDE those two folders - for example anything"
echo "else in $PARENT_DIR, your notes, the installer and the run logs -"
echo "are NOT touched."
if [ "$DBUG_ROOT" != "$HOME/dbug" ] || [ "$BUGHUB_ROOT" != "$HOME/.bughub" ]; then
    echo ""
    echo "These are NOT the usual folders at $HOME."
    echo "The usual pair $HOME/dbug and $HOME/.bughub will be left completely untouched."
fi
echo ""

if [ "$SECOND_PAIR_ONLY" != "true" ] && [ "$DELETE_SECOND_PAIR" != "true" ] && [ -n "$POINTER_SECOND_PARENT" ]; then
    echo ""
    echo "WARNING — SECOND PAIR POINTER"
    echo "The root pair holds the pointer to your second sibling pair at:"
    echo "  $POINTER_SECOND_PARENT"
    echo "Deleting the root pair is possible, but it is NOT RECOMMENDED and"
    echo "non-standard: the pointer will be lost and the second pair's"
    echo "location may then be unknown. The second pair itself will NOT be"
    echo "deleted by this run."
    _root_ack=""
    printf 'To delete the root pair anyway, type exactly this and press Enter:\n    DELETE ROOT PAIR ANYWAY\n'
    printf 'Anything else stops the script safely and deletes nothing.\n'
    printf 'Type the words to go ahead: '
    read -r _root_ack || true
    if [ "$_root_ack" != "DELETE ROOT PAIR ANYWAY" ]; then
        echo "Those words did not match, so nothing has been deleted."
        exit 1
    fi
    echo ""
fi

# RUN16 parity: a confirmed child delete never re-asks and does not
# even print the phrase. A standalone delete asks once, re-prompting.
if [ "$CONFIRMED" != "true" ]; then
    printf 'If you are sure, type exactly this and press Enter:\n'
    printf 'Anything else stops the script safely and deletes nothing.\n'
    if ! confirm_typed_phrase "DELETE IPO REGIME"; then
        echo "Those words did not match after 3 attempts, so nothing has been deleted."
        exit 1
    fi
fi

# Optional archive step — OFF unless ARCHIVE=1. Douglas must rule first:
# the standing rule says no backups except the script itself and the logs.
if [ "${ARCHIVE:-0}" = "1" ]; then
    _stamp="$(date -u +%Y%m%d-%H%M%S)"
    _dest="$HOME/workspace/tools/sh/archive-$_stamp"
    mkdir -p "$_dest"
    cp -r "$BUGHUB_ROOT/logs" "$_dest/bughub-logs" 2>/dev/null || true
    mkdir -p "$_dest/session-config"
    cp -r "$DBUG_ROOT/workspace/sessions/"*/0/config "$_dest/session-config/" 2>/dev/null || true
    echo "Archived logs and session config to $_dest (secrets vault NOT copied)."
fi

# 1. Stop the services first, only if their PIDs are really ours.
# Heartbeat: report activation state first, then after stopping
# record graceful stop or mark presumed_stopped (section 11.1).
# Scoped purge before stopping/deleting: ports read from config.
PAIR_PORTS_EARLY="$(python3 - "$BUGHUB_ROOT/config/bughub.json" "$(find_runtime_config "$DBUG_ROOT/workspace")" <<'EOF_PORTS_EARLY'
import json, sys
ports=[]
try:
    r=json.load(open(sys.argv[2])); ports += [r["ports"]["orchestrator"], r["ports"]["unelevated_ubi"], r["ports"]["unelevated_uci"]]
except Exception: pass
try:
    c=json.load(open(sys.argv[1])); ports += [c["control"]["listen_port"], c["port_doctrine"]["unelevated_ubi_port"]]
except Exception: pass
print(" ".join(str(p) for p in dict.fromkeys(ports)))
EOF_PORTS_EARLY
)"
if [ "$QUIET_PAIR" != "true" ] && [ -n "$PAIR_PORTS_EARLY" ]; then
    purge_bugworld_ports "$PAIR_PORTS_EARLY" || { echo "STOPPED: scoped Bugworld port purge did not clear this pair's ports. Nothing has been deleted."; exit 1; }
fi
heartbeat_delete_record "$PARENT_DIR" before
# Six-only manifest is reported/marked stopped only AFTER the
# port check passes (below), so a refused delete never leaves
# on-disk state claiming a cleaner stop than reality.
# Disable supervise units for this pair (six only) so VM restart
# autostarts nothing for a deleted pair. Best-effort, no sudo assumed.
if command -v systemctl >/dev/null 2>&1; then
    for _unit in "$PARENT_DIR"/.bughub/systemd/bughub-pair*.service; do
        [ -f "$_unit" ] || continue
        if grep -q "$PARENT_DIR" "$_unit" 2>/dev/null; then
            systemctl disable --now "$(basename "$_unit")" >/dev/null 2>&1 || true
            echo "Supervise unit disabled (six-only autostart removed): $(basename "$_unit")"
        fi
    done
fi
stop_by_pid_file "the control service" "$ORCHESTRATOR_PID_FILE"
stop_by_pid_file "your server" "$UBI_PID_FILE"
stop_by_pid_file "the unelevated UCI server" "$UCI_PID_FILE"
sleep 1
heartbeat_delete_record "$PARENT_DIR" after

# 2. If a port is still busy, look at who holds it. Kill only our own
#    process; anything else stops the script so a human can look.
# PSP cascade: ports from runtime config / bughub config / port
# binding record; no hard-coded year/canonical port fallback.
PAIR_PORTS="$(python3 - "$BUGHUB_ROOT/config/bughub.json" "$(find_runtime_config "$DBUG_ROOT/workspace")" <<'EOF_PORTS'
import json, sys
ports = []
try:
    r = json.load(open(sys.argv[2]))
    ports += [r["ports"]["orchestrator"], r["ports"]["unelevated_ubi"],
              r["ports"]["unelevated_uci"]]
except Exception:
    pass
try:
    c = json.load(open(sys.argv[1]))
    ports += [c["control"]["listen_port"], c["port_doctrine"]["unelevated_ubi_port"]]
    try:
        b = json.load(open(sys.argv[1].replace("bughub.json", "port-binding.json")))
        ports += [b["unelevated_uci_bound"], b["unelevated_ubi_bound"], b["orchestrator_bound"]]
    except Exception:
        pass
except Exception:
    pass
print(" ".join(str(p) for p in dict.fromkeys(ports)))
EOF_PORTS
)"
for _port in $PAIR_PORTS; do
    if [ "$QUIET_PAIR" = "true" ]; then
        echo "Quiet pair: port $_port check skipped (this pair binds no ports)."
        continue
    fi
    ensure_port_free "$_port" "$DBUG_ROOT" "$BUGHUB_ROOT" || exit 1
done
if [ "$QUIET_PAIR" = "true" ]; then echo "Quiet pair services stopped (it bound no ports)."; else echo "No services are running on this pair's loopback ports ($PAIR_PORTS)."; fi

# Six-only manifest reflection: report + mark stopped (see header).
python3 - "$DBUG_ROOT" <<'EOF_MANIFESTDELETE'
import glob, json, os, sys, datetime
now = datetime.datetime.now(datetime.timezone.utc).isoformat()
for mp in sorted(glob.glob(os.path.join(sys.argv[1], "workspace", "sessions", "*", "0", "config", "services_manifest.json"))):
    try:
        m = json.load(open(mp))
    except Exception as exc:
        print(f"services_manifest.json unreadable ({mp}): {exc}"); continue
    servers = m.get("running_servers", [])
    print(f"services_manifest.json: {len(servers)} running server(s) recorded; canonical services: {len(m.get('canonical_services', []))} (supervisor default: none; six-only, no Theia autostart)")
    for e in servers:
        print(f"  {e.get('project')} {e.get('node')}:{e.get('port')} {e.get('status')} at {e.get('timestamp')}")
        e["status"] = "stopped"; e["stopped_at"] = now; e["checked_at"] = now
    m["running_servers_stopped_at"] = now
    json.dump(m, open(mp, "w"), indent=2)
    print(f"services_manifest.json running_servers marked stopped at {now}: {mp}")
EOF_MANIFESTDELETE

# 3. Delete the two folders, then verify removal and name leftovers.
rm -rf -- "$DBUG_ROOT" || true
rm -rf -- "$BUGHUB_ROOT" || true
_leftovers=""
[ -e "$DBUG_ROOT" ] && _leftovers="$_leftovers $DBUG_ROOT"
[ -e "$BUGHUB_ROOT" ] && _leftovers="$_leftovers $BUGHUB_ROOT"
if [ -n "$_leftovers" ]; then
    echo "STOPPED: delete did not remove everything. Leftover(s):$_leftovers"
    for _l in $_leftovers; do find "$_l" -maxdepth 2 2>/dev/null | head -50 | sed 's/^/  leftover: /' || true; done
    exit 1
fi
echo "Deleted and verified gone: $DBUG_ROOT"
echo "Deleted and verified gone: $BUGHUB_ROOT"

# 4. Prove ports free on loopback (same B01 identification/reporting).
if [ "$QUIET_PAIR" != "true" ]; then
    for _port in $PAIR_PORTS; do
        ensure_port_free "$_port" "$DBUG_ROOT" "$BUGHUB_ROOT" || { echo "STOPPED: folders are gone but port $_port is still held on loopback (holder identified above). Please look before running the installer again."; exit 1; }
    done
fi
echo "Done. Both folders are gone and no services are running. A fresh installer run will start clean."
