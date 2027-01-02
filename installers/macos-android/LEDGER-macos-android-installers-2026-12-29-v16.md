# BUGWORLD Android v1.0.0.16 ledger (29 Dec 2026)

Douglas chose 29 Dec 2026: "Build v1.0.0.16, then record it in
the three places after I phone-test it."

## Gate status

- Built and verified LOCALLY only.
- NOT uploaded to the dbugproductions@gmail.com Drive.
- NOT pushed to bugworld2026/bughub; no GitHub Release created.
- NOT written to the bugworldorg/2026 dated journal.
- Nobody messaged. Nothing published.
- The three records happen only after Douglas phone-tests v16
  (install straight over v1.0.0.15, do not uninstall) and gives
  the word.

## Build

- dist/BUGWORLD-Android-v16-target36.apk — 10,868,091 B
  sha256 8d15065e775ef487d090806150657e8a7c80d6f892caa8f68a4579d0119b77cb
- package org.bugworld.setup, versionCode 16,
  versionName 1.0.0.16, minSdk 16, targetSdk 36,
  label BUGWORLD, arm + arm64.
- Permanently signed with the existing BUGWORLD release key
  (CN=BUGWORLD, O=DBUG Productions); apksigner verify PASS
  v1/v2/v3, certificate SHA-256
  7d7d0647d369fb5618242c6d7482d91a93bf77dfcb74d19d36e2684678ac0be4,
  matching v13–v15. zipalign OK. Keystore/passwords remain
  private local custody only, outside any repo; no secret or
  location is recorded here.
- dist/BUGWORLD-Android-v16-unsigned.apk is the intermediate
  gogio output, not for installation.
- Free local toolchain only (Go 1.23.4, patched local gogio,
  Temurin JDK 17, Android SDK build-tools 36). Nothing cost
  money. Bugs are free !!!
- go test ./internal/... PASS; go vet ./internal/... clean.
- Embedded RUN20 pair unchanged byte-for-byte
  (3ff101a5...a68d / 9e774ce5...5738).
- Launcher icon unchanged (settled blue Bugball at about 69%
  launcher render on white, generous white around).

## GUI implemented in v16 (cmd/BUGWORLD/main.go)

- Original bugball header in-app: embedded
  cmd/BUGWORLD/bugball.png, SHA-256
  a7a9381798829219990d3037945c2d35c57957219e7e587432bcda615f0aed92,
  matching MC's brief. No drawn stand-in.
- Buttons first, plain words first: "Welcome to BUGWORLD",
  buttons explained before the terminal; guided terminal
  retained below as a peer, with Copy output, examples,
  capped/scrolling output and Run reachable. Page scrolls;
  16dp padding all round retained from v14.
- "Your BUGWORLD nest" wording: one nest of 2–10 instances,
  first two always made (bugworld_project_0/_1), core
  services always on with no toggles, default name x shown
  as dbug_x and admin_x (never dbugx as a display name, no
  full-name example).
- Scenario choice buttons. Scenario two is the default and
  the only materialising path on Android, unchanged from the
  phone-proven v15 flow: bugworld_project_0 ports
  5026/5005/5004, bugworld_project_1 ports 5126/5105/5104,
  username/ENV prefilled x/0 and stored verbatim, six
  localhost servers via foreground service.
- Scenario one is offered/explained with a plain warning:
  raw sibling pair (.bughub + dbug at root, ports
  2026/2005/2004) may be impossible/inadvisable on some
  filesystems, cannot be materialised safely in the Android
  sandbox in this app, and on a VM root would be deleted
  when the VM is replaced. Selecting scenario one and
  tapping Materialise changes nothing and says so plainly.
- Orchestrator year-port model note in the GUI wording:
  5026/5126 move to 5027/5127 on 2027-02-06.
- BUGWORLD and BUGSWITCH named as single words in the GUI
  wording; app name BUGWORLD all capitals.

## Wording-only vs implemented (honest)

- Nest size 3–10: wording/model only. v16 still materialises
  exactly the two enforced instances, as proven on the phone.
- First-instance rename: not implemented. The proven model
  keeps the fixed name bugworld_project_0; renaming would
  touch materialise/servers/terminal/delete, so it was not
  risked in this build.
- dbug_x / admin_x display names: GUI wording for the
  default name x; manifest fields unchanged from v15
  (username/ENV stored verbatim).
- Orchestrator year mutation 2027-02-06: GUI model note
  only; no port change implemented.
- Scenario one: explanation/warning only on Android, by
  design; it does not materialise.

## Unverified

- Phone overwrite over v1.0.0.15: UNPROVEN until Douglas
  installs v16 straight over v15 without uninstalling and
  confirms the GUI, Materialise, Start servers and terminal.
- macOS: unchanged at v1.0.0.15, unsigned, not run on a
  real Mac. No macOS v16 build was made in this task.

## Next step

Douglas phone-test, one step: install
BUGWORLD-Android-v16-target36.apk straight over v1.0.0.15 —
do not uninstall first. Then screenshot the first screen.
Three records only after that test and his word.

## Addendum, 2 Jan 2027 — phone test complete, recording

Douglas phone-tested v16 on 2 Jan 2027 and gave the word
"Record Android v16 in the three places now": installed over
v1.0.0.15 without uninstalling, GUI opened with the original
bugball (Version 1.0.0.16, target SDK 36), scenario two x/0,
Materialise succeeded (project_0 5026/5005/5004, project_1
5126/5105/5104), guided terminal tree/ports/manifest and Copy
output worked, Start servers ran six localhost servers with
ports confirmed running, Stop servers worked and ports returned
to not running. Samsung Auto Blocker was off for the install and
turned back ON afterwards. macOS remains v1.0.0.15 unsigned,
not run on a real Mac; no macOS v16 exists. Bugs are free !!!
