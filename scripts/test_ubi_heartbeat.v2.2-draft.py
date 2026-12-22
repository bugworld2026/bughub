#!/usr/bin/env python3
"""v2.2 draft test: unelevated UBI activation/heartbeat recording.

Extracts the mcp/server.py template embedded in
initialize_ipo_regime.v2.2-draft2.sh, materialises it at a throwaway
PTS beside a throwaway bugbase.db, and proves the section 11 state
machine: activation row on bind, heartbeat advancing, graceful stop
recorded by the server itself, kill -9 leaving a stale heartbeat that
supervise_ipo_regime.v2.2-draft.sh --mark-stale marks
presumed_stopped, and the next activation reconciling the previous
row as ended_without_graceful_stop. Touches nothing live.
"""
import json
import os
import re
import shutil
import signal
import socket
import sqlite3
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
INSTALLER = os.path.join(HERE, "initialize_ipo_regime.v2.2-draft2.sh")
SUPERVISE = os.path.join(HERE, "supervise_ipo_regime.v2.2-draft.sh")
PORT = 15905


def extract_server_py():
    text = open(INSTALLER, encoding="utf-8").read()
    match = re.search(
        r"write_new_file \"\$SERVER_PY_PATH\" 0 <<'EOF_SERVERPY'\n"
        r"(.*?)\nEOF_SERVERPY\n", text, re.S)
    assert match, "server.py template not found in installer"
    return match.group(1) + "\n"


def main():
    root = tempfile.mkdtemp(prefix="ubi-hb-test-")
    pair = os.path.join(root, "bugworld_project_0")
    pts_dir = os.path.join(pair, "dbug", "superid", "TestGuid123", "0",
                           *"TestGuid123", "-", "3-", "mcp")
    os.makedirs(pts_dir)
    os.makedirs(os.path.join(pair, ".bughub", "db"))
    server_py = os.path.join(pts_dir, "server.py")
    text = re.sub(r"BOOTSTRAP_PORTS = \([^)]*\)",
                  "BOOTSTRAP_PORTS = (%d,)" % PORT, extract_server_py())
    open(server_py, "w", encoding="utf-8").write(text)

    db = os.path.join(pair, ".bughub", "db", "bugbase.db")
    conn = sqlite3.connect(db)
    conn.executescript("""
        CREATE TABLE bugworld_instances (
            instance_id TEXT PRIMARY KEY, health TEXT,
            last_heartbeat_at TEXT, updated_at TEXT);
        CREATE TABLE node_pts (
            pts_id TEXT PRIMARY KEY, instance_id TEXT,
            node_base_name TEXT, node_classification TEXT, pts_type TEXT,
            pts_path TEXT, materialization_state TEXT,
            materialized_at TEXT, created_at TEXT, updated_at TEXT);
        CREATE TABLE mcp_activations (
            activation_id TEXT PRIMARY KEY, pts_id TEXT NOT NULL,
            activation_service_name TEXT NOT NULL,
            activation_service_port INTEGER NOT NULL,
            health_endpoint TEXT NOT NULL,
            underlying_node TEXT NOT NULL, process_id INTEGER,
            started_at TEXT NOT NULL,
            readiness_state TEXT NOT NULL DEFAULT 'activating'
                CHECK (readiness_state IN
                       ('activating', 'ready', 'failed', 'stopped')),
            health_state TEXT NOT NULL DEFAULT 'unknown'
                CHECK (health_state IN
                       ('unknown', 'not_materialized',
                        'materialized_not_ready', 'activating',
                        'healthy', 'failed', 'stopped')),
            last_health_checked_at TEXT,
            FOREIGN KEY (pts_id) REFERENCES node_pts (pts_id));
        INSERT INTO bugworld_instances VALUES ('inst-1', 'unknown', NULL, NULL);
    """)
    conn.execute(
        "INSERT INTO node_pts VALUES ('pts-1', 'inst-1', 'TestGuid123',"
        " 'superid', 'UBI', ?, 'materialized', '2026-12-16T00:00:00.000Z',"
        " '2026-12-16T00:00:00.000Z', '2026-12-16T00:00:00.000Z')",
        (server_py,))
    conn.commit()
    conn.close()

    def rows():
        conn = sqlite3.connect(db)
        conn.row_factory = sqlite3.Row
        result = [dict(r) for r in conn.execute(
            "SELECT * FROM mcp_activations ORDER BY started_at")]
        conn.close()
        return result

    def start():
        proc = subprocess.Popen(
            [sys.executable, "-u", server_py],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        for _ in range(50):
            try:
                with socket.create_connection(("127.0.0.1", PORT),
                                              timeout=1) as sock:
                    payload = b"{}"
                    sock.sendall(len(payload).to_bytes(4, "big") + payload)
                    header = sock.recv(4)
                    body = sock.recv(int.from_bytes(header, "big"))
                    assert json.loads(body) == {"status": "ok", "port": PORT}
                return proc
            except OSError:
                time.sleep(0.2)
        raise AssertionError("server did not answer")

    proc = None
    try:
        proc = start()
        time.sleep(0.5)
        r = rows()
        assert len(r) == 1 and r[0]["state"] == "running", r
        assert r[0]["activation_service_port"] == PORT
        assert r[0]["health_endpoint"] == "http://127.0.0.1:%d/health" % PORT
        assert r[0]["process_id"] == proc.pid
        hb1 = r[0]["last_heartbeat_at"]
        print("activation1", r[0]["started_at"], hb1)
        time.sleep(4.5)
        hb2 = rows()[0]["last_heartbeat_at"]
        assert hb2 > hb1, (hb1, hb2)
        print("heartbeat advanced", hb1, "->", hb2)

        proc.send_signal(signal.SIGTERM)
        proc.wait(timeout=5)
        r = rows()
        assert r[0]["stop_kind"] == "graceful" and r[0]["stopped_at"], r
        print("graceful stop recorded", r[0]["stopped_at"])

        proc = start()
        time.sleep(0.5)
        r = rows()
        assert len(r) == 2 and r[1]["state"] == "running", r
        print("activation2", r[1]["started_at"], "pid", r[1]["process_id"])

        proc.kill()  # kill -9: records nothing
        proc.wait(timeout=5)
        time.sleep(8)  # heartbeat goes stale (7s = three missed beats)
        out = subprocess.run(["bash", SUPERVISE, pair, "--mark-stale"],
                             capture_output=True, text=True, timeout=30)
        print(out.stdout.strip())
        assert "1 presumed stopped" in out.stdout, out.stdout + out.stderr
        r = rows()
        assert r[1]["state"] == "presumed_stopped", r
        assert r[1]["stopped_at"] is None, r
        print("presumed_stopped, last-seen", r[1]["last_heartbeat_at"])

        proc = start()
        time.sleep(0.5)
        r = rows()
        assert len(r) == 3, r
        assert r[1]["stop_kind"] == "ended_without_graceful_stop", r[1]
        assert r[1]["stopped_at"] == r[1]["last_heartbeat_at"], r[1]
        assert r[2]["state"] == "running", r[2]
        print("reconciled: prev closed ungraceful at", r[1]["stopped_at"],
              "; new activation", r[2]["started_at"])
        proc.send_signal(signal.SIGTERM)
        proc.wait(timeout=5)
        proc = None
        print("ALL PASS")
    finally:
        if proc is not None:
            proc.kill()
        shutil.rmtree(root, ignore_errors=True)


if __name__ == "__main__":
    main()
