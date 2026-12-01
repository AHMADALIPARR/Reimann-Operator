-- RiskMeasuresDual.lean — SF-019: real-valued convex and coherent risk
-- measures and their dual (robust) representation, Lean 4 + Mathlib.
-- SPDX-License-Identifier: AGPL-3.0-only
-- Copyright (C) 2026 AHMADALIPARR
--
-- SCOPE. This is the real-valued counterpart of the core-Lean file
-- `research/red-functor/sovereign-finance/lean/RiskMeasures.lean`, which works
-- with integer positions on `Fin n`. Here positions live in an ordered real
-- normed space `E` with a unit `u` satisfying `Y ≤ ‖Y‖ • u` (the abstract
-- shape of `L∞`), and the main instance is `E = L∞(Ω, m0, P)` =
-- `Lp ℝ ∞ P` on an ARBITRARY probability space, with `u` = the constant 1.
--
-- The axioms are the four of the finite file (monotonicity, cash
-- invariance, positive homogeneity, subadditivity) now for real-valued
-- risk on real-valued positions, plus the convex (Föllmer–Schied) class.
--
-- PROVED (dual representation, Föllmer–Schied Thm 4.16 / ADEH–Delbaen):
--   * every convex risk measure is 1-Lipschitz, hence continuous;
--   * convex case:  ρ(X) = max_{ℓ ∈ 𝓜} ( ℓ(-X) - α_min(ℓ) ),
--       α_min(ℓ) = sup_{ρ(Y) ≤ 0} ℓ(-Y)  (EReal-valued minimal penalty),
--     the max being attained;
--   * coherent case: ρ(X) = max_{ℓ ∈ 𝒬_ρ} ℓ(-X),
--       𝒬_ρ = {ℓ ∈ 𝓜 | ∀ Y, ℓ(-Y) ≤ ρ(Y)},  the max being attained,
--   where 𝓜 = continuous linear functionals ℓ that are positive (0 ≤ Y ⇒
--   0 ≤ ℓ Y) and normalised (ℓ u = 1). For `E = L∞(P)` these are exactly
--   the finitely additive probability measures absolutely continuous
--   w.r.t. P (the topological dual `ba`), which is the setting of the
--   general L∞ dual representation; the σ-additive refinement under the
--   Fatou property is NOT claimed here. Expected shortfall and
--   law-invariance (named in the core file's OPEN note) are also NOT
--   formalised here; this file covers real-valued axioms + dual representation.

import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.MeasureTheory.Function.LpSpace.Indicator
import Mathlib.MeasureTheory.Function.LpOrder
import Mathlib.Data.EReal.Operations
import Mathlib.MeasureTheory.Integral.Bochner.Basic

open MeasureTheory

noncomputable section

set_option linter.unusedSectionVars false

namespace SovereignFinance.RiskMeasuresDual

-- ============================================================
-- §1. Axioms (real-valued positions, real-valued risk)
-- ============================================================

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [PartialOrder E]
  [IsOrderedAddMonoid E]

/-- A monetary risk measure on positions in `E`, with cash unit `u`. -/
structure MonetaryRisk (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] [PartialOrder E]
    (u : E) where
  rho : E → ℝ
  mono : ∀ X Y, X ≤ Y → rho Y ≤ rho X
  cashAdd : ∀ X (m : ℝ), rho (X + m • u) = rho X - m

/-- A convex risk measure: monetary and convex. -/
structure ConvexRisk (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] [PartialOrder E]
    (u : E) extends MonetaryRisk E u where
  convex : ∀ X Y (a : ℝ), 0 ≤ a → a ≤ 1 →
    rho (a • X + (1 - a) • Y) ≤ a * rho X + (1 - a) * rho Y

/-- A coherent risk measure: the four axioms of the finite file
    (monotonicity, cash-additivity, positive homogeneity, subadditivity),
    now real-valued on real-valued positions. -/
structure CoherentRisk (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] [PartialOrder E]
    (u : E) extends MonetaryRisk E u where
  posHomog : ∀ X (c : ℝ), 0 ≤ c → rho (c • X) = c * rho X
  subadd : ∀ X Y, rho (X + Y) ≤ rho X + rho Y

variable {u : E}

/-- Coherent risk measures are convex. -/
def CoherentRisk.toConvexRisk (ρ : CoherentRisk E u) : ConvexRisk E u where
  toMonetaryRisk := ρ.toMonetaryRisk
  convex := by
    intro X Y a ha ha1
    calc ρ.rho (a • X + (1 - a) • Y) ≤ ρ.rho (a • X) + ρ.rho ((1 - a) • Y) := ρ.subadd _ _
      _ = a * ρ.rho X + (1 - a) * ρ.rho Y := by
        rw [ρ.posHomog X a ha, ρ.posHomog Y (1 - a) (by linarith)]

theorem CoherentRisk.rho_zero (ρ : CoherentRisk E u) : ρ.rho 0 = 0 := by
  have h := ρ.posHomog 0 0 le_rfl
  simpa using h

/-- Cash invariance for constants: `ρ(m • u) = ρ(0) - m`. -/
theorem MonetaryRisk.rho_cash (ρ : MonetaryRisk E u) (m : ℝ) :
    ρ.rho (m • u) = ρ.rho 0 - m := by
  have h := ρ.cashAdd 0 m
  simpa using h

-- ============================================================
-- §2. Continuity (1-Lipschitz in the norm)
-- ============================================================

/-- Under `Y ≤ ‖Y‖ • u` for all `Y`, every monetary risk measure is
    1-Lipschitz. -/
theorem MonetaryRisk.lipschitz (ρ : MonetaryRisk E u) (hu : ∀ Y : E, Y ≤ ‖Y‖ • u) :
    LipschitzWith 1 ρ.rho := by
  refine LipschitzWith.of_le_add fun X Y => ?_
  have h1 : Y ≤ X + ‖Y - X‖ • u :=
    calc Y = X + (Y - X) := by abel
      _ ≤ X + ‖Y - X‖ • u := by gcongr; exact hu _
  have h2 := ρ.mono _ _ h1
  rw [ρ.cashAdd] at h2
  rw [dist_comm, dist_eq_norm]
  linarith

-- ============================================================
-- §3. The dual objects
-- ============================================================

/-- `𝓜`: positive, normalised continuous linear functionals on `E`
    (for `E = L∞(P)`: finitely additive probabilities ≪ P). -/
def scenarios (u : E) : Set (E →L[ℝ] ℝ) :=
  {ℓ | (∀ Y, 0 ≤ Y → 0 ≤ ℓ Y) ∧ ℓ u = 1}

/-- The minimal penalty `α_min(ℓ) = sup_{ρ(Y) ≤ 0} ℓ(-Y)`, valued in `EReal`. -/
def minPenalty (ρ : MonetaryRisk E u) (ℓ : E →L[ℝ] ℝ) : EReal :=
  ⨆ Y ∈ {Y : E | ρ.rho Y ≤ 0}, ((ℓ (-Y) : ℝ) : EReal)

/-- `𝒬_ρ`: the scenarios dominated by a risk measure. -/
def dominated (ρ : MonetaryRisk E u) : Set (E →L[ℝ] ℝ) :=
  {ℓ | ℓ ∈ scenarios u ∧ ∀ Y, ℓ (-Y) ≤ ρ.rho Y}

-- ============================================================
-- §4. The separation step
-- ============================================================

/-- For a convex risk measure and a position `X₀`, Hahn–Banach separation of
    `X₀` from the open convex set `{ρ < ρ X₀}` yields a scenario `ℓ` with
    `ℓ(-Y) ≤ ℓ(-X₀) - ρ(X₀)` for every acceptable `Y` (`ρ Y ≤ 0`). -/
theorem exists_scenario_separating (ρ : ConvexRisk E u) (hu : ∀ Y : E, Y ≤ ‖Y‖ • u)
    (X₀ : E) :
    ∃ ℓ ∈ scenarios u, ∀ Y, ρ.rho Y ≤ 0 → ℓ (-Y) ≤ ℓ (-X₀) - ρ.rho X₀ := by
  have hcont : Continuous ρ.rho := (ρ.toMonetaryRisk.lipschitz hu).continuous
  set U : Set E := {Y | ρ.rho Y < ρ.rho X₀} with hU
  have hUo : IsOpen U := isOpen_lt hcont continuous_const
  have hUc : Convex ℝ U := by
    intro Y hY Z hZ a b ha hb hab
    simp only [hU, Set.mem_ofPred_eq] at hY hZ ⊢
    have hb' : b = 1 - a := by linarith
    subst hb'
    have h := ρ.convex Y Z a ha (by linarith)
    rcases eq_or_lt_of_le ha with h0 | h0
    · subst h0; simp only [zero_smul, zero_add, sub_zero, one_smul]; exact hZ
    · nlinarith
  have hX : X₀ ∉ U := by simp [hU]
  obtain ⟨f, hf⟩ := geometric_hahn_banach_open_point hUc hUo hX
  -- `f u < 0`
  have hfu : f u < 0 := by
    have hmem : X₀ + (1 : ℝ) • u ∈ U := by
      simp only [hU, Set.mem_ofPred_eq, ρ.cashAdd]; linarith
    have := hf _ hmem
    simp only [map_add, map_smul, smul_eq_mul, one_mul] at this
    linarith
  set c : ℝ := -f u with hc
  have hcpos : 0 < c := by linarith
  -- positivity of `-f`
  have hpos : ∀ Z, 0 ≤ Z → f Z ≤ 0 := by
    intro Z hZ
    refine le_of_forall_pos_lt_add fun ε hε => ?_
    have hmono : ρ.rho (X₀ + Z) ≤ ρ.rho X₀ :=
      ρ.mono _ _ (by simpa using add_le_add_left hZ X₀)
    have hmem : X₀ + Z + (ε / c) • u ∈ U := by
      simp only [hU, Set.mem_ofPred_eq, ρ.cashAdd]
      have : 0 < ε / c := div_pos hε hcpos
      linarith
    have h := hf _ hmem
    simp only [map_add, map_smul, smul_eq_mul] at h
    have : ε / c * f u = -ε := by rw [show f u = -c by linarith]; field_simp
    linarith
  -- the scenario
  set ℓ : E →L[ℝ] ℝ := (-c⁻¹) • f with hℓ
  have hℓapp : ∀ Y, ℓ Y = -(f Y) / c := by
    intro Y; simp [hℓ, div_eq_inv_mul]
  refine ⟨ℓ, ⟨fun Y hY => ?_, ?_⟩, fun Y hY => ?_⟩
  · rw [hℓapp]; exact div_nonneg (by linarith [hpos Y hY]) hcpos.le
  · rw [hℓapp, show f u = -c by linarith]; field_simp
  · refine le_of_forall_pos_lt_add fun ε hε => ?_
    have hmem : Y + (ε - ρ.rho X₀) • u ∈ U := by
      simp only [hU, Set.mem_ofPred_eq, ρ.cashAdd]; linarith
    have h := hf _ hmem
    simp only [map_add, map_smul, smul_eq_mul] at h
    rw [hℓapp, hℓapp, map_neg, map_neg, neg_neg, neg_neg]
    have hnum : 0 < f X₀ - f Y + (ε - ρ.rho X₀) * c := by
      have h' : (ε - ρ.rho X₀) * f u = -((ε - ρ.rho X₀) * c) := by rw [hc]; ring
      linarith
    have key : f X₀ / c - ρ.rho X₀ + ε - f Y / c
        = (f X₀ - f Y + (ε - ρ.rho X₀) * c) / c := by field_simp; ring
    have := div_pos hnum hcpos
    linarith

-- ============================================================
-- §5. Dual representation: convex case
-- ============================================================

/-- Lower bound for the penalty: `ℓ(-X) - ρ(X) ≤ α_min(ℓ)` for every scenario. -/
theorem le_minPenalty (ρ : MonetaryRisk E u) {ℓ : E →L[ℝ] ℝ} (hℓ : ℓ ∈ scenarios u)
    (X : E) : ((ℓ (-X) - ρ.rho X : ℝ) : EReal) ≤ minPenalty ρ ℓ := by
  have hacc : ρ.rho (X + ρ.rho X • u) ≤ 0 := by rw [ρ.cashAdd]; simp
  have hval : ℓ (-(X + ρ.rho X • u)) = ℓ (-X) - ρ.rho X := by
    simp [map_neg, map_add, map_smul, hℓ.2]; ring
  unfold minPenalty
  rw [← hval]
  exact le_iSup₂_of_le (f := fun Y (_ : Y ∈ {Y : E | ρ.rho Y ≤ 0}) => ((ℓ (-Y) : ℝ) : EReal))
    (X + ρ.rho X • u) hacc le_rfl

/-- **Dual representation of convex risk measures** (Föllmer–Schied 4.16):
    for every position `X`, `ℓ(-X) - α_min(ℓ) ≤ ρ(X)` for all scenarios `ℓ`,
    with equality for some scenario. -/
theorem convex_dual_representation (ρ : ConvexRisk E u) (hu : ∀ Y : E, Y ≤ ‖Y‖ • u)
    (X : E) :
    (∀ ℓ ∈ scenarios u, ((ℓ (-X) : ℝ) : EReal) - minPenalty ρ.toMonetaryRisk ℓ ≤ ρ.rho X) ∧
    ∃ ℓ ∈ scenarios u,
      ((ℓ (-X) : ℝ) : EReal) - minPenalty ρ.toMonetaryRisk ℓ = ρ.rho X := by
  constructor
  · intro ℓ hℓ
    have h := le_minPenalty ρ.toMonetaryRisk hℓ X
    rw [EReal.sub_le_iff_le_add (Or.inr (EReal.coe_ne_top _)) (Or.inr (EReal.coe_ne_bot _))]
    calc ((ℓ (-X) : ℝ) : EReal) = ((ℓ (-X) - ρ.rho X : ℝ) : EReal) + (ρ.rho X : EReal) := by
          rw [← EReal.coe_add, sub_add_cancel]
      _ ≤ minPenalty ρ.toMonetaryRisk ℓ + (ρ.rho X : EReal) := by gcongr
      _ = (ρ.rho X : EReal) + minPenalty ρ.toMonetaryRisk ℓ := add_comm _ _
  · obtain ⟨ℓ, hℓ, hsep⟩ := exists_scenario_separating ρ hu X
    have hle : minPenalty ρ.toMonetaryRisk ℓ ≤ ((ℓ (-X) - ρ.rho X : ℝ) : EReal) := by
      unfold minPenalty
      exact iSup₂_le fun Y hY => EReal.coe_le_coe_iff.mpr (hsep Y hY)
    have heq : minPenalty ρ.toMonetaryRisk ℓ = ((ℓ (-X) - ρ.rho X : ℝ) : EReal) :=
      le_antisymm hle (le_minPenalty ρ.toMonetaryRisk hℓ X)
    refine ⟨ℓ, hℓ, ?_⟩
    rw [heq, ← EReal.coe_sub]
    congr 1
    ring

/-- The convex dual representation as a supremum (attained). -/
theorem convex_dual_representation_iSup (ρ : ConvexRisk E u) (hu : ∀ Y : E, Y ≤ ‖Y‖ • u)
    (X : E) :
    (ρ.rho X : EReal) =
      ⨆ ℓ ∈ scenarios u, ((ℓ (-X) : ℝ) : EReal) - minPenalty ρ.toMonetaryRisk ℓ := by
  obtain ⟨hle, ℓ, hℓ, heq⟩ := convex_dual_representation ρ hu X
  exact le_antisymm (le_iSup₂_of_le ℓ hℓ heq.ge) (iSup₂_le hle)

-- ============================================================
-- §6. Dual representation: coherent case
-- ============================================================

/-- **Dual representation of coherent risk measures** (Artzner–Delbaen–
    Eber–Heath / Delbaen, L∞ form): for every position `X`,
    `ℓ(-X) ≤ ρ(X)` for every dominated scenario `ℓ ∈ 𝒬_ρ`, and equality
    holds for some `ℓ ∈ 𝒬_ρ`. I.e. `ρ(X) = max_{ℓ ∈ 𝒬_ρ} ℓ(-X)`. -/
theorem coherent_dual_representation (ρ : CoherentRisk E u) (hu : ∀ Y : E, Y ≤ ‖Y‖ • u)
    (X : E) :
    (∀ ℓ ∈ dominated ρ.toMonetaryRisk, ℓ (-X) ≤ ρ.rho X) ∧
    ∃ ℓ ∈ dominated ρ.toMonetaryRisk, ℓ (-X) = ρ.rho X := by
  refine ⟨fun ℓ hℓ => hℓ.2 X, ?_⟩
  obtain ⟨ℓ, hℓ, hsep0⟩ := exists_scenario_separating ρ.toConvexRisk hu X
  have hsep : ∀ Y, ρ.rho Y ≤ 0 → ℓ (-Y) ≤ ℓ (-X) - ρ.rho X := hsep0
  set K := ℓ (-X) - ρ.rho X with hK
  -- acceptable positions have nonpositive value (cone argument)
  have hcone : ∀ Y, ρ.rho Y ≤ 0 → ℓ (-Y) ≤ 0 := by
    intro Y hY
    by_contra hneg
    push Not at hneg
    set t : ℝ := (|K| + 1) / ℓ (-Y) with ht
    have htpos : 0 ≤ t := div_nonneg (by positivity) hneg.le
    have hacc : ρ.rho (t • Y) ≤ 0 := by
      rw [ρ.posHomog Y t htpos]; exact mul_nonpos_of_nonneg_of_nonpos htpos hY
    have h := hsep (t • Y) hacc
    rw [← smul_neg, map_smul, smul_eq_mul, ht, div_mul_cancel₀ _ hneg.ne'] at h
    have := le_abs_self K
    linarith
  have hdom : ∀ Y, ℓ (-Y) ≤ ρ.rho Y := by
    intro Y
    have hacc : ρ.rho (Y + ρ.rho Y • u) ≤ 0 := by rw [ρ.cashAdd]; simp
    have h := hcone _ hacc
    simp only [neg_add, map_add, map_neg, map_smul, smul_eq_mul, hℓ.2, mul_one] at h ⊢
    linarith
  have h0 : ρ.rho 0 ≤ 0 := le_of_eq ρ.rho_zero
  have hK0 : 0 ≤ K := by
    have := hsep 0 h0
    simpa [hK] using this
  refine ⟨ℓ, ⟨hℓ, hdom⟩, le_antisymm (hdom X) ?_⟩
  linarith

/-- The coherent dual representation as a supremum (attained). -/
theorem coherent_dual_representation_sSup (ρ : CoherentRisk E u) (hu : ∀ Y : E, Y ≤ ‖Y‖ • u)
    (X : E) :
    IsGreatest ((fun ℓ : E →L[ℝ] ℝ => ℓ (-X)) '' dominated ρ.toMonetaryRisk) (ρ.rho X) := by
  obtain ⟨hle, ℓ, hℓ, heq⟩ := coherent_dual_representation ρ hu X
  refine ⟨⟨ℓ, hℓ, heq⟩, ?_⟩
  rintro _ ⟨ℓ', hℓ', rfl⟩
  exact hle ℓ' hℓ'

-- ============================================================
-- §7. The L∞ instance on an arbitrary probability space
-- ============================================================

section Linfty

variable {Ω : Type*} {m0 : MeasurableSpace Ω} (P : Measure Ω) [IsProbabilityMeasure P]

/-- The cash unit of `L∞(P)`: the constant function `1`. -/
def unitLinfty : Lp ℝ ⊤ P := Lp.const ⊤ P (1 : ℝ)

/-- In `L∞(P)`, every position satisfies `Y ≤ ‖Y‖∞ • 1`. -/
theorem le_norm_smul_unitLinfty (Y : Lp ℝ ⊤ P) : Y ≤ ‖Y‖ • unitLinfty P := by
  rw [← Lp.coeFn_le]
  have hY : ∀ᵐ ω ∂P, ‖Y ω‖ₑ ≤ ‖Y‖ₑ := by
    have h := ae_le_eLpNormEssSup (μ := P) (f := (Y : Ω → ℝ))
    rwa [← eLpNorm_exponent_top, ← Lp.enorm_def] at h
  filter_upwards [hY, Lp.coeFn_smul ‖Y‖ (unitLinfty P), Lp.coeFn_const ⊤ P (1 : ℝ)]
    with ω h1 h2 h3
  rw [h2, Pi.smul_apply, unitLinfty, h3, Function.const_apply, smul_eq_mul, mul_one]
  have : ‖Y ω‖ ≤ ‖Y‖ := enorm_le_iff_norm_le.mp h1
  exact (le_abs_self _).trans (by rwa [Real.norm_eq_abs] at this)

/-- **SF-019, convex case on L∞(P)**: every convex risk measure on
    `L∞(Ω, m0, P)` (arbitrary probability space) has the dual representation
    `ρ(X) = max_{ℓ ∈ 𝓜} (ℓ(-X) - α_min(ℓ))`. -/
theorem linfty_convex_dual_representation (ρ : ConvexRisk (Lp ℝ ⊤ P) (unitLinfty P))
    (X : Lp ℝ ⊤ P) :
    (∀ ℓ ∈ scenarios (unitLinfty P),
        ((ℓ (-X) : ℝ) : EReal) - minPenalty ρ.toMonetaryRisk ℓ ≤ ρ.rho X) ∧
    ∃ ℓ ∈ scenarios (unitLinfty P),
      ((ℓ (-X) : ℝ) : EReal) - minPenalty ρ.toMonetaryRisk ℓ = ρ.rho X :=
  convex_dual_representation ρ (le_norm_smul_unitLinfty P) X

/-- **SF-019, coherent case on L∞(P)**: every coherent risk measure on
    `L∞(Ω, m0, P)` satisfies `ρ(X) = max_{ℓ ∈ 𝒬_ρ} ℓ(-X)`. -/
theorem linfty_coherent_dual_representation (ρ : CoherentRisk (Lp ℝ ⊤ P) (unitLinfty P))
    (X : Lp ℝ ⊤ P) :
    IsGreatest ((fun ℓ : Lp ℝ ⊤ P →L[ℝ] ℝ => ℓ (-X)) '' dominated ρ.toMonetaryRisk)
      (ρ.rho X) :=
  coherent_dual_representation_sSup ρ (le_norm_smul_unitLinfty P) X

/-- **SF-019, Lipschitz continuity on L∞(P)**: `|ρ X - ρ Y| ≤ ‖X - Y‖∞`. -/
theorem linfty_lipschitz (ρ : MonetaryRisk (Lp ℝ ⊤ P) (unitLinfty P)) :
    LipschitzWith 1 ρ.rho :=
  ρ.lipschitz (le_norm_smul_unitLinfty P)

/-- Elements of `L∞(P)` are integrable (P a probability measure). -/
theorem integrable_linfty (X : Lp ℝ ⊤ P) : Integrable X P :=
  (Lp.memLp X).integrable le_top

/-- Non-vacuity: the negative expectation `ρ(X) = -E_P[X]` is a coherent risk
    measure on `L∞(P)`. -/
def expectationRisk : CoherentRisk (Lp ℝ ⊤ P) (unitLinfty P) where
  rho X := -∫ ω, X ω ∂P
  mono X Y hXY := by
    have h : (X : Ω → ℝ) ≤ᵐ[P] Y := (Lp.coeFn_le X Y).mpr hXY
    have := integral_mono_ae (integrable_linfty P X) (integrable_linfty P Y) h
    linarith
  cashAdd X m := by
    have h1 : ∫ ω, (X + m • unitLinfty P) ω ∂P = ∫ ω, (X ω + m) ∂P := by
      apply integral_congr_ae
      filter_upwards [Lp.coeFn_add X (m • unitLinfty P), Lp.coeFn_smul m (unitLinfty P),
        Lp.coeFn_const ⊤ P (1 : ℝ)] with ω h1 h2 h3
      rw [h1, Pi.add_apply, h2, Pi.smul_apply, unitLinfty, h3]; simp
    rw [h1, integral_add (integrable_linfty P X) (integrable_const m)]
    simp; ring
  posHomog X c _ := by
    have h1 : ∫ ω, (c • X) ω ∂P = ∫ ω, c * X ω ∂P := by
      apply integral_congr_ae
      filter_upwards [Lp.coeFn_smul c X] with ω h1
      rw [h1]; rfl
    rw [h1, integral_const_mul]; ring
  subadd X Y := by
    have h1 : ∫ ω, (X + Y) ω ∂P = ∫ ω, (X ω + Y ω) ∂P := by
      apply integral_congr_ae
      filter_upwards [Lp.coeFn_add X Y] with ω h1
      rw [h1]; rfl
    rw [h1, integral_add (integrable_linfty P X) (integrable_linfty P Y)]
    linarith

end Linfty

end SovereignFinance.RiskMeasuresDual

-- ============================================================
-- Kernel-dependency audit (expected: [propext, Classical.choice, Quot.sound])
-- ============================================================

#print axioms SovereignFinance.RiskMeasuresDual.CoherentRisk.toConvexRisk
#print axioms SovereignFinance.RiskMeasuresDual.CoherentRisk.rho_zero
#print axioms SovereignFinance.RiskMeasuresDual.MonetaryRisk.rho_cash
#print axioms SovereignFinance.RiskMeasuresDual.MonetaryRisk.lipschitz
#print axioms SovereignFinance.RiskMeasuresDual.scenarios
#print axioms SovereignFinance.RiskMeasuresDual.minPenalty
#print axioms SovereignFinance.RiskMeasuresDual.dominated
#print axioms SovereignFinance.RiskMeasuresDual.exists_scenario_separating
#print axioms SovereignFinance.RiskMeasuresDual.le_minPenalty
#print axioms SovereignFinance.RiskMeasuresDual.convex_dual_representation
#print axioms SovereignFinance.RiskMeasuresDual.convex_dual_representation_iSup
#print axioms SovereignFinance.RiskMeasuresDual.coherent_dual_representation
#print axioms SovereignFinance.RiskMeasuresDual.coherent_dual_representation_sSup
#print axioms SovereignFinance.RiskMeasuresDual.unitLinfty
#print axioms SovereignFinance.RiskMeasuresDual.le_norm_smul_unitLinfty
#print axioms SovereignFinance.RiskMeasuresDual.linfty_convex_dual_representation
#print axioms SovereignFinance.RiskMeasuresDual.linfty_coherent_dual_representation
#print axioms SovereignFinance.RiskMeasuresDual.linfty_lipschitz
#print axioms SovereignFinance.RiskMeasuresDual.integrable_linfty
#print axioms SovereignFinance.RiskMeasuresDual.expectationRisk
