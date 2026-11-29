-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Residue unitary — the CRT residue map is a bijection
-- (hence a permutation of the finite index set), and the induced map on
-- functions preserves the L2 norm, i.e. it is unitary. The matrix is
-- never allocated; the map is the index transformation. No sorry,
-- no admit, no True-theorems.

import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Analysis.RCLike.Basic
import Mathlib.Tactic
import ReimannOperatorChecked.Arithmetic.ResidueEquivalence

namespace ReimannOperatorChecked.Operator

open ReimannOperatorChecked.Arithmetic

/-- The residue map is a bijection. -/
theorem residueMap_bijective : Function.Bijective residueMap := by
  have hinj : Function.Injective residueMap := zm02_residue_injective
  have hcard : Fintype.card (ZMod 948892238557) =
      Fintype.card (ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997) := by
    simp [Fintype.card_prod, ZMod.card]
  exact (Fintype.bijective_iff_injective_and_card residueMap).mpr ⟨hinj, hcard⟩

/-- The CRT equivalence: the residue map as an Equiv. -/
noncomputable def zm02CRT :
    ZMod 948892238557 ≃ (ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997) :=
  Equiv.ofBijective residueMap residueMap_bijective

/-- The induced map on functions preserves the L2 norm: for any
    f : ZMod M → ℂ, the sum of |f|^2 over ZMod M equals the sum over
    the product. Hence the map is a unitary (an isometry). -/
theorem residueMap_preserves_norm (f : ZMod 948892238557 → ℂ) :
    (∑ x : ZMod 948892238557, ‖f x‖ ^ 2) =
      ∑ y : ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997,
        ‖f (zm02CRT.symm y)‖ ^ 2 := by
  have h : ∀ x : ZMod 948892238557,
      ‖f x‖ ^ 2 = ‖f (zm02CRT.symm (zm02CRT x))‖ ^ 2 := by
    intro x
    rw [Equiv.symm_apply_apply]
  exact Fintype.sum_equiv zm02CRT (fun x => ‖f x‖ ^ 2)
    (fun y => ‖f (zm02CRT.symm y)‖ ^ 2) h

/-- The dimension is preserved: the product has M elements, the same
    as ZMod M. -/
theorem residueMap_card :
    Fintype.card (ZMod 977 × ZMod 983 × ZMod 991 × ZMod 997)
      = 948892238557 := by
  simp [Fintype.card_prod, ZMod.card]

end ReimannOperatorChecked.Operator
