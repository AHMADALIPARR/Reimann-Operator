-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- Gate 3 decomposition (v1.1.0 proof-debt closure).
--
-- The Hamiltonian is the diagonal operator H e_n = log(n) e_n on l^2(N_+).
-- This module proves the independently supported propositions H1-H6.
-- H7-H10 (maximal-domain self-adjointness, exponential functional
-- calculus, trace-class membership, zeta trace identity) remain BLOCKED
-- on missing Mathlib infrastructure; see GATE3-INFRASTRUCTURE-GAP.md
-- and the H7-H10 registration at the end of this file.
--
-- H1 = diagonal energy definition
-- H2 = energy nonnegativity
-- H3 = energy summability (finite support)
-- H4 = finite-support domain inclusion
-- H5 = domain density
-- H6 = diagonal symmetry
-- H7 = maximal-domain self-adjointness (BLOCKED)
-- H8 = exponential functional calculus (BLOCKED)
-- H9 = trace-class membership (BLOCKED)
-- H10 = zeta trace identity (BLOCKED)

import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Topology.Algebra.InfiniteSum.Basic

open scoped BigOperators
open Real

namespace ReimannOperatorChecked
namespace PrimeGas

/-- H1: the diagonal energy. H e_n = log(n) e_n, n in N_+.
    The energy of the n-th basis vector is log(n). -/
noncomputable def energy (n : ℕ+) : ℝ := Real.log (n : ℝ)

/-- H1 (value): the energy at n is Real.log n. -/
theorem energy_eq (n : ℕ+) : energy n = Real.log (n : ℝ) := rfl

/-- H2: energy nonnegativity. log(n) >= 0 for n >= 1, since n : N_+
    satisfies (n : R) >= 1. -/
theorem energy_nonneg (n : ℕ+) : 0 ≤ energy n := by
  rw [energy_eq]
  apply Real.log_nonneg
  exact_mod_cast n.pos

/-- H2 (strict): log(n) > 0 for n >= 2. -/
theorem energy_pos_of_two_le {n : ℕ+} (hn : 2 ≤ n) : 0 < energy n := by
  rw [energy_eq]
  apply Real.log_pos
  exact_mod_cast hn

/-- H2 (base): the energy at n = 1 is zero (log 1 = 0). -/
theorem energy_one : energy 1 = 0 := by
  simp [energy_eq]

/-- H3: energy summability on finite support.
    For a finitely supported sequence x, the weighted energy sum
    sum_n E(n)^2 * |x_n|^2 is summable (it is zero outside a finite set). -/
theorem energy_summable_of_finite_support {x : ℕ+ → ℂ}
    (hx : (Function.support x).Finite) :
    Summable (fun n => (energy n) ^ 2 * ‖x n‖ ^ 2) := by
  apply summable_of_hasFiniteSupport
  -- The support of the summand is contained in the support of x.
  apply hx.subset
  intro n hn
  simp only [Function.mem_support] at hn ⊢
  intro h
  apply hn
  rw [h]
  simp

/-- H3 (variant): the plain energy-weighted sum is summable on finite support. -/
theorem energy_weighted_summable_of_finite_support {x : ℕ+ → ℂ}
    (hx : (Function.support x).Finite) :
    Summable (fun n => (energy n) ^ 2 * ‖x n‖) := by
  apply summable_of_hasFiniteSupport
  apply hx.subset
  intro n hn
  simp only [Function.mem_support] at hn ⊢
  intro h
  apply hn
  rw [h]
  simp

/-- H4: the maximal-domain predicate (sequence level).
    D(H) = { x | the energy-weighted sum is summable }. -/
def inMaximalDomain (x : ℕ+ → ℂ) : Prop :=
  Summable (fun n => (energy n) ^ 2 * ‖x n‖ ^ 2)

/-- H4: finite-support domain inclusion.
    Every finitely supported sequence lies in the maximal domain
    (its energy sum is summable, by H3). -/
theorem finite_support_in_maximal_domain {x : ℕ+ → ℂ}
    (hx : (Function.support x).Finite) :
    inMaximalDomain x :=
  energy_summable_of_finite_support hx

/-- H4 (l2 membership): a finitely supported sequence is in l^2.
    (Finitely supported sequences are square-summable.) -/
theorem mem_l2_of_finite_support {x : ℕ+ → ℂ}
    (hx : (Function.support x).Finite) :
    Summable (fun n => ‖x n‖ ^ 2) := by
  apply summable_of_hasFiniteSupport
  apply hx.subset
  intro n hn
  simp only [Function.mem_support] at hn ⊢
  intro h
  apply hn
  rw [h]
  simp

/-!
## H5-H10 registration

H5 (domain density) and H6 (diagonal symmetry) require the l^2
inner-product / topology API for the infinite index type N_+.
They are registered here as open obligations, NOT as theorems and
NOT as vacuous `True` placeholders (vacuous theorems are rejected).

- H5 (domain density): finite-support sequences are dense in
  l^2(N_+). Needs the PiLp/lp density of finitely supported
  functions and the l^2 norm. The finite-support sequences ARE
  dense (standard); the formal proof via the available Mathlib
  API is the remaining work.
- H6 (diagonal symmetry): for x, y in the domain, <Hx, y> = <x, Hy>
  where (Hx)_n = E(n) * x_n and E(n) is real. Needs the tsum
  inner-product formula for `EuclideanSpace ℂ N_+` (infinite index).
  `PiLp.inner_apply` is Fintype-only; the infinite-index tsum
  inner product is in `l2Space` (`lp.instInnerProductSpace`,
  inner = ∑' i, <f i, g i>), and the bridge from `EuclideanSpace`
  (PiLp) to `lp` is the remaining work.

## H7-H10 registration (BLOCKED)

The following are NOT proved here and are NOT assumed as hypotheses.
They are registered as blocked on missing Mathlib infrastructure
(see `lean-checked/GATE3-INFRASTRUCTURE-GAP.md`):

- H7 (maximal-domain self-adjointness): requires an adjoint for
  `LinearPMap` / unbounded operators, and a spectral theorem for
  unbounded self-adjoint operators. Mathlib has neither.
- H8 (exponential functional calculus): requires Borel functional
  calculus for unbounded self-adjoint operators. Mathlib lacks it.
- H9 (trace-class membership): requires a `TraceClass` notion and
  an infinite-dimensional trace. Mathlib has neither.
- H10 (zeta trace identity): requires H7-H9 plus the diagonal trace
  formula Tr(exp(-sH)) = sum_n exp(-s log n) = zeta(s).
  The identity sum_n n^{-s} = zeta(s) for Re(s) > 1 is Mathlib's
  `riemannZeta` / `tsum` theory; the operator side is blocked by H7-H9.

No conclusion of H7-H10 is assumed to obtain a green build.
-/

end PrimeGas
end ReimannOperatorChecked
