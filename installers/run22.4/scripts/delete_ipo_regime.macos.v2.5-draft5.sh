#!/usr/bin/env bash
# ==============================================================================
# delete_ipo_regime.macos.v2.5-draft5.sh — RUN22.4, PRE-FOUNDATION, macOS
# v2.5-draft3 RUN22.2: handler/orchestrator binaries may have been
# supplied prebuilt (verified, copied beside source) rather than
# compiled on this machine; stopping is unchanged — same pid files
# and pid_is_ours ownership proof (cmdline names its path inside
# the dbug/.bughub tree), so prebuilt-started processes stop the
# same way. No behaviour widening.
# macOS variant of delete_ipo_regime.v2.5-draft5.sh. Same Go-handler
# stop + whole-tree removal symmetry. macOS note: /proc-based
# pid_is_ours identification is Linux-only and degrades to empty on
# macOS, so pid-file processes are reported not-ours and never
# killed blind — real-Mac verification still open (Love's decision);
# do not use on a real Mac until that check is ruled/done.
# v2.5-draft5 RUN22.4 (Love rulings 2026-12-28): no Python, Node,
# Go, git or curl needed — bugworld-generator (wrapper-supplied
# verified prebuilt beside bugworld-generator.go, or the project's
# .bughub/go copy) does scan/probe/JSON work. Journal-first
# installs (no bugbase.db yet) delete the same way; the Bugworld
# journal is handled explicitly below.
# Matching delete for initialize_ipo_regime.macos.v2.5-draft5.sh (Love
# ruling 2026-12-27). v2.3 symmetry: the IPO services are Go
# handlers (go/handler beside mcp/server.py), stopped through the
# same ubi-server.pid / uci-server.pid pid files and the same
# pid_is_ours ownership checks (handler cmdline names its path
# inside the dbug tree), then removed with the whole dbug/.bughub
# trees — go/ directories, handler.go and handler binaries (prebuilt or compiled)
# included. Deletion scope is NOT widened beyond the RUN20 trees.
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
Usage: delete_ipo_regime.macos.v2.5-draft5.sh
       [--project <bugworld_project_0 folder> |
        --root [--root-parent <folder>] |
        --dbug-root <path> --bughub-root <path>]

v2.5-draft5 RUN22.4 (no Python/Node/Go/git/curl needed; bugworld-generator probes). --project deletes the whole flat project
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

# ---------------------------------------------------------------------------
# RUN22.4 / v2.5-draft5 generator (Love rulings 2026-12-28): the small
# Go helper bugworld-generator (source bugworld-generator.go beside
# it) does every scan/probe/JSON job the embedded python3 helpers
# used to do, so delete needs no Python, no Node, no Go, no git and
# no curl. Wrapper contract (embedded items 7-8, extracted .bin):
# BUGWORLD_PREBUILT_GENERATOR=<path> +
# BUGWORLD_PREBUILT_GENERATOR_SHA256=<hex>, SHA-256 verified before
# use; a supplied-but-unverified generator is NEVER run. Only when
# the wrapper supplies nothing do we look beside this script
# (bugworld-generator), in the prebuilt layout
# (../prebuilt/<os>-<arch>/bugworld-generator), beside the source
# tree (../src/bugworld-generator), and in the project's
# .bughub/go/bugworld-generator. GENERATOR_BIN is exported so child
# delete runs use the same verified binary.
# ---------------------------------------------------------------------------
GENERATOR_BIN="${GENERATOR_BIN:-}"
generator_sha256() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum -- "$1" 2>/dev/null | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 -- "$1" 2>/dev/null | awk '{print $1}'
    else
        return 1
    fi
}
generator_platform_dir() {
    local _os _arch
    case "$(uname -s 2>/dev/null)" in Darwin) _os=darwin ;; *) _os=linux ;; esac
    case "$(uname -m 2>/dev/null)" in arm64|aarch64) _arch=arm64 ;; *) _arch=amd64 ;; esac
    printf '%s-%s' "$_os" "$_arch"
}
resolve_generator() {
    if [ -n "${GENERATOR_BIN:-}" ] && [ -x "$GENERATOR_BIN" ] \
        && [ -z "${BUGWORLD_PREBUILT_GENERATOR:-}" ] && [ -z "${BUGWORLD_PREBUILT_GENERATOR_SHA256:-}" ]; then
        export GENERATOR_BIN; return 0
    fi
    if [ -n "${BUGWORLD_PREBUILT_GENERATOR:-}" ] || [ -n "${BUGWORLD_PREBUILT_GENERATOR_SHA256:-}" ]; then
        local _path="${BUGWORLD_PREBUILT_GENERATOR:-}" _want="${BUGWORLD_PREBUILT_GENERATOR_SHA256:-}" _got="" _reason=""
        _want="$(printf '%s' "$_want" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
        if [ -z "$_path" ]; then _reason="no path supplied (BUGWORLD_PREBUILT_GENERATOR env var empty)"
        elif [ -z "$_want" ]; then _reason="SHA-256 env var missing/empty"
        elif [ "${#_want}" -ne 64 ]; then _reason="SHA-256 env var malformed (length ${#_want}, expected 64 hex chars)"
        else
            case "$_want" in
                *[!0-9a-f]*) _reason="SHA-256 env var malformed (non-hex characters)" ;;
                *)
                    if [ ! -f "$_path" ]; then _reason="file missing at supplied path (removed/quarantined after extraction?)"
                    elif ! command -v sha256sum >/dev/null 2>&1 && ! command -v shasum >/dev/null 2>&1; then _reason="no sha256sum/shasum tool available to verify"
                    else
                        _got="$(generator_sha256 "$_path" | tr '[:upper:]' '[:lower:]')"
                        if [ -z "$_got" ]; then _reason="hashing the file failed (unreadable/locked?)"
                        elif [ "$_got" != "$_want" ]; then _reason="SHA-256 mismatch (got $_got, want $_want)"
                        fi
                    fi ;;
            esac
        fi
        if [ -n "$_reason" ]; then
            echo "STOPPED: the bugworld-generator supplied by the wrapper could NOT be verified: $_reason (path '${_path:-<none>}'). It will NOT be run. Nothing will be deleted. Use a fresh installer download, or stop and ask for help."
            exit 1
        fi
        GENERATOR_BIN="$_path"; chmod +x "$GENERATOR_BIN" 2>/dev/null || true
        export GENERATOR_BIN
        echo "OK Generator supplied by the wrapper verified at start (SHA-256 checked): $GENERATOR_BIN"
        return 0
    fi
    local _script_dir _plat _cand _got
    _script_dir="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
    _plat="$(generator_platform_dir)"
    for _cand in \
        "$_script_dir/bugworld-generator" \
        "$_script_dir/../prebuilt/$_plat/bugworld-generator" \
        "$_script_dir/../../prebuilt/$_plat/bugworld-generator" \
        "$_script_dir/../src/bugworld-generator" \
        "${BUGHUB_ROOT:-}/go/bugworld-generator" \
        "${PROJECT_ROOT:-}/.bughub/go/bugworld-generator" \
        "${PROJECT_ROOT:-}/bugworld_project_1/.bughub/go/bugworld-generator"
    do
        case "$_cand" in /go/*|/.bughub/*|/bugworld_project_1/*) continue ;; esac
        [ -n "$_cand" ] && [ -f "$_cand" ] && [ -x "$_cand" ] || continue
        _got="$(generator_sha256 "$_cand" | tr '[:upper:]' '[:lower:]')"
        GENERATOR_BIN="$_cand"; export GENERATOR_BIN
        echo "OK Generator found beside the script/project (wrapper supplied none; SHA-256 ${_got:-unavailable}): $GENERATOR_BIN"
        return 0
    done
    echo "STOPPED: bugworld-generator was not supplied by the wrapper and was not found beside this script, in the prebuilt layout, or in the project's .bughub/go folder. The wrapper normally supplies it (verified prebuilt beside bugworld-generator.go source); without it this delete cannot prove what it would remove, and no Python substitute is used. Nothing will be deleted. Please use the full installer download, then run it again."
    exit 1
}
resolve_generator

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
    "$GENERATOR_BIN" find-runtime "$1"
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
    "$GENERATOR_BIN" empty-wrapper "$1"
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
            echo "STOPPED: removing the empty wrapper $_root failed; it has NOT been verified gone. Inspect what remains and retry exactly: delete_ipo_regime.v2.5-draft5.sh --project $_root"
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
    "$GENERATOR_BIN" declared-hierarchy "$1/.bughub/config/bughub.json" 2>/dev/null || true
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
    "$GENERATOR_BIN" machine-scan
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
# $2 = before|after. Generator heartbeat-delete reads/updates only
# mcp_activations in .bughub/db/bugbase.db when it exists (journal-
# first installs may have no database yet — then it reports the
# journal state and creates nothing); never reads secret vault
# contents. Before:
# report the latest activation state and heartbeat age. After the
# services have been stopped: if the server recorded its own graceful
# stop, record that here; otherwise mark any still-open activation
# presumed_stopped (stopped_at stays NULL, last heartbeat preserved)
# and record that — certainty is never claimed for an ungraceful end.
heartbeat_delete_record() {
    local _pair="$1" _phase="$2"
    "$GENERATOR_BIN" heartbeat-delete "$_pair/.bughub/db/bugbase.db" "$_phase" || true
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
    "$GENERATOR_BIN" listeners "$1" 2>/dev/null || true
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
    "$GENERATOR_BIN" descendants "$1" 2>/dev/null || true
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
# Scoped Bugworld port purge (Dbug approved 2026-12-20, after RUN7;
# RUN22.4 / v2.5-draft5 hardening, Love ruling 2026-12-28).
# Scans ONLY Bugworld ports (2004/2005/2026 and 5004/5005/5026 ..
# 5904/5905/5926). It acts only on the ports this operation needs, so
# other Bugworld installs are reported, never killed. A holder is
# identified (PID/name/path/cmdline/health). Provably ours (cmdline/cwd
# inside a Bugworld install, or Bugworld health signature) is stopped
# as a process tree, graceful then force. A foreign holder needs the
# typed phrase PURGE FOREIGN PROCESS <pid>; PID <= 4 and this script's
# own ancestry are never touched. BUGWORLD_PURGE_PORTS overrides the
# scan list (test hook for throwaway ports).
#
# Hardening: needed ports are probed and reported first, one
# timestamped line per needed port (checking / holder / action /
# finished-free), then the wider canonical scan reports progress.
# Every phase is named (port probe, process identification, health
# probe, waiting for user input, stopping a process, verifying ports
# free), long waits heartbeat, and the whole purge has an overall
# deadline (BUGWORLD_PURGE_TIMEOUT_SECONDS, default 120;
# BUGWORLD_PURGE_HEARTBEAT_SECONDS, default 5;
# BUGWORLD_PURGE_PROBE_TIMEOUT_SECONDS, default 10, caps one listener
# or health probe). Existing inner bounds kept: health 2s per path,
# graceful stop wait 5s, verify wait 10s, listener tool 10s. On any
# bound or refusal it stops in plain words naming phase, port, holder
# if known, and the safe next step. A foreign holder is never purged
# silently.
# ---------------------------------------------------------------------------
PURGE_START_EPOCH=0
PURGE_DEADLINE_EPOCH=0
PURGE_TIMEOUT_SECONDS=120
PURGE_HEARTBEAT_SECONDS=5
PURGE_PROBE_TIMEOUT_SECONDS=10
PURGE_LAST_HEARTBEAT_EPOCH=0
PURGE_PHRASE=""
PURGE_CLASS_OURS=0
PURGE_CLASS_PROOF=""
PURGE_CLASS_CACHE=" "
PURGE_BOUNDED_OUTPUT=""
PURGE_BOUNDED_ERROR=""
purge_ts() { date '+%Y-%m-%dT%H:%M:%S%z'; }
purge_now() { date '+%s'; }
purge_log() {
  # $1 = phase, $2 = message
  echo "[$(purge_ts)] purge phase=$1: $2"
}
purge_elapsed() { echo $(( $(purge_now) - PURGE_START_EPOCH )); }
purge_remaining() { echo $(( PURGE_DEADLINE_EPOCH - $(purge_now) )); }
purge_stop() {
  # $1 phase, $2 port, $3 holder, $4 reason, $5 safe next step
  echo "[$(purge_ts)] STOPPED: phase=$1; port=${2:-unknown}; holder=${3:-unknown}; $4 Safe next step: $5 No foreign holder was purged silently."
}
purge_check_deadline() {
  # $1 phase, $2 port, $3 holder. Returns 1 (after printing STOPPED)
  # when the overall purge deadline has passed.
  if [ "$(purge_now)" -ge "$PURGE_DEADLINE_EPOCH" ]; then
    purge_stop "$1" "${2:-unknown}" "${3:-unknown}" \
      "the overall port-purge deadline of ${PURGE_TIMEOUT_SECONDS}s was reached after $(purge_elapsed)s, so the purge stopped instead of waiting silently." \
      "check the holder named above (if any), stop it yourself only if you recognise it, then rerun; or rerun with BUGWORLD_PURGE_TIMEOUT_SECONDS set higher if the machine is simply slow."
    return 1
  fi
  return 0
}
purge_heartbeat() {
  # $1 phase, $2 port, $3 holder, $4 message
  local _now
  _now="$(purge_now)"
  if [ $((_now - PURGE_LAST_HEARTBEAT_EPOCH)) -ge "$PURGE_HEARTBEAT_SECONDS" ]; then
    PURGE_LAST_HEARTBEAT_EPOCH="$_now"
    purge_log "$1" "heartbeat after $(purge_elapsed)s (deadline ${PURGE_TIMEOUT_SECONDS}s); port=${2:-unknown}; holder=${3:-unknown}; $4"
  fi
}
purge_run_bounded() {
  # $1 phase, $2 port, $3 holder, rest = command/function + args.
  # Runs it with heartbeat + overall-deadline polling; output lands in
  # PURGE_BOUNDED_OUTPUT / PURGE_BOUNDED_ERROR. Returns the command's
  # status, or 124 when the deadline stopped it (STOPPED printed).
  local _phase="$1" _port="$2" _holder="$3" _tmp _bg _rc
  shift 3
  _tmp="$(mktemp "${TMPDIR:-/tmp}/bugworld-purge.XXXXXX")" || {
    purge_stop "$_phase" "$_port" "$_holder" "a temporary file for purge probe output could not be created." \
      "free space / fix TMPDIR permissions, then rerun."
    return 124
  }
  "$@" >"$_tmp" 2>"$_tmp.err" &
  _bg=$!
  while kill -0 "$_bg" 2>/dev/null; do
    if [ "$(purge_now)" -ge "$PURGE_DEADLINE_EPOCH" ]; then
      kill "$_bg" 2>/dev/null || true
      wait "$_bg" 2>/dev/null || true
      PURGE_BOUNDED_OUTPUT="$(cat "$_tmp" 2>/dev/null || true)"
      PURGE_BOUNDED_ERROR="$(cat "$_tmp.err" 2>/dev/null || true)"
      rm -f "$_tmp" "$_tmp.err"
      purge_check_deadline "$_phase" "$_port" "$_holder" || true
      return 124
    fi
    purge_heartbeat "$_phase" "$_port" "$_holder" "still waiting for the probe to finish."
    sleep 0.2
  done
  _rc=0; wait "$_bg" 2>/dev/null || _rc=$?
  PURGE_BOUNDED_OUTPUT="$(cat "$_tmp" 2>/dev/null || true)"
  PURGE_BOUNDED_ERROR="$(cat "$_tmp.err" 2>/dev/null || true)"
  rm -f "$_tmp" "$_tmp.err"
  return "$_rc"
}
bugworld_canonical_ports() {
  if [ -n "${BUGWORLD_PURGE_PORTS:-}" ]; then echo "$BUGWORLD_PURGE_PORTS" | tr ',' ' '; return; fi
  local _p="2004 2005 2026" _b
  for _b in 5000 5100 5200 5300 5400 5500 5600 5700 5800 5900; do
    _p="$_p $((_b+4)) $((_b+5)) $((_b+26))"
  done
  echo "$_p"
}
purge_listeners() {
  # Prints port|address|pid lines for the given ports. Exit 2 with a
  # __PURGE_ERROR__ line when no listener tool can answer: an unknown
  # port state must never read as "free". Tool order ss (Linux),
  # lsof (macOS), netstat. Each tool call is timeout-bounded.
  local _timeout="$PURGE_PROBE_TIMEOUT_SECONDS" _remaining
  _remaining="$(purge_remaining)"
  [ "$_remaining" -lt "$_timeout" ] && _timeout="$_remaining"
  [ "$_timeout" -lt 1 ] && _timeout=1
  if [ -z "${GENERATOR_BIN:-}" ] || [ ! -x "$GENERATOR_BIN" ]; then
    echo "__PURGE_ERROR__|bugworld-generator is not available, so the listener probe cannot run (the wrapper normally supplies the verified generator; no Python substitute is used)"
    return 2
  fi
  "$GENERATOR_BIN" purge-listeners "$_timeout" "$@"
}
purge_health_signature() {
  # Overall health budget: 2s per path, 4s total, capped by the
  # purge deadline remaining.
  local _timeout=4 _remaining
  _remaining="$(purge_remaining)"
  [ "$_remaining" -lt "$_timeout" ] && _timeout="$_remaining"
  [ "$_timeout" -lt 1 ] && _timeout=1
  "$GENERATOR_BIN" health-signature "$1" "$2" "$_timeout" 2>/dev/null
}
purge_process_cmdline() {
  local _pid="$1" _cmd=""
  if [ -r "/proc/$_pid/cmdline" ]; then
    _cmd="$(tr '\0' ' ' < "/proc/$_pid/cmdline" 2>/dev/null || true)"
  fi
  if [ -z "$_cmd" ] && command -v ps >/dev/null 2>&1; then
    _cmd="$(ps -p "$_pid" -o command= 2>/dev/null || true)"
  fi
  echo "$_cmd"
}
purge_describe() {
  local _pid="$1" _addr="$2" _name _cmd _cwd _exe
  _name="$(cat "/proc/$_pid/comm" 2>/dev/null || true)"
  if [ -z "$_name" ] && command -v ps >/dev/null 2>&1; then
    _name="$(ps -p "$_pid" -o comm= 2>/dev/null | sed 's/^ *//;s/ *$//' || true)"
  fi
  _cmd="$(purge_process_cmdline "$_pid")"
  _cwd="$(readlink "/proc/$_pid/cwd" 2>/dev/null || true)"
  _exe="$(readlink "/proc/$_pid/exe" 2>/dev/null || true)"
  purge_log "process identification" "holder: PID $_pid, process '${_name:-unknown}', exe '${_exe:-unknown}', cwd '${_cwd:-unknown}', listening on $_addr, command line: ${_cmd:-(unavailable)}"
}
purge_process_alive() {
  # A zombie is stopped already (its parent has not reaped it yet);
  # kill -0 alone would wait the full bound on a dead holder.
  local _pid="$1" _state=""
  kill -0 "$_pid" 2>/dev/null || return 1
  if [ -r "/proc/$_pid/stat" ]; then
    _state="$(sed 's/^.*) //' "/proc/$_pid/stat" 2>/dev/null | cut -d' ' -f1)"
  elif command -v ps >/dev/null 2>&1; then
    _state="$(ps -p "$_pid" -o stat= 2>/dev/null | cut -c1)"
  fi
  [ "$_state" = "Z" ] && return 1
  return 0
}
purge_classify() {
  # $1 pid, $2 port, $3 address. Sets PURGE_CLASS_OURS/PROOF.
  # Returns 0 classified, 1 deadline (STOPPED already printed).
  local _pid="$1" _port="$2" _addr="$3" _cmd _cwd _exe _rc
  case "$PURGE_CLASS_CACHE" in
    *" $_pid:$_port=1p "*) PURGE_CLASS_OURS=1; PURGE_CLASS_PROOF="command line/path inside a Bugworld install"
      purge_log "process identification" "port $_port holder PID $_pid: classification reused (provably Bugworld)."; return 0;;
    *" $_pid:$_port=1h "*) PURGE_CLASS_OURS=1; PURGE_CLASS_PROOF="Bugworld health signature"
      purge_log "process identification" "port $_port holder PID $_pid: classification reused (provably Bugworld)."; return 0;;
    *" $_pid:$_port=0 "*) PURGE_CLASS_OURS=0; PURGE_CLASS_PROOF="no Bugworld path or health signature"
      purge_log "process identification" "port $_port holder PID $_pid: classification reused (not provably Bugworld)."; return 0;;
  esac
  purge_log "process identification" "port $_port: identifying holder PID $_pid."
  purge_describe "$_pid" "$_addr"
  purge_check_deadline "process identification" "$_port" "PID $_pid" || return 1
  _cmd="$(purge_process_cmdline "$_pid")"
  _cwd="$(readlink "/proc/$_pid/cwd" 2>/dev/null || true)"
  _exe="$(readlink "/proc/$_pid/exe" 2>/dev/null || true)"
  case "$_cmd $_cwd $_exe" in
    *"/.bughub/"*|*"/dbug/"*|*"bugworld_project"*)
      PURGE_CLASS_OURS=1; PURGE_CLASS_PROOF="command line/path inside a Bugworld install"
      PURGE_CLASS_CACHE="$PURGE_CLASS_CACHE$_pid:$_port=1p "
      purge_log "process identification" "port $_port holder PID $_pid: provably Bugworld ($PURGE_CLASS_PROOF); no health probe needed."
      return 0;;
  esac
  purge_log "health probe" "port $_port holder PID $_pid: path does not prove Bugworld; probing http://127.0.0.1:$_port/bughub/v1/health then /health (2s bound per path)."
  _rc=0; purge_run_bounded "health probe" "$_port" "PID $_pid" purge_health_signature "$_port" "$_pid" || _rc=$?
  if [ "$_rc" -eq 124 ]; then return 1; fi
  if [ "$_rc" -eq 0 ]; then
    PURGE_CLASS_OURS=1; PURGE_CLASS_PROOF="Bugworld health signature"
    purge_log "health probe" "port $_port holder PID $_pid: Bugworld health signature matched (${PURGE_BOUNDED_OUTPUT:-health ok})."
  else
    PURGE_CLASS_OURS=0; PURGE_CLASS_PROOF="no Bugworld path or health signature"
    purge_log "health probe" "port $_port holder PID $_pid: no Bugworld health signature; treating as foreign unless you confirm by typed phrase."
  fi
  if [ "$PURGE_CLASS_OURS" -eq 1 ]; then
    PURGE_CLASS_CACHE="$PURGE_CLASS_CACHE$_pid:$_port=1h "
  else
    PURGE_CLASS_CACHE="$PURGE_CLASS_CACHE$_pid:$_port=0 "
  fi
  purge_check_deadline "health probe" "$_port" "PID $_pid" || return 1
  return 0
}
purge_read_phrase() {
  # $1 pid, $2 port. Reads one line from fd 3 with heartbeat and the
  # overall deadline; result in PURGE_PHRASE. Returns 0 line read,
  # 1 deadline (STOPPED printed). EOF reads as an empty line (refusal).
  local _pid="$1" _port="$2" _char _rc
  PURGE_PHRASE=""
  purge_log "waiting for user input" "port $_port holder PID $_pid is FOREIGN. It will NOT be stopped unless you type exactly: PURGE FOREIGN PROCESS $_pid"
  purge_log "waiting for user input" "type the words and press Enter, or press Enter alone to stop safely. Waiting up to the purge deadline (${PURGE_TIMEOUT_SECONDS}s overall; $(purge_remaining)s left); heartbeat every ${PURGE_HEARTBEAT_SECONDS}s."
  printf 'Type the words, or press Enter to stop safely: '
  while true; do
    _char=""
    _rc=0; IFS= read -r -t 1 -n 1 _char <&3 || _rc=$?
    if [ "$_rc" -gt 128 ]; then
      if [ "$(purge_now)" -ge "$PURGE_DEADLINE_EPOCH" ]; then
        echo
        purge_check_deadline "waiting for user input" "$_port" "PID $_pid" || true
        return 1
      fi
      purge_heartbeat "waiting for user input" "$_port" "PID $_pid" "still waiting for you to type the foreign-holder phrase or press Enter to stop safely."
      continue
    fi
    if [ "$_rc" -ne 0 ]; then
      echo
      purge_log "waiting for user input" "port $_port holder PID $_pid: input ended (EOF) with no phrase; treating as refusal."
      PURGE_PHRASE=""
      return 0
    fi
    case "$_char" in
      "") echo; return 0;;
      "$(printf '\177')"|"$(printf '\010')") PURGE_PHRASE="${PURGE_PHRASE%?}";;
      *) PURGE_PHRASE="$PURGE_PHRASE$_char";;
    esac
    if [ "$(purge_now)" -ge "$PURGE_DEADLINE_EPOCH" ]; then
      echo
      purge_check_deadline "waiting for user input" "$_port" "PID $_pid" || true
      return 1
    fi
  done
}
purge_stop_tree() {
  # $1 pid, $2 port. Returns 0 stopped, 1 would not stop,
  # 2 deadline (STOPPED already printed).
  local _pid="$1" _port="$2" _desc _p _w=0 _rc
  purge_log "stopping a process" "port $_port: identifying descendants of holder PID $_pid before stopping its tree."
  _rc=0
  purge_run_bounded "process identification" "$_port" "PID $_pid" "$GENERATOR_BIN" descendants "$_pid" || _rc=$?
  if [ "$_rc" -eq 124 ]; then return 2; fi
  _desc="$PURGE_BOUNDED_OUTPUT"
  if [ "$_rc" -ne 0 ]; then
    purge_log "process identification" "port $_port holder PID $_pid: descendant list unavailable (probe status $_rc); stopping the holder itself only."
    _desc=""
  fi
  purge_log "stopping a process" "port $_port: stopping process tree: $_pid${_desc:+ descendants $_desc} (graceful first, 5s bound, then force)."
  for _p in $_desc "$_pid"; do [ "$_p" -gt 4 ] && kill "$_p" 2>/dev/null || true; done
  while purge_process_alive "$_pid" && [ "$_w" -lt 5 ]; do
    if [ "$(purge_now)" -ge "$PURGE_DEADLINE_EPOCH" ]; then
      purge_check_deadline "stopping a process" "$_port" "PID $_pid" || true
      return 2
    fi
    purge_heartbeat "stopping a process" "$_port" "PID $_pid" "waiting for the holder to stop gracefully (${_w}s of 5s)."
    sleep 1; _w=$((_w+1))
  done
  for _p in $_desc "$_pid"; do
    if [ "$_p" -gt 4 ] && purge_process_alive "$_p"; then
      purge_log "stopping a process" "port $_port: holder tree PID $_p still alive after graceful wait; forcing stop."
      kill -9 "$_p" 2>/dev/null || true
    fi
  done
  if purge_process_alive "$_pid"; then
    purge_heartbeat "stopping a process" "$_port" "PID $_pid" "waiting 1s after forced stop."
    sleep 1
  fi
  if purge_process_alive "$_pid"; then
    purge_log "stopping a process" "port $_port: holder PID $_pid is still alive after graceful + forced stop."
    return 1
  fi
  purge_log "stopping a process" "port $_port: holder PID $_pid stopped."
  return 0
}
purge_probe() {
  # $1 label, rest = ports. Sets PURGE_BOUNDED_OUTPUT to holder lines.
  # Returns 0 probed, 1 deadline, 2 probe error (STOPPED printed for
  # both failures; caller decides whether a wider-scan error blocks).
  local _label="$1" _rc _first
  shift
  _rc=0; purge_run_bounded "port probe" "${1:-unknown}" "unknown" purge_listeners "$@" || _rc=$?
  if [ "$_rc" -eq 124 ]; then return 1; fi
  _first="$(printf '%s\n' "$PURGE_BOUNDED_OUTPUT" | head -n 1)"
  case "$_first" in
    __PURGE_ERROR__*)
      purge_stop "port probe" "${1:-unknown}" "unknown" \
        "$_label probe could not determine who holds the port(s): ${_first#__PURGE_ERROR__|}. An unknown port state is never treated as free." \
        "install or repair ss (Linux) / lsof (macOS), or identify the holder yourself, then rerun. (The probe itself is bugworld-generator; no Python is needed.)"
      return 2;;
  esac
  if [ "$_rc" -ne 0 ]; then
    purge_stop "port probe" "${1:-unknown}" "unknown" \
      "$_label probe failed with status $_rc${PURGE_BOUNDED_ERROR:+: $PURGE_BOUNDED_ERROR}. An unknown port state is never treated as free." \
      "identify the holder yourself, then rerun."
    return 2
  fi
  return 0
}
purge_bugworld_ports() {
  # $1 = space-separated ports this operation needs.
  local _need=" $1 " _needed="$1" _canonical _wider="" _port _addr _pid
  local _holders _wider_holders _purged="" _confirmed=" " _rc _still _w _attempt
  local _holder_count _wider_count _start_elapsed
  PURGE_TIMEOUT_SECONDS="${BUGWORLD_PURGE_TIMEOUT_SECONDS:-120}"
  PURGE_HEARTBEAT_SECONDS="${BUGWORLD_PURGE_HEARTBEAT_SECONDS:-5}"
  PURGE_PROBE_TIMEOUT_SECONDS="${BUGWORLD_PURGE_PROBE_TIMEOUT_SECONDS:-10}"
  PURGE_START_EPOCH="$(purge_now)"
  case "$PURGE_TIMEOUT_SECONDS" in ''|*[!0-9]*|0)
    purge_stop "configuration" "unknown" "unknown" \
      "BUGWORLD_PURGE_TIMEOUT_SECONDS='$PURGE_TIMEOUT_SECONDS' is not a positive whole number of seconds." \
      "unset it for the 120s default or set a positive whole number, then rerun."
    return 1;;
  esac
  case "$PURGE_HEARTBEAT_SECONDS" in ''|*[!0-9]*|0) PURGE_HEARTBEAT_SECONDS=5;; esac
  case "$PURGE_PROBE_TIMEOUT_SECONDS" in ''|*[!0-9]*|0) PURGE_PROBE_TIMEOUT_SECONDS=10;; esac
  PURGE_DEADLINE_EPOCH=$((PURGE_START_EPOCH + PURGE_TIMEOUT_SECONDS))
  PURGE_LAST_HEARTBEAT_EPOCH="$PURGE_START_EPOCH"
  PURGE_CLASS_CACHE=" "
  _canonical="$(bugworld_canonical_ports)"
  for _port in $_canonical; do
    case "$_need" in *" $_port "*) ;; *) _wider="$_wider $_port";; esac
  done
  purge_log "port probe" "scoped Bugworld port purge started; deadline ${PURGE_TIMEOUT_SECONDS}s, heartbeat ${PURGE_HEARTBEAT_SECONDS}s. Acting only on ports this operation needs:$_needed"
  # Needed ports first, one checking line per port.
  for _port in $_needed; do
    purge_log "port probe" "port $_port: checking who holds it."
  done
  _rc=0; purge_probe "needed-port" $_needed || _rc=$?
  [ "$_rc" -ne 0 ] && return 1
  _holders="$PURGE_BOUNDED_OUTPUT"
  for _port in $_needed; do
    _holder_count="$(printf '%s\n' "$_holders" | awk -F'|' -v p="$_port" '$1==p{c++} END{print c+0}')"
    if [ "$_holder_count" -eq 0 ]; then
      purge_log "port probe" "port $_port: no holder found; free on loopback so far."
    else
      printf '%s\n' "$_holders" | awk -F'|' -v p="$_port" '$1==p{print $2"|"$3}' | while IFS='|' read -r _addr _pid; do
        purge_log "port probe" "port $_port: holder PID ${_pid:-unknown} listening on $_addr."
      done
    fi
  done
  purge_check_deadline "port probe" "unknown" "unknown" || return 1
  # Wider canonical scan, with progress; other installs are reported,
  # never killed. A wider-scan probe failure is reported plainly but
  # does not block the needed ports, whose state is already known.
  _wider_holders=""
  if [ -n "${_wider# }" ]; then
    _wider_count="$(echo $_wider | wc -w | tr -d ' ')"
    purge_log "port probe" "wider Bugworld scan: checking $_wider_count other canonical port(s) for reporting only (never acted on):$_wider"
    _start_elapsed="$(purge_elapsed)"
    _rc=0; purge_probe "wider-scan" $_wider || _rc=$?
    if [ "$_rc" -eq 1 ]; then return 1; fi
    if [ "$_rc" -eq 2 ]; then
      purge_log "port probe" "wider Bugworld scan could not complete (see STOPPED line above); continuing with the needed ports only, whose state is known. Other Bugworld installs, if any, were not identified and will not be touched."
      _wider_holders=""
    else
      _wider_holders="$PURGE_BOUNDED_OUTPUT"
      purge_log "port probe" "wider Bugworld scan finished in $(( $(purge_elapsed) - _start_elapsed ))s; holder line(s) on other ports: $(printf '%s' "$_wider_holders" | grep -c . || true)."
    fi
  fi
  # Pass 1: confirm every foreign holder BEFORE stopping anything, so
  # a refusal leaves all holders untouched. Read from fd 3 (saved
  # stdin) because the holder loop itself consumes stdin.
  exec 3<&0 || true
  while IFS='|' read -r _port _addr _pid; do
    [ -n "${_port:-}" ] && [ -n "${_pid:-}" ] || continue
    case "$_addr" in 127.0.0.1:*|\[::1\]:*) ;; *) continue;; esac
    case "$_need" in *" $_port "*) ;; *) continue;; esac
    if [ "$_pid" -le 4 ] || [ "$_pid" = "$$" ] || [ "$_pid" = "$PPID" ]; then continue; fi
    purge_classify "$_pid" "$_port" "$_addr" || return 1
    if [ "$PURGE_CLASS_OURS" -ne 1 ]; then
      purge_read_phrase "$_pid" "$_port" || return 1
      if [ "$PURGE_PHRASE" != "PURGE FOREIGN PROCESS $_pid" ]; then
        purge_stop "waiting for user input" "$_port" "PID $_pid" \
          "the foreign holder was not confirmed by the exact typed phrase, so it was not purged and no holders were stopped." \
          "stop that process yourself if you recognise it, or rerun and type PURGE FOREIGN PROCESS $_pid exactly."
        return 1
      fi
      purge_log "waiting for user input" "port $_port holder PID $_pid: foreign-holder purge confirmed by typed phrase."
      _confirmed="$_confirmed$_pid "
    fi
  done <<< "$_holders"
  # Report wider-scan holders (never acted on).
  if [ -n "$_wider_holders" ]; then
    while IFS='|' read -r _port _addr _pid; do
      [ -n "${_port:-}" ] || continue
      purge_log "port probe" "info: port $_port holder PID ${_pid:-unknown} on $_addr is not needed by this operation; left alone."
    done <<< "$_wider_holders"
  fi
  # Pass 2: act on needed-port holders only.
  while IFS='|' read -r _port _addr _pid; do
    [ -n "${_port:-}" ] || continue
    case "$_addr" in
      127.0.0.1:*|\[::1\]:*) ;;
      *) purge_log "port probe" "port $_port: non-loopback listener $_addr PID ${_pid:-unknown}; action: not touched."
         continue;;
    esac
    if [ -z "${_pid:-}" ]; then
      purge_stop "process identification" "$_port" "unknown (not visible to this user)" \
        "the port is held by a process this user cannot identify, so it cannot be proven Bugworld or safely purged." \
        "identify it with ss -ltnp 'sport = :$_port' (Linux) or lsof -nP -iTCP:$_port -sTCP:LISTEN (macOS), stop it yourself only if you recognise it, then rerun."
      return 1
    fi
    if [ "$_pid" -le 4 ] || [ "$_pid" = "$$" ] || [ "$_pid" = "$PPID" ]; then
      purge_stop "process identification" "$_port" "PID $_pid" \
        "the holder is protected (PID <= 4 or this script/its parent) and is never purged." \
        "choose different ports or stop the owning service through its own controls, then rerun."
      return 1
    fi
    purge_classify "$_pid" "$_port" "$_addr" || return 1
    if [ "$PURGE_CLASS_OURS" -eq 1 ]; then
      purge_log "stopping a process" "port $_port holder PID $_pid: provably Bugworld ($PURGE_CLASS_PROOF); action: purging."
    else
      case "$_confirmed" in
        *" $_pid "*) purge_log "stopping a process" "port $_port holder PID $_pid: foreign holder confirmed by typed phrase in pass 1; action: purging.";;
        *) purge_stop "waiting for user input" "$_port" "PID $_pid" \
             "the foreign holder was not confirmed by typed phrase, so it was not purged." \
             "rerun and type PURGE FOREIGN PROCESS $_pid exactly, or stop it yourself if you recognise it."
           return 1;;
      esac
    fi
    _rc=0; purge_stop_tree "$_pid" "$_port" || _rc=$?
    if [ "$_rc" -eq 2 ]; then return 1; fi
    if [ "$_rc" -ne 0 ]; then
      purge_stop "stopping a process" "$_port" "PID $_pid" \
        "the holder would not stop within the graceful (5s) + forced stop bounds." \
        "check whether PID $_pid is stuck or owned by another user, stop it through its own controls, then rerun."
      return 1
    fi
    _purged="$_purged $_port/PID$_pid"
    purge_log "stopping a process" "port $_port holder PID $_pid: action finished; verifying the port is free next."
  done <<< "$_holders"
  # Verify needed ports free (10s bound, heartbeat, deadline-capped).
  purge_log "verifying ports free" "checking needed port(s) are free on loopback:$_needed (10s bound)."
  _w=0; _attempt=0; _still=""
  while true; do
    _attempt=$((_attempt+1))
    _rc=0; purge_probe "verify" $_needed || _rc=$?
    [ "$_rc" -ne 0 ] && return 1
    _still=""
    while IFS='|' read -r _port _addr _pid; do
      [ -n "${_port:-}" ] || continue
      case "$_need" in *" $_port "*) case "$_addr" in 127.0.0.1:*|\[::1\]:*) _still="$_still $_port/PID${_pid:-unknown}";; esac;; esac
    done <<< "$PURGE_BOUNDED_OUTPUT"
    if [ -z "$_still" ]; then
      purge_log "verifying ports free" "attempt $_attempt: needed port(s) are free on loopback."
      break
    fi
    if [ "$_w" -ge 10 ]; then
      purge_stop "verifying ports free" "${_still# }" "see port/PID list" \
        "Bugworld port(s) still busy after the 10s verify wait:$_still." \
        "identify the remaining holder(s), stop them only if you recognise them, then rerun."
      return 1
    fi
    purge_heartbeat "verifying ports free" "${_still# }" "see port/PID list" "still busy:$_still; waiting (${_w}s of 10s)."
    purge_check_deadline "verifying ports free" "${_still# }" "see port/PID list" || return 1
    sleep 1; _w=$((_w+1))
  done
  for _port in $_needed; do
    purge_log "verifying ports free" "port $_port: finished; free on loopback."
  done
  purge_log "verifying ports free" "purge verified in $(purge_elapsed)s: needed Bugworld ports are free on loopback.${_purged:+ Purged:$_purged}"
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
            echo "Note: an EMPTY leftover Bugworld wrapper also exists at $_wpath (no pair, no servers, no files). It is not an install and will NOT be touched by this run; remove it separately with: delete_ipo_regime.v2.5-draft5.sh --project $_wpath"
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
            echo "STOPPED: the scan stopped early ($SCAN_ERROR) and no shallow install was proven, so whether an install exists is UNKNOWN. Nothing has been deleted. If you know the project folder, run: delete_ipo_regime.v2.5-draft5.sh --project <folder>"
        elif [ "$SCAN_TRUNCATED" = "true" ]; then
            echo "STOPPED: nothing was found within the scan bound and the scan was truncated, so whether an install exists beyond the bound is UNKNOWN. Nothing has been deleted. If you know the project folder, run: delete_ipo_regime.v2.5-draft5.sh --project <folder>"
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
        echo "If you really mean to remove that half, run: delete_ipo_regime.v2.5-draft5.sh --allow-outside-home --dbug-root $PROJECT_ROOT/dbug --bughub-root $PROJECT_ROOT/.bughub"
        exit 1
    fi
    if [ "$_top_both" = "true" ] && [ "$_marker" != "true" ] && [ "${#_pairs[@]}" -lt 2 ]; then
        echo "WARNING: $PROJECT_ROOT holds dbug + .bughub but no hierarchy/bughub/services manifest marker; it may be incomplete or foreign. The whole folder $PROJECT_ROOT would be deleted."
    fi
    # Ports of every pair (3 x instances), read before anything stops,
    # for the post-deletion free-port proof.
    _project_ports="$("$GENERATOR_BIN" project-ports "${_pairs[@]}"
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
            echo "Nothing outside $PROJECT_ROOT was touched. Fix the cause above, then rerun: delete_ipo_regime.v2.5-draft5.sh --project $PROJECT_ROOT"
            exit 1
        fi
    done
    # Foreign Orchestrator journal/owner files preserved by pair deletes
    # inside this project must move OUTSIDE the project tree before the
    # recursive removal below, so they are never deleted by this run.
    _proj_parent="$(dirname "$PROJECT_ROOT")"
    find "$PROJECT_ROOT" -type f -name '*.foreign-preserved-*.json' 2>/dev/null | while IFS= read -r _pres; do
        _dest="$_proj_parent/$(basename "$_pres")"; _c=1
        while [ -e "$_dest" ]; do _dest="$_proj_parent/$(basename "$_pres" .json)-$_c.json"; _c=$((_c+1)); done
        if mv -- "$_pres" "$_dest"; then
            echo "PRESERVED, never deleted: $_pres moved outside the project tree to $_dest"
        else
            echo "STOPPED: preserved foreign file $_pres could not be moved outside the project tree; project folder NOT removed."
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


# --- v2.4 Orchestrator owner/journal handling ------------------------------
# Delete via owner+pid: runtime/orchestrator-owner.json (written by the
# Go bootstrap) must name THIS .bughub root and the same pid as
# runtime/orchestrator.pid, and that pid must be provably ours, before
# it is stopped on the owner's word. Journal+owner in runtime/ are
# handled explicitly: our own are removed after stopping; a FOREIGN
# journal/owner (root mismatch) is NEVER deleted — it is moved outside
# the tree to a preserved sibling file and reported, so no leftover
# journal is mistaken for this install's own.
orchestrator_json_field() { # $1 file $2 field
    "$GENERATOR_BIN" json-get "$1" "$2" 2>/dev/null
}
preserve_foreign_runtime_file() { # $1 file $2 preserve-dir $3 label
    local _dest="$2/$(basename "$1" .json).foreign-preserved-$(date -u +%Y%m%d-%H%M%S).json"
    mkdir -p "$2"
    if mv -- "$1" "$_dest"; then
        echo "FOREIGN ${3} preserved, NOT deleted: $_dest (it belongs to a different Bug World root)"
    else
        echo "STOPPED: could not preserve foreign ${3} at $1; nothing further will be deleted."
        exit 1
    fi
}
handle_orchestrator_runtime() { # $1 hub $2 preserve-dir
    local _hub="$1" _preserve="$2" _root
    local _journal="$_hub/runtime/orchestrator-journal.json" _owner="$_hub/runtime/orchestrator-owner.json"
    local _bw_journal="$_hub/runtime/bugworld-journal.json"
    if [ -f "$_bw_journal" ]; then
        _root="$(orchestrator_json_field "$_bw_journal" bughub_root)"
        if [ -n "$_root" ] && [ "$_root" != "$_hub" ]; then
            preserve_foreign_runtime_file "$_bw_journal" "$_preserve" "Bugworld journal"
        else
            rm -f -- "$_bw_journal"
            echo "Own Bugworld journal removed explicitly: $_bw_journal"
        fi
    fi
    if [ -f "$_journal" ]; then
        _root="$(orchestrator_json_field "$_journal" bughub_root)"
        if [ -n "$_root" ] && [ "$_root" != "$_hub" ]; then
            preserve_foreign_runtime_file "$_journal" "$_preserve" "Orchestrator journal"
        else
            rm -f -- "$_journal"
            echo "Own Orchestrator journal removed explicitly: $_journal"
        fi
    fi
    if [ -f "$_owner" ]; then
        _root="$(orchestrator_json_field "$_owner" bughub_root)"
        if [ -n "$_root" ] && [ "$_root" != "$_hub" ]; then
            preserve_foreign_runtime_file "$_owner" "$_preserve" "Orchestrator owner file"
        else
            rm -f -- "$_owner"
            echo "Own Orchestrator owner file removed explicitly: $_owner"
        fi
    fi
}
stop_orchestrator_owner_pid() { # $1 hub $2 pidfile
    local _hub="$1" _pidfile="$2"
    local _owner="$_hub/runtime/orchestrator-owner.json"
    local _owner_root="" _owner_pid="" _file_pid=""
    [ -f "$_pidfile" ] && _file_pid="$(tr -d '[:space:]' < "$_pidfile" | sed 's/^\xef\xbb\xbf//')"
    if [ -f "$_owner" ]; then
        _owner_root="$(orchestrator_json_field "$_owner" bughub_root)"
        _owner_pid="$(orchestrator_json_field "$_owner" pid)"
        if [ -n "$_owner_root" ] && [ "$_owner_root" != "$_hub" ]; then
            echo "Orchestrator owner file belongs to a different root ($_owner_root); it will NOT be used to stop anything and will be preserved, not deleted."
        elif [ -n "$_owner_pid" ] && [ -n "$_file_pid" ] && [ "$_owner_pid" != "$_file_pid" ]; then
            echo "Orchestrator owner pid ($_owner_pid) does not match pid file ($_file_pid); owner word alone will not stop anything."
        elif [ -n "$_owner_pid" ] && kill -0 "$_owner_pid" 2>/dev/null && pid_is_ours "$_owner_pid"; then
            echo "Stopping the control service via owner+pid (process $_owner_pid, root $_hub)..."
            stop_process_tree "$_owner_pid" "the control service" || exit 1
            echo "Stopped: the control service (process $_owner_pid)."
            return 0
        fi
    fi
    stop_by_pid_file "the control service" "$_pidfile"
}

# --- Optional second pair (v2.2) -------------------------------------------
POINTER_FILE="$BUGHUB_ROOT/config/second-pair-pointer.json"
POINTER_SECOND_PARENT=""
if [ "$SECOND_PAIR_ONLY" != "true" ] && [ -f "$POINTER_FILE" ]; then
    POINTER_SECOND_PARENT="$("$GENERATOR_BIN" json-get "$POINTER_FILE" second_pair_parent 2>/dev/null || true)"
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
PAIR_PORTS_EARLY="$("$GENERATOR_BIN" pair-ports "$BUGHUB_ROOT/config/bughub.json" "$(find_runtime_config "$DBUG_ROOT/workspace")" early)"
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
stop_orchestrator_owner_pid "$BUGHUB_ROOT" "$ORCHESTRATOR_PID_FILE"
stop_by_pid_file "your server (Go handler in IPO phase)" "$UBI_PID_FILE"
stop_by_pid_file "the unelevated UCI server (Go handler in IPO phase)" "$UCI_PID_FILE"
sleep 1
heartbeat_delete_record "$PARENT_DIR" after

# 2. If a port is still busy, look at who holds it. Kill only our own
#    process; anything else stops the script so a human can look.
# PSP cascade: ports from runtime config / bughub config / port
# binding record; no hard-coded year/canonical port fallback.
PAIR_PORTS="$("$GENERATOR_BIN" pair-ports "$BUGHUB_ROOT/config/bughub.json" "$(find_runtime_config "$DBUG_ROOT/workspace")" full)"
for _port in $PAIR_PORTS; do
    if [ "$QUIET_PAIR" = "true" ]; then
        echo "Quiet pair: port $_port check skipped (this pair binds no ports)."
        continue
    fi
    ensure_port_free "$_port" "$DBUG_ROOT" "$BUGHUB_ROOT" || exit 1
done
if [ "$QUIET_PAIR" = "true" ]; then echo "Quiet pair services stopped (it bound no ports)."; else echo "No services are running on this pair's loopback ports ($PAIR_PORTS)."; fi

# Six-only manifest reflection: report + mark stopped (see header).
"$GENERATOR_BIN" manifest-delete "$DBUG_ROOT"

# 3. Explicit Orchestrator journal/owner handling, then delete trees.
handle_orchestrator_runtime "$BUGHUB_ROOT" "$PARENT_DIR"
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
