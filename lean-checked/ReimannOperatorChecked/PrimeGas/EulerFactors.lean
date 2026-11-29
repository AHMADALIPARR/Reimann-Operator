-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Euler factors — for a prime p and real s > 0, the
-- Euler factor 1 / (1 - p^(-s)) is positive and greater than 1.
-- No sorry, no admit, no True-theorems.

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

namespace ReimannOperatorChecked.PrimeGas

/-- For a prime p (hence p ≥ 2) and s > 0, p^(-s) is strictly between
    0 and 1. -/
theorem rpow_neg_lt_one {p : ℕ} (hp : 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    0 < (p : ℝ) ^ (-s) ∧ (p : ℝ) ^ (-s) < 1 := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast (by omega : 0 < p)
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp
  constructor
  · exact Real.rpow_pos_of_pos hp0 _
  · exact Real.rpow_lt_one_of_one_lt_of_neg hp1 (by linarith)

/-- The Euler factor 1 / (1 - p^(-s)) is positive. -/
theorem euler_factor_pos {p : ℕ} (hp : 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    0 < 1 / (1 - (p : ℝ) ^ (-s)) := by
  have h := rpow_neg_lt_one hp hs
  apply div_pos zero_lt_one
  linarith

/-- The Euler factor 1 / (1 - p^(-s)) is greater than 1. -/
theorem euler_factor_gt_one {p : ℕ} (hp : 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    1 < 1 / (1 - (p : ℝ) ^ (-s)) := by
  have h := rpow_neg_lt_one hp hs
  rw [one_lt_div (by linarith : (0 : ℝ) < 1 - (p : ℝ) ^ (-s))]
  linarith

/-- Each Euler factor is monotone in the prime: a larger prime gives a
    smaller factor (for fixed s > 0). -/
theorem euler_factor_antitone {p q : ℕ} (hp : 2 ≤ p) (hpq : p ≤ q)
    {s : ℝ} (hs : 0 < s) :
    1 / (1 - (q : ℝ) ^ (-s)) ≤ 1 / (1 - (p : ℝ) ^ (-s)) := by
  have h1 := rpow_neg_lt_one hp hs
  have hq : 2 ≤ q := le_trans hp hpq
  have h2 := rpow_neg_lt_one hq hs
  have hpq' : (p : ℝ) ≤ q := by exact_mod_cast hpq
  have hmono : (q : ℝ) ^ (-s) ≤ (p : ℝ) ^ (-s) := by
    apply Real.rpow_le_rpow_of_nonpos (by exact_mod_cast (show 0 < p from by omega)) hpq' (by linarith)
  apply div_le_div_of_nonneg_left zero_le_one (by linarith) (by linarith)

end ReimannOperatorChecked.PrimeGas
