-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- Gate 3B — Diagonal heat semigroup, trace class, and the zeta trace identity.
--
-- Closes G3-BRIDGE-002, G3-BRIDGE-003 and G3-BRIDGE-004 for the diagonal
-- Hamiltonian H e_n = log(n+1) e_n of Gate3BDiagonal.lean (zero-based indexing).
--
--   G3-BRIDGE-002: D_s = exp(-sH) in the DIAGONAL functional-calculus sense:
--     D_s is the bounded diagonal operator with entries exp(-s log(n+1)) = (n+1)^(-s);
--     for s > 0 it maps all of l^2 into the maximal domain of H, H D_s acts as
--     diag(log(n+1) (n+1)^(-s)) with ‖H D_s‖ ≤ 1/s, D_s commutes with H on dom H,
--     D_s is self-adjoint and positive, D_0 = 1 and D_s D_t = D_(s+t).
--   G3-BRIDGE-003: D_s is trace class for s > 1.  Mathlib (pin v4.34.0-rc1) has NO
--     trace-class / Schatten-1 notion for Hilbert-space operators, so trace class is
--     stated here in the textbook form (Reed–Simon VI.6): ∑ <|T| e_n, e_n> < ∞ in the
--     canonical basis, with |T| = CFC.abs T the genuine C*-algebra absolute value.
--     For D_s we prove |D_s| = D_s (positivity), the summability, the same
--     summability in EVERY Hilbert basis, and the Hilbert–Schmidt factorisation
--     D_s = (D_(s/2))† D_(s/2) with ∑ ‖D_(s/2) e_n‖² < ∞.
--   G3-BRIDGE-004: Tr(D_s) = ∑ (n+1)^(-s) = riemannZeta s for s > 1, and the
--     diagonal sum ∑ <D_s b_i, b_i> converges to riemannZeta s for EVERY Hilbert
--     basis b of l^2 (so the trace does not depend on the basis).
--
-- NOT claimed here: the Borel functional calculus of the unbounded self-adjoint
-- operator H (Mathlib has none); the link to H is the explicit diagonal one above,
-- through the maximal domain `HDomain` / `hamLinear` of Gate3BDiagonal.lean.
-- Self-adjointness of unbounded H (G3-BRIDGE-001) lives in Gate3BSelfAdjoint.lean.
-- Closed without placeholders, admitted goals, or new axioms.

import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Abs
import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Instances
import ReimannOperatorChecked.PrimeGas.Gate3BDiagonal

open scoped BigOperators ENNReal InnerProductSpace
open Real Filter Topology

namespace ReimannOperatorChecked
namespace PrimeGas
namespace Gate3B

/-! ## Kernel facts: K(s,n) = exp(-s E(n)) -/

/-- K(s,n) ≤ 1 for s ≥ 0 (extends `diagKernel_le_one` to s = 0). -/
theorem diagKernel_le_one_of_nonneg {s : ℝ} (hs : 0 ≤ s) (n : ℕ) :
    diagKernel s n ≤ 1 := by
  unfold diagKernel
  apply Real.rpow_le_one_of_one_le_of_nonpos
  · have h : (1 : ℕ) ≤ n + 1 := Nat.le_add_left 1 n
    exact_mod_cast h
  · linarith

/-- FUNCTIONAL_CALCULUS_SYMBOL: K(s,n) = exp(-s · E(n)) = exp(-s log(n+1)). -/
theorem diagKernel_eq_exp (s : ℝ) (n : ℕ) :
    diagKernel s n = Real.exp (-s * diagEnergy n) := by
  unfold diagKernel diagEnergy
  rw [Real.rpow_def_of_pos (by positivity), mul_comm]

/-- K(s,n) K(t,n) = K(s+t,n). -/
theorem diagKernel_add (s t : ℝ) (n : ℕ) :
    diagKernel s n * diagKernel t n = diagKernel (s + t) n := by
  unfold diagKernel
  rw [neg_add, Real.rpow_add (by positivity)]

/-- K(0,n) = 1. -/
theorem diagKernel_zero (n : ℕ) : diagKernel 0 n = 1 := by
  simp [diagKernel]

/-- E(n) K(s,n) = log(n+1) (n+1)^(-s) ≤ 1/s for s > 0. -/
theorem energy_mul_kernel_le {s : ℝ} (hs : 0 < s) (n : ℕ) :
    diagEnergy n * diagKernel s n ≤ 1 / s := by
  unfold diagEnergy diagKernel
  have hx : (0:ℝ) < ((n + 1 : ℕ) : ℝ) := by positivity
  have hlog := Real.log_le_rpow_div hx.le hs
  have hK : 0 < ((n + 1 : ℕ) : ℝ) ^ (-s) := Real.rpow_pos_of_pos hx _
  calc Real.log ((n + 1 : ℕ) : ℝ) * ((n + 1 : ℕ) : ℝ) ^ (-s)
      ≤ (((n + 1 : ℕ) : ℝ) ^ s / s) * ((n + 1 : ℕ) : ℝ) ^ (-s) :=
        mul_le_mul_of_nonneg_right hlog hK.le
    _ = 1 / s := by
        rw [div_mul_eq_mul_div, ← Real.rpow_add hx, add_neg_cancel, Real.rpow_zero]

/-! ## G3-BRIDGE-002: the heat operator D_s = exp(-sH), s ≥ 0 -/

/-- Pointwise bound ‖K(s,n) ψ n‖² ≤ ‖ψ n‖² for s ≥ 0. -/
theorem heatKernel_norm_sq_le {s : ℝ} (hs : 0 ≤ s) (ψ : L2Nat) (n : ℕ) :
    ‖(diagKernel s n : ℂ) * ψ n‖ ^ (2 : ℝ) ≤ ‖ψ n‖ ^ (2 : ℝ) := by
  have hK0 : (0:ℝ) ≤ diagKernel s n := (diagKernel_pos s n).le
  have hK1 : diagKernel s n ≤ 1 := diagKernel_le_one_of_nonneg hs n
  have hnorm : ‖(diagKernel s n : ℂ) * ψ n‖ = diagKernel s n * ‖ψ n‖ := by
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hK0]
  rw [hnorm, mul_rpow hK0 (norm_nonneg _)]
  have hK2 : (diagKernel s n) ^ (2 : ℝ) ≤ 1 := by
    have hle : (diagKernel s n) ^ (2 : ℝ) ≤ (1 : ℝ) ^ (2 : ℝ) :=
      Real.rpow_le_rpow hK0 hK1 (by norm_num)
    simpa using hle
  calc (diagKernel s n) ^ (2 : ℝ) * ‖ψ n‖ ^ (2 : ℝ)
      ≤ 1 * ‖ψ n‖ ^ (2 : ℝ) := mul_le_mul_of_nonneg_right hK2 (by positivity)
    _ = ‖ψ n‖ ^ (2 : ℝ) := one_mul _

/-- D_s as a linear map: (D_s ψ)(n) = (n+1)^(-s) ψ(n). -/
noncomputable def heatOpLinear (s : ℝ) (hs : 0 ≤ s) : L2Nat →ₗ[ℂ] L2Nat where
  toFun ψ := ⟨fun n => (diagKernel s n : ℂ) * ψ n, by
    apply memℓp_gen
    show Summable fun i => ‖(diagKernel s i : ℂ) * ψ i‖ ^ (2 : ℝ)
    exact Summable.of_nonneg_of_le (fun n => by positivity)
      (fun n => heatKernel_norm_sq_le hs ψ n) (L2Nat_summable_norm_sq ψ)⟩
  map_add' ψ φ := by
    apply Subtype.ext; funext n
    show (diagKernel s n : ℂ) * (ψ n + φ n)
      = (diagKernel s n : ℂ) * ψ n + (diagKernel s n : ℂ) * φ n
    rw [mul_add]
  map_smul' c ψ := by
    apply Subtype.ext; funext n
    show (diagKernel s n : ℂ) * (c * ψ n) = c * ((diagKernel s n : ℂ) * ψ n)
    rw [mul_left_comm]

/-- ‖D_s ψ‖ ≤ ‖ψ‖ for s ≥ 0. -/
theorem heatOpLinear_norm_le {s : ℝ} (hs : 0 ≤ s) (ψ : L2Nat) :
    ‖heatOpLinear s hs ψ‖ ≤ ‖ψ‖ := by
  have h2 : (0:ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  have hD := L2Nat_summable_norm_sq (heatOpLinear s hs ψ)
  have hψ := L2Nat_summable_norm_sq ψ
  rw [← Real.rpow_le_rpow_iff (norm_nonneg _) (norm_nonneg _) h2,
    lp.norm_rpow_eq_tsum h2, lp.norm_rpow_eq_tsum h2]
  exact hD.tsum_le_tsum (fun n => heatKernel_norm_sq_le hs ψ n) hψ

/-- HEAT_OPERATOR: D_s = exp(-sH), the bounded diagonal operator with entries
    exp(-s log(n+1)) = (n+1)^(-s) (s ≥ 0), as a continuous linear map on l^2. -/
noncomputable def heatOp (s : ℝ) (hs : 0 ≤ s) : L2Nat →L[ℂ] L2Nat :=
  LinearMap.mkContinuous (heatOpLinear s hs) 1
    (fun ψ => by simpa using heatOpLinear_norm_le hs ψ)

/-- Pointwise action: (D_s ψ)(n) = (n+1)^(-s) ψ(n). -/
@[simp] theorem heatOp_apply (s : ℝ) (hs : 0 ≤ s) (ψ : L2Nat) (n : ℕ) :
    (heatOp s hs ψ) n = (diagKernel s n : ℂ) * ψ n := rfl

/-- FUNCTIONAL_CALCULUS (diagonal form): (D_s ψ)(n) = exp(-s E(n)) ψ(n). -/
theorem heatOp_apply_exp (s : ℝ) (hs : 0 ≤ s) (ψ : L2Nat) (n : ℕ) :
    (heatOp s hs ψ) n = (Real.exp (-s * diagEnergy n) : ℂ) * ψ n := by
  rw [heatOp_apply, diagKernel_eq_exp]

/-- For s > 1, D_s is the operator `diagOp` already built in Gate3BDiagonal. -/
theorem heatOp_eq_diagOp {s : ℝ} (hs : 1 < s) :
    heatOp s (by linarith) = diagOp s hs := by
  ext ψ n
  rfl

/-- SEMIGROUP: D_s D_t = D_(s+t). -/
theorem heatOp_mul {s t : ℝ} (hs : 0 ≤ s) (ht : 0 ≤ t) :
    heatOp s hs * heatOp t ht = heatOp (s + t) (add_nonneg hs ht) := by
  ext ψ n
  rw [mul_apply_eq_comp, heatOp_apply, heatOp_apply, heatOp_apply,
    ← mul_assoc, ← Complex.ofReal_mul, diagKernel_add]

/-- SEMIGROUP_IDENTITY: D_0 = 1. -/
theorem heatOp_zero : heatOp 0 le_rfl = 1 := by
  ext ψ n
  rw [heatOp_apply, diagKernel_zero, Complex.ofReal_one, one_mul]
  rfl

/-- D_s is symmetric. -/
theorem heatOp_isSymmetric {s : ℝ} (hs : 0 ≤ s) :
    (heatOp s hs : L2Nat →ₗ[ℂ] L2Nat).IsSymmetric := by
  intro ψ φ
  show ⟪heatOp s hs ψ, φ⟫_ℂ = ⟪ψ, heatOp s hs φ⟫_ℂ
  rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
  apply tsum_congr
  intro n
  rw [heatOp_apply, heatOp_apply, ← smul_eq_mul, ← smul_eq_mul, inner_smul_left,
    inner_smul_right, Complex.conj_ofReal]

/-- SELF_ADJOINT: D_s = D_s† (bounded-operator adjoint). -/
theorem heatOp_isSelfAdjoint {s : ℝ} (hs : 0 ≤ s) : IsSelfAdjoint (heatOp s hs) :=
  (heatOp_isSymmetric hs).isSelfAdjoint

/-- POSITIVE: D_s is a positive operator (Mathlib `IsPositive`). -/
theorem heatOp_isPositive {s : ℝ} (hs : 0 ≤ s) : (heatOp s hs).IsPositive := by
  have hh : 0 ≤ s / 2 := by linarith
  refine ⟨heatOp_isSymmetric hs, fun ψ => ?_⟩
  have hsplit : heatOp s hs = heatOp (s / 2) hh * heatOp (s / 2) hh := by
    rw [heatOp_mul]; congr 1; ring
  show 0 ≤ RCLike.re ⟪heatOp s hs ψ, ψ⟫_ℂ
  have hsym := heatOp_isSymmetric hh (heatOp (s / 2) hh ψ) ψ
  simp only [ContinuousLinearMap.coe_coe] at hsym
  rw [hsplit, mul_apply_eq_comp, hsym, inner_self_eq_norm_sq]
  positivity

/-- 0 ≤ D_s in the Loewner (star) order. -/
theorem heatOp_nonneg {s : ℝ} (hs : 0 ≤ s) : 0 ≤ heatOp s hs :=
  (ContinuousLinearMap.nonneg_iff_isPositive _).mpr (heatOp_isPositive hs)

/-- DOMAIN_MAPPING: for s > 0, D_s maps all of l^2 into the maximal domain of H. -/
theorem heatOp_mem_HDomain {s : ℝ} (hs : 0 < s) (ψ : L2Nat) :
    heatOp s hs.le ψ ∈ HDomain := by
  show Summable fun n => (diagEnergy n) ^ 2 * ‖(heatOp s hs.le ψ) n‖ ^ 2
  have hψ : Summable fun n => ‖ψ n‖ ^ 2 := by
    simpa [Real.rpow_two] using L2Nat_summable_norm_sq ψ
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_)
    (hψ.mul_left ((1 / s) ^ 2))
  rw [heatOp_apply, norm_mul, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (diagKernel_pos s n).le]
  have hEK := energy_mul_kernel_le hs n
  have h0 : 0 ≤ diagEnergy n * diagKernel s n :=
    mul_nonneg (diagEnergy_nonneg n) (diagKernel_pos s n).le
  have hsq : (diagEnergy n * diagKernel s n) ^ 2 ≤ (1 / s) ^ 2 :=
    pow_le_pow_left₀ h0 hEK 2
  calc diagEnergy n ^ 2 * (diagKernel s n * ‖ψ n‖) ^ 2
      = (diagEnergy n * diagKernel s n) ^ 2 * ‖ψ n‖ ^ 2 := by ring
    _ ≤ (1 / s) ^ 2 * ‖ψ n‖ ^ 2 := mul_le_mul_of_nonneg_right hsq (by positivity)

/-- H D_s = diag(log(n+1) (n+1)^(-s)) on all of l^2 (s > 0). -/
theorem ham_heatOp_apply {s : ℝ} (hs : 0 < s) (ψ : L2Nat) (n : ℕ) :
    (hamLinear ⟨heatOp s hs.le ψ, heatOp_mem_HDomain hs ψ⟩) n
      = ((diagEnergy n * diagKernel s n : ℝ) : ℂ) * ψ n := by
  show (diagEnergy n : ℂ) * ((diagKernel s n : ℂ) * ψ n) = _
  rw [Complex.ofReal_mul, mul_assoc]

/-- H D_s is bounded: ‖H D_s ψ‖ ≤ (1/s) ‖ψ‖ (s > 0). -/
theorem ham_heatOp_norm_le {s : ℝ} (hs : 0 < s) (ψ : L2Nat) :
    ‖hamLinear ⟨heatOp s hs.le ψ, heatOp_mem_HDomain hs ψ⟩‖ ≤ (1 / s) * ‖ψ‖ := by
  have h2 : (0:ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  have hc : (0:ℝ) ≤ 1 / s := by positivity
  rw [← Real.rpow_le_rpow_iff (norm_nonneg _) (mul_nonneg hc (norm_nonneg _)) h2,
    mul_rpow hc (norm_nonneg _), lp.norm_rpow_eq_tsum h2, lp.norm_rpow_eq_tsum h2,
    ← tsum_mul_left]
  have hpt : ∀ n, ‖(hamLinear ⟨heatOp s hs.le ψ, heatOp_mem_HDomain hs ψ⟩) n‖ ^ (2:ℝ≥0∞).toReal
      ≤ (1 / s) ^ (2:ℝ≥0∞).toReal * ‖ψ n‖ ^ (2:ℝ≥0∞).toReal := by
    intro n
    rw [ham_heatOp_apply hs, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (mul_nonneg (diagEnergy_nonneg n) (diagKernel_pos s n).le),
      mul_rpow (mul_nonneg (diagEnergy_nonneg n) (diagKernel_pos s n).le) (norm_nonneg _)]
    exact mul_le_mul_of_nonneg_right
      (Real.rpow_le_rpow (mul_nonneg (diagEnergy_nonneg n) (diagKernel_pos s n).le)
        (energy_mul_kernel_le hs n) (by norm_num)) (by positivity)
  have hR : Summable fun n => (1 / s) ^ (2:ℝ≥0∞).toReal * ‖ψ n‖ ^ (2:ℝ≥0∞).toReal :=
    (L2Nat_summable_norm_sq ψ).mul_left _
  exact (Summable.of_nonneg_of_le (fun n => Real.rpow_nonneg (norm_nonneg _) _) hpt hR).tsum_le_tsum
    hpt hR

/-- D_s preserves the maximal domain of H (s ≥ 0). -/
theorem heatOp_HDomain_mem {s : ℝ} (hs : 0 ≤ s) (ψ : HDomain) :
    heatOp s hs ψ.1 ∈ HDomain := by
  show Summable fun n => (diagEnergy n) ^ 2 * ‖(heatOp s hs ψ.1) n‖ ^ 2
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_) ψ.2
  rw [heatOp_apply, norm_mul, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (diagKernel_pos s n).le]
  have hK1 := diagKernel_le_one_of_nonneg hs n
  have hK0 := (diagKernel_pos s n).le
  have : (diagKernel s n * ‖ψ.1 n‖) ^ 2 ≤ ‖ψ.1 n‖ ^ 2 := by
    rw [mul_pow]
    have : diagKernel s n ^ 2 ≤ 1 := pow_le_one₀ hK0 hK1
    nlinarith [sq_nonneg ‖ψ.1 n‖]
  exact mul_le_mul_of_nonneg_left this (by positivity)

/-- COMMUTATION: H D_s ψ = D_s H ψ for ψ ∈ dom H. -/
theorem ham_heatOp_commute {s : ℝ} (hs : 0 ≤ s) (ψ : HDomain) :
    hamLinear ⟨heatOp s hs ψ.1, heatOp_HDomain_mem hs ψ⟩ = heatOp s hs (hamLinear ψ) := by
  ext n
  show (diagEnergy n : ℂ) * ((diagKernel s n : ℂ) * ψ.1 n)
    = (diagKernel s n : ℂ) * ((diagEnergy n : ℂ) * ψ.1 n)
  ring

/-! ## Canonical basis -/

/-- The canonical Hilbert basis e_n = δ_n of l^2(ℕ). -/
noncomputable def stdBasis : HilbertBasis ℕ ℂ L2Nat :=
  HilbertBasis.ofRepr (LinearIsometryEquiv.refl ℂ L2Nat)

theorem stdBasis_apply (n : ℕ) : stdBasis n = lp.single 2 n (1 : ℂ) := by
  rw [← stdBasis.repr_symm_single]
  rfl

/-- EIGENVECTORS: D_s e_n = (n+1)^(-s) e_n. -/
theorem heatOp_stdBasis {s : ℝ} (hs : 0 ≤ s) (n : ℕ) :
    heatOp s hs (stdBasis n) = (diagKernel s n : ℂ) • stdBasis n := by
  ext m
  rw [heatOp_apply, stdBasis_apply, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
  by_cases h : m = n
  · subst h; rw [lp.single_apply_self, mul_one]
  · rw [lp.single_apply_ne 2 n _ h, mul_zero, mul_zero]

/-- <D_s e_n, e_n> = (n+1)^(-s). -/
theorem inner_heatOp_stdBasis {s : ℝ} (hs : 0 ≤ s) (n : ℕ) :
    ⟪heatOp s hs (stdBasis n), stdBasis n⟫_ℂ = (diagKernel s n : ℂ) := by
  rw [heatOp_stdBasis, inner_smul_left, Complex.conj_ofReal,
    inner_self_eq_norm_sq_to_K, stdBasis.orthonormal.1 n]
  simp

/-! ## G3-BRIDGE-003: trace class -/

-- Mathlib's instance search does not find the real CFC on `L2Nat →L[ℂ] L2Nat`
-- (it is found for an abstract Hilbert space); supply Mathlib's own instance term
-- locally.  This is Mathlib's definition, not a new assumption.
noncomputable local instance : NonUnitalContinuousFunctionalCalculus ℝ (L2Nat →L[ℂ] L2Nat)
    IsSelfAdjoint :=
  IsSelfAdjoint.instNonUnitalContinuousFunctionalCalculus

/-- |D_s| = D_s, with |·| = `CFC.abs` (√(T† T) via the continuous functional calculus). -/
theorem cfcAbs_heatOp {s : ℝ} (hs : 0 ≤ s) : CFC.abs (heatOp s hs) = heatOp s hs :=
  CFC.abs_of_nonneg _ (heatOp_nonneg hs)

/-- TRACE_CLASS (canonical-basis formulation — NOT a Mathlib notion).
    Mathlib at this pin has no trace-class / Schatten-1 class, so we use the textbook
    definition (Reed–Simon, Thm VI.18 / Def. VI.6): T is trace class iff
    ∑_n <|T| e_n, e_n> < ∞ in an orthonormal basis, here the canonical basis e_n = δ_n,
    with |T| = `CFC.abs T`.  The terms are ≥ 0 (`cfcAbs_inner_stdBasis_nonneg`), so
    summability is exactly finiteness of the sum.  Basis independence is NOT proved for
    general T; for D_s it is proved below (`heatOp_traceClass_basis`). -/
def IsTraceClassStd (T : L2Nat →L[ℂ] L2Nat) : Prop :=
  Summable fun n : ℕ => RCLike.re ⟪CFC.abs T (stdBasis n), stdBasis n⟫_ℂ

/-- The terms <|T| e_n, e_n> are nonnegative. -/
theorem cfcAbs_inner_stdBasis_nonneg (T : L2Nat →L[ℂ] L2Nat) (n : ℕ) :
    0 ≤ RCLike.re ⟪CFC.abs T (stdBasis n), stdBasis n⟫_ℂ :=
  ((ContinuousLinearMap.nonneg_iff_isPositive _).mp (CFC.abs_nonneg T)).re_inner_nonneg_left _

/-- G3-BRIDGE-003: D_s is trace class for s > 1 (canonical-basis formulation). -/
theorem heatOp_isTraceClassStd {s : ℝ} (hs : 1 < s) :
    IsTraceClassStd (heatOp s (by linarith)) := by
  unfold IsTraceClassStd
  rw [cfcAbs_heatOp]
  refine (diagKernel_summable hs).congr (fun n => ?_)
  rw [inner_heatOp_stdBasis]
  rfl

/-- Hilbert–Schmidt factorisation: D_s = (D_(s/2))† D_(s/2). -/
theorem heatOp_eq_adjoint_mul_half {s : ℝ} (hs : 0 ≤ s) :
    heatOp s hs = ContinuousLinearMap.adjoint (heatOp (s / 2) (by linarith))
      * heatOp (s / 2) (by linarith) := by
  rw [(heatOp_isSelfAdjoint (by linarith : 0 ≤ s / 2)).adjoint_eq, heatOp_mul]
  congr 1; ring

/-- D_(s/2) is Hilbert–Schmidt for s > 1: ∑ ‖D_(s/2) e_n‖² < ∞. -/
theorem heatOp_half_hilbertSchmidt {s : ℝ} (hs : 1 < s) :
    Summable fun n : ℕ => ‖heatOp (s / 2) (by linarith) (stdBasis n)‖ ^ 2 := by
  have hh : (0:ℝ) ≤ s / 2 := by linarith
  have key : ∀ n, ‖heatOp (s / 2) hh (stdBasis n)‖ ^ 2 = diagKernel s n := by
    intro n
    rw [heatOp_stdBasis, norm_smul, stdBasis.orthonormal.1 n, mul_one, Complex.norm_real,
      Real.norm_eq_abs, abs_of_nonneg (diagKernel_pos _ n).le, sq, diagKernel_add]
    ring_nf
  simp_rw [key]
  exact diagKernel_summable hs

/-! ## G3-BRIDGE-004: Tr(D_s) = ζ(s) -/

/-- TRACE (canonical basis): Tr T = ∑_n <T e_n, e_n>. -/
noncomputable def traceStd (T : L2Nat →L[ℂ] L2Nat) : ℂ :=
  ∑' n : ℕ, ⟪T (stdBasis n), stdBasis n⟫_ℂ

/-- The diagonal series of D_s converges (unconditionally) to ζ(s), s > 1. -/
theorem hasSum_trace_heatOp {s : ℝ} (hs : 1 < s) :
    HasSum (fun n : ℕ => ⟪heatOp s (by linarith) (stdBasis n), stdBasis n⟫_ℂ)
      (riemannZeta (s : ℂ)) := by
  simp_rw [inner_heatOp_stdBasis]
  rw [← diagKernel_tsum_eq_zeta hs]
  exact (Complex.summable_ofReal.mpr (diagKernel_summable hs)).hasSum

/-- Tr(D_s) = ∑ (n+1)^(-s). -/
theorem traceStd_heatOp_eq_tsum {s : ℝ} (hs : 1 < s) :
    traceStd (heatOp s (by linarith)) = ∑' n : ℕ, (((((n + 1 : ℕ) : ℝ) ^ (-s) : ℝ)) : ℂ) := by
  unfold traceStd
  simp_rw [inner_heatOp_stdBasis]
  rfl

/-- G3-BRIDGE-004: Tr(exp(-sH)) = ζ(s) for s > 1. -/
theorem traceStd_heatOp_eq_zeta {s : ℝ} (hs : 1 < s) :
    traceStd (heatOp s (by linarith)) = riemannZeta (s : ℂ) :=
  (hasSum_trace_heatOp hs).tsum_eq

/-- Same identity for the Gate3BDiagonal operator `diagOp`. -/
theorem traceStd_diagOp_eq_zeta {s : ℝ} (hs : 1 < s) :
    traceStd (diagOp s hs) = riemannZeta (s : ℂ) := by
  rw [← heatOp_eq_diagOp hs]
  exact traceStd_heatOp_eq_zeta hs

/-! ## Basis independence -/

/-- re <D_s x, x> = ∑ (n+1)^(-s) ‖x n‖². -/
theorem inner_heatOp_self_eq {s : ℝ} (hs : 0 ≤ s) (x : L2Nat) :
    HasSum (fun n : ℕ => diagKernel s n * ‖x n‖ ^ 2)
      (RCLike.re ⟪heatOp s hs x, x⟫_ℂ) := by
  have h := (lp.hasSum_inner (heatOp s hs x) x).mapL Complex.reCLM
  convert h using 1
  funext n
  rw [Complex.reCLM_apply, heatOp_apply, RCLike.inner_apply, map_mul, Complex.conj_ofReal,
    mul_left_comm, Complex.re_ofReal_mul, Complex.mul_conj']
  norm_cast
  rfl

/-- <D_s x, x> is real. -/
theorem inner_heatOp_self_real {s : ℝ} (hs : 0 ≤ s) (x : L2Nat) :
    ⟪heatOp s hs x, x⟫_ℂ = ((RCLike.re ⟪heatOp s hs x, x⟫_ℂ : ℝ) : ℂ) := by
  have h := (heatOp_isPositive hs).inner_nonneg_left x
  obtain ⟨-, him⟩ := Complex.nonneg_iff.mp h
  apply Complex.ext
  · simp
  · simp [← him]

/-- Parseval in coordinates: ∑_i |(b_i)(n)|² = 1 for any Hilbert basis b. -/
theorem hasSum_norm_sq_coord {ι : Type*} (b : HilbertBasis ι ℂ L2Nat) (n : ℕ) :
    HasSum (fun i => ‖(b i : L2Nat) n‖ ^ 2) 1 := by
  have h := (b.hasSum_inner_mul_inner (stdBasis n) (stdBasis n)).mapL Complex.reCLM
  convert h using 1
  · funext i
    rw [Complex.reCLM_apply, stdBasis_apply, ← inner_conj_symm, lp.inner_single_right,
      RCLike.inner_apply, Complex.conj_mul', one_mul, Complex.norm_conj]
    norm_cast
  · rw [Complex.reCLM_apply, inner_self_eq_norm_sq_to_K, stdBasis.orthonormal.1 n]
    simp

/-- For every Hilbert basis b: ∑_i re <D_s b_i, b_i> = ∑_n (n+1)^(-s) (Tonelli swap). -/
theorem hasSum_re_trace_heatOp_basis {s : ℝ} (hs : 1 < s) {ι : Type*}
    (b : HilbertBasis ι ℂ L2Nat) :
    HasSum (fun i => RCLike.re ⟪heatOp s (by linarith) (b i), b i⟫_ℂ)
      (∑' n : ℕ, diagKernel s n) := by
  have hs0 : (0:ℝ) ≤ s := by linarith
  set g : ℕ × ι → ℝ := fun p => diagKernel s p.1 * ‖(b p.2 : L2Nat) p.1‖ ^ 2 with hg
  have hg0 : 0 ≤ g := fun p => mul_nonneg (diagKernel_pos s p.1).le (by positivity)
  have hrow : ∀ n, HasSum (fun i => g (n, i)) (diagKernel s n) := by
    intro n
    simpa using (hasSum_norm_sq_coord b n).mul_left (diagKernel s n)
  have hgs : Summable g := by
    rw [summable_prod_of_nonneg hg0]
    refine ⟨fun n => (hrow n).summable, ?_⟩
    simp_rw [(hrow _).tsum_eq]
    exact diagKernel_summable hs
  have hcol : ∀ i, HasSum (fun n => g.comp Prod.swap (i, n))
      (RCLike.re ⟪heatOp s hs0 (b i), b i⟫_ℂ) := fun i => inner_heatOp_self_eq hs0 (b i)
  have h1 : HasSum (fun n => diagKernel s n) (∑' p, g p) := hgs.hasSum.prod_fiberwise hrow
  have h2 := hgs.prod_symm.hasSum.prod_fiberwise hcol
  have hswap : ∑' p : ι × ℕ, g p.swap = ∑' p, g p :=
    (Equiv.prodComm ι ℕ).tsum_eq g
  rw [hswap, ← h1.tsum_eq] at h2
  exact h2

/-- BASIS_INDEPENDENT TRACE: for EVERY Hilbert basis b of l^2,
    ∑_i <D_s b_i, b_i> = ζ(s) (s > 1). -/
theorem hasSum_trace_heatOp_basis {s : ℝ} (hs : 1 < s) {ι : Type*}
    (b : HilbertBasis ι ℂ L2Nat) :
    HasSum (fun i => ⟪heatOp s (by linarith) (b i), b i⟫_ℂ) (riemannZeta (s : ℂ)) := by
  rw [← diagKernel_tsum_eq_zeta hs, ← Complex.ofReal_tsum]
  have h := (hasSum_re_trace_heatOp_basis hs b).mapL Complex.ofRealCLM
  convert h using 1
  funext i
  exact inner_heatOp_self_real _ _
  rfl

/-- The trace-class condition for D_s holds in EVERY Hilbert basis. -/
theorem heatOp_traceClass_basis {s : ℝ} (hs : 1 < s) {ι : Type*}
    (b : HilbertBasis ι ℂ L2Nat) :
    Summable fun i => RCLike.re ⟪CFC.abs (heatOp s (by linarith)) (b i), b i⟫_ℂ := by
  rw [cfcAbs_heatOp]
  exact (hasSum_re_trace_heatOp_basis hs b).summable

/-- GATE 3B TRACE IDENTITY (summary, s > 1): exp(-sH) is self-adjoint, positive,
    trace class (canonical-basis formulation) and Tr(exp(-sH)) = ζ(s). -/
theorem gate3B_trace_identity {s : ℝ} (hs : 1 < s) :
    IsSelfAdjoint (heatOp s (by linarith)) ∧ (heatOp s (by linarith)).IsPositive ∧
      IsTraceClassStd (heatOp s (by linarith)) ∧
      traceStd (heatOp s (by linarith)) = riemannZeta (s : ℂ) :=
  ⟨heatOp_isSelfAdjoint _, heatOp_isPositive _, heatOp_isTraceClassStd hs,
    traceStd_heatOp_eq_zeta hs⟩

end Gate3B
end PrimeGas
end ReimannOperatorChecked

/-! ## Axiom audit (G3-BRIDGE-002..004) -/
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_eq_exp
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_add
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.energy_mul_kernel_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_apply_exp
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_eq_diagOp
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_mul
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_zero
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_isSelfAdjoint
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_isPositive
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_nonneg
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_mem_HDomain
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_heatOp_apply
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_heatOp_norm_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_HDomain_mem
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_heatOp_commute
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_stdBasis
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.inner_heatOp_stdBasis
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.cfcAbs_heatOp
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_isTraceClassStd
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_eq_adjoint_mul_half
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_half_hilbertSchmidt
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.hasSum_trace_heatOp
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.traceStd_heatOp_eq_tsum
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.traceStd_heatOp_eq_zeta
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.traceStd_diagOp_eq_zeta
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.hasSum_trace_heatOp_basis
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.heatOp_traceClass_basis
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.gate3B_trace_identity
