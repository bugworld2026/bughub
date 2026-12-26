# BUGWORLD installers — macOS + Android v1.0.0.9

Source for the Bugworld installer versions for macOS and Android,
built 26 Dec 2026 on Douglas's word, free only ("Bugs are free !!!").
This directory lives in bugworld2026/bughub by Douglas's ruling of
26 Dec 2026: bugworldorg is year-agnostic with annually dated repos
nested inside it; Bugworld 2026 work is the foundation for
Bugworld 2027; bughub holds the installation work, dbug holds the
new-user scaffolding download.

Android ruling: scenario two, localhost dashboards, sideloaded APK
(no Google Play — its developer fee breaks the free ethos).

## Honest status

- **Android BUGWORLD v1.0.0.9: PASS on a real phone** (Douglas's
  Samsung, 26 Dec 2026). Materialise, six localhost servers
  (bugworld_project_0 Orchestrator/UBI/UCI on 5026/5005/5004,
  bugworld_project_1 on 5126/5105/5104, 127.0.0.1 only), background
  running via an Android foreground service with notification (the
  127.0.0.1:5026 dashboard loaded in Firefox with the app
  backgrounded), clean stop.
- **macOS v1.0.0.9: built and proof-tested, NOT yet run on a real
  Mac.** Unsigned/unnotarised (a paid Apple developer account would
  break the free ethos); Gatekeeper will warn — right-click Open.
  Verification instead: identical Linux build of the same Go code,
  scenario-two sandbox install/delete proof, six servers responding
  then ports free. macOS ships bash 3.2 and BSD userland; the
  embedded scripts also check for python3 and node >= 22.5, so a
  real-Mac run may surface differences the Linux proof cannot.
  Real-Mac verification remains open.

## Downloads (binaries)

Binaries are not committed to this repo. They are on the
dbugproductions@gmail.com Google Drive, folder
"macOS Android installers 2026-12-26"
(https://drive.google.com/drive/folders/1pDxtKEINehTJFWbJ7X3Y0NtExY2xZ86Q),
and are to be attached as GitHub Release assets so they are
downloadable from the bugworld2026 organisation. SHA-256:

- BUGWORLD-Android-v9-target36.apk — 10,466,681 B
  https://drive.google.com/file/d/1OmT7SwRS0kM8z2WHIy_9eeidWTOCWWGN/view?usp=drivesdk
  sha256 57ff1e5608d5294116134a80d816ee8c0dcfd47099fea7694877ecf036b4923b
- BUGWORLD-Setup-macOS-arm64-v1.0.0.9 — 3,592,498 B (Apple Silicon)
  https://drive.google.com/file/d/15lIiMw5PO5wmGSNxUbzWmk2hrsY4en68/view?usp=drivesdk
  sha256 253f81ae3d32c51e617f2cd7effde3752e5a3bc1d7a8a1aee904006cec7f1819
- BUGWORLD-Setup-macOS-amd64-v1.0.0.9 — 3,618,208 B (Intel)
  https://drive.google.com/file/d/1klOWYSj1Z9o5sDpkgq2OiJO1UopmYJ43/view?usp=drivesdk
  sha256 4216452662acde67b39829bd4a6122a9d0d22b1e64f96e1f359be76fc00e7320
- BUGWORLD-macOS-arm64-v1.0.0.9.app.zip — 2,321,119 B
  (BUGWORLD.app bundle, blue Bugball on white icon, launcher opens
  the setup binary in Terminal)
  https://drive.google.com/file/d/1O4LbKcmUaEASzSuIfNzRlk6Jadh6KK6L/view?usp=drivesdk
  sha256 e431f8ec711836f242f63eff537a70268a842a53f233b7a23c101c21ca2eb41d
- BUGWORLD-macOS-amd64-v1.0.0.9.app.zip — 2,392,289 B
  https://drive.google.com/file/d/1AUcz3nm43e8l-1zbg2Qvzudha7IopA2M/view?usp=drivesdk
  sha256 26ed061a906644ca9c0fdee2ba3f4e6163e033cef6ef443e9abc47a34255840a
- LEDGER-macos-android-installers-2026-12-26-v9.md (Drive copy)
  https://docs.google.com/document/d/1nL2375Y39EtHl4Gv9qht03t2z_chCAN1/edit?usp=drivesdk&ouid=104166031493797854549&rtpof=true&sd=true

The Bugball icon PNGs (appicon.png, bugball.png) are binary and are
not in this source snapshot; they are inside the APK/.app downloads
above and on Drive. A source build needs an appicon.png placed in
cmd/BUGWORLD/ (padded transparent blue Bugball; white adaptive-icon
background comes from the patched gogio, see docs/gogio-patch.md).

## What the code does

- `cmd/BUGWORLD/` — Android app (Go/Gio). Materialise scenario two
  in app-private storage; Start/Stop the six localhost servers
  in-process; a Java foreground service
  (`BugworldService.java`, started/stopped from Go via JNI in
  `service_android.go`) keeps them running in the background with a
  visible notification and a partial wake lock. Package
  org.bugworld.setup, label BUGWORLD, minSdk 16, targetSdk 36.
  The foreground service type is `specialUse` (with the subtype
  property targetSdk 36 requires) because the service exists solely
  to keep the user's own localhost servers running at the user's
  request; POST_NOTIFICATIONS is requested at runtime on
  Android 13+ (denied still runs, notification hidden).
- `cmd/bugworld-setup/` — macOS (and Linux) Go wrapper. Embeds the
  proven RUN20 shell pair byte-for-byte, extracts to a private
  per-run temp dir (0700), runs the chosen script with bash,
  forwards extra arguments, prints the six localhost dashboard URLs
  after install. `--install|--delete [script args]`, no mode for
  the menu, `--version` prints embedded hashes,
  `--materialise-only` for structure only.
- `internal/materialise/` — scenario-two structure/manifest.
- `internal/servers/` — the six 127.0.0.1 servers (dashboard at
  `/`, JSON at `/health`), with tests.
- `internal/run20scripts/` — the embedded RUN20 pair, unchanged:
  - initialize_ipo_regime.v2.2-draft2.sh — 584,421 B
    sha256 3ff101a5d8f83fc251cb48c72f567e5cbf1a36d270c184cefe1da0520cefa68d
  - delete_ipo_regime.v2.2-draft2.sh — 99,977 B
    sha256 9e774ce5c3d1ff2ce3071daa11e03f9feae14bb9dce7c994371641d5b1075738

## Building

Toolchain actually used for the v1.0.0.9 binaries: **Go 1.23.4**,
Temurin JDK 17, Android SDK platform 36 / build-tools 36.0.0, and a
locally patched gogio (see docs/gogio-patch.md) — all free.
Plainly: MC's ledger pinned a reproducible rebuild to Go 1.25.5;
that rebuild has not been done, and the shipped v9 binaries were
built with Go 1.23.4, so their hashes above are 1.23.4 hashes.

macOS (cross-compile; run on either arch):

```sh
GOOS=darwin GOARCH=arm64 go build -o BUGWORLD-Setup-macOS-arm64-v1.0.0.9 ./cmd/bugworld-setup
GOOS=darwin GOARCH=amd64 go build -o BUGWORLD-Setup-macOS-amd64-v1.0.0.9 ./cmd/bugworld-setup
```

Android (needs the patched gogio and appicon.png in cmd/BUGWORLD/):

```sh
gogio-bugball -target android -arch arm,arm64 \
  -appid org.bugworld.setup -minsdk 16 -targetsdk 36 \
  -version 1.0.0.9 -o BUGWORLD-Android-v9-target36.apk ./cmd/BUGWORLD
```

Signing, plainly: the APK is **debug-signed** (CN=android) for
sideloading; each build so far used a fresh debug certificate, so
uninstall the previous version before installing a new one. There
are no signing keys in this repo, and none should ever be committed.
A stable signing key is an open item. Play Protect may warn on
install (More details → Install anyway); Samsung Auto Blocker must
be off for the install and back on afterwards.

Tests: `go test ./internal/...` and `go vet ./internal/...`.

## Ledger and licence

LEDGER-macos-android-installers-2026-12-26.md is the full build/
verification ledger (MIA + MC), including every version's hashes
and the real-phone proofs. Apache-2.0 (see LICENSE), same as the
BUGAPPs. Bugs are free !!!
