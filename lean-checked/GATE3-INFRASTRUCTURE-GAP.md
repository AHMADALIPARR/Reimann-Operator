<!-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0 -->
<!-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab -->

# Gate 3 — Infrastructure Gap (BLOCKED, registered precisely)

**Gate:** v1.1.0 Gate 3 — Hamiltonian trace identity (Lean).
**Claim to prove:** On ℓ²(ℕ₊), let H eₙ = log(n) eₙ (maximal domain).
Then H is densely defined, self-adjoint, positive, exp(−sH) is bounded
and trace-class for s > 1, and Tr(exp(−sH)) = ζ(s).

**Verdict:** BLOCKED on missing Mathlib infrastructure. Do not weaken the
claim. This document isolates the exact missing pieces, per the Gate 3
specification ("If Mathlib lacks infrastructure, isolate exact missing
lemmas, do not weaken").

## What Mathlib HAS (verified against the pinned Mathlib v4.34.0-rc1)

| Piece | Location | Status |
|---|---|---|
| ℓ² space | `EuclideanSpace 𝕜 ι` (`PiLp 2`, `Mathlib/Analysis/InnerProductSpace/PiL2.lean:113`) | Available. ℓ²(ℕ₊) is `EuclideanSpace ℂ ℕ₊`. |
| Orthonormal bases | `OrthonormalBasis` | Available. |
| Trace of a linear map (finite-dim) | `LinearMap.trace_eq_sum_inner`, `IsSymmetric.trace_eq_sum_eigenvalues` (`Mathlib/Analysis/InnerProductSpace/Trace.lean`) | Available, but only for `LinearMap` (algebraic) — `LinearMap.trace` is a finite-dimensional notion. |
| Bounded-operator adjoint | `ContinuousLinearMap.adjoint` (`Mathlib/Analysis/InnerProductSpace/Adjoint.lean`) | Available, bounded operators only. |
| Algebraic adjoint | `LinearMap.adjoint` | Available, finite-dimensional / algebraic setting. |
| Partially-defined linear maps | `LinearPMap` (`Mathlib/Analysis/InnerProductSpace/LinearPMap.lean`) | Available as a notion, but no adjoint or spectral theory for it. |
| Self-adjoint (bounded) | `IsSelfAdjoint` (C*-algebra setting) | Available, bounded operators only. |
| riemannZeta | `riemannZeta` | Available (used in Gate 2). |

## What Mathlib LACKS (the exact missing pieces)

1. **Unbounded self-adjoint operators.** There is no adjoint for
   `LinearPMap`, no definition of self-adjointness for an unbounded
   operator, and no spectral theorem for unbounded self-adjoint operators.
   H is unbounded (eigenvalues log(n) → ∞), so the bounded-operator
   theory (`ContinuousLinearMap.adjoint`, `IsSelfAdjoint`) does not apply.
2. **Diagonal operators on ℓ².** No constructor for a diagonal operator
   from an eigenvalue sequence, no maximal-domain characterization
   ({x : ∑ |λₙ|²|xₙ|² < ∞}), no density of the domain.
3. **Functional calculus for unbounded self-adjoint operators.**
   exp(−sH) as a bounded operator requires the Borel functional calculus
   for unbounded self-adjoint operators. Not in Mathlib.
4. **Trace-class operators.** There is no `TraceClass` operator class, no
   trace for infinite-dimensional operators, and no theorem that the
   trace of a diagonal operator equals the sum of its eigenvalues in the
   trace-class setting. `LinearMap.trace` is finite-dimensional.
5. **Trace of exp(−sH).** Consequences of (1)–(4): there is no path in
   Mathlib from H to Tr(exp(−sH)) = ζ(s) without building (1)–(4).

## What would be needed to unblock Gate 3

A research-level formalization, in order:

1. Adjoint and self-adjointness for `LinearPMap` (unbounded operators),
   including the maximal-domain diagonal operator and its density.
2. Borel functional calculus for unbounded self-adjoint operators
   (at least for exp(−s·) on the positive half-line).
3. A trace-class operator class with a trace, and the diagonal trace
   formula (trace = sum of eigenvalues, with summability).
4. Only then: Tr(exp(−sH)) = ∑ₙ n^(−s) = ζ(s).

## Scope note

This is not a gap that can be closed by a local lemma or a workaround.
Building (1)–(3) is a substantial formalization effort in its own right.
Gate 3 is therefore registered as BLOCKED (infrastructure), not as
failed, and not weakened. The Gate 2 results (truncation bounds,
riemannZeta bridge) do not depend on Gate 3 and are unaffected.

**Recorded:** 2026-11-29. Pinned Mathlib v4.34.0-rc1 (rev de5ce8a9).

## Update 2026-11-30: G3-BRIDGE-001 closed

Items (1) and (2) above are closed for the diagonal Hamiltonian
H e_n = log(n+1) e_n. The pinned Mathlib (v4.34.0-rc1) does provide
`LinearPMap.adjoint` (`T†`), `IsSelfAdjoint` for `E →ₗ.[𝕜] E` via
`star T = T†`, and `IsSelfAdjoint.isClosed`; the statement in (1) that
there is no adjoint for `LinearPMap` is out of date.

`lean-checked/ReimannOperatorChecked/PrimeGas/Gate3BSelfAdjoint.lean`
(imports Gate3BDiagonal; zero sorry; `#print axioms` = propext,
Classical.choice, Quot.sound) proves, for `ham := ⟨HDomain, hamLinear⟩`:

| Field | Theorem |
|---|---|
| DOMAIN_DENSITY | `finSupp_le_HDomain`, `finSupp_dense`, `HDomain_dense` |
| ADJOINT_DOMAIN | `ham_adjoint_domain : ham†.domain = HDomain`, `mem_ham_adjoint_domain_iff` |
| HAMILTONIAN_SELF_ADJOINTNESS (G3-BRIDGE-001) | `ham_adjoint_eq : ham† = ham`, `ham_isSelfAdjoint : IsSelfAdjoint ham` |
| HAMILTONIAN_CLOSEDNESS | `ham_isClosed`, `ham_graph_isClosed` |

Still open: items (3)–(5) (G3-BRIDGE-002..004), tracked separately.
Gate 3 as a whole stays BLOCKED until those close.
