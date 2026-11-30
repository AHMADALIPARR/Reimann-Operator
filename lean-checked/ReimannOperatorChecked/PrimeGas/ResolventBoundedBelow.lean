-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- Gate 8 resolvent argument (v1.1.0 proof-debt closure).
--
-- Pursues the documented resolvent argument for the legacy
-- `self_adjoint_spectrum_is_real` obligation
-- (`lean/RiemannDiracOperator.lean`, sorry at line 99).
--
-- The legacy operator D is BOUNDED (`D : H →L[ℂ] H`), so the
-- resolvent argument for bounded self-adjoint operators applies.
-- This is explicitly distinguished from the unbounded case (Gate 3),
-- where the operator has a specified domain and the resolvent
-- argument needs the domain machinery.
--
-- Resolvent argument for nonreal λ = a + ib (b ≠ 0):
--   ‖(D - λI)u‖² = ‖(D - aI)u‖² + b²‖u‖²      (norm identity)
--   ⟹ ‖(D - λI)u‖ ≥ |b|·‖u‖                    (bounded below)
--   ⟹ D - λI injective, closed range
--   ⟹ range(D - λI)ᗮ = ker(D - λ̄I) = {0}      (orthogonal complement)
--   ⟹ D - λI surjective, hence bijective
--   ⟹ λ ∉ Spectrum D, so every λ ∈ Spectrum D is real.
--
-- This module proves the norm identity and bounded-below property.
-- Closed range, orthogonal complement, surjectivity, and bounded
-- inverse are pursued after the norm identity; if Mathlib lacks the
-- needed infrastructure for a step, that step is registered here
-- (not assumed, not papered over).

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Normed.Operator.NormedSpace

open ComplexConjugate

namespace ReimannOperatorChecked
namespace PrimeGas
namespace ResolventBoundedBelow

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-- The inner product ⟨Au, u⟩ is real when A is self-adjoint.
    (⟨Au,u⟩ = ⟨u,Au⟩ by self-adjointness, and ⟨u,Au⟩ = conj ⟨Au,u⟩.) -/
theorem inner_self_adjoint_real {A : H →L[ℂ] H}
    (h_sa : ∀ u v, inner ℂ (A u) v = inner ℂ u (A v)) (u : H) :
    (inner ℂ (A u) u).im = 0 := by
  have h1 : inner ℂ (A u) u = inner ℂ u (A u) := h_sa u u
  have h2 : inner ℂ u (A u) = conj (inner ℂ (A u) u) := by
    rw [inner_conj_symm]
  rw [h2] at h1
  -- z = conj z ⟹ z.im = 0
  have := Complex.conj_eq_iff_im.mp h1.symm
  exact this

/-- The operator D - aI (a real) is self-adjoint when D is. -/
theorem sub_real_smul_self_adjoint {D : H →L[ℂ] H}
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v)) (a : ℝ) :
    ∀ u v, inner ℂ ((D - (a : ℂ) • (1 : H →L[ℂ] H)) u) v =
      inner ℂ u ((D - (a : ℂ) • (1 : H →L[ℂ] H)) v) := by
  intro u v
  simp only [sub_apply, smul_apply, one_apply_eq_self]
  rw [inner_sub_left, inner_sub_right, h_sa u v, inner_smul_left,
    inner_smul_right, Complex.conj_ofReal]

/-- The norm identity: for D self-adjoint, λ = a + ib,
    ‖(D - λI)u‖² = ‖(D - aI)u‖² + b²‖u‖². -/
theorem norm_identity {D : H →L[ℂ] H}
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (u : H) :
    ‖(D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) u‖ ^ 2 =
      ‖(D - (a : ℂ) • (1 : H →L[ℂ] H)) u‖ ^ 2 + b ^ 2 * ‖u‖ ^ 2 := by
  -- Write (D - λI)u = (D - aI)u - (b*I)•u, then expand ‖X - Y‖².
  set B : H →L[ℂ] H := D - (a : ℂ) • (1 : H →L[ℂ] H) with hB
  set X : H := B u with hX
  set Y : H := (b * Complex.I : ℂ) • u with hY
  have hDecomp : (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) u = X - Y := by
    simp only [hX, hY, hB, sub_apply, smul_apply, one_apply_eq_self]
    -- λ = a + b*I as a complex scalar; (a + b*I)•u = a•u + (b*I)•u.
    have hlam : (a + b * Complex.I : ℂ) • u = (a : ℂ) • u + (b * Complex.I : ℂ) • u := by
      rw [add_smul]
    rw [hlam]
    abel
  rw [hDecomp]
  -- ‖X - Y‖² = ‖X‖² - 2 Re⟪X,Y⟫ + ‖Y‖²; show Re⟪X,Y⟫ = 0 and ‖Y‖² = b²‖u‖².
  have hB_sa : ∀ w v, inner ℂ (B w) v = inner ℂ w (B v) :=
    sub_real_smul_self_adjoint h_sa a
  have hXreal : (inner ℂ X u).im = 0 := inner_self_adjoint_real hB_sa u
  have hXY : inner ℂ X Y = (b * Complex.I : ℂ) * inner ℂ X u := by
    rw [hY, inner_smul_right]
  have hRe : (inner ℂ X Y).re = 0 := by
    rw [hXY]
    -- Re((b*I) * z) where z.im = 0: z = ↑z.re, so (b*I)*↑z.re has re = 0.
    have hz : inner ℂ X u = ((inner ℂ X u).re : ℂ) := by
      apply Complex.ext
      · simp
      · simp [hXreal]
    rw [hz]
    simp [Complex.mul_re, Complex.mul_im]
  have hYnorm : ‖Y‖ ^ 2 = b ^ 2 * ‖u‖ ^ 2 := by
    rw [hY, norm_smul]
    have hnorm : ‖(b * Complex.I : ℂ)‖ = |b| := by
      rw [norm_mul]
      simp
    rw [hnorm, mul_pow, sq_abs]
  -- Expand ‖X - Y‖² via the inner product.
  have hRe' : RCLike.re (inner ℂ X Y) = 0 := hRe
  rw [norm_sub_sq (𝕜 := ℂ) X Y, hRe', hYnorm]
  ring

/-- Bounded below: for nonreal λ = a + ib (b ≠ 0), D - λI is
    bounded below by |b|: ‖(D - λI)u‖ ≥ |b|·‖u‖. -/
theorem bounded_below_of_nonreal {D : H →L[ℂ] H}
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (_hb : b ≠ 0) (u : H) :
    |b| * ‖u‖ ≤ ‖(D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) u‖ := by
  -- From the norm identity: ‖(D-λI)u‖² = ‖(D-aI)u‖² + b²‖u‖² ≥ b²‖u‖².
  -- Take square roots: ‖(D-λI)u‖ ≥ |b|·‖u‖.
  have hident := norm_identity h_sa a b u
  have hge : b ^ 2 * ‖u‖ ^ 2 ≤
      ‖(D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) u‖ ^ 2 := by
    rw [hident]
    have : 0 ≤ ‖(D - (a : ℂ) • (1 : H →L[ℂ] H)) u‖ ^ 2 := sq_nonneg _
    linarith
  have hsqrt : Real.sqrt (b ^ 2 * ‖u‖ ^ 2) ≤
      Real.sqrt (‖(D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) u‖ ^ 2) :=
    Real.sqrt_le_sqrt hge
  simp only [Real.sqrt_mul (sq_nonneg b), Real.sqrt_sq_eq_abs,
    abs_of_nonneg (norm_nonneg _)] at hsqrt
  exact hsqrt

/-!
## Remaining resolvent steps (registered)

From bounded-below, the remaining steps are:

- Injectivity: immediate from bounded-below (|b| > 0, so
  (D - λI)u = 0 ⟹ u = 0).
- Closed range: a bounded-below continuous linear map has closed
  range. Needs the Mathlib lemma for closed range of a bounded-below
  operator (or a direct completeness argument).
- Orthogonal complement: range(D - λI)ᗮ = ker((D - λI)*) where
  (D - λI)* = D - λ̄I (adjoint of a bounded operator; Mathlib has
  `ContinuousLinearMap.adjoint`). Since λ̄ is also nonreal, D - λ̄I
  is injective by bounded-below, so ker = {0}, hence the range is
  dense; combined with closed range, the range is everything.
- Surjectivity + bounded inverse: D - λI bijective ⟹ λ ∉ Spectrum D.
  The bounded inverse follows from the open mapping / bounded inverse
  theorem for a bijective bounded operator.

These steps are NOT assumed here. They are pursued after the norm
identity is established.
-/

end ResolventBoundedBelow
end PrimeGas
end ReimannOperatorChecked
