#!/usr/bin/env python3
"""RUN22.4 proof: Linux wrapper initialize/delete with NO Go on PATH.
Prebuilt handler/orchestrator must give Grade 0.2 + health, both
orchestrator selections (go-bootstrap via SIMULATE_NO_NODE, js with Node).
"""
import hashlib, json, os, pathlib, re, shutil, socket, subprocess, time, urllib.request
ROOT = pathlib.Path(__file__).resolve().parent.parent
SB = ROOT / "sandbox"
WRAP = ROOT / "wrapper/dist/BUGWORLD-Setup-RUN22.4-linux-amd64"
results, log = [], []
def check(name, ok, detail=""):
    results.append({"name": name, "ok": bool(ok), "detail": str(detail)[:300]})
    log.append(f"{'PASS' if ok else 'FAIL'} {name} {detail}")
    print(log[-1], flush=True)
def get(port, path):
    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{port}{path}", timeout=3) as r:
            return json.load(r)
    except Exception as e:
        return {"error": str(e)}
def closed(port):
    s = socket.socket(); s.settimeout(1)
    try: return s.connect_ex(("127.0.0.1", port)) != 0
    finally: s.close()
# PATH with python3/node/git/curl/bash but provably no go
env0 = dict(os.environ)
env0["PATH"] = "/opt/hatch-image/bin:/usr/local/bin:/usr/bin:/bin"  # npm lives there; no go
for k in list(env0):
    if k.startswith("BUGWORLD_") or k in ("BUGHUB_ROOT",): del env0[k]
check("go absent from PATH", shutil.which("go", path=env0["PATH"]) is None, env0["PATH"])
check("python3 present (harness/js scenario)", shutil.which("python3", path=env0["PATH"]) is not None)
# Bare-machine PATH: every /usr/bin + /bin tool EXCEPT go/node/npm/python/git/curl
barebin = SB/"barebin"; shutil.rmtree(barebin, ignore_errors=True); barebin.mkdir(parents=True)
banned = ("go","gofmt","node","nodejs","npm","npx","python","python3","git","curl")
for d in ("/usr/bin","/bin"):
    for f in pathlib.Path(d).iterdir():
        if f.name.startswith(banned) or (barebin/f.name).exists(): continue
        try: (barebin/f.name).symlink_to(f)
        except OSError: pass
bare_path = str(barebin)
for tool in ("go","node","npm","python3","python","git","curl"):
    check(f"bare PATH hides {tool}", shutil.which(tool, path=bare_path) is None)
check("bare PATH has bash+sha256sum", shutil.which("bash",path=bare_path) and shutil.which("sha256sum",path=bare_path))
check("node present", shutil.which("node", path=env0["PATH"]) is not None)
p = subprocess.run([str(WRAP), "verify"], env=env0, text=True, capture_output=True)
check("wrapper verify exit 0, 8 OK", p.returncode == 0 and p.stdout.count("  OK\n") == 8, p.stdout.replace("\n", " | ")[:200])
ext = SB / "extract"; shutil.rmtree(ext, ignore_errors=True)
p = subprocess.run([str(WRAP), "extract", str(ext)], env=env0, text=True, capture_output=True)
pairs = [("initialize_ipo_regime.v2.5-draft5.sh", ROOT/"revised/initialize_ipo_regime.v2.5-draft5.sh"),
         ("delete_ipo_regime.v2.5-draft5.sh", ROOT/"revised/delete_ipo_regime.v2.5-draft5.sh"),
         ("handler", ROOT/"prebuilt/linux-amd64/handler"),
         ("orchestrator", ROOT/"prebuilt/linux-amd64/orchestrator"),
         ("bugworld-generator", ROOT/"prebuilt/linux-amd64/bugworld-generator"),
         ("handler.go", ROOT/"src/handler.go"), ("orchestrator.go", ROOT/"src/orchestrator.go"),
         ("bugworld-generator.go", ROOT/"src/bugworld-generator.go")]
for name, src in pairs:
    check(f"extract byte-identical {name}", (ext/name).read_bytes() == src.read_bytes())
def scenario(label, offset, extra_env, orch_handler):
    home = SB / f"home-{label}"; shutil.rmtree(home, ignore_errors=True); home.mkdir(parents=True)
    bare = extra_env.pop("BARE", False)
    env = dict(env0, HOME=str(home), **extra_env)
    if bare: env["PATH"] = bare_path
    t0 = time.time()
    p = subprocess.run([str(WRAP), "initialize", "--non-root", "--location", str(home),
                        "--instances", "2", "--port-offset", str(offset),
                        "--scan-root", str(SB), "--no-open", "--user-name", "Sandbox"],
                       env=env, input="\n\nINITIALIZE IPO REGIME\n", text=True,
                       capture_output=True, timeout=600)
    dur = round(time.time() - t0, 1)
    (SB / f"initialize-{label}.log").write_text(p.stdout + p.stderr)
    check(f"{label} initialize exit 0 ({dur}s, no Go)", p.returncode == 0, p.returncode)
    check(f"{label} no on-machine compile", "Compiling" not in p.stdout, "")
    check(f"{label} prebuilt wording", "prebuilt" in p.stdout.lower(), "")
    check(f"{label} prebuilts verified at start x2+", p.stdout.count("verified at start") >= 2, p.stdout.count("verified at start"))
    check(f"{label} .bin extraction names", "handler.bin" in p.stdout and "orchestrator.bin" in p.stdout and "bugworld-generator.bin" in p.stdout, "")
    check(f"{label} no prebuilt verification failure", "could NOT be verified" not in p.stdout, "")
    proj = home / "bugworld_project_0"
    base = 5000 + offset
    for i, hub in enumerate([proj/".bughub", proj/"bugworld_project_1/.bughub"]):
        b = base + i*100
        h = get(b+26, "/bughub/v1/health")
        check(f"{label} orch {b+26} handler={orch_handler}", h.get("handler") == orch_handler, h.get("handler"))
        for end, node in ((4, "UCI"), (5, "UBI")):
            hh = get(b+end, "/health")
            check(f"{label} {node} {b+end} handler=go ok", hh.get("handler") == "go" and hh.get("status") == "ok", hh.get("handler"))
        check(f"{label} pair{i+1} orchestrator binary beside source",
              (hub/"go/orchestrator").exists() and (hub/"go/orchestrator.go").exists())
        check(f"{label} pair{i+1} generator beside source",
              (hub/"go/bugworld-generator").exists() and (hub/"go/bugworld-generator.go").exists())
        check(f"{label} pair{i+1} generation journal present",
              (hub/"runtime/bugworld-journal.json").exists())
        if bare:
            check(f"{label} pair{i+1} no bugbase.db at Grade 0 (journal-first)",
                  not (hub/"db/bugbase.db").exists())
        else:
            check(f"{label} pair{i+1} bugbase.db created by journal import (Node present)",
                  (hub/"db/bugbase.db").exists())
        cfg = json.loads((hub/"config/bughub.json").read_text())
        svcs = cfg["canonical_services"]["services"]
        names = [s["name"] for s in svcs] if isinstance(svcs, list) else list(svcs.keys())
        check(f"{label} pair{i+1} canonical names populated", "" not in names and "thea-blueprint" in names and "dsa_1" in names, names)
    check(f"{label} Grade 0.2 in log x4", p.stdout.count("Grade 0.2") >= 4, p.stdout.count("Grade 0.2"))
    check(f"{label} purge timestamped phase lines", bool(re.search(r"\[\d{4}-\d{2}-\d{2}T[\d:]+[+-]\d{4}\] purge phase=port probe", p.stdout)))
    check(f"{label} purge per-port finished/free x6", p.stdout.count("finished; free on loopback") >= 6, p.stdout.count("finished; free on loopback"))
    check(f"{label} purge wider scan progress", "wider Bugworld scan" in p.stdout)
    check(f"{label} index.html both", (proj/"dbug/workspace/index.html").exists()
          and (proj/"bugworld_project_1/dbug/workspace/index.html").exists())
    if not bare:
        # Handover idempotence: import twice more, exactly one handover event
        import sqlite3
        hub = proj/".bughub"
        for n in (1,2):
            r = subprocess.run(["node", str(hub/"runtime/import-journal.js"), "--bughub-root", str(hub)],
                               env=env0, text=True, capture_output=True, timeout=60)
            check(f"{label} journal import rerun {n} exit 0", r.returncode==0, (r.stdout+r.stderr)[:200])
        db = sqlite3.connect(hub/"db/bugbase.db")
        ev = db.execute("SELECT COUNT(*) FROM mcp_server_events WHERE to_status='handover_go_bootstrap_to_js'").fetchone()[0]
        pts = db.execute("SELECT COUNT(*) FROM node_pts").fetchone()[0]
        leases = db.execute("SELECT COUNT(*) FROM port_allocations WHERE lease_state='active'").fetchone()[0]
        db.close()
        check(f"{label} exactly one synthesised handover event", ev==1, ev)
        check(f"{label} node_pts rows imported", pts>=2, pts)
        check(f"{label} bootstrap leases imported", leases>=2, leases)
    del_env = dict(env0, HOME=str(home))
    if bare: del_env["PATH"] = bare_path
    p = subprocess.run([str(WRAP), "delete", "--project", str(proj), "--confirmed"],
                       env=del_env, text=True, capture_output=True, timeout=300)
    (SB / f"delete-{label}.log").write_text(p.stdout + p.stderr)
    check(f"{label} delete exit 0 + tree gone", p.returncode == 0 and not proj.exists(), p.returncode)
    check(f"{label} delete purge timestamped lines", "purge phase=" in p.stdout and "finished; free on loopback" in p.stdout)
    for port in (base+4, base+5, base+26, base+104, base+105, base+126):
        check(f"{label} port {port} freed", closed(port))
# RUN22.4 diagnostic: specific reason, not lumped (missing file)
envd = dict(env0, BUGWORLD_PREBUILT_HANDLER="/nonexistent/handler.bin",
            BUGWORLD_PREBUILT_HANDLER_SHA256="0"*64)
p = subprocess.run(["bash", str(ROOT/"revised/initialize_ipo_regime.v2.5-draft5.sh"), "--help"],
                   env=envd, text=True, capture_output=True, timeout=120)
check("diagnostic names missing file specifically",
      "file missing at supplied path" in (p.stdout+p.stderr), (p.stdout+p.stderr)[:200])
# RUN22.4 root-cause fix, static ps1 checks (no PowerShell on this VM):
# Get-FileHash must not appear in code (comments may name it historically),
# hashing must be the .NET Get-Sha256Hex helper, both ps1 scripts must
# carry the explicit module bootstrap.
for ps1 in ("initialize_ipo_regime.v2.5-draft5.ps1", "delete_ipo_regime.v2.5-draft5.ps1"):
    text = (ROOT/"revised"/ps1).read_text(errors="replace")
    code = [l for l in text.splitlines() if "Get-FileHash" in l and not l.lstrip().startswith("#")]
    check(f"{ps1} no Get-FileHash in code", not code, code)
    check(f"{ps1} explicit module bootstrap", "Import-Module" in text and "Microsoft.PowerShell.Utility" in text)
init_ps1 = (ROOT/"revised/initialize_ipo_regime.v2.5-draft5.ps1").read_text(errors="replace")
check("initialize ps1 .NET SHA256 helper used x2+",
      "System.Security.Cryptography.SHA256" in init_ps1 and init_ps1.count("Get-Sha256Hex -Path") >= 2,
      init_ps1.count("Get-Sha256Hex -Path"))

# ---- RUN22.4 purge-specific tests (extract exact purge block) ----
init_sh = (ROOT/"revised/initialize_ipo_regime.v2.5-draft5.sh").read_text()
start = init_sh.index("# ---------------------------------------------------------------------------\n# Scoped Bugworld port purge")
end = init_sh.index("\nrun_project_parent() {", start)
purge_lib = SB/"purge-lib.sh"; purge_lib.parent.mkdir(parents=True, exist_ok=True)
purge_lib.write_text(init_sh[start:end] + "\n")
runner = SB/"purge-runner.sh"
runner.write_text("#!/usr/bin/env bash\nset -euo pipefail\nsource \"" + str(purge_lib) + "\"\npurge_bugworld_ports \"$1\"\n")
runner.chmod(0o755)
def free_port():
    s=socket.socket(); s.bind(("127.0.0.1",0)); p=s.getsockname()[1]; s.close(); return p
def start_holder(path, port):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("import socket,time,sys\ns=socket.socket(); s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1); s.bind(('127.0.0.1',int(sys.argv[1]))); s.listen(5); print('ready',flush=True); time.sleep(120)\n")
    proc=subprocess.Popen(["python3",str(path),str(port)],stdout=subprocess.PIPE,text=True,env=env0)
    assert proc.stdout.readline().strip()=="ready"
    return proc
def run_purge(ports, inp="", extra=None, timeout=30):
    env=dict(env0, BUGWORLD_PURGE_PORTS=" ".join(str(p) for p in ports),
             GENERATOR_BIN=str(ROOT/"prebuilt/linux-amd64/bugworld-generator"), **(extra or {}))
    return subprocess.run([str(runner)," ".join(str(p) for p in ports)],env=env,input=inp,text=True,capture_output=True,timeout=timeout)
ts_re = re.compile(r"\[\d{4}-\d{2}-\d{2}T[\d:]+[+-]\d{4}\] purge phase=")
p1,p2=free_port(),free_port()
r=run_purge([p1,p2])
check("purge free ports exit 0", r.returncode==0, r.returncode)
for p in (p1,p2):
    check(f"purge free port {p} checking+finished lines",
          f"port {p}: checking" in r.stdout and f"port {p}: finished; free on loopback" in r.stdout)
check("purge free ports timestamped phase lines", bool(ts_re.search(r.stdout)))
# foreign refused
fp=free_port(); holder=start_holder(SB/"foreign_holder.py",fp)
try:
    r=run_purge([fp], inp="\n")
    check("purge foreign refused exit 1", r.returncode==1, r.returncode)
    check("purge foreign refused holder alive", holder.poll() is None)
    check("purge foreign refused STOPPED wording",
          "STOPPED: phase=waiting for user input" in r.stdout and f"port={fp}" in r.stdout
          and f"holder=PID {holder.pid}" in r.stdout and "Safe next step:" in r.stdout)
    check("purge foreign phrase shown", f"PURGE FOREIGN PROCESS {holder.pid}" in r.stdout)
    r=run_purge([fp], inp=f"PURGE FOREIGN PROCESS {holder.pid}\n")
    check("purge foreign exact phrase exit 0", r.returncode==0, r.returncode)
    check("purge foreign exact phrase holder stopped", holder.wait(timeout=5) is not None and closed(fp))
finally:
    if holder.poll() is None: holder.kill()
# provably ours
op=free_port(); holder=start_holder(SB/"bugworld_project_holder/holder.py",op)
try:
    r=run_purge([op])
    check("purge ours exit 0", r.returncode==0, r.returncode)
    check("purge ours provably Bugworld + stopping phase",
          "provably Bugworld" in r.stdout and "phase=stopping a process" in r.stdout)
    check("purge ours holder stopped + port free", holder.wait(timeout=5) is not None and closed(op))
finally:
    if holder.poll() is None: holder.kill()
# timeout + heartbeat while waiting for user input
tp=free_port(); holder=start_holder(SB/"foreign_holder.py",tp)
try:
    env=dict(env0, BUGWORLD_PURGE_PORTS=str(tp), GENERATOR_BIN=str(ROOT/"prebuilt/linux-amd64/bugworld-generator"), BUGWORLD_PURGE_TIMEOUT_SECONDS="7",
             BUGWORLD_PURGE_HEARTBEAT_SECONDS="1")
    t0=time.time()
    proc=subprocess.Popen([str(runner),str(tp)],env=env,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    time.sleep(9)
    out,_=proc.communicate(timeout=10)
    check("purge user-input timeout exit 1 bounded", proc.returncode==1 and time.time()-t0 < 13, proc.returncode)
    check("purge user-input heartbeat lines", "heartbeat" in out and "phase=waiting for user input" in out)
    check("purge user-input deadline STOPPED wording",
          "STOPPED: phase=waiting for user input" in out and "deadline of 7s" in out and "Safe next step:" in out)
    check("purge user-input timeout holder alive", holder.poll() is None)
finally:
    if holder.poll() is None: holder.kill()
# probe timeout + heartbeat with a slow ss stub
fakebin=SB/"fakebin"; fakebin.mkdir(exist_ok=True)
(fakebin/"slow-generator").write_text("#!/bin/sh\nsleep 3\nexec "+str(ROOT/"prebuilt/linux-amd64/bugworld-generator")+" \"$@\"\n"); (fakebin/"slow-generator").chmod(0o755)
sp=free_port()
env=dict(env0, PATH=f"{fakebin}:/usr/bin:/bin", BUGWORLD_PURGE_PORTS=str(sp), GENERATOR_BIN=str(fakebin/"slow-generator"),
         BUGWORLD_PURGE_TIMEOUT_SECONDS="2", BUGWORLD_PURGE_HEARTBEAT_SECONDS="1")
t0=time.time()
r=subprocess.run([str(runner),str(sp)],env=env,input="",text=True,capture_output=True,timeout=15)
check("purge probe timeout exit 1 bounded", r.returncode==1 and time.time()-t0 < 8, r.returncode)
check("purge probe heartbeat + deadline STOPPED",
      "heartbeat" in r.stdout and "STOPPED: phase=port probe" in r.stdout and "Safe next step:" in r.stdout)
# static hardening in all six scripts
phases=["port probe","process identification","health probe","waiting for user input","stopping a process","verifying ports free"]
for script in sorted((ROOT/"revised").glob("*draft5*")):
    text=script.read_text(errors="replace")
    check(f"{script.name} purge deadline env + heartbeat + phrase",
          "BUGWORLD_PURGE_TIMEOUT_SECONDS" in text and "heartbeat" in text and "PURGE FOREIGN PROCESS" in text)
    check(f"{script.name} all purge phases named", all(ph in text for ph in phases),
          [ph for ph in phases if ph not in text])
    check(f"{script.name} plain STOPPED with safe next step", "STOPPED:" in text and "Safe next step:" in text)
    if script.suffix==".sh":
        r=subprocess.run(["bash","-n",str(script)],text=True,capture_output=True)
        check(f"{script.name} bash -n clean", r.returncode==0, r.stderr[:200])
    if script.suffix==".ps1":
        purge_block=text[text.index("# Scoped Bugworld port purge"):text.index("function Invoke-BugworldPortPurge")]
        check(f"{script.name} purge block pure ASCII", all(b<128 for b in purge_block.encode()))
# wrapper file types + SHA256SUMS
for name, needle in [("BUGWORLD-Setup-RUN22.4-linux-amd64","ELF"),
                     ("BUGWORLD-Setup-RUN22.4-windows-amd64.exe","PE32"),
                     ("BUGWORLD-Setup-RUN22.4-macos-arm64","Mach-O"),
                     ("BUGWORLD-Setup-RUN22.4-macos-amd64","Mach-O")]:
    r=subprocess.run(["file",str(ROOT/"wrapper/dist"/name)],text=True,capture_output=True)
    check(f"file type {name}", needle in r.stdout, r.stdout.strip()[:160])
for sub in ("wrapper/dist","prebuilt"):
    r=subprocess.run(["sha256sum","-c","SHA256SUMS"],cwd=ROOT/sub,text=True,capture_output=True)
    check(f"SHA256SUMS {sub}", r.returncode==0, (r.stdout+r.stderr)[:200])

# Static: no python/curl/git invocation in shell scripts; ps1 no python invocation
for script in sorted((ROOT/"revised").glob("*draft5.sh")):
    text=script.read_text(errors="replace")
    bad=[l for l in text.splitlines() if re.search(r"(^|[|;&(]\s*)(python3?|curl|git)\s",l) and not l.lstrip().startswith("#")]
    check(f"{script.name} no python/curl/git invocation", not bad, bad[:3])
for script in sorted((ROOT/"revised").glob("*draft5.ps1")):
    text=script.read_text(errors="replace")
    bad=[l for l in text.splitlines() if re.search(r"(^|[|;&(]\s*)(python3?|py)\s",l) and not l.lstrip().startswith("#")]
    check(f"{script.name} no python invocation", not bad, bad[:3])
# Golden: generator pts/guid/canonical vs expectations
gen=str(ROOT/"prebuilt/linux-amd64/bugworld-generator")
r=subprocess.run([gen,"guid"],text=True,capture_output=True)
check("generator guid 22-char FSC62", r.returncode==0 and re.fullmatch(r"[a-z0-9A-Z-]{22}",r.stdout.strip()) is not None, r.stdout.strip())
r=subprocess.run([gen,"canonical-json","5000","26"],text=True,capture_output=True)
try:
    canon=json.loads(r.stdout); names=[x["name"] for x in canon["services"]]
except Exception:
    names=[]
check("generator canonical-json names", "thea-blueprint" in names and "dsa_1" in names and "" not in names, names)
r=subprocess.run([gen,"http-health","http://127.0.0.1:1/health","1"],text=True,capture_output=True)
check("generator http-health closed port fails", r.returncode!=0)
scenario("go-bootstrap", 7000, {"BARE": True}, "go-bootstrap")
scenario("js", 8000, {}, "js")
dist_hashes_before={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted((ROOT/"wrapper/dist").glob("BUGWORLD-Setup-RUN22.4-*"))}
r=subprocess.run(["bash",str(ROOT/"wrapper/build.sh")],text=True,capture_output=True,timeout=300)
dist_hashes_after={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted((ROOT/"wrapper/dist").glob("BUGWORLD-Setup-RUN22.4-*"))}
check("reproducible rebuild identical wrapper hashes", r.returncode==0 and dist_hashes_before==dist_hashes_after,
      dist_hashes_after)
passed = sum(r["ok"] for r in results)
(ROOT/"evidence").mkdir(exist_ok=True)
(ROOT/"evidence/results.json").write_text(json.dumps({"passed": passed, "total": len(results), "results": results}, indent=2))
(ROOT/"evidence/test-log.txt").write_text("\n".join(log) + f"\n{passed}/{len(results)} checks passed\n")
print(f"{passed}/{len(results)} checks passed")
raise SystemExit(0 if passed == len(results) else 1)
