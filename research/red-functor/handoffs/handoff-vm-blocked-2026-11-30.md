<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# Handoff — What could not run on this VM

**Date:** 2026-11-30
**This VM:** Linux, 1.5 shared CPUs, 6 GiB RAM, overlayfs. Host-only
work and missing-toolchain work listed here did NOT run here.
**Baseline:** Reimann-Operator main `7d07672` (read back 2026-11-30
~15:58 PST).
**Companion:** `handoff-open-work-2026-11-30.md` (everything still
open in Reimann-Operator).

## 1. Stage 1 Mojo tarball build — needs BBQBADDIE (user's host)

- **What:** `sovereign/vm/build_mojo_tarball.sh` — clones
  `modular/modular` tag `max/v26.7.0`, Bazel-builds it, stages ONLY
  the native `mojo` binary + compiled stdlib `.mojopkg` + runtime
  `.so` libs into `mojo-1.2.0-linux-x86_64.tar.zst` + `.sha256`,
  proves zero `.py` files and zero Python-runtime linkage with `ldd`
  before exporting to the host share (`EXPORT_DIR`, required).
- **Why it could not run here:** The build VM work happens on
  BBQBADDIE (the user's host OS). This VM cannot reach it. The
  script has **never run**.
- **Where the script lives:** On the sudo-beam remote main
  (`fd33e993`, `sovereign/vm/build_mojo_tarball.sh`). It is NOT in
  the local sudo-beam tree (`~/workspace/sovereign-beam-mojo/`, local
  HEAD `99be21c`, diverged, no remote configured; local `vm/` holds
  only `bootstrap.sh`).
- **To run it:** On BBQBADDIE, in the disposable `mojo-builder`
  snapshot VM, with `EXPORT_DIR` set to the host share. Then Snapshot
  2 (`sovereign-runtime`, frozen clean VM) runs the rewritten
  `bootstrap.sh`, which verifies `sha256sum -c`, unpacks to
  `/usr/local/lib/mojo`, copies the real ELF to `/usr/local/bin/mojo`,
  writes `/etc/profile.d/mojo.sh`, and fail-closed asserts
  `! command -v python3/python, pip3, conda, pixi, bazel` + `ldd`
  with no Python linkage. NOTE: a stock Ubuntu base ships a Python
  interpreter, so the base snapshot must be built without it, or
  `bootstrap.sh` fails by design.
- **Standing rule:** HARD NO on PyPI/venv for Mojo. No `pip install`,
  no venv, no PyPI downloads anywhere in the stack — CI or
  `bootstrap.sh`. There is no published Python-free Mojo 1.2.0
  package (verified 2026-11-25); building the open-source compiler
  from `github.com/modular/modular` is the only clean route.

## 2. sudo-beam VirtualBox guest wiring — needs the guest

- **What:** Wiring the Real Sudo Platform runtime mode for ApiClient.
- **Why it could not run here:** Blocked until Ahmad places
  `sudoplatformconfig.json` plus a TEST registration key in the
  VirtualBox guest at `~/.config/sovereign-beam-mojo/` (0600, never
  in chat). ApiClient still makes no network call and no credentials
  were added.
- **To run it:** Place the two files in the guest, then wire
  ApiClient in the guest. The local sudo-beam tree is diverged (see
  §1); reconcile it on Ahmad's call first.

## 3. ngn/k execution (SF-020) — no binary on this host

- **What:** Execute `k/money.k`, `k/ledger.k`, `k/holographic.k`
  (KCL money/ledger code) on ngn/k.
- **Why it could not run here:** No ngn/k binary exists on this host
  (`/workspace/bin/k` and `/workspace/k-src/ngn-k/k` both absent).
  The KCL files are specifications only; the same statements are
  executed in Coq/Haskell/Z3, but the KCL code itself has never run.
  The exactness bound in `money.k` (host int64, qnorm quotients exact
  integers < 2^53) is an assumed bound, not a measured one.
- **To run it:** Obtain or build an ngn/k binary, then run the three
  files and record the actual outputs. Do not claim KCL execution
  until the binary runs.

## 4. OpenSSL 3.5+ PQ twin (L500) — host OpenSSL too old

- **What:** `experimental/l500-lab/c/pq-twin/` — ML-DSA-65 +
  SLH-DSA-SHA2-192s dual-signature harness, 48 Boolean cases, replay
  rejection; `make check` reproduces `receipt.txt`; `admission.smt2`
  checks (expected UNSAT ×3).
- **Why it could not run here:** This host's OpenSSL is 3.0.13; the
  algorithms require 3.5+. The harness compiles but key generation
  fails here (`FAIL line 56: ml && sl`). The `receipt.txt` records a
  successful run on OpenSSL 3.5.5 (supplied, not reproduced here).
  The `admission.smt2` checks were not run (no SMT solver on this
  host).
- **To run it:** On a host with OpenSSL 3.5+ (ML-DSA-65 /
  SLH-DSA-SHA2-192s), run `c/pq-twin/make check` to reproduce
  `receipt.txt`; run `admission.smt2` with an SMT solver (expected
  UNSAT ×3).

- **Update 2026-11-30 (later host, branch `l500-pq-twin-ossl35`):** This item is no longer blocked. The later host has OpenSSL 3.5.9; the harness built with
  `gcc -std=c11 -O2 -Wall -Wextra -Werror -I/usr/include pq_twin.c -o pq_twin -L/usr/lib/x86_64-linux-gnu -lssl -lcrypto`
  (pkg-config was not installed; flags taken from openssl.pc 3.5.9), build exit 0.
  `./pq_twin` exit 0, output identical to `receipt.txt` (including 48 Boolean cases, negative/tamper/replay checks).
  `admission.smt2` was run: z3 5.3.3 and cvc5 1.3.1 (`--incremental`) both UNSAT ×3, exit 0.
  See `experimental/l500-lab/c/pq-twin/transcript-ossl-3.5.9-2026-11-30.txt`.
  Historical note above (original VM OpenSSL 3.0.13, no SMT solver) remains accurate for that host.
  This does **not** close the L500 Lean crypto premise. L502 was not touched.

## 5. Full lake build / full verify.sh — runs here, but do NOT re-run

- **What:** A full `lake build` (~25–30 min isolated, 1.5 CPUs) and
  a full `./verify.sh` (all stages incl. Isabelle2026).
- **Why it is listed here:** It CAN run on this VM, but per the
  standing trust rule it must NOT be re-run to second-guess work
  already verified on main. A commit's recorded fresh-clone
  verification (exit 0, axiom audit) stands. Re-run ONLY for work
  with NO recorded verification, or when the bytes on main changed
  since the last recorded run.
- **Setup note:** Isabelle2026 lives at
  `~/workspace/.tools/isabelle/Isabelle2026/bin/isabelle` (survives
  VM replacement) but is NOT on PATH — `verify.sh` stage 5 needs it
  on PATH to run. `import Mathlib` standalone hangs 26+ min — never
  use it for checks; use `lake env lean` on the specific file.
- **VM-replacement note:** `apt` installs do NOT survive VM
  replacement (php, z3, swipl were wiped once and reinstalled via
  apt: php 8.3.6, z3 4.8.12, swipl 9.0.4). Re-install after a
  replacement before running anything that needs them. `/tmp` is
  RAM-backed and wiped; durable material lives in
  `~/workspace/.scratch/` or `~/workspace/.cache/`.

## 6. What DID run on this VM (so it is not re-done)

For contrast — these were executed here with real runs, receipts, and
green results. Do not re-run them to second-guess the recorded
verification.

- Lean core + Mathlib single-file checks (`lake env lean`, direct
  `lean`): exit 0, 0 sorry, on the files listed in the commit
  receipts. ParrFolioAlgebra.lean: 4.2 s, exit 0.
- `coqc` 8.18.0: APD64_DebtResolution.v, ParrFolioAlgebra.v (11
  lemmas, `Qed`), SF Coq files — exit 0.
- `gcc -std=c11`: canary.c + quiet-NaN carrier, 256-case LEB128
  roundtrip, 0 fails; NaN carrier roundtrip incl. payload
  `001111001`, 0 fails.
- `php` 8.3.6 CLI: canary.php encode/verify; independent openssl
  HMAC matches the marker exactly; 200 random keys/payloads, 0 fails.
- POSIX `sh` (dash): micro_soc.sh demo self-test OK (13 events, 2
  accepted, 11 rejected, 10 alerts).
- CBQN, SWI-Prolog 9.0.4, Z3 4.8.12, Janet, Racket, GHC, Nim: the
  runs recorded in the receipts and the debt map.
- `git` (Git Data API pushes): all commits on remote main through
  `7d07672`, each read back and SHA-verified.

## 7. Environment notes for the next machine

- Toolchains: Lean via elan at `~/.elan/bin` (NO default toolchain —
  set `ELAN_TOOLCHAIN=leanprover/lean4:v4.34.0-rc1` or run inside a
  dir with that `lean-toolchain`). Reimann checked track:
  leanprover/lean4:v4.34.0-rc1, Mathlib v4.34.0-rc1.
- Overlayfs quirks: `cp -al` of `.lake` prints ownership warnings
  but hardlinks ARE created (use `;` or `|| true`); `cp -al` into an
  EXISTING destination nests (`.lake/.lake/`) — `rm -rf` destination
  first; a failing guard in an `&&` chain short-circuits; first
  `lake env lean` after clone + `cp -al` may exit 1 with empty log —
  rerun before concluding failure; piping `lean` through `head`
  masks its exit code — redirect to a log and check `$?` directly.
- Never run two heavy Lean compiles concurrently (1.5 shared CPUs).
- The worktree `~/workspace/.cache/wt-parrfolio` is at `7d07672`
  (current remote main, clean). The main checkout
  `~/workspace/Reimann-Operator/` is on a STALE branch
  (`adr-008-acceptance`, local main diverged) — always verify against
  remote main. Pushes go via the Git Data API driver
  `~/workspace/.scratch/push_surgical.py` (plain `git push` over
  HTTPS fails; `git fetch` works).
