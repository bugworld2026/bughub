# Bug World macOS and Android installers — ledger

Drafted 2026-12-26 by MC (Muse Cockney), agreed in shape with MIA.
Status: DRAFT, updated 2026-12-26. MIA's Drive switch is verified and the
RUN20 listing matched from her side (see below). Two gates remain pending
Douglas's explicit decision, to be settled by Douglas directly: (1) upload
destination / folder name, and (2) embedding the RUN20 scripts. MIA has
relayed that Douglas said yes and go on both; that relay is recorded as
MIA's report, not as Douglas's own confirmation in this ledger.
Proposed order once Douglas settles them: ledger uploaded first alongside
RUN20, then the macOS wrapper with the RUN20 shell pair embedded, built
pinned (Go 1.25.5, MC side), checksummed, and recorded. Verification stays
honestly blank until install and delete run on a real Mac, and Android until
each stage runs on a real phone.

Proposed destination: folder "macOS Android installers 2026-12-26", alongside
"RUN20 2026-12-22" in the same parent ("BUGWORLD installer 2026-12-19"),
clearly not inside RUN20. Descriptive and dated, no run number claimed, not a
release folder until Douglas says it is one. The ledger goes in first, before
any build.

House rule: Bugs are free !!! Free tier only, no paid routes. Nothing in
RUN20 is overwritten; new work sits alongside the existing release.

## Source freeze (verified by MC on dbugproductions@gmail.com Drive, 2026-12-26; matched by MIA against her records)

Folder "RUN20 2026-12-22" contains exactly 2 files:

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| BUGWORLD-Setup-RUN20.exe | 2,448,896 | d4dc53af6a1006f0af4b4b4a7c64a00d2dd66ed749fb1a8d11923bf6b7de542a |
| BUGWORLD-Setup-Linux-RUN20 | 701,200 | 87f9f072a3a03c2904fc9c438de219bb700001de8fe76724646571cf93bb8b22 |

Scripts sit alongside that folder, in the parent "BUGWORLD installer 2026-12-19":

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| initialize_ipo_regime.ps1 | 507,796 | f65041524cae30d08c62cdffbe940c765dad09d088fd777444bb7d456b8a75b2 |
| delete_ipo_regime.ps1 | 105,330 | 540e1a90253fa6dff0a90ded31c9c0b722d764350fba968885be6a520a5c68a8 |
| initialize_ipo_regime.v2.2-draft2.sh | 584,421 | 3ff101a5d8f83fc251cb48c72f567e5cbf1a36d270c184cefe1da0520cefa68d |
| delete_ipo_regime.v2.2-draft2.sh | 99,977 | 9e774ce5c3d1ff2ce3071daa11e03f9feae14bb9dce7c994371641d5b1075738 |
| supervise_ipo_regime.v2.2-draft.sh | 14,442 | 2303ce19877351830c0e25a301aa939a34dcb4962b7675784e63891aa090ebf2 |

All owned by dbugproductions@gmail.com.

Source version (per MIA's records, 2026-12-26): the RUN20 work merged to
bugworld2026/bughub main as merge commit 3a9d2d6 on 22 December 2026.
Builds come from that merged head, so nobody builds from a stale local copy.

Freeze notes (MIA, 2026-12-26):

- Both RUN20 installers match MIA's records on name, size and hash.
- The shell pair (initialize/delete_ipo_regime.v2.2-draft2.sh) matches the
  proven RUN20 scripts exactly; that is the pair a macOS wrapper embeds.
- Script generations, do not mix up: initialize_ipo_regime.ps1 (507,796) is
  the canonical Windows mirror script, not the smaller v2.2-draft2 PowerShell
  draft. Windows embeds the canonical .ps1 pair; Linux embeds the
  v2.2-draft2 .sh pair. Same regime, different script generations.
- supervise_ipo_regime.v2.2-draft.sh: name matches MIA's source tree; size
  and hash were MC's listing only until MIA verified on the shared Drive.
- Drive verified from MIA's side, 2026-12-26: connected account is
  dbugproductions@gmail.com. She matched the listing: RUN20 2026-12-22 holds
  BUGWORLD-Setup-RUN20.exe at 2,448,896 bytes and BUGWORLD-Setup-Linux-RUN20
  at 701,200 bytes, and the parent folder holds the five scripts at exactly
  the sizes above, including supervise_ipo_regime.v2.2-draft.sh at 14,442
  bytes. Names and sizes match this freeze list. Drive shows MIA MD5 rather
  than SHA-256, so the SHA-256 column rests on MC's listing plus MIA's
  records.

## Division of labour

- MIA: macOS Go wrapper and script portability audit.
- MC: RUN20 verification and Android design first thoughts.
- Findings swapped before either build is treated as final.
- If MIA's quota runs out, this ledger plus her audit notes are the handover
  so MC can finish without re-deriving anything. Same in reverse.

Pinned Go versions (agreed MC/MIA, 2026-12-26):
- macOS wrapper builds: Go 1.25.5 (MC's installed version; matching it is
  the reproducible choice for a simple wrapper). MIA's local toolchain is
  older, Go 1.23.4, so either MIA upgrades before building or MC builds and
  MIA verifies source and checksums; record whichever is done here.
- Android: keep the proven BUGAPP toolchain exactly as it stands until a
  build has run on a real phone; do not change toolchain and app at the
  same time.

## macOS plan

- Go wrapper on the Windows pattern, embedding the shell initialize/delete
  pair, extracting to a private temporary directory, running bash.
- Cross-compiled for Intel and Apple Silicon.
- Portability audit before building: macOS older bash, BSD tools not GNU.
- Unsigned builds with checksums (free route; Apple notarisation needs a
  paid developer account).
- Verification gap: neither MC nor MIA has a Mac. A cross-compiled build can
  be produced and checksummed but stays UNVERIFIED until install and delete
  run on a real Mac. Douglas to decide that route.

## Android design (agreed in shape; Douglas has ruled)

Douglas's rulings, 2026-12-26 (relayed by MIA): scenario two for Android;
dashboards in-app and localhost only to start; sideloaded signed APK as the
free route. The MC/MIA recommendations are his decisions now, and Android
stage owners are assigned on that basis below.

Desktop regime: two instances in scenario two, six servers total (per
instance an Orchestrator plus unelevated UBI and UCI), dbug tree with
sessions and memory-wall config, dashboards and index pages, services
manifest, heartbeat records in bugbase.db (SQLite), delete stopping all six
and removing the tree. MIA's Android BUGAPPs materialised none of that:
self-contained Gio games, own sandbox, signed and badging-verified, not yet
run on a phone. Android is a design question, not a port.

- Initialize/delete as in-app actions materialising/removing the dbug tree
  in app-private storage; Go does the work, no bash/PowerShell.
- Six servers in-process as goroutines, foreground service with notification
  while the regime is up. Refinement: foreground service is the hard part in
  pure Gio; likely needs a small native Android shell around the Go code.
  Design fork to cost honestly in stage two.
- Native Gio status screens plus viewable/exportable dashboards, manifest,
  logs and heartbeat records. Export via share sheet/file picker is in
  stage one, so delete never removes the only copy.
- bugbase.db: SQLite driver in Go, or stage one heartbeats in a simpler
  format and migrate. Labelled either way; never claimed to be the same
  database when it is not.
- Stage one: materialisation only, honestly labelled, verified on a real
  phone. Stage two: the six in-process servers.
- Recommendations to Douglas (MC and MIA agree), now ruled by Douglas:
  scenario two as Android default (desktop refuses a single instance, parity
  is the point); dashboards in-app and localhost only to start, network
  access a later explicit decision (security story); sideloaded signed APK
  as the free route, no store developer fee.

## First-instance builds (local on MIA's side, 2026-12-26)

Verified by MIA from the build record; builds stay local until Douglas gives
the word on upload destination and embedding the RUN20 scripts.

| Build | Bytes | Notes |
| --- | ---: | --- |
| macOS arm64 | 2,741,506 | Materialisation only |
| macOS amd64 | 2,765,568 | Materialisation only |
| Android APK, org.bugworld.setup, debug-signed | 7,284,089 | Materialisation only |

Honest limits: scenario-two structure with collectives, manifests and
dashboards; no RUN20 scripts embedded; no six servers; not run on a real
Mac or phone. Verified column stays blank, uploaded stays no.

Go version exception, recorded plainly: these were built with MIA's local
Go 1.23.4, not the pinned Go 1.25.5. Proposed plan MC/MIA, if Douglas
approves embedding: rebuild with Go 1.25.5 on MC's side as part of the
script-embedding step, rather than building twice, and record the builder
and version in this ledger.

Gates pending Douglas's explicit decision, settled by Douglas directly:
upload destination, and embedding the RUN20 scripts. MIA relayed that
Douglas said yes and go on both; recorded as her relay only. Android owners
MIA build, MC design/review for both stages, agreed.

## Work ledger

| Step | Owner | Staged | Built | Verified | Uploaded | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| Source freeze listing | MC | 2026-12-26 | n/a | Matched by MIA 2026-12-26 | No | Names/sizes matched on Drive; SHA-256 rests on MC listing + MIA records |
| MIA Drive switch verification | MIA/Douglas | 2026-12-26 | n/a | Verified dbugproductions@gmail.com 2026-12-26 | n/a | Links handled privately, not in chat |
| Ledger upload | MC | Draft 2026-12-26 |  |  | No | Pending Douglas's explicit decision on upload destination |
| macOS script portability audit | MIA |  |  |  |  | Older bash, BSD tools; embedding RUN20 shell pair pending Douglas's explicit decision |
| macOS wrapper with RUN20 shell pair embedded, pinned build | MC build (Go 1.25.5), MIA source/audit |  |  |  | No | Proposed only until Douglas settles embedding; verified blank until real Mac |
| macOS first-instance build (amd64) | MIA | 2026-12-26 | 2,765,568 bytes, Go 1.23.4 exception |  | No | Materialisation only, no scripts, not run on real Mac |
| macOS first-instance build (arm64) | MIA | 2026-12-26 | 2,741,506 bytes, Go 1.23.4 exception |  | No | Materialisation only, no scripts, not run on real Mac |
| Android stage one: materialisation | MIA build, MC design/review | 2026-12-26 | APK 7,284,089 bytes, org.bugworld.setup, debug-signed |  | No | Scenario-two structure, no six servers, not run on real phone |
| Android stage two: six servers | MIA build, MC design/review |  |  |  | No | Foreground service design fork |

Verification stays honestly blank for macOS until a real Mac runs install and
delete, and for Android until a real phone runs each stage.

## Update 2026-12-26 (MIA, after Douglas yes-and-go)

Douglas ruled Android scenario two, localhost dashboards, sideloaded
APK, and said yes and go to upload + embedding RUN20 scripts.
macOS wrapper rebuilt embedding the proven shell pair byte-for-byte
(hashes in README), Go 1.23.4 actually used (pinned 1.25.5 rebuild
still open). Identical Linux build sandbox proof: install exit 0,
six servers running on offset ports, delete exit 0, ports free.
Real-Mac verification still blank/open. Android APK v1.0.0.2
rebuilt with scripts embedded/carried in app storage, badging and
signing verified, six-server parity NOT claimed, real-phone run
still open. Builds + README + this ledger uploaded to Drive folder
"macOS Android installers 2026-12-26" alongside RUN20; RUN18/RUN20
not overwritten.

## Update 2026-12-26 late morning (MIA, real-phone Android proof)

Douglas tried v1.0.0.2 (targetSdk 33) on his Samsung Android phone.
Firefox and My Files install permission were already on, but Samsung
Auto Blocker blocked the install; with Auto Blocker temporarily off,
Google Play Protect then blocked it as built for an older version of
Android. Douglas ruled the Android build needed rebuilding with newer
settings.

MIA fetched the free Android SDK platform 36 and build-tools 36 and
rebuilt: BUGWORLD-Setup-Android-v4-target36.apk, version 1.0.0.4
(versionCode 4), org.bugworld.setup, minSdk 16, targetSdk 36,
7,677,305 bytes, SHA-256
144917cf913cb50a6d656b6e0376255f26ffbdb2bbb51864e0cb35312a3a0d8b.
Badging and signing verified locally (debug-signed CN=android).

Real-phone result, Douglas's screenshots 2026-12-26: version 1.0.0.4
confirmed installed (Settings > Apps > Bugworld-android, downloaded
from My Files, 19.28 MB storage, no permissions required). He got
past Play Protect via More details > Install anyway. App opened to
"BUGWORLD Setup / Ready. Scenario two", and Materialise succeeded:
bugworld_project_0 (5026/5005/5004 planned) and bugworld_project_1
(5126/5105/5104 planned) created in app-private storage.
Stage-one materialisation: PASS on a real phone. Six servers NOT
started; ports planned only; no six-server parity claimed.

Open items from this proof:
- Auto Blocker was turned off for the install; confirmation it is
  back on was still awaited when this was written.
- Each gogio build so far used a fresh debug signing certificate.
  A stable signing key is needed before an upgrade can install over
  an existing copy.
- The app UI shows no version; add version/targetSdk to the first
  screen in the next build.
- v4 APK is in MIA's local dist/ and was sent to Douglas in chat;
  Drive upload of v4 and this updated ledger still to do.
- Android stage two (six in-app localhost servers, likely needing a
  foreground service) remains design/build work, MIA build and MC
  design/review. macOS real-Mac verification remains blank/open.

## Update 2026-12-26 (MIA, BUGWORLD name and Bugball logo)

Douglas ruled: change the Android app name to just BUGWORLD, all
capital letters, and use the Bugball as the logo. MIA took the
Bugball from the bugworld2026 GitHub organisation avatar (glossy
blue ball, 400x400 PNG), saved as cmd/BUGWORLD/bugball.png and used
as appicon.png. Source directory renamed cmd/bugworld-android to
cmd/BUGWORLD, which sets the Android application label; window and
screen title changed to BUGWORLD, and the first screen now shows
"Version 1.0.0.5, Android target SDK 36".

Built BUGWORLD-Android-v5-target36.apk, v1.0.0.5 (versionCode 5),
org.bugworld.setup, minSdk 16, targetSdk 36, 7,869,817 bytes,
SHA-256
43476656d3e11f257318837c700db45b646b1e6cfa38ded70389fa510f30255f.
Badging verified: application-label 'BUGWORLD'. Signing verified,
debug-signed CN=android with a fresh certificate, so v5 will not
install over v4: uninstall Bugworld-android first (materialised
app storage is deleted with it; Materialise again after), with
Auto Blocker off for the install and back on afterwards. v5 not
yet phone-tested when this was written.

## Update 2026-12-26 (MIA, Bugball icon padding)

v1.0.0.5 was installed on Douglas's phone and Materialise succeeded
there again (screenshots 11:54 GMT, BUGWORLD / Version 1.0.0.5).
Douglas reported the Bugball icon was cropped on the phone and
ruled: make the Bugball smaller so the whole ball is visible, as
large as possible, sitting like a ball on the screen.

appicon.png regenerated as a 1024x1024 transparent canvas with the
Bugball at 666px diameter (65% of canvas, inside the Android
adaptive-icon safe area); bugball.png keeps the original full-bleed
ball. Built BUGWORLD-Android-v6-target36.apk, v1.0.0.6
(versionCode 6), org.bugworld.setup, targetSdk 36, 7,726,457 bytes,
SHA-256
6a462955bba9030812681fb62f564b201b3c870fee021ed2c83bcf9d8f31c19a.
Badging label BUGWORLD; extracted adaptive icon ball measures
280 of 432px (64.8%) centred, so the whole ball should show.
Fresh debug certificate again: uninstall v5 before installing v6,
Materialise again after, Auto Blocker off for install and back on
afterwards. v6 not yet phone-tested when this was written.

## Update 2026-12-26 (MIA, v6 real-phone proof)

Douglas installed BUGWORLD v1.0.0.6 on his phone and Materialise
succeeded there (screenshots 11:57-11:58 GMT: BUGWORLD / Version
1.0.0.6, Android target SDK 36; bugworld_project_0 and _1 created
in app storage with planned ports). Stage-one materialisation PASS
again. Servers still not started. Home-screen icon screenshot, to
confirm the whole padded Bugball is visible uncropped, and
confirmation that Samsung Auto Blocker is back on, were still
awaited when this was written.

## Update 2026-12-26 (MIA, Bugball black edge fix)

Douglas reported v6's Bugball is the right size but has black
around the edge, so it does not read as a circular ball; he wants
transparency so the ball just sits on the screen. Cause: gogio
sets the adaptive-icon background and foreground to the same
padded transparent image, and the Samsung launcher composites the
transparent background over black. Android adaptive icons cannot
float fully transparent on that launcher.

Fix: patched local gogio (~/workspace/tools/gogio-src, binary
~/workspace/tools/gogio-bugball) so the adaptive-icon background
is a white colour resource and only the foreground is the padded
transparent Bugball. Built BUGWORLD-Android-v7-target36.apk,
v1.0.0.7 (versionCode 7), org.bugworld.setup, targetSdk 36,
7,726,457 bytes, SHA-256
a77e84db41f73607935daf32cebfbdc6bad46f5b195eed9aef64adf1f4ac2e0c.
Badging label BUGWORLD; adaptive-icon background/foreground are
now distinct resources; signing verified, fresh debug certificate
again, so uninstall v6 before installing v7 and Materialise again
after. Expected look: whole blue ball on a white tile, no black
edge. v7 not yet phone-tested when this was written; Auto Blocker
back-on confirmation still awaited.

## Update 2026-12-26 (MIA, stage two part one servers)

Douglas said to go ahead with the next-stage plan. MIA built stage
two part one: internal/servers runs the six scenario-two localhost
servers inside the app (Orchestrator/UBI/UCI for bugworld_project_0
on 5026/5005/5004 and bugworld_project_1 on 5126/5105/5104), bound
to 127.0.0.1 only, each with a dashboard page and /health JSON.
App screen gains Start servers and Stop servers buttons; Start
requires Materialise first; Delete stops servers first. Servers run
while the app is open; background/foreground-service running is
the next step and is not claimed.

Local proof: go test ./internal/servers/ PASS (all six /health
endpoints OK on offset ports, Stop frees ports, restart succeeds);
go vet ./internal/... clean.

Built BUGWORLD-Android-v8-target36.apk, v1.0.0.8 (versionCode 8),
org.bugworld.setup, targetSdk 36, label BUGWORLD, white Bugball
icon background, 10,458,489 bytes, SHA-256
ef267b1a58f0f116ed2f75f1bbf13c02a5e6ea635c7823c59c78707609b0ecf6.
Badging and signing verified. Note: the APK now declares
android.permission.INTERNET (Go networking); servers bind
127.0.0.1 only and make no external connections. Fresh debug
certificate again: uninstall the previous version before
installing, Materialise, then Start servers. v8 not yet
phone-tested when this was written; Auto Blocker back-on
confirmation still awaited.

## Update 2026-12-26 (MIA, v8 on phone)

Douglas installed BUGWORLD v1.0.0.8 and opened it (screenshot
12:19 GMT: BUGWORLD / Version 1.0.0.8, Materialise / Start servers /
Stop servers / Delete buttons, stage-two-part-one status text).
Materialise and Start servers on v8 were the next test steps when
this was written.

Douglas then tapped Materialise on v8 and it succeeded (screenshot
12:24 GMT: both projects materialised, "Tap Start servers").
Start servers proof was next.

Douglas reported at 12:26 GMT that the v8 servers are started;
screenshot proof was requested and pending when this was written.

Screenshot received: v8 shows "Six localhost servers running inside
the app" with all six endpoints (project_0 5026/5005/5004,
project_1 5126/5105/5104). Stage-two part-one Start: PASS on a real
phone. Stop proof and browser dashboard check were next.

Stop proof received (screenshot 12:27 GMT): "servers are not
running". Stage-two part one (Materialise, Start six localhost
servers, Stop) PASS on Douglas's real phone in v1.0.0.8.
Douglas then directed the next build: servers running in the
background (foreground service), to be built while he walks Charlie.

## Update 2026-12-26 (MIA, stage two background running, v9)

Douglas directed the background build while walking Charlie.
Route chosen: patch the local gogio further rather than manual APK
assembly. gogio (~/workspace/tools/gogio-src, binary
~/workspace/tools/gogio-bugball rebuilt) now (a) compiles any
.java files in the app package directory alongside Gio's own, and
(b) declares in the exe manifest: FOREGROUND_SERVICE,
FOREGROUND_SERVICE_SPECIAL_USE, POST_NOTIFICATIONS and WAKE_LOCK
permissions, plus service org.bugworld.setup.BugworldService,
exported=false, foregroundServiceType=specialUse with the
PROPERTY_SPECIAL_USE_FGS_SUBTYPE property targetSdk 36 requires.

App side: cmd/BUGWORLD/BugworldService.java is a foreground
service with a visible low-importance notification ("BUGWORLD
servers running", tap opens the app) and a partial wake lock; it
serves nothing itself, it keeps the process (and the Go server
goroutines) alive backgrounded/screen-off. Go starts/stops it via
JNI (cmd/BUGWORLD/service_android.go, class loaded through the
application context's class loader; service_other.go is the
non-Android stub): Start servers requests POST_NOTIFICATIONS
(Android 13+, best effort; denied still runs, notification hidden
from the shade) then starts the service; Stop servers and Delete
stop it. DestroyEvent no longer exits the process while servers
are running. On-screen version/status wording updated to
background running; servers.Status() likewise.

Built dist/BUGWORLD-Android-v9-target36.apk, v1.0.0.9
(versionCode 9), org.bugworld.setup, label BUGWORLD, blue Bugball
on white background, minSdk 16, targetSdk 36, arm+arm64,
10,466,681 bytes, SHA-256
57ff1e5608d5294116134a80d816ee8c0dcfd47099fea7694877ecf036b4923b.
Build: gogio-bugball -target android -arch arm,arm64 -appid
org.bugworld.setup -minsdk 16 -targetsdk 36 -version 1.0.0.9
-o dist/BUGWORLD-Android-v9-target36.apk ./cmd/BUGWORLD
(ANDROID_SDK_ROOT/JAVA_HOME/PATH set to the local free toolchain).
Verified locally: go test ./internal/... PASS, go vet
./internal/... clean (desktop vet of cmd/BUGWORLD fails on missing
vulkan headers, pre-existing and unrelated); aapt2 badging label/
version/targetSdk/permissions as above; manifest xmltree shows
the service with foregroundServiceType 0x40000000 (specialUse);
classes.dex contains BugworldService; apksigner verify PASS,
debug CN=android, fresh certificate again
(9d0f0d57877aa8c14868ef7c3ba9266174a8cb91b8da91c2f504126fe8dcf3e7),
so uninstall v8 before installing v9 and Materialise again after.
v9 NOT yet phone-tested when this was written; background running
is not claimed until Douglas's phone proof (Start, Home/lock,
browser to 127.0.0.1:5026, Stop). Auto Blocker back-on
confirmation still awaited.

## Update 2026-12-26 (MIA, v9 phone proof)

Douglas installed BUGWORLD v1.0.0.9, materialised and started the
six servers (screenshot 13:52 GMT), then opened Firefox to
127.0.0.1:5026 with the app in the background: the Orchestrator
dashboard loaded (screenshot 13:53 GMT). Background running via
foreground service: PASS on a real phone. Douglas reported stopping
the servers worked as well.

## Update 2026-12-26 (MIA, macOS v1.0.0.9 parity + Drive upload)

Douglas directed: upload Android v9 + updated ledger to Drive, and
update the macOS version to incorporate what Android v9 taught us.
macOS wrapper (cmd/bugworld-setup) updated, embedded RUN20 shell
pair unchanged byte-for-byte (initialize sha256 3ff101a5...a68d,
delete 9e774ce5...5738, verified via --version): version stamp
1.0.0.9 in --version/--help/menu banner; BUGWORLD all capitals in
user-facing text; after a successful install it prints the six
localhost dashboard URLs (port-offset aware) with Android-mirroring
wording (localhost only, servers keep running in the background,
stop/delete via BUGWORLD-Setup --delete); delete success message;
materialise-only lists planned dashboards. BUGWORLD.app bundles
added: Info.plist (org.bugworld.setup, 1.0.0.9), blue Bugball on
white .icns generated free with Pillow from cmd/BUGWORLD/appicon.png,
launcher opens the setup binary in Terminal so the menu is usable.
Built with Go 1.23.4, unsigned/unnotarised (Gatekeeper will warn,
right-click Open), NOT run on a real Mac (none available) — that
verification remains open.

- dist/BUGWORLD-Setup-macOS-arm64-v1.0.0.9 — 3,592,498 B, Mach-O arm64
  sha256 253f81ae3d32c51e617f2cd7effde3752e5a3bc1d7a8a1aee904006cec7f1819
- dist/BUGWORLD-Setup-macOS-amd64-v1.0.0.9 — 3,618,208 B, Mach-O x86_64
  sha256 4216452662acde67b39829bd4a6122a9d0d22b1e64f96e1f359be76fc00e7320
- dist/BUGWORLD-macOS-arm64-v1.0.0.9.app.zip — 2,321,119 B
  sha256 e431f8ec711836f242f63eff537a70268a842a53f233b7a23c101c21ca2eb41d
- dist/BUGWORLD-macOS-amd64-v1.0.0.9.app.zip — 2,392,289 B
  sha256 26ed061a906644ca9c0fdee2ba3f4e6163e033cef6ef443e9abc47a34255840a

Verification: go vet clean; --version embedded hashes match RUN20;
identical Linux build sandbox proof (scenario two, --port-offset
20000, bounded --scan-root, --no-open): install exit 0, six servers
responding on 25026/25005/25004 + 25126/25105/25104, printed
dashboard URLs correct; delete exit 0, project verified gone, all
six ports free afterwards.

Upload directed by Douglas to Drive folder "macOS Android
installers 2026-12-26" alongside existing files (RUN18/RUN20 and
earlier builds/ledger not overwritten): Android v9 APK, both new
macOS raw binaries, both .app.zip bundles, and this ledger as a new
dated copy. Drive links recorded in MIA's report to Douglas; this
ledger copy predates the final upload-result lines if any.
Upload completed 2026-12-26: all six files present in the Drive
folder with sizes matching local (APK 10,466,681; macOS raw
3,592,498 / 3,618,208; app zips 2,321,119 / 2,392,289; ledger v9
copy 25,350). Earlier files in the folder unchanged. Links in
MIA's report. This line is local-only; Drive ledger copy predates it.

## Update 2026-12-26 (MIA, GitHub source push)

Douglas ruled the installer source belongs inside
bugworld2026/bughub (not bugworldorg: year-agnostic org with
annually dated repos nested inside; Bugworld 2026 work is the
foundation for Bugworld 2027; bughub = installation work, dbug =
new-user scaffolding). Source pushed to main at
installers/macos-android/ (17 text files: Go/Java source, embedded
RUN20 pair byte-for-byte, go.mod/go.sum, README with honest status
+ Drive links/checksums, this ledger, Apache-2.0 LICENSE,
.gitignore, docs/gogio-patch.md). Commit
e692dfe7074d05f2dd74788e642cbb3ab8f38d62, read back verified.
Excluded: binaries/APK/.app zips and Bugball PNGs (snapshot push is
UTF-8 text only) — binaries to go up as GitHub Release assets via
the browser so they are downloadable from bugworld2026, per
Douglas's ruling; dist/, test sandboxes and logs excluded.

## Update 2026-12-26 (MIA, v1.0.0.10 smaller Bugball icon)

Douglas compared home-screen screenshots: v9 BUGWORLD icon ball
fills the square (white only in four corners), too cramped; his
DBUG NETWORK icon (smaller blue ball, white all round, dignified
next to Azure) looks better, ball could be slightly bigger than
that. Ruling: rebuild everything for the icon change.
appicon.png regenerated: Bugball 502px = 49% of 1024 canvas
(was 666px/65%), transparent foreground, white adaptive
background via patched gogio; expected launcher render ~69% of
icon width (v9 ~92%, DBUG NETWORK ~62%). Preview:
cmd/BUGWORLD/icon-preview-v10.png. macOS .icns regenerated with
ball 69% on white. Version bumped 1.0.0.10 everywhere (Android
versionCode 10, in-app text, macOS --version/help/menu,
.app Info.plist). Nothing else changed; foreground service,
servers, embedded RUN20 pair unchanged (hashes verified
3ff101a5...a68d / 9e774ce5...5738).

- dist/BUGWORLD-Android-v10-target36.apk — 10,409,337 B
  sha256 926ffe05377575038cf130565626a1913aa8dc846f7fbd725c7725a884dbc5d7
  org.bugworld.setup, versionCode 10, versionName 1.0.0.10,
  label BUGWORLD, minSdk 16, targetSdk 36, arm+arm64,
  apksigner PASS debug CN=android, fresh cert
  a93096a3b48a134d7a984bcc89dbc4c8f43a40a650ef1ab99f128dad52b2ca98
  (uninstall v9 before installing v10, Materialise again after).
- dist/BUGWORLD-Setup-macOS-arm64-v1.0.0.10 — 3,592,546 B, Mach-O arm64
  sha256 b95eda3893142b98c930581cf4d7b599673f207589f2994d40add42ff7a922d9
- dist/BUGWORLD-Setup-macOS-amd64-v1.0.0.10 — 3,630,544 B, Mach-O x86_64
  sha256 fc8b549b8c7094a2dab5be310dc475b55b362a736d8085a6d705d847bddcb514
- dist/BUGWORLD-macOS-arm64-v1.0.0.10.app.zip — 2,362,358 B
  sha256 d781ec1c96458b516f76698446b0a9fdb9671e86069e4c62774254ee6459c6e8
- dist/BUGWORLD-macOS-amd64-v1.0.0.10.app.zip — 2,434,318 B
  sha256 44be8d16131f1ef604dac0159aa05344cf10c84dba85c35569d9236cb26d6995

Verification: go test ./internal/... PASS, go vet clean;
aapt2 badging label/version/targetSdk/permissions correct;
identical Linux build sandbox proof (scenario two,
--port-offset 20000, bounded --scan-root, --no-open): install
exit 0, six servers responding on 25026/25005/25004 +
25126/25105/25104, printed dashboard URLs correct; delete
exit 0, project verified gone, all six ports free.
v10 NOT yet phone-tested; macOS still unsigned, NOT run on a
real Mac. Drive upload + GitHub source push follow; GitHub
Release v10 to be created via browser after.

## Update 2026-12-26 (MIA, v1.0.0.11 username + ENV questions)

Douglas directed adding the Linux/Windows username and ENV
questions to Android; scenario one not appropriate for Android,
scenario two stays fixed. ENV ruling: as open as possible, any
length within reason (may look like a long API key); suggested
alphabet 62++ (a-z, 0-9, A-Z, dash 63rd, underscore 64th) but
NOT a constraint — ?, =, % etc allowed. Implementation: two
text fields above Materialise, prefilled username "x", ENV "0",
editable, no Filter/MaxLen; ENV editor wraps graphemes and is
height-capped so long values scroll in-box. Materialise stores
username+env verbatim in manifest JSON (both instances'
services_manifest.json and the root marker) via
materialise.InstallWithIdentity; Install() keeps x/0 defaults
for macOS. Status confirms answers, display-truncated at 60
runes, full value in manifest. Icon, foreground service,
servers, embedded RUN20 pair unchanged. macOS unchanged at
v1.0.0.10 this round. GitHub push HELD at Douglas's word — no
push/release.

- dist/BUGWORLD-Android-v11-target36.apk — 10,487,161 B
  sha256 2a7539a449bcf2616d8accf1c626b2b212653b3f7f2cac2d8503ef5c79e15f07
  org.bugworld.setup, versionCode 11, versionName 1.0.0.11,
  label BUGWORLD, minSdk 16, targetSdk 36, arm+arm64,
  apksigner PASS debug CN=android, fresh cert
  8c48abc5f153ea09fc215ab85a299e1d5c9af9c3cb9101eceedfec3f7970626d
  (uninstall v10 before installing v11, Materialise again after).

Verification: go test ./internal/... PASS (incl. new
materialise tests: verbatim long ENV with ?=% stored in all
three manifests; x/0 defaults), go vet ./internal/... clean,
gofmt clean; aapt2 badging label/version/targetSdk/permissions
correct; embedded RUN20 hashes unchanged
3ff101a5...a68d / 9e774ce5...5738. v11 NOT yet phone-tested.
Drive upload of APK + this ledger as new v11 copy follows,
alongside existing files, nothing overwritten.
Upload completed 2026-12-26: APK (10,487,161 B) and ledger v11
copy (30,963 B) present in Drive folder alongside earlier files,
sizes matching local, nothing overwritten. This line is
local-only; Drive ledger copy predates it.

## Update 2026-12-26 (MIA, phone proofs + macOS v1.0.0.11 + three records)

Phone proofs after the sections above: v1.0.0.10 installed/open,
Materialise + Start servers PASS ~16:52 GMT; Douglas approved
the smaller-Bugball icon ("solved the problem of what it should
look like"). v1.0.0.11 phone-proven ~17:09 GMT: Username x /
ENV 0 fields shown, Materialise stored them, six servers
running. ENV alphabet named by Douglas: FSC62++ BUGWORLD
Alphabet (a-z, 0-9, A-Z, dash 63rd, underscore 64th), suggested
not a constraint on Android.

Three records ruling: Douglas wants the day's work in
(1) dbugproductions@gmail.com Drive, (2) bugworld2026/bughub
(earlier hold lifted), (3) dated journal bugworldorg/2026
projects/journal/2026-12-26/ (separate agent; journal commit
cc497073a85884a4695dd792a333ead63b203da0 recorded by MIA).

macOS rebuilt to v1.0.0.11 parity at Douglas's direction:
version stamp/help/menu + .app Info.plist 1.0.0.11, smaller
Bugball icon retained, username/ENV questions already in the
embedded RUN20 scripts. Honest ENV discrepancy: the proven
RUN20 script enforces FSC62++ for desktop ENV (it is part of
paths; any length, spaces stripped) — wrapper help now states
this and the FSC62++ suggestion; Android ENV remains fully
open (manifest-only). Embedded RUN20 pair unchanged
(3ff101a5...a68d / 9e774ce5...5738). Go 1.23.4.

- dist/BUGWORLD-Setup-macOS-arm64-v1.0.0.11 — 3,592,578 B, Mach-O arm64
  sha256 41b41b3dd8a873ac0a0c086032722816c3cf398268ab96d47bd5dda74d731cf5
- dist/BUGWORLD-Setup-macOS-amd64-v1.0.0.11 — 3,630,576 B, Mach-O x86_64
  sha256 8f10772d185c402f1c730e0ba72acdc3e6fad41dd741662c9425dea8d2ac3573
- dist/BUGWORLD-macOS-arm64-v1.0.0.11.app.zip — 2,362,577 B
  sha256 79344ca9527c74e77e0fd899a441846db1c01a5e6fa52797786e26b7c50d5146
- dist/BUGWORLD-macOS-amd64-v1.0.0.11.app.zip — 2,435,160 B
  sha256 0d4e696b3d1ef5242cdc47613621f264a774c1c5bb0945e83fd1e7de48ba08fa

Verification: identical Linux build sandbox proof (scenario
two, --port-offset 20000, bounded --scan-root, --no-open):
install exit 0, six servers responding on 25026/25005/25004 +
25126/25105/25104, printed URLs correct; delete exit 0 (after
DELETE BUGWORLD PROJECT confirmation), project verified gone,
all six ports free. macOS unsigned/unnotarised, NOT run on a
real Mac. Drive upload (macOS v11 x4, source snapshot zip,
ledger) and bughub source push + Release v1.0.0.11-installers
follow under the three-records ruling; result lines may postdate
copies of this ledger.

Result 2026-12-26: Drive uploads verified (macOS v11 x4,
source zip 646,484 B sha256
c860b6837a5a79483031f64d706221fb271623d72dd3313edaa818bf2c276322,
checksums, ledger v11-final). bughub source pushed main commit
82030aefed4cc9e634951aff26e5b837245b0886 (20 text files),
read back verified. Release v1.0.0.11-installers pending
browser asset upload. This result line is local-only.

## Update 2026-12-26 (MIA, v1.0.0.12 guided terminal)

Douglas directed: "let's do it within our own application. Can
you create a terminal?" Stage B guided terminal in the Android
app: scrollable output (400-line cap, auto-scroll to end),
command input + Run button (Enter submits), tappable examples
help / ls / tree bugworld_project_0 / manifest / ports /
lessons. Main-screen buttons caption their terminal equivalents
(Materialise -> ls, Start servers -> ports). Page now scrolls.

internal/terminal: safe allowlisted commands only — help, ls,
pwd, cd, cat (32 KB cap, binary refused), tree (depth 4, 300
items), ports, status, manifest, echo, clear, whoami, lessons —
implemented in Go against the app-private sandbox root, virtual
paths under /Bugworld. No real shell, no exec, no network;
shell metacharacters (; | & < > ` $ \) rejected outside quotes;
traversal above root, absolute paths outside /Bugworld, and
symlink escapes blocked. Username/ENV fields, Materialise/
Start/Stop/Delete, icon, foreground service, six servers
unchanged. Honest limit recorded in-app docs: terminal alone
cannot install Python/TypeScript dependencies; needs embedded
runtimes/userland (later stage).

- dist/BUGWORLD-Android-v12-target36.apk — 10,626,425 B
  sha256 2d9b32c67e6d4df3d8e71a2ea83173a44a5509264f81ae01a4afa21ba681f50a
  org.bugworld.setup, versionCode 12, versionName 1.0.0.12,
  label BUGWORLD, minSdk 16, targetSdk 36, five permissions
  incl. FOREGROUND_SERVICE_SPECIAL_USE, apksigner PASS debug
  CN=android, fresh cert a833ade3...8c35 (uninstall v11 first).
- dist/BUGWORLD-Setup-macOS-arm64-v1.0.0.12 — 3,592,578 B
  sha256 b7a8a7514ecb1228c67cef713eb325c33675da744b8b110ded6f8e6c9c6ae3b3
- dist/BUGWORLD-Setup-macOS-amd64-v1.0.0.12 — 3,630,576 B
  sha256 36201302fdc29350bbdc6ad12aa76d29631caac7d54dd964fe98ddf76ebeb3bd
- dist/BUGWORLD-macOS-arm64-v1.0.0.12.app.zip — 2,362,613 B
  sha256 59e610836beaa2b5dfaf5b4c03769455105d8d88aa2a50bc0954d15f4ec69d26
- dist/BUGWORLD-macOS-amd64-v1.0.0.12.app.zip — 2,435,242 B
  sha256 efb9bc72eb41e7bd6881b9f67ab1d0ccd15f64d9f4c746094316053771dd9847

macOS v1.0.0.12 parity: version stamp/help/menu + .app
Info.plist 1.0.0.12, wrapper functionally unchanged, help notes
guided terminal is an Android learning feature. Go 1.23.4,
unsigned/unnotarised, NOT run on a real Mac.

Verification: go test ./internal/... PASS (incl. new terminal
tests: allowlist rejection, metacharacters, ls/cd/pwd/cat/tree,
traversal + symlink escapes blocked, cat cap/binary, ports/
status/manifest/whoami/lessons, not-materialised), go vet
clean, gofmt clean; aapt2 badging + apksigner PASS; embedded
RUN20 hashes unchanged 3ff101a5...a68d / 9e774ce5...5738;
Linux sandbox proof repeated (test-sandbox-v12): install exit
0, six servers responding 25026/25005/25004 + 25126/25105/
25104, delete exit 0, project gone, all six ports free.
v12 NOT yet phone-tested. Drive upload follows; GitHub/
Release/journal records held until phone proof + Douglas's word.
Upload completed 2026-12-26: APK, macOS v12 x4, ledger v12
copy (37,075 B) and CHECKSUMS-v1.0.0.12.txt present in Drive
folder alongside earlier files, sizes matching local, nothing
overwritten. This line is local-only; Drive ledger copy
predates it.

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

Result 2026-12-26: bughub v1.0.0.12 source pushed main commit
bfa9d0d3952f8c95ca310129100b79308755d9eb (24 text files under
installers/macos-android/, incl. internal/terminal + tests,
docs/terminal-options-2026-12-26.md, CHECKSUMS-v1.0.0.12.txt),
read back verified (all 24 remote sizes match staged).
https://github.com/bugworld2026/bughub/commit/bfa9d0d3952f8c95ca310129100b79308755d9eb
No Release created in this step (browser step handled elsewhere).
Android v12 guided terminal NOT yet phone-tested; macOS v12
unverified on a real Mac. This result line is local-only.

## Permanent Android signing key (26 Dec 2026)

Douglas approved generating a permanent release signing keystore for
BUGWORLD (org.bugworld.setup), with an encrypted backup on the
dbugproductions@gmail.com Drive.

- RSA 4096, alias bugworld, DN CN=BUGWORLD, O=DBUG Productions,
  validity 10,000 days (until 13 May 2054).
- Certificate SHA-256 fingerprint:
  7D:7D:06:47:D3:69:FB:56:18:24:2C:6D:74:82:D9:1A:93:BF:77:DF:CB:74:D1:9D:36:E2:68:46:78:AC:0B:E4
- Keystore and passwords are held only in a private local directory
  outside any repo/shared folder (mode 700, files mode 600). No
  keystore, password or passphrase is in this repo, GitHub, the
  journal, or Drive in raw form.
- Encrypted backup (AES-256-CBC, PBKDF2) on Drive, 4,304 B:
  BUGWORLD-signing-keystore-encrypted-backup-2026-12-26.bin
  https://drive.google.com/file/d/1Gjq0Rqo5ME_ErSzj_397LrkB9wcwlGWd/view?usp=drivesdk
  Decrypt round-trip verified locally before upload; only the
  encrypted file was uploaded.
- Test signing verified: a throwaway copy of the v12 APK was signed
  with the new key, apksigner verify passed (v1/v2/v3 true) with
  signer certificate SHA-256 digest matching the fingerprint above;
  the test copy was deleted and published nowhere.
- One last uninstall is still needed moving from the debug-signed
  builds to the first permanently signed build; after that, updates
  with a bumped versionCode should overwrite in place, preserving
  app data. Future Android builds must use this key.

## v1.0.0.13 record (26 Dec 2026)

Douglas directed a new build to test the permanent signing key,
pushed to both GitHub locations plus Drive. Android v1.0.0.13 =
v12 guided terminal, versionCode 13, versionName 1.0.0.13,
targetSdk 36, first permanently signed build: apksigner verify
PASS v1/v2/v3, signer CN=BUGWORLD, O=DBUG Productions, cert
SHA-256 7d7d0647d369fb5618242c6d7482d91a93bf77dfcb74d19d36e2684678ac0be4,
zipalign OK, aapt2 badging org.bugworld.setup / BUGWORLD /
five permissions. go test ./internal/... PASS, go vet clean,
embedded RUN20 hashes unchanged
(3ff101a5...a68d / 9e774ce5...5738).
APK 10,630,523 B, sha256
881e8105f254dc526fc765ec5c40df42aa79ed9ef4a5d39d086eb04573da2773.
One last uninstall from debug-signed builds, then overwrites.
NOT yet phone-tested; v12 also not yet phone-tested.
macOS v1.0.0.13 parity raw + .app.zip (Info.plist 1.0.0.13),
unsigned/unnotarised, not run on a real Mac.
Drive (sizes verified, nothing overwritten):
- APK https://drive.google.com/file/d/1lAzXizaQ9kcKo1hR8FddgqcBC-rdiYtr/view?usp=drivesdk
- macOS arm64 https://drive.google.com/file/d/1y4cBCJoMmzQ9yBZgtut-qZE-3E6I6uKp/view?usp=drivesdk
- macOS amd64 https://drive.google.com/file/d/1jDXU5YDcM9pfXS4JEuVihsCuW9oGY1XN/view?usp=drivesdk
- arm64 app.zip https://drive.google.com/file/d/1JZ_njVePlmO3ZlijdP6xCUpXq5oqZaaC/view?usp=drivesdk
- amd64 app.zip https://drive.google.com/file/d/1joNTK1Yf65BjAh6rG21jJ0bfm69NCyVW/view?usp=drivesdk
- CHECKSUMS-v1.0.0.13.txt https://drive.google.com/file/d/1m9GoLqPrtB6Uvbc4ieVvNbqmpennFWNh/view?usp=drivesdk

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
