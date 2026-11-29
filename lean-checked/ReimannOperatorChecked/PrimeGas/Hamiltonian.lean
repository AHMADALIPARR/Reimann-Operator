-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Prime-mode Hamiltonian — the single-mode energy
-- E(p, k) = k * ln p is unbounded in the occupation k for every prime
-- p, so the Hamiltonian is unbounded and bounded-operator proofs do
-- not apply to it. Self-adjointness and trace-class are obligations,
-- not claimed here. No sorry, no admit, no True-theorems.

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic

namespace ReimannOperatorChecked.PrimeGas

/-- The energy of prime mode p with occupation number k. -/
noncomputable def modeEnergy (p : ℕ) (k : ℕ) : ℝ := (k : ℝ) * Real.log p

/-- The ground state (k = 0) has energy 0. -/
theorem modeEnergy_zero (p : ℕ) : modeEnergy p 0 = 0 := by
  simp [modeEnergy]

/-- The mode energy is strictly increasing in the occupation number. -/
theorem modeEnergy_strictMono {p : ℕ} (hp : 2 ≤ p) :
    StrictMono (modeEnergy p) := by
  intro a b hab
  have hlog : 0 < Real.log p := Real.log_pos (by exact_mod_cast hp)
  simp only [modeEnergy]
  apply mul_lt_mul_of_pos_right _ hlog
  exact_mod_cast hab

/-- The mode energy is unbounded in the occupation number: for every
    bound B there is an occupation k with E(p, k) > B. Hence the
    prime-mode Hamiltonian is unbounded. -/
theorem modeEnergy_unbounded {p : ℕ} (hp : 2 ≤ p) :
    ∀ B : ℝ, ∃ k : ℕ, B < modeEnergy p k := by
  intro B
  have hlog : 0 < Real.log p := Real.log_pos (by exact_mod_cast hp)
  obtain ⟨k, hk⟩ := exists_nat_gt (B / Real.log p)
  refine ⟨k, ?_⟩
  have h1 : (B / Real.log p) * Real.log p = B := by
    field_simp
  have h2 : (B / Real.log p) * Real.log p < (k : ℝ) * Real.log p :=
    mul_lt_mul_of_pos_right hk hlog
  rw [h1] at h2
  exact h2

end ReimannOperatorChecked.PrimeGas
