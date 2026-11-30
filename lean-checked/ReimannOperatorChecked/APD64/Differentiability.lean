-- APD-64 ID 3 (ADR section 4, span 2350): the RED map f(v) = v * log(1 + |v|/c)
-- is C1 but not C2 at 0. Differentiability of the nonlinear RED operator.
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.Deriv.Abs
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add

open Filter Topology

noncomputable section

namespace APD64

/-- The RED token map: f(v) = v * log(1 + |v|/c), c > 0. -/
noncomputable def redMap (c : ℝ) (v : ℝ) : ℝ :=
  v * Real.log (1 + |v| / c)

/-- f is differentiable away from 0. -/
theorem redMap_differentiableAt_of_ne_zero {c : ℝ} (hc : 0 < c) {v : ℝ} (hv : v ≠ 0) :
    DifferentiableAt ℝ (redMap c) v := by
  unfold redMap
  apply DifferentiableAt.mul
  · exact differentiableAt_id
  · apply DifferentiableAt.log
    · apply DifferentiableAt.add
      · exact differentiableAt_const _
      · apply DifferentiableAt.div_const
        exact differentiableAt_abs hv
    · -- 1 + |v| / c ≠ 0
      have h1 : (0:ℝ) ≤ |v| / c := by positivity
      have h2 : (0:ℝ) < 1 + |v| / c := by linarith
      exact ne_of_gt h2

/-- f(0) = 0. -/
theorem redMap_zero (c : ℝ) : redMap c 0 = 0 := by
  simp [redMap]

/-- The slope of f at 0 equals log(1 + |h|/c) for h ≠ 0. -/
theorem redMap_slope_zero {c : ℝ} {h : ℝ} (hh : h ≠ 0) :
    slope (redMap c) 0 h = Real.log (1 + |h| / c) := by
  rw [slope, redMap_zero]
  simp only [sub_zero, vsub_eq_sub, smul_eq_mul, redMap]
  rw [← mul_assoc, inv_mul_cancel₀ hh, one_mul]

/-- f is differentiable at 0, with derivative 0. (No c > 0 needed at the point.) -/
theorem redMap_hasDerivAt_zero {c : ℝ} (_hc : 0 < c) : HasDerivAt (redMap c) 0 0 := by
  rw [hasDerivAt_iff_tendsto_slope]
  have habs : Continuous (fun h : ℝ => |h|) := continuous_abs
  have hcont : Tendsto (fun h : ℝ => Real.log (1 + |h| / c)) (𝓝 0) (𝓝 0) := by
    have h0 : Tendsto (fun h : ℝ => |h|) (𝓝 0) (𝓝 0) := by
      simpa using habs.tendsto 0
    have h1 : Tendsto (fun h : ℝ => |h| / c) (𝓝 0) (𝓝 (0 / c)) := h0.div_const c
    simp only [zero_div] at h1
    have h2 : Tendsto (fun h : ℝ => 1 + |h| / c) (𝓝 0) (𝓝 (1 + 0)) := by
      exact h1.const_add 1
    simp only [add_zero] at h2
    have h3 : Tendsto (fun h : ℝ => Real.log (1 + |h| / c)) (𝓝 0) (𝓝 (Real.log 1)) := by
      exact (Real.continuousAt_log (by norm_num : (1:ℝ) ≠ 0)).tendsto.comp h2
    simpa using h3
  have hcont' : Tendsto (fun h : ℝ => Real.log (1 + |h| / c)) (𝓝[≠] 0) (𝓝 0) :=
    hcont.mono_left nhdsWithin_le_nhds
  apply Tendsto.congr' _ hcont'
  filter_upwards [self_mem_nhdsWithin] with h hh
  have hh' : h ≠ 0 := by simpa using hh
  exact (redMap_slope_zero hh').symm

/-- f is differentiable at 0. -/
theorem redMap_differentiableAt_zero {c : ℝ} (hc : 0 < c) :
    DifferentiableAt ℝ (redMap c) 0 :=
  (redMap_hasDerivAt_zero hc).differentiableAt

/-- f is differentiable everywhere. -/
theorem redMap_differentiable {c : ℝ} (hc : 0 < c) (v : ℝ) :
    DifferentiableAt ℝ (redMap c) v := by
  by_cases hv : v = 0
  · rw [hv]; exact redMap_differentiableAt_zero hc
  · exact redMap_differentiableAt_of_ne_zero hc hv

/-- The derivative of f away from 0: f'(v) = log(1 + |v|/c) + |v|/(c + |v|).
    Proved by cases on the sign of v, so the abs derivative is the literal 1 or -1. -/
theorem redMap_hasDerivAt_of_ne_zero {c : ℝ} (hc : 0 < c) {v : ℝ} (hv : v ≠ 0) :
    HasDerivAt (redMap c) (Real.log (1 + |v| / c) + |v| / (c + |v|)) v := by
  have hpos : (0:ℝ) < 1 + |v| / c := by
    have h1 : (0:ℝ) ≤ |v| / c := by positivity
    linarith
  have hne : (1:ℝ) + |v| / c ≠ 0 := ne_of_gt hpos
  have hcne : (c:ℝ) ≠ 0 := ne_of_gt hc
  have hden : (c:ℝ) + |v| ≠ 0 := by
    have h1 : (0:ℝ) ≤ |v| := abs_nonneg v
    exact ne_of_gt (by linarith)
  -- The abs derivative on each side, as a literal.
  rcases lt_or_gt_of_ne hv with hneg | hposv
  · -- v < 0: |v| = -v, abs' = -1.
    have habs : HasDerivAt (fun x : ℝ => |x|) (-1) v := hasDerivAt_abs_neg hneg
    have habsv : |v| = -v := abs_of_neg hneg
    have hinner : HasDerivAt (fun x : ℝ => 1 + |x| / c) ((-1) / c) v := by
      have h1 : HasDerivAt (fun x : ℝ => |x| / c) ((-1) / c) v := habs.div_const c
      exact h1.const_add 1
    have hlog : HasDerivAt (fun x : ℝ => Real.log (1 + |x| / c))
        (((-1) / c) / (1 + |v| / c)) v := hinner.log hne
    have hid : HasDerivAt (fun x : ℝ => x) 1 v := hasDerivAt_id v
    have hprod := hid.mul hlog
    have hEq : (1:ℝ) * Real.log (1 + |v| / c) + v * (((-1) / c) / (1 + |v| / c))
        = Real.log (1 + |v| / c) + |v| / (c + |v|) := by
      rw [habsv]
      field_simp
    rw [hEq] at hprod
    exact hprod
  · -- v > 0: |v| = v, abs' = 1.
    have habs : HasDerivAt (fun x : ℝ => |x|) 1 v := hasDerivAt_abs_pos hposv
    have habsv : |v| = v := abs_of_pos hposv
    have hinner : HasDerivAt (fun x : ℝ => 1 + |x| / c) (1 / c) v := by
      have h1 : HasDerivAt (fun x : ℝ => |x| / c) (1 / c) v := habs.div_const c
      exact h1.const_add 1
    have hlog : HasDerivAt (fun x : ℝ => Real.log (1 + |x| / c))
        ((1 / c) / (1 + |v| / c)) v := hinner.log hne
    have hid : HasDerivAt (fun x : ℝ => x) 1 v := hasDerivAt_id v
    have hprod := hid.mul hlog
    have hEq : (1:ℝ) * Real.log (1 + |v| / c) + v * ((1 / c) / (1 + |v| / c))
        = Real.log (1 + |v| / c) + |v| / (c + |v|) := by
      rw [habsv]
      field_simp
    rw [hEq] at hprod
    exact hprod

/-- The derivative formula, valid at every point (including 0, where both sides are 0). -/
theorem redMap_deriv {c : ℝ} (hc : 0 < c) (v : ℝ) :
    deriv (redMap c) v = Real.log (1 + |v| / c) + |v| / (c + |v|) := by
  by_cases hv : v = 0
  · rw [hv]
    have h0 : deriv (redMap c) 0 = 0 := (redMap_hasDerivAt_zero hc).deriv
    rw [h0]
    simp
  · exact (redMap_hasDerivAt_of_ne_zero hc hv).deriv

/-- f is C1: its derivative is continuous everywhere. -/
theorem redMap_deriv_continuous {c : ℝ} (hc : 0 < c) :
    Continuous (deriv (redMap c)) := by
  have hfun : deriv (redMap c) = fun v => Real.log (1 + |v| / c) + |v| / (c + |v|) := by
    funext v
    exact redMap_deriv hc v
  rw [hfun]
  apply Continuous.add
  · -- log term: log of a continuous, never-zero function
    apply Continuous.log
    · apply Continuous.add continuous_const
      exact continuous_abs.div_const c
    · intro v
      have h1 : (0:ℝ) ≤ |v| / c := by positivity
      exact ne_of_gt (by linarith)
  · -- |v| / (c + |v|): ratio of continuous functions, denominator never zero
    apply Continuous.div continuous_abs
    · apply Continuous.add continuous_const continuous_abs
    · intro v
      have h1 : (0:ℝ) ≤ |v| := abs_nonneg v
      exact ne_of_gt (by linarith)

/-- The right-branch smooth function, differentiable at 0 with derivative 2/c. -/
theorem redMap_right_hasDerivAt_zero {c : ℝ} (hc : 0 < c) :
    HasDerivAt (fun v : ℝ => Real.log (1 + v / c) + v / (c + v)) (2 / c) 0 := by
  have hcne : (c:ℝ) ≠ 0 := ne_of_gt hc
  have hlog : HasDerivAt (fun v : ℝ => Real.log (1 + v / c)) (1 / c) 0 := by
    have hinner : HasDerivAt (fun v : ℝ => 1 + v / c) (1 / c) 0 := by
      have h1 : HasDerivAt (fun v : ℝ => v / c) (1 / c) 0 := by
        simpa using (hasDerivAt_id (0:ℝ)).div_const c
      exact h1.const_add 1
    have h2 := hinner.log (by norm_num : (1:ℝ) + 0 / c ≠ 0)
    -- (1/c) / (1 + 0/c) = 1/c
    simpa using h2
  have hdiv : HasDerivAt (fun v : ℝ => v / (c + v)) (1 / c) 0 := by
    have hnum : HasDerivAt (fun v : ℝ => v) 1 0 := hasDerivAt_id 0
    have hden : HasDerivAt (fun v : ℝ => c + v) 1 0 := (hasDerivAt_id 0).const_add c
    have h3 := hnum.div hden (by simp [hcne])
    -- (1*(c+0) - 0*1)/(c+0)^2 = c/c^2 = 1/c
    have hEq : (1 * (c + 0) - 0 * 1) / (c + 0) ^ 2 = 1 / c := by
      field_simp
      ring
    rw [hEq] at h3
    exact h3
  have h4 := hlog.add hdiv
  -- (1/c) + (1/c) = 2/c
  have hEq : (1:ℝ) / c + 1 / c = 2 / c := by field_simp; ring
  rw [hEq] at h4
  exact h4

/-- The left-branch smooth function, differentiable at 0 with derivative -2/c. -/
theorem redMap_left_hasDerivAt_zero {c : ℝ} (hc : 0 < c) :
    HasDerivAt (fun v : ℝ => Real.log (1 - v / c) + (-v) / (c - v)) (-2 / c) 0 := by
  have hcne : (c:ℝ) ≠ 0 := ne_of_gt hc
  have hlog : HasDerivAt (fun v : ℝ => Real.log (1 - v / c)) (-1 / c) 0 := by
    have hinner : HasDerivAt (fun v : ℝ => 1 - v / c) (-1 / c) 0 := by
      have h1 : HasDerivAt (fun v : ℝ => v / c) (1 / c) 0 := by
        simpa using (hasDerivAt_id (0:ℝ)).div_const c
      have h2 := h1.neg
      -- HasDerivAt (fun v => -(v/c)) (-(1/c)) 0; need 1 - v/c form
      have h3 : HasDerivAt (fun v : ℝ => 1 + (-(v / c))) (-(1 / c)) 0 := by
        exact h2.const_add 1
      have hEq1 : (fun v : ℝ => 1 - v / c) = (fun v : ℝ => 1 + (-(v / c))) := by
        funext v; ring
      have hEq2 : (-1:ℝ) / c = -(1 / c) := by field_simp
      rw [hEq1, hEq2]
      exact h3
    have h2 := hinner.log (by norm_num : (1:ℝ) - 0 / c ≠ 0)
    simpa using h2
  have hdiv : HasDerivAt (fun v : ℝ => (-v) / (c - v)) (-1 / c) 0 := by
    have hnum : HasDerivAt (fun v : ℝ => -v) (-1) 0 := (hasDerivAt_id 0).neg
    have hden : HasDerivAt (fun v : ℝ => c - v) (-1) 0 := by
      have h1 : HasDerivAt (fun v : ℝ => -v) (-1) 0 := (hasDerivAt_id 0).neg
      exact h1.const_add c
    have h3 := hnum.div hden (by simp [hcne])
    have hEq : ((-1) * (c - 0) - (-0) * (-1)) / (c - 0) ^ 2 = -1 / c := by
      field_simp
      ring
    rw [hEq] at h3
    exact h3
  have h4 := hlog.add hdiv
  have hEq : (-1:ℝ) / c + (-1) / c = -2 / c := by field_simp; ring
  rw [hEq] at h4
  exact h4

/-- f is NOT C2: its derivative is not differentiable at 0.
    The right one-sided second derivative is 2/c, the left is -2/c. -/
theorem redMap_not_differentiableAt_deriv_zero {c : ℝ} (hc : 0 < c) :
    ¬ DifferentiableAt ℝ (deriv (redMap c)) 0 := by
  intro hd
  -- Right one-sided derivative of g is 2/c.
  have hright : derivWithin (deriv (redMap c)) (Set.Ioi 0) 0 = 2 / c := by
    have h1 := (redMap_right_hasDerivAt_zero hc).hasDerivWithinAt (s := Set.Ioi 0)
    have h2 := h1.congr (s := Set.Ioi 0)
      (fun v hv => by
        show deriv (redMap c) v = Real.log (1 + v / c) + v / (c + v)
        have hvpos : (0:ℝ) < v := hv
        have habs : |v| = v := abs_of_pos hvpos
        rw [redMap_deriv hc v, habs])
      (by
        show deriv (redMap c) 0 = Real.log (1 + 0 / c) + 0 / (c + 0)
        rw [redMap_deriv hc 0]; simp)
    exact h2.derivWithin (uniqueDiffWithinAt_Ioi 0)
  -- Left one-sided derivative of g is -2/c.
  have hleft : derivWithin (deriv (redMap c)) (Set.Iio 0) 0 = -2 / c := by
    have h1 := (redMap_left_hasDerivAt_zero hc).hasDerivWithinAt (s := Set.Iio 0)
    have h2 := h1.congr (s := Set.Iio 0)
      (fun v hv => by
        show deriv (redMap c) v = Real.log (1 - v / c) + -v / (c - v)
        have hvneg : v < (0:ℝ) := hv
        have habs : |v| = -v := abs_of_neg hvneg
        rw [redMap_deriv hc v, habs]
        have e1 : (1:ℝ) + -v / c = 1 - v / c := by ring
        have e2 : (c:ℝ) + -v = c - v := by ring
        rw [e1, e2])
      (by
        show deriv (redMap c) 0 = Real.log (1 - 0 / c) + -0 / (c - 0)
        rw [redMap_deriv hc 0]; simp)
    exact h2.derivWithin (uniqueDiffWithinAt_Iio 0)
  -- Differentiability at 0 forces both one-sided derivatives to equal deriv g 0.
  have h3 : derivWithin (deriv (redMap c)) (Set.Ioi 0) 0
      = deriv (deriv (redMap c)) 0 := by
    exact (hd.hasDerivAt).hasDerivWithinAt.derivWithin (uniqueDiffWithinAt_Ioi 0)
  have h4 : derivWithin (deriv (redMap c)) (Set.Iio 0) 0
      = deriv (deriv (redMap c)) 0 := by
    exact (hd.hasDerivAt).hasDerivWithinAt.derivWithin (uniqueDiffWithinAt_Iio 0)
  rw [hright] at h3
  rw [hleft] at h4
  -- 2/c = deriv g 0 = -2/c, impossible since c > 0.
  have hEq : (2:ℝ) / c = -2 / c := h3.trans h4.symm
  rw [neg_div] at hEq
  have hpos : (0:ℝ) < 2 / c := by positivity
  linarith

/-- ID 3, the theorem: f is C1 but not C2 at 0. -/
theorem redMap_C1_not_C2 {c : ℝ} (hc : 0 < c) :
    Continuous (deriv (redMap c)) ∧ ¬ DifferentiableAt ℝ (deriv (redMap c)) 0 :=
  ⟨redMap_deriv_continuous hc, redMap_not_differentiableAt_deriv_zero hc⟩

end APD64
