# Giving a new Bugworld Android user a terminal — options research

26 December 2026. Research only; no builds. Free sources only.
Context: BUGWORLD Android v1.0.0.11, Go/Gio, scenario two, app-private
storage, six localhost servers, sideloaded APK (~10.5 MB), targetSdk 36,
Apache-2.0 source, "Bugs are free !!!", no Google Play.

MC's staged outline under assessment: Stage A buttons showing the command
each stands for → Stage B guided in-app terminal, allowlisted commands,
sandbox → Stage C real code gently (Starlark suggested). Douglas asked:
Termux or some other method, and what is the most ambitious feasible
version?

## The one technical fact that shapes everything

Since Android 10 (API 29), an app targeting SDK ≥29 **cannot `exec()` files
from its own writable data directory** (W^X / SELinux `execute_no_trans`
removed for `untrusted_app`). It may only execute binary code embedded in
the APK (native library directory, `lib*.so` names) or system binaries.
Consequences:

- Anything downloaded or written at runtime (a rootfs, a compiled program,
  a script with a shebang) cannot be executed directly. Workarounds exist
  (ship executables as `lib*.so` in the APK; invoke `/system/bin/linker64`
  on an ELF; PRoot's loader in nativeLibraryDir) but each is a deliberate
  engineering project, and each looks more suspicious to Play Protect.
- **Interpreters embedded in the Go binary sidestep this entirely.** A
  shell/language interpreter running in-process executes no files; it is
  just our own signed code. This is why the in-app route is not merely
  nicer for learning — it is the route Android's security model intends.
- Termux (F-Droid/GitHub builds) keeps an old targetSdk precisely so its
  downloaded packages stay executable; that is why it left Google Play.
  A newer experimental Play build exists using linker64 tricks, with
  missing features. We must not lower our targetSdk: v1.0.0.2 at
  targetSdk 33 was already blocked on Douglas's phone as "built for an
  older version of Android"; targetSdk 36 is what installs cleanly.

## Option 1 — Termux as a separate companion app (RUN_COMMAND bridge)

How: user installs Termux (F-Droid or GitHub build, ~109 MiB APK,
GPL-3.0-only) alongside BUGWORLD. BUGWORLD declares
`com.termux.permission.RUN_COMMAND`, user grants it in Settings →
Additional permissions, user edits `~/.termux/termux.properties` to set
`allow-external-apps=true`, then BUGWORLD can send RUN_COMMAND intents
(executable, arguments, working directory, background or terminal session,
result bundle back via PendingIntent, Termux ≥0.109).

- Feasibility in Go/Gio: moderate. Needs Java-side intent code (we already
  patch gogio and ship a Java service, so the mechanism exists), plus a
  PendingIntent result receiver. No terminal UI of our own; output either
  returns as text or opens Termux's own terminal.
- Size: 0 to our APK; ~109 MiB + packages on the user's phone.
- Licence: none for us (separate app, no code copied). Termux is GPL-3.0.
- Safety/sandbox: weakest of all options. RUN_COMMAND runs with Termux's
  full privileges and storage access; `allow-external-apps=true` widens
  what any permitted app can do. The command runs outside our app-private
  Bugworld tree, so it cannot even see `bugworld_project_0/1` without
  shared-storage gymnastics — the very files the lessons are about.
- Play Protect / targetSdk: Termux from F-Droid/GitHub is itself a
  sideload; the Play build is deprecated/experimental and (per current
  reports) lacks or limits the RUN_COMMAND API, so users must be steered
  to the right source, and app + plugins must all share one signing
  source. Two sideloads, one manual properties-file edit, one obscure
  permission grant: high friction for a new user, exactly the person
  Stage A/B is for.
- Learning value: highest ceiling (real bash, apt/pkg, Python, vim, ssh)
  but unguided; it is a cliff, not a staircase. Excellent as an optional
  "graduate" door, poor as the first terminal.

Verdict: offer later as an optional bridge for advanced users; do not make
it the learning path.

## Option 2 — Embed Termux's terminal-emulator / terminal-view libraries

How: vendor the Java terminal emulator + view, drive it from our app,
feeding it a PTY or an in-process shell.

- Feasibility: poor fit. It is Java/Android-view code; Gio renders its own
  canvas, so embedding means hybrid UI plumbing through our patched gogio
  (possible — we already inject Java — but a large surface: input method,
  selection, resize, extra keys). Its `TerminalSession` assumes a local
  shell process via native code, which collides with W^X above.
- Licence: **disputed in sources** — the termux-app repo is GPL-3.0-only
  overall; the terminal libraries derive from Apache-2.0 "Terminal
  Emulator for Android", and some downstream projects treat the two
  modules as Apache-2.0 while others treat them as GPL-3.0 and relicense
  their whole app. Must be verified file-by-file before any use; if GPL,
  combining with our Apache-2.0 app forces a licensing decision Douglas
  has not made.
- Size: small (~hundreds of KB + JNI .so per ABI).
- Learning value: a real VT100 screen, but we do not need VT100 fidelity
  for guided lessons; we need readable text, history, and big touch
  targets.

Verdict: not recommended. If a true terminal screen is ever wanted, write
or adopt a Go/Gio VT emulator (e.g. gritty, a Go+Gio reference
implementation) rather than importing Java views.

## Option 3 — In-app Go shell: mvdan/sh interpreter + our own coreutils

How: embed `mvdan.cc/sh/v3` (pure Go, BSD-3-Clause) — a bash/POSIX shell
parser and interpreter. We control the exec handler: only allowlisted
commands exist, implemented by us in Go against the app-private Bugworld
tree (`ls`, `cd`, `cat`, `pwd`, `echo`, `mkdir`, `cp`, `mv`, `rm` with
guards, `curl`-to-localhost-only, `bugworld` commands…). Filesystem
access confined to the materialised tree; no network except
127.0.0.1 dashboards; step/time limits; reset button.

- Feasibility: high. Pure Go, no cgo, compiles into the Gio APK. Caveat:
  current mvdan/sh requires a newer Go (1.24+/1.26 in latest) than our
  pinned 1.23.4 — either upgrade the toolchain or pin an older mvdan/sh.
  Subshells are goroutines (no real PIDs) — irrelevant for lessons.
  Explicitly "not an actual sandbox": safety comes from our allowlist
  exec handler never shelling out, which we control completely.
- Size: roughly +1–2 MB (estimate; verify at build).
- Licence: BSD-3-Clause, compatible with Apache-2.0 distribution.
- Safety: strongest. Nothing executes outside our process; every command
  is ours; destructive verbs can require confirmation and refuse paths
  outside the tree. Play Protect: no new permissions, no downloaded code,
  targetSdk unchanged.
- Learning value: real shell syntax — pipes, redirection, variables,
  globs, loops, scripts — transferable to desktop Bugworld and Linux.
  Buttons (Stage A) can literally type these commands into this terminal.

Verdict: the core of Stage B. Recommended.

## Option 4 — In-app language interpreters: Starlark-Go, goja

Starlark (`go.starlark.net`, BSD-3-Clause): Python-dialect, designed for
embedding, deterministic, no I/O unless host provides it,
`SetMaxExecutionSteps` + `Cancel` bound runaway code (memory not
boundable — cap input size). Host functions expose Bugworld safely:
`servers()`, `manifest()`, `read(path)` confined to tree, `health(port)`
localhost-only. Size roughly +1 MB (estimate). Learning value: gentle
first real code, transfers to Python later; cannot do everything Python
does (by design — that is the safety).

goja (MIT, pure Go): ECMAScript 5.1 + much of ES6. Bigger surface, more
surprises, needs host event loop for timers; current versions want newer
Go. Learning value: JavaScript is what BUGAPPs/web dashboards speak, so
as a *second* language it connects phone to browser. Size roughly
+2–3 MB (estimate).

Verdict: Starlark for Stage C as MC proposed; goja as an optional Stage D
"the language of the dashboards". Both pure Go, both licence-clean.

## Option 5 — BusyBox / ToyBox binary in the APK

Ship a static multi-call binary as `libbusybox.so`/`libtoybox.so` in
nativeLibraryDir and exec it (the one exec Android allows), with a PTY.

- BusyBox: GPL-2.0-only, ash shell + broad applets, ~1–2 MB per ABI.
  Distributing it obliges GPL source offer for that binary; combining
  questions if linked (as a separate exec'd process it is aggregation,
  but this needs care and a ruling).
- ToyBox: 0BSD, ~0.5–1 MB, already Android's own toolset (`/system/bin`
  toybox exists on the phone, though its shell `sh` availability and
  applet set vary by OEM; executing system binaries is allowed).
- Feasibility: moderate-high technically (PTY handling in Go on Android,
  per-ABI binaries inflate APK or need splits), but the shell then runs
  as a real process with our app's privileges: it can read everything
  the app can, network included, unless we wrap every invocation.
  Allowlisting is much harder than in-process; a real `rm -rf` is real.
- Learning value: authentic Unix, but the safety story for beginners is
  worse than Option 3 and the licence story worse than Option 3/4.

Verdict: ToyBox-via-system-binaries could power an "advanced, unguided"
mode later; BusyBox not worth the GPL complication. Neither first.

## Option 6 — PRoot + Linux rootfs (Alpine/Debian) inside the app

PRoot (GPL-2.0-or-later) fakes chroot/bind-mounts via ptrace, no root.
With loader-in-nativeLibraryDir tricks it can run at modern targetSdk.
Rootfs downloaded on demand (Alpine ~3–10 MB compressed, usable system
100 MB–1 GB+; Debian far larger) or bundled (APK balloons).

- Feasibility: lowest. ptrace + seccomp quirks, phantom-process killer
  (Android 12+ kills >32 child processes / heavy CPU), per-ABI rootfs,
  update/security burden of a whole distro, GPL components, downloaded
  executable code = Play Protect and trust problems, huge support surface.
- Learning value: a real Linux — but that is Termux's job, done better,
  and Option 1 already offers it without us maintaining a distro.

Verdict: no. Most ambitious ≠ most maintained-by-us.

## Option 7 — Embedded Python (Chaquopy etc.)

Chaquopy is now free/open source (MIT; formerly paid — check version),
Gradle-plugin based, CPython .so per ABI, roughly +15–30 MB (estimate),
API 24+. Our build is gogio, not Gradle/Android Studio, so integration
means reworking the build pipeline around it. Python in-process has full
app privileges; sandboxing CPython is notoriously incomplete. Starlark
gives 80% of the teaching value at ~5% of the size and risk.

Verdict: no for now; revisit only if "real Python on the phone" becomes
a ruled goal in itself.

## Recommended staged roadmap (most ambitious feasible end-state)

- **Stage A — Buttons that confess.** Every existing button gains a
  caption showing its command (`materialise`, `servers start`, …) and
  tapping appends that line to a visible log styled as a terminal.
  No new dependencies. Teaches: actions have names.
- **Stage B — Guided terminal (mvdan/sh).** In-app terminal pane in Gio
  (scrollback, history, extra-keys row for `|`, `>`, `-`, `/`, tab
  completion), allowlisted Go-implemented commands confined to the
  Bugworld tree, localhost-only `curl`, lessons 1–5 as MC sketched
  (materialise → list tree → read manifest/ports → heartbeats → edit a
  tiny script), reset/export via share sheet. Safety rails on `rm`.
- **Stage C — Real code gently (Starlark).** `bugworld.star` scripts with
  host functions for servers/manifest/health; step limits; scripts saved
  in the tree, editable in-app, exportable. First programs that *do*
  something to their own Bugworld.
- **Stage D — The dashboard language (goja, optional).** JavaScript REPL
  with the same host functions; bridges to BUGAPPs and web dashboards.
- **Stage E — Graduate doors (optional, clearly labelled).** (i) Termux
  bridge via RUN_COMMAND for those who install F-Droid Termux, with
  honest friction/safety notes; (ii) unguided ToyBox/system-shell mode
  behind an "I know what rm does" gate. Neither required for lessons.
- Explicitly not on the roadmap: PRoot distro, embedded CPython,
  lowering targetSdk, Play Store distribution.

End-state: a new user goes button → command → shell script → Starlark
program → (optionally) JavaScript and real Termux, all inside or beside
one free sideloaded APK that stays ~13–15 MB, Apache/BSD/MIT-clean,
targetSdk 36, no downloaded code, nothing executing outside our process
until the user deliberately opens the graduate door.

## Open questions for Douglas / MC

1. Toolchain: upgrade Go beyond 1.23.4 (mvdan/sh, goja current versions
   need newer) or pin older library versions?
2. Licence ruling if any GPL component is ever wanted (BusyBox/PRoot/
   Termux libraries) alongside Apache-2.0 — default recommendation: none.
3. Lesson authorship: who writes lessons 1–5, and are they data files in
   the tree (user-editable) or built in?
4. Export/share-sheet work (already open) becomes prerequisite for
   scripts leaving the phone.

## Sources (free, accessed 26 Dec 2026)

- Termux RUN_COMMAND wiki: https://github.com/termux/termux-app/wiki/RUN_COMMAND-Intent/06f1de1b262d7612497e76463d8cc34ba7f49832
- Termux vulnerability/permission model: https://termux.dev/general/2022/02/15/termux-apps-vulnerability-disclosures.html
- Android W^X exec restrictions: https://developer.android.com/privacy-and-security/security-best-practices
- App-data exec restrictions detail: https://github.com/agnostic-apollo/Android-Docs/blob/master/site/pages/en/projects/docs/apps/processes/app-data-file-execute-restrictions.md
- mvdan/sh: https://github.com/mvdan/sh
- Starlark-Go: https://github.com/google/starlark-go
- goja: https://github.com/dop251/goja
- Chaquopy: https://github.com/chaquo/chaquopy
- ToyBox/BusyBox licences: https://en.wikipedia.org/wiki/Toybox , https://en.wikipedia.org/wiki/Busybox
- Gio terminal reference (gritty): https://pkg.go.dev/github.com/viktomas/gritty
- PRoot-distro: https://awesome.ecosyste.ms/projects/github.com%2Ftermux%2Fproot-distro

Sizes marked "estimate" are engineering estimates, not measured builds.
Licence notes are summaries, not legal advice; verify file-level headers
before adopting any component.
