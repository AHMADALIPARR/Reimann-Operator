-- SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-SnapKitty-Opaque-1.0
-- Copyright (C) 2026 Ahmad Ali Parr / SnapKitty Research Lab
-- ADR-008 Phase 8: Spectral preservation — unitary conjugation preserves
-- self-adjointness (Hermitian matrices) and eigenvalues. A matrix U is
-- unitary when Uᴴ * U = 1 and U * Uᴴ = 1; this is the operator-theoretic
-- content of the CRT lifting: D_CRT = U D U^{-1} has the same spectrum
-- as D. No sorry, no admit, no True-theorems.

import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Tactic

namespace ReimannOperatorChecked.Operator

open Matrix

/-- A matrix is unitary when its conjugate transpose is its inverse. -/
def IsUnitaryMat {n : Type*} [Fintype n] [DecidableEq n] (U : Matrix n n ℂ) : Prop :=
  Uᴴ * U = 1 ∧ U * Uᴴ = 1

/-- Unitary conjugation preserves Hermitian (self-adjoint) matrices. -/
theorem IsHermitian_unitary_conj {n : Type*} [Fintype n] [DecidableEq n]
    {U A : Matrix n n ℂ} (_hU : IsUnitaryMat U)
    (hA : Matrix.IsHermitian A) :
    Matrix.IsHermitian (U * A * Uᴴ) := by
  rw [Matrix.IsHermitian] at hA ⊢
  rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul,
    Matrix.conjTranspose_conjTranspose, hA, Matrix.mul_assoc]

/-- Unitary conjugation preserves eigenvalues: if v is an eigenvector
    of A with eigenvalue μ, then U *ᵥ v is an eigenvector of
    U * A * Uᴴ with the same eigenvalue μ. -/
theorem eigenvalue_unitary_conj {n : Type*} [Fintype n] [DecidableEq n]
    {U A : Matrix n n ℂ} (hU : IsUnitaryMat U)
    {v : n → ℂ} {μ : ℂ} (h : A *ᵥ v = μ • v) :
    (U * A * Uᴴ) *ᵥ (U *ᵥ v) = μ • (U *ᵥ v) := by
  have hUU : Uᴴ * U = 1 := hU.1
  have h2 : Uᴴ *ᵥ (U *ᵥ v) = v := by
    rw [Matrix.mulVec_mulVec, hUU, Matrix.one_mulVec]
  rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, h2, h, Matrix.mulVec_smul]

/-- A unitary matrix is invertible, with inverse its conjugate transpose. -/
theorem unitary_inv {n : Type*} [Fintype n] [DecidableEq n]
    {U : Matrix n n ℂ} (hU : IsUnitaryMat U) :
    U⁻¹ = Uᴴ := by
  exact Matrix.inv_eq_right_inv hU.2

end ReimannOperatorChecked.Operator
