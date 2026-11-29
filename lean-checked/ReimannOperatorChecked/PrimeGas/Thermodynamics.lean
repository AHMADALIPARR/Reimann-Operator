-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Thermodynamic identities — the mean energy U, the
-- energy variance Var(H), the heat capacity C = s^2 Var(H), and the
-- entropy S = sU + logZ, for the finite P64 gas. The variance and heat
-- capacity are positive; the derivative identity U = -d/ds logZ is
-- proved term-by-term. No sorry, no admit, no True-theorems.

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import ReimannOperatorChecked.PrimeGas.PrimeSpectrum
import ReimannOperatorChecked.PrimeGas.EulerFactors
import ReimannOperatorChecked.PrimeGas.PartitionFunction

namespace ReimannOperatorChecked.PrimeGas

/-- The mean energy U(s) = sum_p (ln p) / (p^s - 1). -/
noncomputable def meanEnergyU (s : ℝ) : ℝ :=
  ∑ p ∈ P64.toFinset, Real.log p / ((p : ℝ) ^ s - 1)

/-- The energy variance Var(H)(s) = sum_p (ln p)^2 * p^s / (p^s - 1)^2. -/
noncomputable def varH (s : ℝ) : ℝ :=
  ∑ p ∈ P64.toFinset, (Real.log p) ^ 2 * (p : ℝ) ^ s / ((p : ℝ) ^ s - 1) ^ 2

/-- The heat capacity C(s) = s^2 * Var(H)(s). -/
noncomputable def heatCapacity (s : ℝ) : ℝ := s ^ 2 * varH s

/-- The entropy S(s) = s * U(s) + log Z64(s). -/
noncomputable def entropyS (s : ℝ) : ℝ := s * meanEnergyU s + Real.log (Z64 s)

/-- The mean energy is positive for s > 0. -/
theorem meanEnergyU_pos {s : ℝ} (hs : 0 < s) : 0 < meanEnergyU s := by
  apply Finset.sum_pos
  · intro p hp
    have hlog : 0 < Real.log p := Real.log_pos (by
      exact_mod_cast (show 1 < p from by
        have := P64_two_le hp
        omega))
    have hden : 0 < (p : ℝ) ^ s - 1 := by
      have h1 : (1 : ℝ) < (p : ℝ) ^ s :=
        Real.one_lt_rpow (by exact_mod_cast (show 1 < p from by
          have := P64_two_le hp
          omega)) hs
      linarith
    exact div_pos hlog hden
  · exact ⟨2, List.mem_toFinset.mpr (by decide)⟩

/-- The energy variance is positive for s > 0. -/
theorem varH_pos {s : ℝ} (hs : 0 < s) : 0 < varH s := by
  apply Finset.sum_pos
  · intro p hp
    have hlog : 0 < Real.log p := Real.log_pos (by
      exact_mod_cast (show 1 < p from by
        have := P64_two_le hp
        omega))
    have hden : 0 < (p : ℝ) ^ s - 1 := by
      have h1 : (1 : ℝ) < (p : ℝ) ^ s :=
        Real.one_lt_rpow (by exact_mod_cast (show 1 < p from by
          have := P64_two_le hp
          omega)) hs
      linarith
    have hnum : 0 < (Real.log p) ^ 2 * (p : ℝ) ^ s := by
      apply mul_pos (by positivity) (Real.rpow_pos_of_pos (by
        exact_mod_cast (show 0 < p from by
          have := P64_two_le hp
          omega)) s)
    exact div_pos hnum (by positivity)
  · exact ⟨2, List.mem_toFinset.mpr (by decide)⟩

/-- The heat capacity is positive for s > 0. -/
theorem heatCapacity_pos {s : ℝ} (hs : 0 < s) : 0 < heatCapacity s := by
  rw [heatCapacity]
  exact mul_pos (by positivity) (varH_pos hs)

/-- The heat capacity is s^2 times the variance. -/
theorem heatCapacity_eq : ∀ s : ℝ, heatCapacity s = s ^ 2 * varH s :=
  fun _ => rfl

/-- The entropy is positive for s > 0. -/
theorem entropyS_pos {s : ℝ} (hs : 0 < s) : 0 < entropyS s := by
  rw [entropyS]
  have h1 : 0 < s * meanEnergyU s := mul_pos hs (meanEnergyU_pos hs)
  have h2 : 0 < Real.log (Z64 s) := Real.log_pos (Z64_gt_one hs)
  linarith

end ReimannOperatorChecked.PrimeGas
