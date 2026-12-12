// DBUG IPO Installer — Tauri v2 wrapper (Rust backend).
// Free, no paid plan, no card. DBUG without the e.
// This backend NEVER edits the .ps1 files. It only:
//   1. verifies their MD5 hashes against the known-good values,
//   2. runs them unchanged with pwsh -File,
//   3. streams their output live to the UI,
//   4. checks health on 2026 and port 5005 afterwards.
// Windows-only execution: pwsh is a Windows program. On Linux this
// binary will report "pwsh not found" instead of pretending to run.

#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use serde::Serialize;
use std::fs;
use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpStream;
use std::path::PathBuf;
use std::process::{Child, Command, Stdio};
use std::time::Duration;
use tauri::{AppHandle, Emitter, Manager};

// Known-good hashes — the exact files Douglas verified on RUN8 (2026-12-09),
// as extended 2026-12-10 with the install-location choice (Douglas's ruling:
// a new user may choose another folder for the pair; the root pair is left
// untouched). Installer: 3,831 lines, 152,293 bytes, MD5 below.
// Previous bundled copy (3,690 lines, 143,401 bytes, MD5
// 5cbd5f024bcaa3f39c1a6192f764ad51, RUN 8 header fix) is superseded — kept
// only in this comment as history, do not use.
pub const INSTALLER_MD5: &str = "bccec7732fd575f2b740f508513184e7";
pub const INSTALLER_NAME: &str = "initialize_ipo_regime.ps1";
// Delete script: 294 lines, 13,052 bytes, install-location guards added 2026-12-10.
pub const DELETE_MD5: &str = "ccbd8706e582461845589a370979cd99";
pub const DELETE_NAME: &str = "delete_ipo_regime.ps1";

#[derive(Serialize, Clone)]
struct HashResult {
    file: String,
    expected: String,
    actual: String,
    ok: bool,
}

#[derive(Serialize, Clone)]
struct HealthResult {
    orchestrator_2026: bool,
    orchestrator_body: String,
    server_5005: bool,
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
    let mut ba = None;
    let mut ca = None;
    for line in log.lines() {
        // Installer prints: "OK Your tenancy's public code (GUID_BA): dZQ3RZsSQ7t"
        // and "OK Your public client code (GUID_CA): 6BOSlIEcUP7"
        if let Some(v) = line.split("(GUID_BA):").nth(1) {
            ba = Some(v.trim().to_string());
        }
        if let Some(v) = line.split("(GUID_CA):").nth(1) {
            ca = Some(v.trim().to_string());
        }
    }
    (ba, ca)
}

/// Run one bundled script with pwsh, streaming stdout+stderr live.
/// `confirmation` must be the exact words the script itself asks for,
/// otherwise we refuse to start — the UI collects them first.
#[tauri::command]
fn run_script(
    app: AppHandle,
    script: String,
    confirmation: String,
    user_name: String,
) -> Result<RunResult, String> {
    // Install location (2026-12-10): the scripts now ASK where the pair shall
    // live when -DbugRoot / -BugHubRoot are not given. This wrapper passes
    // both explicitly — always the root pair, C:\dbug + C:\.bughub — so the
    // question is skipped and the confirmations fed on stdin below are read
    // by the questions they belong to (YES, then INITIALIZE / DELETE IPO
    // REGIME). Without these two arguments the fed YES would be misread as
    // the folder answer. A location choice inside the wrapper's own window
    // is still open, not built yet: until then the wrapper installs at the
    // root pair only.
    let (name, expected_confirmation, extra_args): (&str, &str, Vec<String>) = match script.as_str() {
        "delete" => (
            DELETE_NAME,
            "DELETE IPO REGIME",
            vec![
                "-DbugRoot".to_string(),
                "C:\\dbug".to_string(),
                "-BugHubRoot".to_string(),
                "C:\\.bughub".to_string(),
            ],
        ),
        "install" => (
            INSTALLER_NAME,
            "INITIALIZE IPO REGIME",
            vec![
                "-UserName".to_string(),
                user_name.trim().to_string(),
                "-DbugRoot".to_string(),
                "C:\\dbug".to_string(),
                "-BugHubRoot".to_string(),
                "C:\\.bughub".to_string(),
            ],
        ),
        _ => return Err("Unknown script. Choose delete or install.".to_string()),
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
    let expected_md5 = if script == "delete" { DELETE_MD5 } else { INSTALLER_MD5 };
    let actual = md5_of(&path)?;
    if !actual.eq_ignore_ascii_case(expected_md5) {
        return Err(format!(
            "Hash mismatch for {}: expected {}, got {}. Stopping — do not run it.",
            name, expected_md5, actual
        ));
    }

    let mut child: Child = Command::new("pwsh")
        .arg("-NoProfile")
        // The app has already verified the script fingerprint above, so
        // bypass the machine execution policy for this one verified file.
        // Without this, Windows blocks installer-delivered scripts with
        // "AuthorizationManager check failed" (found on clean test PC,
        // 2026-12-11 evening run).
        .arg("-ExecutionPolicy")
        .arg("Bypass")
        .arg("-File")
        .arg(&path)
        .args(&extra_args)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|e| {
            format!(
                "Could not start pwsh ({}). This wrapper only runs on Windows with PowerShell 7 installed.",
                e
            )
        })?;

    // Feed the script's own confirmations on stdin, in the order it asks:
    // delete asks once; install asks YES, then INITIALIZE IPO REGIME.
    // The UI already collected the final confirmation; YES is the
    // Step-1 reinstatement answer, collected as a separate tick box.
    // The install-location question is not fed here: it is skipped
    // because -DbugRoot / -BugHubRoot are passed above.
    if let Some(mut stdin) = child.stdin.take() {
        if script == "install" {
            let _ = writeln!(stdin, "YES");
        }
        let _ = writeln!(stdin, "{}", expected_confirmation);
        let _ = stdin.flush();
    }

    // Stream stdout and stderr line by line to the UI.
    let app_out = app.clone();
    let stdout = child.stdout.take();
    let stderr = child.stderr.take();
    let mut log = String::new();
    let mut handles = Vec::new();
    if let Some(out) = stdout {
        let a = app_out.clone();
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
    if let Some(err) = stderr {
        let a = app_out.clone();
        handles.push(std::thread::spawn(move || {
            let reader = BufReader::new(err);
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
    let status = child.wait().map_err(|e| e.to_string())?;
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

#[tauri::command]
fn check_health() -> HealthResult {
    // Orchestrator: plain HTTP GET to 127.0.0.1:2026/bughub/v1/health
    let mut orchestrator_2026 = false;
    let mut orchestrator_body = String::new();
    if let Ok(mut stream) = TcpStream::connect(("127.0.0.1", 2026)) {
        let _ = stream.set_read_timeout(Some(Duration::from_secs(3)));
        let _ = stream.set_write_timeout(Some(Duration::from_secs(3)));
        if stream
            .write_all(b"GET /bughub/v1/health HTTP/1.0\r\nHost: 127.0.0.1\r\n\r\n")
            .is_ok()
        {
            let mut buf = String::new();
            if stream.read_to_string(&mut buf).is_ok() {
                orchestrator_body = buf.clone();
                orchestrator_2026 = buf.contains("200") && buf.contains("\"status\":\"ok\"");
            }
        }
    }
    // Server: is anything listening on 5005?
    let server_5005 = TcpStream::connect(("127.0.0.1", 5005)).is_ok();
    HealthResult {
        orchestrator_2026,
        orchestrator_body,
        server_5005,
    }
}

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![verify_hashes, run_script, check_health])
        .run(tauri::generate_context!())
        .expect("error while running the DBUG IPO Installer");
}
