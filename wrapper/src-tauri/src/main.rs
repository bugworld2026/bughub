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
//      and/or project pairs (5005/5026, 5105/5126, ... year ending).
//
// v2.2 fork (Dbug, 2026-12-16): scenario one installs at the root,
// unelevated UBI straight to canonical 2005, Orchestrator on the
// Bugworld year port (2026 in Bugworld 2026). Scenario two installs
// bugworld_project_0 (renameable) at a chosen location, nested
// bugworld_project_1..9, 1-10 instances, 5000-series ports. The
// Orchestrator ending is the Bugworld year, tied to Lunar New Year
// new-moon transitions cached to microseconds until 2031 in the
// script and the v2.2 specification; the table below mirrors it.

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
// Linux/macOS: v2.2 draft2 scripts (fork design), copied unchanged
// from scripts/initialize_ipo_regime.v2.2-draft2.sh and
// scripts/delete_ipo_regime.v2.2-draft2.sh on 2026-12-16.
#[cfg(not(windows))]
pub const INSTALLER_MD5: &str = "f7c5cc2807089cb8a62675c91ff28d78";
#[cfg(not(windows))]
pub const INSTALLER_NAME: &str = "initialize_ipo_regime.v2.2-draft2.sh";
#[cfg(not(windows))]
pub const DELETE_MD5: &str = "0034ced70084f9457577e97cc68440ce";
#[cfg(not(windows))]
pub const DELETE_NAME: &str = "delete_ipo_regime.v2.2-draft2.sh";
// Windows: the verified .ps1 pair (RUN8 + 2026-12-10 location choice).
// NOTE: the .ps1 scripts predate the v2.2 fork; Windows still installs
// the root pair only until the PowerShell scripts are redrafted.
#[cfg(windows)]
pub const INSTALLER_MD5: &str = "bccec7732fd575f2b740f508513184e7";
#[cfg(windows)]
pub const INSTALLER_NAME: &str = "initialize_ipo_regime.ps1";
#[cfg(windows)]
pub const DELETE_MD5: &str = "ccbd8706e582461845589a370979cd99";
#[cfg(windows)]
pub const DELETE_NAME: &str = "delete_ipo_regime.ps1";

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
    ok: bool,
    body: String,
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
    // Delete phrase: project tree on Linux/macOS; root pair phrase on
    // Windows (.ps1) and for a Linux root delete.
    let expected_confirmation = if is_delete {
        if cfg!(windows) || options.fork == "root" {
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
        // Windows path unchanged: root pair only, C:\dbug + C:\.bughub,
        // until the .ps1 scripts gain the v2.2 fork.
        cmd = Command::new("pwsh");
        cmd.arg("-NoProfile")
            .arg("-ExecutionPolicy")
            .arg("Bypass")
            .arg("-File")
            .arg(&path);
        if is_delete {
            cmd.args(["-DbugRoot", "C:\\dbug", "-BugHubRoot", "C:\\.bughub"]);
        } else {
            cmd.args([
                "-UserName",
                options.user_name.trim(),
                "-DbugRoot",
                "C:\\dbug",
                "-BugHubRoot",
                "C:\\.bughub",
            ]);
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
            let n = if options.instances == 0 { 1 } else { options.instances.min(10) };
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
    // were supplied as options, so nothing else is asked. On Windows
    // the installer also asks YES (Step 1) first; the UI tick box
    // collected that answer before we were called.
    if let Some(mut stdin) = child.stdin.take() {
        #[cfg(windows)]
        if !is_delete {
            let _ = writeln!(stdin, "YES");
        }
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

/// Health for the root pair and project pairs 1..=instances.
/// Orchestrator ports end with the Bugworld year (26 in 2026, 27 in
/// 2027, ...); UBI ports end 05. DBPA-bumped ports (+10000) are not
/// probed here; the script records those in port-binding.json.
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
        ok,
        body,
    });
    entries.push(HealthEntry {
        label: "Root unelevated UBI".to_string(),
        port: 2005,
        kind: "ubi".to_string(),
        ok: TcpStream::connect(("127.0.0.1", 2005)).is_ok(),
        body: String::new(),
    });
    let n = if instances == 0 { 2 } else { instances.min(10) };
    for pair in 1..=n {
        let base = 5000 + (pair as u16 - 1) * 100;
        let orch = base + ending;
        let (ok, body) = orchestrator_health(orch);
        entries.push(HealthEntry {
            label: format!("Project pair {} Orchestrator", pair),
            port: orch,
            kind: "orchestrator".to_string(),
            ok,
            body,
        });
        entries.push(HealthEntry {
            label: format!("Project pair {} unelevated UBI", pair),
            port: base + 5,
            kind: "ubi".to_string(),
            ok: TcpStream::connect(("127.0.0.1", base + 5)).is_ok(),
            body: String::new(),
        });
    }
    HealthResult {
        bugworld_year: year,
        entries,
    }
}

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![verify_hashes, run_script, check_health])
        .run(tauri::generate_context!())
        .expect("error while running the DBUG IPO Installer");
}
