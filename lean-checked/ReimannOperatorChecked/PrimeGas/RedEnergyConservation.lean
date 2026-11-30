-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- RED nonlinear energy conservation (A8).
--
-- Governing data (RED-EQUILIBRIUM-INVESTIGATION.md, RED-LOG-VERIFICATION.md):
--   C = C_base = 1e-12 F, L = L_base = 1e-9 H, c = 2 * pi * e.
--   f(v) = ln(|v|/c + 1), g(v) = v * f(v),
--   g'(v) = f(v) + |v| / (|v| + c).
-- State form (x = (v, i)), valid where g'(v) != 0:
--   dv/dt = i / (C * g'(v)),  di/dt = v * (1 - f(v)) / L.
-- Energy: H(v, i) = (1/2) * L * i^2 + U(v),
--   U(v) = -C * ∫₀^v s * (1 - f(s)) * g'(s) ds,
-- so U'(v) = -C * v * (1 - f(v)) * g'(v) (fundamental theorem of calculus).
--
-- What is proved here: for any differentiable trajectory (v(t), i(t))
-- satisfying the state-form equations at t (with g'(v(t)) != 0), the
-- energy along the trajectory has derivative 0 at t, hence the energy
-- is constant along any trajectory satisfying the equations everywhere.
-- No assumption equivalent to the conclusion is introduced: the
-- equations of motion and the definition of U are the only inputs,
-- and dH/dt = 0 is derived from them by the chain rule and algebra.

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

open MeasureTheory intervalIntegral Topology

namespace ReimannOperatorChecked.PrimeGas

/-- The RED scale constant c = 2 * pi * e (volts, Vref = 1 V).
    Verified value: c = 17.079468445347132. -/
noncomputable def redC : ℝ := 2 * Real.pi * Real.exp 1

/-- Base capacitance C_base = 1e-12 F. -/
noncomputable def redCap : ℝ := 1 / 10 ^ 12

/-- Base inductance L_base = 1e-9 H. -/
noncomputable def redInd : ℝ := 1 / 10 ^ 9

/-- f(v) = ln(|v|/c + 1), the RED frequency shift (dimensionless). -/
noncomputable def redF (v : ℝ) : ℝ := Real.log (|v| / redC + 1)

/-- g(v) = v * f(v). -/
noncomputable def redG (v : ℝ) : ℝ := v * redF v

/-- g'(v) = f(v) + |v| / (|v| + c), the derivative of g away from the
    kink at 0 (and the continuous extension at 0, where it is 0). -/
noncomputable def redGderiv (v : ℝ) : ℝ := redF v + |v| / (|v| + redC)

/-- The derivative of the potential: U'(v) = -C * v * (1 - f(v)) * g'(v).
    This is the integrand of U, negated by C; it is proved below (not
    assumed) to be the derivative of `redPotential` via FTC. -/
noncomputable def redPotentialDeriv (v : ℝ) : ℝ :=
  -redCap * (v * (1 - redF v) * redGderiv v)

/-- The potential U(v) = -C * ∫₀^v s * (1 - f(s)) * g'(s) ds. -/
noncomputable def redPotential (v : ℝ) : ℝ :=
  -redCap * ∫ s in (0)..v, s * (1 - redF s) * redGderiv s

/-- The RED energy H(v, i) = (1/2) * L * i^2 + U(v). -/
noncomputable def redEnergy (v i : ℝ) : ℝ := (1 / 2) * redInd * i ^ 2 + redPotential v

theorem redC_pos : 0 < redC := by
  unfold redC
  positivity

theorem redC_ne : redC ≠ 0 := ne_of_gt redC_pos

theorem redCap_pos : 0 < redCap := by
  unfold redCap
  positivity

theorem redCap_ne : redCap ≠ 0 := ne_of_gt redCap_pos

theorem redInd_pos : 0 < redInd := by
  unfold redInd
  positivity

theorem redInd_ne : redInd ≠ 0 := ne_of_gt redInd_pos

theorem continuous_redF : Continuous redF := by
  unfold redF
  apply Continuous.log
  · fun_prop
  · intro x
    have h1 : 0 ≤ |x| / redC := div_nonneg (abs_nonneg x) (le_of_lt redC_pos)
    have h2 : (0 : ℝ) < |x| / redC + 1 := by linarith
    exact ne_of_gt h2

theorem continuous_redGderiv : Continuous redGderiv := by
  unfold redGderiv
  apply Continuous.add continuous_redF
  apply Continuous.div continuous_abs
  · fun_prop
  · intro x
    have h1 : 0 ≤ |x| := abs_nonneg x
    have h2 : (0 : ℝ) < |x| + redC := by linarith [redC_pos]
    exact ne_of_gt h2

theorem continuous_redIntegrand :
    Continuous (fun s => s * (1 - redF s) * redGderiv s) := by
  apply Continuous.mul
  · apply Continuous.mul continuous_id
    exact continuous_const.sub continuous_redF
  · exact continuous_redGderiv

/-- The potential is differentiable with derivative `redPotentialDeriv`:
    the fundamental theorem of calculus applied to the integral
    definition of U. -/
theorem hasDerivAt_redPotential (v : ℝ) :
    HasDerivAt redPotential (redPotentialDeriv v) v := by
  have hInt : IntervalIntegrable (fun s => s * (1 - redF s) * redGderiv s) volume 0 v :=
    continuous_redIntegrand.intervalIntegrable 0 v
  have hMeas : StronglyMeasurableAtFilter (fun s => s * (1 - redF s) * redGderiv s)
      (𝓝 v) volume :=
    continuous_redIntegrand.stronglyMeasurableAtFilter volume (𝓝 v)
  have hCont : ContinuousAt (fun s => s * (1 - redF s) * redGderiv s) v :=
    continuous_redIntegrand.continuousAt
  have h := intervalIntegral.integral_hasDerivAt_right hInt hMeas hCont
  exact h.const_mul (-redCap)

/-- `deriv redPotential = redPotentialDeriv` as functions. -/
theorem deriv_redPotential : deriv redPotential = redPotentialDeriv := by
  funext v
  exact (hasDerivAt_redPotential v).deriv

/-- The potential is differentiable everywhere. -/
theorem differentiable_redPotential : Differentiable ℝ redPotential :=
  fun v => (hasDerivAt_redPotential v).differentiableAt

/-- A8 (algebraic core, proved): along any differentiable trajectory
    satisfying the RED state-form equations at `t`, the energy has
    derivative 0 at `t`. The proof is the chain rule plus the
    cancellation L * i * (v(1-f)/L) + (-C * v(1-f)g') * (i/(C g')) = 0. -/
theorem redEnergy_hasDerivAt_zero {v i : ℝ → ℝ} {t : ℝ} {v' i' : ℝ}
    (hv : HasDerivAt v v' t) (hi : HasDerivAt i i' t)
    (hv_eq : v' = i t / (redCap * redGderiv (v t)))
    (hi_eq : i' = v t * (1 - redF (v t)) / redInd)
    (hg : redGderiv (v t) ≠ 0) :
    HasDerivAt (fun t => redEnergy (v t) (i t)) 0 t := by
  have hU : HasDerivAt redPotential (redPotentialDeriv (v t)) (v t) :=
    hasDerivAt_redPotential (v t)
  have hUv : HasDerivAt (fun t => redPotential (v t))
      (redPotentialDeriv (v t) * v') t :=
    hU.comp t hv
  have hI : HasDerivAt (fun t => (1 / 2) * redInd * (i t) ^ 2)
      ((1 / 2) * redInd * (2 * i t * i')) t := by
    have h2 : HasDerivAt (fun t => (i t) ^ 2) (2 * i t * i') t := by
      simp only [pow_two]
      have h2' : HasDerivAt (fun t => i t * i t) (i' * i t + i t * i') t := hi.mul hi
      convert h2' using 1
      ring
    exact h2.const_mul ((1 / 2) * redInd)
  have hTot := hI.add hUv
  have hval : (1 / 2) * redInd * (2 * i t * i') + redPotentialDeriv (v t) * v' = 0 := by
    have hC : redCap ≠ 0 := redCap_ne
    have hL : redInd ≠ 0 := redInd_ne
    rw [hi_eq, hv_eq]
    unfold redPotentialDeriv
    field_simp
    ring
  have hTot' : HasDerivAt (fun t => redEnergy (v t) (i t))
      ((1 / 2) * redInd * (2 * i t * i') + redPotentialDeriv (v t) * v') t := hTot
  rw [hval] at hTot'
  exact hTot'

/-- A8, derivative form: dH/dt = 0 along a trajectory satisfying the
    state-form equations at `t`. -/
theorem redEnergy_deriv_zero {v i : ℝ → ℝ} {t : ℝ} {v' i' : ℝ}
    (hv : HasDerivAt v v' t) (hi : HasDerivAt i i' t)
    (hv_eq : v' = i t / (redCap * redGderiv (v t)))
    (hi_eq : i' = v t * (1 - redF (v t)) / redInd)
    (hg : redGderiv (v t) ≠ 0) :
    deriv (fun t => redEnergy (v t) (i t)) t = 0 :=
  (redEnergy_hasDerivAt_zero hv hi hv_eq hi_eq hg).deriv

/-- A8, constancy form: the energy is constant along any trajectory
    satisfying the RED state-form equations at every time. -/
theorem redEnergy_const {v i : ℝ → ℝ}
    (hv : ∀ t, DifferentiableAt ℝ v t) (hi : ∀ t, DifferentiableAt ℝ i t)
    (hveq : ∀ t, HasDerivAt v (i t / (redCap * redGderiv (v t))) t)
    (hieq : ∀ t, HasDerivAt i (v t * (1 - redF (v t)) / redInd) t)
    (hg : ∀ t, redGderiv (v t) ≠ 0) (s t : ℝ) :
    redEnergy (v s) (i s) = redEnergy (v t) (i t) := by
  have hdiff : Differentiable ℝ (fun t => redEnergy (v t) (i t)) := by
    intro t
    have h1 : DifferentiableAt ℝ (fun t => redPotential (v t)) t :=
      (differentiable_redPotential (v t)).comp t (hv t)
    have h2 : DifferentiableAt ℝ (fun t => (1 / 2) * redInd * (i t) ^ 2) t := by
      apply DifferentiableAt.const_mul
      have hm : DifferentiableAt ℝ (fun t => i t * i t) t := (hi t).mul (hi t)
      have h2' : DifferentiableAt ℝ (fun t => (i t) ^ 2) t := by
        simp only [pow_two]
        exact hm
      exact h2'
    exact h2.add h1
  apply is_const_of_deriv_eq_zero hdiff _ s t
  intro t
  have h1 := hveq t
  have h2 := hieq t
  have hv' : HasDerivAt v (i t / (redCap * redGderiv (v t))) t := h1
  have hi' : HasDerivAt i (v t * (1 - redF (v t)) / redInd) t := h2
  exact redEnergy_deriv_zero hv' hi' rfl rfl (hg t)

#print axioms redEnergy_hasDerivAt_zero
#print axioms redEnergy_deriv_zero
#print axioms redEnergy_const

end ReimannOperatorChecked.PrimeGas
