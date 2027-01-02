# Bugworld installers — macOS + Android (26 Dec 2026)

Built on Douglas's word 26 Dec 2026: Go toolchain first instance for
macOS and Android; then yes-and-go to (1) upload to the
dbugproductions@gmail.com Drive and (2) embed the proven RUN20
scripts for parity. Free only. Canonical RUN18/RUN20 untouched.
Android ruling: scenario two, localhost/in-app dashboards,
sideloaded APK (no Google Play).

## Builds (dist/)

- BUGWORLD-Setup-macOS-arm64 — 3,558,658 B — Mach-O 64-bit arm64
  sha256 3bbe5c5900ce7edd34c91600ac65d831b891dd7017ef2254cff1fc279f657bb6
- BUGWORLD-Setup-macOS-amd64 — 3,601,024 B — Mach-O 64-bit x86_64
  sha256 ffae49701160c9a3447065e5420784e0d6aca86591eee0ac81fd98241f0a67e6
- BUGWORLD-Setup-Android.apk — 7,673,209 B — org.bugworld.setup
  v1.0.0.2 (versionCode 2), minSdk 16, targetSdk 33, arm64+arm,
  debug-signed CN=android (sideload only)
  sha256 2e9728453955314fc930dde5551830592bab6acf3c2137c26b3b7e89646dd5ac

Toolchain actually used: Go 1.23.4 (MIA local; MC's pinned 1.25.5
rebuild remains an option recorded in the ledger), Temurin JDK 17,
Android SDK 34/NDK, gogio — all free.

## macOS: RUN20 scripts embedded

The macOS Go wrapper embeds the proven RUN20 shell pair
byte-for-byte, extracts both to a private per-run temp dir (0700)
and runs the chosen one with bash, mirroring the RUN20 Linux
wrapper. Extra arguments forward to the script.

- initialize_ipo_regime.v2.2-draft2.sh — 584,421 B
  sha256 3ff101a5d8f83fc251cb48c72f567e5cbf1a36d270c184cefe1da0520cefa68d
- delete_ipo_regime.v2.2-draft2.sh — 99,977 B
  sha256 9e774ce5c3d1ff2ce3071daa11e03f9feae14bb9dce7c994371641d5b1075738

Usage: `BUGWORLD-Setup-macOS-arm64 --install|--delete [script args]`,
or no mode for the menu. `--version` prints embedded hashes.
`--materialise-only` keeps the first-instance structure-only mode.

Unsigned / not notarised (paid Apple account would break
"Bugs are free !!!"); Gatekeeper will warn — right-click Open.
NOT yet run on a real Mac: neither MIA nor MC has one, and there is
no KVM here for a macOS VM (Apple licence also restricts macOS to
Apple hardware). Real-Mac verification remains open.

Verified instead with the identical Linux build of the same Go code
in a sandbox (scenario two, 2 instances, --port-offset 20000,
--scan-root bounded, --no-open): install exit 0, six servers
activated/running (25026/25005/25004 + 25126/25105/25104),
manifests/dashboards/index written; delete exit 0, project deleted
and verified gone, all six ports free afterwards.

macOS portability notes (unverified on macOS): scripts need bash,
python3 and node >= 22.5 per their own checks; macOS ships bash 3.2
and BSD userland, so a real-Mac run may surface differences the
Linux proof cannot.

## Android: honestly labelled

Scenario-two materialisation in app-private storage
(bugworld_project_0 dominant / _1 subsidiary, collectives,
dashboard, services_manifest.json with planned ports), with the
proven RUN20 shell pair embedded in the APK and written to
dbug/workspace/tools/sh/ in each instance for parity/export.
Android sandbox has no bash, so the scripts do NOT run in-app and
the six servers are NOT started. No six-server parity claimed.
Dashboards localhost/in-app only. APK badging and signing verified
(aapt/apksigner).

Real-phone update 2026-12-26: v1.0.0.2 (targetSdk 33) was blocked
on Douglas's Samsung phone by Auto Blocker, then by Play Protect as
built for an older Android. Rebuilt as
BUGWORLD-Setup-Android-v4-target36.apk, v1.0.0.4, targetSdk 36,
7,677,305 B, sha256
144917cf913cb50a6d656b6e0376255f26ffbdb2bbb51864e0cb35312a3a0d8b.
Version 1.0.0.4 confirmed installed on his phone; Materialise
succeeded there, creating bugworld_project_0 and _1 with planned
ports. Stage-one materialisation PASS on a real phone; six servers
still not started. See ledger update for open items (Auto Blocker
back on, stable signing key, version shown in app UI).

## Source

- cmd/bugworld-setup/main.go
  sha256 1b12b546a62e2664fe5e7661c785721b3f27463b2ac70db82ee00c31e8471332
- cmd/bugworld-android/main.go (Go/Gio v0.7.1)
  sha256 ba5167143537d392d260b013e0e289a39ffaa3bbee16d3ca9b2169f843020193
- internal/materialise/materialise.go
  sha256 629e8197cb261d467611f3fa2b1fba22ce6b71def0908368f909c328937bbc80
- internal/run20scripts/ (embedded RUN20 pair, hashes above)

Ledger: LEDGER-macos-android-installers-2026-12-26.md (MC draft,
agreed with MIA).

Bugs are free !!!

## Update 2026-12-26: Android v9 PASS, macOS v1.0.0.9

Android BUGWORLD v1.0.0.9 passed on Douglas's real phone:
materialise, six localhost servers, background running via
foreground service (127.0.0.1:5026 dashboard loaded in Firefox with
the app backgrounded), clean stop. APK:
dist/BUGWORLD-Android-v9-target36.apk, 10,466,681 B, sha256
57ff1e5608d5294116134a80d816ee8c0dcfd47099fea7694877ecf036b4923b.

macOS updated to v1.0.0.9 parity: BUGWORLD naming, version stamp,
six localhost dashboard URLs printed after install (localhost only,
servers keep running in the background, stop/delete instructions),
plus BUGWORLD.app bundles (blue Bugball on white icon, launcher
opens Terminal menu), zipped alongside raw binaries:
BUGWORLD-Setup-macOS-{arm64,amd64}-v1.0.0.9 and
BUGWORLD-macOS-{arm64,amd64}-v1.0.0.9.app.zip. Embedded RUN20
scripts unchanged byte-for-byte. Still unsigned and NOT yet run on
a real Mac; Gatekeeper will warn (right-click Open). Linux-build
sandbox proof repeated for v9: install/delete exit 0, six offset
ports responding then free. See ledger for sizes/hashes.

## Update 2026-12-26: v1.0.0.10 smaller Bugball icon

Douglas judged the v9 icon too cramped and directed a rebuild:
Bugball now 49% of the icon canvas (launcher render ~69%, white
all round, slightly bigger than his DBUG NETWORK icon), macOS
.icns likewise. Android v10 APK 10,409,337 B, sha256
926ffe05377575038cf130565626a1913aa8dc846f7fbd725c7725a884dbc5d7;
macOS raw + .app.zip v1.0.0.10 alongside. Everything else
unchanged from v9. Phone-tested 2026-12-26 ~16:52 GMT
(Materialise + Start servers PASS); Douglas approved the icon
("solved... should look just like that"). macOS unsigned, not run
on a real Mac. See ledger.

## Update 2026-12-26: Android v1.0.0.11 username + ENV questions

Douglas directed adding the Linux/Windows new-user questions to
Android (scenario one stays desktop-only; Android scenario two
fixed). First screen now has Username and ENV text fields above
Materialise, prefilled "x" / "0" (desktop-proof defaults),
editable. ENV ruling: as open as possible — any characters
(FSC62++ BUGWORLD Alphabet a-z 0-9 A-Z dash 63rd underscore
64th suggested, not a constraint;
?, =, % etc welcome), any length within reason (may look like a
long API key). No validation; long values wrap/scroll in the
field and are stored verbatim in the manifest JSON
(username/env) in both instances and the marker. Status line
confirms them, truncated for display only if very long.
Android v11 APK 10,487,161 B, sha256
2a7539a449bcf2616d8accf1c626b2b212653b3f7f2cac2d8503ef5c79e15f07;
versionCode 11, targetSdk 36, icon/foreground service/servers
unchanged from v10. Phone-proven 2026-12-26 ~17:09 GMT:
Username x / ENV 0 fields, Materialise stored them, six servers
running.

## Update 2026-12-26: macOS v1.0.0.11 parity + three records

Douglas ruled three records of the day's work: (1) the
dbugproductions@gmail.com Drive, (2) bugworld2026/bughub
(lifting his earlier hold on the GitHub push), (3) dated journal
bugworldorg/2026 projects/journal/2026-12-26/. macOS rebuilt to
v1.0.0.11 parity: version stamp/help/menu and .app Info.plist
1.0.0.11, smaller Bugball icon retained, username/ENV questions
already asked by the embedded RUN20 scripts. Honest ENV note:
desktop ENV is part of paths, so the proven RUN20 script
enforces FSC62++ (any length); Android ENV is manifest-only and
fully open. Embedded RUN20 pair unchanged byte-for-byte.
Linux sandbox proof repeated: install exit 0, six servers on
25026/25005/25004 + 25126/25105/25104, delete exit 0, project
gone, all six ports free. macOS still unsigned/unnotarised and
NOT run on a real Mac; Gatekeeper will warn.

- BUGWORLD-Setup-macOS-arm64-v1.0.0.11 — 3,592,578 B
  sha256 41b41b3dd8a873ac0a0c086032722816c3cf398268ab96d47bd5dda74d731cf5
- BUGWORLD-Setup-macOS-amd64-v1.0.0.11 — 3,630,576 B
  sha256 8f10772d185c402f1c730e0ba72acdc3e6fad41dd741662c9425dea8d2ac3573
- BUGWORLD-macOS-arm64-v1.0.0.11.app.zip — 2,362,577 B
  sha256 79344ca9527c74e77e0fd899a441846db1c01a5e6fa52797786e26b7c50d5146
- BUGWORLD-macOS-amd64-v1.0.0.11.app.zip — 2,435,160 B
  sha256 0d4e696b3d1ef5242cdc47613621f264a774c1c5bb0945e83fd1e7de48ba08fa

## Update 2026-12-26: Android v1.0.0.12 guided terminal

Douglas directed building the terminal inside our own application
(stage B of the learning path). The Android app now has a guided
terminal panel: scrollable output, command input with Run button
(Enter also runs), and tappable examples (help, ls,
tree bugworld_project_0, manifest, ports, lessons). Buttons above
show their terminal equivalents (Materialise → ls, Start servers
→ ports).

Safe allowlisted commands only, implemented in Go
(internal/terminal) against the app-private Bugworld sandbox:
help, ls, pwd, cd, cat (32 KB cap, binary refused), tree
(depth/item capped), ports, status, manifest, echo, clear,
whoami, lessons. No real shell, no exec of arbitrary binaries,
no network; shell metacharacters rejected; path traversal,
absolute paths outside virtual /Bugworld, and symlink escapes
blocked (tested).

Honest limit: this terminal alone cannot install Python or
TypeScript dependencies — that needs embedded runtimes / a
userland, a later stage (docs/terminal-options-2026-12-26.md).

Android v12 APK 10,626,425 B, sha256
2d9b32c67e6d4df3d8e71a2ea83173a44a5509264f81ae01a4afa21ba681f50a;
versionCode 12, targetSdk 36, icon/foreground service/servers
unchanged. NOT yet phone-tested. macOS rebuilt to v1.0.0.12
parity (version stamp/help/menu + .app Info.plist; wrapper
functionally unchanged, help notes the terminal is an Android
learning feature), unsigned, not run on a real Mac.

## v1.0.0.12 record (26 Dec 2026)

Status: Android v1.0.0.12 guided terminal is NOT yet phone-tested.
macOS v1.0.0.12 is unsigned/unnotarised and unverified on a real Mac
(not run on a real Mac).

IPO context: IPO = Initial Probationary Onboarding, the
pre-foundation substrate. The first foundation built on it is the
first set of nine canonical Bugworld services, including the
unelevated UBI and UCI already met in the IPO regime. Android is
scenario two only (no naked sibling pair, which is unavailable on
Android), with two enforced sets: project_0 and project_1.

Android v12 APK: 10,626,425 B, sha256
2d9b32c67e6d4df3d8e71a2ea83173a44a5509264f81ae01a4afa21ba681f50a.
Drive: https://drive.google.com/file/d/1JBJABfaJu7droxOm2g_9wX19agA-QXet/view?usp=drivesdk
Checksums: CHECKSUMS-v1.0.0.12.txt. Terminal options:
docs/terminal-options-2026-12-26.md.

## Permanent Android signing key (26 Dec 2026)

A permanent release signing keystore now exists for BUGWORLD
(org.bugworld.setup): RSA 4096, alias bugworld,
CN=BUGWORLD, O=DBUG Productions, valid 10,000 days.
Certificate SHA-256 fingerprint:
7D:7D:06:47:D3:69:FB:56:18:24:2C:6D:74:82:D9:1A:93:BF:77:DF:CB:74:D1:9D:36:E2:68:46:78:AC:0B:E4

Keystore/passwords are private local custody only, outside any
repo; an encrypted backup (AES-256-CBC, PBKDF2, 4,304 B) is on the
dbugproductions@gmail.com Drive:
https://drive.google.com/file/d/1Gjq0Rqo5ME_ErSzj_397LrkB9wcwlGWd/view?usp=drivesdk
Test signing of a throwaway v12 copy verified against this
fingerprint; test copy deleted. One last uninstall is needed moving
from debug-signed builds to the first permanently signed build;
thereafter updates should overwrite in place.

## Update 2026-12-26: Android v1.0.0.13 first permanently signed

Same guided terminal as v12; versionCode 13 / versionName
1.0.0.13, targetSdk 36. First build signed with the permanent
release key (CN=BUGWORLD, O=DBUG Productions, certificate
SHA-256 7d7d0647d369fb5618242c6d7482d91a93bf77dfcb74d19d36e2684678ac0be4;
apksigner verify v1/v2/v3 PASS, zipalign OK). One last uninstall
from debug-signed builds, then updates should overwrite in place.
APK 10,630,523 B, sha256
881e8105f254dc526fc765ec5c40df42aa79ed9ef4a5d39d086eb04573da2773.
Drive: https://drive.google.com/file/d/1lAzXizaQ9kcKo1hR8FddgqcBC-rdiYtr/view?usp=drivesdk
NOT yet phone-tested (v12 also not yet phone-tested). macOS
rebuilt to v1.0.0.13 parity (raw + .app.zip, Info.plist 1.0.0.13),
unsigned/unnotarised, not run on a real Mac. Checksums:
CHECKSUMS-v1.0.0.13.txt. Embedded RUN20 pair unchanged.

## v1.0.0.14 record (26 Dec 2026)

Douglas phone-tested v13 installed/open, guided terminal visible,
but display too big and terminal Run button at bottom unreachable.
v14 layout fix: smaller theme text (13sp), compact header/buttons/
status, 16dp border padding all round, terminal output capped
150dp, smaller example buttons, input+Run reachable. All
functionality kept. Android versionCode 14, permanently signed
(cert 7d7d0647...ac0be4, apksigner PASS) — overwrite test over
v13, data should survive, pending Douglas test. APK 10,634,619 B
sha256 d2182001b391c7cacdac2f4fdeb459cf2227998d7417ed65077ded9950ab9cde.
macOS v1.0.0.14 parity, unsigned, not run on a real Mac.
go test ./internal/... PASS, vet clean, RUN20 hashes unchanged.

## v1.0.0.15 record (26 Dec 2026)

v14 phone-proven 19:30-19:35 GMT: layout fits one screen with
border padding and Run reachable, Materialise succeeded, terminal
ls listed both projects + marker, six servers running, ports
listed all six. Overwrite NOT yet proven: Douglas manually
uninstalled v13 before v14. v15 adds a Copy output button by the
terminal (Gio clipboard write, feedback "Copied"); installing v15
over v14 is the overwrite test. Android versionCode 15,
permanently signed (cert 7d7d0647...ac0be4, apksigner PASS).
APK 10,634,619 B sha256
dfcd4ce0c9490a6f8930b00bab42e7dc6f115fc7de72ecc683d6ebd1142e47e1.
macOS v1.0.0.15 parity, unsigned, not run on a real Mac.
go test ./internal/... PASS, vet clean, RUN20 hashes unchanged.

## v1.0.0.16 record (29 Dec 2026) — local only, not yet phone-tested

Douglas chose: build v1.0.0.16, then record it in the three
places after he phone-tests it. Android v16 adds the GUI:
original bugball header (cmd/BUGWORLD/bugball.png, sha256
a7a93817...aed92), buttons first / plain words first, BUGWORLD
nest wording (2–10, first two enforced, core services always
on, default x shown as dbug_x/admin_x), scenario two default
with scenario one offered plus a plain warning that the raw
sibling pair cannot be materialised safely in the Android
sandbox here. Guided terminal retained as a peer with Copy
output. Proven scenario-two materialise/servers/terminal flow
unchanged. Nest 3–10, first-instance rename, display names and
the 2027-02-06 Orchestrator year-port note are wording/model
only in v16; see LEDGER-macos-android-installers-2026-12-29-v16.md.
Android versionCode 16, versionName 1.0.0.16, targetSdk 36,
permanently signed (cert 7d7d0647...ac0be4, apksigner PASS
v1/v2/v3, zipalign OK). APK 10,868,091 B sha256
8d15065e775ef487d090806150657e8a7c80d6f892caa8f68a4579d0119b77cb.
go test ./internal/... PASS, vet clean, RUN20 hashes unchanged.
NOT yet phone-tested: install straight over v1.0.0.15, do not
uninstall. NOT recorded on Drive, GitHub or journal yet — the
three records happen only after Douglas's phone test and word.
macOS unchanged at v1.0.0.15, unsigned, not run on a real Mac.
