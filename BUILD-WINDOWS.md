# Building on Windows

## Prerequisites

- Rust toolchain (stable, MSVC) and Cargo
- Tauri CLI v2
- Microsoft C++ build tools and WebView2 runtime

## Build

```powershell
cd wrapper
cargo tauri build
```

Outputs under `src-tauri\target\release\bundle\`: an MSI and an NSIS setup executable.

## Notes

- Unsigned installers will trigger SmartScreen warnings on other PCs until code-signed.
- On a development machine, Smart App Control can block unsigned Cargo build-script binaries with no per-file bypass. Turning it off may be one-way without reinstalling Windows; decide with that consequence plain. Defender antivirus remains on.
- `tauri.conf.json` must keep `"withGlobalTauri": true`, or all buttons are dead.
- Build on the build machine; test installers only on a clean test machine. Never run installer/delete on a machine holding the live pair.
