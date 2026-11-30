-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- v1.1.0 Gate 1: Thermodynamic differentiation, for an arbitrary finite
-- set P of primes (not hardcoded P64). The partition function, its log,
-- the mean energy U, the variance, the heat capacity, the free energy F
-- and the entropy S, with the derivative identities proved term-by-term:
--   U = -d/ds log Z,  d^2/ds^2 log Z = Var(H),  C = s^2 Var(H) >= 0.
-- No True-theorems.

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace ReimannOperatorChecked.PrimeGas

/-- The partition function over an arbitrary finite set P of primes. -/
noncomputable def Zgen (P : Finset ℕ) (s : ℝ) : ℝ :=
  ∏ p ∈ P, 1 / (1 - (p : ℝ) ^ (-s))

/-- log Z over an arbitrary finite set P of primes. -/
noncomputable def logZgen (P : Finset ℕ) (s : ℝ) : ℝ :=
  ∑ p ∈ P, -Real.log (1 - (p : ℝ) ^ (-s))

/-- The mean energy U over an arbitrary finite set P of primes. -/
noncomputable def Ugen (P : Finset ℕ) (s : ℝ) : ℝ :=
  ∑ p ∈ P, Real.log p / ((p : ℝ) ^ s - 1)

/-- The energy variance over an arbitrary finite set P of primes. -/
noncomputable def Vargen (P : Finset ℕ) (s : ℝ) : ℝ :=
  ∑ p ∈ P, (Real.log p) ^ 2 * (p : ℝ) ^ s / ((p : ℝ) ^ s - 1) ^ 2

/-- The heat capacity over an arbitrary finite set P of primes. -/
noncomputable def Cgen (P : Finset ℕ) (s : ℝ) : ℝ := s ^ 2 * Vargen P s

/-- The free energy F = -log Z / s. -/
noncomputable def Fgen (P : Finset ℕ) (s : ℝ) : ℝ := -logZgen P s / s

/-- The entropy S = sU + log Z. -/
noncomputable def Sgen (P : Finset ℕ) (s : ℝ) : ℝ :=
  s * Ugen P s + logZgen P s

/-- For a prime p (hence p ≥ 2) and s > 0, p^(-s) is strictly between
    0 and 1. (General version of `rpow_neg_lt_one`, restated for the
    general prime set.) -/
theorem rpow_neg_lt_one_gen {p : ℕ} (hp : 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    0 < (p : ℝ) ^ (-s) ∧ (p : ℝ) ^ (-s) < 1 := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast (by omega : 0 < p)
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp
  constructor
  · exact Real.rpow_pos_of_pos hp0 _
  · exact Real.rpow_lt_one_of_one_lt_of_neg hp1 (by linarith)

/-- The partition function over P is positive for s > 0. -/
theorem Zgen_pos (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    0 < Zgen P s := by
  apply Finset.prod_pos
  intro p hp
  have h := rpow_neg_lt_one_gen (hP p hp) hs
  apply div_pos zero_lt_one
  linarith

/-- log Z over P equals the log of the partition function. -/
theorem logZgen_eq_log (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    logZgen P s = Real.log (Zgen P s) := by
  have hne : ∀ p ∈ P, (1 : ℝ) / (1 - (p : ℝ) ^ (-s)) ≠ 0 := by
    intro p hp
    have h := rpow_neg_lt_one_gen (hP p hp) hs
    exact ne_of_gt (div_pos zero_lt_one (by linarith))
  rw [Zgen, Real.log_prod hne]
  apply Finset.sum_congr rfl
  intro p hp
  have hpos : (0 : ℝ) < 1 - (p : ℝ) ^ (-s) := by
    have h := rpow_neg_lt_one_gen (hP p hp) hs
    linarith
  rw [Real.log_div (by norm_num : (1:ℝ) ≠ 0) (ne_of_gt hpos), Real.log_one,
    zero_sub]

/-- log Z over P is positive for s > 0 when P is nonempty. -/
theorem logZgen_pos (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p) (hne : P.Nonempty)
    {s : ℝ} (hs : 0 < s) : 0 < logZgen P s := by
  apply Finset.sum_pos
  · intro p hp
    have h := rpow_neg_lt_one_gen (hP p hp) hs
    have h1 : (0 : ℝ) < 1 - (p : ℝ) ^ (-s) := by linarith
    have h2 : (1 : ℝ) - (p : ℝ) ^ (-s) < 1 := by linarith
    have hlog : Real.log (1 - (p : ℝ) ^ (-s)) < 0 := Real.log_neg h1 h2
    linarith
  · exact hne

/-- Key algebraic identity: (log p * p^(-s)) / (1 - p^(-s)) = log p / (p^s - 1). -/
theorem eulerLog_deriv_simplify {p : ℕ} (hp : 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    (Real.log p * (p : ℝ) ^ (-s)) / (1 - (p : ℝ) ^ (-s)) =
      Real.log p / ((p : ℝ) ^ s - 1) := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast (by omega : 0 < p)
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp
  have hps : (0 : ℝ) < (p : ℝ) ^ s := Real.rpow_pos_of_pos hp0 s
  have hps0 : (p : ℝ) ^ s ≠ 0 := ne_of_gt hps
  have hps1 : (p : ℝ) ^ s - 1 ≠ 0 := by
    have h1 : (1 : ℝ) < (p : ℝ) ^ s := Real.one_lt_rpow hp1 hs
    linarith
  have hneg : (p : ℝ) ^ (-s) = ((p : ℝ) ^ s)⁻¹ := Real.rpow_neg (le_of_lt hp0) s
  rw [hneg]
  field_simp

/-- The derivative of a single Euler-factor log term:
    d/ds [-log(1 - p^(-s))] = -log(p) / (p^s - 1). -/
theorem hasDerivAt_eulerLog_term {p : ℕ} (hp : 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    HasDerivAt (fun t => -Real.log (1 - (p : ℝ) ^ (-t)))
      (-(Real.log p / ((p : ℝ) ^ s - 1))) s := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast (by omega : 0 < p)
  have hpow : 0 < (p : ℝ) ^ (-s) ∧ (p : ℝ) ^ (-s) < 1 :=
    rpow_neg_lt_one_gen hp hs
  have hden : (1 : ℝ) - (p : ℝ) ^ (-s) ≠ 0 := by
    have : (0 : ℝ) < 1 - (p : ℝ) ^ (-s) := by linarith
    linarith
  -- derivative of t ↦ (p:ℝ)^(-t) is log(p) * (-1) * (p:ℝ)^(-s)
  have h1 : HasDerivAt (fun t => (p : ℝ) ^ (-t))
      (Real.log p * (-1) * (p : ℝ) ^ (-s)) s :=
    HasDerivAt.const_rpow hp0 (hasDerivAt_neg' s)
  -- derivative of t ↦ 1 - (p:ℝ)^(-t) is log(p) * (p:ℝ)^(-s)
  have h2 : HasDerivAt (fun t => 1 - (p : ℝ) ^ (-t))
      (Real.log p * (p : ℝ) ^ (-s)) s := by
    have h := h1.const_sub 1
    simpa using h
  -- derivative of t ↦ -log(1 - (p:ℝ)^(-t))
  have h3 : HasDerivAt (fun t => -Real.log (1 - (p : ℝ) ^ (-t)))
      (-((Real.log p * (p : ℝ) ^ (-s)) / (1 - (p : ℝ) ^ (-s)))) s := by
    have hlog := h2.log hden
    have hneg := hlog.neg
    exact hneg
  -- simplify the derivative to -log(p) / (p^s - 1)
  rw [eulerLog_deriv_simplify hp hs] at h3
  exact h3

/-- The derivative of log Z over P is -U. -/
theorem hasDerivAt_logZgen (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p)
    {s : ℝ} (hs : 0 < s) :
    HasDerivAt (logZgen P) (-(Ugen P s)) s := by
  have hsum : HasDerivAt (fun t => ∑ p ∈ P, -Real.log (1 - (p : ℝ) ^ (-t)))
      (∑ p ∈ P, -(Real.log p / ((p : ℝ) ^ s - 1))) s := by
    apply HasDerivAt.fun_sum
    intro p hp
    exact hasDerivAt_eulerLog_term (hP p hp) hs
  have hU : (∑ p ∈ P, -(Real.log p / ((p : ℝ) ^ s - 1))) = -(Ugen P s) := by
    rw [Ugen, Finset.sum_neg_distrib]
  rw [hU] at hsum
  exact hsum

/-- U = -d/ds log Z. -/
theorem Ugen_eq_neg_deriv_logZgen (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p)
    {s : ℝ} (hs : 0 < s) :
    Ugen P s = -deriv (logZgen P) s := by
  have h := hasDerivAt_logZgen P hP hs
  rw [h.deriv]
  ring

/-- The derivative of a single mean-energy term:
    d/ds [log(p) / (p^s - 1)] = -(log p)^2 * p^s / (p^s - 1)^2. -/
theorem hasDerivAt_Ugen_term {p : ℕ} (hp : 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    HasDerivAt (fun t => Real.log p / ((p : ℝ) ^ t - 1))
      (-((Real.log p) ^ 2 * (p : ℝ) ^ s / ((p : ℝ) ^ s - 1) ^ 2)) s := by
  have hp0 : (0 : ℝ) < p := by exact_mod_cast (by omega : 0 < p)
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp
  have hps : (0 : ℝ) < (p : ℝ) ^ s := Real.rpow_pos_of_pos hp0 s
  have hps1 : (1 : ℝ) < (p : ℝ) ^ s := Real.one_lt_rpow hp1 hs
  have hden : (p : ℝ) ^ s - 1 ≠ 0 := by linarith
  -- derivative of t ↦ (p:ℝ)^t - 1 is (p:ℝ)^s * log(p)
  have h1 : HasDerivAt (fun t => (p : ℝ) ^ t - 1)
      ((p : ℝ) ^ s * Real.log p) s := by
    have hbase : HasDerivAt (fun t => (p : ℝ) ^ t)
        ((p : ℝ) ^ s * Real.log p) s :=
      (Real.hasStrictDerivAt_const_rpow hp0 s).hasDerivAt
    exact hbase.sub_const 1
  -- derivative of the quotient log(p) / (p^s - 1)
  have h2 : HasDerivAt (fun t => Real.log p / ((p : ℝ) ^ t - 1))
      ((0 * ((p : ℝ) ^ s - 1) - Real.log p * ((p : ℝ) ^ s * Real.log p)) /
        ((p : ℝ) ^ s - 1) ^ 2) s := by
    apply HasDerivAt.div
    · exact hasDerivAt_const s (Real.log p)
    · exact h1
    · exact hden
  convert h2 using 1
  field_simp
  ring

/-- The derivative of U is -Var(H). -/
theorem hasDerivAt_Ugen (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p)
    {s : ℝ} (hs : 0 < s) :
    HasDerivAt (Ugen P) (-(Vargen P s)) s := by
  have hsum : HasDerivAt (fun t => ∑ p ∈ P, Real.log p / ((p : ℝ) ^ t - 1))
      (∑ p ∈ P, -((Real.log p) ^ 2 * (p : ℝ) ^ s / ((p : ℝ) ^ s - 1) ^ 2)) s := by
    apply HasDerivAt.fun_sum
    intro p hp
    exact hasDerivAt_Ugen_term (hP p hp) hs
  have hV : (∑ p ∈ P, -((Real.log p) ^ 2 * (p : ℝ) ^ s / ((p : ℝ) ^ s - 1) ^ 2))
      = -(Vargen P s) := by
    rw [Vargen, Finset.sum_neg_distrib]
  rw [hV] at hsum
  exact hsum

/-- The second derivative of log Z is the variance. -/
theorem deriv2_logZgen_eq_Vargen (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p)
    {s : ℝ} (hs : 0 < s) :
    deriv (deriv (logZgen P)) s = Vargen P s := by
  -- The derivative of -U is the variance.
  have hU : HasDerivAt (fun t => -(Ugen P t)) (Vargen P s) s := by
    have h := hasDerivAt_Ugen P hP hs
    have hneg := h.neg
    have hfun : (-(Ugen P) : ℝ → ℝ) = fun t => -(Ugen P t) := by
      funext t
      rfl
    have hder : -(-(Vargen P s)) = Vargen P s := neg_neg _
    rw [hfun, hder] at hneg
    exact hneg
  -- On (0, ∞), deriv (logZgen P) agrees with -U, so the second
  -- derivative at s is the derivative of -U at s.
  have heq : (fun t => deriv (logZgen P) t) =ᶠ[nhds s] (fun t => -(Ugen P t)) := by
    filter_upwards [Ioi_mem_nhds hs] with t ht
    exact (hasDerivAt_logZgen P hP ht).deriv
  have h2 := hU.congr_of_eventuallyEq heq
  exact h2.deriv

/-- The variance is positive for s > 0 when P is nonempty. -/
theorem Vargen_pos (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p) (hne : P.Nonempty)
    {s : ℝ} (hs : 0 < s) : 0 < Vargen P s := by
  apply Finset.sum_pos
  · intro p hp
    have hlog : 0 < Real.log p := Real.log_pos (by
      exact_mod_cast (show 1 < p from by
        have h2 := hP p hp
        omega))
    have hden : 0 < (p : ℝ) ^ s - 1 := by
      have h1 : (1 : ℝ) < (p : ℝ) ^ s :=
        Real.one_lt_rpow (by exact_mod_cast (show 1 < p from by
          have h2 := hP p hp
          omega)) hs
      linarith
    have hnum : 0 < (Real.log p) ^ 2 * (p : ℝ) ^ s := by
      apply mul_pos (by positivity) (Real.rpow_pos_of_pos (by
        exact_mod_cast (show 0 < p from by
          have h2 := hP p hp
          omega)) s)
    exact div_pos hnum (by positivity)
  · exact hne

/-- The heat capacity is nonnegative for s > 0. -/
theorem Cgen_nonneg (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p)
    {s : ℝ} (hs : 0 < s) : 0 ≤ Cgen P s := by
  rw [Cgen]
  by_cases hne : P.Nonempty
  · exact mul_nonneg (by positivity) (Vargen_pos P hP hne hs).le
  · -- P empty: Vargen = 0, so C = 0
    have hV : Vargen P s = 0 := by
      rw [Vargen]
      simp [Finset.not_nonempty_iff_eq_empty.mp hne]
    rw [hV]
    simp

/-- The heat capacity equals s^2 times the variance. -/
theorem Cgen_eq (P : Finset ℕ) (s : ℝ) : Cgen P s = s ^ 2 * Vargen P s :=
  rfl

/-- The free energy is -log Z / s. -/
theorem Fgen_eq (P : Finset ℕ) (s : ℝ) : Fgen P s = -logZgen P s / s :=
  rfl

/-- The entropy is sU + log Z. -/
theorem Sgen_eq (P : Finset ℕ) (s : ℝ) : Sgen P s = s * Ugen P s + logZgen P s :=
  rfl

/-- The entropy is positive for s > 0 when P is nonempty. -/
theorem Sgen_pos (P : Finset ℕ) (hP : ∀ p ∈ P, 2 ≤ p) (hne : P.Nonempty)
    {s : ℝ} (hs : 0 < s) : 0 < Sgen P s := by
  rw [Sgen]
  have h1 : 0 < s * Ugen P s := by
    apply mul_pos hs
    apply Finset.sum_pos
    · intro p hp
      have hlog : 0 < Real.log p := Real.log_pos (by
        exact_mod_cast (show 1 < p from by
          have h2 := hP p hp
          omega))
      have hden : 0 < (p : ℝ) ^ s - 1 := by
        have h1 : (1 : ℝ) < (p : ℝ) ^ s :=
          Real.one_lt_rpow (by exact_mod_cast (show 1 < p from by
            have h2 := hP p hp
            omega)) hs
        linarith
      exact div_pos hlog hden
    · exact hne
  have h2 : 0 < logZgen P s := logZgen_pos P hP hne hs
  linarith

end ReimannOperatorChecked.PrimeGas
