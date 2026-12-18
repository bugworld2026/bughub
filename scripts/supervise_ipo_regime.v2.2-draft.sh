#!/usr/bin/env bash
# supervise_ipo_regime.v2.2-draft.sh — VM-restart resilience (v2.2 draft)
#
# Puts an existing Bugworld install under systemd supervision so its
# services come back after a process death or a machine/VM restart,
# in hierarchy order: dominant Orchestrator first, then subsidiary
# Orchestrators, then each pair's unelevated UCI and UBI servers.
#
# Douglas ruling 2026-12-18: ONLY the six servers run by default
# (Orchestrator + unelevated UCI + unelevated UBI per instance,
# pinging their bosses); no other services. This supervisor must NOT
# autostart anything else on VM restart -- explicitly not the Theia
# blueprint, and no canonical/other services (default: no). Later
# scripts check services_manifest.json for available services and
# whether the user wants them running before starting anything more.
#
# Usage: supervise_ipo_regime.v2.2-draft.sh <top-pair-dir> [--ensure]
#   <top-pair-dir>  folder holding the top sibling pair (.bughub + dbug),
#                   e.g. /home/hatch/bugworld_project_0. Flat sibling pairs
#                   are found among its bugworld_project_1..9 children.
#   --mark-stale    only mark stale UBI heartbeats presumed_stopped
#                   in each pair's bugbase.db, then exit (see below).
#   --ensure        idempotent recovery mode: re-link units into
#                   /etc/systemd/system if missing (e.g. after VM
#                   replacement, where /etc does not persist), reload,
#                   enable and start whatever is not running. Safe to
#                   run repeatedly; a no-op when everything is healthy.
#
# Canonical unit files live under persistent storage at
# <top-pair-dir>/.bughub/systemd/; /etc/systemd/system holds symlinks.
# Units are WantedBy=default.target (the target this guest reaches).
# This script never deletes or reinstalls a tenancy and never reads
# secret vault contents. It stops unmanaged (nohup) copies recorded
# in the pairs' runtime pid files before starting supervised ones.
set -euo pipefail

TOP="${1:?usage: $0 <top-pair-dir> [--ensure]}"
TOP="$(cd "$TOP" && pwd)"
UNIT_DIR="$TOP/.bughub/systemd"
mkdir -p "$UNIT_DIR"
NODE_BIN="$(command -v node)"
PY_BIN="$(command -v python3)"

# Collect pair dirs top-first (hierarchy order).
# Flat layout: top pair plus bugworld_project_1..9 siblings inside it.
PAIRS=("$TOP")
for n in 1 2 3 4 5 6 7 8 9; do
  d="$TOP/bugworld_project_$n"
  [ -d "$d/.bughub" ] && [ -d "$d/dbug" ] && PAIRS+=("$d")
done

unit_for() { echo "bughub-pair$1-$2.service"; }

mark_stale() {
  # Unelevated UBI heartbeat sweep (spec section 11): mcp/server.py
  # heartbeats into its pair's mcp_activations every 2 seconds. An
  # open activation whose heartbeat is older than 7 seconds (three
  # missed beats) is presumed stopped -- last-seen preserved,
  # certainty never claimed. Marking only; the next activation for
  # the same PTS reconciles the row as ended_without_graceful_stop.
  # The Orchestrator draft sweeps every 2 seconds when deployed;
  # this mode covers the live install and the --ensure recovery run.
  local pair
  for pair in "${PAIRS[@]}"; do
    "$PY_BIN" - "$pair/.bughub/db/bugbase.db" <<'EOF_MARKSTALE'
import sqlite3, sys
path = sys.argv[1]
try:
    conn = sqlite3.connect(path, timeout=5)
    cols = [r[1] for r in conn.execute("PRAGMA table_info(mcp_activations)")]
    for name in ("last_heartbeat_at", "stopped_at", "stop_kind", "state"):
        if name not in cols:
            conn.execute(
                "ALTER TABLE mcp_activations ADD COLUMN %s TEXT" % name)
    cur = conn.execute(
        "UPDATE mcp_activations"
        " SET state = 'presumed_stopped', health_state = 'unknown'"
        " WHERE stopped_at IS NULL AND state = 'running'"
        "   AND last_heartbeat_at IS NOT NULL"
        "   AND last_heartbeat_at <"
        "       strftime('%Y-%m-%dT%H:%M:%fZ', 'now', '-7 seconds')")
    conn.commit()
    print("mark-stale %s: %d presumed stopped" % (path, cur.rowcount))
    conn.close()
except Exception as exc:
    print("mark-stale %s failed: %r" % (path, exc), file=sys.stderr)
EOF_MARKSTALE
  done
}

if [ "${2:-}" = "--mark-stale" ]; then
  mark_stale
  exit 0
fi

write_units() {
  local i=0 pair prev_orch=""
  for pair in "${PAIRS[@]}"; do
    i=$((i+1))
    local server_py uci_js uci_port ubi_port orch_port
    server_py="$(find "$pair/dbug" -name server.py -path '*/mcp/server.py' | head -1)"
    [ -n "$server_py" ] || { echo "no mcp/server.py under $pair/dbug" >&2; exit 1; }
    uci_js="$pair/.bughub/runtime/activate-uci-node.js"
    [ -f "$uci_js" ] || { echo "no materialised UCI server at $uci_js" >&2; exit 1; }
    read -r uci_port ubi_port orch_port <<EOF_PORTS
$("$PY_BIN" -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["unelevated_uci_bound"], d["unelevated_ubi_bound"], d["orchestrator_bound"])' "$pair/.bughub/config/port-binding.json")
EOF_PORTS
    local after="network.target" wants=""
    if [ -n "$prev_orch" ]; then after="$after $prev_orch"; wants="Wants=$prev_orch"; fi
    cat > "$UNIT_DIR/$(unit_for "$i" orchestrator)" <<EOF
[Unit]
Description=BUGHUB Orchestrator pair $i ($pair)
After=$after
$wants
StartLimitIntervalSec=120
StartLimitBurst=10

[Service]
Type=simple
WorkingDirectory=$pair/.bughub/src
Environment=BUGHUB_ROOT=$pair/.bughub
ExecStart=$NODE_BIN $pair/.bughub/src/main.js
Restart=on-failure
RestartSec=2
TimeoutStopSec=10
KillMode=control-group
MemoryMax=512M

[Install]
WantedBy=default.target
EOF
    cat > "$UNIT_DIR/$(unit_for "$i" ubi)" <<EOF
[Unit]
Description=Unelevated UBI server pair $i ($pair)
After=$(unit_for "$i" orchestrator)
Wants=$(unit_for "$i" orchestrator)
StartLimitIntervalSec=120
StartLimitBurst=10

[Service]
Type=simple
WorkingDirectory=$(dirname "$server_py")
Environment=BUGWORLD_ORCHESTRATOR_PORT=$orch_port
Environment=BUGWORLD_HEARTBEAT_SECONDS=15
ExecStart=$PY_BIN $server_py
Restart=on-failure
RestartSec=2
TimeoutStopSec=10
KillMode=control-group
MemoryMax=256M

[Install]
WantedBy=default.target
EOF
    cat > "$UNIT_DIR/$(unit_for "$i" uci)" <<EOF
[Unit]
Description=Unelevated UCI server pair $i ($pair)
After=$(unit_for "$i" orchestrator)
Wants=$(unit_for "$i" orchestrator)
StartLimitIntervalSec=120
StartLimitBurst=10

[Service]
Type=simple
WorkingDirectory=$pair/.bughub/runtime
Environment=BUGWORLD_UCI_PORT=$uci_port
Environment=BUGWORLD_ORCHESTRATOR_PORT=$orch_port
Environment=BUGWORLD_HEARTBEAT_SECONDS=15
ExecStart=$NODE_BIN $uci_js
Restart=on-failure
RestartSec=2
TimeoutStopSec=10
KillMode=control-group
MemoryMax=256M

[Install]
WantedBy=default.target
EOF
    prev_orch="$(unit_for "$i" orchestrator)"
  done
}

stop_unmanaged() {
  # Pid files can name a wrapper subshell and the Orchestrator runs as
  # plain "node main.js", so match by working directory / command line:
  # any process serving this pair that systemd does not supervise is an
  # unmanaged copy and must yield the port (otherwise the supervised
  # copy DBPA-bumps to port+10000).
  local supervised pair pid cwd
  supervised="$(systemctl show -p MainPID 'bughub-pair*' 2>/dev/null | cut -d= -f2 | tr '\n' ' ')"
  for pair in "${PAIRS[@]}"; do
    for pid in $(pgrep -f 'node main.js' 2>/dev/null) \
               $(pgrep -f "$pair/dbug/.*/mcp/server.py" 2>/dev/null) \
               $(pgrep -f "$pair/.bughub/runtime/activate-uci-node.js" 2>/dev/null); do
      cwd="$(readlink "/proc/$pid/cwd" 2>/dev/null || true)"
      if [ "$cwd" = "$pair/.bughub/src" ] || pgrep -f "$pair/dbug/.*/mcp/server.py" | grep -qx "$pid" || pgrep -f "$pair/.bughub/runtime/activate-uci-node.js" | grep -qx "$pid"; then
        case " $supervised " in *" $pid "*) ;; *) kill "$pid" 2>/dev/null || true;; esac
      fi
    done
  done
  sleep 1
}

link_and_start() {
  local u
  for u in "$UNIT_DIR"/*.service; do
    ln -sf "$u" "/etc/systemd/system/$(basename "$u")"
  done
  systemctl daemon-reload
  local i=0
  for pair in "${PAIRS[@]}"; do
    i=$((i+1))
    systemctl enable --quiet "$(unit_for "$i" orchestrator)" "$(unit_for "$i" uci)" "$(unit_for "$i" ubi)"
  done
  i=0
  for pair in "${PAIRS[@]}"; do
    i=$((i+1))
    systemctl start "$(unit_for "$i" orchestrator)"
    systemctl start "$(unit_for "$i" uci)"
    systemctl start "$(unit_for "$i" ubi)"
  done
}

write_units
mark_stale
stop_unmanaged
link_and_start
echo "supervised: ${#PAIRS[@]} pair(s), six servers only (Orchestrator+UCI+UBI per pair; no Theia/canonical autostart), units in $UNIT_DIR"
systemctl --no-pager --plain list-units 'bughub-pair*' | head -20
