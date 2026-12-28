# BUGWORLD-Setup RUN22.4 — wrapper and prebuilt binaries

Single-file setup executables for Bug World IPO regime **v2.5-draft5**,
the RUN22.4 step (Love's journal-first ruling): prebuilt `handler`,
`orchestrator` and `bugworld-generator` binaries alongside their
source, so a new client need not have the Go toolchain, Python or
Node installed first (journal-first: `bugbase.db` is created at the
combined Python+Node toolchain handover, not at Grade 0;
source-first inspectable, rebuildable later at the guided
toolchain stage).

Bugs are free !!!

## The four downloads

| File | For |
| --- | --- |
| `dist/BUGWORLD-Setup-RUN22.4-windows-amd64.exe` | Windows (Intel/AMD 64-bit) |
| `dist/BUGWORLD-Setup-RUN22.4-linux-amd64` | Linux (Intel/AMD 64-bit) |
| `dist/BUGWORLD-Setup-RUN22.4-macos-arm64` | macOS on Apple silicon (M1/M2/M3/M4…) |
| `dist/BUGWORLD-Setup-RUN22.4-macos-amd64` | macOS on Intel |

There are **two macOS binaries, not one universal binary**, on
purpose: the build machine is a Linux VM with no `lipo` to merge
architectures, and the Mac architectures in the family (Nigel's and
Tim's) are not yet known. Shipping both, clearly named, means each
Mac gets a native binary that embeds matching-architecture prebuilts;
on a Mac, Apple menu → About This Mac says which chip it has
("Apple M…" → `macos-arm64`, "Intel" → `macos-amd64`). If a universal
binary is ever wanted, it can be made on a real Mac with `lipo`
from these two — nothing else changes.

## What each binary embeds

Only its own platform's files (selected by Go build constraints in
`embed_<os>_<arch>.go`), byte-for-byte:

- the initialize/delete script pair for that platform
  (`.ps1` on Windows, `.sh` on Linux, `.macos.…sh` on macOS);
- the prebuilt `handler`, `orchestrator` and `bugworld-generator`
  for that OS/architecture (`.exe` on Windows), also published loose
  in `../prebuilt/<os>-<arch>/`;
- their Go sources, `handler.go`, `orchestrator.go` and
  `bugworld-generator.go` — embedded and
  extractable too, so the prebuilts are never a black box: read the
  source, rebuild it with `go build handler.go` once the toolchain
  stage arrives, and compare. (The scripts also materialise the
  sources; the wrapper copies are the same bytes, hash-checked.)

Embedding only the own-platform set keeps each download roughly the
size of one script pair plus three small Go binaries, instead of all
four platforms' worth.

Expected SHA-256 values for all eight embedded files (8/8) are generated
into `hashes_<os>_<arch>.go` by `build.sh` at build time — never
hand-edited. If the `revised/` scripts or `src/` sources change,
re-run the build; until then `verify` honestly reports `MISMATCH`
rather than trusting stale bytes.

## Using it

```text
BUGWORLD-Setup-RUN22.4-<platform>              menu (1 initialize, 2 delete, 3 verify, 4 extract, q quit)
BUGWORLD-Setup-RUN22.4-<platform> initialize [script arguments]
BUGWORLD-Setup-RUN22.4-<platform> delete     [script arguments]
BUGWORLD-Setup-RUN22.4-<platform> verify     list every embedded file: bytes, sha256, OK/MISMATCH
BUGWORLD-Setup-RUN22.4-<platform> extract [folder]   write scripts, prebuilts and sources out
BUGWORLD-Setup-RUN22.4-<platform> help
```

Run path (`initialize`/`delete`, menu 1/2): the wrapper first
hash-verifies **every** embedded file and refuses to run on any
mismatch, extracts scripts + prebuilts + sources to a temp folder
(prebuilts made executable on Unix), sets

```text
BUGWORLD_PREBUILT_HANDLER            path to the extracted handler
BUGWORLD_PREBUILT_HANDLER_SHA256     its SHA-256
BUGWORLD_PREBUILT_ORCHESTRATOR       path to the extracted orchestrator
BUGWORLD_PREBUILT_ORCHESTRATOR_SHA256  its SHA-256
BUGWORLD_PREBUILT_GENERATOR          path to the extracted bugworld-generator
BUGWORLD_PREBUILT_GENERATOR_SHA256   its SHA-256
BUGWORLD_GENERATOR_SOURCE            path to the extracted bugworld-generator.go
```

(replacing any inherited values, so they always describe the bytes
just verified), then runs the script —
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File …` on
Windows, `bash …` on Linux/macOS — forwarding script arguments,
stdin/stdout/stderr and the exit code, and removes the temp folder
afterwards. A binary running on the wrong OS/architecture refuses
gracefully and points at `extract`.

`extract` writes all eight files (8/8) byte-identical (prebuilts executable)
so anyone can inspect exactly what would run before running it.

## Unsigned binaries: SmartScreen and Gatekeeper

These builds are **unsigned** (no paid code-signing certificate —
bugs are free). The operating systems will say so, once:

- **Windows SmartScreen:** "Windows protected your PC" → **More
  info** → **Run anyway**. Only do this for a file whose SHA-256
  matches the published `dist/SHA256SUMS`.
- **macOS Gatekeeper:** right-click (or Control-click) the file →
  **Open** → **Open** again in the dialog. If macOS still refuses
  ("cannot be opened because the developer cannot be verified"),
  check the SHA-256 against `dist/SHA256SUMS` first, and only then,
  if it matches, clear the quarantine flag in Terminal:
  `xattr -d com.apple.quarantine ./BUGWORLD-Setup-RUN22.4-macos-arm64`
  (adjust the filename). You may also need `chmod +x` on the
  downloaded file before it will run.
- **Linux:** `chmod +x BUGWORLD-Setup-RUN22.4-linux-amd64`, then run it.

Checking the hash before first run is the trust step that signing
would otherwise provide: `sha256sum BUGWORLD-Setup-RUN22.4-*` (Linux),
`shasum -a 256 BUGWORLD-Setup-RUN22.4-*` (macOS), or
`Get-FileHash .\BUGWORLD-Setup-RUN22.4-windows-amd64.exe` (PowerShell),
compared against `dist/SHA256SUMS` from the same release.

## Rebuilding (including the final embedding)

Once the `../revised/` scripts are frozen, the final embedding is
exactly one command, from `~/workspace/bugworld-ipo-regime-run22-4`:

```bash
bash wrapper/build.sh
```

It cross-compiles the twelve prebuilts (handler, orchestrator and
bugworld-generator x four platforms) into `../prebuilt/<os>-<arch>/`
(with sources beside them), stages `wrapper/assets/` from
`../revised`, `../src` and the fresh prebuilts, regenerates
`hashes_*.go`, vets, builds the four wrappers into `wrapper/dist/`,
and rewrites both `SHA256SUMS` files. Go toolchain:
`~/workspace/tools/go/bin/go` (override with `GO=/path/to/go`).
Standard library only; nothing is fetched from the network.
Builds use `-trimpath -buildvcs=false -ldflags "-s -w"` and
`CGO_ENABLED=0`, so the same inputs and toolchain reproduce the
same binaries.

## Layout

```text
wrapper/
  main.go                  menu / verify / extract / run (all platforms)
  embed_<os>_<arch>.go     this platform's embedded files (build-tagged by filename)
  hashes_<os>_<arch>.go    generated SHA-256 manifest — do not edit
  build.sh                 the one-command rebuild above
  assets/                  staged by build.sh (scripts/, prebuilt/, src/)
  dist/                    the four BUGWORLD-Setup-RUN22.4-* binaries + SHA256SUMS
../prebuilt/<os>-<arch>/   handler[.exe], orchestrator[.exe], bugworld-generator[.exe],
                           handler.go, orchestrator.go, bugworld-generator.go
../prebuilt/SHA256SUMS
```
