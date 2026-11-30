-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- Gate 8 resolvent argument (v1.1.0 proof-debt closure).
--
-- Pursues the documented resolvent argument for the legacy
-- `self_adjoint_spectrum_is_real` obligation
-- (`lean/RiemannDiracOperator.lean`, incomplete at line 99).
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
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Orthogonal
import Mathlib.Analysis.InnerProductSpace.Projection.Submodule
import Mathlib.Analysis.Normed.Operator.Banach
import Mathlib.Analysis.Normed.Operator.NormedSpace

open ComplexConjugate
open scoped InnerProduct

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
## Resolvent chain (proved)

From bounded-below, the full chain is proved here. The adjoint and
closed-range steps need the Hilbert space to be complete, so they
carry a `[CompleteSpace H]` binder. The legacy spectrum statement
(`λ ∉ Spectrum D` for nonreal λ) follows from `bijective_of_nonreal`:
the legacy `Spectrum D` is `{λ | ¬Function.Bijective (fun v => D v - λ • v)}`,
and `fun v => D v - λ • v` is the operator `D - λ • 1` as a function.
-/

/-- Injectivity: bounded-below with |b| > 0 forces u = 0 when (D - λI)u = 0. -/
theorem injective_of_nonreal {D : H →L[ℂ] H}
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    Function.Injective (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) := by
  intro u v huv
  have h := bounded_below_of_nonreal h_sa a b hb (u - v)
  rw [map_sub, huv, sub_self, norm_zero] at h
  have hbpos : (0 : ℝ) < |b| := abs_pos.mpr hb
  have h0 : ‖u - v‖ = 0 := by
    by_contra hne
    have hpos : 0 < ‖u - v‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hne)
    have := mul_pos hbpos hpos
    linarith
  rw [norm_eq_zero] at h0
  exact sub_eq_zero.mp h0

/-- Bounded-below gives an antilipschitz constant |b|⁻¹. -/
theorem antilipschitz_of_nonreal {D : H →L[ℂ] H}
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    AntilipschitzWith (NNReal.mk |b|⁻¹ (inv_nonneg.mpr (abs_nonneg b)))
      (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) := by
  apply AntilipschitzWith.of_le_mul_dist
  intro x y
  have h := bounded_below_of_nonreal h_sa a b hb (x - y)
  have hbpos : (0 : ℝ) < |b| := abs_pos.mpr hb
  rw [dist_eq_norm, dist_eq_norm]
  calc ‖x - y‖ = |b|⁻¹ * (|b| * ‖x - y‖) := by
        rw [← mul_assoc, inv_mul_cancel₀ (ne_of_gt hbpos), one_mul]
    _ ≤ |b|⁻¹ * ‖(D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) (x - y)‖ :=
        mul_le_mul_of_nonneg_left h (inv_nonneg.mpr (abs_nonneg b))
    _ = (NNReal.mk |b|⁻¹ (inv_nonneg.mpr (abs_nonneg b)) : NNReal) *
          ‖(D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) x -
            (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) y‖ := by
        simp [map_sub]

/-- Closed range: a bounded-below operator on a complete space has closed range. -/
theorem closed_range_of_nonreal {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)).range.topologicalClosure =
      (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)).range :=
  ContinuousLinearMap.closed_range_of_antilipschitz
    (antilipschitz_of_nonreal h_sa a b hb)

/-- A self-adjoint bounded operator equals its adjoint. -/
theorem adjoint_self_adjoint {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v)) :
    D† = D :=
  ((ContinuousLinearMap.eq_adjoint_iff D D).mpr h_sa).symm

/-- Adjoint of D - λI is D - λ̄I. -/
theorem adjoint_sub_smul {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v)) (lam : ℂ) :
    (D - lam • (1 : H →L[ℂ] H))† = D - (conj lam) • (1 : H →L[ℂ] H) := by
  have hstarD : star D = D :=
    (ContinuousLinearMap.star_eq_adjoint D).trans (adjoint_self_adjoint h_sa)
  rw [← ContinuousLinearMap.star_eq_adjoint, star_sub, star_smul, star_one,
    hstarD, Complex.star_def]

/-- The orthogonal complement of the range is trivial: range(D - λI)ᗮ = ker(D - λ̄I) = {0}. -/
theorem range_orthogonal_eq_bot {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)).rangeᗮ = ⊥ := by
  rw [ContinuousLinearMap.orthogonal_range, adjoint_sub_smul h_sa]
  have hconj : conj (a + b * Complex.I : ℂ) = (a - b * Complex.I : ℂ) := by
    apply Complex.ext <;> simp
  rw [hconj]
  rw [LinearMap.ker_eq_bot]
  have hneg : (-b) ≠ 0 := neg_ne_zero.mpr hb
  have hinj := injective_of_nonreal h_sa a (-b) hneg
  have hscal : ((a : ℂ) + ((-b : ℝ) : ℂ) * Complex.I)
      = ((a : ℂ) - (b : ℝ) * Complex.I) := by
    push_cast
    ring
  rw [hscal] at hinj
  exact hinj

/-- Surjectivity: closed range + trivial orthogonal complement ⟹ range is everything. -/
theorem surjective_of_nonreal {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)).range = ⊤ := by
  have horth := range_orthogonal_eq_bot h_sa a b hb
  have hclosed := closed_range_of_nonreal h_sa a b hb
  have h1 : (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)).range.topologicalClosureᗮ
      = ⊥ := by
    rw [Submodule.orthogonal_closure, horth]
  have h2 : (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)).range.topologicalClosure
      = ⊤ :=
    Submodule.orthogonal_eq_bot_iff.mp h1
  rw [← hclosed, h2]

/-- Bijectivity of D - λI for nonreal λ. -/
theorem bijective_of_nonreal {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    Function.Bijective (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) := by
  constructor
  · exact injective_of_nonreal h_sa a b hb
  · have hsurj := surjective_of_nonreal h_sa a b hb
    rw [LinearMap.range_eq_top] at hsurj
    exact hsurj

/-- Bounded inverse: D - λI is a continuous linear equivalence (open mapping theorem). -/
noncomputable def resolvent_equiv {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    H ≃L[ℂ] H :=
  ContinuousLinearEquiv.ofBijective
    (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H))
    (LinearMap.ker_eq_bot.mpr (injective_of_nonreal h_sa a b hb))
    (surjective_of_nonreal h_sa a b hb)

/-- Nonreal λ is not in the spectrum: the map v ↦ D v - λ • v is bijective. -/
theorem nonreal_bijective {D : H →L[ℂ] H} [CompleteSpace H]
    (h_sa : ∀ u v, inner ℂ (D u) v = inner ℂ u (D v))
    (a b : ℝ) (hb : b ≠ 0) :
    Function.Bijective (fun v => D v - (a + b * Complex.I : ℂ) • v) := by
  have h := bijective_of_nonreal h_sa a b hb
  have hfun : (fun v => D v - (a + b * Complex.I : ℂ) • v)
      = (D - (a + b * Complex.I : ℂ) • (1 : H →L[ℂ] H)) := by
    funext v
    simp
  rw [hfun]
  exact h

end ResolventBoundedBelow
end PrimeGas
end ReimannOperatorChecked
