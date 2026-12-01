-- ContinuousMartingale.lean — SF-017: real-valued martingales on a general
-- probability space (discrete AND continuous time), Lean 4 + Mathlib.
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- SCOPE. This is the general (non-finite) counterpart of the core-Lean file
-- `research/red-functor/sovereign-finance/lean/Martingale.lean`, which works
-- on `Fin n` with natural-number weights and integer-valued variables.
-- Here the sample space is an arbitrary probability space `(Ω, m0, P)`,
-- random variables are real-valued (`Ω → ℝ`), sigma-algebras are genuine
-- (countably closed) sub-sigma-algebras, conditional expectation is
-- Mathlib's `P[X | m]` (the L¹ conditional expectation), and filtrations
-- are indexed by an arbitrary preorder `ι` — in particular by `ℕ`
-- (discrete time) and by `ℝ≥0` (continuous time).
-- Finite-file counterpart -> general theorem here:
--   condNum_add / condNum_smul      -> condExp_add_real / condExp_smul_real
--   condNum_const                   -> condExp_const_real
--   condNum_take_out                -> condExp_take_out_real
--   cond_tower                      -> condExp_tower_real
--   condNum_total                   -> integral_condExp_real
--   FinFiltration.ofPartitions      -> filtration_of_monotone
--   martingale_const / _add / _smul -> martingale_const_real / _add_real / _smul_real
--   martingale_block_sum            -> martingale_setIntegral_eq_real
--   martingale_totalExp_const       -> martingale_integral_const_real
--                                      (+ continuous-time corollary)
-- plus, beyond the finite file: closed martingales `t ↦ P[X | ℱ t]`, and the
-- discrete martingale transform `∑_{k<n} H_k (M_{k+1} - M_k)` of a bounded
-- adapted integrand against a real martingale on a general space.
-- NOT claimed here: the continuous-time stochastic (Ito) integral, the Ito
-- formula, Brownian motion existence — those are SF-016 / SF-015.

import Mathlib.Probability.Martingale.Basic

open MeasureTheory
open scoped NNReal

noncomputable section

set_option linter.unusedSectionVars false

namespace SovereignFinance.ContinuousMartingale

variable {Ω : Type*} {m0 : MeasurableSpace Ω} {P : Measure Ω} [IsProbabilityMeasure P]

-- ============================================================
-- §1. Conditional expectation of real random variables
-- ============================================================

/-- Linearity (sum) of conditional expectation, a.e. -/
theorem condExp_add_real {X Y : Ω → ℝ} (hX : Integrable X P) (hY : Integrable Y P)
    (m : MeasurableSpace Ω) :
    P[X + Y | m] =ᵐ[P] P[X | m] + P[Y | m] :=
  condExp_add hX hY m

/-- Linearity (scalar) of conditional expectation, a.e. -/
theorem condExp_smul_real (c : ℝ) (X : Ω → ℝ) (m : MeasurableSpace Ω) :
    P[c • X | m] =ᵐ[P] c • P[X | m] :=
  condExp_smul c X m

/-- The conditional expectation of a constant is that constant. -/
theorem condExp_const_real {m : MeasurableSpace Ω} (hm : m ≤ m0) (c : ℝ) :
    P[fun _ => c | m] = fun _ => c :=
  condExp_const hm c

/-- "Taking out what is known": an `m`-measurable factor comes out of `P[· | m]`. -/
theorem condExp_take_out_real {m : MeasurableSpace Ω} {X Y : Ω → ℝ}
    (hX : StronglyMeasurable[m] X) (hXY : Integrable (X * Y) P) (hY : Integrable Y P) :
    P[X * Y | m] =ᵐ[P] X * P[Y | m] :=
  condExp_mul_of_stronglyMeasurable_left hX hXY hY

/-- Tower property: conditioning on a finer then a coarser sigma-algebra is
    conditioning on the coarser one. -/
theorem condExp_tower_real {m₁ m₂ : MeasurableSpace Ω} (h12 : m₁ ≤ m₂) (h2 : m₂ ≤ m0)
    (X : Ω → ℝ) :
    P[P[X | m₂] | m₁] =ᵐ[P] P[X | m₁] :=
  condExp_condExp_of_le h12 h2

/-- Total expectation: `E[E[X | m]] = E[X]`. -/
theorem integral_condExp_real {m : MeasurableSpace Ω} (hm : m ≤ m0) (X : Ω → ℝ) :
    ∫ ω, (P[X | m]) ω ∂P = ∫ ω, X ω ∂P :=
  integral_condExp hm

-- ============================================================
-- §2. Filtrations
-- ============================================================

/-- Any monotone family of sub-sigma-algebras of `m0` is a filtration (the
    general counterpart of `FinFiltration.ofPartitions`). -/
def filtration_of_monotone {ι : Type*} [Preorder ι] (F : ι → MeasurableSpace Ω)
    (hmono : Monotone F) (hle : ∀ i, F i ≤ m0) : Filtration ι m0 :=
  ⟨F, hmono, hle⟩

-- ============================================================
-- §3. Real martingales over an arbitrary time index
-- ============================================================

section General

variable {ι : Type*} [Preorder ι] {ℱ : Filtration ι m0}

/-- Constant processes are martingales. -/
theorem martingale_const_real (ℱ : Filtration ι m0) (c : ℝ) :
    Martingale (fun _ _ => c) ℱ P :=
  martingale_const ℱ P c

/-- The sum of two real martingales is a martingale. -/
theorem martingale_add_real {M N : ι → Ω → ℝ} (hM : Martingale M ℱ P)
    (hN : Martingale N ℱ P) : Martingale (M + N) ℱ P :=
  hM.add hN

/-- A scalar multiple of a real martingale is a martingale. -/
theorem martingale_smul_real {M : ι → Ω → ℝ} (c : ℝ) (hM : Martingale M ℱ P) :
    Martingale (c • M) ℱ P :=
  hM.smul c

/-- Closed martingales: for any `X`, `t ↦ E[X | ℱ t]` is a martingale. -/
theorem martingale_condExp_real (X : Ω → ℝ) (ℱ : Filtration ι m0) :
    Martingale (fun i => P[X | ℱ i]) ℱ P :=
  martingale_condExp X ℱ P

/-- Block sums: on every `ℱ i`-measurable event `A`, `∫_A M i = ∫_A M j` for
    `i ≤ j` (the general form of the finite `martingale_block_sum`). -/
theorem martingale_setIntegral_eq_real {M : ι → Ω → ℝ} (hM : Martingale M ℱ P)
    {i j : ι} (hij : i ≤ j) {A : Set Ω} (hA : MeasurableSet[ℱ i] A) :
    ∫ ω in A, M i ω ∂P = ∫ ω in A, M j ω ∂P := by
  have h := hM.condExp_ae_eq hij
  rw [← setIntegral_condExp (ℱ.le i) (hM.integrable j) hA]
  exact setIntegral_congr_ae (ℱ.le i A hA) (h.mono fun ω hω _ => hω.symm)

/-- A martingale has constant expectation: `E[M i] = E[M j]` for `i ≤ j`. -/
theorem martingale_integral_const_real {M : ι → Ω → ℝ} (hM : Martingale M ℱ P)
    {i j : ι} (hij : i ≤ j) :
    ∫ ω, M i ω ∂P = ∫ ω, M j ω ∂P := by
  have h := martingale_setIntegral_eq_real hM hij (A := Set.univ) MeasurableSet.univ
  simpa using h

end General

/-- Continuous time: a real martingale indexed by `ℝ≥0` has constant expectation. -/
theorem continuousTime_martingale_integral_const {ℱ : Filtration ℝ≥0 m0}
    {M : ℝ≥0 → Ω → ℝ} (hM : Martingale M ℱ P) {s t : ℝ≥0} (hst : s ≤ t) :
    ∫ ω, M s ω ∂P = ∫ ω, M t ω ∂P :=
  martingale_integral_const_real hM hst

/-- Continuous time: a real martingale indexed by `ℝ≥0` satisfies the
    martingale identity on every `ℱ s`-event. -/
theorem continuousTime_martingale_setIntegral_eq {ℱ : Filtration ℝ≥0 m0}
    {M : ℝ≥0 → Ω → ℝ} (hM : Martingale M ℱ P) {s t : ℝ≥0} (hst : s ≤ t) {A : Set Ω}
    (hA : MeasurableSet[ℱ s] A) :
    ∫ ω in A, M s ω ∂P = ∫ ω in A, M t ω ∂P :=
  martingale_setIntegral_eq_real hM hst hA

-- ============================================================
-- §4. Discrete martingale transform on a general space
-- ============================================================

/-- The discrete martingale transform `(H • M)_n = ∑_{k<n} H_k (M_{k+1} - M_k)`. -/
def transform (H M : ℕ → Ω → ℝ) : ℕ → Ω → ℝ :=
  fun n => ∑ k ∈ Finset.range n, H k * (M (k + 1) - M k)

theorem transform_neg (H M : ℕ → Ω → ℝ) : transform H (-M) = -transform H M := by
  funext n ω
  simp only [transform, Pi.neg_apply, Finset.sum_apply, Pi.mul_apply, Pi.sub_apply]
  rw [← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun k _ => ?_
  ring

theorem transform_sub (H₁ H₂ M : ℕ → Ω → ℝ) :
    transform (fun n => H₁ n - H₂ n) M = transform H₁ M - transform H₂ M := by
  funext n ω
  simp only [transform, Pi.sub_apply, Finset.sum_apply, Pi.mul_apply]
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun k _ => ?_
  ring

/-- Nonnegative bounded adapted integrand against a martingale: martingale. -/
theorem transform_martingale_of_nonneg {ℱ : Filtration ℕ m0} {ξ M : ℕ → Ω → ℝ} {R : ℝ}
    (hM : Martingale M ℱ P) (hξ : StronglyAdapted ℱ ξ) (hR : ∀ n ω, ξ n ω ≤ R)
    (hpos : ∀ n ω, 0 ≤ ξ n ω) : Martingale (transform ξ M) ℱ P := by
  have hsub : Submartingale (transform ξ M) ℱ P :=
    hM.submartingale.sum_mul_sub hξ hR hpos
  have hsub' : Submartingale (transform ξ (-M)) ℱ P :=
    hM.neg.submartingale.sum_mul_sub hξ hR hpos
  have hsup : Supermartingale (transform ξ M) ℱ P := by
    have := hsub'.neg
    rwa [transform_neg, neg_neg] at this
  exact martingale_iff.mpr ⟨hsup, hsub⟩

/-- The discrete martingale transform of a bounded adapted (i.e. predictable
    with respect to the increment `M_{k+1} - M_k`) real integrand against a
    real martingale on a general probability space is a martingale. -/
theorem transform_martingale {ℱ : Filtration ℕ m0} {H M : ℕ → Ω → ℝ}
    (hM : Martingale M ℱ P) (hH : StronglyAdapted ℱ H) (hbdd : ∃ R, ∀ n ω, |H n ω| ≤ R) :
    Martingale (transform H M) ℱ P := by
  obtain ⟨R, hR⟩ := hbdd
  set Hp : ℕ → Ω → ℝ := fun n ω => max (H n ω) 0 with hHp
  set Hm : ℕ → Ω → ℝ := fun n ω => max (-H n ω) 0 with hHm
  have hHpA : StronglyAdapted ℱ Hp := fun n =>
    @StronglyMeasurable.sup _ _ _ _ (ℱ n) _ _ _ (hH n) (@stronglyMeasurable_const _ _ (ℱ n) _ _)
  have hHmA : StronglyAdapted ℱ Hm := fun n =>
    @StronglyMeasurable.sup _ _ _ _ (ℱ n) _ _ _ (hH n).neg (@stronglyMeasurable_const _ _ (ℱ n) _ _)
  have hHpR : ∀ n ω, Hp n ω ≤ R := fun n ω =>
    max_le ((le_abs_self _).trans (hR n ω)) ((abs_nonneg _).trans (hR n ω))
  have hHmR : ∀ n ω, Hm n ω ≤ R := fun n ω =>
    max_le ((neg_le_abs _).trans (hR n ω)) ((abs_nonneg _).trans (hR n ω))
  have hsplit : H = fun n => Hp n - Hm n := by
    funext n ω
    simp only [hHp, hHm, Pi.sub_apply]
    rcases le_total 0 (H n ω) with h | h
    · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h)]; ring
    · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h)]; ring
  rw [hsplit, transform_sub]
  exact (transform_martingale_of_nonneg hM hHpA hHpR fun _ _ => le_max_right _ _).sub
    (transform_martingale_of_nonneg hM hHmA hHmR fun _ _ => le_max_right _ _)

end SovereignFinance.ContinuousMartingale

-- ============================================================
-- Kernel-dependency audit (expected: [propext, Classical.choice, Quot.sound])
-- ============================================================

#print axioms SovereignFinance.ContinuousMartingale.condExp_add_real
#print axioms SovereignFinance.ContinuousMartingale.condExp_smul_real
#print axioms SovereignFinance.ContinuousMartingale.condExp_const_real
#print axioms SovereignFinance.ContinuousMartingale.condExp_take_out_real
#print axioms SovereignFinance.ContinuousMartingale.condExp_tower_real
#print axioms SovereignFinance.ContinuousMartingale.integral_condExp_real
#print axioms SovereignFinance.ContinuousMartingale.filtration_of_monotone
#print axioms SovereignFinance.ContinuousMartingale.martingale_const_real
#print axioms SovereignFinance.ContinuousMartingale.martingale_add_real
#print axioms SovereignFinance.ContinuousMartingale.martingale_smul_real
#print axioms SovereignFinance.ContinuousMartingale.martingale_condExp_real
#print axioms SovereignFinance.ContinuousMartingale.martingale_setIntegral_eq_real
#print axioms SovereignFinance.ContinuousMartingale.martingale_integral_const_real
#print axioms SovereignFinance.ContinuousMartingale.continuousTime_martingale_integral_const
#print axioms SovereignFinance.ContinuousMartingale.continuousTime_martingale_setIntegral_eq
#print axioms SovereignFinance.ContinuousMartingale.transform
#print axioms SovereignFinance.ContinuousMartingale.transform_neg
#print axioms SovereignFinance.ContinuousMartingale.transform_sub
#print axioms SovereignFinance.ContinuousMartingale.transform_martingale_of_nonneg
#print axioms SovereignFinance.ContinuousMartingale.transform_martingale
