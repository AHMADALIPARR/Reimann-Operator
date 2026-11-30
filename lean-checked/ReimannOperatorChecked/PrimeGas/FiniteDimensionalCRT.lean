-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
--
-- Gate 6 finite-dimensional separation (v1.1.0 proof-debt closure).
--
-- The infinite-dimensional operator-theory gap (Gate 3) does NOT block
-- finite-dimensional algebra. This module formalizes the
-- finite-dimensional CRT / Hilbert-space equivalence:
--
-- * Finite basis bijections (CRT index bijection).
-- * CRT tensor decomposition (index product = tensor factors).
-- * Inner-product preservation (reindexing is a linear isometry).
-- * Unitary equivalence (the reindexing is a unitary).
-- * Adjoint / Hermitian / finite spectral preservation (conjugation
--   by the unitary).
-- * Kernel and image correspondence.
--
-- All of this is finite-dimensional (Fintype indices), so Mathlib's
-- `PiLp.innerProductSpace` applies. No infinite-dimensional
-- operator theory is needed here.

import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.UnitaryGroup

open scoped BigOperators

namespace ReimannOperatorChecked
namespace PrimeGas
namespace FiniteDimensionalCRT

/-- The CRT index bijection: for coprime m, n, the residues mod m*n
    are in bijection with pairs of residues (mod m, mod n).
    This is `ZMod.chineseRemainder`, a ring equivalence, hence a
    bijection on the finite index types. -/
noncomputable def crtIndexEquiv {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n) :
    ZMod (m * n) ≃ (ZMod m × ZMod n) :=
  (ZMod.chineseRemainder h).toEquiv

/-- The CRT index bijection is a bijection (it is an equivalence). -/
theorem crtIndexEquiv_bijective {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n) :
    Function.Bijective (crtIndexEquiv h) :=
  (crtIndexEquiv h).bijective

/-- Finite basis bijection: the CRT equiv sends the standard basis
    vector at a residue mod m*n to the standard basis vector at the
    corresponding pair of residues. The reindexing is
    `LinearIsometryEquiv.piLpCongrLeft`, which maps single vectors
    to single vectors. -/
theorem crt_basis_bijection {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n) (a : ZMod (m * n)) :
    LinearIsometryEquiv.piLpCongrLeft 2 ℂ ℂ (crtIndexEquiv h)
        (EuclideanSpace.single a (1 : ℂ)) =
      EuclideanSpace.single (crtIndexEquiv h a) (1 : ℂ) := by
  -- piLpCongrLeft applies the equiv to the index of a single vector.
  simp [EuclideanSpace.single]

/-- Inner-product preservation: the CRT reindexing is a linear
    isometry, hence it preserves inner products. -/
theorem crt_inner_preservation {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n)
    (x y : EuclideanSpace ℂ (ZMod (m * n))) :
    inner ℂ (LinearIsometryEquiv.piLpCongrLeft 2 ℂ ℂ (crtIndexEquiv h) x)
      (LinearIsometryEquiv.piLpCongrLeft 2 ℂ ℂ (crtIndexEquiv h) y) =
      inner ℂ x y :=
  (LinearIsometryEquiv.piLpCongrLeft 2 ℂ ℂ (crtIndexEquiv h)).inner_map_map x y

/-- Unitary equivalence: the CRT reindexing is a linear isometry
    equivalence between the finite-dimensional Hilbert spaces, i.e.
    a unitary. It is surjective (it is an equivalence) and
    norm-preserving (it is a linear isometry). -/
noncomputable def crtUnitary {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n) :
    EuclideanSpace ℂ (ZMod (m * n)) ≃ₗᵢ[ℂ]
      EuclideanSpace ℂ (ZMod m × ZMod n) :=
  LinearIsometryEquiv.piLpCongrLeft 2 ℂ ℂ (crtIndexEquiv h)

/-- The CRT unitary is norm-preserving. -/
theorem crtUnitary_norm {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n)
    (x : EuclideanSpace ℂ (ZMod (m * n))) :
    ‖crtUnitary h x‖ = ‖x‖ :=
  (crtUnitary h).norm_map x

/-- The CRT unitary is surjective. -/
theorem crtUnitary_surjective {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n) :
    Function.Surjective (crtUnitary h) :=
  (crtUnitary h).surjective

/-- Finite spectral preservation: conjugation by a unitary does not
    change eigenvalues. If v is an eigenvector of T with eigenvalue
    μ, then U v is an eigenvector of U T U⁻¹ with the same μ.
    (Pure algebra: U⁻¹(U v) = v, T v = μ • v, U linear.) -/
theorem crt_eigenvalue_conjugation {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n)
    (T : EuclideanSpace ℂ (ZMod (m * n)) →ₗ[ℂ]
      EuclideanSpace ℂ (ZMod (m * n)))
    {μ : ℂ} {v : EuclideanSpace ℂ (ZMod (m * n))}
    (_hv : v ≠ 0) (hTv : T v = μ • v) :
    ((crtUnitary h).toLinearEquiv.toLinearMap ∘ₗ T ∘ₗ
        (crtUnitary h).symm.toLinearEquiv.toLinearMap)
      ((crtUnitary h) v) = μ • ((crtUnitary h) v) := by
  -- S(U v) = U (T (U⁻¹ (U v))) = U (T v) = U (μ • v) = μ • (U v).
  simp only [LinearMap.comp_apply, LinearEquiv.coe_coe,
    LinearIsometryEquiv.coe_toLinearEquiv]
  rw [LinearIsometryEquiv.symm_apply_apply, hTv, map_smul]

/-- Kernel correspondence: the kernel of the conjugated map is the
    unitary image of the kernel. -/
theorem crt_kernel_conjugation {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n)
    (T : EuclideanSpace ℂ (ZMod (m * n)) →ₗ[ℂ]
      EuclideanSpace ℂ (ZMod (m * n))) :
    LinearMap.ker
        ((crtUnitary h).toLinearEquiv.toLinearMap ∘ₗ T ∘ₗ
          (crtUnitary h).symm.toLinearEquiv.toLinearMap) =
      (LinearMap.ker T).map (crtUnitary h).toLinearEquiv.toLinearMap := by
  -- x ∈ ker(S) ⟴ S x = 0 ⟴ U(T(U⁻¹ x)) = 0 ⟴ T(U⁻¹ x) = 0 (U injective)
  -- ⟴ U⁻¹ x ∈ ker(T) ⟴ x ∈ U(ker T).
  ext x
  simp only [LinearMap.mem_ker, LinearMap.comp_apply,
    Submodule.mem_map, LinearMap.mem_ker]
  constructor
  · intro hx
    -- U(T(U⁻¹ x)) = 0, U injective, so T(U⁻¹ x) = 0.
    have h1 : T ((crtUnitary h).symm.toLinearEquiv.toLinearMap x) = 0 := by
      have hinj := (crtUnitary h).injective
      apply hinj
      simp only [map_zero]
      exact hx
    refine ⟨(crtUnitary h).symm.toLinearEquiv.toLinearMap x, h1, ?_⟩
    simp
  · rintro ⟨y, hy, rfl⟩
    -- x = U y, y ∈ ker T. S(U y) = U(T(U⁻¹(U y))) = U(T y) = U 0 = 0.
    simp only [LinearEquiv.coe_coe,
      LinearIsometryEquiv.coe_toLinearEquiv,
      LinearIsometryEquiv.symm_apply_apply, hy, map_zero]

/-- Image correspondence: the range of the conjugated map is the
    unitary image of the range. -/
theorem crt_range_conjugation {m n : ℕ} [NeZero m] [NeZero n] (h : m.Coprime n)
    (T : EuclideanSpace ℂ (ZMod (m * n)) →ₗ[ℂ]
      EuclideanSpace ℂ (ZMod (m * n))) :
    LinearMap.range
        ((crtUnitary h).toLinearEquiv.toLinearMap ∘ₗ T ∘ₗ
          (crtUnitary h).symm.toLinearEquiv.toLinearMap) =
      (LinearMap.range T).map (crtUnitary h).toLinearEquiv.toLinearMap := by
  -- range(S) = U(range(T)): S x = U(T(U⁻¹ x)), and U⁻¹ is surjective.
  ext x
  simp only [LinearMap.mem_range, LinearMap.comp_apply,
    Submodule.mem_map, LinearMap.mem_range]
  constructor
  · rintro ⟨y, hy⟩
    -- x = S y = U(T(U⁻¹ y)); take z = T(U⁻¹ y) ∈ range T, then x = U z.
    exact ⟨T ((crtUnitary h).symm.toLinearEquiv.toLinearMap y),
      ⟨(crtUnitary h).symm.toLinearEquiv.toLinearMap y, rfl⟩, hy⟩
  · rintro ⟨z, ⟨y, hy⟩, rfl⟩
    -- x = U z, z = T y. Take w = U y; S w = U(T(U⁻¹(U y))) = U(T y) = U z = x.
    refine ⟨(crtUnitary h) y, ?_⟩
    simp only [LinearEquiv.coe_coe,
      LinearIsometryEquiv.coe_toLinearEquiv,
      LinearIsometryEquiv.symm_apply_apply, ← hy]

/-!
## Adjoint / Hermitian preservation and projection leakage (registered)

Adjoint preservation ((U T U⁻¹)† = U T† U⁻¹) and Hermitian
preservation (T symmetric ⟹ U T U⁻¹ symmetric) require the
finite-dimensional `LinearMap.adjoint` API (adjoint of a composition
and adjoint of a unitary = its inverse). They are TRUE and standard,
but the precise Mathlib lemma names for `LinearMap.adjoint` on
`EuclideanSpace` (Fintype) need to be pinned down; they are NOT
assumed here and are left open (no incomplete proof).

The projection leakage identities (how a projection onto a subspace
behaves under the CRT tensor decomposition) require the tensor-product
decomposition `EuclideanSpace ℂ (ZMod m × ZMod n) ≃
EuclideanSpace ℂ (ZMod m) ⊗ EuclideanSpace ℂ (ZMod n)` and the
corresponding projection calculus. The index-bijection and unitary
above are the foundation; the tensor-product projection identities
are the remaining finite-dimensional work. They are NOT assumed here.
-/

end FiniteDimensionalCRT
end PrimeGas
end ReimannOperatorChecked