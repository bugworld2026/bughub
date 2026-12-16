#!/usr/bin/env python3
"""v2.2 draft throwaway tests: minimum-two + whole-machine scan.

Proves, on throwaway folders only (live install read-only, never
touched; no secret vault contents read):
  1. renamed scenario-two outer found by the installer's machine
     scan, verified by contents + exactly bugworld_project_1 marker
     (a same-named folder without contents does not verify);
  2. a verified root pair outranks the scenario-two outer;
  3. single-instance scenario two (--instances 1) is refused and
     creates nothing;
  4. delete scan extent: --machine-scan deletes nothing, and a real
     throwaway project delete reports the scanned top/extent and
     records heartbeat state per pair (graceful stop already
     recorded for the inner pair; open stale activation marked
     presumed_stopped for the outer pair) before removing folders.

Heartbeat stale/reconcile state machine itself is proved by
test_ubi_heartbeat.v2.2-draft.py. Run: python3 this file.
"""
import json
import os
import shutil
import sqlite3
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
INIT = os.path.join(HERE, "initialize_ipo_regime.v2.2-draft2.sh")
DELETE = os.path.join(HERE, "delete_ipo_regime.v2.2-draft2.sh")


def make_pair(folder, orch_port, ubi_port, activation):
    os.makedirs(os.path.join(folder, ".bughub", "config"))
    os.makedirs(os.path.join(folder, ".bughub", "db"))
    os.makedirs(os.path.join(folder, "dbug", "workspace"))
    with open(os.path.join(folder, ".bughub", "config", "bughub.json"),
              "w", encoding="utf-8") as fh:
        json.dump({"control": {"listen_port": orch_port},
                   "port_doctrine": {"unelevated_ubi_port": ubi_port}}, fh)
    conn = sqlite3.connect(os.path.join(folder, ".bughub", "db", "bugbase.db"))
    conn.execute(
        "CREATE TABLE mcp_activations (activation_id TEXT PRIMARY KEY,"
        " started_at TEXT, last_heartbeat_at TEXT, stopped_at TEXT,"
        " stop_kind TEXT, state TEXT, health_state TEXT)")
    if activation:
        conn.execute("INSERT INTO mcp_activations VALUES (?,?,?,?,?,?,?)",
                     activation)
    conn.commit()
    conn.close()


def run(args, scan_root, stdin=""):
    env = dict(os.environ, BUGWORLD_SCAN_ROOTS=scan_root)
    return subprocess.run(args, input=stdin, capture_output=True,
                          text=True, timeout=120, env=env)


def main():
    machine = tempfile.mkdtemp(prefix="bw-machine-")
    try:
        home = os.path.join(machine, "home", "someone")
        outer = os.path.join(home, "My Renamed Skin")
        # Outer: open activation, stale heartbeat -> presumed_stopped.
        make_pair(outer, 15926, 15905,
                  ("a1", "2026-12-16T00:00:00.000Z",
                   "2026-12-16T00:00:10.000Z", None, None,
                   "running", "healthy"))
        # Inner bugworld_project_1: graceful stop already recorded.
        make_pair(os.path.join(outer, "bugworld_project_1"), 16026, 16005,
                  ("a2", "2026-12-16T00:00:00.000Z",
                   "2026-12-16T00:01:00.000Z", "2026-12-16T00:01:01.000Z",
                   "graceful", "stopped", "stopped"))
        # Fake: right name, no contents -> must not verify.
        os.makedirs(os.path.join(machine, "bugworld_project_0", ".bughub"))

        # 1. Renamed outer found by installer scan (report only).
        out = run(["bash", INIT, "--machine-scan"], machine)
        print(out.stdout)
        assert out.returncode == 0, out.stderr
        assert "SCAN_TOP_KIND=scenario_two_outer" in out.stdout
        assert "SCAN_TOP_PATH=%s" % outer in out.stdout
        assert "bugworld_project_0" not in [
            line.split(" ", 1)[-1] for line in out.stdout.splitlines()
            if line.startswith("SCAN_CANDIDATE=")]
        print("PASS 1 renamed outer found by contents + marker")

        # 3. Single-instance scenario two refused, nothing created.
        loc = os.path.join(machine, "elsewhere")
        os.makedirs(loc)
        out = run(["bash", INIT, "--non-root", "--location", loc,
                   "--project-name", "single", "--instances", "1",
                   "--user-name", "Test", "--env", "0"], machine)
        print(out.stdout, out.stderr)
        assert out.returncode != 0
        assert "minimum of TWO embedded instances" in out.stdout + out.stderr
        assert not os.path.exists(os.path.join(loc, "single"))
        print("PASS 3 single-instance scenario two refused")

        # 4a. Delete scan extent, report only: deletes nothing.
        out = run(["bash", DELETE, "--project", outer, "--machine-scan"],
                  machine)
        print(out.stdout)
        assert out.returncode == 0, out.stderr
        assert "IS the scanned top" in out.stdout
        assert os.path.isdir(outer)
        print("PASS 4a delete scan extent (report only)")

        # 2. Root pair outranks (add pair at scan root, rescan).
        make_pair(machine, 2026, 2005, None)
        out = run(["bash", INIT, "--machine-scan"], machine)
        print(out.stdout)
        assert "SCAN_TOP_KIND=root_pair" in out.stdout
        assert "SCAN_TOP_PATH=%s" % machine in out.stdout
        # Remove the throwaway root pair again for the delete test.
        shutil.rmtree(os.path.join(machine, ".bughub"))
        shutil.rmtree(os.path.join(machine, "dbug"))
        print("PASS 2 root pair outranks scenario-two outer")

        # 4b. Real throwaway delete: scan + heartbeat records + gone.
        out = run(["bash", DELETE, "--project", outer], machine,
                  stdin="DELETE BUGWORLD PROJECT\n")
        print(out.stdout, out.stderr)
        assert out.returncode == 0, out.stderr
        assert "WHOLE-MACHINE SCAN" in out.stdout
        assert "IS the scanned top" in out.stdout
        assert "graceful stop recorded" in out.stdout
        assert "presumed_stopped" in out.stdout
        assert not os.path.exists(outer)
        print("PASS 4b delete scan extent + heartbeat records")
        print("ALL PASS")
    finally:
        shutil.rmtree(machine, ignore_errors=True)


if __name__ == "__main__":
    main()
