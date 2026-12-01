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
| RED-STABILITY-001 — A11 | Nonlinear Lyapunov stability of BOTH regular equilibria (±29.347340269379632 V, 0): ∀ ε > 0, ∃ δ > 0, every qualifying trajectory starting within δ (sup metric on (v, i)) stays within ε at every time of its interval (forwards and backwards) | DISCHARGED (PROVED) | `lean-checked/ReimannOperatorChecked/PrimeGas/RedLyapunovStability.lean` — `red_lyapunov_stable_pos` :229, `red_lyapunov_stable_neg` :238 (general form `red_lyapunov_stable_of_strictMin` :195); qualifying trajectory `RedQualifyingTrajectory` :76 (order-connected time interval, continuity on it, A8 state-form equations + g′(v) ≠ 0 at interior times); interval energy conservation `RedQualifyingTrajectory.energy_eq` :98 (MVT from A8); trapping-region lemma `red_trap` :131, explicit traps `red_trap_region_pos` :248 / `red_trap_region_neg` :275; sublevel gap on compact spheres `red_sphere_energy_gap` :180; non-vacuity: constant equilibrium trajectories qualify, `redQualifying_const_pos` :304 / `_neg` :320, `red_lyapunov_hyps_satisfiable_pos` :337 / `_neg` :343. Axioms: [propext, Classical.choice, Quot.sound] only | `lake build ReimannOperatorChecked.PrimeGas.RedLyapunovStability` exit 0 (2026-11-30) |
| RED-SIGMAMIN-001 — A4 | SigmaMin returned σ_max, not σ_min (audit §1.5/§5.1; diag(2,1) gave ≈2.0) | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `SigmaMin` lines 147–158 (inverse iteration on regularised Gram matrix via new `CSolve`, 40 iters, eps=1e-12·(1+max diag G), deterministic start-vector tilt) | sigma-min-receipt.json — A6: diag(2,1) now 1 (was ≈2.0); all 14 SigmaMin cases PASS at 1e-9 |
| RED-SIGMAMIN-002 — A5 | Independent exact 2×2 singular-value oracle (closed form, no iteration) | DISCHARGED (verified by test) | `research/red-functor/operators/sigma_oracle.bqn` (NEW), `SigmaOracle` lines 29–40 (eigenvalues of AᴴA: λ=(tr±√((g00−g11)²+4\|g01\|²))/2, σ=√λ) | sigma-min-receipt.json — A6: 10 oracle cases PASS; standalone run exit 0 (diag(2,1)→⟨1,2⟩, rotation→⟨1,1⟩, singular→⟨0,2⟩) |
| RED-SIGMAMIN-003 — A4 | CSolve complex linear solve for inverse iteration | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `CSolve` lines 95–121 (Gaussian elimination, partial pivoting) | sigma-min-receipt.json — 7 known systems exact (incl. pivot swap + complex + 3×3) |
| RED-SIGMAMIN-004 — A7 | Downstream Benner–Mitchell / criss-cross consumers revalidated with fixed SigmaMin | DISCHARGED with OPEN follow-up (verified by test) | `research/red-functor/operators/red_functor.bqn`, `_CrissCrossBLO`, `_LevelSetFlow`, `RedSealManifest`, `_DelayNL` (all re-run; `_BennerMitchell` re-run) | sigma-min-receipt.json — A7 before/after: CrissCross 2 → 2.099609375 (expect α_0.1=2.1); LevelSetFlow → ⟨2.0968,−0.025⟩ on σ_min=0.1 level set; RedSealManifest kreissLower 20 → 20.99609375; DelayNL 2.1713 → 2.2829; BM 1.70 → 1.675 (see OPEN below) |
| RED-SIGMAMIN-005 | `CDiv` parsed as monadic `CMul`, errored on any call | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `CDiv` line 51 (parenthesised) | sigma-min-receipt.json — CSolve tests (which use CDiv) all exact |
| RED-SIGMAMIN-006 | `CHerm` negated the 2nd column instead of conjugating (real [[1,2],[3,4]] → [[1,−3],[2,−4]]; diag(2,1) → diag(2,−1)) and errored for n≠2 | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `CHerm` lines 62–74 (explicit element form) | sigma-min-receipt.json — CHerm equivalence: correct Hermitian transpose on 2×2 (×2 complex cases) and 3×3; note the old SigmaMin's Gram matrix was wrong on every non-diagonal/complex matrix, on top of returning σ_max |
| OPEN-BQN-BM-001 | `_BennerMitchell` one-step loop fixed: Step now iterates in a fixed-count loop (100 steps, converged flag in the state, no-op after convergence); stops when \|F(c)\| < tol or the bracket is narrower than tol; collapses the bracket to the converged point so the returned value IS that point, not a midpoint; non-convergence after 100 steps fails loudly by assertion instead of silently returning a wrong value. Also fixed the tiny-denominator fallback sign (was the NEGATIVE midpoint). Closes the RED-SIGMAMIN-004 open follow-up. | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `_BennerMitchell` (fixed loop + endpoint-root shortcut + bracket assertion) | bm-fix-test-body.bqn / bm-fix-test-repo.out — A7 main case 1.75 EXACT (\|err\|=0, was 1.675), F(root)=0; 8 matrix-class cases PASS (singular, zero, nonnormal ×2, complex ×2, rotation, diag 3×3); fallback probe +1.8 PASS; A7 suite re-run: CrissCross 2.099609375 → 2.1 exact, RedSeal kreissLower 20.99609375 → 21 exact, DelayNL 2.2829 → 2.3543 (its CrissCross predictor on diag(4,2) was 4.75, now 4.1 exact); A6 re-run 23 PASS, 0 FAIL |
| OPEN-BQN-BM-002 | `_BennerMitchell` bracketing sign convention determined, documented in the file header comment, and tested: a bracket [lo,hi] is VALID iff F(lo)·F(hi) ≤ 0 (opposite signs, or an exact-zero endpoint); EITHER orientation is accepted — canonical A7 orientation is DECREASING, F(lo) > 0 > F(hi), and the opposite F(lo) < 0 < F(hi) is equally valid; the update is orientation-independent (new bracket is the half whose endpoint value has the OPPOSITE sign to F(c)); a bracket with the SAME nonzero sign at both ends contains no sign-change root and is REJECTED by assertion; an endpoint that is already a root (\|F\| < tol) is returned immediately. | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `_BennerMitchell` header comment + bracket assertion | bm-fix-test-body.bqn / bm-fix-test-repo.out — (a) root at lower bound ⟨1.75,2⟩ → 1.75 exact; (b) root at upper bound ⟨1.6,1.75⟩ → 1.75 exact; (c) interior ⟨1.6,2⟩ → 1.75 exact; opposite orientation ⟨2,2.5⟩ → 2.25 exact; bm-noroot-test-body.bqn — (d) no-root ⟨1.6,1.7⟩, ⟨1.9,1.95⟩, ⟨2.6,3⟩ all REJECTED, CBQN exit 1, Assertion error at the bracket check |
| OPEN-BQN-CHERM-001 | `HamiltonianPencil` and `RankOneGO` re-checked under the corrected `CHerm` (and fixed `SigmaMin`): all four pencil blocks match hand-computed literals on diag(2,1), diag(i,1), nonnormal [[0,2],[0,0]] (2×2) and diag(3,1,0.5) (3×3). Old-CHerm values reproduced for the record (BR block only: diag(2,1) +1 vs correct −1; diag(i,1) (−i,+1) vs (i,−1); nonnormal −0.5 vs +0.5; 3×3 old CHerm ERRORS). `RankOneGO` agrees exactly with a fresh independent re-implementation on every tested matrix; old-vs-new values differ (wrong yNext under old CHerm) as expected. NO fix to either consumer was needed. Notes: `HamiltonianPencil` returns a blocked (2n,n,4) array, not the file's (n,n,2) convention — pre-existing layout, no consumer reads it (`ham` is unused in `_CrissCrossBLO`), left unchanged. `RankOneGO` on degenerate diag(i,1) (σ1=σ2=1) converges slowly (residual 0.18 at 16 steps, shrinking ×0.2 per 16 steps to 0.0065 by step 64) — slow linear convergence, not a defect. | DISCHARGED (verified by test) | `research/red-functor/operators/red_functor.bqn`, `HamiltonianPencil`, `RankOneGO` (re-checked, not modified) | cherm-recheck-body.bqn / cherm-recheck-repo.out — 21 PASS, 0 FAIL under corrected CHerm vs 18 PASS, 3 FAIL under old CHerm (exactly the 3 BR blocks); cherm-recheck-3x3-body.bqn / cherm-recheck-3x3-repo.out — 4 PASS under corrected CHerm, old CHerm errors |

## Open

| Obligation ID | Description | Blocker / note |
|---|---|---|
| RED-CONTINUOUS-CIRCUIT — A10 | Continuous circuit state (v, i) / Verilog-A circuit admits the reference-functor representation | OPEN (not attempted, per task). Separate refinement obligation stated in `RedReferenceFunctor.lean` header and §"Concrete instance". No formal obligation ID for it was found in `research/red-functor/proof-debt/PROOF-DEBT-LEDGER.md` (the ledger lists the codec as APD64 root 6 and functor transport as root 3). |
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
- A11 (Lyapunov stability) is proved from A8 + A9 only: interval energy
  conservation by the mean value theorem, a positive energy gap on the
  compact sphere of radius r (minimum attained), continuity of H at the
  equilibrium, and the intermediate value theorem on t ↦ dist(x(t), x*).
  No existence or global-solution assumption is made; the statement
  quantifies over every qualifying trajectory on any interval. NOT
  claimed: asymptotic stability (false for this conservative system),
  existence/uniqueness of solutions, anything at the zero state.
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

- Discharged in this program: 16 (7 Lean PROVED + 9 BQN verified-by-test). The RED-SIGMAMIN-004 open follow-up (BM-001/BM-002) is closed; see the BM-001/BM-002 rows above.
- Open: 2 (continuous circuit, zero state by design).
