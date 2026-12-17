// DBUG IPO Installer — Tauri v2 wrapper (Rust backend), v2.2 draft.
// Free, no paid plan, no card. DBUG without the e.
// This backend NEVER edits the bundled scripts. It only:
//   1. verifies their MD5 hashes against the known-good values,
//   2. runs them unchanged (bash + .sh on Linux/macOS, pwsh + .ps1 on
//      Windows), passing the fork answers as options so the script
//      asks nothing except its own confirmation phrase, fed on stdin
//      after the UI collected it,
//   3. streams their output live to the UI,
//   4. checks health: root pair (UBI 2005, Orchestrator year port)
//      and/or project pairs (5005/5026, 5105/5126, ... year ending),
//   5. reports the hierarchy read-only via the installer's
//      --check-project / --root --hierarchy-check (look up / look
//      down; changes nothing), plus the hierarchy declared in each
//      pair's config/bughub.json where present.
//
// v2.2 fork (Dbug, 2026-12-16): scenario one installs at the root,
// unelevated UBI straight to canonical 2005, Orchestrator on the
// Bugworld year port (2026 in Bugworld 2026). Scenario two installs
// bugworld_project_0 (renameable) at a chosen location; the installer
// creates flat bugworld_project_1..9 siblings inside it on the user's
// machine (not nested inside each other, not repo directories),
// 2-10 instances (minimum TWO embedded: outer renameable, inner
// exactly bugworld_project_1, the marker), 5000-series ports. Before
// install/delete the scripts run a bounded whole-machine scan for the
// top / port-leasing authority (root pair outranks; else verified
// scenario-two outer by contents); the UI exposes that scan read-only
// (machine_scan command). The
// Orchestrator ending is the Bugworld year, tied to Lunar New Year
// new-moon transitions cached to microseconds until 2031 in the
// script and the v2.2 specification; the table below mirrors it.
//
// Hierarchy (Dbug, 2026-12-16): one central hub manages port
// bindings. A .bughub at the root is the top/most senior dominant
// ("number one boss"); otherwise the top project folder's
// Orchestrator is dominant and flat sibling pairs are subsidiaries
// deferring directly to the dominant; the dominant leases/releases ports. If a
// root pair already exists above a chosen-location project, the
// root stays dominant and the project top is its subsidiary.
// DESIGN DECISION, NOT CONFIRMED BY DBUG: seniority declared at
// install time (config/bughub.json + bugbase.db) is Muse's
// proposal; the UI flags it as unconfirmed wherever shown. The
// deferral/lease protocol between Orchestrators is not yet defined.
//
// Windows: the bundled .ps1 pair is now the v2.2 draft2 fork pair,
// but it is UNTESTED (no pwsh on the build VM; parse check pending)
// and the Windows executable build waits for BUGBASE-PC1/PC2 on
// 2026-12-20. The .ps1 installer has no --hierarchy-check switch
// yet, so the hierarchy report is Linux/macOS-only for now.

#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use serde::Serialize;
use std::fs;
use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpStream;
use std::path::PathBuf;
use std::process::{Child, Command, Stdio};
use std::time::{Duration, SystemTime, UNIX_EPOCH};
use tauri::{AppHandle, Emitter, Manager};

// Known-good hashes of the bundled scripts.
// Linux/macOS: v2.2 draft2 scripts (fork + hierarchy + canonical
// services map, GUID_BA node-type correction, unelevated UBI
// activation/heartbeat recording), copied byte-identical from
// scripts/initialize_ipo_regime.v2.2-draft2.sh and
// scripts/delete_ipo_regime.v2.2-draft2.sh on 2026-12-16
// (redraft rebuild 2026-12-16: minimum-two + machine scan;
// cmp-verified against the source scripts).
#[cfg(not(windows))]
pub const INSTALLER_MD5: &str = "4ee888f2dcd4cc89b57c9c00956d8da9";
#[cfg(not(windows))]
pub const INSTALLER_NAME: &str = "initialize_ipo_regime.v2.2-draft2.sh";
#[cfg(not(windows))]
pub const DELETE_MD5: &str = "2772ce7620496c43d5f6340067901e3e";
#[cfg(not(windows))]
pub const DELETE_NAME: &str = "delete_ipo_regime.v2.2-draft2.sh";
// Windows: v2.2 draft2 .ps1 pair (fork + hierarchy), copied
// byte-identical from scripts/*.v2.2-draft2.ps1 on 2026-12-16.
// UNTESTED: no pwsh on the build VM, parse check pending; Windows
// executable build and testing wait for BUGBASE-PC1/PC2, 2026-12-20.
#[cfg(windows)]
pub const INSTALLER_MD5: &str = "601c8b58075e7e57e463ce72b1d6c767";
#[cfg(windows)]
pub const INSTALLER_NAME: &str = "initialize_ipo_regime.v2.2-draft2.ps1";
#[cfg(windows)]
pub const DELETE_MD5: &str = "0d09e883b4e61881e9ce679ff9537b3d";
#[cfg(windows)]
pub const DELETE_NAME: &str = "delete_ipo_regime.v2.2-draft2.ps1";

// Orchestrator overlay drafts the .sh installer copies into each
// pair from ../orchestrator beside scripts/ (byte-identical copies
// of orchestrator/*.v2.2-draft.js, 2026-12-16). config.v2.2-draft.js
// is deliberately NOT bundled: the shell overlay does not copy it
// (the installer writes its own config.js reading bughub.json), so
// bundling it would be dead weight and a second source of truth.
// Flagged for Dbug: bundle config draft only if the overlay grows
// to copy it.
pub const OVERLAY_MD5: &[(&str, &str)] = &[
    ("portAllocator.v2.2-draft.js", "b591af5e36be4343eaa3189c2270c8aa"),
    ("database.v2.2-draft.js", "6305bfc0316a4bace74c9d2f5ecd553c"),
    ("serviceFactory.v2.2-draft.js", "bfec0d148359a5916fef9c70a854e5e2"),
    ("leaseRoutes.v2.2-draft.js", "f8cbf637dc107e5ba8132b3a446aea69"),
];

// Lunar New Year new-moon transition instants (UTC, microseconds in
// the script/spec table; whole seconds suffice to pick the year).
// (unix seconds, Bugworld year entered)
const TRANSITIONS: &[(u64, u32)] = &[
    (1801929367, 2027), // 2027-02-06T15:56:07.253204Z
    (1832512351, 2028), // 2028-01-26T15:12:31.044744Z
    (1865673091, 2029), // 2029-02-13T10:31:31.675719Z
    (1896278851, 2030), // 2030-02-02T16:07:31.715394Z
    (1926909061, 2031), // 2031-01-23T04:31:01.021972Z
    (1960093456, 2032), // 2032-02-11T06:24:16.960850Z
];

fn bugworld_year() -> u32 {
    let now = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0);
    let mut year = 2026;
    for (instant, entered) in TRANSITIONS {
        if now >= *instant {
            year = *entered;
        }
    }
    year
}

#[derive(Serialize, Clone)]
struct HashResult {
    file: String,
    expected: String,
    actual: String,
    ok: bool,
}

#[derive(Serialize, Clone)]
struct HealthEntry {
    label: String,
    port: u16,
    kind: String, // "orchestrator" (HTTP health) or "ubi" (TCP listen)
    role: String, // hierarchy role in plain words (see header note)
    ok: bool,
    body: String,
}

#[derive(Serialize, Clone)]
struct DeclaredHierarchy {
    pair_folder: String,
    declared: String, // plain-words summary, or "not declared ..."
}

#[derive(Serialize, Clone)]
struct HierarchyResult {
    target: String,
    exit_code: Option<i32>,
    report: String,
    declared: Vec<DeclaredHierarchy>,
}

#[derive(Serialize, Clone)]
struct HealthResult {
    bugworld_year: u32,
    entries: Vec<HealthEntry>,
}

#[derive(Serialize, Clone)]
struct RunResult {
    script: String,
    exit_code: Option<i32>,
    success: bool,
    guid_ba: Option<String>,
    guid_ca: Option<String>,
}

fn scripts_dir(app: &AppHandle) -> Result<PathBuf, String> {
    // Bundled scripts live in the Tauri resources folder.
    // In dev, fall back to src-tauri/scripts next to this source tree.
    // The portAllocator overlay lives in ../orchestrator beside
    // scripts/ in both layouts, as the .sh installer expects.
    let resource = app
        .path()
        .resource_dir()
        .map_err(|e| e.to_string())?
        .join("scripts");
    if resource.join(INSTALLER_NAME).exists() {
        return Ok(resource);
    }
    let dev = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("scripts");
    if dev.join(INSTALLER_NAME).exists() {
        return Ok(dev);
    }
    // Standalone bundle: scripts/ and orchestrator/ beside the executable.
    if let Ok(exe) = std::env::current_exe() {
        if let Some(dir) = exe.parent() {
            let beside = dir.join("scripts");
            if beside.join(INSTALLER_NAME).exists() {
                return Ok(beside);
            }
        }
    }
    Err("Bundled scripts not found. Reinstall the wrapper.".to_string())
}

fn md5_of(path: &PathBuf) -> Result<String, String> {
    let bytes = fs::read(path).map_err(|e| format!("cannot read {}: {}", path.display(), e))?;
    Ok(format!("{:x}", md5::compute(&bytes)))
}

#[tauri::command]
fn verify_hashes(app: AppHandle) -> Result<Vec<HashResult>, String> {
    let dir = scripts_dir(&app)?;
    let mut out = Vec::new();
    for (name, expected) in [(INSTALLER_NAME, INSTALLER_MD5), (DELETE_NAME, DELETE_MD5)] {
        let path = dir.join(name);
        let actual = md5_of(&path)?;
        out.push(HashResult {
            file: name.to_string(),
            expected: expected.to_string(),
            actual: actual.clone(),
            ok: actual.eq_ignore_ascii_case(expected),
        });
    }
    // Orchestrator overlay drafts in ../orchestrator beside scripts/.
    // A missing overlay is reported, not fatal here: the installer
    // itself warns and keeps its embedded allocator (flagged stub).
    if let Some(parent) = dir.parent() {
        let orch = parent.join("orchestrator");
        for (name, expected) in OVERLAY_MD5 {
            let path = orch.join(name);
            let (actual, ok) = match md5_of(&path) {
                Ok(a) => {
                    let ok = a.eq_ignore_ascii_case(expected);
                    (a, ok)
                }
                Err(_) => ("(missing)".to_string(), false),
            };
            out.push(HashResult {
                file: format!("orchestrator/{}", name),
                expected: expected.to_string(),
                actual,
                ok,
            });
        }
    }
    Ok(out)
}

fn parse_guids(log: &str) -> (Option<String>, Option<String>) {
    // Public codes only; secret halves are never printed by the scripts.
    let mut ba = None;
    let mut ca = None;
    for line in log.lines() {
        for (marker, slot) in [("GUID_BA", &mut ba), ("GUID_CA", &mut ca)] {
            if line.contains(marker) {
                if let Some(v) = line.rsplit(|c: char| c == ':' || c.is_whitespace()).next() {
                    let v = v.trim().trim_matches(|c| c == ')' || c == '.');
                    if v.len() >= 8 && v.chars().all(|c| c.is_ascii_alphanumeric() || c == '-') {
                        *slot = Some(v.to_string());
                    }
                }
            }
        }
    }
    (ba, ca)
}

/// Options collected by the UI, mirroring the script's questions:
/// fork, username, ENV, location, project name, instances.
#[derive(serde::Deserialize, Clone, Default)]
#[serde(rename_all = "camelCase", default)]
struct InstallOptions {
    fork: String, // "root" | "non-root"
    user_name: String,
    env_value: String,
    location: String,
    project_name: String,
    instances: u32,
    project_path: String, // delete: full path of bugworld_project_0
}

/// Run one bundled script, streaming stdout+stderr live.
/// `confirmation` must be the exact words the script itself asks for,
/// otherwise we refuse to start — the UI collects them first.
#[tauri::command]
fn run_script(
    app: AppHandle,
    script: String,
    confirmation: String,
    options: InstallOptions,
) -> Result<RunResult, String> {
    let is_delete = match script.as_str() {
        "delete" => true,
        "install" => false,
        _ => return Err("Unknown script. Choose delete or install.".to_string()),
    };
    let name = if is_delete { DELETE_NAME } else { INSTALLER_NAME };
    // Delete phrase: whole project tree vs root pair, same words in
    // the .sh and the v2.2 draft2 .ps1 pair.
    let expected_confirmation = if is_delete {
        if options.fork == "root" {
            "DELETE IPO REGIME"
        } else {
            "DELETE BUGWORLD PROJECT"
        }
    } else {
        "INITIALIZE IPO REGIME"
    };
    if confirmation.trim() != expected_confirmation {
        return Err(format!(
            "Confirmation did not match. Type exactly: {}",
            expected_confirmation
        ));
    }
    // Hash check first — never run a script whose fingerprint changed.
    let dir = scripts_dir(&app)?;
    let path = dir.join(name);
    let expected_md5 = if is_delete { DELETE_MD5 } else { INSTALLER_MD5 };
    let actual = md5_of(&path)?;
    if !actual.eq_ignore_ascii_case(expected_md5) {
        return Err(format!(
            "Hash mismatch for {}: expected {}, got {}. Stopping — do not run it.",
            name, expected_md5, actual
        ));
    }

    let mut cmd;
    #[cfg(windows)]
    {
        // Windows v2.2 draft2 .ps1 pair: same fork as the .sh pair.
        // UNTESTED until BUGBASE-PC1/PC2 on 2026-12-20 (no pwsh on
        // the build VM); parameter names mirror the .ps1 param block.
        cmd = Command::new("pwsh");
        cmd.arg("-NoProfile")
            .arg("-ExecutionPolicy")
            .arg("Bypass")
            .arg("-File")
            .arg(&path);
        if is_delete {
            if options.fork == "root" {
                cmd.arg("-Root");
                if !options.location.trim().is_empty() {
                    cmd.args(["-RootParent", options.location.trim()]);
                }
            } else {
                let project = if !options.project_path.trim().is_empty() {
                    options.project_path.trim().to_string()
                } else {
                    let loc = if options.location.trim().is_empty() {
                        std::env::var("USERPROFILE").unwrap_or_default()
                    } else {
                        options.location.trim().trim_end_matches('\\').to_string()
                    };
                    let pname = if options.project_name.trim().is_empty() {
                        "bugworld_project_0"
                    } else {
                        options.project_name.trim()
                    };
                    format!("{}\\{}", loc, pname)
                };
                cmd.args(["-Project", &project]);
            }
        } else if options.fork == "root" {
            cmd.arg("-Root");
            if !options.location.trim().is_empty() {
                cmd.args(["-RootParent", options.location.trim()]);
            }
        } else {
            cmd.arg("-NonRoot");
            if !options.location.trim().is_empty() {
                cmd.args(["-Location", options.location.trim()]);
            }
            if !options.project_name.trim().is_empty() {
                cmd.args(["-ProjectName", options.project_name.trim()]);
            }
            let n = options.instances.clamp(2, 10); // scenario two minimum two
            cmd.args(["-Instances", &n.to_string()]);
        }
        if !is_delete {
            if !options.env_value.trim().is_empty() {
                cmd.args(["-Environment", options.env_value.trim()]);
            }
            if !options.user_name.trim().is_empty() {
                cmd.args(["-UserName", options.user_name.trim()]);
            }
        }
    }
    #[cfg(not(windows))]
    {
        cmd = Command::new("bash");
        cmd.arg(&path);
        if is_delete {
            if options.fork == "root" {
                cmd.arg("--root");
                if !options.location.trim().is_empty() {
                    cmd.args(["--root-parent", options.location.trim()]);
                }
            } else {
                let project = if !options.project_path.trim().is_empty() {
                    options.project_path.trim().to_string()
                } else {
                    let loc = if options.location.trim().is_empty() {
                        std::env::var("HOME").unwrap_or_default()
                    } else {
                        options.location.trim().trim_end_matches('/').to_string()
                    };
                    let pname = if options.project_name.trim().is_empty() {
                        "bugworld_project_0"
                    } else {
                        options.project_name.trim()
                    };
                    format!("{}/{}", loc, pname)
                };
                cmd.args(["--project", &project]);
            }
        } else if options.fork == "root" {
            cmd.arg("--root");
            if !options.location.trim().is_empty() {
                cmd.args(["--root-parent", options.location.trim()]);
            }
        } else {
            cmd.arg("--non-root");
            if !options.location.trim().is_empty() {
                cmd.args(["--location", options.location.trim()]);
            }
            if !options.project_name.trim().is_empty() {
                cmd.args(["--project-name", options.project_name.trim()]);
            }
            let n = options.instances.clamp(2, 10); // scenario two minimum two
            cmd.args(["--instances", &n.to_string()]);
        }
        if !is_delete {
            if !options.env_value.trim().is_empty() {
                cmd.args(["--env", options.env_value.trim()]);
            }
            if !options.user_name.trim().is_empty() {
                cmd.args(["--user-name", options.user_name.trim()]);
            }
        }
    }

    let mut child: Child = cmd
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|e| format!("Could not start the script runner ({}).", e))?;

    // Feed the script's own confirmation on stdin. All other answers
    // were supplied as options, so nothing else is asked (the v2.2
    // draft2 .ps1 pair asks the same fork questions as the .sh pair
    // and no separate YES; the UI tick box is consent, not an answer
    // fed to the script).
    if let Some(mut stdin) = child.stdin.take() {
        let _ = writeln!(stdin, "{}", expected_confirmation);
        let _ = stdin.flush();
    }

    // Stream stdout and stderr line by line to the UI.
    let stdout = child.stdout.take();
    let stderr = child.stderr.take();
    let mut handles = Vec::new();
    for stream in [stdout.map(|s| Box::new(s) as Box<dyn Read + Send>),
                   stderr.map(|s| Box::new(s) as Box<dyn Read + Send>)]
    {
        if let Some(out) = stream {
            let a = app.clone();
            handles.push(std::thread::spawn(move || {
                let reader = BufReader::new(out);
                let mut lines = Vec::new();
                for line in reader.lines() {
                    if let Ok(l) = line {
                        let _ = a.emit("log-line", &l);
                        lines.push(l);
                    }
                }
                lines
            }));
        }
    }
    let status = child.wait().map_err(|e| e.to_string())?;
    let mut log = String::new();
    for h in handles {
        if let Ok(lines) = h.join() {
            for l in lines {
                log.push_str(&l);
                log.push('\n');
            }
        }
    }
    let (guid_ba, guid_ca) = parse_guids(&log);
    Ok(RunResult {
        script: name.to_string(),
        exit_code: status.code(),
        success: status.success(),
        guid_ba,
        guid_ca,
    })
}

fn orchestrator_health(port: u16) -> (bool, String) {
    let mut ok = false;
    let mut body = String::new();
    if let Ok(mut stream) = TcpStream::connect(("127.0.0.1", port)) {
        let _ = stream.set_read_timeout(Some(Duration::from_secs(3)));
        let _ = stream.set_write_timeout(Some(Duration::from_secs(3)));
        if stream
            .write_all(b"GET /bughub/v1/health HTTP/1.0\r\nHost: 127.0.0.1\r\n\r\n")
            .is_ok()
        {
            let mut buf = String::new();
            if stream.read_to_string(&mut buf).is_ok() {
                ok = buf.contains("200") && buf.contains("\"status\":\"ok\"");
                body = buf;
            }
        }
    }
    (ok, body)
}

/// Health for the root pair and project pairs 1..=instances, each
/// labelled with its hierarchy role. Orchestrator ports end with the
/// Bugworld year (26 in 2026, 27 in 2027, ...); UBI ports end 05.
/// DBPA-bumped ports (+10000) are not probed here; the script
/// records those in port-binding.json. Roles: root pair = top/most
/// senior dominant; project pair 1 (top folder) = dominant unless a
/// root pair sits above it, when it is that root's subsidiary;
/// pairs 2..10 = subsidiaries deferring directly to the dominant.
#[tauri::command]
fn check_health(instances: u32) -> HealthResult {
    let year = bugworld_year();
    let ending = (year % 100) as u16;
    let mut entries = Vec::new();
    let root_orch = year as u16; // 2026 in Bugworld 2026
    let (ok, body) = orchestrator_health(root_orch);
    entries.push(HealthEntry {
        label: format!("Root Orchestrator (Bugworld {})", year),
        port: root_orch,
        kind: "orchestrator".to_string(),
        role: "dominant — top/most senior (number one boss), leases/releases ports".to_string(),
        ok,
        body,
    });
    entries.push(HealthEntry {
        label: "Root unelevated UBI".to_string(),
        port: 2005,
        kind: "ubi".to_string(),
        role: "root pair".to_string(),
        ok: TcpStream::connect(("127.0.0.1", 2005)).is_ok(),
        body: String::new(),
    });
    let n = instances.clamp(2, 10);
    for pair in 1..=n {
        let base = 5000 + (pair as u16 - 1) * 100;
        let orch = base + ending;
        let (ok, body) = orchestrator_health(orch);
        entries.push(HealthEntry {
            label: format!("Project pair {} Orchestrator", pair),
            port: orch,
            kind: "orchestrator".to_string(),
            role: if pair == 1 {
                "project top — dominant central hub, unless a root pair sits above it (then subsidiary of the root)".to_string()
            } else {
                "subsidiary — defers directly to the dominant".to_string()
            },
            ok,
            body,
        });
        entries.push(HealthEntry {
            label: format!("Project pair {} unelevated UBI", pair),
            port: base + 5,
            kind: "ubi".to_string(),
            role: if pair == 1 { "project top pair".to_string() } else { "subsidiary pair".to_string() },
            ok: TcpStream::connect(("127.0.0.1", base + 5)).is_ok(),
            body: String::new(),
        });
    }
    HealthResult {
        bugworld_year: year,
        entries,
    }
}

/// Declared hierarchy of the pair in `pair_folder`, from its
/// .bughub/config/bughub.json — hierarchy fields only, never any
/// other config content. Seniority declared at install is Muse's
/// proposal, NOT confirmed by Dbug (flagged in the UI).
fn declared_hierarchy(pair_folder: &PathBuf) -> DeclaredHierarchy {
    let cfg = pair_folder.join(".bughub").join("config").join("bughub.json");
    let declared = fs::read_to_string(&cfg)
        .ok()
        .and_then(|t| serde_json::from_str::<serde_json::Value>(&t).ok())
        .and_then(|v| {
            let h = v.get("hierarchy").cloned().unwrap_or(serde_json::Value::Null);
            let pd = v.get("port_doctrine").cloned().unwrap_or(serde_json::Value::Null);
            let role = h
                .get("role")
                .or_else(|| pd.get("hierarchy_role"))
                .and_then(|x| x.as_str())
                .map(|s| s.to_string());
            role.map(|role| {
                let rank = h
                    .get("seniority_rank")
                    .or_else(|| pd.get("seniority_rank"))
                    .map(|x| x.to_string())
                    .unwrap_or_else(|| "?".to_string());
                let dom_port = h
                    .get("dominant_orchestrator_port")
                    .or_else(|| pd.get("dominant_orchestrator_port"))
                    .map(|x| x.to_string())
                    .unwrap_or_else(|| "unknown".to_string());
                format!(
                    "declared {} (seniority rank {}, dominant Orchestrator port {})",
                    role, rank, dom_port
                )
            })
        })
        .unwrap_or_else(|| {
            "not declared (pre-hierarchy install, or no readable bughub.json)".to_string()
        });
    DeclaredHierarchy {
        pair_folder: pair_folder.display().to_string(),
        declared,
    }
}

/// Read-only hierarchy report. Linux/macOS: runs the bundled
/// installer's --check-project <folder> (chosen location) or
/// --root [--root-parent <folder>] --hierarchy-check, which prints
/// the structural look-up/look-down chain and changes nothing.
/// Windows: the v2.2 draft2 .ps1 installer has no hierarchy-check
/// switch yet (untested; BUGBASE-PC1/PC2, 2026-12-20), so this
/// returns the declared roles only and says so.
#[tauri::command]
fn hierarchy_check(app: AppHandle, options: InstallOptions) -> Result<HierarchyResult, String> {
    let (target, pair_folders): (String, Vec<PathBuf>) = if options.fork == "root" {
        let parent = if options.location.trim().is_empty() {
            PathBuf::from("/")
        } else {
            PathBuf::from(options.location.trim())
        };
        (parent.display().to_string(), vec![parent])
    } else {
        let project = if !options.project_path.trim().is_empty() {
            PathBuf::from(options.project_path.trim())
        } else {
            let loc = if options.location.trim().is_empty() {
                std::env::var("HOME")
                    .or_else(|_| std::env::var("USERPROFILE"))
                    .unwrap_or_default()
            } else {
                options.location.trim().trim_end_matches('/').to_string()
            };
            let pname = if options.project_name.trim().is_empty() {
                "bugworld_project_0"
            } else {
                options.project_name.trim()
            };
            PathBuf::from(loc).join(pname)
        };
        let mut folders = vec![project.clone()];
        for n in 1..=9 {
            let sibling = project.join(format!("bugworld_project_{}", n));
            if sibling.join(".bughub").is_dir() {
                folders.push(sibling);
            }
        }
        (project.display().to_string(), folders)
    };
    let declared: Vec<DeclaredHierarchy> =
        pair_folders.iter().map(declared_hierarchy).collect();

    #[cfg(windows)]
    {
        let _ = &app;
        return Ok(HierarchyResult {
            target,
            exit_code: None,
            report: "Structural look-up/look-down check is not in the Windows .ps1 draft yet \
                     (untested; Windows build and testing wait for BUGBASE-PC1/PC2 on \
                     2026-12-20). Declared roles below are read from bughub.json only."
                .to_string(),
            declared,
        });
    }
    #[cfg(not(windows))]
    {
        // Hash check first, exactly as for install/delete.
        let dir = scripts_dir(&app)?;
        let path = dir.join(INSTALLER_NAME);
        let actual = md5_of(&path)?;
        if !actual.eq_ignore_ascii_case(INSTALLER_MD5) {
            return Err(format!(
                "Hash mismatch for {}: expected {}, got {}. Stopping — do not run it.",
                INSTALLER_NAME, INSTALLER_MD5, actual
            ));
        }
        let mut cmd = Command::new("bash");
        cmd.arg(&path);
        if options.fork == "root" {
            cmd.arg("--root");
            if !options.location.trim().is_empty() {
                cmd.args(["--root-parent", options.location.trim()]);
            }
            cmd.arg("--hierarchy-check");
        } else {
            cmd.args(["--check-project", &target]);
        }
        let out = cmd
            .stdin(Stdio::null())
            .output()
            .map_err(|e| format!("Could not run the hierarchy check ({}).", e))?;
        let mut report = String::from_utf8_lossy(&out.stdout).to_string();
        let stderr = String::from_utf8_lossy(&out.stderr).to_string();
        if !stderr.trim().is_empty() {
            report.push_str(&stderr);
        }
        Ok(HierarchyResult {
            target,
            exit_code: out.status.code(),
            report,
            declared,
        })
    }
}

#[derive(Serialize, Clone)]
struct ScanResult {
    exit_code: Option<i32>,
    report: String,
}

/// Whole-machine scan, read-only: runs the bundled installer's
/// --machine-scan (Linux/macOS) / -MachineScan (Windows .ps1,
/// UNTESTED until BUGBASE-PC1/PC2 on 2026-12-20) after the same
/// hash check as install/delete. Bounded scan; root pair outranks,
/// else verified scenario-two outer (contents +
/// bugworld_project_1 marker). Changes nothing.
#[tauri::command]
fn machine_scan(app: AppHandle) -> Result<ScanResult, String> {
    let dir = scripts_dir(&app)?;
    let path = dir.join(INSTALLER_NAME);
    let actual = md5_of(&path)?;
    if !actual.eq_ignore_ascii_case(INSTALLER_MD5) {
        return Err(format!(
            "Hash mismatch for {}: expected {}, got {}. Stopping — do not run it.",
            INSTALLER_NAME, INSTALLER_MD5, actual
        ));
    }
    let mut cmd;
    #[cfg(windows)]
    {
        cmd = Command::new("pwsh");
        cmd.arg("-NoProfile")
            .arg("-ExecutionPolicy")
            .arg("Bypass")
            .arg("-File")
            .arg(&path)
            .arg("-MachineScan");
    }
    #[cfg(not(windows))]
    {
        cmd = Command::new("bash");
        cmd.arg(&path).arg("--machine-scan");
    }
    let out = cmd
        .stdin(Stdio::null())
        .output()
        .map_err(|e| format!("Could not run the machine scan ({}).", e))?;
    let mut report = String::from_utf8_lossy(&out.stdout).to_string();
    let stderr = String::from_utf8_lossy(&out.stderr).to_string();
    if !stderr.trim().is_empty() {
        report.push_str(&stderr);
    }
    Ok(ScanResult {
        exit_code: out.status.code(),
        report,
    })
}

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            verify_hashes,
            run_script,
            check_health,
            hierarchy_check,
            machine_scan
        ])
        .run(tauri::generate_context!())
        .expect("error while running the DBUG IPO Installer");
}
