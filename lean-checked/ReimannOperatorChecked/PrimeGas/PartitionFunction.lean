-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Partition function — the finite Euler product
-- Z64(s) = ∏_{p ∈ P64} 1 / (1 - p^(-s)) is positive for s > 0, and
-- log Z64(s) is the sum of the log Euler factors. The infinite product
-- identity Tr(exp(-sH)) = ζ(s) is NOT claimed here; it is an obligation,
-- not a theorem. No sorry, no admit, no True-theorems.

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import ReimannOperatorChecked.PrimeGas.PrimeSpectrum
import ReimannOperatorChecked.PrimeGas.EulerFactors

namespace ReimannOperatorChecked.PrimeGas

/-- Every element of P64 is at least 2. -/
theorem P64_two_le {p : ℕ} (hp : p ∈ P64.toFinset) : 2 ≤ p := by
  have hp' : p ∈ P64 := List.mem_toFinset.mp hp
  have hprime : Nat.Prime p := by
    have h := P64_all_prime
    rw [List.all_eq_true] at h
    exact of_decide_eq_true (h p hp')
  exact Nat.Prime.two_le hprime

/-- The finite partition function Z64(s): the Euler product over the
    first 64 primes. -/
noncomputable def Z64 (s : ℝ) : ℝ :=
  ∏ p ∈ P64.toFinset, 1 / (1 - (p : ℝ) ^ (-s))

/-- Z64(s) is positive for s > 0. -/
theorem Z64_pos {s : ℝ} (hs : 0 < s) : 0 < Z64 s := by
  apply Finset.prod_pos
  intro p hp
  exact euler_factor_pos (P64_two_le hp) hs

/-- log Z64(s) is the sum of the log Euler factors. -/
theorem logZ64_eq {s : ℝ} (hs : 0 < s) :
    Real.log (Z64 s) =
      ∑ p ∈ P64.toFinset, -Real.log (1 - (p : ℝ) ^ (-s)) := by
  have hne : ∀ p ∈ P64.toFinset, (1 : ℝ) / (1 - (p : ℝ) ^ (-s)) ≠ 0 := by
    intro p hp
    exact ne_of_gt (euler_factor_pos (P64_two_le hp) hs)
  rw [Z64, Real.log_prod hne]
  apply Finset.sum_congr rfl
  intro p hp
  have hpos : (0 : ℝ) < 1 - (p : ℝ) ^ (-s) := by
    have h := rpow_neg_lt_one (P64_two_le hp) hs
    linarith
  rw [Real.log_div (by norm_num : (1:ℝ) ≠ 0) (ne_of_gt hpos), Real.log_one,
    zero_sub]

/-- Z64(s) is greater than 1 for s > 0 (every factor exceeds 1).
    Proved through the log: log Z64(s) is a sum of positive terms. -/
theorem Z64_gt_one {s : ℝ} (hs : 0 < s) : 1 < Z64 s := by
  rw [← Real.log_pos_iff (Z64_pos hs).le, logZ64_eq hs]
  apply Finset.sum_pos
  · intro p hp
    have h := rpow_neg_lt_one (P64_two_le hp) hs
    have hpow : (0 : ℝ) < (p : ℝ) ^ (-s) := h.1
    have hlt1 : (p : ℝ) ^ (-s) < 1 := h.2
    have h1 : (0 : ℝ) < 1 - (p : ℝ) ^ (-s) := by linarith
    have h2 : (1 : ℝ) - (p : ℝ) ^ (-s) < 1 := by linarith
    have hlog : Real.log (1 - (p : ℝ) ^ (-s)) < 0 := Real.log_neg h1 h2
    linarith
  · exact ⟨2, List.mem_toFinset.mpr (by decide)⟩

end ReimannOperatorChecked.PrimeGas
