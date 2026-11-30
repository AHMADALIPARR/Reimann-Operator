<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# Remaining Debt Map — RED + Sovereign Finance (2026-11-29)

A map of every item still open after the classical mathematics
debt-reduction program and the three follow-up moves. This is a MAP,
not a construction: it itemizes each open item with its exact blocker
and next concrete step. It introduces no new proof obligations and
presents no open item as closed.

**Baseline (locked):** Reimann-Operator main, four verified commits
`a7134528` (BQN SigmaMin + oracle), `6fdf7222` (SF stochastic
finite/discrete), `6fdf14d8` (SF-004/006/009–014), `93612682` (RED Lean
codec + energy + equilibria), plus `7ff8fd4a` (Move 1: _BennerMitchell
fix + CHerm consumer re-check).

**Counts after Move 1:**
- Sovereign-finance: open **7** (SF-015–SF-021). Initial open 15,
  closed 8 (SF-004, SF-006, SF-009–SF-014). Target ≤ 7 **met**.
- RED: discharged **15** (6 Lean PROVED + 9 BQN verified-by-test),
  open **2** (continuous circuit, zero state by design).

**Ledgers (separate, do not merge):**
- RED: `research/red-functor/RED-DEBT-LEDGER.md`
- Sovereign-finance: `research/red-functor/sovereign-finance/audit/DEBT-LEDGER.md`
  (source of truth: `audit/proof-debt.jsonl`)

**Status key:** OPEN = not done, with a concrete blocker. OPEN (by
design) = deliberately excluded, not a defect. Nothing below is
presented as closed, proved, or verified.

---

## 1. RED — open items (2)

### RED-CONTINUOUS-CIRCUIT — A10

- **Description:** Continuous circuit state (v, i) / Verilog-A circuit
  admits the reference-functor representation.
- **Blocker:** The Verilog-A circuit encoding has not been constructed.
  No formal obligation ID for it exists in
  `research/red-functor/proof-debt/PROOF-DEBT-LEDGER.md` (that ledger
  lists the codec as APD64 root 6 and functor transport as root 3).
  The reference functor is proved abstractly (`RedReferenceFunctor.lean`,
  `transport_id` / `transport_comp`); the concrete token codec is
  proved (`redTokenCodec`); the continuous (v, i) state is not encoded.
- **Next concrete step:** Construct the Verilog-A circuit encoding as
  a separate refinement obligation — define the circuit-state type and
  the map from circuit states to `TokenArray`, then prove it respects
  the codec. Do not merge this into the codec/functor work; it is a
  separate refinement.

### Zero state (0, 0) equilibrium

- **Description:** The zero equilibrium (0, 0) is excluded from the
  energy-minimum and Jacobian results.
- **Blocker:** None — this is OPEN **by design**, not a defect.
  `g'(0) = 0`, so the (v, i) state-form ODE is singular there; no
  Jacobian, no minimum, and no energy statement is claimed for it.
  Recorded in `RedEquilibriumMinima.lean` header and in
  `RED-EQUILIBRIUM-INVESTIGATION.md`.
- **Next concrete step:** None. This is a documented exclusion, not
  work to be done. Do not treat it as a gap to close.

### Closed by Move 1 (for the record — not open)

- OPEN-BQN-BM-001 (`_BennerMitchell` one-step loop): **CLOSED** in
  commit `7ff8fd4a`. The function now iterates `Step⍟100` to
  convergence; the A7 test returns 1.75 exact (was 1.675). Verified
  by test (CBQN exit 0, 14 PASS / 0 FAIL).
- OPEN-BQN-BM-002 (bracketing sign convention): **CLOSED** in commit
  `7ff8fd4a`. Convention determined and documented in the file: a
  bracket is valid iff `F(lo)·F(hi) ≤ 0`; either orientation accepted;
  same-sign brackets rejected by assertion; endpoint roots returned
  immediately. Tested: root at lower/upper bound, interior, opposite
  orientation, three no-root brackets (all rejected).
- OPEN-BQN-CHERM-001 (`HamiltonianPencil` / `RankOneGO` under
  corrected `CHerm`): **CLOSED** in commit `7ff8fd4a`. Both consumers
  re-checked under the corrected `CHerm`; all pencil blocks match
  hand-computed literals; `RankOneGO` agrees exactly with an
  independent re-implementation. No consumer fix was needed.
- Note: `HamiltonianPencil` returns a blocked `(2n,n,4)` array, not
  the file's `(n,n,2)` convention — pre-existing layout, no consumer
  reads it (`ham` is unused in `_CrissCrossBLO`), left unchanged.

---

## 2. Sovereign-finance — open items (7)

Workstream C built the **finite/discrete** versions of SF-015–SF-019
(kernel-checked, core Lean v4.19.0, axioms `[propext, Quot.sound]`
only). What remains for each is the **continuous** case, which needs
libraries the sovereign-finance clone does not have. Workstream B did
not wait for C, and C does not block B.

### SF-015 — Black-Scholes

- **Description:** Black-Scholes pricing (continuous).
- **File:** `research/red-functor/sovereign-finance/lean/BlackScholes.lean`
  (finite/discrete binomial model constructed; continuous PDE/price open).
- **Blocker:** Continuous Black-Scholes PDE and price, geometric
  Brownian motion, and Brownian motion need Mathlib
  MeasureTheory/Probability + real analysis. The clone has core Lean
  only (no Mathlib). The `BlackScholesAssumptions` are stated and
  labelled ASSUMPTION, not proved; the PDE/price are not presented
  as proved.
- **Next concrete step:** Add Mathlib (MeasureTheory/Probability) to
  the clone, construct Brownian motion and GBM, then prove the
  Black-Scholes PDE and price. Do not present the binomial model as
  the continuous price.

### SF-016 — Ito calculus

- **Description:** Ito calculus (continuous).
- **File:** `research/red-functor/sovereign-finance/lean/ItoCalculus.lean`
  (discrete stochastic integral + isometry + discrete Ito square
  constructed; continuous integral/formula open).
- **Blocker:** Continuous Ito integral and Ito formula need Mathlib
  MeasureTheory/Probability + real analysis (stochastic integration
  against Brownian motion). The clone has core Lean only.
- **Next concrete step:** Add Mathlib, construct the continuous Ito
  integral (against Brownian motion), then prove the Ito formula.

### SF-017 — Martingales

- **Description:** Martingales (continuous / real-valued).
- **File:** `research/red-functor/sovereign-finance/lean/Martingale.lean`
  (finite probability spaces, filtrations, conditional expectations,
  martingale definitions and closure constructed; continuous case open).
- **Blocker:** Continuous / real-valued martingales need Mathlib
  MeasureTheory/Probability. The clone has core Lean only; the
  constructed versions use `Fin n` sample spaces, `Nat` weights, and
  integer-valued variables (no division anywhere).
- **Next concrete step:** Add Mathlib, extend the probability-space /
  filtration / conditional-expectation / martingale definitions to
  real-valued random variables on a general probability space.

### SF-018 — Convex portfolios

- **Description:** Convex portfolio admissibility (continuous).
- **File:** `research/red-functor/sovereign-finance/lean/ConvexPortfolio.lean`
  (finite portfolio sets, convexity, budget/nonneg sets,
  self-financing constructed; continuous admissibility open).
- **Blocker:** Continuous admissibility, no-free-lunch-with-vanishing-risk
  (NFLVR), and the Fundamental Theorem of Asset Pricing (FTAP) need
  Mathlib MeasureTheory/Probability. The clone has core Lean only.
- **Next concrete step:** Add Mathlib, construct continuous
  admissibility and prove NFLVR/FTAP for the continuous portfolio
  model.

### SF-019 — Risk measures

- **Description:** Risk measures (real-valued / dual representation).
- **File:** `research/red-functor/sovereign-finance/lean/RiskMeasures.lean`
  (monetary risk measure axioms + two proved examples `pointRisk` and
  `worstCaseRisk` constructed in the finite case; real-valued case open).
- **Blocker:** Real-valued risk measures and the dual representation
  need Mathlib MeasureTheory/Probability + real analysis. The clone
  has core Lean only.
- **Next concrete step:** Add Mathlib, extend the risk-measure axioms
  to real-valued positions and prove the dual representation.

### SF-020 — KCL execution on ngn/k

- **Description:** Execute the KCL money/ledger code on ngn/k.
- **Files:** `research/red-functor/sovereign-finance/k/money.k`,
  `k/ledger.k`, `k/holographic.k`.
- **Blocker:** No ngn/k binary exists on this host
  (`/workspace/bin/k` and `/workspace/k-src/ngn-k/k` both absent).
  The KCL files are specifications only; the same statements are
  executed in Coq/Haskell/Z3, but the KCL code itself has never run.
  The exactness bound in `money.k` (host int64, qnorm quotients exact
  integers < 2^53) is an assumed bound, not a measured one.
- **Next concrete step:** Obtain or build an ngn/k binary, then run
  `k/money.k`, `k/ledger.k`, and `k/holographic.k` and record the
  actual outputs. Do not claim KCL execution until the binary runs.

### SF-021 — Contracts (Haskell)

- **Description:** Contracts in Haskell.
- **File:** `research/red-functor/sovereign-finance/haskell/Contracts.hs`.
- **Blocker:** The contracts module has not been constructed/verified.
  (The Haskell mirror `haskell/Check.hs` is 11/11 PASS, but that
  covers transfer/ledger/settlement/FX/parity checks, not contracts.)
- **Next concrete step:** Construct `haskell/Contracts.hs` (contract
  definitions and their properties) and verify it with `runghc`,
  recording the exact checks and their outputs.

---

## 3. Contradicted — FALSE, not open for interpretation

The following propositions are REFUTED (contradicted by exact
arithmetic / kernel check). They are NOT open, NOT pending, and NOT
ambiguous. Do not treat them as items to close, and do not re-open
them as questions. (Epistemic rule, 2026-11-29: what is contradicted
stays contradicted; assumptions are not proofs.)

- **Prime-seal values — CORRECTED 2026-11-30.** The four values
  previously listed here (`7420738134810`,
  `117288381359406970983270`,
  `2305567963945518424753102147331756070`,
  `525896479052627740771371797072411912900610967452630`) are TRUE:
  they are the correct products of the first 12, 18, 25, and 32
  primes (verified by exact arithmetic; proved in `lean/SF025.lean`,
  `lean/HKDSL.lean`, `lean/SF026.lean`). They are removed from this
  list. What is FALSE, and stays CONTRADICTED here, are the PASTED
  values they replace:
  - `3602879701896390` (pasted in `hkdsl/ParrPapers.lean:214`)
  - `25765234841907911238790` (pasted in `hkdsl/QAL.lean:355`)
  - `6170769903263737367820073580` (pasted in the email)
  - `2195823589215267512839366265062130` (pasted in
    `hkdsl/SnapKittyProofs.lean:209,222` and
    `prolog/snapkitty_proofs.pl:184,195`)
- **scaling_factor_alt — FALSE.** `1024*97+512 = 99840 ≠ 100000`.
  The claimed value 100000 is contradicted by exact arithmetic
  (1024·97 = 99328; 99328 + 512 = 99840). Recorded here as
  CONTRADICTED, not open for interpretation.

## 4. What is NOT open (do not re-open)

- SF-004, SF-006, SF-009–SF-014: closed by Workstream B (Coq 8.18.0,
  exact rationals, negative tests, `./verify.sh` PASS exit 0).
  Kelly's R theorems depend on the four standard Coq.Reals classical
  axioms (flagged in the SF ledger and in `audit/receipts/sf-014.json`);
  the Q part is closed under the global context.
- RED codec (`redTokenCodec` + both inverse identities), functor laws
  (`redToken_transport_id` / `redToken_transport_comp`), energy
  conservation (`dH/dt = 0`), strict local minima at both regular
  equilibria: proved in Lean (0 sorry, axioms `[propext,
  Classical.choice, Quot.sound]` only).
- SigmaMin (inverse iteration), exact 2×2 oracle, CHerm/CDiv fixes,
  `_BennerMitchell` convergence, bracketing convention, CHerm consumer
  re-check: verified by test in BQN (CBQN exit 0). BQN runs are
  tests, not kernel proofs — say so explicitly wherever they are cited.
- Whole-library `lake build`: re-run as its own isolated job (Move 2
  of the three-moves program). Its status is recorded in
  `~/workspace/.scratch/next-three-moves-2026-11-29.md`, not in this
  map.
