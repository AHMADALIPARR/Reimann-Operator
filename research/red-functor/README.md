<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# RED Functor — Reverse Entropic Duality and Spectral Defect Architecture

Research program. See `ADR-RED-Functor.md` (merged to main as PR #25) for the
full proposal. This directory is the isolated research workspace; it does not
touch the production release.

## Canonical source artifact

`source/zeta_unfold_node.va` — the Verilog-A `zeta_unfold_node` circuit,
preserved verbatim as the original research input. SHA-256:
`285d47e712631df999ee86906092a4efcf01690878c6a3d6bee63acdbeb51ad0`.
Do not silently repair this source. Any corrected or dimensionally normalized
model must exist as a separately identified derivative artifact.

## Layout (per ADR §16)

| Directory | Contents |
|---|---|
| `source/` | Canonical circuit artifact (`zeta_unfold_node.va`). |
| `semantics/` | Circuit semantic extraction (graph, equations, DAE/ODE classification). |
| `tokens/` | Token algebra and the involution ι. |
| `polynomial/` | Polynomial representation and grading Γ² = I. |
| `category/` | Forward functor CIRCUIT → SYMBOLIC_ARRAY; RED contravariant functor. |
| `grading/` | Grading, phase, and adjoint structure. |
| `operators/` | Pseudospectral abscissa & functorial operator suite (this drop). |
| `spectral-defect/` | Spectral defect operators (D_normal, D_unitary, D_kernel, D_image). |
| `imaginary-time/` | Imaginary-time / Möbius-graded Z_B and Z_RED. |
| `arithmetic/` | CRT / residue duality (reuses UORW). |
| `manifests/` | Sealed evidence manifests (SEAL chain). |
| `counterexamples/` | Negative controls and refuted claims. |

## Top-level documents

- `RED-EQUILIBRIUM-INVESTIGATION.md` — equilibria of the validated
  governing equations: (0, 0) is nonregular (singular, excluded by
  design); (±29.347340269379632 V, 0) are regular centers.

## operators/ — the pseudospectral abscissa suite

Three mirrors of the same operator suite, for the linearised zeta-unfold
Jacobians A = DT(x0) and discretised transfer operators:

| File | Language | Status |
|---|---|---|
| `RedFunctorOps.def` / `RedFunctorOps.mod` | ISO Modula-2 | Compiles clean under gm2 13.3.0 (`gm2 -c`, exit 0). One minimal compile repair: gm2 `LongMath` does not export `abs`; the three uses call the built-in `ABS`. |
| `RED_Functor_Operators.thy` | Isabelle2026 / HOL | Builds clean (`isabelle build`, session `RED_Functor` on `HOL`, exit 0). Formalises ε-pseudospectrum, α_ε(A), Byers' lemma, Benner–Mitchell, Guglielmi–Overton, level-set flow, Arnoldi/subspace, delay/nonlinear predictor-corrector, and the sealed manifest. |
| `red_functor.bqn` | BQN | Not verified locally — no BQN interpreter installed on this host. |

The suite covers: Hamiltonian pencil / criss-cross (BLO03) with
Benner–Mitchell safeguarded secant search; Guglielmi–Overton rank-one
iteration; level-set projected gradient flow; Arnoldi and subspace
acceleration (Krylov / Lu); delay and nonlinear eigenvalue
predictor-corrector; and the sealed `EvidenceManifest` with
`noZetaInference = TRUE` / `rem_no_zeta_correspondence = True`.

**No zeta inference.** The manifest is sealed with an explicit
no-zeta-correspondence flag. Nothing in this suite draws a conclusion about
ζ(s) or the Riemann hypothesis. See ADR §9 and §15.

## Language note

ADR §16 lists the program languages as Verilog-A, Lean 4, Modula-2, Haskell,
K/Klong, Fortran, Prolog, Clingo, OpenQASM, OWL, C23. The Isabelle/HOL theory
and the BQN file in `operators/` were dropped by the author for this suite;
they are integrated as dropped, and whether §16 is amended to name them is
an open question for the author.

## Evidence or Silence

No claim in this directory is a result until it is measured: a real build,
a real run, a real proof check, or a sealed manifest. Unverified material is
labelled as such.
