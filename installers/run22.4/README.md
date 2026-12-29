# BUGWORLD Setup RUN22.4 (IPO regime v2.5-draft5) — 2026-12-28

Bugs are free !!!

New-user setup for Windows, Linux and macOS (Apple silicon + Intel)
with **no Python, Node, Go, git or curl needed first**: verified
prebuilt `handler`, `orchestrator` and `bugworld-generator` beside
their inspectable Go sources. Journal-first: generation is recorded
in `.bughub/runtime/bugworld-journal.json`; `bugbase.db` is created
at the combined Python+Node toolchain handover, not required at
Grade 0. Purge hardening: timestamped per-port lines, heartbeat,
120s default deadline, plain `STOPPED:` diagnostics.

## Downloads (GitHub Release assets, not committed to git history)

| File | Bytes | SHA-256 |
|---|---:|---|
| BUGWORLD-Setup-RUN22.4-windows-amd64.exe | 22,658,048 | e5ffac82e61b124cca0b46eb6717b8c1afb407b9350c6b5033d5ec4144dfc318 |
| BUGWORLD-Setup-RUN22.4-linux-amd64 | 22,020,280 | 93df147276e06b31c4f2755d37d6fd39877164f70145f8670f7e39b164b2d336 |
| BUGWORLD-Setup-RUN22.4-macos-arm64 | 21,114,546 | a96dc9d20178a5596ec04c949643d058154ff4ee05139d3ce45e300df6d5362c |
| BUGWORLD-Setup-RUN22.4-macos-amd64 | 22,302,192 | 4ebdf7a94cb1561c4fb6fccb5e8383f919828c6a282aa2709c7c38d1569e9cf4 |

Unsigned (free tier only): Windows SmartScreen / macOS Gatekeeper
will warn. Check the SHA-256 above, then run `verify` (8/8 embedded
items) before `initialize`.

Android is unchanged in this release: BUGWORLD v1.0.0.15 remains the
current APK (see earlier releases). No new APK is included here.

## Honest test status, 2026-12-28

- **Windows: PASSED on BUGBASE-PC1** — hash matched, verify 8/8,
  purge about 1s, both instances DONE Grade 0.2, six-port health ok,
  delete removed the project and freed all six ports. PC1 has
  Go/Node/Python installed, so this is not a literal bare machine.
- **Linux: PASSED** — 160/160 checks, including a bare-machine
  simulation with Go/Node/npm/Python/git/curl hidden from PATH:
  initialize Grade 0.2, six-port health ok, no bugbase.db at
  Grade 0, delete clean, ports freed.
- **macOS arm64 + amd64: cross-compiled and static-checked only.**
  Not yet run on a real Mac. Unsigned/unnotarised; Gatekeeper will
  warn. Real-Mac verification is still open.

## Source in this folder

- `scripts/` — initialize/delete pairs: Windows `.ps1`, Linux `.sh`,
  macOS `.macos.…sh` (v2.5-draft5)
- `src/` — `handler.go`, `orchestrator.go`, `bugworld-generator.go`
- `wrapper/` — single-file setup wrapper source and embedded-file
  hash manifests
- `test/` — Linux test suite; `evidence/results.json` — its results

Candidate `canonical_services` names remain candidates pending
Love/Dbug rulings. Bugs are free !!!

## Cleanup note (2026-12-29)

At Love's ruling, Love's full name no longer appears as an example in
terminal log output or script comments (example is now `x`), and the
default name is **x** rather than the OS username, so
`dbug_display_name` is `dbug_x` and `admin_display_name` is `admin_x`.
The underscore ensures these cannot be confused with the name of a
node: in BUGWORLD terminology a node name never includes an
underscore. This is the only behaviour change; cleaned binaries
differ from the 2026-12-28 Windows-tested build and are published as
a new cleaned release, with the original release left in place.
