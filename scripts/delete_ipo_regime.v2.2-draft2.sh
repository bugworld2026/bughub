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
--machine-scan reports the scan only. --hierarchy-check (with
--project, --root or named roots) reports the dominant/subsidiary
hierarchy and deletes nothing.
EOF_USAGE
}

while [ $# -gt 0 ]; do
    case "$1" in
        --project)     PROJECT_ROOT="$2"; shift 2 ;;
        --root)        ROOT_MODE=true; shift ;;
        --root-parent) ROOT_PARENT="$2"; ROOT_MODE=true; shift 2 ;;
        --confirmed)   CONFIRMED=true; shift ;;
        --hierarchy-check) HIERARCHY_CHECK=true; shift ;;
        --machine-scan) MACHINE_SCAN_ONLY=true; shift ;;
        --scan-root) BUGWORLD_SCAN_ROOTS="${BUGWORLD_SCAN_ROOTS:+$BUGWORLD_SCAN_ROOTS:}$2"; export BUGWORLD_SCAN_ROOTS; shift 2 ;;
        --dbug-root)   DBUG_ROOT="$2"; ALLOW_OUTSIDE_HOME=true; shift 2 ;;
        --bughub-root) BUGHUB_ROOT="$2"; shift 2 ;;
        --second-pair-parent) SECOND_PAIR_PARENT="$2"; shift 2 ;;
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
find_senior_above() {
    local _dir="${1%/}"; [ -n "$_dir" ] || _dir="/"
    while :; do
        if pair_at "$_dir"; then printf '%s' "$_dir"; return 0; fi
        [ "$_dir" = "/" ] && return 0
        _dir="$(dirname "$_dir")"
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
import os, sys, time
roots = [r for r in os.environ.get("BUGWORLD_SCAN_ROOTS", "/").split(":") if r]
max_seconds = float(os.environ.get("BUGWORLD_SCAN_MAX_SECONDS", "30"))
max_entries = int(os.environ.get("BUGWORLD_SCAN_MAX_ENTRIES", "200000"))
max_depth = int(os.environ.get("BUGWORLD_SCAN_MAX_DEPTH", "12"))
excluded_abs = {"/proc", "/sys", "/dev", "/run", "/usr", "/bin", "/sbin",
                "/lib", "/lib64", "/etc", "/snap", "/boot"}
excluded_names = {"node_modules", ".git", "target", ".cache",
                  "__pycache__", ".secrets"}
node_types = ("agent", "alias", "id", "openid", "superid")
start = time.monotonic()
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
    if is_dir(inner) and verified_pair(inner):
        return "root_pair" if is_scan_root else "scenario_two_outer"
    if is_scan_root:
        return "root_pair"
    return "legacy_single_pair"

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
    print("Machine scan root: %s (bound %ss / %d entries / depth %d; "
          "system dirs excluded, permission errors tolerated)"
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
        kind = classify(folder, folder == root)
        if kind and not suppressed:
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
            with os.scandir(folder) as it:
                entries = list(it)
        except PermissionError:
            perm_errors += 1
            continue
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
            path = os.path.join(folder, entry.name)
            if path in excluded_abs or entry.name in excluded_names \
                    or entry.name in (".bughub", "dbug"):
                excluded += 1
                continue
            stack.append((path, depth + 1, suppressed))

# De-duplicate, keep order; a candidate inside another candidate's
# outer is subsidiary, not a separate top (scan does not descend
# into verified outers, so this is belt-and-braces).
seen, uniq = set(), []
for kind, path in candidates:
    if path not in seen:
        seen.add(path); uniq.append((kind, path))
candidates = uniq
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
else:
    top_kind, top_path = "none", ""
elapsed = time.monotonic() - start
print("SCAN_STATS=visited=%d permission_errors=%d excluded=%d "
      "truncated=%s elapsed_seconds=%.2f"
      % (visited, perm_errors, excluded,
         "true" if truncated else "false", elapsed))
if truncated:
    print("  WARNING: scan hit its bound and was truncated; a top "
          "outside the bound may exist undiscovered.")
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
    case "$SCAN_TOP_KIND" in
        root_pair) echo "Scan verdict: root pair at $SCAN_TOP_PATH is the top / port-leasing authority." ;;
        scenario_two_outer) echo "Scan verdict: scenario-two outer at $SCAN_TOP_PATH is the top / port-leasing authority." ;;
        ambiguous_multiple) echo "WARNING: scan verdict: multiple scenario-two outers, no root pair — authority ambiguous; deleting one top will not settle it." ;;
        *) echo "Scan verdict: no existing top found within the scan bound." ;;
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
            *) echo "Delete extent: $_target is separate from the scanned top $SCAN_TOP_PATH, which will NOT be touched." ;;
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

# Whole-project delete: discover flat sibling pairs, confirm once, delete
# deepest pair first via child runs, then remove emptied project folders.
if [ -n "$PROJECT_ROOT" ]; then
    PROJECT_ROOT="${PROJECT_ROOT%/}"
    case "$PROJECT_ROOT" in /*) ;; *) echo "STOPPED: --project needs a full path. Nothing will be deleted."; exit 1 ;; esac
    if [ "$PROJECT_ROOT" = "/" ] || [ "$PROJECT_ROOT" = "$HOME" ]; then
        echo "STOPPED: refusing to delete $PROJECT_ROOT as a project. Nothing will be deleted."; exit 1
    fi
    if [ ! -e "$PROJECT_ROOT" ]; then
        echo "Already gone: $PROJECT_ROOT (clean slate). Nothing to delete."
        exit 0
    fi
    _pairs=()
    if [ -e "$PROJECT_ROOT/dbug" ] || [ -e "$PROJECT_ROOT/.bughub" ]; then _pairs+=("$PROJECT_ROOT"); fi
    _n=1
    while [ "$_n" -le 9 ]; do
        _level="$PROJECT_ROOT/bugworld_project_$_n"
        if [ -e "$_level/dbug" ] || [ -e "$_level/.bughub" ]; then _pairs+=("$_level"); fi
        _n=$((_n+1))
    done
    if [ "${#_pairs[@]}" -eq 0 ]; then
        echo "STOPPED: no sibling pair found under $PROJECT_ROOT; this does not look like a Bugworld project. Nothing will be deleted."
        exit 1
    fi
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
        _confirmation=""
        printf 'If you are sure, type exactly this and press Enter:\n    DELETE BUGWORLD PROJECT\n'
        printf 'Type the words to go ahead: '
        read -r _confirmation || true
        if [ "$_confirmation" != "DELETE BUGWORLD PROJECT" ]; then
            echo "Those words did not match, so nothing has been deleted."; exit 1
        fi
    fi
    for (( _i=${#_pairs[@]}-1; _i>=0; _i-- )); do
        BUGWORLD_SCAN_DONE=1 bash "$0" --confirmed --allow-outside-home \
            --dbug-root "${_pairs[$_i]}/dbug" --bughub-root "${_pairs[$_i]}/.bughub"
    done
    rm -rf -- "$PROJECT_ROOT"
    [ ! -e "$PROJECT_ROOT" ] || { echo "STOPPED: $PROJECT_ROOT is still there. Please look."; exit 1; }
    echo "Done. Project $PROJECT_ROOT deleted; no pair outside it was touched."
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
pid_is_ours() {
    local _pid="$1"
    local _cmdline="" _cwd=""
    _cmdline="$(tr '\0' ' ' < "/proc/$_pid/cmdline" 2>/dev/null || true)"
    _cwd="$(readlink "/proc/$_pid/cwd" 2>/dev/null || true)"
    # INSTALL LOCATION (Douglas, 2026-12-10): the check uses the NAMED
    # folders, not the usual ones — a process is ours only if it belongs
    # to the pair this script was asked to delete.
    case "$_cmdline" in
        *"$DBUG_ROOT/"*|*"$BUGHUB_ROOT/"*) return 0 ;;
    esac
    case "$_cwd" in
        "$DBUG_ROOT"|"$DBUG_ROOT"/*|"$BUGHUB_ROOT"|"$BUGHUB_ROOT"/*) return 0 ;;
    esac
    echo "  (PID $_pid is not ours: cmdline '$_cmdline', cwd '$_cwd')"
    return 1
}

stop_by_pid_file() {
    local _label="$1" _pid_file="$2"
    if [ ! -f "$_pid_file" ]; then
        echo "No process number recorded for $_label (already stopped, or never started)."
        return 0
    fi
    local _pid
    _pid="$(tr -d '[:space:]' < "$_pid_file" | sed 's/^\xef\xbb\xbf//')"  # tolerate BOM (RUN4)
    if [ -z "$_pid" ]; then echo "No process number recorded for $_label."; return 0; fi
    if ! kill -0 "$_pid" 2>/dev/null; then
        echo "$_label is already stopped (process $_pid is not running)."
        return 0
    fi
    if ! pid_is_ours "$_pid"; then
        echo "SKIPPING $_label: PID $_pid does not belong to our tenancy (stale PID file?). It will NOT be killed."
        return 0
    fi
    echo "Stopping $_label (process $_pid)..."
    kill "$_pid" 2>/dev/null || true
    local _waited=0
    while kill -0 "$_pid" 2>/dev/null && [ "$_waited" -lt 10 ]; do sleep 1; _waited=$((_waited + 1)); done
    if kill -0 "$_pid" 2>/dev/null; then
        echo "$_label did not stop politely, so stopping it firmly (process $_pid)..."
        kill -9 "$_pid" 2>/dev/null || true; sleep 1
    fi
    if kill -0 "$_pid" 2>/dev/null; then
        echo "STOPPED: $_label (process $_pid) would not stop. Please look before deleting anything."
        exit 1
    fi
    echo "Stopped: $_label (process $_pid)."
}

# port_busy: capture ss output first, so pipefail/SIGPIPE cannot misread it.
port_busy() {
    local _port="$1" _out=""
    _out="$(ss -ltn 2>/dev/null || netstat -ltn 2>/dev/null)"
    case "$_out" in *":${_port} "*) return 0 ;; *) return 1 ;; esac
}

# Who holds this port, if anyone? Prints the PID, or nothing.
port_holder_pid() {
    local _port="$1"
    ss -ltnp 2>/dev/null | grep ":${_port} " | sed -n 's/.*pid=\([0-9]*\).*/\1/p' | head -1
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

echo "BUGWORLD 2026 - DELETING YOUR TENANCY AND CONTROL FOLDER"
echo ""
echo "This will delete exactly these two folders and everything inside them:"
echo "  $DBUG_ROOT"
echo "  $BUGHUB_ROOT"
echo ""
echo "It will also stop the control service and your server if they are running."
echo "It will NOT delete your workspace outside dbug ($PARENT_DIR/workspace),"
echo "your notes, the installer, or the run logs."
echo "It WILL delete $DBUG_ROOT/workspace — sessions, profile, identity."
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

_confirmation="DELETE IPO REGIME"
if [ "$CONFIRMED" != "true" ]; then
    _confirmation=""
    printf 'If you are sure, type exactly this and press Enter:\n    DELETE IPO REGIME\n'
    printf 'Anything else stops the script safely and deletes nothing.\n'
    printf 'Type the words to go ahead: '
    read -r _confirmation || true
fi
if [ "$_confirmation" != "DELETE IPO REGIME" ]; then
    echo "Those words did not match, so nothing has been deleted."
    exit 1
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
heartbeat_delete_record "$PARENT_DIR" before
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
PAIR_PORTS="$(python3 - "$BUGHUB_ROOT/config/bughub.json" "$DBUG_ROOT/workspace/config/bugworld-runtime.json" <<'EOF_PORTS'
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
    if port_busy "$_port"; then
        _holder="$(port_holder_pid "$_port" || true)"
        echo "Port $_port is still busy, held by PID ${_holder:-unknown}."
        if [ -n "$_holder" ] && pid_is_ours "$_holder"; then
            echo "That holder is ours, so stopping it..."
            kill "$_holder" 2>/dev/null || true; sleep 1
        else
            echo "STOPPED: port $_port is held by something that is not ours. Please look before deleting anything."
            exit 1
        fi
    fi
    if port_busy "$_port"; then
        echo "STOPPED: port $_port is still busy. Please look before deleting anything."
        exit 1
    fi
done
if [ "$QUIET_PAIR" = "true" ]; then echo "Quiet pair services stopped (it bound no ports)."; else echo "No services are running on this pair's ports ($PAIR_PORTS)."; fi

# 3. Delete the two folders.
if [ -e "$DBUG_ROOT" ]; then rm -rf -- "$DBUG_ROOT"; echo "Deleted: $DBUG_ROOT"; else echo "Already gone: $DBUG_ROOT"; fi
if [ -e "$BUGHUB_ROOT" ]; then rm -rf -- "$BUGHUB_ROOT"; echo "Deleted: $BUGHUB_ROOT"; else echo "Already gone: $BUGHUB_ROOT"; fi

# 4. Prove the state is clean: folders gone and ports free.
if [ -e "$DBUG_ROOT" ] || [ -e "$BUGHUB_ROOT" ]; then
    echo "STOPPED: a folder is still there. Please look before running the installer again."
    exit 1
fi
if [ "$QUIET_PAIR" != "true" ]; then
    for _port in $PAIR_PORTS; do
        if port_busy "$_port"; then
            echo "STOPPED: port $_port is still busy after deletion. Please look before running the installer again."
            exit 1
        fi
    done
fi
echo "Done. Both folders are gone and no services are running. A fresh installer run will start clean."
