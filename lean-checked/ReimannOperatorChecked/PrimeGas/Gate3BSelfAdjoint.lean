-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- Gate 3B — G3-BRIDGE-001: the maximal-domain diagonal Hamiltonian is self-adjoint.
--
-- H e_n = log(n+1) e_n on ℓ²(ℕ, ℂ), with maximal domain
--   HDomain = {ψ | ∑ log(n+1)² ‖ψ n‖² < ∞}
-- (built in Gate3BDiagonal.lean as `HDomain` / `hamLinear`).
--
-- Formulation: Mathlib's `LinearPMap` (unbounded operator) with its Hilbert-space
-- adjoint `LinearPMap.adjoint` (notation `T†`) and `IsSelfAdjoint` for the
-- `Star (E →ₗ.[𝕜] E)` instance `star T = T†`, i.e. `IsSelfAdjoint ham ↔ ham† = ham`.
-- `ham† = ham` is equality of partial linear maps: same domain, same values.
--
-- Proved here (kernel-checked, standard axioms only):
--   DOMAIN_DENSITY:        finitely supported sequences lie in HDomain and are dense,
--                          hence HDomain is dense in ℓ².
--   ADJOINT_DOMAIN:        dom H† = HDomain (explicitly).
--   HAMILTONIAN_SELF_ADJOINTNESS (G3-BRIDGE-001): H† = H, i.e. IsSelfAdjoint H.
--   HAMILTONIAN_CLOSEDNESS: the graph of H is closed in ℓ² × ℓ².

import Mathlib.Analysis.InnerProductSpace.LinearPMap
import ReimannOperatorChecked.PrimeGas.Gate3BDiagonal

open scoped BigOperators ENNReal ComplexConjugate
open Filter Topology LinearPMap

namespace ReimannOperatorChecked
namespace PrimeGas
namespace Gate3B

/-! ## The Hamiltonian as an unbounded operator -/

/-- The diagonal Hamiltonian `H e_n = log(n+1) e_n` as a partially defined linear
operator on ℓ² with the maximal domain `HDomain`. -/
noncomputable def ham : L2Nat →ₗ.[ℂ] L2Nat := ⟨HDomain, hamLinear⟩

theorem ham_domain : ham.domain = HDomain := rfl

theorem ham_apply (ψ : ham.domain) (n : ℕ) :
    ham ψ n = (diagEnergy n : ℂ) * (ψ : L2Nat) n := rfl

/-! ## DOMAIN_DENSITY -/

/-- The finitely supported sequences: the linear span of the standard basis `e_n`. -/
noncomputable def finSupp : Submodule ℂ L2Nat :=
  Submodule.span ℂ (Set.range fun n : ℕ => lp.single 2 n (1 : ℂ))

/-- Every basis vector `c • e_n` lies in the maximal domain. -/
theorem single_mem_HDomain (n : ℕ) (c : ℂ) : lp.single 2 n c ∈ HDomain := by
  show Summable fun k => (diagEnergy k) ^ 2 * ‖(lp.single 2 n c : L2Nat) k‖ ^ 2
  apply summable_of_ne_finset_zero (s := {n})
  intro k hk
  rw [Finset.mem_singleton] at hk
  simp [hk]

/-- Finitely supported sequences lie in the maximal domain. -/
theorem finSupp_le_HDomain : finSupp ≤ HDomain := by
  rw [finSupp, Submodule.span_le]
  rintro _ ⟨n, rfl⟩
  exact single_mem_HDomain n 1

/-- Finitely supported sequences are dense in ℓ². -/
theorem finSupp_dense : Dense (finSupp : Set L2Nat) := by
  intro f
  have hsum : HasSum (fun i : ℕ => lp.single 2 i (f i)) f :=
    lp.hasSum_single ENNReal.ofNat_ne_top f
  refine mem_closure_of_tendsto hsum (Eventually.of_forall fun s => ?_)
  refine Submodule.sum_mem _ fun i _ => ?_
  have h : (lp.single 2 i (f i) : L2Nat) = f i • (lp.single 2 i (1 : ℂ) : L2Nat) := by
    rw [← lp.single_smul, smul_eq_mul, mul_one]
  rw [h]
  exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨i, rfl⟩)

/-- DOMAIN_DENSITY: the maximal domain of H is dense in ℓ². -/
theorem HDomain_dense : Dense (HDomain : Set L2Nat) :=
  finSupp_dense.mono finSupp_le_HDomain

theorem ham_domain_dense : Dense (ham.domain : Set L2Nat) := HDomain_dense

/-! ## Symmetry as a formal adjoint, and the adjoint domain -/

/-- H is a formal adjoint of itself (symmetry, from `ham_symmetric`). -/
theorem ham_isFormalAdjoint : ham.IsFormalAdjoint ham := fun x y => ham_symmetric x y

/-- H ≤ H†. -/
theorem ham_le_adjoint : ham ≤ ham† :=
  ham_isFormalAdjoint.le_adjoint ham_domain_dense

/-- H acts on a basis vector by `H e_n = log(n+1) e_n`. -/
theorem ham_single (n : ℕ) :
    ham ⟨lp.single 2 n (1 : ℂ), single_mem_HDomain n 1⟩
      = lp.single 2 n (diagEnergy n : ℂ) := by
  ext k
  rw [ham_apply]
  show (diagEnergy k : ℂ) * (lp.single 2 n (1 : ℂ) : L2Nat) k
      = (lp.single 2 n (diagEnergy n : ℂ) : L2Nat) k
  by_cases hk : k = n
  · subst hk
    rw [lp.single_apply_self, lp.single_apply_self, mul_one]
  · rw [lp.single_apply_ne 2 n _ hk, lp.single_apply_ne 2 n _ hk, mul_zero]

/-- Coordinates of the adjoint: `(H† y)_n = log(n+1) · y_n`. -/
theorem ham_adjoint_apply_coord (y : ham†.domain) (n : ℕ) :
    (ham† y : L2Nat) n = (diagEnergy n : ℂ) * (y : L2Nat) n := by
  have h := adjoint_isFormalAdjoint ham_domain_dense y
    ⟨lp.single 2 n (1 : ℂ), single_mem_HDomain n 1⟩
  rw [ham_single] at h
  change inner ℂ (ham† y) (lp.single 2 n (1 : ℂ))
      = inner ℂ (y : L2Nat) (lp.single 2 n (diagEnergy n : ℂ)) at h
  rw [lp.inner_single_right, lp.inner_single_right] at h
  simp only [RCLike.inner_apply] at h
  -- h : conj ((H† y) n) = E * conj (y n)  (in some order)
  have h' := congrArg (starRingEnd ℂ) h
  simp only [map_mul, Complex.conj_conj, Complex.conj_ofReal] at h'
  simpa using h'

/-- ADJOINT_DOMAIN: the domain of H† is contained in the maximal domain. -/
theorem ham_adjoint_domain_le : ham†.domain ≤ HDomain := by
  intro y hy
  show Summable fun n => (diagEnergy n) ^ 2 * ‖y n‖ ^ 2
  have hz := L2Nat_summable_norm_sq (ham† ⟨y, hy⟩)
  refine hz.congr fun n => ?_
  rw [ham_adjoint_apply_coord ⟨y, hy⟩ n, norm_mul, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (diagEnergy_nonneg n), Real.rpow_two, mul_pow]

/-- ADJOINT_DOMAIN: dom H† = HDomain, the maximal domain. -/
theorem ham_adjoint_domain : ham†.domain = HDomain :=
  le_antisymm ham_adjoint_domain_le ham_le_adjoint.1

/-- Explicit description: `y ∈ dom H† ↔ ∑ log(n+1)² ‖y n‖² < ∞`. -/
theorem mem_ham_adjoint_domain_iff (y : L2Nat) :
    y ∈ ham†.domain ↔ Summable fun n => (diagEnergy n) ^ 2 * ‖y n‖ ^ 2 := by
  rw [ham_adjoint_domain]
  rfl

/-! ## G3-BRIDGE-001: self-adjointness, and closedness -/

/-- H† = H as partial linear maps (same domain, same values). -/
theorem ham_adjoint_eq : ham† = ham :=
  (eq_of_le_of_domain_eq ham_le_adjoint ham_adjoint_domain.symm).symm

/-- HAMILTONIAN_SELF_ADJOINTNESS (G3-BRIDGE-001): the maximal-domain diagonal
Hamiltonian is self-adjoint. -/
theorem ham_isSelfAdjoint : IsSelfAdjoint ham :=
  isSelfAdjoint_def.mpr ham_adjoint_eq

/-- HAMILTONIAN_CLOSEDNESS: H is a closed operator. -/
theorem ham_isClosed : ham.IsClosed :=
  ham_isSelfAdjoint.isClosed

/-- HAMILTONIAN_CLOSEDNESS (graph form): the graph of H is closed in ℓ² × ℓ². -/
theorem ham_graph_isClosed : IsClosed (ham.graph : Set (L2Nat × L2Nat)) :=
  ham_isClosed

end Gate3B
end PrimeGas
end ReimannOperatorChecked

/-! ## Axiom audit (G3-BRIDGE-001) -/

#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.finSupp_le_HDomain
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.finSupp_dense
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.HDomain_dense
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_adjoint_apply_coord
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_adjoint_domain
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.mem_ham_adjoint_domain_iff
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_adjoint_eq
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_isSelfAdjoint
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_isClosed
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_graph_isClosed
