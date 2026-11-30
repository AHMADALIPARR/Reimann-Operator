-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- v1.1.0 Gate 2: Rigorous truncation bounds, for an arbitrary integer
-- cutoff N >= 2 and real s > 1. The explicit bound
--   0 <= log zeta(s) - log Z_N(s) <= N^(1-s) / ((s-1)(1-(N+1)^(-s)))
-- derived from the logarithmic inequality, comparison against the
-- integer tail, and the integral test. No Prime Number Theorem, no
-- empirical approximation. No True-theorems.

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.SumIntegralComparisons
import Mathlib.Analysis.PSeries
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.NumberTheory.EulerProduct.DirichletLSeries
import ReimannOperatorChecked.PrimeGas.EulerFactors
import ReimannOperatorChecked.PrimeGas.ThermodynamicDifferentiation

open MeasureTheory Set Filter Topology

set_option maxHeartbeats 800000

namespace ReimannOperatorChecked.PrimeGas

/-- The p-series ∑ n^(-s) converges for real s > 1. -/
theorem summable_nat_rpow_neg {s : ℝ} (hs : 1 < s) :
    Summable (fun n : ℕ => (n : ℝ) ^ (-s)) := by
  have h := (Real.summable_nat_rpow_inv (p := s)).mpr hs
  have heq : (fun n : ℕ => (n : ℝ) ^ (-s)) = (fun n : ℕ => ((n : ℝ) ^ s)⁻¹) := by
    funext n
    exact Real.rpow_neg (Nat.cast_nonneg n) s
  rw [heq]
  exact h

/-- The function x ↦ x^(-s) is integrable on (1, ∞) for real s > 1. -/
theorem integrableOn_Ioi_one_rpow_neg {s : ℝ} (hs : 1 < s) :
    IntegrableOn (fun x : ℝ => x ^ (-s)) (Ioi (1 : ℝ)) := by
  have hs0 : (0:ℝ) < s := by linarith
  have hanti : AntitoneOn (fun x : ℝ => x ^ (-s)) (Ici (1 : ℝ)) := by
    intro a ha b hb hab
    have ha1 : (1:ℝ) ≤ a := ha
    apply Real.rpow_le_rpow_of_nonpos (by linarith : (0:ℝ) < a) hab (by linarith)
  have hsumm : Summable (fun n : ℕ => ((n + 1 : ℕ) : ℝ) ^ (-s)) := by
    have h := (summable_nat_add_iff (f := fun n : ℕ => (n : ℝ) ^ (-s)) 1).mpr
      (summable_nat_rpow_neg hs)
    exact h
  have hnonneg : ∀ t ∈ Ioi (1 : ℝ), 0 ≤ (fun x : ℝ => x ^ (-s)) t := by
    intro t ht
    have ht1 : (1:ℝ) < t := ht
    exact (Real.rpow_pos_of_pos (by linarith : (0:ℝ) < t) (-s)).le
  -- the lemma wants Ici/Ioi ((1:ℕ):ℝ); (1:ℕ):ℝ = 1 by Nat.cast_one
  have hanti' : AntitoneOn (fun x : ℝ => x ^ (-s)) (Ici (((1:ℕ)):ℝ)) := by
    rw [Nat.cast_one]
    exact hanti
  have hnonneg' : ∀ t ∈ Ioi (((1:ℕ)):ℝ), 0 ≤ (fun x : ℝ => x ^ (-s)) t := by
    rw [Nat.cast_one]
    exact hnonneg
  have h := AntitoneOn.integrableOn_Ioi_of_summable_comp_add (N := 1)
    (f := fun x : ℝ => x ^ (-s)) hanti' hsumm hnonneg'
  rwa [Nat.cast_one] at h

/-- The improper integral of x^(-s) over (N, ∞) is N^(1-s)/(s-1),
    for real s > 1 and N ≥ 1. Proved by FTC-2 with antiderivative
    x^(1-s)/(1-s), which tends to 0 at infinity. -/
theorem integral_Ioi_rpow_neg {N : ℝ} (hN : 1 ≤ N) {s : ℝ} (hs : 1 < s) :
    ∫ x in Ioi N, x ^ (-s) = N ^ (1 - s) / (s - 1) := by
  have hs0 : (0:ℝ) < s := by linarith
  have hs1 : (1:ℝ) - s ≠ 0 := by linarith
  have hN0 : (0:ℝ) < N := by linarith
  -- antiderivative F(x) = x^(1-s)/(1-s), derivative x^(-s)
  let F : ℝ → ℝ := fun x => x ^ (1 - s) / (1 - s)
  have hFderiv : ∀ x ∈ Ioi N, HasDerivAt F (x ^ (-s)) x := by
    intro x hx
    have hxN : N < x := hx
    have hx0 : (0:ℝ) < x := by linarith
    have hbase : HasDerivAt (fun y : ℝ => y ^ (1 - s)) ((1 - s) * x ^ (1 - s - 1)) x :=
      Real.hasDerivAt_rpow_const (Or.inl (ne_of_gt hx0))
    have hdiv := hbase.div_const (1 - s)
    have heq : (1 - s) * x ^ (1 - s - 1) / (1 - s) = x ^ (-s) := by
      have hpow : x ^ (1 - s - 1) = x ^ (-s) := by
        congr 1
        ring
      rw [hpow]
      field_simp
    have hF : F = fun y => y ^ (1 - s) / (1 - s) := rfl
    rw [hF]
    exact hdiv.congr_deriv heq
  -- F is continuous on Ici N (at N, via the rpow continuity)
  have hFcont : ContinuousWithinAt F (Ici N) N := by
    apply ContinuousWithinAt.div_const
    apply ContinuousAt.continuousWithinAt
    exact Real.continuousAt_rpow_const N (1 - s) (Or.inl (ne_of_gt hN0))
  -- F tends to 0 at infinity (1 - s < 0)
  have hFtend : Tendsto F atTop (𝓝 0) := by
    have h1 : Tendsto (fun x : ℝ => x ^ (1 - s)) atTop (𝓝 0) := by
      have h := tendsto_rpow_neg_atTop (show (0:ℝ) < s - 1 by linarith)
      have heq : (fun x : ℝ => x ^ (1 - s)) = (fun x : ℝ => x ^ (-(s - 1))) := by
        funext x
        congr 1
        ring
      rw [heq]
      exact h
    have h2 := h1.div_const (1 - s)
    simpa using h2
  -- x^(-s) is integrable on Ioi N (subset of Ioi 1)
  have hF'int : IntegrableOn (fun x : ℝ => x ^ (-s)) (Ioi N) := by
    apply IntegrableOn.mono_set (integrableOn_Ioi_one_rpow_neg hs)
    intro x hx
    simp only [mem_Ioi] at hx ⊢
    linarith [hx, hN]
  have hmain := integral_Ioi_of_hasDerivAt_of_tendsto (f := F) (f' := fun x => x ^ (-s))
    (a := N) (m := 0) hFcont hFderiv hF'int hFtend
  rw [hmain]
  show (0:ℝ) - N ^ (1 - s) / (1 - s) = N ^ (1 - s) / (s - 1)
  rw [show (1:ℝ) - s = -(s - 1) by ring, div_neg, sub_neg_eq_add, zero_add]

/-- The integer tail sum beyond N is bounded by the integral:
    ∑_{n > N} n^(-s) ≤ N^(1-s)/(s-1), for natural N ≥ 1 and real s > 1.
    This is the integral test. -/
theorem tsum_tail_rpow_le {N : ℕ} (hN : 1 ≤ N) {s : ℝ} (hs : 1 < s) :
    ∑' (n : ℕ), ((n + N + 1 : ℕ) : ℝ) ^ (-s) ≤ (N : ℝ) ^ (1 - s) / (s - 1) := by
  have hs0 : (0:ℝ) < s := by linarith
  have hN1 : (1:ℝ) ≤ N := by exact_mod_cast hN
  have hanti : AntitoneOn (fun x : ℝ => x ^ (-s)) (Ici ((N : ℝ))) := by
    intro a ha b hb hab
    have ha0 : (0:ℝ) < a := by
      have : (N:ℝ) ≤ a := ha
      linarith
    apply Real.rpow_le_rpow_of_nonpos ha0 hab (by linarith)
  have hint : IntegrableOn (fun x : ℝ => x ^ (-s)) (Ioi ((N : ℝ))) := by
    apply IntegrableOn.mono_set (integrableOn_Ioi_one_rpow_neg hs)
    intro x hx
    simp only [mem_Ioi] at hx ⊢
    linarith [hx, hN1]
  have hnonneg : ∀ t ∈ Ioi ((N : ℝ)), 0 ≤ (fun x : ℝ => x ^ (-s)) t := by
    intro t ht
    have ht0 : (0:ℝ) < t := by
      have : (N:ℝ) < t := ht
      linarith
    exact (Real.rpow_pos_of_pos ht0 (-s)).le
  have h := AntitoneOn.tsum_comp_add_le_integral (N := N)
    (f := fun x : ℝ => x ^ (-s)) hanti hint hnonneg
  rw [integral_Ioi_rpow_neg hN1 hs] at h
  exact h

/-- The logarithmic inequality: -log(1-x) ≤ x/(1-x) for 0 ≤ x < 1.
    Via log(y) ≤ y - 1 with y = 1/(1-x). -/
theorem neg_log_le_div {x : ℝ} (_hx0 : 0 ≤ x) (hx1 : x < 1) :
    -Real.log (1 - x) ≤ x / (1 - x) := by
  have h1 : (0:ℝ) < 1 - x := by linarith
  have h2 : (0:ℝ) < 1 / (1 - x) := by positivity
  have hlog : Real.log (1 / (1 - x)) ≤ 1 / (1 - x) - 1 :=
    Real.log_le_sub_one_of_pos h2
  have heq1 : -Real.log (1 - x) = Real.log (1 / (1 - x)) := by
    rw [Real.log_div (by norm_num : (1:ℝ) ≠ 0) (ne_of_gt h1), Real.log_one, zero_sub]
  have heq2 : 1 / (1 - x) - 1 = x / (1 - x) := by
    field_simp
    ring
  rw [heq1, ← heq2]
  exact hlog

/-- log Z_P is the sum of -log(1 - p^(-s)) over p in P. -/
theorem logZgen_eq_sum {P : Finset ℕ} (hP : ∀ p ∈ P, 2 ≤ p) {s : ℝ} (hs : 0 < s) :
    logZgen P s = ∑ p ∈ P, -Real.log (1 - (p : ℝ) ^ (-s)) := by
  rw [logZgen_eq_log P hP hs, Zgen]
  rw [Real.log_prod]
  · apply Finset.sum_congr rfl
    intro p hp
    have hpos : (0:ℝ) < 1 - (p : ℝ) ^ (-s) := by
      have h := rpow_neg_lt_one (hP p hp) hs
      linarith
    rw [Real.log_div (by norm_num : (1:ℝ) ≠ 0) (ne_of_gt hpos), Real.log_one, zero_sub]
  · intro p hp
    have hpos : (0:ℝ) < 1 - (p : ℝ) ^ (-s) := by
      have h := rpow_neg_lt_one (hP p hp) hs
      linarith
    exact ne_of_gt (euler_factor_pos (hP p hp) hs)

/-- Monotonicity of log Z under prime-set inclusion: if P ⊆ Q then
    log Z_P ≤ log Z_Q, for s > 0 (each summand is nonneg). -/
theorem logZgen_mono {P Q : Finset ℕ} (hPQ : P ⊆ Q) (hQ : ∀ p ∈ Q, 2 ≤ p)
    {s : ℝ} (hs : 0 < s) : logZgen P s ≤ logZgen Q s := by
  rw [logZgen_eq_sum (fun p hp => hQ p (hPQ hp)) hs, logZgen_eq_sum hQ hs]
  apply Finset.sum_le_sum_of_subset_of_nonneg hPQ
  intro p hp _
  have h1 : (0:ℝ) < 1 - (p : ℝ) ^ (-s) := by
    have h := rpow_neg_lt_one (hQ p hp) hs
    linarith
  have h2 : (1:ℝ) - (p : ℝ) ^ (-s) ≤ 1 := by
    have h := rpow_neg_lt_one_gen (hQ p hp) hs
    linarith
  have h3 : Real.log (1 - (p : ℝ) ^ (-s)) ≤ 0 := by
    apply Real.log_nonpos h1.le h2
  linarith

/-- Monotonicity under prime-set inclusion: if P ⊆ Q then Z_P ≤ Z_Q,
    for s > 0. Via the log monotonicity. -/
theorem Zgen_mono {P Q : Finset ℕ} (hPQ : P ⊆ Q) (hQ : ∀ p ∈ Q, 2 ≤ p)
    {s : ℝ} (hs : 0 < s) : Zgen P s ≤ Zgen Q s := by
  have hP : (0:ℝ) < Zgen P s := Zgen_pos P (fun p hp => hQ p (hPQ hp)) hs
  have hQpos : (0:ℝ) < Zgen Q s := Zgen_pos Q hQ hs
  rw [← Real.log_le_log_iff hP hQpos]
  rw [← logZgen_eq_log P (fun p hp => hQ p (hPQ hp)) hs,
      ← logZgen_eq_log Q hQ hs]
  exact logZgen_mono hPQ hQ hs

/-- Reindexing for the p-series tail: the indicator tail equals the
    shifted tsum. Proved by showing both equal ∑' f - ∑_{i<N+1} f i. -/
theorem tsum_indicator_tail_rpow_eq {N : ℕ} {s : ℝ} (hs : 1 < s) :
    ∑' n, (if N < n then (n : ℝ) ^ (-s) else 0)
      = ∑' n, ((n + (N + 1) : ℕ) : ℝ) ^ (-s) := by
  have hf : Summable (fun n : ℕ => (n : ℝ) ^ (-s)) := summable_nat_rpow_neg hs
  have hf_nonneg : ∀ n : ℕ, 0 ≤ (n : ℝ) ^ (-s) :=
    fun n => Real.rpow_nonneg (Nat.cast_nonneg n) _
  -- shifted tsum = full tsum - initial segment
  have hshift : ∑' n, ((n + (N + 1) : ℕ) : ℝ) ^ (-s)
      = ∑' n : ℕ, (n : ℝ) ^ (-s) - ∑ i ∈ Finset.range (N + 1), (i : ℝ) ^ (-s) := by
    have hsum : Summable (fun n : ℕ => ((n + (N + 1) : ℕ) : ℝ) ^ (-s)) := by
      have h := (summable_nat_add_iff (f := fun n : ℕ => (n : ℝ) ^ (-s)) (N + 1)).mpr hf
      exact h
    have h1 : HasSum (fun n : ℕ => ((n + (N + 1) : ℕ) : ℝ) ^ (-s))
        (∑' n, ((n + (N + 1) : ℕ) : ℝ) ^ (-s)) := hsum.hasSum
    have h2 : HasSum (fun n : ℕ => (n : ℝ) ^ (-s))
        (∑' n, ((n + (N + 1) : ℕ) : ℝ) ^ (-s) + ∑ i ∈ Finset.range (N + 1), (i : ℝ) ^ (-s)) :=
      (hasSum_nat_add_iff (N + 1)).mp h1
    have h3 := hf.hasSum
    have h4 := h2.unique h3
    exact eq_sub_of_add_eq h4
  -- indicator tail = full tsum - initial segment
  have hind : ∑' n, (if N < n then (n : ℝ) ^ (-s) else 0)
      = ∑' n : ℕ, (n : ℝ) ^ (-s) - ∑ i ∈ Finset.range (N + 1), (i : ℝ) ^ (-s) := by
    have hsum_ind : Summable (fun n : ℕ => if N < n then (n : ℝ) ^ (-s) else 0) := by
      refine Summable.of_nonneg_of_le (f := fun n : ℕ => (n : ℝ) ^ (-s)) ?_ ?_ hf
      · intro n
        by_cases h : N < n
        · simp [h, hf_nonneg n]
        · simp [h]
      · intro n
        by_cases h : N < n
        · simp [h]
        · simp [h, hf_nonneg n]
    have hsum_fin : Summable (fun n : ℕ => if n ≤ N then (n : ℝ) ^ (-s) else 0) := by
      apply summable_of_hasFiniteSupport
      apply Set.Finite.subset (Finset.finite_toSet (Finset.range (N + 1)))
      intro n hn
      simp only [Function.mem_support] at hn
      simp only [Finset.coe_range, Set.mem_Iio]
      by_contra hcon
      push Not at hcon
      apply hn
      simp [Nat.not_le.mpr hcon]
    have hsplit : ∀ n : ℕ, (n : ℝ) ^ (-s)
        = (if N < n then (n : ℝ) ^ (-s) else 0) + (if n ≤ N then (n : ℝ) ^ (-s) else 0) := by
      intro n
      by_cases h : N < n
      · simp [h, Nat.not_le.mpr h]
      · simp [h, Nat.le_of_not_lt h]
    have hfin : ∑' n, (if n ≤ N then (n : ℝ) ^ (-s) else 0)
        = ∑ i ∈ Finset.range (N + 1), (i : ℝ) ^ (-s) := by
      have h1 : ∑ i ∈ Finset.range (N + 1), (i : ℝ) ^ (-s)
          = ∑ i ∈ Finset.range (N + 1), (if i ≤ N then (i : ℝ) ^ (-s) else 0) := by
        apply Finset.sum_congr rfl
        intro i hi
        simp only [Finset.mem_range] at hi
        simp [Nat.lt_succ_iff.mp hi]
      rw [h1]
      apply tsum_eq_sum
      intro n hn
      simp only [Finset.mem_range] at hn
      have hN : ¬ (n ≤ N) := Nat.not_le.mpr (Nat.lt_of_succ_le (Nat.not_lt.mp hn))
      simp [hN]
    have hsum_eq : ∑' n : ℕ, (n : ℝ) ^ (-s)
        = ∑' n, (if N < n then (n : ℝ) ^ (-s) else 0)
          + ∑' n, (if n ≤ N then (n : ℝ) ^ (-s) else 0) := by
      rw [← Summable.tsum_add hsum_ind hsum_fin]
      apply tsum_congr
      intro n
      exact hsplit n
    rw [hfin] at hsum_eq
    exact eq_sub_of_add_eq hsum_eq.symm
  rw [hind, hshift]

/-- The integer tail in indicator form is bounded by the integral bound. -/
theorem tsum_indicator_tail_rpow_le {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    ∑' n, (if N < n then (n : ℝ) ^ (-s) else 0) ≤ (N : ℝ) ^ (1 - s) / (s - 1) := by
  rw [tsum_indicator_tail_rpow_eq hs]
  -- convert n + (N + 1) to n + N + 1 to match tsum_tail_rpow_le
  have hconv : ∑' n, ((n + (N + 1) : ℕ) : ℝ) ^ (-s)
      = ∑' n, ((n + N + 1 : ℕ) : ℝ) ^ (-s) := by
    apply tsum_congr
    intro n
    rw [Nat.add_assoc]
  rw [hconv]
  exact tsum_tail_rpow_le hN hs

/-- Prime tail ≤ integer tail: primes are a subset of naturals, terms nonneg. -/
theorem prime_tail_le_int_tail {N : ℕ} {s : ℝ} (hs : 1 < s) :
    ∑' n, (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0)
      ≤ ∑' n, (if N < n then (n : ℝ) ^ (-s) else 0) := by
  have hnn : ∀ n : ℕ, 0 ≤ (n : ℝ) ^ (-s) :=
    fun n => Real.rpow_nonneg (Nat.cast_nonneg n) _
  have h1 : Summable (fun n : ℕ => if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0) := by
    apply Summable.of_nonneg_of_le (f := fun n : ℕ => (n : ℝ) ^ (-s))
    · intro n
      by_cases h : n.Prime ∧ N < n
      · simp [h, hnn n]
      · simp [h]
    · intro n
      by_cases h : n.Prime ∧ N < n
      · simp [h]
      · simp [h, hnn n]
    · exact summable_nat_rpow_neg hs
  have h2 : Summable (fun n : ℕ => if N < n then (n : ℝ) ^ (-s) else 0) := by
    apply Summable.of_nonneg_of_le (f := fun n : ℕ => (n : ℝ) ^ (-s))
    · intro n
      by_cases h : N < n
      · simp [h, hnn n]
      · simp [h]
    · intro n
      by_cases h : N < n
      · simp [h]
      · simp [h, hnn n]
    · exact summable_nat_rpow_neg hs
  have hpoint : ∀ n : ℕ, (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0)
      ≤ (if N < n then (n : ℝ) ^ (-s) else 0) := by
    intro n
    by_cases h : n.Prime ∧ N < n
    · simp [h, h.2]
    · simp only [h, if_false]
      by_cases h2 : N < n
      · simp [h2, hnn n]
      · simp [h2]
  exact h1.tsum_le_tsum hpoint h2

/-- Prime tail bound: ∑_{p > N} p^(-s) ≤ N^(1-s)/(s-1). -/
theorem prime_tail_rpow_le {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    ∑' n, (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0)
      ≤ (N : ℝ) ^ (1 - s) / (s - 1) :=
  le_trans (prime_tail_le_int_tail hs) (tsum_indicator_tail_rpow_le hs hN)

/-- Log tail bound: each -log(1 - p^(-s)) ≤ p^(-s) / (1 - (N+1)^(-s)) for p > N,
    so the log tail is bounded by the prime tail scaled by 1/(1-(N+1)^(-s)). -/
theorem log_tail_le {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    ∑' n, (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
      ≤ (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * ((N : ℝ) ^ (1 - s) / (s - 1)) := by
  have hN1 : (0:ℝ) < ((N + 1 : ℕ) : ℝ) ^ (-s) := by
    apply Real.rpow_pos_of_pos
    exact_mod_cast (by omega : 0 < N + 1)
  have hN1lt : ((N + 1 : ℕ) : ℝ) ^ (-s) < 1 := by
    have h2 : (2:ℝ) ≤ ((N + 1 : ℕ) : ℝ) := by exact_mod_cast (by omega : 2 ≤ N + 1)
    have h3 := (rpow_neg_lt_one (by omega : 2 ≤ N + 1) (by linarith : 0 < s)).2
    -- rpow_neg_lt_one gives (N+1)^(-s) < 1 directly for the base N+1
    exact h3
  have hfactor_nonneg : (0:ℝ) ≤ 1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s)) := by
    apply div_nonneg zero_le_one
    linarith [hN1lt]
  -- pointwise: -log(1 - n^(-s)) ≤ n^(-s) / (1 - (N+1)^(-s)) for prime n > N
  have hpoint : ∀ n : ℕ, (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
      ≤ (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0) := by
    intro n
    by_cases h : n.Prime ∧ N < n
    · simp only [h, if_true]
      have hn2 : 2 ≤ n := h.1.two_le
      have hns : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).2
      have hns_pos : (0:ℝ) < (n : ℝ) ^ (-s) := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).1
      -- -log(1 - n^(-s)) ≤ n^(-s) / (1 - n^(-s)) ≤ n^(-s) / (1 - (N+1)^(-s))
      have h1 := neg_log_le_div hns_pos.le hns
      -- n^(-s) ≤ (N+1)^(-s) since n > N and s > 0, so 1 - n^(-s) ≥ 1 - (N+1)^(-s)
      have hmono : (n : ℝ) ^ (-s) ≤ ((N + 1 : ℕ) : ℝ) ^ (-s) := by
        apply Real.rpow_le_rpow_of_nonpos
        · exact_mod_cast (by omega : 0 < N + 1)
        · exact_mod_cast (by omega : N + 1 ≤ n)
        · linarith
      have hdenom : (0:ℝ) < 1 - ((N + 1 : ℕ) : ℝ) ^ (-s) := by linarith [hN1lt]
      have hdenom2 : (0:ℝ) < 1 - (n : ℝ) ^ (-s) := by linarith [hns]
      calc -Real.log (1 - (n : ℝ) ^ (-s))
          ≤ (n : ℝ) ^ (-s) / (1 - (n : ℝ) ^ (-s)) := h1
        _ ≤ (n : ℝ) ^ (-s) / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s)) := by
            apply div_le_div_of_nonneg_left (le_of_lt hns_pos) hdenom (by linarith [hmono])
        _ = (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * (n : ℝ) ^ (-s) := by
            rw [div_eq_mul_one_div]
            ring
    · simp [h]
  -- summability of the log tail (bounded by the prime tail, which is summable)
  have hsum_log : Summable (fun n : ℕ => if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
    apply Summable.of_nonneg_of_le
      (f := fun n : ℕ => (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0))
    · intro n
      by_cases h : n.Prime ∧ N < n
      · simp only [h, if_true]
        have hn2 : 2 ≤ n := h.1.two_le
        have hns : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).2
        have hns_pos : (0:ℝ) < (n : ℝ) ^ (-s) := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).1
        have hle : Real.log (1 - (n : ℝ) ^ (-s)) ≤ 0 :=
          Real.log_nonpos (by linarith : (0:ℝ) ≤ 1 - (n : ℝ) ^ (-s))
            (by linarith : 1 - (n : ℝ) ^ (-s) ≤ 1)
        exact neg_nonneg.mpr hle
      · simp [h]
    · intro n
      exact hpoint n
    · -- the dominating function is summable (constant times prime tail)
      have hpt : Summable (fun n : ℕ => if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0) := by
        apply Summable.of_nonneg_of_le (f := fun n : ℕ => (n : ℝ) ^ (-s))
        · intro m
          by_cases hm : m.Prime ∧ N < m
          · simp [hm, Real.rpow_nonneg (Nat.cast_nonneg m) _]
          · simp [hm]
        · intro m
          by_cases hm : m.Prime ∧ N < m
          · simp [hm, Real.rpow_nonneg (Nat.cast_nonneg m) _]
          · simp [hm, Real.rpow_nonneg (Nat.cast_nonneg m) _]
        · exact summable_nat_rpow_neg hs
      exact hpt.mul_left _
  have hsum_scaled : Summable (fun n : ℕ => (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0)) := by
    have hpt : Summable (fun n : ℕ => if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0) := by
      apply Summable.of_nonneg_of_le (f := fun n : ℕ => (n : ℝ) ^ (-s))
      · intro m
        by_cases hm : m.Prime ∧ N < m
        · simp [hm, Real.rpow_nonneg (Nat.cast_nonneg m) _]
        · simp [hm]
      · intro m
        by_cases hm : m.Prime ∧ N < m
        · simp [hm, Real.rpow_nonneg (Nat.cast_nonneg m) _]
        · simp [hm, Real.rpow_nonneg (Nat.cast_nonneg m) _]
      · exact summable_nat_rpow_neg hs
    exact hpt.mul_left _
  calc ∑' n, (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
      ≤ ∑' n, (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0) :=
        hsum_log.tsum_le_tsum hpoint hsum_scaled
    _ = (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * ∑' n, (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0) := by
        rw [tsum_mul_left]
    _ ≤ (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * ((N : ℝ) ^ (1 - s) / (s - 1)) := by
        apply mul_le_mul_of_nonneg_left (prime_tail_rpow_le hs hN) hfactor_nonneg


/-- The real log-zeta function, as the log Euler product over primes
    (indicator tsum over ℕ). For s > 1 this is log ζ(s). -/
noncomputable def logZeta (s : ℝ) : ℝ :=
  ∑' n : ℕ, (if n.Prime then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)

/-- The log-zeta tsum is summable for s > 1 (bounded by the prime tail). -/
theorem logZeta_summable {s : ℝ} (hs : 1 < s) :
    Summable (fun n : ℕ => if n.Prime then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
  have hnn : ∀ n : ℕ, 0 ≤ (n : ℝ) ^ (-s) :=
    fun n => Real.rpow_nonneg (Nat.cast_nonneg n) _
  -- compare with the prime rpow tail (which is summable)
  apply Summable.of_nonneg_of_le
    (f := fun n : ℕ => (1 / (1 - (2 : ℝ) ^ (-s))) * (if n.Prime then (n : ℝ) ^ (-s) else 0))
  · intro n
    by_cases h : n.Prime
    · simp only [h, if_true]
      have hn2 : 2 ≤ n := h.two_le
      have hns : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).2
      have hns_pos : (0:ℝ) < (n : ℝ) ^ (-s) := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).1
      have hle : Real.log (1 - (n : ℝ) ^ (-s)) ≤ 0 :=
        Real.log_nonpos (by linarith : (0:ℝ) ≤ 1 - (n : ℝ) ^ (-s))
          (by linarith : 1 - (n : ℝ) ^ (-s) ≤ 1)
      exact neg_nonneg.mpr hle
    · simp [h]
  · intro n
    by_cases h : n.Prime
    · simp only [h, if_true]
      have hn2 : 2 ≤ n := h.two_le
      have hns : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).2
      have hns_pos : (0:ℝ) < (n : ℝ) ^ (-s) := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).1
      have h2lt : (2 : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one (by norm_num : 2 ≤ 2) (by linarith : 0 < s)).2
      have hdenom : (0:ℝ) < 1 - (2 : ℝ) ^ (-s) := by linarith [h2lt]
      -- -log(1 - n^(-s)) ≤ n^(-s)/(1-n^(-s)) ≤ n^(-s)/(1-2^(-s))
      have h1 := neg_log_le_div hns_pos.le hns
      have hmono : (n : ℝ) ^ (-s) ≤ (2 : ℝ) ^ (-s) := by
        apply Real.rpow_le_rpow_of_nonpos
        · norm_num
        · exact_mod_cast hn2
        · linarith
      have hdenom2 : (0:ℝ) < 1 - (n : ℝ) ^ (-s) := by linarith [hns]
      calc -Real.log (1 - (n : ℝ) ^ (-s))
          ≤ (n : ℝ) ^ (-s) / (1 - (n : ℝ) ^ (-s)) := h1
        _ ≤ (n : ℝ) ^ (-s) / (1 - (2 : ℝ) ^ (-s)) := by
            apply div_le_div_of_nonneg_left hns_pos.le hdenom (by linarith [hmono])
        _ = (1 / (1 - (2 : ℝ) ^ (-s))) * (n : ℝ) ^ (-s) := by
            rw [div_eq_mul_one_div]
            ring
    · simp [h]
  · -- the dominating function is summable
    have hpt : Summable (fun n : ℕ => if n.Prime then (n : ℝ) ^ (-s) else 0) := by
      apply Summable.of_nonneg_of_le (f := fun n : ℕ => (n : ℝ) ^ (-s))
      · intro m
        by_cases hm : m.Prime
        · simp [hm, hnn m]
        · simp [hm]
      · intro m
        by_cases hm : m.Prime
        · simp [hm]
        · simp [hm, hnn m]
      · exact summable_nat_rpow_neg hs
    exact hpt.mul_left _

/-- Splitting logZeta into the finite part (primes ≤ N) and the tail (primes > N). -/
theorem logZeta_eq_add_tail {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    logZeta s = logZgen (Nat.primesBelow (N + 1)) s
      + ∑' n, (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
  have hnn : ∀ n : ℕ, 0 ≤ (n : ℝ) ^ (-s) :=
    fun n => Real.rpow_nonneg (Nat.cast_nonneg n) _
  have hs0 : (0:ℝ) < s := by linarith
  -- finite part equals logZgen (primesBelow (N+1)) s
  have hfin : ∑' n, (if n.Prime ∧ n ≤ N then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
      = logZgen (Nat.primesBelow (N + 1)) s := by
    rw [logZgen_eq_sum (fun p hp => (Nat.mem_primesBelow.mp hp).2.two_le) hs0]
    have hsup : ∑' n, (if n.Prime ∧ n ≤ N then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
        = ∑ n ∈ Finset.range (N + 1), (if n.Prime ∧ n ≤ N then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
      apply tsum_eq_sum
      intro n hn
      simp only [Finset.mem_range] at hn
      have hN : ¬ (n ≤ N) := Nat.not_le.mpr (Nat.lt_of_succ_le (Nat.not_lt.mp hn))
      simp [hN]
    rw [hsup]
    rw [show Nat.primesBelow (N + 1) = (Finset.range (N + 1)).filter Nat.Prime from rfl,
      Finset.sum_filter]
    apply Finset.sum_congr rfl
    intro n hn
    simp only [Finset.mem_range] at hn
    have hle : n ≤ N := Nat.lt_succ_iff.mp hn
    simp [hle]
  -- the finite indicator is summable (finite support)
  have hsum_fin : Summable (fun n : ℕ => if n.Prime ∧ n ≤ N then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
    apply summable_of_hasFiniteSupport
    apply Set.Finite.subset (Finset.finite_toSet (Finset.range (N + 1)))
    intro n hn
    simp only [Function.mem_support] at hn
    simp only [Finset.coe_range, Set.mem_Iio]
    by_contra hcon
    push Not at hcon
    have hle : ¬ (n ≤ N) := Nat.not_le.mpr (Nat.lt_of_succ_le hcon)
    exact hn (by simp [hle])
  -- the tail is summable (bounded by the scaled prime tail)
  have hsum_tail : Summable (fun n : ℕ => if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
    apply Summable.of_nonneg_of_le
      (f := fun n : ℕ => (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * (if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0))
    · intro n
      by_cases h : n.Prime ∧ N < n
      · simp only [h, if_true]
        have hn2 : 2 ≤ n := h.1.two_le
        have hns : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn2 hs0).2
        have hns_pos : (0:ℝ) < (n : ℝ) ^ (-s) := (rpow_neg_lt_one hn2 hs0).1
        have hle : Real.log (1 - (n : ℝ) ^ (-s)) ≤ 0 :=
          Real.log_nonpos (by linarith : (0:ℝ) ≤ 1 - (n : ℝ) ^ (-s))
            (by linarith : 1 - (n : ℝ) ^ (-s) ≤ 1)
        exact neg_nonneg.mpr hle
      · simp [h]
    · intro n
      by_cases h : n.Prime ∧ N < n
      · simp only [h, if_true]
        have hn2 : 2 ≤ n := h.1.two_le
        have hns : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn2 hs0).2
        have hns_pos : (0:ℝ) < (n : ℝ) ^ (-s) := (rpow_neg_lt_one hn2 hs0).1
        have hN1lt : ((N + 1 : ℕ) : ℝ) ^ (-s) < 1 :=
          (rpow_neg_lt_one (by omega : 2 ≤ N + 1) hs0).2
        have h1 := neg_log_le_div hns_pos.le hns
        have hmono : (n : ℝ) ^ (-s) ≤ ((N + 1 : ℕ) : ℝ) ^ (-s) := by
          apply Real.rpow_le_rpow_of_nonpos
          · exact_mod_cast (by omega : 0 < N + 1)
          · exact_mod_cast (by omega : N + 1 ≤ n)
          · linarith
        have hdenom : (0:ℝ) < 1 - ((N + 1 : ℕ) : ℝ) ^ (-s) := by linarith [hN1lt]
        have hdenom2 : (0:ℝ) < 1 - (n : ℝ) ^ (-s) := by linarith [hns]
        calc -Real.log (1 - (n : ℝ) ^ (-s))
            ≤ (n : ℝ) ^ (-s) / (1 - (n : ℝ) ^ (-s)) := h1
          _ ≤ (n : ℝ) ^ (-s) / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s)) := by
              apply div_le_div_of_nonneg_left hns_pos.le hdenom (by linarith [hmono])
          _ = (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * (n : ℝ) ^ (-s) := by
              rw [div_eq_mul_one_div]
              ring
      · simp [h]
    · have hpt : Summable (fun n : ℕ => if n.Prime ∧ N < n then (n : ℝ) ^ (-s) else 0) := by
        apply Summable.of_nonneg_of_le (f := fun n : ℕ => (n : ℝ) ^ (-s))
        · intro m
          by_cases hm : m.Prime ∧ N < m
          · simp [hm, hnn m]
          · simp [hm]
        · intro m
          by_cases hm : m.Prime ∧ N < m
          · simp [hm]
          · simp [hm, hnn m]
        · exact summable_nat_rpow_neg hs
      exact hpt.mul_left _
  -- split the logZeta tsum into finite + tail
  have hsplit : ∀ n : ℕ, (if n.Prime then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
      = (if n.Prime ∧ n ≤ N then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
        + (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
    intro n
    by_cases h : n.Prime
    · simp only [h, if_true]
      by_cases h2 : N < n
      · simp [h2, Nat.not_le.mpr h2]
      · simp [h2, Nat.le_of_not_lt h2]
    · simp [h]
  have hsum_eq : ∑' n : ℕ, (if n.Prime then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
      = ∑' n, (if n.Prime ∧ n ≤ N then -Real.log (1 - (n : ℝ) ^ (-s)) else 0)
        + ∑' n, (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
    rw [← Summable.tsum_add hsum_fin hsum_tail]
    exact tsum_congr hsplit
  rw [show logZeta s = ∑' n : ℕ, (if n.Prime then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) from rfl,
    hsum_eq, hfin]

/-- The main truncation bound: log ζ(s) - log Z_N(s) ≤ N^(1-s)/((s-1)(1-(N+1)^(-s))). -/
theorem logZeta_sub_logZgen_le {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    logZeta s - logZgen (Nat.primesBelow (N + 1)) s
      ≤ (N : ℝ) ^ (1 - s) / ((s - 1) * (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) := by
  have htail := log_tail_le hs hN
  have hN1lt : ((N + 1 : ℕ) : ℝ) ^ (-s) < 1 :=
    (rpow_neg_lt_one (by omega : 2 ≤ N + 1) (by linarith : 0 < s)).2
  have hdenom : (0:ℝ) < 1 - ((N + 1 : ℕ) : ℝ) ^ (-s) := by linarith [hN1lt]
  have hs1 : (0:ℝ) < s - 1 := by linarith
  have heq : (1 / (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) * ((N : ℝ) ^ (1 - s) / (s - 1))
      = (N : ℝ) ^ (1 - s) / ((s - 1) * (1 - ((N + 1 : ℕ) : ℝ) ^ (-s))) := by
    field_simp
  have hsplit := logZeta_eq_add_tail hs hN
  have hdiff : logZeta s - logZgen (Nat.primesBelow (N + 1)) s
      = ∑' n, (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
    rw [hsplit, add_sub_cancel_left]
  rw [hdiff]
  exact le_trans htail (le_of_eq heq)

/-- Nonnegativity of the log tail: log ζ(s) ≥ log Z_N(s). -/
theorem logZeta_ge_logZgen {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    logZgen (Nat.primesBelow (N + 1)) s ≤ logZeta s := by
  rw [logZeta_eq_add_tail hs hN]
  have htail_nonneg : (0:ℝ) ≤ ∑' n, (if n.Prime ∧ N < n then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) := by
    apply tsum_nonneg
    intro n
    by_cases h : n.Prime ∧ N < n
    · simp only [h, if_true]
      have hn2 : 2 ≤ n := h.1.two_le
      have hns : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).2
      have hns_pos : (0:ℝ) < (n : ℝ) ^ (-s) := (rpow_neg_lt_one hn2 (by linarith : 0 < s)).1
      have hle : Real.log (1 - (n : ℝ) ^ (-s)) ≤ 0 :=
        Real.log_nonpos (by linarith : (0:ℝ) ≤ 1 - (n : ℝ) ^ (-s))
          (by linarith : 1 - (n : ℝ) ^ (-s) ≤ 1)
      exact neg_nonneg.mpr hle
    · simp [h]
  exact le_add_of_nonneg_right htail_nonneg


/-- N = 311, s = 2: log ζ(2) - log Z_311(2) ≤ 311^(1-2)/((2-1)(1-312^(-2))). -/
theorem logZeta_sub_logZgen_311_2 :
    logZeta 2 - logZgen (Nat.primesBelow 312) 2
      ≤ (311 : ℝ) ^ ((1 : ℝ) - 2) / (((2 : ℝ) - 1) * (1 - (312 : ℝ) ^ (-2 : ℝ))) :=
  logZeta_sub_logZgen_le (N := 311) (s := 2) (by norm_num) (by norm_num)

/-- N = 311, s = 3: log ζ(3) - log Z_311(3) ≤ 311^(1-3)/((3-1)(1-312^(-3))). -/
theorem logZeta_sub_logZgen_311_3 :
    logZeta 3 - logZgen (Nat.primesBelow 312) 3
      ≤ (311 : ℝ) ^ ((1 : ℝ) - 3) / (((3 : ℝ) - 1) * (1 - (312 : ℝ) ^ (-3 : ℝ))) :=
  logZeta_sub_logZgen_le (N := 311) (s := 3) (by norm_num) (by norm_num)

/-- N = 311, s = 4: log ζ(4) - log Z_311(4) ≤ 311^(1-4)/((4-1)(1-312^(-4))). -/
theorem logZeta_sub_logZgen_311_4 :
    logZeta 4 - logZgen (Nat.primesBelow 312) 4
      ≤ (311 : ℝ) ^ ((1 : ℝ) - 4) / (((4 : ℝ) - 1) * (1 - (312 : ℝ) ^ (-4 : ℝ))) :=
  logZeta_sub_logZgen_le (N := 311) (s := 4) (by norm_num) (by norm_num)

/-- N = 311, s = 2: decimal bound. 311^(-1)/(1-312^(-2)) = 97344/30273673 < 0.00322. -/
theorem logZeta_sub_logZgen_311_2_num :
    logZeta 2 - logZgen (Nat.primesBelow 312) 2 ≤ 0.00322 := by
  have h := logZeta_sub_logZgen_311_2
  have heval : (311 : ℝ) ^ ((1 : ℝ) - 2) / (((2 : ℝ) - 1) * (1 - (312 : ℝ) ^ (-2 : ℝ))) = 97344 / 30273673 := by
    norm_num [Real.rpow_intCast, Real.rpow_natCast]
  rw [heval] at h
  have hnum : (97344 : ℝ) / 30273673 < 0.00322 := by norm_num
  exact le_trans h (le_of_lt hnum)

/-- N = 311, s = 3: decimal bound. -/
theorem logZeta_sub_logZgen_311_3_num :
    logZeta 3 - logZgen (Nat.primesBelow 312) 3 ≤ 0.0000052 := by
  have h := logZeta_sub_logZgen_311_3
  have heval : (311 : ℝ) ^ ((1 : ℝ) - 3) / (((3 : ℝ) - 1) * (1 - (312 : ℝ) ^ (-3 : ℝ))) = 30371328 / 5875090237534 := by
    norm_num [Real.rpow_intCast, Real.rpow_natCast]
  rw [heval] at h
  have hnum : (30371328 : ℝ) / 5875090237534 < 0.0000052 := by norm_num
  exact le_trans h (le_of_lt hnum)

/-- N = 311, s = 4: decimal bound. -/
theorem logZeta_sub_logZgen_311_4_num :
    logZeta 4 - logZgen (Nat.primesBelow 312) 4 ≤ 0.000000012 := by
  have h := logZeta_sub_logZgen_311_4
  have heval : (311 : ℝ) ^ ((1 : ℝ) - 4) / (((4 : ℝ) - 1) * (1 - (312 : ℝ) ^ (-4 : ℝ))) = 9475854336 / 855107661957454155 := by
    norm_num [Real.rpow_intCast, Real.rpow_natCast]
  rw [heval] at h
  have hnum : (9475854336 : ℝ) / 855107661957454155 < 0.000000012 := by norm_num
  exact le_trans h (le_of_lt hnum)

/-- The complex→real bridge: our real logZeta equals the real log of
    Mathlib's complex riemannZeta, for real s > 1. This connects the
    elementary log Euler product to the analytic zeta function via
    `riemannZeta_eulerProduct_exp_log`. -/
theorem logZeta_eq_log_riemannZeta {s : ℝ} (hs : 1 < s) :
    logZeta s = Real.log (riemannZeta (s : ℂ)).re := by
  have hs0 : (0 : ℝ) < s := by linarith
  have hsC : (1 : ℝ) < ((s : ℂ)).re := by simpa using hs
  -- Term-wise: the complex log Euler term is the complexification of the real one.
  have hterm : ∀ n : ℕ,
      (if n.Prime then -Complex.log (1 - (n : ℂ) ^ (-(s : ℂ))) else 0)
        = ((if n.Prime then -Real.log (1 - (n : ℝ) ^ (-s)) else 0 : ℝ) : ℂ) := by
    intro n
    by_cases hn : n.Prime
    · simp only [hn, if_true]
      have hlt : (n : ℝ) ^ (-s) < 1 := (rpow_neg_lt_one hn.two_le hs0).2
      have hpos : (0 : ℝ) < 1 - (n : ℝ) ^ (-s) := by linarith
      have hcpow : (n : ℂ) ^ (-(s : ℂ)) = (((n : ℝ) ^ (-s) : ℝ) : ℂ) := by
        rw [← Complex.ofReal_natCast n, ← Complex.ofReal_neg s]
        exact (Complex.ofReal_cpow (Nat.cast_nonneg n) (-s)).symm
      rw [hcpow]
      have h1 : (1 : ℂ) - (((n : ℝ) ^ (-s) : ℝ) : ℂ)
          = ((1 - (n : ℝ) ^ (-s) : ℝ) : ℂ) := by
        push_cast; ring
      rw [h1, ← Complex.ofReal_log hpos.le, Complex.ofReal_neg]
    · simp [hn]
  -- The complex Euler sum over Nat.Primes is the complexification of logZeta.
  have hsub : (∑' p : Nat.Primes, -Complex.log (1 - (p : ℂ) ^ (-(s : ℂ))))
      = ∑' n : ℕ, Set.indicator {n : ℕ | n.Prime}
          (fun n => -Complex.log (1 - (n : ℂ) ^ (-(s : ℂ)))) n :=
    tsum_subtype {n : ℕ | n.Prime}
      (fun n => -Complex.log (1 - (n : ℂ) ^ (-(s : ℂ))))
  have hsum : (∑' p : Nat.Primes, -Complex.log (1 - (p : ℂ) ^ (-(s : ℂ))))
      = ((logZeta s : ℝ) : ℂ) := by
    rw [hsub]
    rw [show logZeta s
        = ∑' n : ℕ, (if n.Prime then -Real.log (1 - (n : ℝ) ^ (-s)) else 0) from rfl]
    rw [Complex.ofReal_tsum]
    apply tsum_congr
    intro n
    rw [Set.indicator_apply]
    simp only [Set.mem_setOf_eq]
    exact hterm n
  -- Exponentiate: exp(logZeta) = riemannZeta.
  have hexp : Complex.exp ((logZeta s : ℝ) : ℂ) = riemannZeta (s : ℂ) := by
    rw [← hsum]
    exact riemannZeta_eulerProduct_exp_log hsC
  -- Take real parts.
  have hre : Real.exp (logZeta s) = (riemannZeta (s : ℂ)).re := by
    have h : ((Real.exp (logZeta s) : ℝ) : ℂ) = riemannZeta (s : ℂ) := by
      rw [Complex.ofReal_exp]
      exact hexp
    have h2 := congrArg Complex.re h
    rw [Complex.ofReal_re] at h2
    exact h2
  rw [← Real.log_exp (logZeta s), hre]

/-- The real part of riemannZeta at real s > 1 is positive (so the log in
    `logZeta_eq_log_riemannZeta` is the log of a positive real). -/
theorem riemannZeta_re_pos {s : ℝ} (hs : 1 < s) :
    0 < (riemannZeta (s : ℂ)).re :=
  riemannZeta_re_pos_of_one_lt hs

/-- Z_N ≤ ζ(s): the finite prime product is bounded by the full zeta value,
    for real s > 1. (Via logZgen ≤ logZeta and the bridge.) -/
theorem Zgen_le_riemannZeta {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    logZgen (Nat.primesBelow (N + 1)) s ≤ Real.log (riemannZeta (s : ℂ)).re := by
  rw [← logZeta_eq_log_riemannZeta hs]
  exact logZeta_ge_logZgen hs hN

/-- Z_N ≤ ζ(s) (exponentiated): the finite prime product itself is bounded by
    the real part of the full zeta value, for real s > 1. -/
theorem Zgen_le_riemannZeta_exp {N : ℕ} {s : ℝ} (hs : 1 < s) (hN : 1 ≤ N) :
    Zgen (Nat.primesBelow (N + 1)) s ≤ (riemannZeta (s : ℂ)).re := by
  have hs0 : (0 : ℝ) < s := by linarith
  have hP : ∀ p ∈ Nat.primesBelow (N + 1), 2 ≤ p := by
    intro p hp
    have hpp : p.Prime := (Nat.mem_primesBelow.mp hp).2
    exact hpp.two_le
  have hpos : (0 : ℝ) < Zgen (Nat.primesBelow (N + 1)) s := Zgen_pos _ hP hs0
  have hlog : Real.log (Zgen (Nat.primesBelow (N + 1)) s)
      ≤ Real.log (riemannZeta (s : ℂ)).re := by
    rw [← logZgen_eq_log _ hP hs0]
    exact Zgen_le_riemannZeta hs hN
  have h1 : Zgen (Nat.primesBelow (N + 1)) s
      = Real.exp (Real.log (Zgen (Nat.primesBelow (N + 1)) s)) := by
    rw [Real.exp_log hpos]
  have h2 : (riemannZeta (s : ℂ)).re
      = Real.exp (Real.log (riemannZeta (s : ℂ)).re) := by
    rw [Real.exp_log (riemannZeta_re_pos hs)]
  rw [h1, h2]
  exact Real.exp_le_exp.mpr hlog

end ReimannOperatorChecked.PrimeGas
