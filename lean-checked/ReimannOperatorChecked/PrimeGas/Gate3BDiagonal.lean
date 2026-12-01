-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- Gate 3B — Specialized Diagonal Hamiltonian Formalization.
--
-- Reduces Gate 3 to its independently provable mathematical components
-- without weakening the original theorem or introducing unsupported axioms.
-- Zero-based natural indexing with n+1 (E(n) = log(n+1), K(s,n) = (n+1)^(-s)).
--
-- Proved here (kernel-checked, standard axioms only):
--   Section 2: diagonal sequence properties (energy, kernel, summability, zeta identity)
--   Section 5: finite trace convergence + rigorous tail bound
-- Remaining bridges are registered explicitly at the end and NOT assumed:
--   G3-BRIDGE-001: maximal-domain H is self-adjoint  [CLOSED in Gate3BSelfAdjoint.lean]
--   G3-BRIDGE-002: D_s = exp(-sH)
--   G3-BRIDGE-003: D_s belongs to the trace class
--   G3-BRIDGE-004: operator trace of D_s equals the sum of its diagonal entries
-- The original Gate 3 remains open until all four bridges are verified
-- (G3-BRIDGE-001 closed 2026-11-30: Gate3BSelfAdjoint.lean, ham_isSelfAdjoint).
-- See lean-checked/GATE3-INFRASTRUCTURE-GAP.md.

import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.Normed.Lp.lpSpace
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.PSeries
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Topology.Algebra.InfiniteSum.Basic
import ReimannOperatorChecked.PrimeGas.TruncationBoundsGeneral

open scoped BigOperators
open scoped ENNReal
open Real Filter Topology

namespace ReimannOperatorChecked
namespace PrimeGas
namespace Gate3B

/-! ## Section 2: Diagonal sequence -/

/-- DIAGONAL_ENERGY: E(n) = log(n+1), the diagonal energy. -/
noncomputable def diagEnergy (n : ℕ) : ℝ := Real.log ((n + 1 : ℕ) : ℝ)

/-- The diagonal kernel K(s,n) = (n+1)^(-s). -/
noncomputable def diagKernel (s : ℝ) (n : ℕ) : ℝ := ((n + 1 : ℕ) : ℝ) ^ (-s)

/-- ENERGY_POSITIVITY: E(n) >= 0 for all n. -/
theorem diagEnergy_nonneg (n : ℕ) : 0 ≤ diagEnergy n := by
  unfold diagEnergy
  apply Real.log_nonneg
  have : (1 : ℝ) ≤ ((n + 1 : ℕ) : ℝ) := by
    have h : (1 : ℕ) ≤ n + 1 := Nat.le_add_left 1 n
    exact_mod_cast h
  exact this

/-- ENERGY_DIVERGENCE: E(n) -> +infinity. -/
theorem diagEnergy_tendsto_atTop :
    Tendsto diagEnergy atTop atTop := by
  have h : Tendsto (fun n : ℕ => ((n + 1 : ℕ) : ℝ)) atTop atTop :=
    (tendsto_add_atTop_iff_nat 1).mpr tendsto_natCast_atTop_atTop
  exact Real.tendsto_log_atTop.comp h

/-- K(s,n) > 0. -/
theorem diagKernel_pos (s : ℝ) (n : ℕ) : 0 < diagKernel s n := by
  unfold diagKernel
  apply Real.rpow_pos_of_pos
  have : (0 : ℝ) < ((n + 1 : ℕ) : ℝ) := by
    have h : (0 : ℕ) < n + 1 := Nat.succ_pos n
    exact_mod_cast h
  exact this

/-- K(s,n) <= 1 when s > 0. -/
theorem diagKernel_le_one {s : ℝ} (hs : 0 < s) (n : ℕ) :
    diagKernel s n ≤ 1 := by
  unfold diagKernel
  apply Real.rpow_le_one_of_one_le_of_nonpos
  · have h : (1 : ℕ) ≤ n + 1 := Nat.le_add_left 1 n
    exact_mod_cast h
  · linarith

/-- K(s,n) -> 0 when s > 0. -/
theorem diagKernel_tendsto_zero {s : ℝ} (hs : 0 < s) :
    Tendsto (diagKernel s) atTop (𝓝 0) := by
  have h : Tendsto (fun n : ℕ => ((n + 1 : ℕ) : ℝ)) atTop atTop :=
    (tendsto_add_atTop_iff_nat 1).mpr tendsto_natCast_atTop_atTop
  exact (tendsto_rpow_neg_atTop hs).comp h

/-- Summable(K(s)) when s > 1. -/
theorem diagKernel_summable {s : ℝ} (hs : 1 < s) :
    Summable (diagKernel s) := by
  have h : Summable (fun n : ℕ => ((n : ℝ) ^ s)⁻¹) := by
    rw [summable_nat_rpow_inv]
    exact hs
  -- Shift by one: (n+1)^(-s) is the tail of n^(-s); use summable_nat_add_iff.
  have hshift : Summable (fun n : ℕ => (((n + 1 : ℕ) : ℝ) ^ s)⁻¹) := by
    have := (summable_nat_add_iff 1).mpr h
    exact this
  apply hshift.congr
  intro n
  show (((n + 1 : ℕ) : ℝ) ^ s)⁻¹ = ((n + 1 : ℕ) : ℝ) ^ (-s)
  rw [rpow_neg]
  positivity

/-- ZETA_SERIES_IDENTITY: sum_n K(s,n) = zeta(s) for s > 1 (complex form). -/
theorem diagKernel_tsum_eq_zeta {s : ℝ} (hs : 1 < s) :
    (∑' n : ℕ, ((diagKernel s n : ℝ) : ℂ)) = riemannZeta (s : ℂ) := by
  have hsC : (1 : ℝ) < ((s : ℂ)).re := by simpa using hs
  rw [zeta_eq_tsum_one_div_nat_add_one_cpow hsC]
  apply tsum_congr
  intro n
  have hpos : (0 : ℝ) ≤ ((n + 1 : ℕ) : ℝ) := by positivity
  have h1 : ((diagKernel s n : ℝ) : ℂ)
      = Complex.ofReal (((n + 1 : ℕ) : ℝ) ^ (-s)) := rfl
  rw [h1, Real.rpow_neg (by positivity), Complex.ofReal_inv,
    Complex.ofReal_cpow hpos s, Complex.ofReal_natCast, one_div]
  push_cast
  rfl

/-! ## Section 5: Finite trace convergence -/

/-- TRACE_SEQUENCE: T_N(s) = sum_{n=1}^{N} n^(-s), zero-based as sum_{n<N} (n+1)^(-s). -/
noncomputable def tracePartial (s : ℝ) (N : ℕ) : ℝ :=
  ∑ n ∈ Finset.range N, ((n + 1 : ℕ) : ℝ) ^ (-s)

/-- FINITE_TRACE_IDENTITY: T_N is the partial sum of the kernel. -/
theorem tracePartial_eq_sum (s : ℝ) (N : ℕ) :
    tracePartial s N = ∑ n ∈ Finset.range N, diagKernel s n := by
  rfl

/-- TRACE_SEQUENCE_CONVERGENCE (monotone): T_N <= T_{N+1}. -/
theorem tracePartial_mono {s : ℝ} (N : ℕ) :
    tracePartial s N ≤ tracePartial s (N + 1) := by
  unfold tracePartial
  rw [Finset.sum_range_succ]
  have h : (0:ℝ) ≤ ((N + 1 : ℕ) : ℝ) ^ (-s) :=
    (Real.rpow_pos_of_pos (by positivity : (0:ℝ) < ((N + 1 : ℕ) : ℝ)) (-s)).le
  linarith

/-- T_N <= zeta(s) (partial sum bounded by the full sum, terms nonneg). -/
theorem tracePartial_le_tsum {s : ℝ} (hs : 1 < s) (N : ℕ) :
    tracePartial s N ≤ ∑' n : ℕ, diagKernel s n := by
  have hsum := diagKernel_summable hs
  have hnn : ∀ n, 0 ≤ diagKernel s n := fun n => (diagKernel_pos s n).le
  rw [tracePartial_eq_sum]
  exact hsum.sum_le_tsum (Finset.range N) (fun n _ => hnn n)

/-- TRACE_SEQUENCE_CONVERGENCE: T_N -> zeta(s). -/
theorem tracePartial_tendsto {s : ℝ} (hs : 1 < s) :
    Tendsto (tracePartial s) atTop (𝓝 (∑' n : ℕ, diagKernel s n)) := by
  have hsum := diagKernel_summable hs
  have h : Tendsto (fun N => ∑ n ∈ Finset.range N, diagKernel s n) atTop
      (𝓝 (∑' n : ℕ, diagKernel s n)) :=
    hsum.tendsto_sum_tsum_nat
  exact h

/-- RIGOROUS_TAIL_BOUND: 0 <= zeta(s) - T_N(s) <= N^(1-s)/(s-1), for N >= 1, s > 1. -/
theorem zeta_sub_tracePartial_le {s : ℝ} (hs : 1 < s) {N : ℕ} (hN : 1 ≤ N) :
    0 ≤ (∑' n : ℕ, diagKernel s n) - tracePartial s N ∧
    (∑' n : ℕ, diagKernel s n) - tracePartial s N
      ≤ (N : ℝ) ^ (1 - s) / (s - 1) := by
  have hsum := diagKernel_summable hs
  have hnn : ∀ n, 0 ≤ diagKernel s n := fun n => (diagKernel_pos s n).le
  -- The tail zeta - T_N equals the shifted tsum.
  have htail : (∑' n : ℕ, diagKernel s n) - tracePartial s N
      = ∑' n : ℕ, diagKernel s (n + N) := by
    rw [tracePartial_eq_sum]
    have h := Summable.sum_add_tsum_nat_add N hsum
    rw [← h, add_sub_cancel_left]
  constructor
  · rw [htail]
    exact tsum_nonneg (fun n => hnn _)
  · rw [htail]
    -- diagKernel s (n+N) = ((n+N+1:ℕ):ℝ)^(-s); match tsum_tail_rpow_le.
    have heq : (∑' n : ℕ, diagKernel s (n + N))
        = ∑' n : ℕ, ((n + N + 1 : ℕ) : ℝ) ^ (-s) := by
      apply tsum_congr
      intro n
      rfl
    rw [heq]
    exact tsum_tail_rpow_le hN hs

/-! ## Section 3: Bounded diagonal operator D_s on lp (l2Space) -/

/-- The ℓ² space over ℕ with complex values (l2Space lp). -/
abbrev L2Nat : Type := lp (fun _ : ℕ => ℂ) 2

/-- Helper: summability of ‖ψ‖^2 for ψ in L2Nat. -/
theorem L2Nat_summable_norm_sq (ψ : L2Nat) :
    Summable (fun n => ‖ψ n‖ ^ (2 : ℝ)) := by
  have h2 : (0:ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  have h : Memℓp (↑ψ) 2 := ψ.2
  rw [memℓp_gen_iff h2] at h
  exact h

/-- Helper: pointwise bound ‖K ψ‖^2 ≤ ‖ψ‖^2. -/
theorem diagKernel_norm_sq_le (s : ℝ) (hs : 1 < s) (ψ : L2Nat) (n : ℕ) :
    ‖(diagKernel s n : ℂ) * ψ n‖ ^ (2 : ℝ) ≤ ‖ψ n‖ ^ (2 : ℝ) := by
  have hK0 : (0:ℝ) ≤ diagKernel s n := (diagKernel_pos s n).le
  have hK1 : diagKernel s n ≤ 1 := diagKernel_le_one (by linarith : (0:ℝ) < s) n
  have hnorm : ‖(diagKernel s n : ℂ) * ψ n‖ = diagKernel s n * ‖ψ n‖ := by
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hK0]
  rw [hnorm, mul_rpow hK0 (norm_nonneg _)]
  have hK2 : (diagKernel s n) ^ (2 : ℝ) ≤ 1 := by
    have hle : (diagKernel s n) ^ (2 : ℝ) ≤ (1 : ℝ) ^ (2 : ℝ) :=
      Real.rpow_le_rpow hK0 hK1 (by norm_num)
    simpa using hle
  calc (diagKernel s n) ^ (2 : ℝ) * ‖ψ n‖ ^ (2 : ℝ)
      ≤ 1 * ‖ψ n‖ ^ (2 : ℝ) :=
        mul_le_mul_of_nonneg_right hK2 (by positivity)
    _ = ‖ψ n‖ ^ (2 : ℝ) := one_mul _

/-- DIAGONAL_MULTIPLIER: the diagonal operator D_s as a linear map,
    (D_s ψ)(n) = K(s,n) ψ(n). -/
noncomputable def diagOpLinear (s : ℝ) (hs : 1 < s) :
    L2Nat →ₗ[ℂ] L2Nat where
  toFun ψ := ⟨fun n => (diagKernel s n : ℂ) * ψ n, by
    apply memℓp_gen
    show Summable fun i => ‖(diagKernel s i : ℂ) * ψ i‖ ^ (2 : ℝ)
    apply Summable.of_nonneg_of_le (f := fun n => ‖ψ n‖ ^ (2 : ℝ))
    · intro n
      positivity
    · intro n
      exact diagKernel_norm_sq_le s hs ψ n
    · exact L2Nat_summable_norm_sq ψ⟩
  map_add' ψ φ := by
    apply Subtype.ext
    funext n
    show (diagKernel s n : ℂ) * (ψ n + φ n)
      = (diagKernel s n : ℂ) * ψ n + (diagKernel s n : ℂ) * φ n
    rw [mul_add]
  map_smul' c ψ := by
    apply Subtype.ext
    funext n
    show (diagKernel s n : ℂ) * (c * ψ n)
      = c * ((diagKernel s n : ℂ) * ψ n)
    rw [mul_left_comm]

/-- MULTIPLIER_BOUNDEDNESS: ‖D_s ψ‖ ≤ ‖ψ‖. -/
theorem diagOp_norm_le (s : ℝ) (hs : 1 < s) (ψ : L2Nat) :
    ‖diagOpLinear s hs ψ‖ ≤ ‖ψ‖ := by
  have h2 : (0:ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  have hD := L2Nat_summable_norm_sq (diagOpLinear s hs ψ)
  have hψ := L2Nat_summable_norm_sq ψ
  rw [← Real.rpow_le_rpow_iff (norm_nonneg _) (norm_nonneg _) h2,
    lp.norm_rpow_eq_tsum h2, lp.norm_rpow_eq_tsum h2]
  exact hD.tsum_le_tsum (fun n => diagKernel_norm_sq_le s hs ψ n) hψ

/-- The bounded diagonal operator D_s as a continuous linear map. -/
noncomputable def diagOp (s : ℝ) (hs : 1 < s) :
    L2Nat →L[ℂ] L2Nat :=
  LinearMap.mkContinuous (diagOpLinear s hs) 1
    (fun ψ => by simpa using diagOp_norm_le s hs ψ)

/-! ## Section 4: Finite-rank approximation D_(s,N) -/

/-- Truncated kernel: K(s,n) for n < N, 0 otherwise. -/
noncomputable def diagKernelFin (s : ℝ) (N : ℕ) (n : ℕ) : ℝ :=
  if n < N then diagKernel s n else 0

/-- Pointwise bound for the truncated kernel: ‖K_fin ψ‖^2 ≤ ‖ψ‖^2. -/
theorem diagKernelFin_norm_sq_le (s : ℝ) (hs : 1 < s) (N : ℕ) (ψ : L2Nat) (n : ℕ) :
    ‖(diagKernelFin s N n : ℂ) * ψ n‖ ^ (2 : ℝ) ≤ ‖ψ n‖ ^ (2 : ℝ) := by
  unfold diagKernelFin
  by_cases h : n < N
  · rw [if_pos h]
    exact diagKernel_norm_sq_le s hs ψ n
  · rw [if_neg h]
    simp

/-- FINITE_RANK_APPROXIMATION (linear map): D_(s,N) as a linear map. -/
noncomputable def diagOpFinLinear (s : ℝ) (hs : 1 < s) (N : ℕ) :
    L2Nat →ₗ[ℂ] L2Nat where
  toFun ψ := ⟨fun n => (diagKernelFin s N n : ℂ) * ψ n, by
    apply memℓp_gen
    show Summable fun i => ‖(diagKernelFin s N i : ℂ) * ψ i‖ ^ (2 : ℝ)
    apply Summable.of_nonneg_of_le (f := fun n => ‖ψ n‖ ^ (2 : ℝ))
    · intro n
      positivity
    · intro n
      exact diagKernelFin_norm_sq_le s hs N ψ n
    · exact L2Nat_summable_norm_sq ψ⟩
  map_add' ψ φ := by
    apply Subtype.ext
    funext n
    show (diagKernelFin s N n : ℂ) * (ψ n + φ n)
      = (diagKernelFin s N n : ℂ) * ψ n + (diagKernelFin s N n : ℂ) * φ n
    rw [mul_add]
  map_smul' c ψ := by
    apply Subtype.ext
    funext n
    show (diagKernelFin s N n : ℂ) * (c * ψ n)
      = c * ((diagKernelFin s N n : ℂ) * ψ n)
    rw [mul_left_comm]

/-- ‖D_(s,N) ψ‖ ≤ ‖ψ‖. -/
theorem diagOpFin_norm_le (s : ℝ) (hs : 1 < s) (N : ℕ) (ψ : L2Nat) :
    ‖diagOpFinLinear s hs N ψ‖ ≤ ‖ψ‖ := by
  have h2 : (0:ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  have hD := L2Nat_summable_norm_sq (diagOpFinLinear s hs N ψ)
  have hψ := L2Nat_summable_norm_sq ψ
  rw [← Real.rpow_le_rpow_iff (norm_nonneg _) (norm_nonneg _) h2,
    lp.norm_rpow_eq_tsum h2, lp.norm_rpow_eq_tsum h2]
  exact hD.tsum_le_tsum (fun n => diagKernelFin_norm_sq_le s hs N ψ n) hψ

/-- The truncated diagonal operator as a continuous linear map. -/
noncomputable def diagOpFin (s : ℝ) (hs : 1 < s) (N : ℕ) :
    L2Nat →L[ℂ] L2Nat :=
  LinearMap.mkContinuous (diagOpFinLinear s hs N) 1
    (fun ψ => by simpa using diagOpFin_norm_le s hs N ψ)

/-! ## Section 4 (part 2): Operator-norm convergence -/

/-- The diagonal kernel is antitone in n for s > 0. -/
theorem diagKernel_antitone (s : ℝ) (hs : 0 < s) : Antitone (diagKernel s) := by
  intro n m hnm
  show ((m + 1 : ℕ) : ℝ) ^ (-s) ≤ ((n + 1 : ℕ) : ℝ) ^ (-s)
  have hanti := Real.antitoneOn_rpow_Ioi_of_exponent_nonpos (r := -s) (by linarith : (-s) ≤ 0)
  exact hanti (Set.mem_Ioi.mpr (by positivity)) (Set.mem_Ioi.mpr (by positivity))
    (by exact_mod_cast Nat.add_le_add_right hnm 1)

/-- Pointwise action of D_s. -/
theorem diagOp_apply (s : ℝ) (hs : 1 < s) (ψ : L2Nat) (n : ℕ) :
    (diagOp s hs ψ) n = (diagKernel s n : ℂ) * ψ n := rfl

/-- Pointwise action of D_(s,N). -/
theorem diagOpFin_apply (s : ℝ) (hs : 1 < s) (N : ℕ) (ψ : L2Nat) (n : ℕ) :
    (diagOpFin s hs N ψ) n = (diagKernelFin s N n : ℂ) * ψ n := rfl

/-- OPERATOR_NORM_CONVERGENCE (bound): ‖D_s - D_(s,N)‖ ≤ (N+1)^(-s).
    The difference is the tail multiplier; its norm is the largest tail
    entry K(s,N), since K(s,·) is antitone. -/
theorem diagOp_sub_diagOpFin_norm_le (s : ℝ) (hs : 1 < s) (N : ℕ) :
    ‖diagOp s hs - diagOpFin s hs N‖ ≤ ((N + 1 : ℕ) : ℝ) ^ (-s) := by
  have hs0 : (0:ℝ) < s := by linarith
  have hKN : (0:ℝ) ≤ ((N + 1 : ℕ) : ℝ) ^ (-s) := (diagKernel_pos s N).le
  have h2 : (0:ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  apply ContinuousLinearMap.opNorm_le_bound _ hKN
  intro ψ
  rw [← Real.rpow_le_rpow_iff (norm_nonneg _) (mul_nonneg hKN (norm_nonneg _)) h2,
    mul_rpow hKN (norm_nonneg _), lp.norm_rpow_eq_tsum h2, lp.norm_rpow_eq_tsum h2,
    ← tsum_mul_left]
  have hpt : ∀ i, ‖((diagOp s hs - diagOpFin s hs N) ψ) i‖ ^ (2:ℝ)
      ≤ (((N + 1 : ℕ) : ℝ) ^ (-s)) ^ (2:ℝ) * ‖ψ i‖ ^ (2:ℝ) := by
    intro i
    rw [ContinuousLinearMap.sub_apply, lp.coeFn_sub, Pi.sub_apply, diagOp_apply,
      diagOpFin_apply]
    have hdiff : (diagKernel s i : ℂ) * ψ i - (diagKernelFin s N i : ℂ) * ψ i
        = ((diagKernel s i - diagKernelFin s N i : ℝ) : ℂ) * ψ i := by
      rw [← sub_mul, Complex.ofReal_sub]
    rw [hdiff, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      mul_rpow (abs_nonneg _) (norm_nonneg _)]
    apply mul_le_mul_of_nonneg_right _ (by positivity)
    apply Real.rpow_le_rpow (abs_nonneg _) _ (by norm_num : (0:ℝ) ≤ 2)
    by_cases hi : i < N
    · have hfin : diagKernelFin s N i = diagKernel s i := by
        unfold diagKernelFin; rw [if_pos hi]
      rw [hfin, sub_self, abs_zero]
      exact (diagKernel_pos s N).le
    · have hNi : N ≤ i := Nat.le_of_not_lt hi
      have hfin : diagKernelFin s N i = 0 := by
        unfold diagKernelFin; rw [if_neg hi]
      rw [hfin, sub_zero, abs_of_nonneg (diagKernel_pos s i).le]
      exact diagKernel_antitone s hs0 hNi
  have hL : Summable fun i => ‖((diagOp s hs - diagOpFin s hs N) ψ) i‖ ^ (2:ℝ) := by
    apply Summable.of_nonneg_of_le
      (f := fun i => (((N + 1 : ℕ) : ℝ) ^ (-s)) ^ (2:ℝ) * ‖ψ i‖ ^ (2:ℝ))
    · intro i; positivity
    · intro i; exact hpt i
    · exact (L2Nat_summable_norm_sq ψ).mul_left _
  have hR : Summable fun i => (((N + 1 : ℕ) : ℝ) ^ (-s)) ^ (2:ℝ) * ‖ψ i‖ ^ (2:ℝ) :=
    (L2Nat_summable_norm_sq ψ).mul_left _
  exact hL.tsum_le_tsum (fun i => hpt i) hR

/-- OPERATOR_NORM_CONVERGENCE: D_(s,N) → D_s in operator norm. -/
theorem diagOp_tendsto_diagOpFin {s : ℝ} (hs : 1 < s) :
    Tendsto (fun N => diagOpFin s hs N) atTop (𝓝 (diagOp s hs)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds
    (diagKernel_tendsto_zero (by linarith : (0:ℝ) < s))
  · intro N
    exact norm_nonneg _
  · intro N
    show ‖diagOpFin s hs N - diagOp s hs‖ ≤ diagKernel s N
    rw [norm_sub_rev]
    exact diagOp_sub_diagOpFin_norm_le s hs N

/-! ## Section 6: Maximal-domain Hamiltonian -/

/-- MAXIMAL_DOMAIN: the domain of H is the set of ψ with
    ∑ E(n)² ‖ψ n‖² summable (i.e. E • ψ ∈ ℓ²). -/
def HDomain : Submodule ℂ L2Nat where
  carrier := {ψ | Summable fun n => (diagEnergy n) ^ 2 * ‖ψ n‖ ^ 2}
  zero_mem' := by
    simp
  add_mem' := by
    intro ψ φ hψ hφ
    apply Summable.of_nonneg_of_le
      (f := fun n => 2 * ((diagEnergy n) ^ 2 * ‖ψ n‖ ^ 2
        + (diagEnergy n) ^ 2 * ‖φ n‖ ^ 2))
    · intro n
      positivity
    · intro n
      have hE : (0:ℝ) ≤ (diagEnergy n) ^ 2 := by positivity
      have hadd : (ψ + φ) n = ψ n + φ n := by
        rw [lp.coeFn_add, Pi.add_apply]
      have hnorm : ‖(ψ + φ) n‖ ≤ ‖ψ n‖ + ‖φ n‖ := by
        rw [hadd]
        exact norm_add_le _ _
      have hsq : ‖(ψ + φ) n‖ ^ 2 ≤ 2 * (‖ψ n‖ ^ 2 + ‖φ n‖ ^ 2) := by
        have h1 : ‖(ψ + φ) n‖ ^ 2 ≤ (‖ψ n‖ + ‖φ n‖) ^ 2 :=
          pow_le_pow_left₀ (norm_nonneg _) hnorm 2
        have h2 : (‖ψ n‖ + ‖φ n‖) ^ 2 ≤ 2 * (‖ψ n‖ ^ 2 + ‖φ n‖ ^ 2) := by
          nlinarith [sq_nonneg (‖ψ n‖ - ‖φ n‖)]
        exact le_trans h1 h2
      calc (diagEnergy n) ^ 2 * ‖(ψ + φ) n‖ ^ 2
          ≤ (diagEnergy n) ^ 2 * (2 * (‖ψ n‖ ^ 2 + ‖φ n‖ ^ 2)) :=
            mul_le_mul_of_nonneg_left hsq hE
        _ = 2 * ((diagEnergy n) ^ 2 * ‖ψ n‖ ^ 2
            + (diagEnergy n) ^ 2 * ‖φ n‖ ^ 2) := by ring
    · exact (hψ.add hφ).mul_left 2
  smul_mem' := by
    intro c ψ hψ
    show Summable fun n => (diagEnergy n) ^ 2 * ‖(c • ψ) n‖ ^ 2
    have h : (fun n => (diagEnergy n) ^ 2 * ‖(c • ψ) n‖ ^ 2)
        = fun n => ‖c‖ ^ 2 * ((diagEnergy n) ^ 2 * ‖ψ n‖ ^ 2) := by
      funext n
      have h1 : (c • ψ) n = c * ψ n := by
        rw [lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
      rw [h1, norm_mul]
      ring
    rw [h]
    exact hψ.mul_left _

/-- The Hamiltonian as a linear map on its maximal domain. -/
noncomputable def hamLinear : HDomain →ₗ[ℂ] L2Nat where
  toFun ψ := ⟨fun n => (diagEnergy n : ℂ) * ψ.1 n, by
    -- E • ψ ∈ ℓ² by definition of the domain.
    apply memℓp_gen
    show Summable fun n => ‖(diagEnergy n : ℂ) * ψ.1 n‖ ^ (2 : ℝ)
    have h := ψ.2
    -- h : Summable fun n => (diagEnergy n)^2 * ‖ψ.1 n‖^2
    -- ‖(E:ℂ) * ψ n‖^2 = E^2 * ‖ψ n‖^2 (E ≥ 0).
    have hpt : ∀ n, ‖(diagEnergy n : ℂ) * ψ.1 n‖ ^ (2 : ℝ)
        = (diagEnergy n) ^ 2 * ‖ψ.1 n‖ ^ 2 := by
      intro n
      rw [norm_mul, Complex.norm_real, Real.norm_eq_abs,
        abs_of_nonneg (diagEnergy_nonneg n),
        Real.mul_rpow (diagEnergy_nonneg n) (norm_nonneg _),
        Real.rpow_two, Real.rpow_two]
    simp_rw [hpt]
    exact h⟩
  map_add' ψ φ := by
    apply Subtype.ext
    funext n
    show (diagEnergy n : ℂ) * (ψ.1 n + φ.1 n)
        = (diagEnergy n : ℂ) * ψ.1 n + (diagEnergy n : ℂ) * φ.1 n
    rw [mul_add]
  map_smul' c ψ := by
    apply Subtype.ext
    funext n
    show (diagEnergy n : ℂ) * (c * ψ.1 n) = c * ((diagEnergy n : ℂ) * ψ.1 n)
    ring

/-- HAMILTONIAN_SYMMETRY: inner (H psi) phi = inner psi (H phi) for psi, phi in the domain.
    Both sides equal tsum n, E(n) * inner (psi n) (phi n) (E(n) real). -/
theorem ham_symmetric (ψ φ : HDomain) :
    inner ℂ (hamLinear ψ) φ.1 = inner ℂ ψ.1 (hamLinear φ) := by
  rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
  apply tsum_congr
  intro n
  have hψ : (hamLinear ψ) n = (diagEnergy n : ℂ) * ψ.1 n := rfl
  have hφ : (hamLinear φ) n = (diagEnergy n : ℂ) * φ.1 n := rfl
  rw [hψ, hφ, ← smul_eq_mul, ← smul_eq_mul, inner_smul_left, inner_smul_right,
    Complex.conj_ofReal]

/-- HAMILTONIAN_POSITIVITY: inner (H psi) psi has nonneg real part. -/
theorem ham_nonneg (ψ : HDomain) :
    0 ≤ (inner ℂ (hamLinear ψ) ψ.1).re := by
  rw [lp.inner_eq_tsum]
  have hterm : ∀ n, inner ℂ ((hamLinear ψ) n) (ψ.1 n)
      = ((diagEnergy n) * ‖ψ.1 n‖ ^ 2 : ℝ) := by
    intro n
    have h1 : (hamLinear ψ) n = (diagEnergy n : ℂ) * ψ.1 n := rfl
    rw [h1]
    -- General identity for a plain complex x (avoids the ψ.1 coercion in rw).
    have key : ∀ (x : ℂ) (E : ℝ),
        inner ℂ ((E : ℂ) * x) x = ((E * ‖x‖ ^ 2 : ℝ) : ℂ) := by
      intro x E
      rw [← smul_eq_mul, inner_smul_left, Complex.conj_ofReal,
        inner_self_eq_norm_sq_to_K]
      simp
    exact key (ψ.1 n) (diagEnergy n)
  simp_rw [hterm]
  have hsum : Summable fun n => (diagEnergy n) * ‖ψ.1 n‖ ^ 2 := by
    apply Summable.of_nonneg_of_le
      (f := fun n => ‖ψ.1 n‖ ^ 2 + (diagEnergy n) ^ 2 * ‖ψ.1 n‖ ^ 2)
    · intro n
      exact mul_nonneg (diagEnergy_nonneg n) (by positivity)
    · intro n
      have hE : (diagEnergy n) ≤ 1 + (diagEnergy n) ^ 2 := by
        nlinarith [sq_nonneg ((diagEnergy n) - 1), diagEnergy_nonneg n]
      calc (diagEnergy n) * ‖ψ.1 n‖ ^ 2
          ≤ (1 + (diagEnergy n) ^ 2) * ‖ψ.1 n‖ ^ 2 :=
            mul_le_mul_of_nonneg_right hE (by positivity)
        _ = ‖ψ.1 n‖ ^ 2 + (diagEnergy n) ^ 2 * ‖ψ.1 n‖ ^ 2 := by ring
    · have h1 : Summable fun n => ‖ψ.1 n‖ ^ 2 := by
        have h := L2Nat_summable_norm_sq ψ.1
        simpa using h
      exact h1.add ψ.2
  have hsumC : Summable (fun i => ((diagEnergy i * ‖ψ.1 i‖ ^ 2 : ℝ) : ℂ)) :=
    Complex.summable_ofReal.mpr hsum
  rw [Complex.re_tsum hsumC]
  simp only [Complex.ofReal_re]
  apply tsum_nonneg
  intro n
  exact mul_nonneg (diagEnergy_nonneg n) (by positivity)

/-- HAMILTONIAN_UNBOUNDEDNESS: H is not bounded; E(n) tends to infinity.
    Suppose ‖Hψ‖ ≤ C‖ψ‖ for all ψ in the domain. Take the basis vector
    e_n (1 at n, 0 elsewhere; in the domain by finite support).
    Then ‖e_n‖ = 1 and ‖H e_n‖ = E(n), so E(n) ≤ C for all n —
    contradicting diagEnergy_tendsto_atTop. -/
theorem ham_unbounded : ¬ ∃ C : ℝ, ∀ ψ : HDomain, ‖hamLinear ψ‖ ≤ C * ‖ψ.1‖ := by
  rintro ⟨C, hC⟩
  obtain ⟨n, hn⟩ : ∃ n, max C 0 < diagEnergy n :=
    (diagEnergy_tendsto_atTop.eventually_gt_atTop (max C 0)).exists
  -- Basis vector e_n : 1 at n, 0 elsewhere.
  let e : ℕ → ℂ := fun k => if k = n then 1 else 0
  have he_n : e n = 1 := if_pos rfl
  have he_k : ∀ k ≠ n, e k = 0 := fun k hkn => if_neg hkn
  have he_mem : Memℓp e 2 := by
    apply memℓp_gen
    apply summable_of_hasFiniteSupport
    apply Set.Finite.subset (Set.finite_singleton n)
    intro k hk
    simp only [Function.mem_support, ne_eq] at hk
    by_contra hkn
    rw [he_k k hkn] at hk
    simp at hk
  have he_dom : (⟨e, he_mem⟩ : L2Nat) ∈ HDomain := by
    show Summable fun k => (diagEnergy k) ^ 2 * ‖e k‖ ^ 2
    apply summable_of_hasFiniteSupport
    apply Set.Finite.subset (Set.finite_singleton n)
    intro k hk
    simp only [Function.mem_support, ne_eq] at hk
    by_contra hkn
    rw [he_k k hkn] at hk
    simp at hk
  -- ‖e_n‖ = 1.
  have hnorm_e : ‖(⟨e, he_mem⟩ : L2Nat)‖ = 1 := by
    have h := lp.norm_rpow_eq_tsum (p := (2 : ℝ≥0∞)) (by norm_num)
      (⟨e, he_mem⟩ : L2Nat)
    have htsum : ∑' k, ‖e k‖ ^ (2 : ℝ≥0∞).toReal = 1 := by
      rw [tsum_eq_single n]
      · rw [he_n]
        simp
      · intro k hkn
        rw [he_k k hkn]
        simp
    rw [htsum] at h
    -- h : ‖e_n‖ ^ (2:ℝ≥0∞).toReal = 1
    have h2 : ‖(⟨e, he_mem⟩ : L2Nat)‖ ^ (2 : ℝ) = 1 := by
      simpa using h
    have h3 : ‖(⟨e, he_mem⟩ : L2Nat)‖ ^ 2 = 1 := by
      rw [← Real.rpow_natCast]
      exact h2
    rcases sq_eq_one_iff.mp h3 with h4 | h4
    · exact h4
    · have hnn := norm_nonneg (⟨e, he_mem⟩ : L2Nat)
      rw [h4] at hnn
      norm_num at hnn
  -- ‖H e_n‖ = E(n).
  have hnorm_He : ‖hamLinear ⟨⟨e, he_mem⟩, he_dom⟩‖ = diagEnergy n := by
    have h := lp.norm_rpow_eq_tsum (p := (2 : ℝ≥0∞)) (by norm_num)
      (hamLinear ⟨⟨e, he_mem⟩, he_dom⟩)
    have htsum : ∑' k, ‖(hamLinear ⟨⟨e, he_mem⟩, he_dom⟩) k‖ ^ (2 : ℝ≥0∞).toReal
        = (diagEnergy n) ^ 2 := by
      rw [tsum_eq_single n]
      · show ‖(diagEnergy n : ℂ) * e n‖ ^ (2 : ℝ≥0∞).toReal = (diagEnergy n) ^ 2
        rw [he_n, mul_one, Complex.norm_real, Real.norm_eq_abs,
          abs_of_nonneg (diagEnergy_nonneg n)]
        simp
      · intro k hkn
        have h1 : (hamLinear ⟨⟨e, he_mem⟩, he_dom⟩) k = 0 := by
          show (diagEnergy k : ℂ) * e k = 0
          rw [he_k k hkn, mul_zero]
        rw [h1]
        simp
    rw [htsum] at h
    -- h : ‖H e_n‖ ^ (2:ℝ≥0∞).toReal = E(n)^2
    have h2 : ‖hamLinear ⟨⟨e, he_mem⟩, he_dom⟩‖ ^ (2 : ℝ) = (diagEnergy n) ^ 2 := by
      have h3 : ‖hamLinear ⟨⟨e, he_mem⟩, he_dom⟩‖ ^ (2 : ℝ)
          = ‖hamLinear ⟨⟨e, he_mem⟩, he_dom⟩‖ ^ (2 : ℝ≥0∞).toReal := rfl
      rw [h3, h]
    have h4 : ‖hamLinear ⟨⟨e, he_mem⟩, he_dom⟩‖ ^ 2 = (diagEnergy n) ^ 2 := by
      rw [← Real.rpow_natCast]
      exact h2
    -- both sides ≥ 0 and squares equal → equal
    have hE : (0:ℝ) ≤ diagEnergy n := diagEnergy_nonneg n
    have hnn := norm_nonneg (hamLinear ⟨⟨e, he_mem⟩, he_dom⟩)
    exact (sq_eq_sq₀ hnn hE).mp h4
  have hle := hC ⟨⟨e, he_mem⟩, he_dom⟩
  -- hle : ‖hamLinear e_n‖ ≤ C * ‖e_n‖ (with the HDomain coercion on the RHS).
  have h1 : ‖hamLinear ⟨⟨e, he_mem⟩, he_dom⟩‖ = diagEnergy n := hnorm_He
  have h2 : ‖(⟨⟨e, he_mem⟩, he_dom⟩ : HDomain).1‖ = 1 := hnorm_e
  have hC_le : C ≤ max C 0 := le_max_left C 0
  -- Rewrite hle to the linear fact E(n) ≤ C, then contradict E(n) > max C 0 ≥ C.
  rw [h1, h2, mul_one] at hle
  linarith [hle, hn, hC_le]

-- CLOSED in Gate3BSelfAdjoint.lean (2026-11-30, LinearPMap adjoint, standard axioms only):
--   DOMAIN_DENSITY: HDomain is dense in L2Nat (finite sequences are dense) — HDomain_dense.
--   HAMILTONIAN_CLOSEDNESS: H is closed (graph closed) — ham_isClosed, ham_graph_isClosed.
--   HAMILTONIAN_SELF_ADJOINTNESS (G3-BRIDGE-001): H = H* on the maximal domain —
--     ham_adjoint_domain, ham_adjoint_eq, ham_isSelfAdjoint.

end Gate3B
end PrimeGas
end ReimannOperatorChecked

/-! ## Axiom audit (Sections 2 and 5) -/

#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagEnergy_nonneg
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagEnergy_tendsto_atTop
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_pos
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_le_one
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_tendsto_zero
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_summable
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_tsum_eq_zeta
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.tracePartial_eq_sum
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.tracePartial_mono
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.tracePartial_le_tsum
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.tracePartial_tendsto
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.zeta_sub_tracePartial_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.L2Nat_summable_norm_sq
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_norm_sq_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagOp_norm_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernelFin_norm_sq_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagOpFin_norm_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagKernel_antitone
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagOp_sub_diagOpFin_norm_le
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.diagOp_tendsto_diagOpFin
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_symmetric
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_nonneg
#print axioms ReimannOperatorChecked.PrimeGas.Gate3B.ham_unbounded
