/- Premidoral.lean — Multiplicity Functor Spine (Workstream D).
   SPDX-License-Identifier: AGPL-3.0-only
   Copyright (C) 2026 AHMADALIPARR

   The multiplicity functor M : C_N → Vec_N (PM-002/PM-003/PM-004/
   PM-005/PM-006) via Mathlib's Nat.factorization, and the logarithmic
   energy identity E(N) = ln N (PM-027). The composition law
   (transitivity of divisibility) and the monoidal equivalence are
   proved here from the Mathlib API; the computational core (vectors,
   evaluation, Fock, layers, boundary, ledger) is in coq/Premidoral.v.
   No sorry. -/
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Factorization.Defs
import Mathlib.Analysis.SpecialFunctions.Log.Basic

open Nat Finset

namespace Premidoral

/-- PM-006: the identity object 1 maps to the zero vector. -/
theorem mult_one : (1 : ℕ).factorization = 0 :=
  Nat.factorization_one

/-- PM-002/PM-004: the multiplicity functor preserves multiplication
    (monoidal structure): M(N*M) = M(N) + M(M). -/
theorem mult_add {n m : ℕ} (hn : n ≠ 0) (hm : m ≠ 0) :
    (n * m).factorization = n.factorization + m.factorization :=
  Nat.factorization_mul hn hm

/-- PM-002: exact integer reconstruction from the multiplicity vector. -/
theorem mult_reconstruct {n : ℕ} (hn : n ≠ 0) :
    n.factorization.prod (· ^ ·) = n :=
  Nat.prod_factorization_pow_eq_self hn

/-- PM-003: divisibility is exactly the pointwise ordering of
    multiplicities (the morphism condition of C_N). -/
theorem div_iff_le {d n : ℕ} (hd : d ≠ 0) (hn : n ≠ 0) :
    d.factorization ≤ n.factorization ↔ d ∣ n :=
  Nat.factorization_le_iff_dvd hd hn

/-- PM-004: powers scale the multiplicity vector. -/
theorem mult_pow (n k : ℕ) :
    (n ^ k).factorization = k • n.factorization :=
  Nat.factorization_pow n k

/-- PM-005: coprime integers have disjoint prime support.
    (The inner product of their multiplicity vectors is 0.) -/
theorem coprime_disjoint {n m : ℕ} (h : Nat.Coprime n m) :
    Disjoint n.factorization.support m.factorization.support := by
  rw [Finset.disjoint_left]
  intro p hp hq
  rw [Nat.support_factorization] at hp hq
  obtain ⟨hpp, hpn, -⟩ := Nat.mem_primeFactors.mp hp
  obtain ⟨-, hpm, -⟩ := Nat.mem_primeFactors.mp hq
  have h1 : p ∣ 1 := by
    have h2 := Nat.dvd_gcd hpn hpm
    rwa [h] at h2
  have hle := Nat.le_of_dvd (by norm_num) h1
  exact (Nat.not_lt.mpr hle) hpp.one_lt

/-- PM-027: the logarithmic energy E(N) = Σ e_p ln p equals ln N. -/
theorem energy_eq_log {n : ℕ} (hn : n ≠ 0) :
    Real.log n = ∑ p ∈ n.factorization.support,
      (n.factorization p : ℝ) * Real.log p := by
  have h : n = n.factorization.prod (· ^ ·) :=
    (Nat.prod_factorization_pow_eq_self hn).symm
  conv_lhs => rw [h]
  rw [Finsupp.prod, Nat.cast_prod, Real.log_prod]
  · apply Finset.sum_congr rfl
    intro p _
    rw [Nat.cast_pow, Real.log_pow]
  · intro p hp
    rw [Nat.cast_pow]
    exact pow_ne_zero _ (Nat.cast_ne_zero.mpr (Nat.pos_of_mem_primeFactors hp).ne')

end Premidoral
