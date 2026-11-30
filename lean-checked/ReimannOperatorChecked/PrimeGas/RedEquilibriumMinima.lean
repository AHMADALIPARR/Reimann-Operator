-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- RED strict local energy minima at the regular equilibria (A9).
--
-- Equilibria (RED-EQUILIBRIUM-INVESTIGATION.md, verified in the
-- 2026-11-29 math audit §2.2): (0, 0) is NONREGULAR (g'(0) = 0, the
-- state-form ODE is singular there) and is NOT treated here. The two
-- REGULAR equilibria are
--   (+(e-1)*c, 0) = (+29.347340269379632 V, 0),
--   (-(e-1)*c, 0) = (-29.347340269379632 V, 0),
-- with f(v0) = 1 and g'(v0) = (2e-1)/e = 1.632120558828558, Jacobian
-- eigenvalues purely imaginary (centres, ω ≈ 1.968e10 rad/s).
-- Here v0 is taken in exact form: redVpos = (exp 1 - 1) * redC,
-- redVneg = -redVpos; the decimals above are the verified numeric
-- evaluations of these exact expressions, not separate assumptions.
--
-- What is proved here, for EACH regular equilibrium separately:
--   (1) second-derivative positivity: U''(v0) =
--       C * ((e-1)/e) * ((2e-1)/e) > 0, as an exact HasDerivAt
--       statement for redPotentialDeriv and as
--       0 < deriv (deriv redPotential) v0;
--   (2) the full strict local minimum: the potential U has a strict
--       local minimum at v0, and the full energy H(v, i) =
--       (1/2) L i^2 + U(v) has a strict local minimum at (v0, 0),
--       proved from the sign of U' on each side of v0
--       (U' < 0 left, U' > 0 right) via strict monotonicity, plus
--       (1/2) L i^2 ≥ 0 with equality only at i = 0.
-- The zero state is deliberately excluded: no minimum is claimed there.

import ReimannOperatorChecked.PrimeGas.RedEnergyConservation
import Mathlib.Analysis.Calculus.Deriv.Abs
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Data.Real.Sign
import Mathlib.Analysis.Real.Pi.Bounds

open Topology

namespace ReimannOperatorChecked.PrimeGas

noncomputable def redVpos : ℝ := (Real.exp 1 - 1) * redC
noncomputable def redVneg : ℝ := -redVpos

theorem redVpos_pos : 0 < redVpos := by
  have he : 1 < Real.exp 1 := Real.one_lt_exp_iff.mpr one_pos
  have h1 : (0:ℝ) < Real.exp 1 - 1 := by linarith
  exact mul_pos h1 redC_pos

theorem redVneg_neg : redVneg < 0 := by
  unfold redVneg
  linarith [redVpos_pos]

theorem redF_redVpos : redF redVpos = 1 := by
  have hpos := redVpos_pos
  unfold redF
  rw [abs_of_pos hpos]
  have h : redVpos / redC + 1 = Real.exp 1 := by
    have hc : redC ≠ 0 := redC_ne
    unfold redVpos
    field_simp
    ring
  rw [h, Real.log_exp]

theorem redF_redVneg : redF redVneg = 1 := by
  unfold redVneg redF
  rw [abs_neg, abs_of_pos redVpos_pos]
  have h : redVpos / redC + 1 = Real.exp 1 := by
    have hc : redC ≠ 0 := redC_ne
    unfold redVpos
    field_simp
    ring
  rw [h, Real.log_exp]

theorem redGderiv_redVpos : redGderiv redVpos = (2 * Real.exp 1 - 1) / Real.exp 1 := by
  unfold redGderiv
  rw [redF_redVpos, abs_of_pos redVpos_pos]
  unfold redVpos
  have he : Real.exp 1 ≠ 0 := Real.exp_ne_zero 1
  have hc : redC ≠ 0 := redC_ne
  field_simp
  ring

theorem redGderiv_redVneg : redGderiv redVneg = (2 * Real.exp 1 - 1) / Real.exp 1 := by
  unfold redGderiv
  rw [redF_redVneg]
  have habs : |redVneg| = redVpos := by
    unfold redVneg
    rw [abs_neg, abs_of_pos redVpos_pos]
  rw [habs]
  unfold redVpos
  have he : Real.exp 1 ≠ 0 := Real.exp_ne_zero 1
  have hc : redC ≠ 0 := redC_ne
  field_simp
  ring

theorem hasDerivAt_redF_pos {v : ℝ} (hv : 0 < v) :
    HasDerivAt redF (1 / (v + redC)) v := by
  have hne : |v| / redC + 1 ≠ 0 := by
    have h2 : 0 ≤ |v| / redC := div_nonneg (abs_nonneg v) (le_of_lt redC_pos)
    exact ne_of_gt (by linarith)
  have habs : HasDerivAt (fun x : ℝ => |x|) (1 : ℝ) v := hasDerivAt_abs_pos hv
  have hinner : HasDerivAt (fun x : ℝ => |x| / redC + 1) (1 / redC) v := by
    have h1 := habs.div_const redC
    have h2 := h1.add_const (1 : ℝ)
    simpa using h2
  have hlog := (Real.hasDerivAt_log hne).comp v hinner
  apply hlog.congr_deriv
  rw [abs_of_pos hv]
  have hc : redC ≠ 0 := redC_ne
  have h2 : (0:ℝ) < v + redC := by linarith [redC_pos]
  field_simp

theorem hasDerivAt_redF_neg {v : ℝ} (hv : v < 0) :
    HasDerivAt redF (-1 / (|v| + redC)) v := by
  have hne : |v| / redC + 1 ≠ 0 := by
    have h2 : 0 ≤ |v| / redC := div_nonneg (abs_nonneg v) (le_of_lt redC_pos)
    exact ne_of_gt (by linarith)
  have habs : HasDerivAt (fun x : ℝ => |x|) (-1 : ℝ) v := hasDerivAt_abs_neg hv
  have hinner : HasDerivAt (fun x : ℝ => |x| / redC + 1) (-1 / redC) v := by
    have h1 := habs.div_const redC
    have h2 := h1.add_const (1 : ℝ)
    simpa using h2
  have hlog := (Real.hasDerivAt_log hne).comp v hinner
  apply hlog.congr_deriv
  have hc : redC ≠ 0 := redC_ne
  have h2 : (0:ℝ) < |v| + redC := by
    have h3 : (0:ℝ) ≤ |v| := abs_nonneg v
    linarith [redC_pos]
  field_simp

/-- `redGderiv` is differentiable at every nonzero point. -/
theorem differentiableAt_redGderiv {v : ℝ} (hv : v ≠ 0) :
    DifferentiableAt ℝ redGderiv v := by
  have hf : DifferentiableAt ℝ redF v := by
    rcases lt_or_gt_of_ne hv with h | h
    · exact (hasDerivAt_redF_neg h).differentiableAt
    · exact (hasDerivAt_redF_pos h).differentiableAt
  have h2 : DifferentiableAt ℝ (fun x : ℝ => |x| / (|x| + redC)) v := by
    apply DifferentiableAt.div
    · exact differentiableAt_abs hv
    · exact (differentiableAt_abs hv).add_const redC
    · have h1 : (0:ℝ) ≤ |v| := abs_nonneg v
      have h2 : (0:ℝ) < |v| + redC := by linarith [redC_pos]
      exact ne_of_gt h2
  exact hf.add h2

/-- The derivative of the potential-derivative at a point where `f = 1`:
    the `(1 - f)` factor kills the `g''` term, leaving
    `D'(v0) = -C * (1 - f(v0) + v0 * (-f'(v0))) * g'(v0)`. -/
theorem hasDerivAt_redPotentialDeriv_of {v0 f' : ℝ} (hv0 : v0 ≠ 0)
    (hf : redF v0 = 1) (hf' : HasDerivAt redF f' v0) :
    HasDerivAt redPotentialDeriv
      (-redCap * ((1 - redF v0) + v0 * (-f')) * redGderiv v0) v0 := by
  have hm : HasDerivAt (fun v => v * (1 - redF v))
      (1 * (1 - redF v0) + v0 * (-f')) v0 :=
    (hasDerivAt_id v0).mul (hf'.const_sub 1)
  have hg : DifferentiableAt ℝ redGderiv v0 := differentiableAt_redGderiv hv0
  have hprod := hm.mul hg.hasDerivAt
  have hD : HasDerivAt redPotentialDeriv
      (-redCap * ((1 * (1 - redF v0) + v0 * (-f')) * redGderiv v0
        + (v0 * (1 - redF v0)) * deriv redGderiv v0)) v0 :=
    hprod.const_mul (-redCap)
  convert hD using 1
  simp only [hf, sub_self, mul_zero, add_zero, zero_add, zero_mul]
  ring

/-- Second-derivative positivity at the positive equilibrium:
    `U''(v0) = C * ((e-1)/e) * ((2e-1)/e) > 0`. -/
theorem hasDerivAt_redPotentialDeriv_pos :
    HasDerivAt redPotentialDeriv
      (redCap * ((Real.exp 1 - 1) / Real.exp 1) * ((2 * Real.exp 1 - 1) / Real.exp 1))
      redVpos := by
  have h := hasDerivAt_redPotentialDeriv_of (ne_of_gt redVpos_pos) redF_redVpos
    (hasDerivAt_redF_pos redVpos_pos)
  apply h.congr_deriv
  rw [redF_redVpos, redGderiv_redVpos]
  have he : Real.exp 1 ≠ 0 := Real.exp_ne_zero 1
  have hc : redC ≠ 0 := redC_ne
  have h2 : (0:ℝ) < redVpos + redC := by linarith [redVpos_pos, redC_pos]
  have h3 : redVpos / (redVpos + redC) = (Real.exp 1 - 1) / Real.exp 1 := by
    unfold redVpos
    field_simp
    ring
  -- goal: -C * ((1 - 1) + redVpos * (-(1 / (redVpos + redC)))) * ((2e-1)/e)
  --       = C * ((e-1)/e) * ((2e-1)/e)
  have h4 : (1 - (1:ℝ)) + redVpos * (-(1 / (redVpos + redC)))
      = -(redVpos / (redVpos + redC)) := by
    field_simp
    ring
  rw [h4, h3]
  ring

/-- Second-derivative positivity at the negative equilibrium: the same
    value, `U''(v0) = C * ((e-1)/e) * ((2e-1)/e) > 0`. -/
theorem hasDerivAt_redPotentialDeriv_neg :
    HasDerivAt redPotentialDeriv
      (redCap * ((Real.exp 1 - 1) / Real.exp 1) * ((2 * Real.exp 1 - 1) / Real.exp 1))
      redVneg := by
  have h := hasDerivAt_redPotentialDeriv_of (ne_of_lt redVneg_neg) redF_redVneg
    (hasDerivAt_redF_neg redVneg_neg)
  apply h.congr_deriv
  rw [redF_redVneg, redGderiv_redVneg]
  have he : Real.exp 1 ≠ 0 := Real.exp_ne_zero 1
  have hc : redC ≠ 0 := redC_ne
  have habs : |redVneg| = redVpos := by
    unfold redVneg
    rw [abs_neg, abs_of_pos redVpos_pos]
  have h2 : (0:ℝ) < |redVneg| + redC := by
    rw [habs]
    linarith [redVpos_pos, redC_pos]
  have h3 : redVpos / (redVpos + redC) = (Real.exp 1 - 1) / Real.exp 1 := by
    unfold redVpos
    field_simp
    ring
  have h4 : (1 - (1:ℝ)) + redVneg * (-(-1 / (|redVneg| + redC)))
      = -(redVpos / (redVpos + redC)) := by
    rw [habs]
    unfold redVneg
    field_simp
    ring
  rw [h4, h3]
  ring

theorem redPotentialDeriv_second_pos :
    0 < deriv redPotentialDeriv redVpos := by
  rw [hasDerivAt_redPotentialDeriv_pos.deriv]
  have he1 : (1:ℝ) < Real.exp 1 := Real.one_lt_exp_iff.mpr one_pos
  have he0 : (0:ℝ) < Real.exp 1 := Real.exp_pos 1
  have h1 : (0:ℝ) < (Real.exp 1 - 1) / Real.exp 1 := by
    apply div_pos (by linarith) he0
  have h2 : (0:ℝ) < (2 * Real.exp 1 - 1) / Real.exp 1 := by
    apply div_pos (by linarith) he0
  exact mul_pos (mul_pos redCap_pos h1) h2

theorem redPotentialDeriv_second_neg :
    0 < deriv redPotentialDeriv redVneg := by
  rw [hasDerivAt_redPotentialDeriv_neg.deriv]
  have he1 : (1:ℝ) < Real.exp 1 := Real.one_lt_exp_iff.mpr one_pos
  have he0 : (0:ℝ) < Real.exp 1 := Real.exp_pos 1
  have h1 : (0:ℝ) < (Real.exp 1 - 1) / Real.exp 1 := by
    apply div_pos (by linarith) he0
  have h2 : (0:ℝ) < (2 * Real.exp 1 - 1) / Real.exp 1 := by
    apply div_pos (by linarith) he0
  exact mul_pos (mul_pos redCap_pos h1) h2

/-- Second derivative of the potential itself is positive at both
    regular equilibria (via `deriv redPotential = redPotentialDeriv`). -/
theorem deriv_deriv_redPotential_pos :
    0 < deriv (deriv redPotential) redVpos := by
  rw [deriv_redPotential]
  exact redPotentialDeriv_second_pos

theorem deriv_deriv_redPotential_neg :
    0 < deriv (deriv redPotential) redVneg := by
  rw [deriv_redPotential]
  exact redPotentialDeriv_second_neg

/-- `g'(v) > 0` away from 0: `f(v) ≥ 0` and `|v|/(|v|+c) > 0`. -/
theorem redGderiv_pos_of_ne {v : ℝ} (hv : v ≠ 0) : 0 < redGderiv v := by
  unfold redGderiv
  have hf : 0 ≤ redF v := by
    unfold redF
    apply Real.log_nonneg
    have h1 : (0:ℝ) ≤ |v| / redC := div_nonneg (abs_nonneg v) (le_of_lt redC_pos)
    linarith
  have h2 : (0:ℝ) < |v| / (|v| + redC) := by
    apply div_pos (abs_pos.mpr hv)
    have h1 : (0:ℝ) ≤ |v| := abs_nonneg v
    linarith [redC_pos]
  linarith

/-- `f` is strictly increasing on the positive half-line. -/
theorem redF_lt_redF_of_pos {a b : ℝ} (ha : 0 < a) (hab : a < b) : redF a < redF b := by
  unfold redF
  rw [abs_of_pos ha, abs_of_pos (by linarith : 0 < b)]
  apply Real.log_lt_log
  · have h1 : (0:ℝ) ≤ a / redC := div_nonneg (le_of_lt ha) (le_of_lt redC_pos)
    linarith
  · have hdiv : a / redC < b / redC := div_lt_div_of_pos_right hab redC_pos
    linarith

/-- `f(v)` depends only on `|v|`. -/
theorem redF_abs (v : ℝ) : redF |v| = redF v := by
  unfold redF
  rw [abs_abs]

/-- Sign of `U'` on the four sides of the two equilibria. -/
theorem redPotentialDeriv_neg_of_pos_left {v : ℝ} (hv0 : 0 < v) (hv : v < redVpos) :
    redPotentialDeriv v < 0 := by
  have hf : redF v < 1 := by rw [← redF_redVpos]; exact redF_lt_redF_of_pos hv0 hv
  have hg := redGderiv_pos_of_ne (ne_of_gt hv0)
  unfold redPotentialDeriv
  have hinner : (0:ℝ) < v * (1 - redF v) * redGderiv v := by
    apply mul_pos
    · exact mul_pos hv0 (by linarith)
    · exact hg
  have hC : (-redCap : ℝ) < 0 := by linarith [redCap_pos]
  exact mul_neg_of_neg_of_pos hC hinner

theorem redPotentialDeriv_pos_of_pos_right {v : ℝ} (hv : redVpos < v) :
    0 < redPotentialDeriv v := by
  have hf : (1:ℝ) < redF v := by
    rw [← redF_redVpos]; exact redF_lt_redF_of_pos redVpos_pos hv
  have hvpos : (0:ℝ) < v := by linarith [redVpos_pos]
  have hg := redGderiv_pos_of_ne (ne_of_gt hvpos)
  unfold redPotentialDeriv
  have h1f : (1:ℝ) - redF v < 0 := by linarith
  have hinner : v * (1 - redF v) * redGderiv v < 0 :=
    mul_neg_of_neg_of_pos (mul_neg_of_pos_of_neg hvpos h1f) hg
  have hC : (-redCap : ℝ) < 0 := by linarith [redCap_pos]
  exact mul_pos_of_neg_of_neg hC hinner

theorem redPotentialDeriv_neg_of_neg_left {v : ℝ} (hv : v < redVneg) :
    redPotentialDeriv v < 0 := by
  have hv0 : v < 0 := by
    unfold redVneg at hv
    linarith [redVpos_pos]
  have habs : redVpos < |v| := by
    have h1 : |v| = -v := abs_of_neg hv0
    rw [h1]
    unfold redVneg at hv
    linarith
  have hf : (1:ℝ) < redF v := by
    rw [← redF_redVpos, ← redF_abs v]
    exact redF_lt_redF_of_pos redVpos_pos habs
  have hg := redGderiv_pos_of_ne (ne_of_lt hv0)
  unfold redPotentialDeriv
  have hinner : (0:ℝ) < v * (1 - redF v) * redGderiv v := by
    apply mul_pos
    · exact mul_pos_of_neg_of_neg hv0 (by linarith)
    · exact hg
  have hC : (-redCap : ℝ) < 0 := by linarith [redCap_pos]
  exact mul_neg_of_neg_of_pos hC hinner

theorem redPotentialDeriv_pos_of_neg_right {v : ℝ} (hv1 : redVneg < v) (hv2 : v < 0) :
    0 < redPotentialDeriv v := by
  have habs : |v| < redVpos := by
    have h1 : |v| = -v := abs_of_neg hv2
    rw [h1]
    unfold redVneg at hv1
    linarith
  have hf : redF v < 1 := by
    rw [← redF_redVpos, ← redF_abs v]
    exact redF_lt_redF_of_pos (by
      have h1 : (0:ℝ) < |v| := abs_pos.mpr (ne_of_lt hv2)
      exact h1) habs
  have hg := redGderiv_pos_of_ne (ne_of_lt hv2)
  unfold redPotentialDeriv
  have h1f : (0:ℝ) < 1 - redF v := by linarith
  have hinner : v * (1 - redF v) * redGderiv v < 0 :=
    mul_neg_of_neg_of_pos (mul_neg_of_neg_of_pos hv2 h1f) hg
  have hC : (-redCap : ℝ) < 0 := by linarith [redCap_pos]
  exact mul_pos_of_neg_of_neg hC hinner

theorem redVpos_gt_one : 1 < redVpos := by
  have he : (2:ℝ) ≤ Real.exp 1 := by
    have h := Real.add_one_le_exp (1:ℝ)
    linarith
  have h1 : (1:ℝ) ≤ Real.exp 1 - 1 := by linarith
  have h2 : (1:ℝ) < redC := by
    have hpi : (3:ℝ) < Real.pi := Real.pi_gt_three
    have hpe : (6:ℝ) < Real.pi * Real.exp 1 := by
      have h := mul_lt_mul hpi he (by norm_num) (by linarith [Real.pi_pos])
      linarith [h]
    unfold redC
    linarith [hpe]
  unfold redVpos
  calc (1:ℝ) = 1 * 1 := by ring
    _ < 1 * redC := mul_lt_mul_of_pos_left h2 (by norm_num)
    _ ≤ (Real.exp 1 - 1) * redC := mul_le_mul_of_nonneg_right h1 (le_of_lt redC_pos)

/-- Strict local minimum (δ-form): the potential is strictly above its
    equilibrium value on a punctured neighbourhood of each equilibrium. -/
theorem redPotential_gt_of_pos {v : ℝ} (hv : |v - redVpos| < 1 / 2) (hne : v ≠ redVpos) :
    redPotential redVpos < redPotential v := by
  have hanti : StrictAntiOn redPotential (Set.Icc 0 redVpos) := by
    apply strictAntiOn_of_deriv_neg (convex_Icc 0 redVpos)
    · exact differentiable_redPotential.continuous.continuousOn
    · intro x hx
      rw [interior_Icc] at hx
      rw [deriv_redPotential]
      exact redPotentialDeriv_neg_of_pos_left hx.1 hx.2
  have hmono : StrictMonoOn redPotential (Set.Icc redVpos (redVpos + 1)) := by
    apply strictMonoOn_of_deriv_pos (convex_Icc redVpos (redVpos + 1))
    · exact differentiable_redPotential.continuous.continuousOn
    · intro x hx
      rw [interior_Icc] at hx
      rw [deriv_redPotential]
      exact redPotentialDeriv_pos_of_pos_right hx.1
  rcases lt_or_gt_of_ne hne with h | h
  · apply hanti _ _ h
    · exact Set.mem_Icc.mpr ⟨by
        have h1 := abs_lt.mp hv
        have h2 : (1:ℝ) < redVpos := redVpos_gt_one
        linarith, le_of_lt h⟩
    · exact Set.mem_Icc.mpr ⟨le_of_lt redVpos_pos, le_refl redVpos⟩
  · apply hmono _ _ h
    · exact Set.mem_Icc.mpr ⟨le_refl redVpos, by linarith⟩
    · exact Set.mem_Icc.mpr ⟨le_of_lt h, by linarith [abs_lt.mp hv]⟩

theorem redPotential_gt_of_neg {v : ℝ} (hv : |v - redVneg| < 1 / 2) (hne : v ≠ redVneg) :
    redPotential redVneg < redPotential v := by
  have hanti : StrictAntiOn redPotential (Set.Icc (redVneg - 1) redVneg) := by
    apply strictAntiOn_of_deriv_neg (convex_Icc (redVneg - 1) redVneg)
    · exact differentiable_redPotential.continuous.continuousOn
    · intro x hx
      rw [interior_Icc] at hx
      rw [deriv_redPotential]
      exact redPotentialDeriv_neg_of_neg_left hx.2
  have hmono : StrictMonoOn redPotential (Set.Icc redVneg (redVneg + 1)) := by
    apply strictMonoOn_of_deriv_pos (convex_Icc redVneg (redVneg + 1))
    · exact differentiable_redPotential.continuous.continuousOn
    · intro x hx
      rw [interior_Icc] at hx
      rw [deriv_redPotential]
      apply redPotentialDeriv_pos_of_neg_right hx.1
      obtain ⟨hx1, hx2⟩ := hx
      have h1 : (1:ℝ) < redVpos := redVpos_gt_one
      unfold redVneg at hx2
      linarith
  rcases lt_or_gt_of_ne hne with h | h
  · apply hanti _ _ h
    · exact Set.mem_Icc.mpr ⟨by linarith [abs_lt.mp hv], le_of_lt h⟩
    · exact Set.mem_Icc.mpr ⟨by linarith, le_refl redVneg⟩
  · apply hmono _ _ h
    · exact Set.mem_Icc.mpr ⟨le_refl redVneg, by linarith⟩
    · exact Set.mem_Icc.mpr ⟨le_of_lt h, by linarith [abs_lt.mp hv]⟩

/-- Strict local minimum at `a`: `f a < f x` for all `x ≠ a` in some ball. -/
def IsStrictLocalMinAt (f : ℝ → ℝ) (a : ℝ) : Prop :=
  ∃ δ > 0, ∀ x : ℝ, |x - a| < δ → x ≠ a → f a < f x

/-- A9: the potential has a strict local minimum at the positive
    regular equilibrium. -/
theorem redPotential_strictLocalMin_pos : IsStrictLocalMinAt redPotential redVpos :=
  ⟨1 / 2, by norm_num, fun v hv hne => redPotential_gt_of_pos hv hne⟩

/-- A9: the potential has a strict local minimum at the negative
    regular equilibrium. -/
theorem redPotential_strictLocalMin_neg : IsStrictLocalMinAt redPotential redVneg :=
  ⟨1 / 2, by norm_num, fun v hv hne => redPotential_gt_of_neg hv hne⟩

/-- A9: the full energy has a strict local minimum at the positive
    regular equilibrium `(v0, 0)`: the potential term is strictly above
    its equilibrium value when `v ≠ v0`, and the kinetic term
    `(1/2) L i²` is strictly positive when `i ≠ 0`. -/
theorem redEnergy_strictLocalMin_pos :
    ∃ δ > 0, ∀ v i : ℝ, |v - redVpos| < δ → |i| < δ →
      (v ≠ redVpos ∨ i ≠ 0) → redEnergy redVpos 0 < redEnergy v i := by
  refine ⟨1 / 2, by norm_num, ?_⟩
  intro v i hv _hi hne
  have hL : (0:ℝ) ≤ (1 / 2) * redInd * i ^ 2 :=
    mul_nonneg (le_of_lt (mul_pos (by norm_num) redInd_pos)) (sq_nonneg i)
  have hE0 : redEnergy redVpos 0 = redPotential redVpos := by
    unfold redEnergy
    simp
  rw [show redEnergy v i = (1 / 2) * redInd * i ^ 2 + redPotential v from rfl, hE0]
  rcases hne with h | h
  · have hU := redPotential_gt_of_pos hv h
    linarith
  · have hU : redPotential redVpos ≤ redPotential v := by
      by_cases hv0 : v = redVpos
      · rw [hv0]
      · exact le_of_lt (redPotential_gt_of_pos hv hv0)
    have hi2 : (0:ℝ) < (1 / 2) * redInd * i ^ 2 :=
      mul_pos (mul_pos (by norm_num) redInd_pos) (sq_pos_of_ne_zero h)
    linarith

/-- A9: the full energy has a strict local minimum at the negative
    regular equilibrium `(-v0, 0)`. -/
theorem redEnergy_strictLocalMin_neg :
    ∃ δ > 0, ∀ v i : ℝ, |v - redVneg| < δ → |i| < δ →
      (v ≠ redVneg ∨ i ≠ 0) → redEnergy redVneg 0 < redEnergy v i := by
  refine ⟨1 / 2, by norm_num, ?_⟩
  intro v i hv _hi hne
  have hL : (0:ℝ) ≤ (1 / 2) * redInd * i ^ 2 :=
    mul_nonneg (le_of_lt (mul_pos (by norm_num) redInd_pos)) (sq_nonneg i)
  have hE0 : redEnergy redVneg 0 = redPotential redVneg := by
    unfold redEnergy
    simp
  rw [show redEnergy v i = (1 / 2) * redInd * i ^ 2 + redPotential v from rfl, hE0]
  rcases hne with h | h
  · have hU := redPotential_gt_of_neg hv h
    linarith
  · have hU : redPotential redVneg ≤ redPotential v := by
      by_cases hv0 : v = redVneg
      · rw [hv0]
      · exact le_of_lt (redPotential_gt_of_neg hv hv0)
    have hi2 : (0:ℝ) < (1 / 2) * redInd * i ^ 2 :=
      mul_pos (mul_pos (by norm_num) redInd_pos) (sq_pos_of_ne_zero h)
    linarith

#print axioms redPotentialDeriv_second_pos
#print axioms redPotentialDeriv_second_neg
#print axioms deriv_deriv_redPotential_pos
#print axioms deriv_deriv_redPotential_neg
#print axioms redPotential_strictLocalMin_pos
#print axioms redPotential_strictLocalMin_neg
#print axioms redEnergy_strictLocalMin_pos
#print axioms redEnergy_strictLocalMin_neg

end ReimannOperatorChecked.PrimeGas
