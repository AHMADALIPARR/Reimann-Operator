# RED Debt Ledger — Classical Mathematics Debt Reduction (2026-11-29)

Reconciled against RED's own original obligation identifiers (APD64 roots
where they exist; RED-SIGMAMIN / OPEN-BQN IDs for the SigmaMin work).
This ledger is SEPARATE from the sovereign-finance debt ledger
(`research/red-functor/sovereign-finance/audit/DEBT-LEDGER.md`).
Do not merge them.

**Status key:** DISCHARGED (kernel-checked PROVED) / DISCHARGED (verified
by test — BQN runs on concrete matrices are tests, not proofs; only a
kernel-checked theorem counts as PROVED) / OPEN.

**Toolchains:** Lean v4.34.0-rc1 + Mathlib v4.34.0-rc1 (checked track,
`lake env lean`); CBQN commit 2bf102f5868aa8aebf5f6888b73e705cb50b0049.

## Discharged

| Obligation ID | Description | Status | File + theorem / function | Receipt |
|---|---|---|---|---|
| APD64 root 6 (RED token codec) — A1 | Concrete `Codec RedToken TokenArray` instance | DISCHARGED (PROVED) | `lean-checked/ReimannOperatorChecked/PrimeGas/RedReferenceFunctor.lean:134` — `redTokenCodec` (via `tokenEncode` :110, `tokenDecode` :114) | red-lean-receipt.json |
| APD64 root 6 — A2 | Inverse identities `encode∘decode = id`, `decode∘encode = id` | DISCHARGED (PROVED) | same file: `tokenDecode_encode` :118, `tokenEncode_decode` :124 (fields of `redTokenCodec`) | red-lean-receipt.json |
| APD64 root 3 (functor transport) — A3 | Reference functor laws instantiated at the concrete codec | DISCHARGED (PROVED) | same file: `redToken_transport_id` :141, `redToken_transport_comp` :147, by `exact`/`apply` of the already-proved `transport_id` / `transport_comp` | red-lean-receipt.json |
| RED-ENERGY-001 — A8 | Nonlinear RED energy conservation, `dH/dt = 0` along trajectories | DISCHARGED (PROVED) | `lean-checked/ReimannOperatorChecked/PrimeGas/RedEnergyConservation.lean` — `redEnergy_hasDerivAt_zero` :141, `redEnergy_deriv_zero` :175, `redEnergy_const` :185; supporting `hasDerivAt_redPotential` :116 (U′ from the integral definition via FTC), `deriv_redPotential` :129 | red-lean-receipt.json |
| RED-EQUIL-001 — A9 | Second-derivative positivity at BOTH regular equilibria | DISCHARGED (PROVED) | `lean-checked/ReimannOperatorChecked/PrimeGas/RedEquilibriumMinima.lean` — `redPotentialDeriv_second_pos` :226, `redPotentialDeriv_second_neg` :237, `deriv_deriv_redPotential_pos` :250, `deriv_deriv_redPotential_neg` :255; exact `U''(v0) = C * ((e-1)/e) * ((2e-1)/e)` in `hasDerivAt_redPotentialDeriv_pos` :171, `hasDerivAt_redPotentialDeriv_neg` :197 | red-lean-receipt.json |
| RED-EQUIL-002 — A9 | Strict local energy minima at BOTH regular equilibria (±29.347340269379632 V, 0) | DISCHARGED (PROVED) | same file — potential: `redPotential_strictLocalMin_pos` :437, `redPotential_strictLocalMin_neg` :442; full energy H(v,i): `redEnergy_strictLocalMin_pos` :449, `redEnergy_strictLocalMin_neg` :473 (δ = 1/2; exact equilibria `redVpos = (exp 1 - 1) * redC` :43, `redVneg = -redVpos` :44; decimals ±29.347340269379632 V and g′(v0) = 1.632120558828558 are the verified numeric evaluations of these exact forms, audit 2026-11-29 §2.2) | red-lean-receipt.json |
| RED-SIGMAMIN-001 — A4 | SigmaMin returned σ_max, not σ_min (audit §1.5/§5.1; diag(2,1) gave ≈2.0) | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `SigmaMin` lines 147–158 (inverse iteration on regularised Gram matrix via new `CSolve`, 40 iters, eps=1e-12·(1+max diag G), deterministic start-vector tilt) | sigma-min-receipt.json — A6: diag(2,1) now 1 (was ≈2.0); all 14 SigmaMin cases PASS at 1e-9 |
| RED-SIGMAMIN-002 — A5 | Independent exact 2×2 singular-value oracle (closed form, no iteration) | DISCHARGED (verified by test) | `research/red-functor/operators/sigma_oracle.bqn` (NEW), `SigmaOracle` lines 29–40 (eigenvalues of AᴴA: λ=(tr±√((g00−g11)²+4\|g01\|²))/2, σ=√λ) | sigma-min-receipt.json — A6: 10 oracle cases PASS; standalone run exit 0 (diag(2,1)→⟨1,2⟩, rotation→⟨1,1⟩, singular→⟨0,2⟩) |
| RED-SIGMAMIN-003 — A4 | CSolve complex linear solve for inverse iteration | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `CSolve` lines 95–121 (Gaussian elimination, partial pivoting) | sigma-min-receipt.json — 7 known systems exact (incl. pivot swap + complex + 3×3) |
| RED-SIGMAMIN-004 — A7 | Downstream Benner–Mitchell / criss-cross consumers revalidated with fixed SigmaMin | DISCHARGED with OPEN follow-up (verified by test) | `research/red-functor/operators/red_functor.bqn`, `_CrissCrossBLO`, `_LevelSetFlow`, `RedSealManifest`, `_DelayNL` (all re-run; `_BennerMitchell` re-run) | sigma-min-receipt.json — A7 before/after: CrissCross 2 → 2.099609375 (expect α_0.1=2.1); LevelSetFlow → ⟨2.0968,−0.025⟩ on σ_min=0.1 level set; RedSealManifest kreissLower 20 → 20.99609375; DelayNL 2.1713 → 2.2829; BM 1.70 → 1.675 (see OPEN below) |
| RED-SIGMAMIN-005 | `CDiv` parsed as monadic `CMul`, errored on any call | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `CDiv` line 51 (parenthesised) | sigma-min-receipt.json — CSolve tests (which use CDiv) all exact |
| RED-SIGMAMIN-006 | `CHerm` negated the 2nd column instead of conjugating (real [[1,2],[3,4]] → [[1,−3],[2,−4]]; diag(2,1) → diag(2,−1)) and errored for n≠2 | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `CHerm` lines 62–74 (explicit element form) | sigma-min-receipt.json — CHerm equivalence: correct Hermitian transpose on 2×2 (×2 complex cases) and 3×3; note the old SigmaMin's Gram matrix was wrong on every non-diagonal/complex matrix, on top of returning σ_max |

## Open

| Obligation ID | Description | Blocker / note |
|---|---|---|
| RED-CONTINUOUS-CIRCUIT — A10 | Continuous circuit state (v, i) / Verilog-A circuit admits the reference-functor representation | OPEN (not attempted, per task). Separate refinement obligation stated in `RedReferenceFunctor.lean` header and §"Concrete instance". No formal obligation ID for it was found in `research/red-functor/proof-debt/PROOF-DEBT-LEDGER.md` (the ledger lists the codec as APD64 root 6 and functor transport as root 3). |
| OPEN-BQN-BM-001 | `_BennerMitchell` performs only ONE secant/bisection step instead of iterating to tolerance, so it returns 1.675 instead of the true root 1.75 on the A7 test (its `F` input is verified exact: F(1.75)=0). Cause: CBQN `F⍟G` evaluates `G` once on the input and applies `F` that many times (0 or 1) — it is not a repeat-until loop. | Needs a decision: fix the loop (e.g. explicit fixed-count loop plus tolerance check) as a separate change. |
| OPEN-BQN-BM-002 | `_BennerMitchell` Step Pick branches assume a sign convention (F(la)<0<F(lb) or reverse) that does not match the A7 bracket (F(la)>0, F(lb)<0): with fc<0 it moves the left endpoint to c2, but the root then lies in (la,c2), so the right endpoint should move. Masked by the one-step behaviour. | Re-check the bracketing logic when the loop is fixed. |
| OPEN-BQN-CHERM-001 | Old `CHerm` wrongness (RED-SIGMAMIN-006) means the audit's "SigmaMin returns σ_max" characterisation understates the old defect on non-diagonal/complex matrices. Fixed here; downstream code that consumed old `CHerm` results (`HamiltonianPencil`, `RankOneGO`) should be re-checked by their owners. | Owner re-check of `HamiltonianPencil` / `RankOneGO` under the corrected `CHerm`. |
| Zero state (0, 0) equilibrium | OPEN by design (excluded, not a gap in the proofs) | `g'(0) = 0`, so the (v, i) state-form ODE is singular there; no Jacobian, no minimum, and no energy statement is claimed for it. Recorded in `RedEquilibriumMinima.lean` header and in `RED-EQUILIBRIUM-INVESTIGATION.md`. |

## Honesty notes

- The fixed `SigmaMin` is an APPROXIMATION (inverse iteration, 40 steps,
  Rayleigh quotient ‖(zI−A)·v‖). It is not exact and no convergence proof
  is claimed; accuracy is evidenced only by the test table (1e-9 vs the
  exact oracle on the tested matrices). Convergence is linear with ratio
  λ_min/λ₂ of the Gram matrix, so near-degenerate smallest singular
  values converge slowly; the deterministic tilt is a heuristic (the
  standard random-restart fix, made deterministic), not a guarantee.
- A8 is proved in full (not just the algebraic core): U is defined by the
  integral `U(v) = -C ∫₀^v s(1-f(s))g'(s) ds`, its derivative is proved
  from that definition by the fundamental theorem of calculus
  (`hasDerivAt_redPotential`), and `dH/dt = 0` follows from the chain
  rule plus the equations of motion — no assumption equivalent to the
  conclusion was introduced. The trajectory hypotheses are exactly the
  state-form equations `dv/dt = i/(C g'(v))`, `di/dt = v(1-f(v))/L`
  plus `g'(v(t)) ≠ 0`.
- A9 is proved in full (not just second-derivative positivity): the
  strict local minima follow from the sign of U′ on each side of each
  equilibrium (U′ < 0 left, U′ > 0 right) via strict monotonicity, plus
  `(1/2) L i² ≥ 0` with equality only at `i = 0`.
- All Lean theorems depend only on the standard axioms
  `[propext, Classical.choice, Quot.sound]` (`#print axioms`).
  No `sorry`/`admit` in any checked-track file.
- Whole-library `lake build` was NOT completed in this session (terminated
  by SIGTERM after ~48 min, session teardown — a termination, not a build
  failure; no Lean errors were produced). Verification rests on per-file
  `lake env lean` exit 0 for all three files plus a targeted
  `lake build ReimannOperatorChecked.PrimeGas.RedEnergyConservation`
  exit 0. A whole-library build should be re-run as its own job.

## Counts

- Discharged in this program: 12 (6 Lean PROVED + 6 BQN verified-by-test, one with an open follow-up).
- Open: 5 (continuous circuit, BM loop, BM bracketing, CHerm re-check, zero state by design).
