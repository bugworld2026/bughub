# BUGWORLD Windows installer — Bugs are free !!!

`BUGWORLD-Setup.exe` (PE32+ x86-64 console, built free with Go) embeds
`scripts/initialize_ipo_regime.ps1` and `scripts/delete_ipo_regime.ps1`
(the current Windows mirror pair), extracts them to
`%TEMP%\bugworld-installer`, and runs the chosen script via
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File ...`.

Usage:

- Double-click: menu [1] Install / [2] Delete / [Q] Quit
- `BUGWORLD-Setup.exe --install [-NonRoot] [-NoOpen] [-Instances 2]`
- `BUGWORLD-Setup.exe --delete [delete script arguments...]`
- Extra arguments are forwarded to the PowerShell script.

Build (free, Go): copy the two PS1 scripts beside `main.go`, then
`GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o BUGWORLD-Setup.exe .`

Status: pre-foundation, UNTESTED on Windows until Sunday 2026-12-20
BUGBASE PC1 (Windows 10). PR #2 do-not-merge; hard-lock 2026-12-22.
