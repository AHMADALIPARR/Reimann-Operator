-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- RED nonlinear Lyapunov stability of the regular equilibria (A11).
--
-- Inputs (already proved, imported, not re-assumed):
--   A8 (RedEnergyConservation.lean): dH/dt = 0 at every time where the
--       state-form equations hold and g'(v) != 0
--       (`redEnergy_hasDerivAt_zero`);
--   A9 (RedEquilibriumMinima.lean): H has a strict local minimum at
--       (redVpos, 0) and at (redVneg, 0)
--       (`redEnergy_strictLocalMin_pos` / `_neg`).
--
-- State space: ℝ × ℝ with x = (v, i) and Mathlib's product (sup) metric,
--   dist (v, i) (v', i') = max |v - v'| |i - i'|.
--
-- Qualifying trajectory (`RedQualifyingTrajectory I v i`): the time
-- domain I is an order-connected subset of ℝ (any interval, open,
-- closed or half-open, bounded or not); v and i are continuous on I;
-- at every interior time t of I the RED state-form equations
--   dv/dt = i / (C g'(v)),  di/dt = v (1 - f(v)) / L
-- hold as `HasDerivAt` statements, and g'(v(t)) != 0 there.
-- These are exactly the A8 hypotheses, localised to the solution's own
-- interval, plus continuity up to any endpoints the interval contains.
-- No existence theorem is assumed: the statements below are about every
-- solution that exists; non-vacuity is shown by the constant trajectory
-- at each equilibrium (`redQualifying_const_pos` / `_neg`).
--
-- What is proved here:
--   (1) energy conservation on the trajectory's own interval
--       (`RedQualifyingTrajectory.energy_eq`), via the mean value theorem
--       on [s, t] ⊆ I from A8 (A8's `redEnergy_const` needs a global
--       solution on all of ℝ; this is the interval version);
--   (2) a general trapping-region lemma (`red_trap`): if H ≥ c on the
--       sphere of radius r about (v0, 0), then the region
--       {x | dist x (v0, 0) < r ∧ H x < c} is invariant (forwards AND
--       backwards in time) for every qualifying trajectory — proved by
--       the intermediate value theorem on t ↦ dist (x t) (v0, 0);
--   (3) the sublevel-set lemma (`red_sphere_energy_gap`): for a strict
--       local minimum at (v0, 0) and every small r > 0 there is c > H(v0, 0)
--       with H ≥ c on the sphere of radius r (compactness of the sphere
--       in finite dimensions + continuity of H);
--   (4) Lyapunov stability (`red_lyapunov_stable_pos` / `_neg`): for
--       every ε > 0 there is δ > 0 such that every qualifying trajectory
--       with dist (x t₀) (v±, 0) < δ at some t₀ ∈ I stays within ε of
--       (v±, 0) at every t ∈ I.
-- NOT proved (and not claimed): asymptotic stability (false for this
-- conservative system: energy is constant, so non-equilibrium orbits do
-- not converge to the centre), global existence of solutions, and any
-- statement about the nonregular zero state (0, 0).

import ReimannOperatorChecked.PrimeGas.RedEnergyConservation
import ReimannOperatorChecked.PrimeGas.RedEquilibriumMinima
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.Compact
import Mathlib.Topology.MetricSpace.ProperSpace
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Normed.Module.FiniteDimension

open Set Metric Topology

namespace ReimannOperatorChecked.PrimeGas

/-- The RED energy as a function on the state space `ℝ × ℝ`. -/
noncomputable def redEnergyState (x : ℝ × ℝ) : ℝ := redEnergy x.1 x.2

theorem continuous_redEnergyState : Continuous redEnergyState := by
  unfold redEnergyState redEnergy
  have hU : Continuous redPotential := differentiable_redPotential.continuous
  exact (continuous_const.mul (continuous_snd.pow 2)).add (hU.comp continuous_fst)

/-- A qualifying RED trajectory on the time domain `I`: `I` is an
    interval (order-connected), `v`, `i` are continuous on `I`, and at
    every interior time the state-form equations hold with `g'(v) ≠ 0`.
    These are the A8 hypotheses localised to `I`. -/
structure RedQualifyingTrajectory (I : Set ℝ) (v i : ℝ → ℝ) : Prop where
  ordConnected : I.OrdConnected
  continuousOn_v : ContinuousOn v I
  continuousOn_i : ContinuousOn i I
  hasDerivAt_v : ∀ t ∈ interior I, HasDerivAt v (i t / (redCap * redGderiv (v t))) t
  hasDerivAt_i : ∀ t ∈ interior I, HasDerivAt i (v t * (1 - redF (v t)) / redInd) t
  regular : ∀ t ∈ interior I, redGderiv (v t) ≠ 0

namespace RedQualifyingTrajectory

variable {I : Set ℝ} {v i : ℝ → ℝ}

theorem continuousOn_state (h : RedQualifyingTrajectory I v i) :
    ContinuousOn (fun t => (v t, i t)) I :=
  h.continuousOn_v.prodMk h.continuousOn_i

theorem continuousOn_energy (h : RedQualifyingTrajectory I v i) :
    ContinuousOn (fun t => redEnergyState (v t, i t)) I :=
  continuous_redEnergyState.comp_continuousOn h.continuousOn_state

/-- Energy conservation on the trajectory's own interval (A8 localised):
    the energy takes the same value at any two times of `I`. -/
theorem energy_eq (h : RedQualifyingTrajectory I v i) {s t : ℝ}
    (hs : s ∈ I) (ht : t ∈ I) :
    redEnergyState (v s, i s) = redEnergyState (v t, i t) := by
  have key : ∀ a b, a ∈ I → b ∈ I → a < b →
      redEnergyState (v a, i a) = redEnergyState (v b, i b) := by
    intro a b ha hb hab
    have hsub : Icc a b ⊆ I := h.ordConnected.out ha hb
    have hIoo : Ioo a b ⊆ interior I :=
      interior_maximal (Ioo_subset_Icc_self.trans hsub) isOpen_Ioo
    obtain ⟨c, _hc, hslope⟩ := exists_hasDerivAt_eq_slope
      (fun t => redEnergyState (v t, i t)) (fun _ => (0 : ℝ)) hab
      (h.continuousOn_energy.mono hsub)
      (fun x hx => by
        have hx' := hIoo hx
        exact redEnergy_hasDerivAt_zero (h.hasDerivAt_v x hx') (h.hasDerivAt_i x hx')
          rfl rfl (h.regular x hx'))
    have hne : b - a ≠ 0 := sub_ne_zero.mpr (ne_of_gt hab)
    have h0 := hslope.symm
    rw [div_eq_zero_iff] at h0
    rcases h0 with h0 | h0
    · linarith
    · exact absurd h0 hne
  rcases lt_trichotomy s t with hst | hst | hst
  · exact key s t hs ht hst
  · rw [hst]
  · exact (key t s ht hs hst).symm

end RedQualifyingTrajectory

/-- Trapping-region lemma (general, for any centre `(v0, 0)`): if the
    energy is at least `c` on the sphere of radius `r` about `(v0, 0)`,
    then `{x | dist x (v0, 0) < r ∧ H x < c}` is invariant, forwards and
    backwards, under every qualifying trajectory. -/
theorem red_trap {v0 r c : ℝ}
    (hc : ∀ x ∈ sphere ((v0, 0) : ℝ × ℝ) r, c ≤ redEnergyState x)
    {I : Set ℝ} {v i : ℝ → ℝ} (h : RedQualifyingTrajectory I v i)
    {t₀ : ℝ} (ht₀ : t₀ ∈ I)
    (hd : dist (v t₀, i t₀) ((v0, 0) : ℝ × ℝ) < r)
    (hE : redEnergyState (v t₀, i t₀) < c) :
    ∀ t ∈ I, dist (v t, i t) ((v0, 0) : ℝ × ℝ) < r ∧ redEnergyState (v t, i t) < c := by
  intro t ht
  have hEt : redEnergyState (v t, i t) < c := by
    rw [← h.energy_eq ht₀ ht]; exact hE
  refine ⟨?_, hEt⟩
  by_contra hge0
  have hge := not_lt.mp hge0
  set φ : ℝ → ℝ := fun s => dist (v s, i s) ((v0, 0) : ℝ × ℝ) with hφ
  have hsub : uIcc t₀ t ⊆ I := h.ordConnected.uIcc_subset ht₀ ht
  have hφc : ContinuousOn φ (uIcc t₀ t) :=
    (continuous_id.dist continuous_const).comp_continuousOn (h.continuousOn_state.mono hsub)
  have hr : r ∈ uIcc (φ t₀) (φ t) := by
    rw [uIcc_of_le (le_of_lt (lt_of_lt_of_le hd hge))]
    exact ⟨le_of_lt hd, hge⟩
  obtain ⟨s, hs, hφs⟩ := intermediate_value_uIcc hφc hr
  have hsph : (v s, i s) ∈ sphere ((v0, 0) : ℝ × ℝ) r := by
    rw [mem_sphere]; exact hφs
  have h1 := hc _ hsph
  have h2 := h.energy_eq ht₀ (hsub hs)
  linarith

/-- On a sphere of radius `r` smaller than the strict-minimum radius,
    every point is a non-equilibrium point of the minimum neighbourhood. -/
theorem red_sphere_energy_gt {v0 δ0 r : ℝ}
    (hmin : ∀ v i : ℝ, |v - v0| < δ0 → |i| < δ0 →
      (v ≠ v0 ∨ i ≠ 0) → redEnergy v0 0 < redEnergy v i)
    (hr : 0 < r) (hrδ : r < δ0) :
    ∀ x ∈ sphere ((v0, 0) : ℝ × ℝ) r, redEnergyState (v0, 0) < redEnergyState x := by
  intro x hx
  rw [mem_sphere, Prod.dist_eq, Real.dist_eq, Real.dist_eq, sub_zero] at hx
  have h1 : |x.1 - v0| ≤ r := hx ▸ le_max_left _ _
  have h2 : |x.2| ≤ r := hx ▸ le_max_right _ _
  have hne : x.1 ≠ v0 ∨ x.2 ≠ 0 := by
    by_contra hcon
    rw [not_or, not_not, not_not] at hcon
    rw [hcon.1, hcon.2, sub_self, abs_zero, max_self] at hx
    linarith
  exact hmin x.1 x.2 (lt_of_le_of_lt h1 hrδ) (lt_of_le_of_lt h2 hrδ) hne

/-- Sublevel-set lemma: at a strict local minimum `(v0, 0)` of `H`, for
    every small radius `r` there is an energy level `c > H(v0, 0)` with
    `H ≥ c` on the whole sphere of radius `r` (compact sphere, continuous
    `H`, minimum attained). -/
theorem red_sphere_energy_gap {v0 δ0 r : ℝ}
    (hmin : ∀ v i : ℝ, |v - v0| < δ0 → |i| < δ0 →
      (v ≠ v0 ∨ i ≠ 0) → redEnergy v0 0 < redEnergy v i)
    (hr : 0 < r) (hrδ : r < δ0) :
    ∃ c, redEnergyState (v0, 0) < c ∧
      ∀ x ∈ sphere ((v0, 0) : ℝ × ℝ) r, c ≤ redEnergyState x := by
  have hK : IsCompact (sphere ((v0, 0) : ℝ × ℝ) r) := isCompact_sphere _ _
  have hne : (sphere ((v0, 0) : ℝ × ℝ) r).Nonempty := NormedSpace.sphere_nonempty.mpr hr.le
  obtain ⟨y, hy, hymin⟩ :=
    hK.exists_isMinOn hne continuous_redEnergyState.continuousOn
  exact ⟨redEnergyState y, red_sphere_energy_gt hmin hr hrδ y hy,
    fun x hx => hymin hx⟩

/-- General Lyapunov stability at a strict local minimum `(v0, 0)` of the
    energy, for qualifying trajectories. -/
theorem red_lyapunov_stable_of_strictMin {v0 : ℝ}
    (hmin : ∃ δ > 0, ∀ v i : ℝ, |v - v0| < δ → |i| < δ →
      (v ≠ v0 ∨ i ≠ 0) → redEnergy v0 0 < redEnergy v i) :
    ∀ ε > 0, ∃ δ > 0, ∀ (I : Set ℝ) (v i : ℝ → ℝ) (t₀ : ℝ),
      RedQualifyingTrajectory I v i → t₀ ∈ I →
      dist (v t₀, i t₀) ((v0, 0) : ℝ × ℝ) < δ →
      ∀ t ∈ I, dist (v t, i t) ((v0, 0) : ℝ × ℝ) < ε := by
  intro ε hε
  obtain ⟨δ0, hδ0, hmin⟩ := hmin
  set r := min ε δ0 / 2 with hr_def
  have hm : 0 < min ε δ0 := lt_min hε hδ0
  have hr : 0 < r := by rw [hr_def]; linarith
  have hrδ : r < δ0 := by
    have := min_le_right ε δ0; rw [hr_def]; linarith
  have hrε : r < ε := by
    have := min_le_left ε δ0; rw [hr_def]; linarith
  obtain ⟨c, hcgt, hc⟩ := red_sphere_energy_gap hmin hr hrδ
  have hcont : ContinuousAt redEnergyState ((v0, 0) : ℝ × ℝ) :=
    continuous_redEnergyState.continuousAt
  obtain ⟨δ1, hδ1, hδ1E⟩ :=
    Metric.continuousAt_iff.mp hcont (c - redEnergyState (v0, 0)) (by linarith)
  refine ⟨min δ1 r, lt_min hδ1 hr, ?_⟩
  intro I v i t₀ h ht₀ hd t ht
  have hd1 : dist (v t₀, i t₀) ((v0, 0) : ℝ × ℝ) < δ1 := lt_of_lt_of_le hd (min_le_left _ _)
  have hdr : dist (v t₀, i t₀) ((v0, 0) : ℝ × ℝ) < r := lt_of_lt_of_le hd (min_le_right _ _)
  have hE : redEnergyState (v t₀, i t₀) < c := by
    have := hδ1E hd1
    rw [Real.dist_eq] at this
    have := (abs_lt.mp this).2
    linarith
  exact lt_trans (red_trap hc h ht₀ hdr hE t ht).1 hrε

/-- A11 (positive regular equilibrium): nonlinear Lyapunov stability of
    `(redVpos, 0) = (+29.347340269379632 V, 0)`. -/
theorem red_lyapunov_stable_pos :
    ∀ ε > 0, ∃ δ > 0, ∀ (I : Set ℝ) (v i : ℝ → ℝ) (t₀ : ℝ),
      RedQualifyingTrajectory I v i → t₀ ∈ I →
      dist (v t₀, i t₀) ((redVpos, 0) : ℝ × ℝ) < δ →
      ∀ t ∈ I, dist (v t, i t) ((redVpos, 0) : ℝ × ℝ) < ε :=
  red_lyapunov_stable_of_strictMin redEnergy_strictLocalMin_pos

/-- A11 (negative regular equilibrium): nonlinear Lyapunov stability of
    `(redVneg, 0) = (-29.347340269379632 V, 0)`. -/
theorem red_lyapunov_stable_neg :
    ∀ ε > 0, ∃ δ > 0, ∀ (I : Set ℝ) (v i : ℝ → ℝ) (t₀ : ℝ),
      RedQualifyingTrajectory I v i → t₀ ∈ I →
      dist (v t₀, i t₀) ((redVneg, 0) : ℝ × ℝ) < δ →
      ∀ t ∈ I, dist (v t, i t) ((redVneg, 0) : ℝ × ℝ) < ε :=
  red_lyapunov_stable_of_strictMin redEnergy_strictLocalMin_neg

/-- Trapping region at the positive equilibrium, explicit form: for every
    radius `0 < r < 1/2` there is an energy level `c > H(v+, 0)` whose
    trap `{dist < r, H < c}` contains `(v+, 0)` and is invariant. -/
theorem red_trap_region_pos {r : ℝ} (hr : 0 < r) (hr' : r < 1 / 2) :
    ∃ c, redEnergyState (redVpos, 0) < c ∧
      ∀ (I : Set ℝ) (v i : ℝ → ℝ) (t₀ : ℝ), RedQualifyingTrajectory I v i → t₀ ∈ I →
        dist (v t₀, i t₀) ((redVpos, 0) : ℝ × ℝ) < r → redEnergyState (v t₀, i t₀) < c →
        ∀ t ∈ I, dist (v t, i t) ((redVpos, 0) : ℝ × ℝ) < r ∧
          redEnergyState (v t, i t) < c := by
  have hmin' : ∀ v i : ℝ, |v - redVpos| < 1 / 2 → |i| < 1 / 2 →
      (v ≠ redVpos ∨ i ≠ 0) → redEnergy redVpos 0 < redEnergy v i := by
    -- re-derive at the explicit radius 1/2 from the A9 proof's δ = 1/2
    intro v i hv hi hne
    have hL : (0:ℝ) ≤ (1 / 2) * redInd * i ^ 2 :=
      mul_nonneg (le_of_lt (mul_pos (by norm_num) redInd_pos)) (sq_nonneg i)
    have hE0 : redEnergy redVpos 0 = redPotential redVpos := by unfold redEnergy; simp
    rw [show redEnergy v i = (1 / 2) * redInd * i ^ 2 + redPotential v from rfl, hE0]
    rcases hne with h | h
    · have hU := redPotential_gt_of_pos hv h; linarith
    · have hU : redPotential redVpos ≤ redPotential v := by
        by_cases hv0 : v = redVpos
        · rw [hv0]
        · exact le_of_lt (redPotential_gt_of_pos hv hv0)
      have hi2 : (0:ℝ) < (1 / 2) * redInd * i ^ 2 :=
        mul_pos (mul_pos (by norm_num) redInd_pos) (sq_pos_of_ne_zero h)
      linarith
  obtain ⟨c, hcgt, hc⟩ := red_sphere_energy_gap hmin' hr hr'
  exact ⟨c, hcgt, fun I v i t₀ h ht₀ hd hE => red_trap hc h ht₀ hd hE⟩

/-- Trapping region at the negative equilibrium, explicit form. -/
theorem red_trap_region_neg {r : ℝ} (hr : 0 < r) (hr' : r < 1 / 2) :
    ∃ c, redEnergyState (redVneg, 0) < c ∧
      ∀ (I : Set ℝ) (v i : ℝ → ℝ) (t₀ : ℝ), RedQualifyingTrajectory I v i → t₀ ∈ I →
        dist (v t₀, i t₀) ((redVneg, 0) : ℝ × ℝ) < r → redEnergyState (v t₀, i t₀) < c →
        ∀ t ∈ I, dist (v t, i t) ((redVneg, 0) : ℝ × ℝ) < r ∧
          redEnergyState (v t, i t) < c := by
  have hmin' : ∀ v i : ℝ, |v - redVneg| < 1 / 2 → |i| < 1 / 2 →
      (v ≠ redVneg ∨ i ≠ 0) → redEnergy redVneg 0 < redEnergy v i := by
    intro v i hv hi hne
    have hL : (0:ℝ) ≤ (1 / 2) * redInd * i ^ 2 :=
      mul_nonneg (le_of_lt (mul_pos (by norm_num) redInd_pos)) (sq_nonneg i)
    have hE0 : redEnergy redVneg 0 = redPotential redVneg := by unfold redEnergy; simp
    rw [show redEnergy v i = (1 / 2) * redInd * i ^ 2 + redPotential v from rfl, hE0]
    rcases hne with h | h
    · have hU := redPotential_gt_of_neg hv h; linarith
    · have hU : redPotential redVneg ≤ redPotential v := by
        by_cases hv0 : v = redVneg
        · rw [hv0]
        · exact le_of_lt (redPotential_gt_of_neg hv hv0)
      have hi2 : (0:ℝ) < (1 / 2) * redInd * i ^ 2 :=
        mul_pos (mul_pos (by norm_num) redInd_pos) (sq_pos_of_ne_zero h)
      linarith
  obtain ⟨c, hcgt, hc⟩ := red_sphere_energy_gap hmin' hr hr'
  exact ⟨c, hcgt, fun I v i t₀ h ht₀ hd hE => red_trap hc h ht₀ hd hE⟩

/-! ### Non-vacuity: the hypothesis set is satisfiable -/

/-- The constant trajectory at the positive equilibrium is a qualifying
    trajectory on all of `ℝ`. -/
theorem redQualifying_const_pos :
    RedQualifyingTrajectory univ (fun _ => redVpos) (fun _ => 0) where
  ordConnected := ordConnected_univ
  continuousOn_v := continuousOn_const
  continuousOn_i := continuousOn_const
  hasDerivAt_v := fun t _ => by simpa using hasDerivAt_const t redVpos
  hasDerivAt_i := fun t _ => by
    simpa [redF_redVpos] using hasDerivAt_const t (0 : ℝ)
  regular := fun _ _ => by
    rw [redGderiv_redVpos]
    have he : 0 < Real.exp 1 := Real.exp_pos 1
    have he1 : 1 < Real.exp 1 := Real.one_lt_exp_iff.mpr one_pos
    exact ne_of_gt (div_pos (by linarith) he)

/-- The constant trajectory at the negative equilibrium is a qualifying
    trajectory on all of `ℝ`. -/
theorem redQualifying_const_neg :
    RedQualifyingTrajectory univ (fun _ => redVneg) (fun _ => 0) where
  ordConnected := ordConnected_univ
  continuousOn_v := continuousOn_const
  continuousOn_i := continuousOn_const
  hasDerivAt_v := fun t _ => by simpa using hasDerivAt_const t redVneg
  hasDerivAt_i := fun t _ => by
    simpa [redF_redVneg] using hasDerivAt_const t (0 : ℝ)
  regular := fun _ _ => by
    rw [redGderiv_redVneg]
    have he : 0 < Real.exp 1 := Real.exp_pos 1
    have he1 : 1 < Real.exp 1 := Real.one_lt_exp_iff.mpr one_pos
    exact ne_of_gt (div_pos (by linarith) he)

/-- Non-vacuity of the stability statement: the hypotheses of
    `red_lyapunov_stable_pos` are met by an actual trajectory for every
    δ > 0 (the equilibrium solution, starting at distance 0 < δ). -/
theorem red_lyapunov_hyps_satisfiable_pos (δ : ℝ) (hδ : 0 < δ) :
    ∃ (I : Set ℝ) (v i : ℝ → ℝ) (t₀ : ℝ), RedQualifyingTrajectory I v i ∧ t₀ ∈ I ∧
      dist (v t₀, i t₀) ((redVpos, 0) : ℝ × ℝ) < δ :=
  ⟨univ, fun _ => redVpos, fun _ => 0, 0, redQualifying_const_pos, mem_univ _,
    by simpa using hδ⟩

theorem red_lyapunov_hyps_satisfiable_neg (δ : ℝ) (hδ : 0 < δ) :
    ∃ (I : Set ℝ) (v i : ℝ → ℝ) (t₀ : ℝ), RedQualifyingTrajectory I v i ∧ t₀ ∈ I ∧
      dist (v t₀, i t₀) ((redVneg, 0) : ℝ × ℝ) < δ :=
  ⟨univ, fun _ => redVneg, fun _ => 0, 0, redQualifying_const_neg, mem_univ _,
    by simpa using hδ⟩

#print axioms RedQualifyingTrajectory.energy_eq
#print axioms red_trap
#print axioms red_sphere_energy_gap
#print axioms red_lyapunov_stable_of_strictMin
#print axioms red_lyapunov_stable_pos
#print axioms red_lyapunov_stable_neg
#print axioms red_trap_region_pos
#print axioms red_trap_region_neg
#print axioms redQualifying_const_pos
#print axioms redQualifying_const_neg
#print axioms red_lyapunov_hyps_satisfiable_pos
#print axioms red_lyapunov_hyps_satisfiable_neg

end ReimannOperatorChecked.PrimeGas
