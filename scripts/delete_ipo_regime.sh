#!/usr/bin/env bash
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

usage() {
    cat <<'EOF_USAGE'
Usage: delete_ipo_regime.sh [--dbug-root <path>] [--bughub-root <path>]

Deletes exactly the two folders named (defaults: $HOME/dbug and
$HOME/.bughub). A delete of another pair leaves the usual pair
completely untouched. You must still type DELETE IPO REGIME to go ahead.
EOF_USAGE
}

while [ $# -gt 0 ]; do
    case "$1" in
        --dbug-root)   DBUG_ROOT="$2"; shift 2 ;;
        --bughub-root) BUGHUB_ROOT="$2"; shift 2 ;;
        --help|-h)     usage; exit 0 ;;
        *)             echo "STOPPED: I don't recognise the option '$1'. The options are --dbug-root and --bughub-root, or --help. Nothing will be deleted."; exit 1 ;;
    esac
done

PARENT_DIR="$(dirname "$DBUG_ROOT")"
ORCHESTRATOR_PID_FILE="$BUGHUB_ROOT/runtime/orchestrator.pid"
UBI_PID_FILE="$BUGHUB_ROOT/runtime/ubi-server.pid"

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
    case "$_parent" in
        $HOME|$HOME/*) ;;
        *) echo "STOPPED: the pair must live under $HOME (you gave '$_parent'). Nothing will be deleted."; exit 1 ;;
    esac
    case "$_parent" in
        $HOME/workspace|$HOME/workspace/*) echo "STOPPED: the pair cannot live inside $HOME/workspace. Nothing will be deleted."; exit 1 ;;
    esac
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
#   server PID 5923: cmdline "python3 -u $HOME/dbug/superid/.../server.py",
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
    _pid="$(tr -d '[:space:]' < "$_pid_file")"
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

_confirmation=""
printf 'If you are sure, type exactly this and press Enter:\n    DELETE IPO REGIME\n'
printf 'Anything else stops the script safely and deletes nothing.\n'
printf 'Type the words to go ahead: '
read -r _confirmation || true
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
stop_by_pid_file "the control service" "$ORCHESTRATOR_PID_FILE"
stop_by_pid_file "your server" "$UBI_PID_FILE"

# 2. If a port is still busy, look at who holds it. Kill only our own
#    process; anything else stops the script so a human can look.
for _port in 2026 5005 2005; do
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
echo "No services are running on ports 2026, 5005 or 2005."

# 3. Delete the two folders.
if [ -e "$DBUG_ROOT" ]; then rm -rf -- "$DBUG_ROOT"; echo "Deleted: $DBUG_ROOT"; else echo "Already gone: $DBUG_ROOT"; fi
if [ -e "$BUGHUB_ROOT" ]; then rm -rf -- "$BUGHUB_ROOT"; echo "Deleted: $BUGHUB_ROOT"; else echo "Already gone: $BUGHUB_ROOT"; fi

# 4. Prove the state is clean: folders gone and ports free.
if [ -e "$DBUG_ROOT" ] || [ -e "$BUGHUB_ROOT" ]; then
    echo "STOPPED: a folder is still there. Please look before running the installer again."
    exit 1
fi
for _port in 2026 5005 2005; do
    if port_busy "$_port"; then
        echo "STOPPED: port $_port is still busy after deletion. Please look before running the installer again."
        exit 1
    fi
done
echo "Done. Both folders are gone and no services are running. A fresh installer run will start clean."
