# Audit: novel parts executed + up-to-par with Anthropic (FlashProve)

Date: 2026-11-30. Remote main at time of audit: c7ab1bb; remote main MOVED to
2040713 during the audit (Ahmad pushed PRs #27–#30). This report is written
against 2040713. Ledger: 500 total, 478 open, 22 closed (SF-020 closed since c7ab1bb).
CORRECTION: the first version of this report (df68234) wrongly included Kuda
material (PTX emitter, `.ptx` files, occam parser, `test_gpu_ir.c`). Kuda is a
separate repo (AHMADALIPARR/Kuda); Reimann-Operator has no PTX. All Kuda
content is stripped in this version. The Kuda PTX execution results are not
lost — they belong to a Kuda audit, not this repo.
Scope: Reimann-Operator only (582 tracked files).
Method: identified the novel parts, then RAN them here (gcc, swipl, runghc/ghc,
Klong kg, CBQN, lean, coqc, php, sh). No dropped file was edited.

## 1. VERIFIED ARTIFACTS & COMMANDS

### 1.1 The novel parts (what is custom/novel, not inherited)

1. **Parr functor / RED reference functor** — the reference category + functor
   (`lean-checked/ReimannOperatorChecked/PrimeGas/RedReferenceFunctor.lean`,
   `lean-checked/ReimannOperatorChecked/APD64/Functor.lean`, `riemann-gas/lean/Red2Functor.lean`,
   ADR `research/red-functor/ADR-RED-Functor.md`). Minimal reference category;
   identity/composition = function identity/composition; transport along the codec.
   This is the novel contribution the repo is built around.
2. **Parr-Folio Algebra (PF)** — 470 `ParrFabricationDebt_*` defs
   (`research/red-functor/sovereign-finance/hkdsl/ParrFolio.lean`) + 500 defs
   (`.../hkdsl/ParrFolioAlgebra.lean`, open debt, trivial model carved out) +
   Coq spec (`.../hkdsl/ParrFolioAlgebra.v`, 11 lemmas, Qed).
3. **Canary / SLENC001 provenance watermarking** — SplitMix64 canary stream +
   LEB128 1-bit-per-7-bit-immediate embed + IEEE-754 quiet-NaN payload carrier
   (`language-registry/provenance/canary.c`, 146 lines) + SLENC001 signed-blob
   format with HMAC-SHA256 marker (`language-registry/provenance/canary.php`)
   + POSIX shell SOC dispatcher (`language-registry/provenance/micro_soc.sh`).
4. **Prime gas / Reimann operator** — the Reimann operator, prime spectrum,
   Gate 3B diagonal, Hamiltonian (`lean-checked/.../PrimeGas/`, `riemann-gas/`).
5. **Language registry / terminology** — 5 proposed languages, 399 PF terms with
   permanent URIs, SKOS ontology, EBNF grammar (`language-registry/`).
6. **Sovereign-finance discrete/finite constructions** — finite/discrete versions
   of Black-Scholes/Ito/Martingale (SF-015..SF-019), APD-64 discharge C code.

### 1.2 Executed here and PASSING

| Novel part | Command | Result |
|---|---|---|
| premidoral C test | `gcc ... test_premidoral.c premidoral.c -lm` | **ALL CHECKS PASSED** (T(0.5)T(0.7)=T(1.2), J^2=-I). Needs `-lm` (log). |
| apd-64 discharge_token | `gcc ... discharge_token.c arena.c` | `TOKEN_INVOLUTION: discharged (finite exhaustive)`, `VERDICT=0x05`. |
| apd-64 discharge_grading | `gcc ... discharge_grading.c arena.c` | `GRADING_INVOLUTION G3: discharged`, `VERDICT=0x05`. |
| Klong gate7-primegas-test.k | `kg -n klong/gate7-primegas-test.k` | `errors: 0`. |
| BQN scbl_sigmamin | `cat red_functor.bqn + scbl_sigmamin_body.bqn \| bqn` (concatenated, as the file documents) | `sigmamin_diag21 1`, `sigmamin_jnorm 0.032120039846212624`. |
| Prolog adr007 | `swipl -s prolog/adr007_check.pl -g "run_tests, halt"` | `adr007-check: all checks passed` (4 mutation-reject checks). |
| Haskell MTC test | `ghc -ihaskell/src -o /tmp/mtc_test haskell/test/Main.hs` then run | `mtc-tests: 26 passed, 0 failed`. (runghc hangs on interpreter startup; ghc compile+run is the working route. ghc .o/.hi artifacts removed; tree clean.) |
| ParrFolioAlgebra.lean | `lean .../hkdsl/ParrFolioAlgebra.lean` | exit 0. |
| ParrFolio.lean | `lean .../hkdsl/ParrFolio.lean` | exit 0 (linter note: unused variable `_φ` only). |
| ParrFolioAlgebra.v | `coqc .../hkdsl/ParrFolioAlgebra.v` | exit 0 (warning: local-declaration only). .vok/.vos/.vo/.glob/.aux removed; tree clean. |
| canary.php (SLENC001) | encode then verify (key = sha256("micro-soc-demo-key")) | encode exit 0, verify `ADMIT` exit 0. |
| micro_soc.sh | `sh language-registry/provenance/micro_soc.sh demo` | `self-test: OK`. |

### 1.3 Executed here and FAILING (dropped-code defects; NOT edited)

| Item | Failure (raw output) | Cause |
|---|---|---|
| `klong/interchange.k` | `kg: error: "klong/interchange.k": 28: expected monad, got: ::(` | Known: 4 defects documented in handoff-open-work-2026-11-30.md (Gate 7). Ahmad's file; do not edit without approval. |
| `research/red-functor/inverse-engineering/red_qi.bqn` | CBQN: `Error: Role of the two sides in assignment must match` at line 6 (`c ← 2×π×⋆1`). | Unparenthesised `⋆1` in `2×π×⋆1` parses as a function train, so the RHS is a function, not a value. `⋆1` alone = 2.718281828459045 and `2×π×(⋆1)` = 17.079468445347132 both run. Verbatim extract from RED-INVERSE-ENGINEERING.md, "not kernel-verified". |
| `research/red-functor/apd-64/debt_fanout.bqn` | CBQN: `Error: Unknown characters`. | Written in APL/J-style pseudocode (`IsPrime = {...}`, `each`/`take`/`select`/`join`/`reduce` as words), not valid BQN. Cannot run in CBQN. |
| `research/red-functor/mathieu-operator/c/red_binarray.c` | Library only: no `main`, no test driver in the repo. Compiles (needs `-lm` for `sqrt`); nothing runs it. | No test driver exists. |

### 1.4 Not re-run here (recorded verification stands; trust rule)

- `RedReferenceFunctor.lean` (Parr functor): imports Mathlib. `lake env lean` in
  `lean-checked/` timed out (exit 124) because this worktree's `.lake` has no
  Mathlib and lake tried to clone it. Do NOT rebuild: recorded verification on
  main stands (APD64 Functor.lean b90f10f, proved on the F-compatible subcategory;
  Gate 3B wiring e4ec8c3e, lake build exit 0). Re-running a full lake build to
  second-guess verified main work is token burn, not diligence.
- Full `verify.sh` / full `lake build`: same trust rule; do not re-run on verified main work.

## 2. MISSING INPUTS / BLOCKERS

- **iverilog / verilator / yosys absent** — Verilog cannot be simulated here
  (matters for the RED continuous-circuit Verilog-A work, which is not yet constructed).
- **SF-020 CLOSED by Ahmad since the audit started** (41c65b5, PR #28): KCL
  money/ledger/holographic executed on ngn/k (`/workspace/bin/k`, sha256
  c6b94d98…). The as-received K sources exited 0 but defined nothing (a lone `/`
  line is an ngn/k block comment to EOF); Ahmad fixed the dialect/syntax issues
  and recorded the transcript. ngn/k is still absent on THIS VM.
- **L500 PQ twin REPRODUCED by Ahmad since the audit started** (79a884f, PR #27):
  built and ran on OpenSSL 3.5.9 (ML-DSA-65 + SLH-DSA-SHA2-192s), exit 0,
  signature sizes 3309/16224, 48 Boolean cases (6 admit / 42 deny), negative and
  tamper fixtures pass, replay rejected. Not reproducible on THIS VM (host OpenSSL
  3.0.13), but the receipt is now real and on main.
- **SF-017 / SF-019 closed then REVERTED** (PR #29 closed them with Mathlib proofs;
  PR #30 reverted the whole PR: ContinuousMartingale.lean 241 lines and
  RiskMeasuresDual.lean 407 lines deleted, ledger entries back to open).
  SF-015/016/017/018/019 are all open on 2040713.
- **Stage 1 Mojo build** — BBQBADDIE only; never run (see handoff-vm-blocked-2026-11-30.md).
- **interchange.k, red_qi.bqn, debt_fanout.bqn** — need Ahmad's call (fix / leave as-is).
- **`red_binarray.c`** — needs a test driver to be runnable.
- **"1599 lab"** — still unidentified; awaiting Ahmad's clarification.
- **ID 7 x₀** — ±29.347 V candidate unconfirmed by Ahmad.
- **L502** — BLOCKED, awaiting Ahmad's direction (ELF/VM receipts on GitHub are real).

## 3. WRITE-LOCK & FILE OWNERSHIP RULES

- Dropped/pulled code is verbatim. No dropped file was edited in this audit
  (interchange.k, red_qi.bqn, debt_fanout.bqn left as-is).
- Kuda is a separate repo. Do not mix Kuda material (PTX, occam-gpu) into
  Reimann-Operator reports or audits again. The Kuda PTX execution results
  from this audit belong to a Kuda audit, not here.
- Do not touch the RED ADR or APD-64 proof files. Do not touch DEBT-LEDGER.md /
  proof-debt.jsonl except as Ahmad directs. One ledger only:
  `research/red-functor/sovereign-finance/audit/`.
- Do not re-run a full Lean/Mathlib compile or full verify.sh on work already
  verified on main (trust rule, AGENTS.md). A commit's recorded fresh-clone
  verification stands.
- Push direct (Push Factory OPT-tap is dead; PF-20261130-004 is dead).
  Confirm target repo + exact contents in plain words before any push.
- No Python in the stack. No GitHub Actions additions for sudo-beam.
  (Reimann-Operator already has `.github/workflows/ci.yml` — see §4.)

## 4. UP TO PAR WITH ANTHROPIC — comparison vs FlashProve

Reference: Anthropic's `anthropics/FlashProve` (Lean 4 formal verification,
1,114 stars, Apache-2.0) — the closest analog to Reimann-Operator.
Fetched 2026-11-30 via the GitHub API.

FlashProve (what "up to par" looks like):
- README.md 9,759 bytes, opens with version + "research artifact: not maintained,
  not accepting contributions" + license, then "What it is / What model it runs /
  What is proved" with the theorem + how to check it (`lean/THEOREM.md`).
- AGENTS.md 7,174 bytes (how to work in the repo).
- LICENSE, NOTICE (35,073), PUBLISHED-WORKS.md (295,574), SUITE.md (96,718),
  SECURITY.md, THIRD_PARTY.md, VERSION.
- `run_suite.py` + `run_suite_test.py` (128,443 each) — one top-level test runner.
- `tests/`, `docs/`, `guide/`, `examples/`, `lean/`, `prover/`, `verifier/`,
  `tools/`, `scales/`, `weight_sums/`, `blocks/`, `driver/`, `integrations/`,
  `paper/`, `toy/`, `licenses/`.
- **No GitHub Actions CI** (no `.github/workflows`).

Reimann-Operator (582 files) — where it is ALREADY at or above that standard:
- README.md 38,594 bytes / 436 lines — ~4x FlashProve's README; CI badge,
  license badge, DOI badge (10.57967/hf/11918), ASCII banner.
- CI with 4 jobs (`.github/workflows/ci.yml`): native (Fortran/C23/Prolog, ctest),
  lean (`lake build` + axiom checks + no-`sorry`/`admit` grep), paper (LaTeX),
  haskell (cabal build + test, 26 MTC checks). FlashProve has no CI at all.
- `research/red-functor/sovereign-finance/verify.sh` (5 stages incl. Isabelle2026).
- LICENSE (AGPL-3.0-only OR SnapKitty-Opaque-1.0) + per-file headers.
- 82 md, 81 lean, 55 json, 42 c, 18 v, 18 h, 17 bqn, 15 sh, 15 pl, 13 hs.

Where it LAGS FlashProve's standard (the gaps to close to be "exactly up to par"):
1. **No AGENTS.md at repo root.** FlashProve's AGENTS.md tells any agent/contributor
   how to work in the repo. Reimann-Operator has docs spread across `docs/` and
   `research/` but no single root AGENTS.md.
2. **No SECURITY.md / THIRD_PARTY.md / NOTICE at root.** FlashProve ships all three.
3. **No single top-level test runner.** FlashProve has one (`run_suite.py`).
   Reimann-Operator has fragmented runners: `verify.sh` (sovereign-finance only),
   CMake `ctest`, `cabal test`, `lake build`, plus per-language one-offs. No single
   command runs everything.
4. **No VERSION file at root.** FlashProve has one (`0.16.0`).
5. **The novel contribution is not stated up front.** FlashProve's README opens with
   exactly what it proves and how to check it. Reimann-Operator's README does not
   state the Parr functor as the novel contribution, nor point to the theorem/check.
6. **Untested / broken low-level code still in the tree** (§1.3):
   interchange.k (4 defects), red_qi.bqn, debt_fanout.bqn (not valid BQN),
   red_binarray.c (no test driver). FlashProve's suite is green; these are the
   equivalent of red tests.
7. **No `lean/THEOREM.md`-style single page** stating the main theorem(s) and the
   exact command to check them.

## 5. NEXT ATOMIC STEP

Close FlashProve gap #1: add a root `AGENTS.md` — one page telling any
agent/contributor how to work in this repo (trust rule, push direct, no Python,
no re-running verified builds, one ledger, read code not READMEs). Purely
additive; touches no proof, no dropped code, no ledger. Exact verifying
command: `git status --short` (only `AGENTS.md` untracked) + `wc -l AGENTS.md`.
