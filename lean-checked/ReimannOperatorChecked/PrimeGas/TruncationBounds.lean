-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Truncation bounds — the elementary Taylor inequality
-- -ln(1-x) ≤ x + x^2 for 0 ≤ x ≤ 1/2, and the Euler-factor
-- monotonicity that bounds the tail. The full truncation bound over
-- all primes above 311 (the prime sum plus the integral estimate) is
-- an obligation, not claimed here. No sorry, no admit, no True-theorems.

import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic
import ReimannOperatorChecked.PrimeGas.EulerFactors

namespace ReimannOperatorChecked.PrimeGas

/-- The Taylor inequality: -ln(1-x) ≤ x + x^2 for 0 ≤ x ≤ 1/2.
    Proved by showing f(x) = x + x^2 + ln(1-x) has f(0) = 0 and
    f'(x) = x(1-2x)/(1-x) ≥ 0 on (0, 1/2). -/
theorem neg_log_le {x : ℝ} (hx0 : 0 ≤ x) (hx1 : x ≤ 1 / 2) :
    -Real.log (1 - x) ≤ x + x ^ 2 := by
  let f : ℝ → ℝ := fun t => t + t ^ 2 + Real.log (1 - t)
  have hderiv : ∀ t ∈ Set.Ioo (0:ℝ) (1/2),
      HasDerivAt f (t * (1 - 2 * t) / (1 - t)) t := by
    intro t ht
    have ht1 : (1:ℝ) - t ≠ 0 := by
      have h2 := ht.2
      linarith
    have h1 : HasDerivAt (fun u : ℝ => u) 1 t := hasDerivAt_id t
    have h2 : HasDerivAt (fun u : ℝ => u ^ 2) (2 * t) t := by
      simpa using hasDerivAt_pow 2 t
    have h3 : HasDerivAt (fun u : ℝ => Real.log (1 - u)) (-1 / (1 - t)) t := by
      have h := ((hasDerivAt_id t).const_sub 1).log ht1
      simpa using h
    have h4 := (h1.add h2).add h3
    have heq2 : t * (1 - 2 * t) / (1 - t) = 1 + 2 * t + -1 / (1 - t) := by
      field_simp
      ring
    exact h4.congr_deriv heq2.symm
  have hcont : ContinuousOn f (Set.Icc (0:ℝ) (1/2)) := by
    intro t ht
    apply ContinuousAt.continuousWithinAt
    apply ContinuousAt.add
    · apply ContinuousAt.add continuousAt_id
      exact (continuousAt_id.pow 2)
    · apply ContinuousAt.log
      · exact continuousAt_const.sub continuousAt_id
      · have hlt : t < 1 := by
          have := ht.2
          linarith
        linarith
  have hdiff : DifferentiableOn ℝ f (interior (Set.Icc (0:ℝ) (1/2))) := by
    intro t ht
    rw [interior_Icc] at ht
    exact (hderiv t ht).differentiableAt.differentiableWithinAt
  have hnonneg : ∀ t ∈ interior (Set.Icc (0:ℝ) (1/2)), 0 ≤ deriv f t := by
    intro t ht
    rw [interior_Icc] at ht
    rw [(hderiv t ht).deriv]
    have ht0 : 0 < t := ht.1
    have ht2 : t < 1/2 := ht.2
    have hden : (0:ℝ) < 1 - t := by linarith
    apply div_nonneg _ (le_of_lt hden)
    apply mul_nonneg (le_of_lt ht0)
    linarith
  have hmono : MonotoneOn f (Set.Icc (0:ℝ) (1/2)) :=
    monotoneOn_of_deriv_nonneg (convex_Icc (0:ℝ) (1/2)) hcont hdiff hnonneg
  have h0 : f 0 = 0 := by simp [f]
  have hle := hmono (by norm_num : (0:ℝ) ∈ Set.Icc 0 (1/2))
    (by constructor <;> linarith : x ∈ Set.Icc (0:ℝ) (1/2))
    (by linarith : (0:ℝ) ≤ x)
  rw [h0] at hle
  simp only [f] at hle
  linarith

/-- For a prime above 311, the Euler factor is bounded above by the
    factor at 311 (monotonicity in the prime). -/
theorem euler_factor_tail_bound {p : ℕ} (hp : 311 < p) {s : ℝ} (hs : 0 < s) :
    1 / (1 - (p : ℝ) ^ (-s)) ≤ 1 / (1 - (311 : ℝ) ^ (-s)) := by
  apply euler_factor_antitone (by norm_num : 2 ≤ 311) (by exact_mod_cast (Nat.le_of_lt hp)) hs

end ReimannOperatorChecked.PrimeGas
